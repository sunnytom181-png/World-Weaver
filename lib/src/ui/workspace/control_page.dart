import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../factions/faction_schema.dart';
import '../../models/provider_catalog.dart';
import '../../simulation/simulation_service.dart';
import '../../state/providers.dart';
import '../model_provider_settings_dialog.dart';

class ControlPage extends ConsumerWidget {
  const ControlPage({
    super.key,
    required this.projectId,
    required this.onOpenTutorial,
  });

  final String projectId;
  final VoidCallback onOpenTutorial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final entities = ref.watch(entitiesProvider(projectId));
    final types = ref.watch(entityTypesProvider(projectId));
    final profiles = ref.watch(providerProfilesProvider);
    final prices = ref.watch(modelPricesProvider);
    final runs =
        ref.watch(simulationRunsProvider(projectId)).value ??
        const <SimulationRunRecord>[];
    if (project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final settings = decodeJsonMap(project.settingsJson);
    final preferences = WorldPreferences.fromSettings(settings);
    final perspective = enumByName(
      PerspectiveMode.values,
      settings['perspective'],
      PerspectiveMode.creator,
    );
    final factionTypeIds = (types.value ?? const <EntityTypeRecord>[])
        .where((type) => type.name == factionTypeName)
        .map((type) => type.id)
        .toSet();
    final entityItems = (entities.value ?? const <WorldEntityRecord>[])
        .where((entity) => !factionTypeIds.contains(entity.typeId))
        .toList(growable: false);
    final immersiveEntityId = settings['immersiveEntityId'] as String?;
    final immersiveEntity = entityItems
        .where((record) => record.id == immersiveEntityId)
        .firstOrNull;
    final authority = HostAuthority.fromJson(
      (settings['hostAuthority'] as Map<Object?, Object?>? ?? const {}).map(
        (key, value) => MapEntry(key.toString(), value),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppText('控制台', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        const AppText('在这里分配角色控制权、主持权和模型。'),
        const SizedBox(height: 18),
        _SectionCard(
          title: '帮助与学习',
          subtitle: '忘了某个页面怎么用，可以重新打开教程。',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(child: Icon(Icons.school_outlined)),
            title: const AppText('完整新手教程'),
            subtitle: const AppText('教程会逐页介绍世界志、人物、阵营、推演和控制台。'),
            trailing: FilledButton.tonalIcon(
              onPressed: onOpenTutorial,
              icon: const Icon(Icons.replay_outlined),
              label: const AppText('重新开始'),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '当前视角',
          subtitle: '沉浸视角会隐藏该席位不应知道的事实。',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<PerspectiveMode>(
                segments: const [
                  ButtonSegment(
                    value: PerspectiveMode.creator,
                    icon: Icon(Icons.visibility_outlined),
                    label: AppText('创作者'),
                  ),
                  ButtonSegment(
                    value: PerspectiveMode.immersive,
                    icon: Icon(Icons.theater_comedy_outlined),
                    label: AppText('沉浸'),
                  ),
                ],
                selected: {perspective},
                onSelectionChanged: (value) {
                  _updatePerspective(
                    context,
                    ref,
                    project,
                    value.first,
                    entityItems,
                  );
                },
              ),
              if (perspective == PerspectiveMode.immersive) ...[
                const SizedBox(height: 12),
                Chip(
                  avatar: const Icon(Icons.person_pin_outlined, size: 18),
                  label: AppText(
                    immersiveEntity == null
                        ? '沉浸实体已失效，请重新选择'
                        : '当前身份：${immersiveEntity.name}',
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '玩法与文本',
          subtitle: '玩法类型决定默认参演者；沉浸文本会显著增加等待时间和 Token 消耗。',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<GameType>(
                segments: const [
                  ButtonSegment(
                    value: GameType.strategy,
                    icon: Icon(Icons.account_balance_outlined),
                    label: AppText('国策本'),
                  ),
                  ButtonSegment(
                    value: GameType.character,
                    icon: Icon(Icons.person_outline),
                    label: AppText('个人本'),
                  ),
                ],
                selected: {preferences.gameType},
                onSelectionChanged: runs.isNotEmpty
                    ? null
                    : (selection) => _updatePreferences(
                        ref,
                        project,
                        WorldPreferences(
                          gameType: selection.first,
                          narrativeDensity: preferences.narrativeDensity,
                          socialSimulationEnabled:
                              preferences.socialSimulationEnabled,
                          ambientChatChance: preferences.ambientChatChance,
                        ),
                      ),
              ),
              if (runs.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: AppText('已经开始过正式推演；如需切换国策本/个人本，请复制为新世界。'),
                ),
              const SizedBox(height: 14),
              SegmentedButton<NarrativeDensity>(
                segments: const [
                  ButtonSegment(
                    value: NarrativeDensity.concise,
                    icon: Icon(Icons.short_text),
                    label: AppText('精简文本'),
                  ),
                  ButtonSegment(
                    value: NarrativeDensity.immersive,
                    icon: Icon(Icons.auto_stories_outlined),
                    label: AppText('沉浸文本'),
                  ),
                ],
                selected: {preferences.narrativeDensity},
                onSelectionChanged: (selection) => _updatePreferences(
                  ref,
                  project,
                  WorldPreferences(
                    gameType: preferences.gameType,
                    narrativeDensity: selection.first,
                    socialSimulationEnabled:
                        preferences.socialSimulationEnabled,
                    ambientChatChance: preferences.ambientChatChance,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                preferences.narrativeDensity == NarrativeDensity.immersive
                    ? '行动 1000–1400 字 · 判词 1200–1800 字 · 重点资料 5000–8000 字'
                    : '行动 120–250 字 · 判词 150–300 字',
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: preferences.socialSimulationEnabled,
                title: const AppText('AI 社交模拟'),
                subtitle: const AppText('关闭后不会自动生成群聊和回合间闲聊，也不会产生相关 Token 消耗。'),
                onChanged: (enabled) => _updatePreferences(
                  ref,
                  project,
                  WorldPreferences(
                    gameType: preferences.gameType,
                    narrativeDensity: preferences.narrativeDensity,
                    socialSimulationEnabled: enabled,
                    ambientChatChance: preferences.ambientChatChance,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '主持权限',
          subtitle: '流程、裁定、叙述和正式设定可以分别接管。',
          child: Column(
            children: [
              for (final kind in HostAuthorityKind.values)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value:
                      authority.controllerFor(kind) ==
                      AuthorityController.human,
                  title: AppText(_authorityLabel(kind)),
                  subtitle: AppText(
                    authority.controllerFor(kind) == AuthorityController.human
                        ? '当前由你控制'
                        : '当前交给 AI',
                  ),
                  onChanged: (human) => _updateAuthority(
                    ref,
                    project,
                    authority,
                    kind,
                    human ? AuthorityController.human : AuthorityController.ai,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '实体席位',
          subtitle: '接管会暂停该实体的 AI 控制；释放后 AI 从正式状态继续。',
          child: entities.when(
            data: (items) {
              final visibleItems = items
                  .where((item) => !factionTypeIds.contains(item.typeId))
                  .toList(growable: false);
              if (visibleItems.isEmpty) return const AppText('还没有可接管的角色或政权。');
              return Column(
                children: [
                  for (final record in visibleItems)
                    _SeatTile(
                      record: record,
                      onConfigure: () => _configureSeat(
                        context,
                        ref,
                        record,
                        profiles.value ?? const <ProviderProfileRecord>[],
                      ),
                      onToggle: () async {
                        final entity = entityFromRecord(record);
                        final next = entity.seat.mode == ControllerMode.human
                            ? ControllerMode.aiAssist
                            : ControllerMode.human;
                        if (next == ControllerMode.human) {
                          ref.read(modelRequestCoordinatorProvider).cancelAll();
                        }
                        await SimulationService(
                          ref.read(databaseProvider),
                        ).setSeatMode(record: record, mode: next);
                        if (next == ControllerMode.human) {
                          await ref
                              .read(databaseProvider)
                              .commitPerspectiveChange(
                                projectId: project.id,
                                perspective: PerspectiveMode.immersive,
                                immersiveEntityId: record.id,
                              );
                        }
                      },
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => AppText(error.toString()),
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '模型服务',
          subtitle: '密钥保存在系统安全存储中，不会进入世界存档。',
          trailing: FilledButton.tonalIcon(
            onPressed: () => _addProvider(context, ref),
            icon: const Icon(Icons.add),
            label: const AppText('添加'),
          ),
          child: profiles.when(
            data: (items) {
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: AppText('尚未添加模型服务。AI 席位暂时只能由人类控制。'),
                );
              }
              return Column(
                children: [
                  for (final profile in items)
                    _ProviderTile(
                      profile: profile,
                      onChooseModel: () =>
                          chooseProviderDefaultModel(context, ref, profile),
                      onTest: () => _testProvider(context, ref, profile),
                      onDelete: () =>
                          deleteModelProviderProfile(context, ref, profile),
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => AppText(error.toString()),
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '自动运行保护',
          subtitle: '默认逐步确认；自动模式会在每次调用前预留 Token 和可选费用预算。',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: AppText('宏观回合 ≤ 5')),
                  Chip(label: AppText('场景步骤 ≤ 20')),
                  Chip(label: AppText('默认 Token ≤ 50,000')),
                  Chip(label: AppText('并发 1–5')),
                ],
              ),
              const SizedBox(height: 10),
              AppText(
                '费用是根据下方价格和模型报告的用量估算；实际金额以服务商账单为准。'
                '启用费用上限时，缺少价格的模型会在请求前停止。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '模型费用价格表',
          subtitle: '按模型服务和精确模型名维护输入/输出单价；价格不会写入世界存档。',
          trailing: FilledButton.tonalIcon(
            onPressed: (profiles.value ?? const []).isEmpty
                ? null
                : () =>
                      _editModelPrice(context, ref, profiles.value ?? const []),
            icon: const Icon(Icons.add),
            label: const AppText('添加价格'),
          ),
          child: prices.when(
            data: (items) {
              if (items.isEmpty) {
                return const AppText('尚未配置价格。仍可使用 Token 上限，但不能启用费用上限。');
              }
              final profileById = {
                for (final profile
                    in profiles.value ?? const <ProviderProfileRecord>[])
                  profile.id: profile,
              };
              return Column(
                children: [
                  for (final price in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.attach_money),
                      ),
                      title: AppText(
                        '${profileById[price.providerProfileId]?.name ?? '已移除的服务'}'
                        ' · ${price.model}',
                      ),
                      subtitle: Text(
                        '${appText(context, '输入 \$${price.inputUsdPerMillion.toStringAsFixed(4)} / 100万')}'
                        ' · ${appText(context, '输出 \$${price.outputUsdPerMillion.toStringAsFixed(4)} / 100万')}'
                        '${price.sourceLabel.isEmpty ? '' : '\n${price.sourceLabel}'}',
                      ),
                      isThreeLine: price.sourceLabel.isNotEmpty,
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: appText(context, '编辑价格'),
                            onPressed: () => _editModelPrice(
                              context,
                              ref,
                              profiles.value ?? const [],
                              existing: price,
                            ),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: appText(context, '删除价格'),
                            onPressed: () => ref
                                .read(databaseProvider)
                                .deleteModelPrice(price.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => AppText(error.toString()),
          ),
        ),
      ],
    );
  }

  Future<void> _updatePerspective(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    PerspectiveMode perspective,
    List<WorldEntityRecord> entities,
  ) async {
    if (perspective == PerspectiveMode.creator) {
      await ref
          .read(databaseProvider)
          .commitPerspectiveChange(
            projectId: project.id,
            perspective: perspective,
          );
      return;
    }
    if (entities.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('请先创建一个可扮演实体。')));
      }
      return;
    }
    var selectedId = entities.first.id;
    final accepted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('选择沉浸身份'),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  '进入后，工作台只显示这个身份的正式状态、已知事实、可见关系与公开历史。'
                  '你在创作者视角已经看过的信息无法从记忆中抹去。',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedId,
                  decoration: InputDecoration(
                    labelText: appText(context, '扮演实体'),
                  ),
                  items: [
                    for (final entity in entities)
                      DropdownMenuItem(
                        value: entity.id,
                        child: AppText(entity.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedId = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, selectedId),
              child: const AppText('进入沉浸视角'),
            ),
          ],
        ),
      ),
    );
    if (accepted == null) return;
    ref.read(modelRequestCoordinatorProvider).cancelAll();
    final selectedRecord = entities.firstWhere(
      (entity) => entity.id == accepted,
    );
    if (entityFromRecord(selectedRecord).seat.mode != ControllerMode.human) {
      await SimulationService(
        ref.read(databaseProvider),
      ).setSeatMode(record: selectedRecord, mode: ControllerMode.human);
    }
    await ref
        .read(databaseProvider)
        .commitPerspectiveChange(
          projectId: project.id,
          perspective: perspective,
          immersiveEntityId: accepted,
        );
  }

  Future<void> _updatePreferences(
    WidgetRef ref,
    ProjectRecord project,
    WorldPreferences preferences,
  ) {
    final settings = decodeJsonMap(project.settingsJson);
    return ref
        .read(databaseProvider)
        .updateProjectSettings(
          projectId: project.id,
          settings: preferences.applyTo(settings),
        );
  }

  Future<void> _updateAuthority(
    WidgetRef ref,
    ProjectRecord project,
    HostAuthority current,
    HostAuthorityKind kind,
    AuthorityController controller,
  ) async {
    if (controller == AuthorityController.human &&
        current.controllerFor(kind) != AuthorityController.human) {
      ref.read(modelRequestCoordinatorProvider).cancelAll();
    }
    final next = HostAuthority(
      flow: kind == HostAuthorityKind.flow ? controller : current.flow,
      adjudication: kind == HostAuthorityKind.adjudication
          ? controller
          : current.adjudication,
      narration: kind == HostAuthorityKind.narration
          ? controller
          : current.narration,
      canonManagement: kind == HostAuthorityKind.canonManagement
          ? controller
          : current.canonManagement,
    );
    await ref
        .read(databaseProvider)
        .commitHostAuthorityChange(
          projectId: project.id,
          authority: next,
          kind: kind,
        );
  }

  Future<void> _addProvider(BuildContext context, WidgetRef ref) async {
    await showAddModelProviderDialog(context, ref);
  }

  Future<void> _editModelPrice(
    BuildContext context,
    WidgetRef ref,
    List<ProviderProfileRecord> profiles, {
    ModelPriceRecord? existing,
  }) async {
    if (profiles.isEmpty) return;
    var profileId = existing?.providerProfileId ?? profiles.first.id;
    if (!profiles.any((profile) => profile.id == profileId)) {
      profileId = profiles.first.id;
    }
    final selectedProfile = profiles.firstWhere(
      (profile) => profile.id == profileId,
    );
    final model = TextEditingController(
      text: existing?.model ?? selectedProfile.defaultModel,
    );
    final input = TextEditingController(
      text: existing?.inputUsdPerMillion.toString() ?? '',
    );
    final output = TextEditingController(
      text: existing?.outputUsdPerMillion.toString() ?? '',
    );
    final source = TextEditingController(text: existing?.sourceLabel ?? '');
    String? errorText;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText(existing == null ? '添加模型价格' : '编辑模型价格'),
          content: SizedBox(
            width: 580,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: profileId,
                    decoration: InputDecoration(
                      labelText: appText(context, '模型服务'),
                    ),
                    items: profiles
                        .map(
                          (profile) => DropdownMenuItem(
                            value: profile.id,
                            child: AppText(profile.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() {
                        profileId = value;
                        final profile = profiles.firstWhere(
                          (item) => item.id == value,
                        );
                        if (model.text.trim().isEmpty) {
                          model.text = profile.defaultModel;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model,
                    decoration: InputDecoration(
                      labelText: appText(context, '精确模型名称'),
                      helperText: appText(context, '必须与席位配置中的模型名称完全一致。'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: input,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: appText(context, '输入 USD / 100万 Token'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: output,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: appText(context, '输出 USD / 100万 Token'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: source,
                    decoration: InputDecoration(
                      labelText: appText(context, '价格来源或生效日期（可选）'),
                      hintText: appText(context, '例如：服务商控制台，2026-07-25'),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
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
                final inputValue = double.tryParse(input.text.trim());
                final outputValue = double.tryParse(output.text.trim());
                if (model.text.trim().isEmpty ||
                    inputValue == null ||
                    outputValue == null ||
                    !inputValue.isFinite ||
                    !outputValue.isFinite ||
                    inputValue < 0 ||
                    outputValue < 0) {
                  setDialogState(() => errorText = '请填写模型名称和非负的输入、输出价格。');
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const AppText('保存'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    await ref
        .read(databaseProvider)
        .saveModelPrice(
          id: existing?.id,
          providerProfileId: profileId,
          model: model.text.trim(),
          inputUsdPerMillion: double.parse(input.text.trim()),
          outputUsdPerMillion: double.parse(output.text.trim()),
          sourceLabel: source.text.trim(),
        );
  }

  Future<void> _configureSeat(
    BuildContext context,
    WidgetRef ref,
    WorldEntityRecord record,
    List<ProviderProfileRecord> profiles,
  ) async {
    final entity = entityFromRecord(record);
    var mode = entity.seat.mode;
    var profileId =
        profiles.any((profile) => profile.id == entity.seat.providerProfileId)
        ? entity.seat.providerProfileId
        : profiles.firstOrNull?.id;
    final model = TextEditingController(text: entity.seat.model);
    if (model.text.isEmpty && profileId != null) {
      model.text = profiles
          .firstWhere((profile) => profile.id == profileId)
          .defaultModel;
    }
    var fallbackProfileId =
        profiles.any(
          (profile) => profile.id == entity.seat.fallbackProviderProfileId,
        )
        ? entity.seat.fallbackProviderProfileId
        : null;
    final fallbackModel = TextEditingController(
      text: entity.seat.fallbackModel,
    );
    if (fallbackModel.text.isEmpty && fallbackProfileId != null) {
      fallbackModel.text = profiles
          .firstWhere((profile) => profile.id == fallbackProfileId)
          .defaultModel;
    }
    var fallbackEnabled = entity.seat.fallbackEnabled;
    final systemPrompt = TextEditingController(text: entity.seat.systemPrompt);
    final goals = TextEditingController(text: entity.seat.goals.join('\n'));
    final maxTokens = TextEditingController(
      text: entity.seat.maxOutputTokens.toString(),
    );
    var temperature = entity.seat.temperature;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText('配置席位 · ${entity.name}'),
          content: SizedBox(
            width: 640,
            height: MediaQuery.sizeOf(context).height * 0.65,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  DropdownButtonFormField<ControllerMode>(
                    initialValue: mode,
                    decoration: InputDecoration(
                      labelText: appText(context, '控制方式'),
                    ),
                    items: ControllerMode.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: AppText(_modeLabel(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => mode = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: profileId,
                    decoration: InputDecoration(
                      labelText: appText(context, '模型服务'),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: AppText('不分配模型'),
                      ),
                      ...profiles.map(
                        (profile) => DropdownMenuItem<String?>(
                          value: profile.id,
                          child: AppText(profile.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        profileId = value;
                        if (value != null) {
                          final selected = profiles.firstWhere(
                            (profile) => profile.id == value,
                          );
                          if (model.text.isEmpty) {
                            model.text = selected.defaultModel;
                          }
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model,
                    decoration: InputDecoration(
                      labelText: appText(context, '模型名称'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: fallbackProfileId,
                    decoration: InputDecoration(
                      labelText: appText(context, '备用模型服务'),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: AppText('不配置备用模型'),
                      ),
                      ...profiles.map(
                        (profile) => DropdownMenuItem<String?>(
                          value: profile.id,
                          child: AppText(profile.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        fallbackProfileId = value;
                        fallbackEnabled =
                            fallbackEnabled && fallbackProfileId != null;
                        if (value != null) {
                          fallbackModel.text = profiles
                              .firstWhere((profile) => profile.id == value)
                              .defaultModel;
                        } else {
                          fallbackModel.clear();
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: fallbackModel,
                    decoration: InputDecoration(
                      labelText: appText(context, '备用模型名称'),
                      helperText: appText(context, '主模型发生可回退故障时最多调用一次。'),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: fallbackEnabled,
                    title: const AppText('预先授权使用备用模型'),
                    subtitle: const AppText('可能把同一席位上下文发送给另一服务商，并产生额外费用。'),
                    onChanged: fallbackProfileId == null
                        ? null
                        : (value) {
                            setDialogState(() => fallbackEnabled = value);
                          },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: goals,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: appText(context, '目标（每行一项）'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: systemPrompt,
                    minLines: 4,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: appText(context, '身份与决策风格'),
                      hintText: appText(context, '不要在这里写其他实体不应知道的秘密。'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: maxTokens,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: appText(context, '单次最大输出 Token'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText('创造度 ${temperature.toStringAsFixed(1)}'),
                            Slider(
                              value: temperature.clamp(0, 2),
                              max: 2,
                              divisions: 20,
                              onChanged: (value) {
                                setDialogState(() => temperature = value);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                final primaryModel = model.text.trim();
                final secondaryModel = fallbackModel.text.trim();
                final fallbackValid =
                    !fallbackEnabled ||
                    (fallbackProfileId != null &&
                        secondaryModel.isNotEmpty &&
                        (fallbackProfileId != profileId ||
                            secondaryModel != primaryModel));
                if (fallbackValid) Navigator.pop(dialogContext, true);
              },
              child: const AppText('保存席位'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    final fallbackChanged =
        fallbackEnabled &&
        (!entity.seat.fallbackEnabled ||
            entity.seat.fallbackProviderProfileId != fallbackProfileId ||
            entity.seat.fallbackModel != fallbackModel.text.trim());
    if (fallbackChanged) {
      final fallbackProfile = profiles.firstWhere(
        (profile) => profile.id == fallbackProfileId,
      );
      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const AppText('确认备用模型授权'),
          content: AppText(
            '当主模型发生超时、限流、拒绝、上下文超长、服务端错误或'
            '结构化输出失败时，World-Weaver 将最多尝试一次'
            '“${fallbackProfile.name} / ${fallbackModel.text.trim()}”。\n\n'
            '同一席位上下文会发送给该服务商，并可能产生额外费用。'
            '身份验证失败和用户取消不会触发回退。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('不授权'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const AppText('确认授权一次回退'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    final updatedSeat = AgentSeat(
      mode: mode,
      providerProfileId: profileId,
      model: model.text.trim().isEmpty ? null : model.text.trim(),
      systemPrompt: systemPrompt.text.trim(),
      goals: goals.text
          .split('\n')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false),
      maxOutputTokens: int.tryParse(maxTokens.text) ?? 1200,
      temperature: temperature,
      fallbackProviderProfileId: fallbackProfileId,
      fallbackModel: fallbackModel.text.trim().isEmpty
          ? null
          : fallbackModel.text.trim(),
      fallbackEnabled: fallbackEnabled,
    );
    if (updatedSeat.mode == ControllerMode.human &&
        entity.seat.mode != ControllerMode.human) {
      ref.read(modelRequestCoordinatorProvider).cancelAll();
    }
    await SimulationService(
      ref.read(databaseProvider),
    ).configureSeat(record: record, seat: updatedSeat);
  }

  Future<void> _testProvider(
    BuildContext context,
    WidgetRef ref,
    ProviderProfileRecord profile,
  ) async {
    await testModelProviderConnection(context, ref, profile);
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 3),
                      AppText(
                        subtitle,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({
    required this.record,
    required this.onToggle,
    required this.onConfigure,
  });

  final WorldEntityRecord record;
  final VoidCallback onToggle;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final entity = entityFromRecord(record);
    final human = entity.seat.mode == ControllerMode.human;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        child: Icon(human ? Icons.person : Icons.smart_toy_outlined),
      ),
      title: AppText(entity.name),
      subtitle: AppText(
        human
            ? '你正在扮演'
            : '${_modeLabel(entity.seat.mode)}'
                  '${entity.seat.model == null ? '' : ' · ${entity.seat.model}'}',
      ),
      trailing: Wrap(
        spacing: 6,
        children: [
          OutlinedButton.icon(
            onPressed: onConfigure,
            icon: const Icon(Icons.tune, size: 18),
            label: const AppText('模型与角色'),
          ),
          FilledButton.tonal(
            onPressed: onToggle,
            child: AppText(human ? '释放' : '接管'),
          ),
        ],
      ),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({
    required this.profile,
    required this.onChooseModel,
    required this.onTest,
    required this.onDelete,
  });

  final ProviderProfileRecord profile;
  final VoidCallback onChooseModel;
  final VoidCallback onTest;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final preset = ProviderCatalog.byId(profile.providerKind);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(child: Icon(Icons.memory)),
      title: AppText(profile.name),
      subtitle: AppText(
        '${preset.name} · '
        '${profile.defaultModel.isEmpty ? '尚未选择模型' : profile.defaultModel}',
      ),
      trailing: Wrap(
        spacing: 4,
        children: [
          TextButton(onPressed: onChooseModel, child: const AppText('选择模型')),
          PopupMenuButton<String>(
            tooltip: appText(context, '更多操作'),
            onSelected: (value) {
              switch (value) {
                case 'test':
                  onTest();
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'test', child: AppText('测试连接')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'delete', child: AppText('删除模型服务')),
            ],
          ),
        ],
      ),
    );
  }
}

String _authorityLabel(HostAuthorityKind kind) => switch (kind) {
  HostAuthorityKind.flow => '流程主持',
  HostAuthorityKind.adjudication => '裁定主持',
  HostAuthorityKind.narration => '叙述主持',
  HostAuthorityKind.canonManagement => '设定管理',
};

String _modeLabel(ControllerMode mode) => switch (mode) {
  ControllerMode.aiAuto => 'AI 自动控制',
  ControllerMode.aiAssist => 'AI 建议，人类确认',
  ControllerMode.human => '人类控制',
  ControllerMode.inactive => '暂停',
};
