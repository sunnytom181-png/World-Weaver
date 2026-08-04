import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../data/attachment_service.dart';
import '../../data/entity_dossier_projection.dart';
import '../../data/mappers.dart';
import '../../data/reader_projection.dart';
import '../../domain/appearance.dart';
import '../../domain/models.dart';
import '../../factions/faction_schema.dart';
import '../../state/providers.dart';
import '../../worldbuilding/worldbuilding_assistant.dart';
import '../entity_relation_graph.dart';
import '../motion.dart';
import '../relation_editor_dialog.dart';
import '../seat_model_binding_dialog.dart';
import '../visual_asset_dialog.dart';
import '../world_weaver_theme.dart';
import '../worldbuilding_assistant_dialog.dart';
import 'entity_dossier_scenes.dart';

class EntitiesPage extends ConsumerWidget {
  const EntitiesPage({
    super.key,
    required this.projectId,
    this.tutorialRelationTargetKey,
  });

  final String projectId;
  final GlobalKey? tutorialRelationTargetKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final database = ref.read(databaseProvider);
    final types = ref.watch(entityTypesProvider(projectId));
    final entities = ref.watch(entitiesProvider(projectId));
    final relations = ref.watch(relationsProvider(projectId));
    final knownTypes = types.value ?? const <EntityTypeRecord>[];
    final regularTypes = knownTypes
        .where((type) => type.name != factionTypeName)
        .toList(growable: false);
    final factionTypeIds = knownTypes
        .where((type) => type.name == factionTypeName)
        .map((type) => type.id)
        .toSet();
    final visibleEntityItems = (entities.value ?? const <WorldEntityRecord>[])
        .where((entity) => !factionTypeIds.contains(entity.typeId))
        .toList(growable: false);
    final premiumLayout =
        MediaQuery.sizeOf(context).width >= 1050 &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.4;
    if (premiumLayout) {
      return entities.when(
        data: (items) {
          final typeItems = types.value ?? const <EntityTypeRecord>[];
          final visibleItems = items
              .where((entity) => !factionTypeIds.contains(entity.typeId))
              .toList(growable: false);
          final visibleIds = visibleItems.map((item) => item.id).toSet();
          final relationItems = (relations.value ?? const <RelationRecord>[])
              .where(
                (relation) =>
                    visibleIds.contains(relation.sourceId) &&
                    visibleIds.contains(relation.targetId),
              )
              .toList(growable: false);
          final typeMap = {
            for (final type in typeItems)
              if (type.name != factionTypeName) type.id: type,
          };
          final entityModels = visibleItems
              .map(entityFromRecord)
              .toList(growable: false);
          return _PremiumEntitiesStudio(
            projectId: projectId,
            database: database,
            entities: visibleItems,
            typeMap: typeMap,
            relations: relationItems,
            onCreateType: () => _createType(context, ref),
            onCreateEntity: () => _createEntity(context, ref, regularTypes),
            onCreateRelation: visibleItems.length < 2
                ? null
                : () => _editRelation(context, entityModels),
            onAssist: (brief) {
              final target = visibleItems
                  .where((entity) => brief.contains('“${entity.name}”'))
                  .firstOrNull;
              final targetTypeName = target == null
                  ? ''
                  : typeMap[target.typeId]?.name.toLowerCase() ?? '';
              showDialog<void>(
                context: context,
                builder: (context) => WorldbuildingAssistantDialog(
                  projectId: projectId,
                  initialFocus:
                      targetTypeName.contains('角色') ||
                          targetTypeName.contains('character')
                      ? WorldbuildingFocus.characters
                      : WorldbuildingFocus.governments,
                  initialBrief: target == null
                      ? brief
                      : '$brief\n只丰富这个现有对象，返回其精确原名，不要创建其他新实体。',
                ),
              );
            },
            onOpenEntity: (record) =>
                _showEntity(context, ref, record, typeMap[record.typeId]),
            onOpenRelation: (relation) =>
                _editRelation(context, entityModels, relation: relation),
            tutorialRelationTargetKey: tutorialRelationTargetKey,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: AppText(error.toString())),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width >= 650 ? 420 : 260,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '人物与政权',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const AppText('角色、政权和组织放在这里；阵营与派系在单独页面管理。'),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _createType(context, ref),
                    icon: const Icon(Icons.schema_outlined),
                    label: const AppText('实体类型'),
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
                    label: const AppText('AI 生成政权 / 角色'),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      _createEntity(context, ref, regularTypes);
                    },
                    icon: const Icon(Icons.add),
                    label: const AppText('新建实体'),
                  ),
                  KeyedSubtree(
                    key: tutorialRelationTargetKey,
                    child: FilledButton.tonalIcon(
                      onPressed: visibleEntityItems.length < 2
                          ? null
                          : () => _editRelation(
                              context,
                              visibleEntityItems
                                  .map(entityFromRecord)
                                  .toList(growable: false),
                            ),
                      icon: const Icon(Icons.share_outlined),
                      label: const AppText('新建关系'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: entities.when(
              data: (items) {
                final visibleItems = items
                    .where((entity) => !factionTypeIds.contains(entity.typeId))
                    .toList(growable: false);
                if (visibleItems.isEmpty) {
                  return _EntityEmpty(
                    hasTypes: regularTypes.isNotEmpty,
                    onCreateType: () => _createType(context, ref),
                    onCreateEntity: () =>
                        _createEntity(context, ref, regularTypes),
                  );
                }
                final typeMap = {
                  for (final type in types.value ?? const <EntityTypeRecord>[])
                    type.id: type,
                };
                final entityModels = visibleItems
                    .map(entityFromRecord)
                    .toList(growable: false);
                final visibleIds = visibleItems.map((item) => item.id).toSet();
                final relationModels =
                    (relations.value ?? const <RelationRecord>[])
                        .where(
                          (relation) =>
                              visibleIds.contains(relation.sourceId) &&
                              visibleIds.contains(relation.targetId),
                        )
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
                              itemCount: visibleItems.length,
                              itemBuilder: (context, index) {
                                final record = visibleItems[index];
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
                              itemCount: visibleItems.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final record = visibleItems[index];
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
                                      child: AppText(
                                        entity.name.characters.first,
                                      ),
                                    ),
                                    title: AppText(entity.name),
                                    subtitle: AppText(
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
                              projectId: projectId,
                              database: database,
                              entities: entityModels,
                              relations: relationModels,
                              onEntityTap: (entity) {
                                final record = visibleItems.firstWhere(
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
                  Center(child: AppText(error.toString())),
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
          title: const AppText('创建实体类型'),
          content: SizedBox(
            width: 660,
            height: 540,
            child: Column(
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: appText(context, '类型名称'),
                    hintText: appText(context, '人物、组织、政权、国家……'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: description,
                  decoration: InputDecoration(
                    labelText: appText(context, '说明'),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const AppText(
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
                      label: const AppText('添加字段'),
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
                              decoration: InputDecoration(
                                labelText: appText(context, '字段键'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: field.labelController,
                              decoration: InputDecoration(
                                labelText: appText(context, '显示名称'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<FieldKind>(
                              initialValue: field.kind,
                              decoration: InputDecoration(
                                labelText: appText(context, '类型'),
                              ),
                              items: FieldKind.values
                                  .map(
                                    (kind) => DropdownMenuItem(
                                      value: kind,
                                      child: AppText(_fieldKindLabel(kind)),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (value) {
                                if (value != null) field.kind = value;
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: appText(context, '移除字段'),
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
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const AppText('创建'),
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
      ).showSnackBar(const SnackBar(content: AppText('至少需要两个实体才能创建关系')));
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
      ).showSnackBar(const SnackBar(content: AppText('请先创建一种实体类型')));
      return;
    }
    final project = await ref.read(databaseProvider).findProject(projectId);
    if (!context.mounted) return;
    final preferences = WorldPreferences.fromSettings(
      project == null ? const {} : decodeJsonMap(project.settingsJson),
    );
    ActorParticipation defaultParticipation(String selectedTypeId) {
      final name = types
          .where((type) => type.id == selectedTypeId)
          .firstOrNull
          ?.name
          .toLowerCase();
      final character =
          name?.contains('角色') == true ||
          name?.contains('人物') == true ||
          name?.contains('character') == true;
      final active = preferences.gameType == GameType.character
          ? character
          : !character;
      return active ? ActorParticipation.participant : ActorParticipation.npc;
    }

    var typeId = types.first.id;
    var participation = defaultParticipation(typeId);
    var mode = ControllerMode.aiAssist;
    final name = TextEditingController();
    final summary = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('新建实体'),
          content: SizedBox(
            width: 540,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: typeId,
                  decoration: InputDecoration(
                    labelText: appText(context, '实体类型'),
                  ),
                  items: types
                      .map(
                        (type) => DropdownMenuItem(
                          value: type.id,
                          child: AppText(type.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        typeId = value;
                        participation = defaultParticipation(value);
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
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
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: appText(context, '简介'),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ControllerMode>(
                  initialValue: mode,
                  decoration: InputDecoration(
                    labelText: appText(context, '初始控制方式'),
                  ),
                  items: ControllerMode.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: AppText(_controllerLabel(value)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => mode = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ActorParticipation>(
                  initialValue: participation,
                  decoration: InputDecoration(
                    labelText: appText(context, '推演身份'),
                    helperText: appText(
                      context,
                      '参演者会独立提交行动；NPC 由主持控制；从属角色跟随其主体。',
                    ),
                  ),
                  items: ActorParticipation.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: AppText(_participationLabel(value)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => participation = value);
                    }
                  },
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
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const AppText('创建'),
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
            playPolicy: ActorPlayPolicy(
              participation: participation,
              confirmedByHost: true,
            ),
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
    final dossier = await EntityDossierService(ref.read(databaseProvider))
        .build(
          projectId: projectId,
          entityId: entity.id,
          lens: const ReaderLens.omniscient(),
        );
    final allEntities = await ref
        .read(databaseProvider)
        .loadEntities(projectId);
    final portraitBinding = dossier.visualAssets
        .where(
          (binding) =>
              binding.ownerKind == AttachmentOwnerKind.entity.name &&
              binding.ownerId == entity.id &&
              (binding.slot == VisualAssetSlot.portrait.name ||
                  binding.slot == VisualAssetSlot.graphAvatar.name),
        )
        .firstOrNull;
    final portrait = portraitBinding == null
        ? null
        : await ref
              .read(databaseProvider)
              .findAttachment(
                portraitBinding.derivedAttachmentId ??
                    portraitBinding.sourceAttachmentId,
              );
    final factionNamesById = {
      for (final item in allEntities) item.id: item.name,
    };
    final factionNames = factionIdsFromValues(entity.values)
        .map((id) => factionNamesById[id])
        .whereType<String>()
        .toList(growable: false);
    final stateValues = Map<String, Object?>.from(entity.values)
      ..remove(factionMembershipIdsKey);
    if (!context.mounted) return;
    final useFlagshipDossier = MediaQuery.sizeOf(context).width > 0;
    if (useFlagshipDossier) {
      final action = await showGeneralDialog<String>(
        context: context,
        barrierDismissible: true,
        barrierLabel: '关闭人物与国家档案',
        barrierColor: const Color(0xD9000000),
        transitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (dialogContext, _, _) => SafeArea(
          child: Center(
            child: EntityDossierScene(
              projection: dossier,
              entity: entity,
              portrait: portrait,
              portraitBinding: portraitBinding,
              factionNames: factionNames,
              stateValues: stateValues,
              onClose: () => Navigator.pop(dialogContext),
              onAction: (value) => Navigator.pop(dialogContext, value),
            ),
          ),
        ),
      );
      if (!context.mounted) return;
      await _handleDossierAction(
        context,
        ref,
        action: action,
        entity: entity,
        record: record,
        typeRecord: typeRecord,
      );
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _DossierEntrance(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (portrait != null) ...[
                      SizedBox(
                        width: 112,
                        height: 132,
                        child: VisualAssetPreview(
                          attachment: portrait,
                          presentation: visualAssetPresentationFromBinding(
                            portraitBinding,
                          ),
                          borderRadius: 12,
                        ),
                      ),
                      const SizedBox(width: 18),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            entity.name,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          AppText(
                            entity.summary.isEmpty ? '暂无简介' : entity.summary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.category_outlined, size: 18),
                      label: AppText(dossier.typeName),
                    ),
                    Chip(
                      avatar: const Icon(Icons.call_split_outlined, size: 18),
                      label: AppText(dossier.branchName),
                    ),
                    Chip(
                      avatar: const Icon(Icons.schedule_outlined, size: 18),
                      label: AppText(dossier.worldTime),
                    ),
                    Chip(
                      avatar: const Icon(Icons.smart_toy_outlined, size: 18),
                      label: AppText(_controllerLabel(entity.seat.mode)),
                    ),
                    if (entity.seat.model?.isNotEmpty ?? false)
                      Chip(
                        avatar: const Icon(Icons.memory, size: 18),
                        label: AppText(entity.seat.model!),
                      ),
                    for (final tag in entity.tags) Chip(label: AppText(tag)),
                  ],
                ),
                const SizedBox(height: 16),
                if (dossier.currentGoals.isNotEmpty) ...[
                  const AppText(
                    '当前目标',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final goal in dossier.currentGoals.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.adjust,
                            size: 16,
                            color: Theme.of(sheetContext).colorScheme.primary,
                          ),
                          const SizedBox(width: 7),
                          Expanded(child: AppText(goal)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                if (dossier.metrics.isNotEmpty) ...[
                  const AppText(
                    '关键指标',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final metric in dossier.metrics.entries.take(5))
                        SizedBox(
                          width: 132,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                '${metric.key} ${metric.value}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: metric.value.toDouble() / 100,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                const AppText(
                  '所属阵营 / 派系',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (factionNames.isEmpty)
                  const AppText('尚未加入阵营')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final name in factionNames)
                        Chip(
                          avatar: const Icon(Icons.groups_outlined, size: 18),
                          label: AppText(name),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                const AppText(
                  '状态字段',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                AppText(stateValues.isEmpty ? '尚未填写状态字段' : '$stateValues'),
                if (dossier.relations.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const AppText(
                    '主要关系',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final relation in dossier.relations.take(6))
                        Chip(
                          avatar: Icon(
                            relation.outgoing
                                ? Icons.arrow_outward
                                : Icons.south_west,
                            size: 16,
                          ),
                          label: AppText(
                            '${relation.type} · ${relation.otherName}',
                          ),
                        ),
                    ],
                  ),
                ],
                if (dossier.mapReferences.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const AppText(
                    '地图位置',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final reference in dossier.mapReferences.take(4))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.location_on_outlined),
                      title: AppText(reference.featureLabel),
                      subtitle: AppText(reference.mapName),
                    ),
                ],
                if (dossier.recentEvents.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const AppText(
                    '最近事件与因果',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final event in dossier.recentEvents.take(4))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: CircleAvatar(
                        radius: 15,
                        child: AppText('${event.sequence}'),
                      ),
                      title: AppText(event.eventType),
                      subtitle: event.publicNarrative.trim().isEmpty
                          ? null
                          : AppText(
                              event.publicNarrative,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                ],
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.end,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.pop(sheetContext, 'visual');
                      },
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const AppText('人物与国家图片'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.pop(sheetContext, 'model');
                      },
                      icon: const Icon(Icons.smart_toy_outlined),
                      label: const AppText('设置扮演模型'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.pop(sheetContext, 'edit');
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const AppText('编辑资料'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.pop(sheetContext, 'enrich');
                      },
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: const AppText('AI 丰富资料'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(
                          sheetContext,
                        ).colorScheme.error,
                      ),
                      onPressed: () {
                        Navigator.pop(sheetContext, 'delete');
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const AppText('删除'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (action == 'visual' && context.mounted) {
      await showVisualAssetDialog(
        context,
        projectId: projectId,
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: entity.id,
        ownerLabel: entity.name,
      );
    } else if (action == 'model' && context.mounted) {
      await showSeatModelBindingDialog(context, ref, record);
    } else if (action == 'edit' && context.mounted) {
      await _editEntity(context, ref, entity, typeRecord);
    } else if (action == 'enrich' && context.mounted) {
      final typeName = typeRecord?.name ?? '';
      await showDialog<void>(
        context: context,
        builder: (context) => WorldbuildingAssistantDialog(
          projectId: projectId,
          initialFocus:
              typeName.contains('角色') ||
                  typeName.toLowerCase().contains('character')
              ? WorldbuildingFocus.characters
              : WorldbuildingFocus.governments,
          initialBrief:
              '只丰富现有${typeName.isEmpty ? '实体' : typeName}“${entity.name}”，'
              '保留名称、既有事实、立场和关系，补足背景、目标、能力、矛盾、秘密及结构化详情；'
              '不要创建其他新实体。',
        ),
      );
    } else if (action == 'delete' && context.mounted) {
      await _deleteEntity(context, ref, entity);
    }
  }

  Future<void> _handleDossierAction(
    BuildContext context,
    WidgetRef ref, {
    required String? action,
    required WorldEntity entity,
    required WorldEntityRecord record,
    required EntityTypeRecord? typeRecord,
  }) async {
    if (action == 'visual' && context.mounted) {
      await showVisualAssetDialog(
        context,
        projectId: projectId,
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: entity.id,
        ownerLabel: entity.name,
      );
    } else if (action == 'model' && context.mounted) {
      await showSeatModelBindingDialog(context, ref, record);
    } else if (action == 'edit' && context.mounted) {
      await _editEntity(context, ref, entity, typeRecord);
    } else if (action == 'enrich' && context.mounted) {
      final typeName = typeRecord?.name ?? '';
      await showDialog<void>(
        context: context,
        builder: (context) => WorldbuildingAssistantDialog(
          projectId: projectId,
          initialFocus:
              typeName.contains('角色') ||
                  typeName.toLowerCase().contains('character')
              ? WorldbuildingFocus.characters
              : WorldbuildingFocus.governments,
          initialBrief:
              '只丰富现有${typeName.isEmpty ? '实体' : typeName}“${entity.name}”，'
              '保留名称、既有事实、立场和关系，补足背景、目标、能力、矛盾、秘密及结构化详情；'
              '不要创建其他新实体。',
        ),
      );
    } else if (action == 'delete' && context.mounted) {
      await _deleteEntity(context, ref, entity);
    }
  }

  Future<void> _deleteEntity(
    BuildContext context,
    WidgetRef ref,
    WorldEntity entity,
  ) async {
    final database = ref.read(databaseProvider);
    EntityDeletionImpact impact;
    try {
      impact = await database.inspectEntityDeletion(
        projectId: projectId,
        entityId: entity.id,
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText('无法读取删除范围：$error')));
      return;
    }
    if (!context.mounted) return;

    final firstAccepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: AppText('删除“${entity.name}”？'),
        content: SizedBox(
          width: 500,
          child: AppText(
            '删除后，它会从当前历史分支中移除。'
            '同时清理 ${impact.relationCount} 条关系、'
            '${impact.referencingEntityCount} 处实体引用、'
            '${impact.pendingActionCount} 个待处理行动、'
            '${impact.knowledgeCount} 条认知记录、'
            '${impact.memorySummaryCount} 条专属摘要和 '
            '${impact.attachmentCount} 个附件。\n\n'
            '已经发生的历史事件会保留，作为世界演变记录。',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('继续删除'),
          ),
        ],
      ),
    );
    if (firstAccepted != true || !context.mounted) return;

    var matches = false;
    final secondAccepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('最后确认'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText('请输入完整名称“${entity.name}”以确认删除。'),
                const SizedBox(height: 14),
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: appText(context, '人物或政权名称'),
                  ),
                  onChanged: (value) {
                    setDialogState(() => matches = value == entity.name);
                  },
                  onSubmitted: (value) {
                    if (value == entity.name) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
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
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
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
    if (secondAccepted != true) return;

    ref.read(modelRequestCoordinatorProvider).cancelAll();
    try {
      await database.deleteEntity(projectId: projectId, entityId: entity.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText('已删除 ${entity.name}')));
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText('删除失败：$error')));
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
    final database = ref.read(databaseProvider);
    final typeRecords = await database.watchEntityTypes(projectId).first;
    final allEntities = await database.loadEntities(projectId);
    final allAttachments = await database.loadAttachments(projectId);
    final factionTypeIds = typeRecords
        .where((type) => type.name == factionTypeName)
        .map((type) => type.id)
        .toSet();
    final factions = allEntities
        .where((item) => factionTypeIds.contains(item.typeId))
        .toList(growable: false);
    final selectedFactionIds = factionIdsFromValues(entity.values).toSet();
    final principalOptions = allEntities
        .where(
          (item) =>
              item.id != entity.id && !factionTypeIds.contains(item.typeId),
        )
        .toList(growable: false);
    var participation = entity.playPolicy.participation;
    var loyalty = entity.playPolicy.loyalty;
    var principalId = entity.playPolicy.principalId;
    var summaryDisclosure = entity.disclosure.summary;
    if (!context.mounted) return;
    final fields = definition?.fields ?? const <EntityFieldDefinition>[];
    final fieldDisclosures = <String, DisclosureTier>{
      for (final field in fields)
        field.key:
            entity.disclosure.fieldTiers[field.key] ?? field.defaultDisclosure,
    };
    final name = TextEditingController(text: entity.name);
    final summary = TextEditingController(text: entity.summary);
    final sortedTags = entity.tags.toList(growable: false)..sort();
    final tags = TextEditingController(text: sortedTags.join('，'));
    final textValues = <String, TextEditingController>{};
    final booleanValues = <String, bool>{};
    final enumValues = <String, String?>{};
    final imageReferenceIds = <String, String?>{};
    final pendingImages = <String, file_selector.XFile>{};
    for (final field in fields) {
      final value = entity.values[field.key];
      if (field.kind == FieldKind.imageReference) {
        imageReferenceIds[field.key] = value?.toString();
      } else if (field.kind == FieldKind.boolean) {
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
          title: AppText('编辑实体 · ${entity.name}'),
          content: SizedBox(
            width: 640,
            height: 620,
            child: SingleChildScrollView(
              child: Column(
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
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tags,
                    decoration: InputDecoration(
                      labelText: appText(context, '标签'),
                      helperText: appText(context, '使用逗号或换行分隔'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      '所属阵营 / 派系',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      factions.isEmpty
                          ? '还没有阵营。请先到“阵营”页面创建。'
                          : '可以同时选择大阵营和其中的下级派系。',
                    ),
                  ),
                  if (factions.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final faction in factions)
                            FilterChip(
                              label: AppText(faction.name),
                              selected: selectedFactionIds.contains(faction.id),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    selectedFactionIds.add(faction.id);
                                  } else {
                                    selectedFactionIds.remove(faction.id);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      '参演与控制',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<ActorParticipation>(
                    initialValue: participation,
                    decoration: InputDecoration(
                      labelText: appText(context, '推演身份'),
                    ),
                    items: ActorParticipation.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: AppText(_participationLabel(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => participation = value);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue:
                        principalOptions.any((item) => item.id == principalId)
                        ? principalId!
                        : '',
                    decoration: InputDecoration(
                      labelText: appText(context, '从属或共享控制主体'),
                      helperText: appText(context, '没有主体时保持独立。'),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: AppText('无'),
                      ),
                      for (final item in principalOptions)
                        DropdownMenuItem<String>(
                          value: item.id,
                          child: AppText(item.name),
                        ),
                    ],
                    onChanged: (value) {
                      setDialogState(
                        () => principalId = value == null || value.isEmpty
                            ? null
                            : value,
                      );
                    },
                  ),
                  if (principalId != null) ...[
                    const SizedBox(height: 10),
                    SegmentedButton<LoyaltyPolicy>(
                      segments: const [
                        ButtonSegment(
                          value: LoyaltyPolicy.ordinary,
                          label: AppText('普通忠诚'),
                        ),
                        ButtonSegment(
                          value: LoyaltyPolicy.absolute,
                          label: AppText('绝对忠诚'),
                        ),
                      ],
                      selected: {loyalty},
                      onSelectionChanged: (selection) {
                        setDialogState(() => loyalty = selection.first);
                      },
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      '信息可见性',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<DisclosureTier>(
                    initialValue: summaryDisclosure,
                    decoration: InputDecoration(
                      labelText: appText(context, '简介可见性'),
                    ),
                    items: DisclosureTier.values
                        .map(
                          (tier) => DropdownMenuItem(
                            value: tier,
                            child: AppText(_disclosureLabel(tier)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => summaryDisclosure = value);
                      }
                    },
                  ),
                  if (fields.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 6),
                    for (final field in fields) ...[
                      if (field.kind == FieldKind.imageReference)
                        _ImageReferenceEditor(
                          label: field.label,
                          description: field.description,
                          currentAttachment: allAttachments
                              .where(
                                (item) =>
                                    item.id == imageReferenceIds[field.key],
                              )
                              .firstOrNull,
                          pendingFile: pendingImages[field.key],
                          onPick: () async {
                            final selected = await file_selector.openFile(
                              acceptedTypeGroups: const [
                                file_selector.XTypeGroup(
                                  label: '图片',
                                  extensions: ['jpg', 'jpeg', 'png', 'webp'],
                                  mimeTypes: [
                                    'image/jpeg',
                                    'image/png',
                                    'image/webp',
                                  ],
                                ),
                              ],
                            );
                            if (selected != null && context.mounted) {
                              setDialogState(() {
                                pendingImages[field.key] = selected;
                                imageReferenceIds[field.key] = null;
                              });
                            }
                          },
                          onRemove: () {
                            setDialogState(() {
                              pendingImages.remove(field.key);
                              imageReferenceIds[field.key] = null;
                            });
                          },
                        )
                      else if (field.kind == FieldKind.boolean)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: AppText(field.label),
                          subtitle: field.description.isEmpty
                              ? null
                              : AppText(field.description),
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
                                  child: AppText(option),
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
                      const SizedBox(height: 8),
                      DropdownButtonFormField<DisclosureTier>(
                        initialValue: fieldDisclosures[field.key],
                        decoration: InputDecoration(
                          labelText: appText(context, '${field.label} · 谁能看到'),
                        ),
                        items: DisclosureTier.values
                            .map(
                              (tier) => DropdownMenuItem(
                                value: tier,
                                child: AppText(_disclosureLabel(tier)),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(
                              () => fieldDisclosures[field.key] = value,
                            );
                          }
                        },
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

    final values = Map<String, Object?>.from(entity.values);
    if (selectedFactionIds.isEmpty) {
      values.remove(factionMembershipIdsKey);
    } else {
      values[factionMembershipIdsKey] = selectedFactionIds.toList(
        growable: false,
      )..sort();
    }
    for (final field in fields) {
      if (field.kind == FieldKind.imageReference) {
        final pending = pendingImages[field.key];
        if (pending != null) {
          final attachmentId = await AttachmentService(database).add(
            projectId: projectId,
            fileName: pending.name,
            mediaType: _imageMediaType(pending.name),
            bytes: await pending.readAsBytes(),
            ownerKind: AttachmentOwnerKind.entity,
            ownerId: entity.id,
          );
          values[field.key] = attachmentId;
        } else {
          final attachmentId = imageReferenceIds[field.key];
          if (attachmentId == null || attachmentId.isEmpty) {
            values.remove(field.key);
          } else {
            values[field.key] = attachmentId;
          }
        }
        continue;
      }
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
            ).showSnackBar(SnackBar(content: AppText('${field.label} 必须是数字')));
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
            playPolicy: ActorPlayPolicy(
              participation: participation,
              principalId: principalId,
              loyalty: loyalty,
              confirmedByHost: true,
            ),
            disclosure: EntityDisclosurePolicy(
              summary: summaryDisclosure,
              fieldTiers: Map.unmodifiable(fieldDisclosures),
            ),
          ),
          eventType: 'entity.updated',
        );
  }
}

class _DossierEntrance extends StatefulWidget {
  const _DossierEntrance({required this.children});

  final List<Widget> children;

  @override
  State<_DossierEntrance> createState() => _DossierEntranceState();
}

class _DossierEntranceState extends State<_DossierEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final profile = WorldWeaverThemeScope.profileOf(context);
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled || profile.motionLevel == MotionLevel.off) {
      _controller.value = 1;
      return;
    }
    _controller.duration = switch (profile.motionLevel) {
      MotionLevel.off => Duration.zero,
      MotionLevel.subtle => const Duration(milliseconds: 180),
      MotionLevel.standard => const Duration(milliseconds: 420),
      MotionLevel.showcase => const Duration(milliseconds: 520),
    };
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = WorldWeaverThemeScope.profileOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final eased = AppMotion.easeOut.transform(_controller.value);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < widget.children.length; index++)
              _stage(
                profile.themeId,
                widget.children[index],
                ((eased - (index.clamp(0, 8) * 0.045)) / 0.64).clamp(0.0, 1.0),
              ),
          ],
        );
      },
    );
  }

  Widget _stage(WorldWeaverThemeId themeId, Widget child, double progress) {
    final transformed = switch (themeId) {
      WorldWeaverThemeId.atlasParchment => Transform.translate(
        offset: Offset(0, (1 - progress) * 8),
        child: child,
      ),
      WorldWeaverThemeId.midnightChronicle => Transform.scale(
        scale: 0.985 + progress * 0.015,
        alignment: Alignment.centerLeft,
        child: child,
      ),
      WorldWeaverThemeId.kineticEditorial => Transform.translate(
        offset: Offset((1 - progress) * 20, 0),
        child: child,
      ),
      WorldWeaverThemeId.illuminatedCodex => Transform.translate(
        offset: Offset(0, (1 - progress) * 6),
        child: child,
      ),
    };
    return Opacity(opacity: progress, child: transformed);
  }
}

class _PremiumEntitiesStudio extends StatefulWidget {
  const _PremiumEntitiesStudio({
    required this.projectId,
    required this.database,
    required this.entities,
    required this.typeMap,
    required this.relations,
    required this.onCreateType,
    required this.onCreateEntity,
    required this.onCreateRelation,
    required this.onAssist,
    required this.onOpenEntity,
    required this.onOpenRelation,
    required this.tutorialRelationTargetKey,
  });

  final String projectId;
  final AppDatabase database;
  final List<WorldEntityRecord> entities;
  final Map<String, EntityTypeRecord> typeMap;
  final List<RelationRecord> relations;
  final VoidCallback onCreateType;
  final VoidCallback onCreateEntity;
  final VoidCallback? onCreateRelation;
  final ValueChanged<String> onAssist;
  final ValueChanged<WorldEntityRecord> onOpenEntity;
  final ValueChanged<RelationEdge> onOpenRelation;
  final GlobalKey? tutorialRelationTargetKey;

  @override
  State<_PremiumEntitiesStudio> createState() => _PremiumEntitiesStudioState();
}

class _PremiumEntitiesStudioState extends State<_PremiumEntitiesStudio> {
  var _viewIndex = 0;
  String? _selectedId;

  WorldEntityRecord? get _selected {
    final preferred = _selectedId;
    if (preferred != null) {
      for (final entity in widget.entities) {
        if (entity.id == preferred) return entity;
      }
    }
    return widget.entities.firstOrNull;
  }

  @override
  void didUpdateWidget(covariant _PremiumEntitiesStudio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedId != null &&
        !widget.entities.any((entity) => entity.id == _selectedId)) {
      _selectedId = widget.entities.firstOrNull?.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entityModels = widget.entities
        .map(entityFromRecord)
        .toList(growable: false);
    final relationModels = widget.relations
        .map(relationFromRecord)
        .toList(growable: false);
    final selected = _selected;

    return ColoredBox(
      color: colors.surface,
      child: Column(
        children: [
          _EntityStudioToolbar(
            selectedIndex: _viewIndex,
            onSelected: (value) => setState(() => _viewIndex = value),
            onCreateType: widget.onCreateType,
            onCreateEntity: widget.onCreateEntity,
            onCreateRelation: widget.onCreateRelation,
            onAssist: () => widget.onAssist(
              selected == null
                  ? ''
                  : '请围绕“${selected.name}”生成政权或角色设定，'
                        '补充其背景、目标、关系与关键矛盾。',
            ),
            tutorialRelationTargetKey: widget.tutorialRelationTargetKey,
          ),
          Divider(color: colors.outlineVariant),
          Expanded(
            child: SoftSwap(
              child: switch (_viewIndex) {
                1 => _PremiumEntityList(
                  key: const ValueKey('entity-list'),
                  entities: widget.entities,
                  typeMap: widget.typeMap,
                  relations: relationModels,
                  onOpen: widget.onOpenEntity,
                ),
                2 => Padding(
                  key: const ValueKey('entity-graph'),
                  padding: const EdgeInsets.all(16),
                  child: EntityRelationGraph(
                    projectId: widget.projectId,
                    database: widget.database,
                    entities: entityModels,
                    relations: relationModels,
                    onEntityTap: (entity) {
                      final record = widget.entities.firstWhere(
                        (item) => item.id == entity.id,
                      );
                      setState(() => _selectedId = record.id);
                      widget.onOpenEntity(record);
                    },
                    onRelationTap: widget.onOpenRelation,
                  ),
                ),
                _ =>
                  selected == null
                      ? _PremiumEntityEmpty(
                          key: const ValueKey('entity-empty'),
                          hasTypes: widget.typeMap.isNotEmpty,
                          onCreateType: widget.onCreateType,
                          onCreateEntity: widget.onCreateEntity,
                        )
                      : _EntityAuthoringSurface(
                          key: const ValueKey('entity-authoring'),
                          entities: widget.entities,
                          typeMap: widget.typeMap,
                          relations: relationModels,
                          selected: selected,
                          onSelected: (id) => setState(() => _selectedId = id),
                          onEdit: () => widget.onOpenEntity(selected),
                          onEditRelation: widget.onOpenRelation,
                          onAssist: widget.onAssist,
                        ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EntityStudioToolbar extends StatelessWidget {
  const _EntityStudioToolbar({
    required this.selectedIndex,
    required this.onSelected,
    required this.onCreateType,
    required this.onCreateEntity,
    required this.onCreateRelation,
    required this.onAssist,
    required this.tutorialRelationTargetKey,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onCreateType;
  final VoidCallback onCreateEntity;
  final VoidCallback? onCreateRelation;
  final VoidCallback onAssist;
  final GlobalKey? tutorialRelationTargetKey;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      color: colors.surfaceContainerLowest,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText('人物与政权', style: Theme.of(context).textTheme.titleLarge),
                AppText(
                  '管理角色、政权、组织以及它们之间的关系。',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _ModeButton(
            label: '卡片',
            icon: Icons.dashboard_outlined,
            selected: selectedIndex == 0,
            onPressed: () => onSelected(0),
          ),
          _ModeButton(
            label: '列表',
            icon: Icons.view_list_outlined,
            selected: selectedIndex == 1,
            onPressed: () => onSelected(1),
          ),
          KeyedSubtree(
            key: tutorialRelationTargetKey,
            child: _ModeButton(
              label: '关系图',
              icon: Icons.hub_outlined,
              selected: selectedIndex == 2,
              onPressed: () => onSelected(2),
            ),
          ),
          const SizedBox(width: 10),
          PopupMenuButton<String>(
            tooltip: appText(context, '更多实体操作'),
            onSelected: (value) {
              switch (value) {
                case 'type':
                  onCreateType();
                case 'relation':
                  onCreateRelation?.call();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'type', child: AppText('管理实体类型')),
              PopupMenuItem(
                value: 'relation',
                enabled: onCreateRelation != null,
                child: const AppText('新建关系'),
              ),
            ],
            icon: const Icon(Icons.more_horiz),
          ),
          const SizedBox(width: 4),
          PressableScale(
            child: FilledButton.tonalIcon(
              onPressed: onAssist,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const AppText('AI 生成政权 / 角色'),
            ),
          ),
          const SizedBox(width: 8),
          PressableScale(
            child: FilledButton.icon(
              onPressed: onCreateEntity,
              icon: const Icon(Icons.add, size: 18),
              label: const AppText('新建实体'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 38),
        foregroundColor: selected ? colors.primary : colors.onSurfaceVariant,
        backgroundColor: selected
            ? colors.primaryContainer
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      icon: Icon(icon, size: 17),
      label: AppText(label),
    );
  }
}

class _EntityAuthoringSurface extends StatelessWidget {
  const _EntityAuthoringSurface({
    super.key,
    required this.entities,
    required this.typeMap,
    required this.relations,
    required this.selected,
    required this.onSelected,
    required this.onEdit,
    required this.onEditRelation,
    required this.onAssist,
  });

  final List<WorldEntityRecord> entities;
  final Map<String, EntityTypeRecord> typeMap;
  final List<RelationEdge> relations;
  final WorldEntityRecord selected;
  final ValueChanged<String> onSelected;
  final VoidCallback onEdit;
  final ValueChanged<RelationEdge> onEditRelation;
  final ValueChanged<String> onAssist;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedModel = entityFromRecord(selected);
    final selectedType = typeMap[selected.typeId];
    final selectedRelations = relations
        .where(
          (relation) =>
              relation.sourceId == selected.id ||
              relation.targetId == selected.id,
        )
        .toList(growable: false);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 240,
          child: _EntityIndexPane(
            entities: entities,
            typeMap: typeMap,
            selectedId: selected.id,
            onSelected: onSelected,
          ),
        ),
        VerticalDivider(color: colors.outlineVariant),
        Expanded(
          child: _EntityDocumentPane(
            entity: selectedModel,
            typeRecord: selectedType,
            onEdit: onEdit,
          ),
        ),
        VerticalDivider(color: colors.outlineVariant),
        SizedBox(
          width: 296,
          child: _EntityContextPane(
            entity: selectedModel,
            entities: entities,
            relations: selectedRelations,
            onEditRelation: onEditRelation,
            onAssist: onAssist,
          ),
        ),
      ],
    );
  }
}

class _EntityIndexPane extends StatelessWidget {
  const _EntityIndexPane({
    required this.entities,
    required this.typeMap,
    required this.selectedId,
    required this.onSelected,
  });

  final List<WorldEntityRecord> entities;
  final Map<String, EntityTypeRecord> typeMap;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final grouped = <String, List<WorldEntityRecord>>{};
    for (final entity in entities) {
      final typeName = typeMap[entity.typeId]?.name ?? '未分类';
      grouped.putIfAbsent(typeName, () => []).add(entity);
    }
    return ColoredBox(
      color: colors.surfaceContainerLowest,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
        children: [
          for (final entry in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 6, 6),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      entry.key,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  AppText(
                    '${entry.value.length}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            for (final entity in entry.value)
              _EntityIndexRow(
                entity: entity,
                selected: entity.id == selectedId,
                onTap: () => onSelected(entity.id),
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _EntityIndexRow extends StatelessWidget {
  const _EntityIndexRow({
    required this.entity,
    required this.selected,
    required this.onTap,
  });

  final WorldEntityRecord entity;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.primaryContainer : Colors.transparent,
            border: Border(
              left: BorderSide(
                color: selected ? colors.primary : Colors.transparent,
                width: 2,
              ),
            ),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  entity.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: selected
                        ? colors.onPrimaryContainer
                        : colors.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.hub_outlined, size: 15, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntityDocumentPane extends StatelessWidget {
  const _EntityDocumentPane({
    required this.entity,
    required this.typeRecord,
    required this.onEdit,
  });

  final WorldEntity entity;
  final EntityTypeRecord? typeRecord;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final definition = typeRecord == null
        ? null
        : entityTypeFromRecord(typeRecord!);
    final fieldLabels = {
      for (final field in definition?.fields ?? const <EntityFieldDefinition>[])
        field.key: field.label,
    };
    final valueEntries = entity.values.entries.toList(growable: false);
    return ColoredBox(
      color: colors.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(38, 28, 38, 56),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppText(
                      entity.name,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  Chip(
                    avatar: const Icon(Icons.verified_outlined, size: 15),
                    label: const AppText('正式'),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: appText(context, '编辑实体'),
                    onPressed: onEdit,
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _OpenDocumentSection(
                title: '背景',
                child: SelectableText(
                  entity.summary.isEmpty
                      ? '还没有背景描述。你可以亲自补充，或让 AI 生成一份待审核草稿。'
                      : entity.summary,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: entity.summary.isEmpty
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                ),
              ),
              if (entity.seat.goals.isNotEmpty)
                _OpenDocumentSection(
                  title: '目标',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final goal in entity.seat.goals)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 9),
                                child: Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: AppText(goal)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              for (final entry in valueEntries)
                _OpenDocumentSection(
                  title: fieldLabels[entry.key] ?? entry.key,
                  child: SelectableText(_formatEntityValue(entry.value)),
                ),
              if (entity.tags.isNotEmpty)
                _OpenDocumentSection(
                  title: '标签',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in entity.tags) Chip(label: AppText(tag)),
                    ],
                  ),
                ),
              if (valueEntries.isEmpty &&
                  entity.seat.goals.isEmpty &&
                  entity.tags.isEmpty)
                _OpenDocumentSection(
                  title: '档案状态',
                  child: AppText(
                    '结构化字段尚未填写。编辑实体后，这里会按类型展示目标、立场、成员与其他资料。',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenDocumentSection extends StatelessWidget {
  const _OpenDocumentSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 26),
      margin: const EdgeInsets.only(bottom: 26),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _EntityContextPane extends StatefulWidget {
  const _EntityContextPane({
    required this.entity,
    required this.entities,
    required this.relations,
    required this.onEditRelation,
    required this.onAssist,
  });

  final WorldEntity entity;
  final List<WorldEntityRecord> entities;
  final List<RelationEdge> relations;
  final ValueChanged<RelationEdge> onEditRelation;
  final ValueChanged<String> onAssist;

  @override
  State<_EntityContextPane> createState() => _EntityContextPaneState();
}

class _EntityContextPaneState extends State<_EntityContextPane> {
  late final TextEditingController _prompt;

  @override
  void initState() {
    super.initState();
    _prompt = TextEditingController(text: '补充成立背景与关键矛盾，保持与现有设定一致。');
  }

  @override
  void didUpdateWidget(covariant _EntityContextPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entity.id != widget.entity.id) {
      _prompt.text = '补充${widget.entity.name}的成立背景与关键矛盾，保持与现有设定一致。';
    }
  }

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entityNames = {
      for (final entity in widget.entities) entity.id: entity.name,
    };
    return ColoredBox(
      color: colors.surfaceContainerLowest,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  '重要关系 ${widget.relations.length}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: appText(context, '查看全部关系'),
                onPressed: () {},
                icon: const Icon(Icons.arrow_outward, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.relations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: AppText(
                '还没有与这个实体相关的关系。',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            )
          else
            for (final relation in widget.relations.take(3))
              _RelationContextRow(
                relation: relation,
                currentEntityId: widget.entity.id,
                entityNames: entityNames,
                onTap: () => widget.onEditRelation(relation),
              ),
          const SizedBox(height: 18),
          Divider(color: colors.outlineVariant),
          const SizedBox(height: 18),
          AppText('AI 助手 · 背景', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 2),
          AppText(
            '仅参考当前世界设定',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _prompt,
            minLines: 4,
            maxLines: 6,
            maxLength: 240,
            decoration: InputDecoration(
              hintText: appText(context, '告诉 AI 想补充哪一部分…'),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          PressableScale(
            child: FilledButton.icon(
              onPressed: () => widget.onAssist(_prompt.text.trim()),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const AppText('补写这一节'),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  '生成结果先进入草稿',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RelationContextRow extends StatelessWidget {
  const _RelationContextRow({
    required this.relation,
    required this.currentEntityId,
    required this.entityNames,
    required this.onTap,
  });

  final RelationEdge relation;
  final String currentEntityId;
  final Map<String, String> entityNames;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final otherId = relation.sourceId == currentEntityId
        ? relation.targetId
        : relation.sourceId;
    final otherName = entityNames[otherId] ?? '未知实体';
    final arrow = relation.sourceId == currentEntityId ? '→' : '←';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    '${widgetEntityName(currentEntityId, entityNames)} $arrow $otherName',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    relation.type,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Chip(
              visualDensity: VisualDensity.compact,
              label: AppText(relation.type),
            ),
          ],
        ),
      ),
    );
  }
}

String widgetEntityName(String id, Map<String, String> names) =>
    names[id] ?? '当前实体';

class _PremiumEntityList extends StatelessWidget {
  const _PremiumEntityList({
    super.key,
    required this.entities,
    required this.typeMap,
    required this.relations,
    required this.onOpen,
  });

  final List<WorldEntityRecord> entities;
  final Map<String, EntityTypeRecord> typeMap;
  final List<RelationEdge> relations;
  final ValueChanged<WorldEntityRecord> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      itemCount: entities.length,
      separatorBuilder: (context, index) =>
          Divider(color: colors.outlineVariant),
      itemBuilder: (context, index) {
        final record = entities[index];
        final entity = entityFromRecord(record);
        final relationCount = relations
            .where(
              (relation) =>
                  relation.sourceId == record.id ||
                  relation.targetId == record.id,
            )
            .length;
        return ListTile(
          minTileHeight: 68,
          leading: CircleAvatar(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: AppText(entity.name.characters.first),
          ),
          title: AppText(entity.name),
          subtitle: AppText(
            '${typeMap[record.typeId]?.name ?? '未知类型'} · $relationCount 条关系'
            '${entity.summary.isEmpty ? '' : '\n${entity.summary}'}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onOpen(record),
        );
      },
    );
  }
}

class _PremiumEntityEmpty extends StatelessWidget {
  const _PremiumEntityEmpty({
    super.key,
    required this.hasTypes,
    required this.onCreateType,
    required this.onCreateEntity,
  });

  final bool hasTypes;
  final VoidCallback onCreateType;
  final VoidCallback onCreateEntity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: FadeSlideIn(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.account_tree_outlined,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 22),
                AppText(
                  hasTypes ? '创建第一个实体' : '先定义一种实体类型',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 9),
                AppText(
                  hasTypes
                      ? '实体可以是人物、组织、政权、国家，或任何由你定义的行动者。'
                      : '类型决定实体拥有哪些字段；世界织机不会预设题材。',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 22),
                PressableScale(
                  child: FilledButton.icon(
                    onPressed: hasTypes ? onCreateEntity : onCreateType,
                    icon: const Icon(Icons.add),
                    label: AppText(hasTypes ? '新建实体' : '创建实体类型'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _formatEntityValue(Object? value) {
  if (value is Iterable<Object?>) return value.join('、');
  if (value is bool) return value ? '是' : '否';
  if (value == null) return '尚未填写';
  return value.toString();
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
                    label: AppText(typeName),
                  ),
                ],
              ),
              const Spacer(),
              AppText(
                entity.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 7),
              AppText(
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
                  AppText(_controllerLabel(entity.seat.mode)),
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
      child: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_tree_outlined, size: 52),
                const SizedBox(height: 16),
                AppText(
                  hasTypes ? '创建第一个实体' : '先定义一种实体类型',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                AppText(
                  hasTypes
                      ? '实体可以是人物、组织、政权、国家或任何你定义的东西。'
                      : '类型决定实体拥有哪些字段；软件不会预设题材。',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: hasTypes ? onCreateEntity : onCreateType,
                  child: AppText(hasTypes ? '新建实体' : '创建实体类型'),
                ),
              ],
            ),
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

String _participationLabel(ActorParticipation participation) =>
    switch (participation) {
      ActorParticipation.participant => '独立参演者',
      ActorParticipation.npc => 'NPC / 主持控制',
      ActorParticipation.supporting => '从属角色 / 代理',
    };

String _disclosureLabel(DisclosureTier tier) => switch (tier) {
  DisclosureTier.public => '公开',
  DisclosureTier.familiar => '熟悉关系可见',
  DisclosureTier.trusted => '信任关系可见',
  DisclosureTier.secret => '仅通过情报获得',
  DisclosureTier.creatorOnly => '仅主持',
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
  FieldKind.imageReference => '图片',
};

String _imageMediaType(String fileName) {
  final lower = fileName.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

class _ImageReferenceEditor extends StatelessWidget {
  const _ImageReferenceEditor({
    required this.label,
    required this.description,
    required this.currentAttachment,
    required this.pendingFile,
    required this.onPick,
    required this.onRemove,
  });

  final String label;
  final String description;
  final AttachmentRecord? currentAttachment;
  final file_selector.XFile? pendingFile;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasImage = currentAttachment != null || pendingFile != null;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: description.isEmpty ? '图片保存在当前世界的本地加密存档中' : description,
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: currentAttachment != null
                ? Image.memory(currentAttachment!.content, fit: BoxFit.cover)
                : pendingFile != null
                ? const Icon(Icons.image_outlined)
                : const Icon(Icons.add_photo_alternate_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppText(
              pendingFile?.name ?? currentAttachment?.fileName ?? '尚未选择图片',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.upload_file_outlined),
            label: AppText(hasImage ? '替换' : '选择'),
          ),
          if (hasImage)
            IconButton(
              tooltip: appText(context, '解除引用'),
              onPressed: onRemove,
              icon: const Icon(Icons.link_off_outlined),
            ),
        ],
      ),
    );
  }
}
