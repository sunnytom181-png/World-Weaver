import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import 'world_content.dart';

class WorldHomeMetric {
  const WorldHomeMetric({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;
}

class WorldHomeRelationSummary {
  const WorldHomeRelationSummary({
    required this.name,
    required this.type,
    required this.sentiment,
  });

  final String name;
  final String type;
  final String sentiment;
}

class WorldHomeProjection {
  const WorldHomeProjection({
    required this.projectId,
    required this.name,
    required this.description,
    required this.branchName,
    required this.branchCount,
    required this.latestSequence,
    required this.worldReady,
    required this.activeRunCount,
    required this.waitingInteractionCount,
    required this.entityCount,
    required this.documentCount,
    required this.relationCount,
    required this.mapCount,
    required this.leadEntity,
    required this.leadPortraitBinding,
    required this.leadPortraitAttachment,
    required this.leadEmblemBinding,
    required this.leadEmblemAttachment,
    required this.worldVisualBinding,
    required this.worldVisualAttachment,
    required this.map,
    required this.mapAttachment,
    required this.metrics,
    required this.intelligence,
    required this.relations,
    required this.causalEvents,
    required this.recentContent,
  });

  final String projectId;
  final String name;
  final String description;
  final String branchName;
  final int branchCount;
  final int latestSequence;
  final bool worldReady;
  final int activeRunCount;
  final int waitingInteractionCount;
  final int entityCount;
  final int documentCount;
  final int relationCount;
  final int mapCount;
  final WorldEntity? leadEntity;
  final VisualAssetBindingRecord? leadPortraitBinding;
  final AttachmentRecord? leadPortraitAttachment;
  final VisualAssetBindingRecord? leadEmblemBinding;
  final AttachmentRecord? leadEmblemAttachment;
  final VisualAssetBindingRecord? worldVisualBinding;
  final AttachmentRecord? worldVisualAttachment;
  final WorldMapRecord? map;
  final AttachmentRecord? mapAttachment;
  final List<WorldHomeMetric> metrics;
  final List<String> intelligence;
  final List<WorldHomeRelationSummary> relations;
  final List<String> causalEvents;
  final List<WorldContentItem> recentContent;

  String get leadName => leadEntity?.name ?? name;

  String get leadSummary {
    final value = leadEntity?.summary.trim() ?? '';
    return value.isEmpty ? description : value;
  }

  String get statusLabel {
    if (activeRunCount > 0) return '推演进行中';
    if (waitingInteractionCount > 0) return '等待协商回应';
    return worldReady ? '世界运行稳定' : '等待继续完善';
  }

  static WorldHomeProjection build({
    required ProjectRecord? project,
    required List<BranchRecord> branches,
    required List<WorldEntityRecord> entities,
    required List<RelationRecord> relationRecords,
    required List<WorldEventRecord> events,
    required List<WorldMapRecord> maps,
    required List<AttachmentRecord> attachments,
    required List<VisualAssetBindingRecord> visualBindings,
    required List<WorldContentItem> contents,
    required int activeRunCount,
    required int waitingInteractionCount,
    required int documentCount,
  }) {
    final projectId = project?.id ?? '';
    final currentBranch = branches
        .where((item) => item.id == project?.currentBranchId)
        .firstOrNull;
    final entityModels = entities.map(entityFromRecord).toList(growable: false);
    final entityById = {for (final entity in entityModels) entity.id: entity};

    const portraitSlots = {
      'portrait',
      'rulerPortrait',
      'fullBody',
      'alternatePortrait',
      'graphAvatar',
    };
    final portraitBindings = visualBindings
        .where(
          (binding) =>
              binding.ownerKind == AttachmentOwnerKind.entity.name &&
              binding.ownerId != null &&
              portraitSlots.contains(binding.slot),
        )
        .toList(growable: false);
    final leadId =
        portraitBindings.firstOrNull?.ownerId ?? entityModels.firstOrNull?.id;
    final leadEntity = leadId == null ? null : entityById[leadId];
    final portraitBinding = portraitBindings
        .where((binding) => binding.ownerId == leadId)
        .firstOrNull;
    final emblemBinding = visualBindings
        .where(
          (binding) =>
              binding.ownerKind == AttachmentOwnerKind.entity.name &&
              binding.ownerId == leadId &&
              {'emblem', 'flag'}.contains(binding.slot),
        )
        .firstOrNull;
    final worldVisualBinding = visualBindings
        .where(
          (binding) =>
              binding.ownerKind == AttachmentOwnerKind.project.name &&
              binding.ownerId == null &&
              {
                'worldBackground',
                'cover',
                'loadingArtwork',
              }.contains(binding.slot),
        )
        .firstOrNull;
    AttachmentRecord? attachmentFor(VisualAssetBindingRecord? binding) {
      if (binding == null) return null;
      final id = binding.derivedAttachmentId ?? binding.sourceAttachmentId;
      return attachments.where((item) => item.id == id).firstOrNull;
    }

    final map = maps.firstOrNull;
    final mapAttachment = map?.baseAttachmentId == null
        ? null
        : attachments
              .where((item) => item.id == map!.baseAttachmentId)
              .firstOrNull;
    final numericValues =
        leadEntity?.values.entries
            .where((entry) => entry.value is num)
            .take(4)
            .map(
              (entry) => WorldHomeMetric(
                label: entry.key,
                value: _formatMetric(entry.value as num),
                detail: '当前分支',
              ),
            )
            .toList(growable: false) ??
        const <WorldHomeMetric>[];
    final fallbackMetrics = <WorldHomeMetric>[
      WorldHomeMetric(
        label: '正式事件',
        value: '${events.length}',
        detail: events.isEmpty ? '尚未开始' : '事件 #${events.last.sequence}',
      ),
      WorldHomeMetric(
        label: '人物与政权',
        value: '${entities.length}',
        detail: '世界行动者',
      ),
      WorldHomeMetric(
        label: '关系网络',
        value: '${relationRecords.length}',
        detail: '已确认关系',
      ),
      WorldHomeMetric(
        label: '时间分支',
        value: '${branches.length}',
        detail: currentBranch?.name ?? '主时间线',
      ),
    ];
    final metrics = <WorldHomeMetric>[
      ...numericValues,
      ...fallbackMetrics,
    ].take(4).toList(growable: false);

    final relationModels = relationRecords.map(relationFromRecord);
    final relationSummaries = relationModels
        .where(
          (relation) =>
              leadId == null ||
              relation.sourceId == leadId ||
              relation.targetId == leadId,
        )
        .take(5)
        .map((relation) {
          final otherId = relation.sourceId == leadId
              ? relation.targetId
              : relation.sourceId;
          final type = relation.type.trim().isEmpty ? '关系' : relation.type;
          return WorldHomeRelationSummary(
            name: entityById[otherId]?.name ?? '未命名行动者',
            type: type,
            sentiment: _sentiment(type),
          );
        })
        .toList(growable: false);
    final intelligence = events.reversed
        .map((event) {
          final narrative = event.publicNarrative.trim();
          return narrative.isEmpty ? _eventLabel(event.eventType) : narrative;
        })
        .where((item) => item.isNotEmpty)
        .take(3)
        .toList(growable: false);
    final causalEvents = events.reversed
        .take(6)
        .toList(growable: false)
        .reversed
        .map((event) {
          final narrative = event.publicNarrative.trim();
          return narrative.isEmpty ? _eventLabel(event.eventType) : narrative;
        })
        .toList(growable: false);
    final worldReady =
        entities.length >= 2 || events.length > 2 || maps.isNotEmpty;

    return WorldHomeProjection(
      projectId: projectId,
      name: project?.name ?? '未命名世界',
      description: project?.description.trim().isNotEmpty == true
          ? project!.description
          : '这个世界正在等待第一段历史。补充设定与行动者，然后让它开始演化。',
      branchName: currentBranch?.name ?? '主时间线',
      branchCount: branches.length,
      latestSequence: events.lastOrNull?.sequence ?? 0,
      worldReady: worldReady,
      activeRunCount: activeRunCount,
      waitingInteractionCount: waitingInteractionCount,
      entityCount: entities.length,
      documentCount: documentCount,
      relationCount: relationRecords.length,
      mapCount: maps.length,
      leadEntity: leadEntity,
      leadPortraitBinding: portraitBinding,
      leadPortraitAttachment: attachmentFor(portraitBinding),
      leadEmblemBinding: emblemBinding,
      leadEmblemAttachment: attachmentFor(emblemBinding),
      worldVisualBinding: worldVisualBinding,
      worldVisualAttachment: attachmentFor(worldVisualBinding),
      map: map,
      mapAttachment: mapAttachment,
      metrics: metrics,
      intelligence: intelligence,
      relations: relationSummaries,
      causalEvents: causalEvents,
      recentContent: contents.take(6).toList(growable: false),
    );
  }

  static String _formatMetric(num value) {
    if (value is int || value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _eventLabel(String eventType) {
    final normalized = eventType.replaceAll('.', ' · ').trim();
    return normalized.isEmpty ? '未命名事件' : normalized;
  }

  static String _sentiment(String type) {
    final value = type.toLowerCase();
    if (value.contains('敌') ||
        value.contains('反') ||
        value.contains('hostile')) {
      return '紧张';
    }
    if (value.contains('盟') ||
        value.contains('友') ||
        value.contains('support')) {
      return '支持';
    }
    return '观察';
  }
}
