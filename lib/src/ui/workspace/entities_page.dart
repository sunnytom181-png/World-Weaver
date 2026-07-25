import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import '../../worldbuilding/worldbuilding_assistant.dart';
import '../entity_relation_graph.dart';
import '../relation_editor_dialog.dart';
import '../worldbuilding_assistant_dialog.dart';

class EntitiesPage extends ConsumerWidget {
  const EntitiesPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(entityTypesProvider(projectId));
    final entities = ref.watch(entitiesProvider(projectId));
    final relations = ref.watch(relationsProvider(projectId));
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width >= 650 ? 420 : 260,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '实体与席位',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text('人物、组织和国家使用同一种可扩展实体结构。'),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _createType(context, ref),
                icon: const Icon(Icons.schema_outlined),
                label: const Text('实体类型'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => WorldbuildingAssistantDialog(
                    projectId: projectId,
                    initialFocus: WorldbuildingFocus.governments,
                  ),
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('AI 生成政权 / 角色'),
              ),
              FilledButton.icon(
                onPressed: () {
                  final values = types.value ?? const <EntityTypeRecord>[];
                  _createEntity(context, ref, values);
                },
                icon: const Icon(Icons.add),
                label: const Text('新建实体'),
              ),
              FilledButton.tonalIcon(
                onPressed:
                    (entities.value ?? const <WorldEntityRecord>[]).length < 2
                    ? null
                    : () => _editRelation(
                        context,
                        (entities.value ?? const <WorldEntityRecord>[])
                            .map(entityFromRecord)
                            .toList(growable: false),
                      ),
                icon: const Icon(Icons.share_outlined),
                label: const Text('新建关系'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: entities.when(
              data: (items) {
                if (items.isEmpty) {
                  return _EntityEmpty(
                    hasTypes: (types.value ?? const []).isNotEmpty,
                    onCreateType: () => _createType(context, ref),
                    onCreateEntity: () => _createEntity(
                      context,
                      ref,
                      types.value ?? const <EntityTypeRecord>[],
                    ),
                  );
                }
                final typeMap = {
                  for (final type in types.value ?? const <EntityTypeRecord>[])
                    type.id: type,
                };
                final entityModels = items
                    .map(entityFromRecord)
                    .toList(growable: false);
                final relationModels =
                    (relations.value ?? const <RelationRecord>[])
                        .map(relationFromRecord)
                        .toList(growable: false);
                return DefaultTabController(
                  length: 3,
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: TabBar(
                          isScrollable: true,
                          tabs: [
                            Tab(icon: Icon(Icons.grid_view), text: '卡片'),
                            Tab(icon: Icon(Icons.view_list), text: '列表'),
                            Tab(icon: Icon(Icons.hub_outlined), text: '关系图'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: TabBarView(
                          children: [
                            GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 360,
                                    mainAxisExtent: 230,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                final record = items[index];
                                return _EntityCard(
                                  record: record,
                                  typeName:
                                      typeMap[record.typeId]?.name ?? '未知类型',
                                  onTap: () => _showEntity(
                                    context,
                                    ref,
                                    record,
                                    typeMap[record.typeId],
                                  ),
                                );
                              },
                            ),
                            ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final record = items[index];
                                final entity = entityModels[index];
                                final relationCount = relationModels
                                    .where(
                                      (relation) =>
                                          relation.sourceId == record.id ||
                                          relation.targetId == record.id,
                                    )
                                    .length;
                                return Card(
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      child: Text(entity.name.characters.first),
                                    ),
                                    title: Text(entity.name),
                                    subtitle: Text(
                                      '${typeMap[record.typeId]?.name ?? '未知类型'}'
                                      ' · $relationCount 条关系'
                                      '${entity.summary.isEmpty ? '' : '\n${entity.summary}'}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => _showEntity(
                                      context,
                                      ref,
                                      record,
                                      typeMap[record.typeId],
                                    ),
                                  ),
                                );
                              },
                            ),
                            EntityRelationGraph(
                              entities: entityModels,
                              relations: relationModels,
                              onEntityTap: (entity) {
                                final record = items.firstWhere(
                                  (item) => item.id == entity.id,
                                );
                                _showEntity(
                                  context,
                                  ref,
                                  record,
                                  typeMap[record.typeId],
                                );
                              },
                              onRelationTap: (relation) => _editRelation(
                                context,
                                entityModels,
                                relation: relation,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(error.toString())),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createType(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final description = TextEditingController();
    final fields = <_DraftField>[
      _DraftField(
        keyController: TextEditingController(text: 'influence'),
        labelController: TextEditingController(text: '影响力'),
        kind: FieldKind.number,
      ),
    ];
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('创建实体类型'),
          content: SizedBox(
            width: 660,
            height: 540,
            child: Column(
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: '类型名称',
                    hintText: '人物、组织、政权、国家……',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: '说明'),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      '字段',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        setDialogState(() {
                          fields.add(
                            _DraftField(
                              keyController: TextEditingController(),
                              labelController: TextEditingController(),
                            ),
                          );
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('添加字段'),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: fields.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final field = fields[index];
                      return Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: field.keyController,
                              decoration: const InputDecoration(
                                labelText: '字段键',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: field.labelController,
                              decoration: const InputDecoration(
                                labelText: '显示名称',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<FieldKind>(
                              initialValue: field.kind,
                              decoration: const InputDecoration(
                                labelText: '类型',
                              ),
                              items: FieldKind.values
                                  .map(
                                    (kind) => DropdownMenuItem(
                                      value: kind,
                                      child: Text(_fieldKindLabel(kind)),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (value) {
                                if (value != null) field.kind = value;
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: '移除字段',
                            onPressed: fields.length == 1
                                ? null
                                : () {
                                    setDialogState(() {
                                      fields.removeAt(index);
                                    });
                                  },
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('创建'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    final definition = EntityTypeDefinition(
      id: const Uuid().v4(),
      projectId: projectId,
      name: name.text.trim(),
      icon: 'category',
      description: description.text.trim(),
      fields: fields
          .where((field) => field.keyController.text.trim().isNotEmpty)
          .map(
            (field) => EntityFieldDefinition(
              key: field.keyController.text.trim(),
              label: field.labelController.text.trim().isEmpty
                  ? field.keyController.text.trim()
                  : field.labelController.text.trim(),
              kind: field.kind,
            ),
          )
          .toList(growable: false),
    );
    await ref.read(databaseProvider).commitEntityType(definition);
  }

  Future<void> _editRelation(
    BuildContext context,
    List<WorldEntity> entities, {
    RelationEdge? relation,
  }) async {
    if (entities.length < 2) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('至少需要两个实体才能创建关系')));
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => RelationEditorDialog(
        projectId: projectId,
        entities: entities,
        initialRelation: relation,
      ),
    );
  }

  Future<void> _createEntity(
    BuildContext context,
    WidgetRef ref,
    List<EntityTypeRecord> types,
  ) async {
    if (types.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先创建一种实体类型')));
      return;
    }
    var typeId = types.first.id;
    var mode = ControllerMode.aiAssist;
    final name = TextEditingController();
    final summary = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('新建实体'),
          content: SizedBox(
            width: 540,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: typeId,
                  decoration: const InputDecoration(labelText: '实体类型'),
                  items: types
                      .map(
                        (type) => DropdownMenuItem(
                          value: type.id,
                          child: Text(type.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => typeId = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: '名称'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: summary,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: '简介'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ControllerMode>(
                  initialValue: mode,
                  decoration: const InputDecoration(labelText: '初始控制方式'),
                  items: ControllerMode.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(_controllerLabel(value)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => mode = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('创建'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    await ref
        .read(databaseProvider)
        .commitEntityChange(
          WorldEntity(
            id: const Uuid().v4(),
            projectId: projectId,
            typeId: typeId,
            name: name.text.trim(),
            summary: summary.text.trim(),
            values: const {},
            tags: const {},
            seat: AgentSeat(mode: mode),
          ),
          eventType: 'entity.created',
        );
  }

  Future<void> _showEntity(
    BuildContext context,
    WidgetRef ref,
    WorldEntityRecord record,
    EntityTypeRecord? typeRecord,
  ) async {
    final entity = entityFromRecord(record);
    final shouldEdit = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entity.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(entity.summary.isEmpty ? '暂无简介' : entity.summary),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.smart_toy_outlined, size: 18),
                    label: Text(_controllerLabel(entity.seat.mode)),
                  ),
                  for (final tag in entity.tags) Chip(label: Text(tag)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('状态字段', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(entity.values.isEmpty ? '尚未填写状态字段' : '${entity.values}'),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.pop(sheetContext, true);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('编辑实体'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (shouldEdit == true && context.mounted) {
      await _editEntity(context, ref, entity, typeRecord);
    }
  }

  Future<void> _editEntity(
    BuildContext context,
    WidgetRef ref,
    WorldEntity entity,
    EntityTypeRecord? typeRecord,
  ) async {
    final definition = typeRecord == null
        ? null
        : entityTypeFromRecord(typeRecord);
    final fields = definition?.fields ?? const <EntityFieldDefinition>[];
    final name = TextEditingController(text: entity.name);
    final summary = TextEditingController(text: entity.summary);
    final sortedTags = entity.tags.toList(growable: false)..sort();
    final tags = TextEditingController(text: sortedTags.join('，'));
    final textValues = <String, TextEditingController>{};
    final booleanValues = <String, bool>{};
    final enumValues = <String, String?>{};
    for (final field in fields) {
      final value = entity.values[field.key];
      if (field.kind == FieldKind.boolean) {
        booleanValues[field.key] = value == true;
      } else if (field.kind == FieldKind.enumeration &&
          field.options.isNotEmpty) {
        final current = value?.toString();
        enumValues[field.key] = field.options.contains(current)
            ? current
            : null;
      } else {
        textValues[field.key] = TextEditingController(
          text: value is List<Object?>
              ? value.join('，')
              : value?.toString() ?? '',
        );
      }
    }

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('编辑实体 · ${entity.name}'),
          content: SizedBox(
            width: 640,
            height: 620,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: '名称'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: summary,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: '简介'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tags,
                    decoration: const InputDecoration(
                      labelText: '标签',
                      helperText: '使用逗号或换行分隔',
                    ),
                  ),
                  if (fields.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 6),
                    for (final field in fields) ...[
                      if (field.kind == FieldKind.boolean)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(field.label),
                          subtitle: field.description.isEmpty
                              ? null
                              : Text(field.description),
                          value: booleanValues[field.key] ?? false,
                          onChanged: (value) {
                            setDialogState(
                              () => booleanValues[field.key] = value,
                            );
                          },
                        )
                      else if (field.kind == FieldKind.enumeration &&
                          field.options.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: enumValues[field.key],
                          decoration: InputDecoration(
                            labelText: field.label,
                            helperText: field.description.isEmpty
                                ? null
                                : field.description,
                          ),
                          items: field.options
                              .map(
                                (option) => DropdownMenuItem(
                                  value: option,
                                  child: Text(option),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            setDialogState(() => enumValues[field.key] = value);
                          },
                        )
                      else
                        TextField(
                          controller: textValues[field.key],
                          minLines: field.kind == FieldKind.longText ? 3 : 1,
                          maxLines: field.kind == FieldKind.longText ? 7 : 1,
                          keyboardType:
                              {
                                FieldKind.number,
                                FieldKind.resource,
                              }.contains(field.kind)
                              ? const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                )
                              : TextInputType.text,
                          decoration: InputDecoration(
                            labelText: field.label,
                            helperText: field.description.isEmpty
                                ? null
                                : field.description,
                          ),
                        ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;

    final values = Map<String, Object?>.from(entity.values);
    for (final field in fields) {
      if (field.kind == FieldKind.boolean) {
        values[field.key] = booleanValues[field.key] ?? false;
        continue;
      }
      if (field.kind == FieldKind.enumeration && field.options.isNotEmpty) {
        final value = enumValues[field.key];
        if (value == null) {
          values.remove(field.key);
        } else {
          values[field.key] = value;
        }
        continue;
      }

      final raw = textValues[field.key]?.text.trim() ?? '';
      if (raw.isEmpty) {
        values.remove(field.key);
        continue;
      }
      if ({FieldKind.number, FieldKind.resource}.contains(field.kind)) {
        final value = num.tryParse(raw);
        if (value == null) {
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('${field.label} 必须是数字')));
          }
          return;
        }
        values[field.key] = value;
      } else if (field.kind == FieldKind.list) {
        values[field.key] = raw
            .split(RegExp(r'[\n,，]+'))
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
      } else {
        values[field.key] = raw;
      }
    }

    final updatedTags = tags.text
        .split(RegExp(r'[\n,，]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet();
    await ref
        .read(databaseProvider)
        .commitEntityChange(
          entity.copyWith(
            name: name.text.trim(),
            summary: summary.text.trim(),
            values: values,
            tags: updatedTags,
          ),
          eventType: 'entity.updated',
        );
  }
}

class _DraftField {
  _DraftField({
    required this.keyController,
    required this.labelController,
    this.kind = FieldKind.shortText,
  });

  final TextEditingController keyController;
  final TextEditingController labelController;
  FieldKind kind;
}

class _EntityCard extends StatelessWidget {
  const _EntityCard({
    required this.record,
    required this.typeName,
    required this.onTap,
  });

  final WorldEntityRecord record;
  final String typeName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final entity = entityFromRecord(record);
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    child: Icon(
                      typeName.contains('国家')
                          ? Icons.flag_outlined
                          : Icons.person_outline,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  const Spacer(),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(typeName),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                entity.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 7),
              Text(
                entity.summary.isEmpty ? '等待补充设定' : entity.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    entity.seat.mode == ControllerMode.human
                        ? Icons.person
                        : Icons.smart_toy_outlined,
                    size: 17,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(_controllerLabel(entity.seat.mode)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntityEmpty extends StatelessWidget {
  const _EntityEmpty({
    required this.hasTypes,
    required this.onCreateType,
    required this.onCreateEntity,
  });

  final bool hasTypes;
  final VoidCallback onCreateType;
  final VoidCallback onCreateEntity;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_tree_outlined, size: 52),
              const SizedBox(height: 16),
              Text(
                hasTypes ? '创建第一个实体' : '先定义一种实体类型',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                hasTypes
                    ? '实体可以是人物、组织、政权、国家或任何你定义的东西。'
                    : '类型决定实体拥有哪些字段；软件不会预设题材。',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: hasTypes ? onCreateEntity : onCreateType,
                child: Text(hasTypes ? '新建实体' : '创建实体类型'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _controllerLabel(ControllerMode mode) => switch (mode) {
  ControllerMode.aiAuto => 'AI 自动',
  ControllerMode.aiAssist => 'AI 建议 / 人类确认',
  ControllerMode.human => '人类控制',
  ControllerMode.inactive => '暂停',
};

String _fieldKindLabel(FieldKind kind) => switch (kind) {
  FieldKind.shortText => '短文本',
  FieldKind.longText => '长文本',
  FieldKind.number => '数字',
  FieldKind.boolean => '是/否',
  FieldKind.enumeration => '选项',
  FieldKind.entityReference => '实体引用',
  FieldKind.list => '列表',
  FieldKind.resource => '资源',
  FieldKind.dateTime => '时间',
};
