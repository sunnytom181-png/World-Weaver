import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../models/adapter_factory.dart';
import '../../models/provider_catalog.dart';
import '../../simulation/simulation_service.dart';
import '../../state/providers.dart';

class ControlPage extends ConsumerWidget {
  const ControlPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final entities = ref.watch(entitiesProvider(projectId));
    final profiles = ref.watch(providerProfilesProvider);
    if (project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final settings = decodeJsonMap(project.settingsJson);
    final perspective = enumByName(
      PerspectiveMode.values,
      settings['perspective'],
      PerspectiveMode.creator,
    );
    final authority = HostAuthority.fromJson(
      (settings['hostAuthority'] as Map<Object?, Object?>? ?? const {}).map(
        (key, value) => MapEntry(key.toString(), value),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('控制台', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        const Text('在不破坏世界连续性的前提下，把任意席位或主持权交给人类。'),
        const SizedBox(height: 18),
        _SectionCard(
          title: '当前视角',
          subtitle: '沉浸视角会隐藏该席位不应知道的事实。',
          child: SegmentedButton<PerspectiveMode>(
            segments: const [
              ButtonSegment(
                value: PerspectiveMode.creator,
                icon: Icon(Icons.visibility_outlined),
                label: Text('创作者'),
              ),
              ButtonSegment(
                value: PerspectiveMode.immersive,
                icon: Icon(Icons.theater_comedy_outlined),
                label: Text('沉浸'),
              ),
            ],
            selected: {perspective},
            onSelectionChanged: (value) {
              _updatePerspective(ref, project, settings, value.first);
            },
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
                  title: Text(_authorityLabel(kind)),
                  subtitle: Text(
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
              if (items.isEmpty) return const Text('还没有可接管的实体。');
              return Column(
                children: [
                  for (final record in items)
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
                        await SimulationService(
                          ref.read(databaseProvider),
                        ).setSeatMode(record: record, mode: next);
                      },
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => Text(error.toString()),
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '模型服务',
          subtitle: '密钥保存在系统安全存储中，不会进入世界存档。',
          trailing: FilledButton.tonalIcon(
            onPressed: () => _addProvider(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('添加'),
          ),
          child: profiles.when(
            data: (items) {
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('尚未添加模型服务。AI 席位暂时只能由人类控制。'),
                );
              }
              return Column(
                children: [
                  for (final profile in items)
                    _ProviderTile(
                      profile: profile,
                      onTest: () => _testProvider(context, ref, profile),
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => Text(error.toString()),
          ),
        ),
        const SizedBox(height: 14),
        const _SectionCard(
          title: '自动运行保护',
          subtitle: '默认逐步确认；自动运行必须受步骤和 Token 限额约束。',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('宏观回合 ≤ 5')),
              Chip(label: Text('场景步骤 ≤ 20')),
              Chip(label: Text('Token ≤ 50,000')),
              Chip(label: Text('并发 ≤ 3')),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _updatePerspective(
    WidgetRef ref,
    ProjectRecord project,
    Map<String, Object?> settings,
    PerspectiveMode perspective,
  ) {
    final updated = Map<String, Object?>.from(settings)
      ..['perspective'] = perspective.name;
    return ref
        .read(databaseProvider)
        .updateProjectSettings(projectId: project.id, settings: updated);
  }

  Future<void> _updateAuthority(
    WidgetRef ref,
    ProjectRecord project,
    HostAuthority current,
    HostAuthorityKind kind,
    AuthorityController controller,
  ) async {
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
    var preset = ProviderCatalog.presets.first;
    final name = TextEditingController(text: preset.name);
    final baseUrl = TextEditingController(text: preset.baseUrl);
    final model = TextEditingController();
    final apiKey = TextEditingController();
    var obscure = true;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('添加模型服务'),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<ProviderPreset>(
                    initialValue: preset,
                    decoration: const InputDecoration(labelText: '服务商'),
                    items: ProviderCatalog.presets
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(item.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() {
                        preset = value;
                        name.text = value.name;
                        baseUrl.text = value.baseUrl;
                        model.text = value.suggestedModels.firstOrNull ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: '配置名称'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: baseUrl,
                    decoration: const InputDecoration(labelText: 'Base URL'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model,
                    decoration: const InputDecoration(
                      labelText: '默认模型或接入点 ID',
                      helperText: '可以稍后从连接测试结果中选择。',
                    ),
                  ),
                  if (preset.requiresApiKey) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: apiKey,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: 'API 密钥',
                        suffixIcon: IconButton(
                          onPressed: () {
                            setDialogState(() => obscure = !obscure);
                          },
                          icon: Icon(
                            obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (preset.note.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        preset.note,
                        style: Theme.of(context).textTheme.bodySmall,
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
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final canSave =
                    name.text.trim().isNotEmpty &&
                    baseUrl.text.trim().isNotEmpty &&
                    (!preset.requiresApiKey || apiKey.text.trim().isNotEmpty);
                if (canSave) Navigator.pop(dialogContext, true);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    final id = const Uuid().v4();
    final alias = preset.requiresApiKey ? id : null;
    if (alias != null) {
      await ref.read(credentialStoreProvider).write(alias, apiKey.text.trim());
    }
    await ref
        .read(databaseProvider)
        .saveProviderProfile(
          id: id,
          name: name.text.trim(),
          providerKind: preset.id,
          baseUrl: baseUrl.text.trim(),
          defaultModel: model.text.trim(),
          credentialAlias: alias,
          settings: {'protocol': preset.protocol.name},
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
          title: Text('配置席位 · ${entity.name}'),
          content: SizedBox(
            width: 640,
            height: 590,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  DropdownButtonFormField<ControllerMode>(
                    initialValue: mode,
                    decoration: const InputDecoration(labelText: '控制方式'),
                    items: ControllerMode.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(_modeLabel(value)),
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
                    decoration: const InputDecoration(labelText: '模型服务'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('不分配模型'),
                      ),
                      ...profiles.map(
                        (profile) => DropdownMenuItem<String?>(
                          value: profile.id,
                          child: Text(profile.name),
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
                    decoration: const InputDecoration(labelText: '模型名称'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: goals,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: '目标（每行一项）'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: systemPrompt,
                    minLines: 4,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: '身份与决策风格',
                      hintText: '不要在这里写其他实体不应知道的秘密。',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: maxTokens,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: '单次最大输出 Token',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('创造度 ${temperature.toStringAsFixed(1)}'),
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
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('保存席位'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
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
      fallbackProviderProfileId: entity.seat.fallbackProviderProfileId,
      fallbackEnabled: entity.seat.fallbackEnabled,
    );
    await ref
        .read(databaseProvider)
        .commitEntityChange(
          entity.copyWith(seat: updatedSeat),
          eventType: 'control.seat.configured',
        );
  }

  Future<void> _testProvider(
    BuildContext context,
    WidgetRef ref,
    ProviderProfileRecord profile,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text('正在测试 ${profile.name}…')));
    final key = profile.credentialAlias == null
        ? null
        : await ref
              .read(credentialStoreProvider)
              .read(profile.credentialAlias!);
    final preset = ProviderCatalog.byId(profile.providerKind);
    final adapter = ModelAdapterFactory.create(
      preset: preset,
      profileId: profile.id,
      displayName: profile.name,
      baseUrl: profile.baseUrl,
      apiKey: key,
    );
    final result = await adapter.testConnection();
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success
            ? Theme.of(context).colorScheme.secondary
            : Theme.of(context).colorScheme.error,
      ),
    );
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
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 3),
                      Text(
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
      title: Text(entity.name),
      subtitle: Text(human ? '你正在控制这个席位' : _modeLabel(entity.seat.mode)),
      trailing: Wrap(
        spacing: 6,
        children: [
          IconButton(
            onPressed: onConfigure,
            tooltip: '配置模型、目标和风格',
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.tonal(
            onPressed: onToggle,
            child: Text(human ? '释放' : '接管'),
          ),
        ],
      ),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({required this.profile, required this.onTest});

  final ProviderProfileRecord profile;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final preset = ProviderCatalog.byId(profile.providerKind);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(child: Icon(Icons.memory)),
      title: Text(profile.name),
      subtitle: Text(
        '${preset.name} · '
        '${profile.defaultModel.isEmpty ? '尚未选择模型' : profile.defaultModel}',
      ),
      trailing: TextButton(onPressed: onTest, child: const Text('测试连接')),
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
