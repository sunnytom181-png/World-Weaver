import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/appearance.dart';
import '../state/providers.dart';
import 'app_theme.dart';
import 'world_weaver_theme.dart';
import 'workspace/workspace_feature_scene.dart';

class AppearanceWorkshopSummary extends ConsumerWidget {
  const AppearanceWorkshopSummary({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(effectiveProjectAppearanceProvider(projectId));
    final selection = ref
        .watch(projectAppearanceSelectionProvider(projectId))
        .value;
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    return Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: tokens.primary,
            border: Border.all(color: tokens.accent, width: 2),
            borderRadius: BorderRadius.circular(tokens.radius),
          ),
          child: Icon(
            _themeIcon(profile.themeId),
            color: _contrast(tokens.primary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                WorldWeaverThemeFactory.themeNames[profile.themeId]!,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                selection?.followsGlobal ?? true
                    ? '跟随全局 · 四套主题功能完全一致'
                    : '当前世界专属外观',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        FilledButton.tonalIcon(
          onPressed: () => showAppearanceWorkshopDialog(
            context: context,
            ref: ref,
            projectId: projectId,
          ),
          icon: const Icon(Icons.palette_outlined),
          label: const Text('打开主题工坊'),
        ),
      ],
    );
  }
}

Future<void> showAppearanceWorkshopDialog({
  required BuildContext context,
  required WidgetRef ref,
  required String projectId,
}) async {
  var draft = ref.read(effectiveProjectAppearanceProvider(projectId));
  final service = ref.read(appearanceServiceProvider);
  var customPresets = await service.loadCustomPresets();
  if (!context.mounted) return;
  final platformBrightness = MediaQuery.platformBrightnessOf(context);
  final result = await showDialog<_AppearanceSaveTarget>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) {
        final brightness = WorldWeaverThemeFactory.resolveBrightness(
          draft,
          platformBrightness,
        );
        return Theme(
          data: AppTheme.build(draft, brightness),
          child: Builder(
            builder: (themedContext) => AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.palette_outlined),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('外观与主题工坊')),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.pop(themedContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              content: SizedBox(
                width: 920,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '四套主题共享同一份世界数据和操作能力，但拥有各自独立的页面构图、图片舞台与动效语言。切换主题不会改变世界内容。',
                        style: Theme.of(themedContext).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final preset in customPresets)
                            InputChip(
                              avatar: const Icon(
                                Icons.palette_outlined,
                                size: 17,
                              ),
                              label: Text(preset.name!),
                              selected: draft.name == preset.name,
                              onPressed: () => setDialogState(() {
                                draft = preset;
                              }),
                              onDeleted: () async {
                                await service.deleteCustomPreset(preset.name!);
                                final refreshed = await service
                                    .loadCustomPresets();
                                if (themedContext.mounted) {
                                  setDialogState(() {
                                    customPresets = refreshed;
                                    if (draft.name == preset.name) {
                                      draft = draft.copyWith(clearName: true);
                                    }
                                  });
                                }
                              },
                            ),
                          ActionChip(
                            avatar: const Icon(Icons.add, size: 17),
                            label: const Text('另存为自定义预设'),
                            onPressed: () async {
                              final name = await _askPresetName(
                                themedContext,
                                draft.name ??
                                    WorldWeaverThemeFactory.themeNames[draft
                                        .themeId]!,
                              );
                              if (name == null || !themedContext.mounted) {
                                return;
                              }
                              final preset = draft.copyWith(name: name);
                              await service.saveCustomPreset(preset);
                              final refreshed = await service
                                  .loadCustomPresets();
                              if (themedContext.mounted) {
                                setDialogState(() {
                                  draft = preset;
                                  customPresets = refreshed;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth >= 760
                              ? (constraints.maxWidth - 30) / 4
                              : (constraints.maxWidth - 10) / 2;
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final themeId in WorldWeaverThemeId.values)
                                _ThemeChoiceCard(
                                  width: width,
                                  themeId: themeId,
                                  selected: draft.themeId == themeId,
                                  onSelected: () => setDialogState(() {
                                    draft = _withThemeDefaults(draft, themeId);
                                  }),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      _PreviewStrip(profile: draft),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _EnumField<AppearanceBrightnessMode>(
                            width: 210,
                            label: '明暗外观',
                            value: draft.brightnessMode,
                            values: AppearanceBrightnessMode.values,
                            text: _brightnessLabel,
                            onChanged: (value) => setDialogState(
                              () =>
                                  draft = draft.copyWith(brightnessMode: value),
                            ),
                          ),
                          _EnumField<InformationDensity>(
                            width: 210,
                            label: '信息密度',
                            value: draft.informationDensity,
                            values: InformationDensity.values,
                            text: _densityLabel,
                            onChanged: (value) => setDialogState(
                              () => draft = draft.copyWith(
                                informationDensity: value,
                              ),
                            ),
                          ),
                          _EnumField<MotionLevel>(
                            width: 210,
                            label: '动画强度',
                            value: draft.motionLevel,
                            values: MotionLevel.values,
                            text: _motionLabel,
                            onChanged: (value) => setDialogState(
                              () => draft = draft.copyWith(motionLevel: value),
                            ),
                          ),
                          _EnumField<TypographyPreset>(
                            width: 210,
                            label: '字体组合',
                            value: draft.typographyPreset,
                            values: TypographyPreset.values,
                            text: _typographyLabel,
                            onChanged: (value) => setDialogState(
                              () => draft = draft.copyWith(
                                typographyPreset: value,
                              ),
                            ),
                          ),
                          _EnumField<ImageTreatmentPreset>(
                            width: 250,
                            label: '默认图片处理',
                            value: draft.imageTreatment,
                            values: ImageTreatmentPreset.values,
                            text: _treatmentLabel,
                            onChanged: (value) => setDialogState(
                              () =>
                                  draft = draft.copyWith(imageTreatment: value),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _SliderField(
                        label: '纹理强度',
                        value: draft.textureStrength,
                        onChanged: (value) => setDialogState(
                          () => draft = draft.copyWith(textureStrength: value),
                        ),
                      ),
                      _SliderField(
                        label: '装饰强度',
                        value: draft.decorationStrength,
                        onChanged: (value) => setDialogState(
                          () =>
                              draft = draft.copyWith(decorationStrength: value),
                        ),
                      ),
                      _SliderField(
                        label: '标题尺度',
                        value: draft.titleScale,
                        min: 0.85,
                        max: 1.3,
                        onChanged: (value) => setDialogState(
                          () => draft = draft.copyWith(titleScale: value),
                        ),
                      ),
                      _SliderField(
                        label: '标题字重',
                        value: draft.fontWeightOffset.toDouble(),
                        min: -200,
                        max: 200,
                        onChanged: (value) => setDialogState(
                          () => draft = draft.copyWith(
                            fontWeightOffset: value.round(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PaletteOverrides(
                        profile: draft,
                        onChanged: (value) =>
                            setDialogState(() => draft = value),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () => setDialogState(
                    () => draft = _withThemeDefaults(
                      AppearanceProfile.defaults,
                      draft.themeId,
                    ),
                  ),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('恢复此主题默认值'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(
                    themedContext,
                    _AppearanceSaveTarget.followGlobal,
                  ),
                  child: const Text('当前世界跟随全局'),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.pop(
                    themedContext,
                    _AppearanceSaveTarget.global,
                  ),
                  child: const Text('设为全局默认'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(
                    themedContext,
                    _AppearanceSaveTarget.project,
                  ),
                  child: const Text('仅用于当前世界'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
  if (result == null) return;
  switch (result) {
    case _AppearanceSaveTarget.followGlobal:
      await service.followGlobal(projectId);
    case _AppearanceSaveTarget.global:
      await service.saveGlobalProfile(draft);
      await service.followGlobal(projectId);
    case _AppearanceSaveTarget.project:
      await service.saveProjectProfile(projectId: projectId, profile: draft);
  }
}

Future<String?> _askPresetName(BuildContext context, String initial) async {
  final controller = TextEditingController(text: initial);
  final value = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('自定义预设名称'),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 40,
        decoration: const InputDecoration(hintText: '例如：我的冷战档案'),
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) Navigator.pop(context, value.trim());
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) Navigator.pop(context, name);
          },
          child: const Text('保存预设'),
        ),
      ],
    ),
  );
  controller.dispose();
  return value;
}

enum _AppearanceSaveTarget { followGlobal, global, project }

class _ThemeChoiceCard extends StatelessWidget {
  const _ThemeChoiceCard({
    required this.width,
    required this.themeId,
    required this.selected,
    required this.onSelected,
  });

  final double width;
  final WorldWeaverThemeId themeId;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final profile = _withThemeDefaults(AppearanceProfile.defaults, themeId);
    final brightness = WorldWeaverThemeFactory.nativeBrightness(themeId);
    final tokens = WorldWeaverThemeFactory.tokens(profile, brightness);
    return Semantics(
      button: true,
      selected: selected,
      label: WorldWeaverThemeFactory.themeNames[themeId],
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: width,
          height: 202,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tokens.canvas,
            borderRadius: BorderRadius.circular(tokens.panelRadius),
            border: Border.all(
              color: selected ? tokens.accent : tokens.border,
              width: selected ? 3 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: tokens.glow.withValues(alpha: 0.3),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_themeIcon(themeId), color: tokens.primary),
                  const Spacer(),
                  if (selected)
                    Icon(Icons.check_circle, color: tokens.accent, size: 20),
                ],
              ),
              const SizedBox(height: 8),
              WWThemeCompositionThumbnail(themeId: themeId, tokens: tokens),
              const Spacer(),
              Text(
                WorldWeaverThemeFactory.themeNames[themeId]!,
                style: TextStyle(
                  color: tokens.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                WorldWeaverThemeFactory.themeDescriptions[themeId]!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: tokens.mutedInk, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewStrip extends StatelessWidget {
  const _PreviewStrip({required this.profile});
  final AppearanceProfile profile;

  @override
  Widget build(BuildContext context) {
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    if (MediaQuery.sizeOf(context).width < 520) {
      return _CompactPreviewStrip(profile: profile, tokens: tokens);
    }
    return Container(
      height: 126,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.canvas,
        border: Border.all(color: tokens.border),
        borderRadius: BorderRadius.circular(tokens.panelRadius),
      ),
      child: Row(
        children: [
          Container(
            width: 84,
            decoration: BoxDecoration(
              color: tokens.primary,
              border: Border.all(color: tokens.accent, width: 2),
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
            child: Icon(
              _themeIcon(profile.themeId),
              color: _contrast(tokens.primary),
              size: 38,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('瓦洛里亚', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 4),
                Text(
                  '当前分支 · 林冠之路　公开情报 8　隐藏空白 5',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _PreviewChip(color: tokens.primary, label: '稳定 68'),
                    const SizedBox(width: 8),
                    _PreviewChip(color: tokens.accent, label: '国力 72'),
                    const SizedBox(width: 8),
                    _PreviewChip(color: tokens.danger, label: '风险上升'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactPreviewStrip extends StatelessWidget {
  const _CompactPreviewStrip({required this.profile, required this.tokens});

  final AppearanceProfile profile;
  final WorldWeaverThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.canvas,
        border: Border.all(color: tokens.border),
        borderRadius: BorderRadius.circular(tokens.panelRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: tokens.primary,
                  border: Border.all(color: tokens.accent, width: 2),
                  borderRadius: BorderRadius.circular(tokens.radius),
                ),
                child: Icon(
                  _themeIcon(profile.themeId),
                  color: _contrast(tokens.primary),
                  size: 28,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('瓦洛里亚', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '当前分支 · 林冠之路',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _PreviewChip(color: tokens.primary, label: '稳定 68'),
              _PreviewChip(color: tokens.accent, label: '国力 72'),
              _PreviewChip(color: tokens.danger, label: '风险上升'),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.13),
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(
        WorldWeaverThemeScope.tokensOf(context).radius,
      ),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 11)),
  );
}

class _EnumField<T> extends StatelessWidget {
  const _EnumField({
    required this.width,
    required this.label,
    required this.value,
    required this.values,
    required this.text,
    required this.onChanged,
  });
  final double width;
  final String label;
  final T value;
  final List<T> values;
  final String Function(T) text;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final item in values)
          DropdownMenuItem(value: item, child: Text(text(item))),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    ),
  );
}

class _SliderField extends StatelessWidget {
  const _SliderField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 92, child: Text(label)),
      Expanded(
        child: Slider(value: value, min: min, max: max, onChanged: onChanged),
      ),
      SizedBox(
        width: 48,
        child: Text(
          value.toStringAsFixed(2),
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    ],
  );
}

class _PaletteOverrides extends StatelessWidget {
  const _PaletteOverrides({required this.profile, required this.onChanged});
  final AppearanceProfile profile;
  final ValueChanged<AppearanceProfile> onChanged;

  static const swatches = <Color>[
    Color(0xFF143CFF),
    Color(0xFF285638),
    Color(0xFF41B9B3),
    Color(0xFF153D78),
    Color(0xFFC1844F),
    Color(0xFFD89A3D),
    Color(0xFFFF3B1F),
    Color(0xFF8D251E),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('强调色覆盖', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(
            avatar: const Icon(Icons.restart_alt, size: 17),
            label: const Text('使用主题默认色'),
            onPressed: () =>
                onChanged(profile.copyWith(clearPrimaryColor: true)),
          ),
          for (final color in swatches)
            Semantics(
              button: true,
              label: '选择颜色 ${color.toARGB32().toRadixString(16)}',
              child: InkWell(
                onTap: () =>
                    onChanged(profile.copyWith(primaryColor: color.toARGB32())),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: profile.primaryColor == color.toARGB32()
                          ? Theme.of(context).colorScheme.onSurface
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

AppearanceProfile _withThemeDefaults(
  AppearanceProfile source,
  WorldWeaverThemeId themeId,
) {
  final treatment = switch (themeId) {
    WorldWeaverThemeId.atlasParchment => ImageTreatmentPreset.softBlend,
    WorldWeaverThemeId.midnightChronicle => ImageTreatmentPreset.softBlend,
    WorldWeaverThemeId.kineticEditorial => ImageTreatmentPreset.hardCutout,
    WorldWeaverThemeId.illuminatedCodex => ImageTreatmentPreset.engravedInk,
  };
  return source.copyWith(
    themeId: themeId,
    imageTreatment: treatment,
    clearPrimaryColor: true,
    clearAccentColor: true,
    clearDangerColor: true,
    clearMapMarkerColor: true,
  );
}

IconData _themeIcon(WorldWeaverThemeId themeId) => switch (themeId) {
  WorldWeaverThemeId.atlasParchment => Icons.map_outlined,
  WorldWeaverThemeId.midnightChronicle => Icons.nightlight_outlined,
  WorldWeaverThemeId.kineticEditorial => Icons.bolt,
  WorldWeaverThemeId.illuminatedCodex => Icons.auto_stories_outlined,
};

Color _contrast(Color color) =>
    color.computeLuminance() > 0.45 ? const Color(0xFF101210) : Colors.white;

String _brightnessLabel(AppearanceBrightnessMode value) => switch (value) {
  AppearanceBrightnessMode.native => '主题原生',
  AppearanceBrightnessMode.system => '跟随系统',
  AppearanceBrightnessMode.light => '强制明亮',
  AppearanceBrightnessMode.dark => '强制暗色',
};

String _densityLabel(InformationDensity value) => switch (value) {
  InformationDensity.compact => '紧凑',
  InformationDensity.standard => '标准',
  InformationDensity.spacious => '宽松',
};

String _motionLabel(MotionLevel value) => switch (value) {
  MotionLevel.off => '关闭',
  MotionLevel.subtle => '轻微',
  MotionLevel.standard => '标准',
  MotionLevel.showcase => '展示级',
};

String _treatmentLabel(ImageTreatmentPreset value) => switch (value) {
  ImageTreatmentPreset.original => '保留原图',
  ImageTreatmentPreset.softBlend => '柔和融合',
  ImageTreatmentPreset.hardCutout => '高反差剪贴',
  ImageTreatmentPreset.duotoneHalftone => '双色网点',
  ImageTreatmentPreset.engravedInk => '版画墨线',
};

String _typographyLabel(TypographyPreset value) => switch (value) {
  TypographyPreset.themeDefault => '随主题',
  TypographyPreset.editorialSans => '现代黑体',
  TypographyPreset.atlasSerif => '图志宋体',
  TypographyPreset.manuscript => '手稿楷体',
};
