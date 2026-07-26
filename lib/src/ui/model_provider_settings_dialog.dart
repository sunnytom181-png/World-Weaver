import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../localization/app_locale.dart';
import '../models/adapter_factory.dart';
import '../models/model_provider.dart';
import '../models/provider_catalog.dart';
import '../models/provider_profile_deletion_service.dart';
import '../models/provider_profile_secrets.dart';
import '../models/provider_runtime.dart';
import '../models/structured_reasoning.dart';
import '../state/providers.dart';

class ModelProviderSettingsDialog extends ConsumerWidget {
  const ModelProviderSettingsDialog({super.key, required this.onStartTutorial});

  final VoidCallback onStartTutorial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(providerProfilesProvider);
    final localeScope = AppLocaleScope.of(context);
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
                    child: AppText(
                      '全局设置',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: appText(context, '关闭'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    AppText(
                      '模型服务在所有世界之间共享；世界数据本身仍分别保存在本机。',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.translate_outlined),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  '界面语言',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                SizedBox(height: 2),
                                AppText('切换后立即生效，并会在下次启动时保留。'),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          DropdownButton<AppLanguage>(
                            value: localeScope.language,
                            onChanged: (language) {
                              if (language != null) {
                                localeScope.onLanguageChanged(language);
                              }
                            },
                            items: [
                              for (final language in AppLanguage.values)
                                DropdownMenuItem(
                                  value: language,
                                  child: AppText(language.nativeName),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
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
                                    AppText(
                                      '帮助与学习',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSecondaryContainer,
                                          ),
                                    ),
                                    AppText(
                                      '忘记怎么玩时，可以随时重新走一遍完整教程。',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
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
                            label: const AppText('重新开始教程'),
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
                          child: AppText(
                            '模型服务',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              showAddModelProviderDialog(context, ref),
                          icon: const Icon(Icons.add),
                          label: const AppText('添加模型服务'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const AppText('API 密钥和自定义请求头值只保存在系统安全存储中。'),
                    const SizedBox(height: 12),
                    profiles.when(
                      data: (items) {
                        if (items.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: AppText(
                              '尚未添加模型服务。\n'
                              '你可以先创建世界，之后再回到这里配置。',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (
                              var index = 0;
                              index < items.length;
                              index++
                            ) ...[
                              Builder(
                                builder: (context) {
                                  final profile = items[index];
                                  final preset = ProviderCatalog.byId(
                                    profile.providerKind,
                                  );
                                  final reasoningStrategy =
                                      structuredReasoningStrategyFromSettings(
                                        decodeProviderSettings(
                                          profile.settingsJson,
                                        ),
                                      );
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 6,
                                    ),
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.memory),
                                    ),
                                    title: AppText(profile.name),
                                    subtitle: Text(
                                      '${preset.name} · '
                                      '${profile.defaultModel.isEmpty ? appText(context, '尚未选择模型') : profile.defaultModel}\n'
                                      '${appText(context, '生成策略')}：${appText(context, reasoningStrategy.label)} · '
                                      '${appText(context, profile.enabled ? '已启用' : '已停用')}',
                                    ),
                                    isThreeLine: true,
                                    trailing: Wrap(
                                      spacing: 4,
                                      children: [
                                        TextButton(
                                          onPressed: () =>
                                              chooseProviderDefaultModel(
                                                context,
                                                ref,
                                                profile,
                                              ),
                                          child: const AppText('选择模型'),
                                        ),
                                        PopupMenuButton<String>(
                                          tooltip: appText(context, '更多操作'),
                                          onSelected: (value) {
                                            switch (value) {
                                              case 'reasoning':
                                                chooseProviderReasoningStrategy(
                                                  context,
                                                  ref,
                                                  profile,
                                                );
                                              case 'test':
                                                testModelProviderConnection(
                                                  context,
                                                  ref,
                                                  profile,
                                                );
                                              case 'delete':
                                                deleteModelProviderProfile(
                                                  context,
                                                  ref,
                                                  profile,
                                                );
                                            }
                                          },
                                          itemBuilder: (context) => const [
                                            PopupMenuItem(
                                              value: 'reasoning',
                                              child: ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                leading: Icon(
                                                  Icons.psychology_outlined,
                                                ),
                                                title: AppText('生成策略'),
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 'test',
                                              child: ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                leading: Icon(
                                                  Icons.network_check,
                                                ),
                                                title: AppText('测试连接'),
                                              ),
                                            ),
                                            PopupMenuDivider(),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                leading: Icon(
                                                  Icons.delete_outline,
                                                ),
                                                title: AppText('删除模型服务'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              if (index != items.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (error, stackTrace) => AppText('读取模型服务失败：$error'),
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
                          child: AppText(
                            '密钥不会进入世界数据库、日志、Git 或 .worldsim 存档。'
                            '连接测试可能产生服务商请求和少量费用。',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
  var loadingModels = false;
  var discoveredModels = <String>[];
  var reasoningStrategy = StructuredReasoningStrategy.automatic;
  String? keyHint;
  String? modelStatus;
  String? headerError;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) {
        void selectPreset(ProviderPreset value, {bool fromKey = false}) {
          preset = value;
          headerError = null;
          modelStatus = null;
          discoveredModels = value.suggestedModels.toList();
          name.text = value.name;
          baseUrl.text = value.baseUrl;
          model.text = value.suggestedModels.firstOrNull ?? '';
          if (!fromKey) keyHint = null;
        }

        Future<void> loadModels() async {
          final rawKey = apiKey.text.trim();
          if (preset.requiresApiKey && rawKey.isEmpty) {
            setDialogState(() => modelStatus = '先填入 API 密钥。');
            return;
          }
          Map<String, String> headers;
          try {
            headers = {
              for (final header in parseCustomHeaderLines(customHeaders.text))
                header.name: header.value,
            };
          } on FormatException catch (error) {
            setDialogState(() {
              headerError = error.message;
              modelStatus = '请先检查自定义请求头。';
            });
            return;
          }
          setDialogState(() {
            loadingModels = true;
            modelStatus = '正在向 ${preset.name} 读取模型…';
          });
          try {
            final adapter = ModelAdapterFactory.create(
              preset: preset,
              profileId: 'draft-${const Uuid().v4()}',
              displayName: name.text.trim().isEmpty
                  ? preset.name
                  : name.text.trim(),
              baseUrl: baseUrl.text.trim(),
              apiKey: rawKey.isEmpty ? null : rawKey,
              customHeaders: headers,
            );
            final models = await adapter.listModels(
              requestId: const Uuid().v4(),
            );
            if (!dialogContext.mounted) return;
            final uniqueModels = models.toSet().toList()..sort();
            setDialogState(() {
              discoveredModels = uniqueModels;
              if (uniqueModels.isNotEmpty &&
                  !uniqueModels.contains(model.text.trim())) {
                model.text = uniqueModels.first;
              }
              modelStatus = uniqueModels.isEmpty
                  ? '连接成功，但服务商没有返回模型列表。你仍可以手动填写。'
                  : '已读取 ${uniqueModels.length} 个可用模型。';
            });
          } on Object catch (error) {
            if (!dialogContext.mounted) return;
            setDialogState(() {
              modelStatus = '读取失败：$error';
            });
          } finally {
            if (dialogContext.mounted) {
              setDialogState(() => loadingModels = false);
            }
          }
        }

        return AlertDialog(
          title: const AppText('添加模型服务'),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<ProviderPreset>(
                    key: ValueKey(preset.id),
                    initialValue: preset,
                    decoration: InputDecoration(
                      labelText: appText(context, '服务商'),
                    ),
                    items: ProviderCatalog.presets
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: AppText(item.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() => selectPreset(value));
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: name,
                    decoration: InputDecoration(
                      labelText: appText(context, '这条配置的名称'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: baseUrl,
                    decoration: InputDecoration(labelText: 'Base URL'),
                  ),
                  if (preset.requiresApiKey ||
                      preset.id == 'custom_openai') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: apiKey,
                      obscureText: obscure,
                      enableSuggestions: false,
                      autocorrect: false,
                      onChanged: (value) {
                        final detection = ProviderCatalog.detectKey(value);
                        setDialogState(() {
                          keyHint = detection.message;
                          if (detection.confidence ==
                                  ProviderKeyDetectionConfidence.confident &&
                              detection.providerId != null &&
                              detection.providerId != preset.id) {
                            selectPreset(
                              ProviderCatalog.byId(detection.providerId!),
                              fromKey: true,
                            );
                            keyHint = detection.message;
                          }
                        });
                      },
                      decoration: InputDecoration(
                        labelText: appText(context, 'API 密钥'),
                        helperText: keyHint?.isEmpty ?? true
                            ? '密钥只保存在系统安全存储中。'
                            : keyHint,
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
                        labelText: appText(context, '自定义请求头（可选）'),
                        hintText:
                            'X-Organization: org-id\n'
                            'Authorization: custom-token',
                        helperText: appText(context, '每行一项，请求头值同样只保存在安全存储中。'),
                        errorText: headerError,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: loadingModels ? null : loadModels,
                      icon: loadingModels
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh),
                      label: const AppText('验证并读取模型'),
                    ),
                  ),
                  if (modelStatus != null) ...[
                    const SizedBox(height: 6),
                    AppText(
                      modelStatus!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (discoveredModels.isNotEmpty)
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'draft-model-${model.text}-${discoveredModels.length}',
                      ),
                      initialValue: discoveredModels.contains(model.text.trim())
                          ? model.text.trim()
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: appText(context, '默认模型'),
                      ),
                      items: discoveredModels
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: AppText(
                                item,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) model.text = value;
                      },
                    )
                  else
                    TextField(
                      controller: model,
                      decoration: InputDecoration(
                        labelText: appText(context, '默认模型或接入点 ID'),
                        helperText: appText(context, '读取不到列表时，可以手动填写。'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<StructuredReasoningStrategy>(
                    initialValue: reasoningStrategy,
                    decoration: InputDecoration(
                      labelText: appText(context, '结构化生成策略'),
                      helperText: appText(
                        context,
                        reasoningStrategy.description,
                      ),
                    ),
                    items: [
                      for (final strategy in StructuredReasoningStrategy.values)
                        DropdownMenuItem(
                          value: strategy,
                          child: AppText(strategy.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => reasoningStrategy = value);
                      }
                    },
                  ),
                  if (preset.note.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    AppText(
                      preset.note,
                      style: Theme.of(context).textTheme.bodySmall,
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
              onPressed: loadingModels
                  ? null
                  : () {
                      final canSave =
                          name.text.trim().isNotEmpty &&
                          baseUrl.text.trim().isNotEmpty &&
                          model.text.trim().isNotEmpty &&
                          (!preset.requiresApiKey ||
                              apiKey.text.trim().isNotEmpty);
                      if (!canSave) {
                        setDialogState(() {
                          modelStatus = '请把名称、地址、模型和密钥补完整。';
                        });
                        return;
                      }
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
              child: const AppText('保存'),
            ),
          ],
        );
      },
    ),
  );

  final selectedPreset = preset;
  final savedName = name.text.trim();
  final savedBaseUrl = baseUrl.text.trim();
  final savedModel = model.text.trim();
  final savedApiKey = apiKey.text.trim();
  final savedHeaders = customHeaders.text;
  final savedReasoningStrategy = reasoningStrategy;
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
      settings: settingsWithStructuredReasoningStrategy(
        settings: {'protocol': selectedPreset.protocol.name},
        strategy: savedReasoningStrategy,
      ),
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

Future<void> chooseProviderReasoningStrategy(
  BuildContext context,
  WidgetRef ref,
  ProviderProfileRecord profile,
) async {
  final currentSettings = decodeProviderSettings(profile.settingsJson);
  var selected = structuredReasoningStrategyFromSettings(currentSettings);
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: AppText('${profile.name} 的生成策略'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StructuredReasoningStrategy>(
                initialValue: selected,
                decoration: InputDecoration(
                  labelText: appText(context, '结构化生成策略'),
                ),
                items: [
                  for (final strategy in StructuredReasoningStrategy.values)
                    DropdownMenuItem(
                      value: strategy,
                      child: AppText(strategy.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => selected = value);
                },
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  selected.description,
                  style: Theme.of(context).textTheme.bodySmall,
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
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('保存'),
          ),
        ],
      ),
    ),
  );
  if (accepted != true) return;
  await ref
      .read(databaseProvider)
      .saveProviderProfile(
        id: profile.id,
        name: profile.name,
        providerKind: profile.providerKind,
        baseUrl: profile.baseUrl,
        defaultModel: profile.defaultModel,
        credentialAlias: profile.credentialAlias,
        settings: settingsWithStructuredReasoningStrategy(
          settings: currentSettings,
          strategy: selected,
        ),
        enabled: profile.enabled,
      );
  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText('生成策略已改为 ${selected.label}')));
}

Future<void> chooseProviderDefaultModel(
  BuildContext context,
  WidgetRef ref,
  ProviderProfileRecord profile,
) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    SnackBar(content: AppText('正在读取 ${profile.name} 的模型…')),
  );
  List<String> models;
  try {
    final runtime = await resolveProviderRuntime(
      profile: profile,
      credentials: ref.read(credentialStoreProvider),
    );
    models = await runtime.adapter.listModels(requestId: const Uuid().v4());
    models = models.toSet().toList()..sort();
  } on Object catch (error) {
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: AppText('读取模型失败：$error')));
    return;
  }
  if (!context.mounted) return;
  messenger.hideCurrentSnackBar();
  if (models.isEmpty) {
    messenger.showSnackBar(const SnackBar(content: AppText('服务商没有返回可选模型。')));
    return;
  }
  var selected = models.contains(profile.defaultModel)
      ? profile.defaultModel
      : models.first;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: AppText('选择 ${profile.name} 的默认模型'),
        content: SizedBox(
          width: 480,
          child: DropdownButtonFormField<String>(
            initialValue: selected,
            isExpanded: true,
            decoration: InputDecoration(labelText: appText(context, '模型')),
            items: models
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: AppText(item, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              if (value != null) setState(() => selected = value);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('设为默认'),
          ),
        ],
      ),
    ),
  );
  if (accepted != true) return;
  await ref
      .read(databaseProvider)
      .saveProviderProfile(
        id: profile.id,
        name: profile.name,
        providerKind: profile.providerKind,
        baseUrl: profile.baseUrl,
        defaultModel: selected,
        credentialAlias: profile.credentialAlias,
        settings: decodeProviderSettings(profile.settingsJson),
        enabled: profile.enabled,
      );
  if (!context.mounted) return;
  messenger.showSnackBar(SnackBar(content: AppText('默认模型已改为 $selected')));
}

Future<void> deleteModelProviderProfile(
  BuildContext context,
  WidgetRef ref,
  ProviderProfileRecord profile,
) async {
  final service = ProviderProfileDeletionService(
    database: ref.read(databaseProvider),
    credentials: ref.read(credentialStoreProvider),
  );
  ProviderProfileDeletionImpact impact;
  try {
    impact = await service.inspect(profile.id);
  } on Object catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText('无法读取模型服务引用：$error')));
    return;
  }
  if (!context.mounted) return;

  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(
        Icons.delete_outline,
        color: Theme.of(dialogContext).colorScheme.error,
      ),
      title: AppText('删除“${profile.name}”？'),
      content: SizedBox(
        width: 480,
        child: AppText(
          impact.affectedSeatCount == 0
              ? '这会删除服务配置、模型价格和系统安全存储里的密钥。世界内容不会被删除。'
              : '有 ${impact.primarySeatCount} 个席位正在把它作为主模型，'
                    '${impact.fallbackSeatCount} 个席位把它作为备用模型。'
                    '删除后，使用主模型的 AI 席位会暂停，备用模型引用会被清除。\n\n'
                    '世界内容不会被删除。',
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
          child: const AppText('删除模型服务'),
        ),
      ],
    ),
  );
  if (accepted != true) return;

  ref.read(modelRequestCoordinatorProvider).cancelAll();
  try {
    final result = await service.delete(profile.id);
    if (!context.mounted) return;
    final message = result.credentialsFullyRemoved
        ? '已删除 ${profile.name}'
        : '配置已删除，但有 ${result.credentialCleanupFailureCount} 项安全凭据未能清理。';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText(message)));
  } on Object catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText('删除失败：$error')));
  }
}

Future<void> testModelProviderConnection(
  BuildContext context,
  WidgetRef ref,
  ProviderProfileRecord profile,
) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(content: AppText('正在测试 ${profile.name}…')));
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
      content: AppText(result.message),
      backgroundColor: result.success
          ? Theme.of(context).colorScheme.secondary
          : Theme.of(context).colorScheme.error,
    ),
  );
}
