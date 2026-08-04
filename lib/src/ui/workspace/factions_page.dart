import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../factions/faction_schema.dart';
import '../../simulation/model_request_coordinator.dart';
import '../../state/providers.dart';
import '../../worldbuilding/faction_assistant.dart';
import '../motion.dart';

class FactionsPage extends ConsumerWidget {
  const FactionsPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(entityTypesProvider(projectId));
    final entities = ref.watch(entitiesProvider(projectId));
    final providerProfiles =
        ref.watch(providerProfilesProvider).value ??
        const <ProviderProfileRecord>[];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width >= 700 ? 520 : 280,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      '阵营与派系',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    const AppText('先建立大阵营，再按需要添加下级派系。人物和政权可以同时属于多个阵营。'),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _editFaction(
                  context,
                  ref,
                  allEntities: entities.value ?? const <WorldEntityRecord>[],
                  typeRecords: types.value ?? const <EntityTypeRecord>[],
                ),
                icon: const Icon(Icons.add),
                label: const AppText('新建大阵营'),
              ),
              FilledButton.tonalIcon(
                onPressed: providerProfiles.isEmpty
                    ? null
                    : () => _generateFactions(context, ref, providerProfiles),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const AppText('AI 规划阵营树'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: entities.when(
              data: (allEntities) {
                final typeRecords = types.value ?? const <EntityTypeRecord>[];
                final factionTypeIds = typeRecords
                    .where((type) => type.name == factionTypeName)
                    .map((type) => type.id)
                    .toSet();
                final factions = allEntities
                    .where((entity) => factionTypeIds.contains(entity.typeId))
                    .toList(growable: false);
                final members = allEntities
                    .where((entity) => !factionTypeIds.contains(entity.typeId))
                    .toList(growable: false);
                if (factions.isEmpty) {
                  return _FactionEmpty(
                    onCreate: () => _editFaction(
                      context,
                      ref,
                      allEntities: allEntities,
                      typeRecords: typeRecords,
                    ),
                  );
                }
                final roots = _orderedFactionTree(factions);
                return AnimatedSwitcher(
                  duration: AppMotion.standard,
                  child: ListView.separated(
                    key: ValueKey(factions.length),
                    itemCount: roots.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _FactionBranch(
                      node: roots[index],
                      members: members,
                      onAddChild: (parentId) => _editFaction(
                        context,
                        ref,
                        allEntities: allEntities,
                        typeRecords: typeRecords,
                        parentId: parentId,
                      ),
                      onEdit: (record) => _editFaction(
                        context,
                        ref,
                        allEntities: allEntities,
                        typeRecords: typeRecords,
                        record: record,
                      ),
                      onDelete: (record) =>
                          _deleteFaction(context, ref, record),
                      onEnrich: (record) => _generateFactions(
                        context,
                        ref,
                        providerProfiles,
                        enrichTarget: record,
                      ),
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: AppText('读取阵营失败：$error')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateFactions(
    BuildContext context,
    WidgetRef ref,
    List<ProviderProfileRecord> profiles, {
    WorldEntityRecord? enrichTarget,
  }) async {
    final brief = TextEditingController(
      text: enrichTarget == null
          ? ''
          : '只丰富“${enrichTarget.name}”的起源、理念、组织、利益、内部争议、资源、秘密与剧情钩子。',
    );
    var profileId = profiles.first.id;
    var running = false;
    var applying = false;
    FactionProposal? proposal;
    var selected = <int>{};
    ModelOperationHandle? operation;
    final result = await showDialog<FactionApplySummary>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> generate() async {
            setDialogState(() => running = true);
            operation = ref
                .read(modelRequestCoordinatorProvider)
                .begin('AI 阵营规划');
            try {
              final generated =
                  await FactionAssistant(
                    database: ref.read(databaseProvider),
                    credentials: ref.read(credentialStoreProvider),
                  ).generate(
                    projectId: projectId,
                    providerProfileId: profileId,
                    brief: brief.text,
                    enrichFactionId: enrichTarget?.id,
                    cancellation: operation!.cancellation,
                  );
              if (!context.mounted) return;
              setDialogState(() {
                proposal = generated;
                selected = {
                  for (var i = 0; i < generated.factions.length; i++) i,
                };
              });
            } on Object catch (error) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: AppText(error.toString())));
              }
            } finally {
              operation?.complete();
              operation = null;
              if (context.mounted) setDialogState(() => running = false);
            }
          }

          Future<void> apply() async {
            final current = proposal;
            if (current == null || selected.isEmpty) return;
            setDialogState(() => applying = true);
            try {
              final summary =
                  await FactionAssistant(
                    database: ref.read(databaseProvider),
                    credentials: ref.read(credentialStoreProvider),
                  ).apply(
                    projectId: projectId,
                    proposal: current,
                    selectedIndexes: selected,
                    enrichExistingNames: {
                      if (enrichTarget != null)
                        enrichTarget.name.trim().toLowerCase(),
                    },
                  );
              if (context.mounted) Navigator.pop(dialogContext, summary);
            } on Object catch (error) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: AppText(error.toString())));
                setDialogState(() => applying = false);
              }
            }
          }

          final current = proposal;
          return AlertDialog(
            title: AppText(
              current == null
                  ? enrichTarget == null
                        ? 'AI 规划阵营树'
                        : 'AI 丰富 ${enrichTarget.name}'
                  : '审核阵营与下级派系',
            ),
            content: SizedBox(
              width: 760,
              height: 620,
              child: current == null
                  ? Column(
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: AppText(
                            'AI 会依据现有世界设定规划大阵营、下级派系，并建议已有政权或角色的归属。结果仍需你确认。',
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: profileId,
                          decoration: InputDecoration(
                            labelText: appText(context, '使用模型'),
                          ),
                          items: profiles
                              .map(
                                (profile) => DropdownMenuItem(
                                  value: profile.id,
                                  child: AppText(
                                    '${profile.name} · ${profile.defaultModel}',
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: running
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setDialogState(() => profileId = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: TextField(
                            controller: brief,
                            expands: true,
                            maxLines: null,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: InputDecoration(
                              labelText: appText(context, '补充要求（可留空）'),
                              hintText: appText(
                                context,
                                '例如：至少有三个跨国大阵营，每个阵营包含两到三个内部派系。',
                              ),
                              alignLabelWithHint: true,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      children: [
                        AppText(current.summary),
                        const SizedBox(height: 12),
                        for (
                          var index = 0;
                          index < current.factions.length;
                          index++
                        )
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: selected.contains(index),
                            title: AppText(
                              '${current.factions[index].parentKey == null ? '大阵营' : '下级派系'}'
                              ' · ${current.factions[index].name}',
                            ),
                            subtitle: AppText(
                              '${current.factions[index].summary}\n'
                              '建议成员：${current.factions[index].memberNames.isEmpty ? '暂无' : current.factions[index].memberNames.join('、')}',
                              maxLines: 8,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onChanged: applying
                                ? null
                                : (checked) {
                                    setDialogState(() {
                                      if (checked == true) {
                                        selected.add(index);
                                        var parentKey =
                                            current.factions[index].parentKey;
                                        while (parentKey != null) {
                                          final parentIndex = current.factions
                                              .indexWhere(
                                                (item) => item.key == parentKey,
                                              );
                                          if (parentIndex < 0) break;
                                          selected.add(parentIndex);
                                          parentKey = current
                                              .factions[parentIndex]
                                              .parentKey;
                                        }
                                      } else {
                                        final removedKey =
                                            current.factions[index].key;
                                        selected.removeWhere(
                                          (candidate) =>
                                              candidate == index ||
                                              current
                                                      .factions[candidate]
                                                      .parentKey ==
                                                  removedKey,
                                        );
                                      }
                                    });
                                  },
                          ),
                      ],
                    ),
            ),
            actions: [
              TextButton(
                onPressed: running || applying
                    ? () => operation?.cancel()
                    : current == null
                    ? () => Navigator.pop(dialogContext)
                    : () => setDialogState(() => proposal = null),
                child: AppText(
                  running
                      ? '取消生成'
                      : current == null
                      ? '关闭'
                      : '返回修改',
                ),
              ),
              FilledButton.icon(
                onPressed: running || applying
                    ? null
                    : current == null
                    ? generate
                    : selected.isEmpty
                    ? null
                    : apply,
                icon: running || applying
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined),
                label: AppText(current == null ? '生成阵营草案' : '审核通过并加入世界'),
              ),
            ],
          );
        },
      ),
    );
    brief.dispose();
    operation?.complete();
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            '已加入 ${result.factionCount} 个阵营 / 派系，'
            '写入 ${result.membershipCount} 条成员归属。',
          ),
        ),
      );
    }
  }

  Future<void> _editFaction(
    BuildContext context,
    WidgetRef ref, {
    required List<WorldEntityRecord> allEntities,
    required List<EntityTypeRecord> typeRecords,
    WorldEntityRecord? record,
    String? parentId,
  }) async {
    final factionTypeIds = typeRecords
        .where((type) => type.name == factionTypeName)
        .map((type) => type.id)
        .toSet();
    final factions = allEntities
        .where((entity) => factionTypeIds.contains(entity.typeId))
        .toList(growable: false);
    final existing = record == null ? null : entityFromRecord(record);
    final name = TextEditingController(text: existing?.name ?? '');
    final summary = TextEditingController(text: existing?.summary ?? '');
    var selectedParentId = existing == null
        ? parentId
        : factionParentIdFromValues(existing.values);
    final storedLevel = existing?.values[factionLevelKey];
    var level = storedLevel is String
        ? storedLevel
        : (selectedParentId == null ? 'camp' : 'faction');
    final excludedParentIds = record == null
        ? const <String>{}
        : <String>{record.id, ..._descendantIds(record.id, factions)};
    final parentOptions = factions
        .where((item) => !excludedParentIds.contains(item.id))
        .toList(growable: false);

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText(existing == null ? '新建阵营' : '编辑 ${existing.name}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: appText(context, '名称'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: summary,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: appText(context, '简介'),
                      hintText: appText(context, '它为何存在，成员通常认同什么？'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    key: ValueKey(selectedParentId),
                    initialValue: selectedParentId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: appText(context, '上级阵营'),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: AppText('无，作为顶层阵营'),
                      ),
                      ...parentOptions.map(
                        (item) => DropdownMenuItem<String?>(
                          value: item.id,
                          child: AppText(item.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        selectedParentId = value;
                        if (value != null) level = 'faction';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey(level),
                    initialValue: level,
                    decoration: InputDecoration(
                      labelText: appText(context, '层级称呼'),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'camp', child: AppText('大阵营')),
                      DropdownMenuItem(value: 'faction', child: AppText('派系')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => level = value);
                      }
                    },
                  ),
                  if (selectedParentId != null) ...[
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: AppText('有上级的条目会显示在对应阵营下方。'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const AppText('保存'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;

    final database = ref.read(databaseProvider);
    final factionType = typeRecords
        .where((type) => type.name == factionTypeName)
        .firstOrNull;
    final typeId = factionType?.id ?? const Uuid().v4();
    final entityId = existing?.id ?? const Uuid().v4();
    final values = Map<String, Object?>.from(existing?.values ?? const {})
      ..[factionLevelKey] = level;
    if (selectedParentId == null) {
      values.remove(factionParentIdKey);
    } else {
      values[factionParentIdKey] = selectedParentId;
    }
    await database.transaction(() async {
      if (factionType == null) {
        await database.commitEntityType(
          EntityTypeDefinition(
            id: typeId,
            projectId: projectId,
            name: factionTypeName,
            icon: 'account_tree',
            description: factionTypeDescription,
            fields: const [],
          ),
        );
      }
      await database.commitEntityChange(
        WorldEntity(
          id: entityId,
          projectId: projectId,
          typeId: typeId,
          name: name.text.trim(),
          summary: summary.text.trim(),
          values: values,
          tags: existing?.tags ?? const {},
          seat:
              existing?.seat ?? const AgentSeat(mode: ControllerMode.inactive),
        ),
        eventType: existing == null ? 'faction.created' : 'faction.updated',
      );
    });
  }

  Future<void> _deleteFaction(
    BuildContext context,
    WidgetRef ref,
    WorldEntityRecord record,
  ) async {
    final entity = entityFromRecord(record);
    var matches = false;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          icon: Icon(
            Icons.warning_amber_rounded,
            color: Theme.of(context).colorScheme.error,
          ),
          title: AppText('删除阵营“${entity.name}”？'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText('删除后会清理成员归属、上下级引用和相关关系；历史事件仍会保留。'),
                const SizedBox(height: 14),
                AppText('请输入完整名称“${entity.name}”确认删除。'),
                const SizedBox(height: 10),
                TextField(
                  autofocus: true,
                  onChanged: (value) =>
                      setDialogState(() => matches = value == entity.name),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: matches
                  ? () => Navigator.pop(dialogContext, true)
                  : null,
              child: const AppText('永久删除'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    ref.read(modelRequestCoordinatorProvider).cancelAll();
    try {
      await ref
          .read(databaseProvider)
          .deleteEntity(projectId: projectId, entityId: entity.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText('已删除阵营 ${entity.name}')));
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText('删除失败：$error')));
      }
    }
  }
}

class _FactionNode {
  const _FactionNode({required this.record, required this.children});

  final WorldEntityRecord record;
  final List<_FactionNode> children;
}

List<_FactionNode> _orderedFactionTree(List<WorldEntityRecord> factions) {
  final byId = {for (final faction in factions) faction.id: faction};
  final childrenByParent = <String, List<WorldEntityRecord>>{};
  final roots = <WorldEntityRecord>[];
  for (final faction in factions) {
    final parentId = factionParentIdFromValues(
      entityFromRecord(faction).values,
    );
    if (parentId == null ||
        parentId == faction.id ||
        !byId.containsKey(parentId)) {
      roots.add(faction);
    } else {
      childrenByParent.putIfAbsent(parentId, () => []).add(faction);
    }
  }
  void sortRecords(List<WorldEntityRecord> items) {
    items.sort((a, b) => a.name.compareTo(b.name));
  }

  sortRecords(roots);
  for (final children in childrenByParent.values) {
    sortRecords(children);
  }
  final visited = <String>{};
  _FactionNode buildNode(WorldEntityRecord record) {
    visited.add(record.id);
    final children = (childrenByParent[record.id] ?? const [])
        .where((item) => !visited.contains(item.id))
        .map(buildNode)
        .toList(growable: false);
    return _FactionNode(record: record, children: children);
  }

  final nodes = roots.map(buildNode).toList();
  for (final faction in factions) {
    if (!visited.contains(faction.id)) nodes.add(buildNode(faction));
  }
  return nodes;
}

Set<String> _descendantIds(String rootId, List<WorldEntityRecord> factions) {
  final childrenByParent = <String, List<String>>{};
  for (final faction in factions) {
    final parentId = factionParentIdFromValues(
      entityFromRecord(faction).values,
    );
    if (parentId != null) {
      childrenByParent.putIfAbsent(parentId, () => []).add(faction.id);
    }
  }
  final descendants = <String>{};
  void visit(String id) {
    for (final child in childrenByParent[id] ?? const <String>[]) {
      if (descendants.add(child)) visit(child);
    }
  }

  visit(rootId);
  return descendants;
}

class _FactionBranch extends StatelessWidget {
  const _FactionBranch({
    required this.node,
    required this.members,
    required this.onAddChild,
    required this.onEdit,
    required this.onDelete,
    required this.onEnrich,
    this.depth = 0,
  });

  final _FactionNode node;
  final List<WorldEntityRecord> members;
  final ValueChanged<String> onAddChild;
  final ValueChanged<WorldEntityRecord> onEdit;
  final ValueChanged<WorldEntityRecord> onDelete;
  final ValueChanged<WorldEntityRecord> onEnrich;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final faction = entityFromRecord(node.record);
    final levelLabel = faction.values[factionLevelKey] == 'faction'
        ? '派系'
        : '大阵营';
    final directMembers = members
        .where(
          (member) => factionIdsFromValues(
            entityFromRecord(member).values,
          ).contains(faction.id),
        )
        .toList(growable: false);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(left: depth * 22.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: AppMotion.fast,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: depth == 0
                  ? colors.surfaceContainerLow
                  : colors.surfaceContainerLowest,
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: depth == 0
                      ? colors.primaryContainer
                      : colors.secondaryContainer,
                  child: Icon(
                    depth == 0 ? Icons.public : Icons.call_split,
                    color: depth == 0
                        ? colors.onPrimaryContainer
                        : colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppText(
                              faction.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: AppText(levelLabel),
                          ),
                        ],
                      ),
                      if (faction.summary.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        AppText(
                          faction.summary,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (directMembers.isEmpty)
                            AppText(
                              '暂无直属成员',
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          else
                            for (final member in directMembers.take(8))
                              Chip(
                                visualDensity: VisualDensity.compact,
                                avatar: const Icon(
                                  Icons.person_outline,
                                  size: 16,
                                ),
                                label: AppText(member.name),
                              ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: appText(context, '阵营操作'),
                  onSelected: (value) {
                    if (value == 'child') {
                      onAddChild(node.record.id);
                    } else if (value == 'edit') {
                      onEdit(node.record);
                    } else if (value == 'delete') {
                      onDelete(node.record);
                    } else if (value == 'enrich') {
                      onEnrich(node.record);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'child',
                      child: AppText('添加下级派系'),
                    ),
                    const PopupMenuItem(value: 'edit', child: AppText('编辑')),
                    const PopupMenuItem(
                      value: 'enrich',
                      child: AppText('AI 丰富资料'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: AppText(
                        '删除',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (node.children.isNotEmpty) ...[
            const SizedBox(height: 9),
            for (final child in node.children) ...[
              _FactionBranch(
                node: child,
                members: members,
                onAddChild: onAddChild,
                onEdit: onEdit,
                onDelete: onDelete,
                onEnrich: onEnrich,
                depth: depth + 1,
              ),
              const SizedBox(height: 9),
            ],
          ],
        ],
      ),
    );
  }
}

class _FactionEmpty extends StatelessWidget {
  const _FactionEmpty({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_tree_outlined, size: 44),
                const SizedBox(height: 14),
                AppText(
                  '先建一个大阵营',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const AppText(
                  '例如帝国、联盟或宗教共同体。之后可以在它下面继续拆分军方、贵族、地方派和其他小派系。',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add),
                  label: const AppText('新建大阵营'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
