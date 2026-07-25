import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../models/model_provider.dart';
import '../models/provider_catalog.dart';
import '../models/provider_profile_secrets.dart';
import '../models/provider_runtime.dart';
import '../state/providers.dart';

class ModelProviderSettingsDialog extends ConsumerWidget {
  const ModelProviderSettingsDialog({super.key, required this.onStartTutorial});

  final VoidCallback onStartTutorial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(providerProfilesProvider);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.settings_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '全局设置',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '模型服务在所有世界之间共享；世界数据本身仍分别保存在本机。',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 560 ||
                        MediaQuery.textScalerOf(context).scale(1) > 1.25;
                    final explanation = Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.school_outlined,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '帮助与学习',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                              ),
                              Text(
                                '忘记怎么玩时，可以随时重新走一遍完整教程。',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                    final action = FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.pop(context);
                        onStartTutorial();
                      },
                      icon: const Icon(Icons.replay_outlined),
                      label: const Text('重新开始教程'),
                    );
                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          explanation,
                          const SizedBox(height: 12),
                          action,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: explanation),
                        const SizedBox(width: 10),
                        action,
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '模型服务',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => showAddModelProviderDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('添加模型服务'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text('API 密钥和自定义请求头值只保存在系统安全存储中。'),
              const SizedBox(height: 12),
              Expanded(
                child: profiles.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            '尚未添加模型服务。\n'
                            '你可以先创建世界，之后再回到这里配置。',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final profile = items[index];
                        final preset = ProviderCatalog.byId(
                          profile.providerKind,
                        );
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          leading: const CircleAvatar(
                            child: Icon(Icons.memory),
                          ),
                          title: Text(profile.name),
                          subtitle: Text(
                            '${preset.name} · '
                            '${profile.defaultModel.isEmpty ? '尚未选择模型' : profile.defaultModel}\n'
                            '${profile.enabled ? '已启用' : '已停用'}',
                          ),
                          isThreeLine: true,
                          trailing: TextButton(
                            onPressed: () => testModelProviderConnection(
                              context,
                              ref,
                              profile,
                            ),
                            child: const Text('测试连接'),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: Text('读取模型服务失败：$error')),
                ),
              ),
              const Divider(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      '密钥不会进入世界数据库、日志、Git 或 .worldsim 存档。'
                      '连接测试可能产生服务商请求和少量费用。',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showAddModelProviderDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  var preset = ProviderCatalog.presets.first;
  final name = TextEditingController(text: preset.name);
  final baseUrl = TextEditingController(text: preset.baseUrl);
  final model = TextEditingController();
  final apiKey = TextEditingController();
  final customHeaders = TextEditingController();
  var obscure = true;
  String? headerError;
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
                      headerError = null;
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
                    helperText: '必须填写服务商实际支持的模型名称。',
                  ),
                ),
                if (preset.requiresApiKey || preset.id == 'custom_openai') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: apiKey,
                    obscureText: obscure,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'API 密钥',
                      suffixIcon: IconButton(
                        tooltip: obscure ? '显示 API 密钥' : '隐藏 API 密钥',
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
                if (preset.id == 'custom_openai') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: customHeaders,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: '自定义请求头（可选）',
                      hintText:
                          'X-Organization: org-id\n'
                          'Authorization: custom-token',
                      helperText: '每行一项；请求头值不会写入项目数据库或存档。',
                      errorText: headerError,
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
                  model.text.trim().isNotEmpty &&
                  (!preset.requiresApiKey || apiKey.text.trim().isNotEmpty);
              if (!canSave) return;
              if (preset.id == 'custom_openai') {
                try {
                  parseCustomHeaderLines(customHeaders.text);
                } on FormatException catch (error) {
                  setDialogState(() => headerError = error.message);
                  return;
                }
              }
              Navigator.pop(dialogContext, true);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    ),
  );

  final selectedPreset = preset;
  final savedName = name.text.trim();
  final savedBaseUrl = baseUrl.text.trim();
  final savedModel = model.text.trim();
  final savedApiKey = apiKey.text.trim();
  final savedHeaders = customHeaders.text;
  if (accepted != true) return;

  final id = const Uuid().v4();
  final credentials = ref.read(credentialStoreProvider);
  final alias = savedApiKey.isEmpty ? null : id;
  var storedHeaders = const <ProviderCustomHeaderReference>[];
  try {
    if (alias != null) {
      await credentials.write(alias, savedApiKey);
    }
    if (selectedPreset.id == 'custom_openai') {
      storedHeaders = await storeCustomHeaders(
        credentials: credentials,
        profileId: id,
        headers: parseCustomHeaderLines(savedHeaders),
      );
    }
    final settings = settingsWithCustomHeaders(
      settings: {'protocol': selectedPreset.protocol.name},
      references: storedHeaders,
    );
    await ref
        .read(databaseProvider)
        .saveProviderProfile(
          id: id,
          name: savedName,
          providerKind: selectedPreset.id,
          baseUrl: savedBaseUrl,
          defaultModel: savedModel,
          credentialAlias: alias,
          settings: settings,
        );
  } on Object {
    if (alias != null) await credentials.delete(alias);
    await deleteCustomHeaders(
      credentials: credentials,
      references: storedHeaders,
    );
    rethrow;
  }
}

Future<void> testModelProviderConnection(
  BuildContext context,
  WidgetRef ref,
  ProviderProfileRecord profile,
) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(content: Text('正在测试 ${profile.name}…')));
  final operation = ref
      .read(modelRequestCoordinatorProvider)
      .begin('连接测试：${profile.name}');
  ProviderConnectionResult result;
  try {
    final runtime = await resolveProviderRuntime(
      profile: profile,
      credentials: ref.read(credentialStoreProvider),
    );
    operation.cancellation.register(
      operation.id,
      () => runtime.adapter.cancel(operation.id),
    );
    result = await runtime.adapter.testConnection(requestId: operation.id);
  } on Object catch (error) {
    result = ProviderConnectionResult(
      success: false,
      message: error.toString(),
    );
  } finally {
    operation.cancellation.unregister(operation.id);
    operation.complete();
  }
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
