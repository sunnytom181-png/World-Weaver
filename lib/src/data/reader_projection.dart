import 'dart:convert';

import 'app_database.dart';
import '../domain/models.dart';

enum ReaderLensKind { public, omniscient, actor }

class ReaderLens {
  const ReaderLens._(this.kind, this.actorId);

  const ReaderLens.public() : this._(ReaderLensKind.public, null);
  const ReaderLens.omniscient() : this._(ReaderLensKind.omniscient, null);
  const ReaderLens.actor(String actorId)
    : this._(ReaderLensKind.actor, actorId);

  final ReaderLensKind kind;
  final String? actorId;
}

class ReaderProjection {
  const ReaderProjection({
    required this.title,
    required this.description,
    required this.lens,
    required this.sections,
  });

  final String title;
  final String description;
  final ReaderLens lens;
  final List<ReaderSection> sections;

  static ReaderProjection build({
    required ProjectRecord project,
    required ReaderLens lens,
    required List<CanonDocumentRecord> documents,
    required List<WorldEntityRecord> entities,
    required List<RelationRecord> relations,
    required List<WorldMapRecord> maps,
    required List<MapFeatureRecord> mapFeatures,
    required List<WorldEventRecord> events,
    required List<ManuscriptRecord> manuscripts,
    required Map<String, List<ManuscriptSectionRecord>> manuscriptSections,
    List<KnowledgeFact> actorKnowledge = const [],
  }) {
    bool allowed(String disclosureJson, String recordId) {
      if (lens.kind == ReaderLensKind.omniscient) return true;
      final disclosure = _jsonMap(disclosureJson);
      final tier =
          disclosure['tier'] as String? ??
          disclosure['summary'] as String? ??
          'public';
      if (tier == DisclosureTier.public.name) return true;
      if (lens.kind == ReaderLensKind.public) return false;
      final audience = disclosure['audienceIds'];
      if (audience is List<Object?> && audience.contains(lens.actorId)) {
        return true;
      }
      return actorKnowledge.any(
        (fact) =>
            fact.factKey == recordId || fact.factKey.endsWith(':$recordId'),
      );
    }

    final visibleDocuments = documents
        .where((item) => item.status == CanonStatus.canon.name)
        .where((item) => allowed(item.disclosureJson, item.id))
        .toList(growable: false);
    final visibleEntities = entities
        .where((item) => allowed(item.disclosureJson, item.id))
        .toList(growable: false);
    final visibleEntityIds = visibleEntities.map((item) => item.id).toSet();
    final visibleRelations = relations
        .where(
          (item) =>
              item.visibility == VisibilityLevel.public.name ||
              lens.kind == ReaderLensKind.omniscient,
        )
        .where(
          (item) =>
              visibleEntityIds.contains(item.sourceId) &&
              visibleEntityIds.contains(item.targetId),
        )
        .toList(growable: false);
    final entityNames = {
      for (final entity in visibleEntities) entity.id: entity.name,
    };
    final visibleMaps = maps
        .where((item) => allowed(item.disclosureJson, item.id))
        .toList(growable: false);
    final visibleMapIds = visibleMaps.map((item) => item.id).toSet();
    final visibleFeatures = mapFeatures
        .where((item) => visibleMapIds.contains(item.mapId))
        .where((item) => allowed(item.disclosureJson, item.id))
        .toList(growable: false);

    final sections = <ReaderSection>[
      for (final document in visibleDocuments)
        ReaderSection(
          id: document.id,
          kind: 'canon',
          title: document.title,
          markdown: document.body,
          relatedIds: _backlinks(
            document.id,
            relations,
            mapFeatures,
            manuscriptSections,
          ),
        ),
      if (visibleEntities.isNotEmpty)
        ReaderSection(
          id: 'entities',
          kind: 'directory',
          title: '人物与政权',
          markdown: visibleEntities
              .map((entity) => '## ${entity.name}\n\n${entity.summary}')
              .join('\n\n---\n\n'),
          relatedIds: visibleRelations
              .map((item) => item.id)
              .toList(growable: false),
        ),
      if (visibleRelations.isNotEmpty)
        ReaderSection(
          id: 'relations',
          kind: 'directory',
          title: '关系网络',
          markdown: visibleRelations
              .map(
                (relation) =>
                    '- **${entityNames[relation.sourceId] ?? '未知对象'}** '
                    '— ${relation.type} → **${entityNames[relation.targetId] ?? '未知对象'}**',
              )
              .join('\n'),
          relatedIds: visibleRelations
              .map((item) => item.id)
              .toList(growable: false),
        ),
      if (visibleMaps.isNotEmpty)
        ReaderSection(
          id: 'maps',
          kind: 'maps',
          title: '地理与地点',
          markdown: visibleMaps
              .map((map) {
                final features = visibleFeatures
                    .where((feature) => feature.mapId == map.id)
                    .map((feature) => '- ${feature.label}')
                    .join('\n');
                return '## ${map.name}\n\n${features.isEmpty ? '暂时没有公开地点。' : features}';
              })
              .join('\n\n'),
          relatedIds: visibleFeatures
              .map((item) => item.id)
              .toList(growable: false),
        ),
      if (events.any((event) => event.publicNarrative.trim().isNotEmpty))
        ReaderSection(
          id: 'timeline',
          kind: 'timeline',
          title: '公开时间线',
          markdown: events
              .where((event) => event.publicNarrative.trim().isNotEmpty)
              .map(
                (event) =>
                    '### #${event.sequence} ${event.eventType}\n\n${event.publicNarrative}',
              )
              .join('\n\n'),
          relatedIds: events.map((item) => item.id).toList(growable: false),
        ),
      if (lens.kind == ReaderLensKind.omniscient)
        for (final manuscript in manuscripts.where(
          (item) => item.status != 'archived',
        ))
          ReaderSection(
            id: manuscript.id,
            kind: 'manuscript',
            title: manuscript.title,
            markdown: [
              if (manuscript.synopsis.trim().isNotEmpty)
                '> ${manuscript.synopsis}',
              for (final section
                  in manuscriptSections[manuscript.id] ??
                      const <ManuscriptSectionRecord>[])
                '# ${section.title}\n\n${section.bodyMarkdown}',
            ].join('\n\n'),
            relatedIds: (manuscriptSections[manuscript.id] ?? const [])
                .expand((item) => _refIds(item.linkedRefsJson))
                .toSet()
                .toList(growable: false),
          ),
    ];

    return ReaderProjection(
      title: project.name,
      description: project.description,
      lens: lens,
      sections: sections,
    );
  }
}

class ReaderSection {
  const ReaderSection({
    required this.id,
    required this.kind,
    required this.title,
    required this.markdown,
    required this.relatedIds,
  });

  final String id;
  final String kind;
  final String title;
  final String markdown;
  final List<String> relatedIds;
}

List<String> _backlinks(
  String id,
  List<RelationRecord> relations,
  List<MapFeatureRecord> features,
  Map<String, List<ManuscriptSectionRecord>> manuscriptSections,
) {
  return <String>{
    for (final relation in relations)
      if (relation.sourceId == id || relation.targetId == id) relation.id,
    for (final feature in features)
      if (_refIds(feature.linkedRefsJson).contains(id)) feature.id,
    for (final sections in manuscriptSections.values)
      for (final section in sections)
        if (_refIds(section.linkedRefsJson).contains(id)) section.id,
  }.toList(growable: false);
}

List<String> _refIds(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List<Object?>) return const [];
  return decoded
      .whereType<Map<Object?, Object?>>()
      .map((item) => item['id'] ?? item['refId'])
      .whereType<String>()
      .toList(growable: false);
}

Map<String, Object?> _jsonMap(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<Object?, Object?>) return const {};
  return decoded.map((key, value) => MapEntry(key.toString(), value));
}
