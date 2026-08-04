import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import 'workspace_destination.dart';

enum WorldContentKind {
  canon,
  entity,
  relation,
  rule,
  event,
  attachment,
  map,
  manuscript,
}

class WorldContentItem {
  const WorldContentItem({
    required this.kind,
    required this.id,
    required this.title,
    required this.summary,
    required this.updatedAt,
    required this.visibility,
    required this.branchState,
    required this.status,
    required this.targetDestination,
    this.thumbnailAttachmentId,
  });

  final WorldContentKind kind;
  final String id;
  final String title;
  final String summary;
  final DateTime updatedAt;
  final String visibility;
  final String branchState;
  final String status;
  final String? thumbnailAttachmentId;
  final WorkspaceDestinationId targetDestination;

  IconData get icon => switch (kind) {
    WorldContentKind.canon => Icons.menu_book_outlined,
    WorldContentKind.entity => Icons.person_outline,
    WorldContentKind.relation => Icons.polyline_outlined,
    WorldContentKind.rule => Icons.rule_outlined,
    WorldContentKind.event => Icons.bolt_outlined,
    WorldContentKind.attachment => Icons.image_outlined,
    WorldContentKind.map => Icons.map_outlined,
    WorldContentKind.manuscript => Icons.edit_note_outlined,
  };

  String get kindLabel => switch (kind) {
    WorldContentKind.canon => '设定',
    WorldContentKind.entity => '人物与政权',
    WorldContentKind.relation => '关系',
    WorldContentKind.rule => '规则',
    WorldContentKind.event => '事件',
    WorldContentKind.attachment => '资源',
    WorldContentKind.map => '地图',
    WorldContentKind.manuscript => '作品',
  };
}

List<WorldContentItem> buildWorldContentItems({
  required List<CanonDocumentRecord> documents,
  required List<WorldEntityRecord> entities,
  required List<RelationRecord> relations,
  required List<RuleRecord> rules,
  required List<WorldEventRecord> events,
  required List<AttachmentRecord> attachments,
  required List<WorldMapRecord> maps,
  required List<ManuscriptRecord> manuscripts,
  required String currentBranchId,
}) {
  final entityNames = {for (final entity in entities) entity.id: entity.name};
  final items = <WorldContentItem>[
    for (final document in documents)
      WorldContentItem(
        kind: WorldContentKind.canon,
        id: document.id,
        title: document.title,
        summary: _plain(document.body),
        updatedAt: document.updatedAt,
        visibility: _disclosureTier(document.disclosureJson),
        branchState: '当前分支',
        status: document.status,
        targetDestination: WorkspaceDestinationId.create,
      ),
    for (final entity in entities)
      WorldContentItem(
        kind: WorldContentKind.entity,
        id: entity.id,
        title: entity.name,
        summary: _plain(entity.summary),
        updatedAt: entity.updatedAt,
        visibility: _disclosureTier(entity.disclosureJson),
        branchState: '当前分支',
        status: 'active',
        targetDestination: WorkspaceDestinationId.create,
      ),
    for (final relation in relations)
      WorldContentItem(
        kind: WorldContentKind.relation,
        id: relation.id,
        title:
            '${entityNames[relation.sourceId] ?? '未知对象'} · ${relation.type} · ${entityNames[relation.targetId] ?? '未知对象'}',
        summary: '关系会随当前时间线和事件变化',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        visibility: relation.visibility,
        branchState: '当前分支',
        status: 'active',
        targetDestination: WorkspaceDestinationId.create,
      ),
    for (final rule in rules)
      WorldContentItem(
        kind: WorldContentKind.rule,
        id: rule.id,
        title: rule.name,
        summary: rule.enabled ? '已启用的世界规则' : '当前已停用',
        updatedAt: rule.updatedAt,
        visibility: 'creatorOnly',
        branchState: '当前分支',
        status: rule.enabled ? 'enabled' : 'disabled',
        targetDestination: WorkspaceDestinationId.more,
      ),
    for (final event in events)
      WorldContentItem(
        kind: WorldContentKind.event,
        id: event.id,
        title: event.eventType,
        summary: _plain(event.publicNarrative),
        updatedAt: event.createdAt,
        visibility: event.publicNarrative.trim().isEmpty
            ? 'creatorOnly'
            : 'public',
        branchState: event.branchId == currentBranchId ? '当前分支' : '继承事件',
        status: 'committed',
        targetDestination: WorkspaceDestinationId.simulate,
      ),
    for (final attachment in attachments)
      WorldContentItem(
        kind: WorldContentKind.attachment,
        id: attachment.id,
        title: attachment.fileName,
        summary:
            '${attachment.mediaType} · ${_formatBytes(attachment.byteLength)}',
        updatedAt: attachment.createdAt,
        visibility: 'creatorOnly',
        branchState: '世界资源',
        status: 'stored',
        thumbnailAttachmentId: attachment.mediaType.startsWith('image/')
            ? attachment.id
            : null,
        targetDestination: WorkspaceDestinationId.create,
      ),
    for (final map in maps)
      WorldContentItem(
        kind: WorldContentKind.map,
        id: map.id,
        title: map.name,
        summary: '${map.width} × ${map.height} · 活世界地图',
        updatedAt: map.updatedAt,
        visibility: _disclosureTier(map.disclosureJson),
        branchState: '当前分支',
        status: 'active',
        thumbnailAttachmentId: map.baseAttachmentId,
        targetDestination: WorkspaceDestinationId.create,
      ),
    for (final manuscript in manuscripts)
      WorldContentItem(
        kind: WorldContentKind.manuscript,
        id: manuscript.id,
        title: manuscript.title,
        summary: _plain(manuscript.synopsis),
        updatedAt: manuscript.updatedAt,
        visibility: 'creatorOnly',
        branchState: manuscript.sourceBranchId == null ? '跨分支作品' : '引用分支',
        status: manuscript.status,
        targetDestination: WorkspaceDestinationId.create,
      ),
  ];
  items.sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
  return items;
}

String _disclosureTier(String json) {
  final match = RegExp(r'"tier"\s*:\s*"([^"]+)"').firstMatch(json);
  return match?.group(1) ?? 'public';
}

String _plain(String value) {
  final normalized = value
      .replaceAll(RegExp(r'[#>*_`\[\]()]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (normalized.isEmpty) return '暂时还没有摘要';
  return normalized.length <= 88
      ? normalized
      : '${normalized.substring(0, 88)}…';
}

String _formatBytes(int value) {
  if (value < 1024) return '$value B';
  if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KiB';
  return '${(value / (1024 * 1024)).toStringAsFixed(1)} MiB';
}
