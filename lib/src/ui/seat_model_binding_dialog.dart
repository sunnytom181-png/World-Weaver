import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/provider_runtime.dart';
import '../simulation/simulation_service.dart';
import '../state/providers.dart';

Future<void> showSeatModelBindingDialog(
  BuildContext context,
  WidgetRef ref,
  WorldEntityRecord record,
) async {
  final profiles = await ref
      .read(databaseProvider)
      .watchProviderProfiles()
      .first;
  if (!context.mounted) return;
  if (profiles.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('还没有模型服务'),
        content: const AppText(
          '先回到首页设置添加 DeepSeek 或其他模型服务，'
          '再回来为这个角色或政权选择模型。',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('知道了'),
          ),
        ],
      ),
    );
    return;
  }

  final entity = entityFromRecord(record);
  var mode = entity.seat.mode == ControllerMode.inactive
      ? ControllerMode.aiAssist
      : entity.seat.mode;
  var profileId =
      profiles.any((profile) => profile.id == entity.seat.providerProfileId)
      ? entity.seat.providerProfileId
      : profiles.first.id;
  final model = TextEditingController(
    text:
        entity.seat.model ??
        profiles.firstWhere((profile) => profile.id == profileId).defaultModel,
  );
  var availableModels = <String>[
    if (model.text.trim().isNotEmpty) model.text.trim(),
  ];
  var loadingModels = false;
  String? status;

  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) {
        Future<void> loadModels() async {
          final selected = profiles.firstWhere(
            (profile) => profile.id == profileId,
          );
          setDialogState(() {
            loadingModels = true;
            status = '正在读取 ${selected.name} 的模型…';
          });
          try {
            final runtime = await resolveProviderRuntime(
              profile: selected,
              credentials: ref.read(credentialStoreProvider),
            );
            final models = await runtime.adapter.listModels(
              requestId: const Uuid().v4(),
            );
            if (!dialogContext.mounted) return;
            final uniqueModels = models.toSet().toList()..sort();
            setDialogState(() {
              availableModels = uniqueModels;
              if (uniqueModels.isNotEmpty &&
                  !uniqueModels.contains(model.text.trim())) {
                model.text = uniqueModels.first;
              }
              status = uniqueModels.isEmpty
                  ? '服务商没有返回模型列表，你可以手动填写。'
                  : '找到 ${uniqueModels.length} 个模型。';
            });
          } on Object catch (error) {
            if (!dialogContext.mounted) return;
            setDialogState(() => status = '读取失败：$error');
          } finally {
            if (dialogContext.mounted) {
              setDialogState(() => loadingModels = false);
            }
          }
        }

        return AlertDialog(
          title: AppText('由谁扮演 · ${entity.name}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppText('选择控制方式和模型。目标、性格与备用模型仍可在“控制台”里细调。'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ControllerMode>(
                    key: ValueKey(mode),
                    initialValue: mode,
                    decoration: InputDecoration(
                      labelText: appText(context, '控制方式'),
                    ),
                    items: ControllerMode.values
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: AppText(_modeLabel(item)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => mode = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey(profileId),
                    initialValue: profileId,
                    isExpanded: true,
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
                      final selected = profiles.firstWhere(
                        (profile) => profile.id == value,
                      );
                      setDialogState(() {
                        profileId = value;
                        model.text = selected.defaultModel;
                        availableModels = [
                          if (selected.defaultModel.isNotEmpty)
                            selected.defaultModel,
                        ];
                        status = null;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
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
                      label: const AppText('读取可用模型'),
                    ),
                  ),
                  if (status != null) ...[
                    const SizedBox(height: 6),
                    AppText(
                      status!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (availableModels.isNotEmpty)
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'seat-model-${model.text}-${availableModels.length}',
                      ),
                      initialValue: availableModels.contains(model.text.trim())
                          ? model.text.trim()
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: appText(context, '模型'),
                      ),
                      items: availableModels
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
                        labelText: appText(context, '模型'),
                        helperText: appText(context, '读取不到列表时，可以手动填写模型名称。'),
                      ),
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
              onPressed:
                  loadingModels ||
                      (mode != ControllerMode.human &&
                          mode != ControllerMode.inactive &&
                          model.text.trim().isEmpty)
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const AppText('保存'),
            ),
          ],
        );
      },
    ),
  );
  if (accepted != true) return;

  final updatedSeat = AgentSeat(
    mode: mode,
    providerProfileId: profileId,
    model: model.text.trim().isEmpty ? null : model.text.trim(),
    systemPrompt: entity.seat.systemPrompt,
    goals: entity.seat.goals,
    maxOutputTokens: entity.seat.maxOutputTokens,
    temperature: entity.seat.temperature,
    fallbackProviderProfileId: entity.seat.fallbackProviderProfileId,
    fallbackModel: entity.seat.fallbackModel,
    fallbackEnabled: entity.seat.fallbackEnabled,
  );
  if (updatedSeat.mode == ControllerMode.human &&
      entity.seat.mode != ControllerMode.human) {
    ref.read(modelRequestCoordinatorProvider).cancelAll();
  }
  await SimulationService(
    ref.read(databaseProvider),
  ).configureSeat(record: record, seat: updatedSeat);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: AppText(
        updatedSeat.mode == ControllerMode.human ||
                updatedSeat.mode == ControllerMode.inactive
            ? '${entity.name} 已改为${_modeLabel(updatedSeat.mode)}'
            : '${entity.name} 将使用 ${updatedSeat.model}',
      ),
    ),
  );
}

String _modeLabel(ControllerMode mode) => switch (mode) {
  ControllerMode.aiAuto => 'AI 自动扮演',
  ControllerMode.aiAssist => 'AI 提建议，我来确认',
  ControllerMode.human => '由我扮演',
  ControllerMode.inactive => '暂不参与',
};
