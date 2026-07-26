import 'dart:convert';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';

class ActorVisibleEntity {
  const ActorVisibleEntity({
    required this.id,
    required this.typeId,
    required this.name,
    required this.summary,
    required this.values,
    required this.accessTier,
  });

  final String id;
  final String typeId;
  final String name;
  final String summary;
  final Map<String, Object?> values;
  final DisclosureTier accessTier;
}

class ActorView {
  const ActorView({
    required this.actor,
    required this.canonExcerpts,
    required this.entities,
    required this.relations,
    required this.knowledge,
    required this.recentEvents,
  });

  final WorldEntity actor;
  final List<String> canonExcerpts;
  final List<ActorVisibleEntity> entities;
  final List<RelationEdge> relations;
  final List<KnowledgeFact> knowledge;
  final List<SimulationEvent> recentEvents;
}

/// Builds the single information projection shared by immersive UI and AI.
///
/// Code outside creator-only tools should never assemble an actor prompt from
/// raw world tables. New information-bearing surfaces must be added here first.
class ActorViewService {
  const ActorViewService(this.database);

  final AppDatabase database;

  Future<ActorView> build({
    required String projectId,
    required String actorId,
    int recentEventLimit = 30,
  }) async {
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    final entityRecords = await database.loadEntities(projectId);
    final actorRecord = entityRecords
        .where((record) => record.id == actorId)
        .firstOrNull;
    if (actorRecord == null) throw StateError('沉浸身份不存在');
    final actor = entityFromRecord(actorRecord);
    final knowledge = await database.loadKnowledge(
      projectId: projectId,
      observerId: actorId,
    );
    final knowledgeKeys = knowledge.map((fact) => fact.factKey).toSet();
    final relationRecords = await database.loadRelations(projectId);
    final relations = relationRecords.map(relationFromRecord).toList();
    final visibleRelations = relations
        .where(
          (relation) =>
              relation.visibility == VisibilityLevel.public ||
              relation.sourceId == actorId ||
              relation.targetId == actorId,
        )
        .toList(growable: false);
    final types = await database.loadEntityTypes(projectId);
    final typeById = {
      for (final record in types) record.id: entityTypeFromRecord(record),
    };
    final visibleEntities = <ActorVisibleEntity>[];
    for (final record in entityRecords) {
      final entity = entityFromRecord(record);
      if (entity.id == actorId) {
        visibleEntities.add(
          ActorVisibleEntity(
            id: entity.id,
            typeId: entity.typeId,
            name: entity.name,
            summary: entity.summary,
            values: Map.unmodifiable(entity.values),
            accessTier: DisclosureTier.secret,
          ),
        );
        continue;
      }
      final tier = _relationshipTier(
        actorId: actorId,
        otherId: entity.id,
        relations: relations,
      );
      final canReadSummary = _canRead(
        requiredTier: entity.disclosure.summary,
        relationshipTier: tier,
        explicit: knowledgeKeys.contains('entity:${entity.id}:summary'),
      );
      final fieldDefinitions = typeById[entity.typeId]?.fields ?? const [];
      final values = <String, Object?>{};
      for (final entry in entity.values.entries) {
        final field = fieldDefinitions
            .where((candidate) => candidate.key == entry.key)
            .firstOrNull;
        final requiredTier =
            entity.disclosure.fieldTiers[entry.key] ??
            field?.defaultDisclosure ??
            DisclosureTier.creatorOnly;
        if (_canRead(
          requiredTier: requiredTier,
          relationshipTier: tier,
          explicit: knowledgeKeys.contains(
            'entity:${entity.id}:field:${entry.key}',
          ),
        )) {
          values[entry.key] = entry.value;
        }
      }
      visibleEntities.add(
        ActorVisibleEntity(
          id: entity.id,
          typeId: entity.typeId,
          name: entity.name,
          summary: canReadSummary ? entity.summary : '',
          values: Map.unmodifiable(values),
          accessTier: tier,
        ),
      );
    }

    final documents = await database.loadCanonDocuments(projectId);
    final canonExcerpts = <String>[];
    for (final document in documents.where(
      (item) => item.status == CanonStatus.canon.name,
    )) {
      final disclosure = _documentDisclosure(document.disclosureJson);
      if (disclosure.tier == DisclosureTier.public ||
          disclosure.audienceIds.contains(actorId)) {
        canonExcerpts.add('# ${document.title}\n${document.body}');
      }
    }

    final history = await database.loadBranchHistory(project.currentBranchId);
    final recentEvents = history
        .map(eventFromRecord)
        .where(
          (event) =>
              event.publicNarrative.trim().isNotEmpty ||
              event.actorId == actorId ||
              event.perceptionDeltas.containsKey(actorId),
        )
        .toList(growable: false);
    final boundedEvents = recentEvents
        .skip(
          recentEvents.length > recentEventLimit
              ? recentEvents.length - recentEventLimit
              : 0,
        )
        .toList(growable: false);

    return ActorView(
      actor: actor,
      canonExcerpts: List.unmodifiable(canonExcerpts),
      entities: List.unmodifiable(visibleEntities),
      relations: List.unmodifiable(visibleRelations),
      knowledge: List.unmodifiable(knowledge),
      recentEvents: List.unmodifiable(boundedEvents),
    );
  }

  DisclosureTier _relationshipTier({
    required String actorId,
    required String otherId,
    required List<RelationEdge> relations,
  }) {
    var score = 0.0;
    for (final relation in relations.where(
      (item) =>
          (item.sourceId == actorId && item.targetId == otherId) ||
          (item.sourceId == otherId && item.targetId == actorId),
    )) {
      for (final key in const ['trust', 'affinity', 'closeness', '信任', '亲密度']) {
        final raw = relation.values[key];
        final value = raw is num ? raw.toDouble() : double.tryParse('$raw');
        if (value != null && value > score) score = value;
      }
    }
    if (score >= 70) return DisclosureTier.trusted;
    if (score >= 30) return DisclosureTier.familiar;
    return DisclosureTier.public;
  }

  bool _canRead({
    required DisclosureTier requiredTier,
    required DisclosureTier relationshipTier,
    required bool explicit,
  }) {
    if (requiredTier == DisclosureTier.public) return true;
    if (requiredTier == DisclosureTier.secret) return explicit;
    if (requiredTier == DisclosureTier.creatorOnly) return false;
    return explicit || relationshipTier.index >= requiredTier.index;
  }
}

class _DocumentDisclosure {
  const _DocumentDisclosure({required this.tier, required this.audienceIds});

  final DisclosureTier tier;
  final Set<String> audienceIds;
}

_DocumentDisclosure _documentDisclosure(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<Object?, Object?>) {
      return _DocumentDisclosure(
        tier: enumByName(
          DisclosureTier.values,
          decoded['tier'],
          DisclosureTier.public,
        ),
        audienceIds: (decoded['audienceIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toSet(),
      );
    }
  } on FormatException {
    // Old records are treated as public only when their JSON is unreadable.
  }
  return const _DocumentDisclosure(
    tier: DisclosureTier.public,
    audienceIds: {},
  );
}
