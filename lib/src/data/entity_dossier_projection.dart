import 'dart:convert';

import '../domain/models.dart';
import '../simulation/actor_view_service.dart';
import 'app_database.dart';
import 'mappers.dart';
import 'reader_projection.dart';

class EntityDossierField {
  const EntityDossierField({
    required this.key,
    required this.label,
    required this.value,
    required this.disclosure,
  });

  final String key;
  final String label;
  final Object? value;
  final DisclosureTier disclosure;
}

class EntityDossierRelation {
  const EntityDossierRelation({
    required this.id,
    required this.otherEntityId,
    required this.otherName,
    required this.type,
    required this.outgoing,
    required this.values,
  });

  final String id;
  final String otherEntityId;
  final String otherName;
  final String type;
  final bool outgoing;
  final Map<String, Object?> values;
}

class EntityDossierMapReference {
  const EntityDossierMapReference({
    required this.mapId,
    required this.mapName,
    required this.featureId,
    required this.featureLabel,
    this.sourceEventId,
  });

  final String mapId;
  final String mapName;
  final String featureId;
  final String featureLabel;
  final String? sourceEventId;
}

class EntityDossierProjection {
  const EntityDossierProjection({
    required this.entityId,
    required this.name,
    required this.typeName,
    required this.summary,
    required this.branchName,
    required this.worldTime,
    required this.tags,
    required this.fields,
    required this.currentGoals,
    required this.metrics,
    required this.relations,
    required this.recentEvents,
    required this.mapReferences,
    required this.visualAssets,
    required this.lens,
  });

  final String entityId;
  final String name;
  final String typeName;
  final String summary;
  final String branchName;
  final String worldTime;
  final Set<String> tags;
  final List<EntityDossierField> fields;
  final List<String> currentGoals;
  final Map<String, num> metrics;
  final List<EntityDossierRelation> relations;
  final List<WorldEventRecord> recentEvents;
  final List<EntityDossierMapReference> mapReferences;
  final List<VisualAssetBindingRecord> visualAssets;
  final ReaderLens lens;
}

class EntityDossierService {
  const EntityDossierService(this.database);

  final AppDatabase database;

  Future<EntityDossierProjection> build({
    required String projectId,
    required String entityId,
    ReaderLens lens = const ReaderLens.omniscient(),
    int recentEventLimit = 8,
  }) async {
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    final entityRecords = await database.loadEntities(projectId);
    final record = entityRecords
        .where((item) => item.id == entityId)
        .firstOrNull;
    if (record == null) throw StateError('人物或国家不存在');
    final entity = entityFromRecord(record);
    final types = await database.loadEntityTypes(projectId);
    final type = types
        .where((item) => item.id == entity.typeId)
        .map(entityTypeFromRecord)
        .firstOrNull;
    final fieldDefinitions = type?.fields ?? const <EntityFieldDefinition>[];
    final definitionsByKey = {
      for (final definition in fieldDefinitions) definition.key: definition,
    };
    final entityNames = {for (final item in entityRecords) item.id: item.name};
    final relationRecords = await database.loadRelations(projectId);
    final branches = await database.watchBranches(projectId).first;
    final branchName =
        branches
            .where((item) => item.id == project.currentBranchId)
            .firstOrNull
            ?.name ??
        '主时间线';
    final worldTime = WorldClockState.fromJson(
      decodeJsonMap(project.settingsJson)['worldClock'],
    ).label;
    final knowledge = lens.kind == ReaderLensKind.actor && lens.actorId != null
        ? await database.loadKnowledge(
            projectId: projectId,
            observerId: lens.actorId!,
          )
        : const <KnowledgeFact>[];
    final knowledgeKeys = knowledge.map((item) => item.factKey).toSet();

    Map<String, Object?> visibleValues;
    String visibleSummary;
    List<RelationRecord> visibleRelationRecords;
    List<WorldEventRecord> visibleEvents;
    DisclosureTier actorAccessTier = DisclosureTier.public;
    if (lens.kind == ReaderLensKind.actor && lens.actorId != null) {
      final actorView = await ActorViewService(database).build(
        projectId: projectId,
        actorId: lens.actorId!,
        recentEventLimit: recentEventLimit * 3,
      );
      final visible = actorView.entities
          .where((item) => item.id == entityId)
          .firstOrNull;
      visibleValues = visible?.values ?? const {};
      visibleSummary = visible?.summary ?? '';
      actorAccessTier = visible?.accessTier ?? DisclosureTier.public;
      final visibleRelationIds = actorView.relations
          .map((item) => item.id)
          .toSet();
      visibleRelationRecords = relationRecords
          .where((item) => visibleRelationIds.contains(item.id))
          .toList(growable: false);
      final eventIds = actorView.recentEvents.map((item) => item.id).toSet();
      visibleEvents = (await database.loadBranchHistory(
        project.currentBranchId,
      )).where((item) => eventIds.contains(item.id)).toList(growable: false);
    } else if (lens.kind == ReaderLensKind.public) {
      visibleSummary = entity.disclosure.summary == DisclosureTier.public
          ? entity.summary
          : '';
      visibleValues = {
        for (final entry in entity.values.entries)
          if ((entity.disclosure.fieldTiers[entry.key] ??
                  definitionsByKey[entry.key]?.defaultDisclosure ??
                  DisclosureTier.creatorOnly) ==
              DisclosureTier.public)
            entry.key: entry.value,
      };
      visibleRelationRecords = relationRecords
          .where((item) => item.visibility == VisibilityLevel.public.name)
          .toList(growable: false);
      visibleEvents =
          (await database.loadBranchHistory(project.currentBranchId))
              .where((item) => item.publicNarrative.trim().isNotEmpty)
              .toList(growable: false);
    } else {
      visibleSummary = entity.summary;
      visibleValues = entity.values;
      visibleRelationRecords = relationRecords;
      visibleEvents = await database.loadBranchHistory(project.currentBranchId);
      actorAccessTier = DisclosureTier.creatorOnly;
    }

    visibleRelationRecords = visibleRelationRecords
        .where((item) => item.sourceId == entityId || item.targetId == entityId)
        .toList(growable: false);
    visibleEvents = visibleEvents
        .where((item) => _eventReferencesEntity(item, entityId))
        .toList(growable: false);
    if (visibleEvents.length > recentEventLimit) {
      visibleEvents = visibleEvents.sublist(
        visibleEvents.length - recentEventLimit,
      );
    }

    final fields = <EntityDossierField>[
      for (final entry in visibleValues.entries)
        EntityDossierField(
          key: entry.key,
          label: definitionsByKey[entry.key]?.label ?? entry.key,
          value: entry.value,
          disclosure:
              entity.disclosure.fieldTiers[entry.key] ??
              definitionsByKey[entry.key]?.defaultDisclosure ??
              DisclosureTier.creatorOnly,
        ),
    ];
    final relations = [
      for (final relation in visibleRelationRecords)
        EntityDossierRelation(
          id: relation.id,
          otherEntityId: relation.sourceId == entityId
              ? relation.targetId
              : relation.sourceId,
          otherName:
              entityNames[relation.sourceId == entityId
                  ? relation.targetId
                  : relation.sourceId] ??
              '未知对象',
          type: relation.type,
          outgoing: relation.sourceId == entityId,
          values: decodeJsonMap(relation.valuesJson),
        ),
    ];
    final goals = _goalLines(fields);
    final metrics = <String, num>{
      for (final field in fields)
        if (field.value is num &&
            (field.value as num) >= 0 &&
            (field.value as num) <= 100)
          field.label: field.value as num,
    };

    final mapReferences = <EntityDossierMapReference>[];
    final maps = await database.loadWorldMaps(projectId);
    for (final map in maps) {
      for (final feature in await database.loadMapFeatures(map.id)) {
        if (!_containsReference(feature.linkedRefsJson, entityId)) continue;
        if (!_allowedDisclosure(
          feature.disclosureJson,
          lens,
          knowledgeKeys,
          feature.id,
          actorAccessTier,
        )) {
          continue;
        }
        mapReferences.add(
          EntityDossierMapReference(
            mapId: map.id,
            mapName: map.name,
            featureId: feature.id,
            featureLabel: feature.label,
            sourceEventId: feature.sourceEventId,
          ),
        );
      }
    }

    final visualAssets = (await database.loadVisualAssetBindings(projectId))
        .where(
          (item) =>
              item.ownerKind == AttachmentOwnerKind.entity.name &&
              item.ownerId == entityId,
        )
        .where(
          (item) => _allowedDisclosure(
            item.disclosureJson,
            lens,
            knowledgeKeys,
            item.id,
            actorAccessTier,
          ),
        )
        .toList(growable: false);

    return EntityDossierProjection(
      entityId: entityId,
      name: entity.name,
      typeName: type?.name ?? '未分类',
      summary: visibleSummary,
      branchName: branchName,
      worldTime: worldTime,
      tags: entity.tags,
      fields: List.unmodifiable(fields),
      currentGoals: List.unmodifiable(goals),
      metrics: Map.unmodifiable(metrics),
      relations: List.unmodifiable(relations),
      recentEvents: List.unmodifiable(visibleEvents.reversed),
      mapReferences: List.unmodifiable(mapReferences),
      visualAssets: List.unmodifiable(visualAssets),
      lens: lens,
    );
  }
}

List<String> _goalLines(List<EntityDossierField> fields) {
  final values = <String>[];
  for (final field in fields) {
    final normalized = '${field.key} ${field.label}'.toLowerCase();
    if (!normalized.contains('goal') &&
        !normalized.contains('target') &&
        !normalized.contains('目标') &&
        !normalized.contains('目的')) {
      continue;
    }
    final value = field.value;
    if (value is List<Object?>) {
      values.addAll(
        value.map((item) => '$item').where((item) => item.trim().isNotEmpty),
      );
    } else if ('$value'.trim().isNotEmpty) {
      values.add('$value');
    }
  }
  return values.toSet().take(5).toList(growable: false);
}

bool _eventReferencesEntity(WorldEventRecord event, String entityId) {
  if (event.eventType.startsWith('attachment.') ||
      event.eventType.startsWith('visual_asset.')) {
    return false;
  }
  if (event.actorId == entityId) return true;
  return event.truePayloadJson.contains(entityId) ||
      event.perceptionDeltasJson.contains(entityId);
}

bool _containsReference(String json, String id) {
  try {
    bool visit(Object? value) {
      if (value == id) return true;
      if (value is List<Object?>) return value.any(visit);
      if (value is Map<Object?, Object?>) {
        return value.keys.any(visit) || value.values.any(visit);
      }
      return false;
    }

    return visit(jsonDecode(json));
  } on FormatException {
    return false;
  }
}

bool _allowedDisclosure(
  String raw,
  ReaderLens lens,
  Set<String> knowledgeKeys,
  String recordId,
  DisclosureTier actorAccessTier,
) {
  if (lens.kind == ReaderLensKind.omniscient) return true;
  var tier = DisclosureTier.public;
  var audienceIds = const <String>[];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<Object?, Object?>) {
      tier = enumByName(
        DisclosureTier.values,
        decoded['tier'],
        DisclosureTier.public,
      );
      audienceIds = (decoded['audienceIds'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false);
    }
  } on FormatException {
    return false;
  }
  if (tier == DisclosureTier.public) return true;
  if (lens.kind == ReaderLensKind.public) return false;
  if (audienceIds.contains(lens.actorId)) return true;
  final explicit = knowledgeKeys.any(
    (key) => key == recordId || key.endsWith(':$recordId'),
  );
  if (tier == DisclosureTier.secret) return explicit;
  if (tier == DisclosureTier.creatorOnly) return false;
  return explicit || actorAccessTier.index >= tier.index;
}
