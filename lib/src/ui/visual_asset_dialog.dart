import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/portrait_matting_service.dart';
import '../data/visual_asset_service.dart';
import '../domain/appearance.dart';
import '../domain/models.dart';
import '../localization/app_locale.dart';
import '../state/providers.dart';
import 'app_theme.dart';
import 'manual_matte_editor.dart';
import 'world_weaver_theme.dart';

Future<void> showVisualAssetDialog(
  BuildContext context, {
  required String projectId,
  required AttachmentOwnerKind ownerKind,
  required String? ownerId,
  required String ownerLabel,
  List<VisualAssetSlot> slots = const [
    VisualAssetSlot.portrait,
    VisualAssetSlot.fullBody,
    VisualAssetSlot.alternatePortrait,
    VisualAssetSlot.graphAvatar,
    VisualAssetSlot.emblem,
    VisualAssetSlot.flag,
    VisualAssetSlot.cover,
  ],
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => VisualAssetDialog(
      projectId: projectId,
      ownerKind: ownerKind,
      ownerId: ownerId,
      ownerLabel: ownerLabel,
      slots: slots,
    ),
  );
}

class VisualAssetDialog extends ConsumerStatefulWidget {
  const VisualAssetDialog({
    super.key,
    required this.projectId,
    required this.ownerKind,
    required this.ownerId,
    required this.ownerLabel,
    required this.slots,
  });

  final String projectId;
  final AttachmentOwnerKind ownerKind;
  final String? ownerId;
  final String ownerLabel;
  final List<VisualAssetSlot> slots;

  @override
  ConsumerState<VisualAssetDialog> createState() => _VisualAssetDialogState();
}

class _VisualAssetDialogState extends ConsumerState<VisualAssetDialog> {
  static const _imageTypes = file_selector.XTypeGroup(
    label: '人物与世界图片',
    extensions: ['jpg', 'jpeg', 'png', 'webp'],
    mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
  );

  late VisualAssetSlot _slot;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _slot = widget.slots.first;
  }

  @override
  Widget build(BuildContext context) {
    final bindings = ref.watch(
      visualAssetBindingsProvider((
        projectId: widget.projectId,
        ownerId: widget.ownerId,
      )),
    );
    final attachments = ref.watch(attachmentsProvider(widget.projectId));
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(22),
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
                          '${widget.ownerLabel} · 视觉资产',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        const AppText('原图始终保留在本地；裁切、焦点和主题效果都不会破坏原图。'),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: appText(context, '关闭'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<VisualAssetSlot>(
                  segments: [
                    for (final slot in widget.slots)
                      ButtonSegment(
                        value: slot,
                        icon: Icon(_slotIcon(slot)),
                        label: AppText(_slotLabel(slot)),
                      ),
                  ],
                  selected: {_slot},
                  onSelectionChanged: _busy
                      ? null
                      : (value) => setState(() => _slot = value.single),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: bindings.when(
                  data: (items) => attachments.when(
                    data: (files) {
                      final matching = items
                          .where(
                            (item) =>
                                item.ownerKind == widget.ownerKind.name &&
                                item.slot == _slot.name,
                          )
                          .firstOrNull;
                      final filesById = {
                        for (final file in files) file.id: file,
                      };
                      final source = matching == null
                          ? null
                          : filesById[matching.derivedAttachmentId ??
                                matching.sourceAttachmentId];
                      return _AssetEditor(
                        slot: _slot,
                        binding: matching,
                        attachment: source,
                        busy: _busy,
                        onUpload: _upload,
                        onChanged: matching == null
                            ? null
                            : (presentation, disclosure) =>
                                  _update(matching, presentation, disclosure),
                        onRemove: matching == null
                            ? null
                            : () => _remove(matching),
                        onMatte: matching == null
                            ? null
                            : () => _matte(matching),
                        onRefine: matching?.derivedAttachmentId == null
                            ? null
                            : () => _refine(matching!),
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    error: (error, stackTrace) =>
                        Center(child: AppText('读取图片失败：$error')),
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator.adaptive()),
                  error: (error, stackTrace) =>
                      Center(child: AppText('读取视觉绑定失败：$error')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _upload() async {
    final selected = await file_selector.openFile(
      acceptedTypeGroups: const [_imageTypes],
      confirmButtonText: '使用这张图片',
    );
    if (selected == null) return;
    await _guard(() async {
      await ref
          .read(visualAssetServiceProvider)
          .addImage(
            projectId: widget.projectId,
            ownerKind: widget.ownerKind,
            ownerId: widget.ownerId,
            slot: _slot,
            fileName: selected.name,
            mediaType: selected.mimeType ?? _mediaTypeFor(selected.name),
            bytes: await selected.readAsBytes(),
          );
    }, success: '图片已保存到“${_slotLabel(_slot)}”');
  }

  Future<void> _update(
    VisualAssetBindingRecord binding,
    VisualAssetPresentation presentation,
    DisclosureTier disclosure,
  ) {
    return _guard(
      () => ref
          .read(visualAssetServiceProvider)
          .updatePresentation(
            binding: binding,
            presentation: presentation,
            disclosure: disclosure,
          ),
      success: '裁切与展示设置已保存',
    );
  }

  Future<void> _remove(VisualAssetBindingRecord binding) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('移除这张图片？'),
        content: const AppText('会同时移除原图和本地衍生图；不会修改人物或国家的文字资料。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('移除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _guard(
      () => ref.read(visualAssetServiceProvider).removeBinding(binding),
      success: '图片已移除',
    );
  }

  Future<void> _matte(VisualAssetBindingRecord binding) async {
    await _guard(() async {
      final source = await ref
          .read(databaseProvider)
          .findAttachment(binding.sourceAttachmentId);
      if (source == null) {
        throw const VisualAssetException('原图不存在，无法执行本地抠图');
      }
      final presentation = visualAssetPresentationFromBinding(binding);
      final png = await ref
          .read(portraitMattingServiceProvider)
          .removeBackground(
            source.content,
            alphaThreshold: presentation.alphaThreshold,
            edgeFeather: presentation.edgeFeather,
          );
      await ref
          .read(visualAssetServiceProvider)
          .attachDerivedImage(
            binding: binding,
            pngBytes: png,
            modelVersion: PortraitMattingService.modelVersion,
          );
    }, success: '本地自动抠图完成，原图仍已保留');
  }

  Future<void> _refine(VisualAssetBindingRecord binding) async {
    final derivedId = binding.derivedAttachmentId;
    if (derivedId == null) return;
    final derived = await ref.read(databaseProvider).findAttachment(derivedId);
    if (derived == null || !mounted) return;
    final refined = await showManualMatteEditor(
      context,
      transparentPng: derived.content,
    );
    if (refined == null) return;
    await _guard(
      () => ref
          .read(visualAssetServiceProvider)
          .attachDerivedImage(
            binding: binding,
            pngBytes: refined,
            modelVersion: '${PortraitMattingService.modelVersion}+manual',
          ),
      success: '手工修边已保存，原图仍已保留',
    );
  }

  Future<void> _guard(
    Future<void> Function() work, {
    required String success,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await work();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(success)));
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _AssetEditor extends StatefulWidget {
  const _AssetEditor({
    required this.slot,
    required this.binding,
    required this.attachment,
    required this.busy,
    required this.onUpload,
    required this.onChanged,
    required this.onRemove,
    required this.onMatte,
    required this.onRefine,
  });

  final VisualAssetSlot slot;
  final VisualAssetBindingRecord? binding;
  final AttachmentRecord? attachment;
  final bool busy;
  final VoidCallback onUpload;
  final void Function(VisualAssetPresentation, DisclosureTier)? onChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onMatte;
  final VoidCallback? onRefine;

  @override
  State<_AssetEditor> createState() => _AssetEditorState();
}

class _AssetEditorState extends State<_AssetEditor> {
  late VisualAssetPresentation _presentation;
  late DisclosureTier _disclosure;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _AssetEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.binding?.id != widget.binding?.id ||
        oldWidget.binding?.cropJson != widget.binding?.cropJson) {
      _sync();
    }
  }

  void _sync() {
    _presentation = visualAssetPresentationFromBinding(widget.binding);
    _disclosure = _disclosureFrom(widget.binding);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.binding == null || widget.attachment == null) {
      return _EmptyAsset(
        slot: widget.slot,
        busy: widget.busy,
        onTap: widget.onUpload,
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: VisualAssetPreview(
            attachment: widget.attachment!,
            presentation: _presentation,
            borderRadius: 12,
          ),
        ),
        const SizedBox(height: 12),
        _FourThemePreview(
          attachment: widget.attachment!,
          presentation: _presentation,
        ),
      ],
    );
    final controls = ListView(
      padding: wide ? const EdgeInsets.only(left: 22) : EdgeInsets.zero,
      children: [
        Text('构图与焦点', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _SliderRow(
          label: '水平焦点',
          value: _presentation.focalX,
          onChanged: (value) => setState(
            () => _presentation = _presentation.copyWith(focalX: value),
          ),
        ),
        _SliderRow(
          label: '垂直焦点',
          value: _presentation.focalY,
          onChanged: (value) => setState(
            () => _presentation = _presentation.copyWith(focalY: value),
          ),
        ),
        _SliderRow(
          label: '裁切宽度',
          value: _presentation.cropWidth,
          min: 0.25,
          onChanged: (value) => setState(
            () => _presentation = _presentation.copyWith(
              cropWidth: value,
              cropLeft: _presentation.cropLeft.clamp(0, 1 - value),
            ),
          ),
        ),
        _SliderRow(
          label: '裁切高度',
          value: _presentation.cropHeight,
          min: 0.25,
          onChanged: (value) => setState(
            () => _presentation = _presentation.copyWith(
              cropHeight: value,
              cropTop: _presentation.cropTop.clamp(0, 1 - value),
            ),
          ),
        ),
        if (_presentation.cropWidth < 1)
          _SliderRow(
            label: '裁切横移',
            value: _presentation.cropLeft,
            max: 1 - _presentation.cropWidth,
            onChanged: (value) => setState(
              () => _presentation = _presentation.copyWith(cropLeft: value),
            ),
          ),
        if (_presentation.cropHeight < 1)
          _SliderRow(
            label: '裁切纵移',
            value: _presentation.cropTop,
            max: 1 - _presentation.cropHeight,
            onChanged: (value) => setState(
              () => _presentation = _presentation.copyWith(cropTop: value),
            ),
          ),
        _SliderRow(
          label: '透明阈值',
          value: _presentation.alphaThreshold,
          max: 0.5,
          onChanged: (value) => setState(
            () => _presentation = _presentation.copyWith(alphaThreshold: value),
          ),
        ),
        _SliderRow(
          label: '边缘羽化',
          value: _presentation.edgeFeather,
          max: 0.5,
          onChanged: (value) => setState(
            () => _presentation = _presentation.copyWith(edgeFeather: value),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<ImageTreatmentPreset>(
          initialValue: _presentation.treatment,
          decoration: const InputDecoration(labelText: '图片处理'),
          items: [
            for (final value in ImageTreatmentPreset.values)
              DropdownMenuItem(
                value: value,
                child: AppText(_treatmentLabel(value)),
              ),
          ],
          onChanged: widget.busy
              ? null
              : (value) {
                  if (value == null) return;
                  setState(
                    () => _presentation = _presentation.copyWith(
                      treatment: value,
                    ),
                  );
                },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<DisclosureTier>(
          initialValue: _disclosure,
          decoration: const InputDecoration(labelText: '可见范围'),
          items: [
            for (final value in DisclosureTier.values)
              DropdownMenuItem(
                value: value,
                child: AppText(_disclosureLabel(value)),
              ),
          ],
          onChanged: widget.busy
              ? null
              : (value) {
                  if (value != null) setState(() => _disclosure = value);
                },
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: widget.busy
              ? null
              : () => widget.onChanged?.call(_presentation, _disclosure),
          icon: const Icon(Icons.save_outlined),
          label: const AppText('保存展示设置'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: widget.busy ? null : widget.onMatte,
          icon: widget.busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.content_cut_outlined),
          label: const AppText('本地自动抠图'),
        ),
        if (widget.onRefine != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: widget.busy ? null : widget.onRefine,
            icon: const Icon(Icons.brush_outlined),
            label: const AppText('手工恢复 / 擦除边缘'),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: widget.busy ? null : widget.onUpload,
          icon: const Icon(Icons.swap_horiz),
          label: const AppText('替换原图'),
        ),
        TextButton.icon(
          onPressed: widget.busy ? null : widget.onRemove,
          icon: const Icon(Icons.delete_outline),
          label: const AppText('移除图片'),
        ),
        const SizedBox(height: 8),
        const AppText('抠图由应用内置 MODNet 在本机执行，不会上传图片；失败时仍可继续使用原图。'),
      ],
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 6, child: preview),
          Expanded(flex: 4, child: controls),
        ],
      );
    }
    return ListView(
      children: [
        SizedBox(height: 340, child: preview),
        const SizedBox(height: 18),
        SizedBox(height: 470, child: controls),
      ],
    );
  }
}

class _EmptyAsset extends StatelessWidget {
  const _EmptyAsset({
    required this.slot,
    required this.busy,
    required this.onTap,
  });

  final VisualAssetSlot slot;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: InkWell(
          onTap: busy ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_slotIcon(slot), size: 56),
                const SizedBox(height: 14),
                AppText(
                  '上传${_slotLabel(slot)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const AppText('支持 JPEG、PNG、WebP；单张不超过 32 MiB。'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FourThemePreview extends StatelessWidget {
  const _FourThemePreview({
    required this.attachment,
    required this.presentation,
  });

  final AttachmentRecord attachment;
  final VisualAssetPresentation presentation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: Row(
        children: [
          for (final themeId in WorldWeaverThemeId.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _ThemeImageTile(
                  themeId: themeId,
                  attachment: attachment,
                  presentation: presentation,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeImageTile extends StatelessWidget {
  const _ThemeImageTile({
    required this.themeId,
    required this.attachment,
    required this.presentation,
  });

  final WorldWeaverThemeId themeId;
  final AttachmentRecord attachment;
  final VisualAssetPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final profile = AppearanceProfile.defaults.copyWith(themeId: themeId);
    final brightness = WorldWeaverThemeFactory.nativeBrightness(themeId);
    return Theme(
      data: AppTheme.build(profile, brightness),
      child: WorldWeaverThemeScope(
        profile: profile,
        child: Builder(
          builder: (context) => DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VisualAssetPreview(
                    attachment: attachment,
                    presentation: presentation.copyWith(
                      treatment: _themeTreatment(themeId),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ColoredBox(
                      color: Theme.of(
                        context,
                      ).colorScheme.surface.withValues(alpha: 0.86),
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            WorldWeaverThemeFactory.themeNames[themeId]!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VisualAssetPreview extends StatelessWidget {
  const VisualAssetPreview({
    super.key,
    required this.attachment,
    required this.presentation,
    this.borderRadius = 0,
  });

  final AttachmentRecord attachment;
  final VisualAssetPresentation presentation;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget image = _NormalizedCropImage(
      bytes: attachment.content,
      presentation: presentation,
    );
    final matrix = _colorMatrix(presentation.treatment);
    if (matrix != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: image,
      );
    }
    image = Opacity(opacity: presentation.opacity, child: image);
    if (borderRadius > 0) {
      image = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: image,
      );
    }
    return image;
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 72, child: AppText(label)),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 42, child: Text('${(value * 100).round()}%')),
      ],
    );
  }
}

class _NormalizedCropImage extends StatelessWidget {
  const _NormalizedCropImage({required this.bytes, required this.presentation});

  final Uint8List bytes;
  final VisualAssetPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final crop = presentation.normalizedCrop;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
          return Image.memory(bytes, fit: BoxFit.cover);
        }
        final scaledWidth = width / crop.width;
        final scaledHeight = height / crop.height;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: -crop.left * scaledWidth,
                top: -crop.top * scaledHeight,
                width: scaledWidth,
                height: scaledHeight,
                child: RotatedBox(
                  quarterTurns: presentation.rotationQuarterTurns,
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    alignment: Alignment(
                      presentation.focalX * 2 - 1,
                      presentation.focalY * 2 - 1,
                    ),
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

VisualAssetPresentation visualAssetPresentationFromBinding(
  VisualAssetBindingRecord? binding,
) {
  if (binding == null) return const VisualAssetPresentation();
  try {
    final value = jsonDecode(binding.cropJson);
    if (value is Map<Object?, Object?>) {
      return VisualAssetPresentation.fromJson(
        value.map((key, item) => MapEntry(key.toString(), item)),
      );
    }
  } on FormatException {
    // Invalid optional presentation metadata should not hide the source image.
  }
  return const VisualAssetPresentation();
}

DisclosureTier _disclosureFrom(VisualAssetBindingRecord? binding) {
  if (binding == null) return DisclosureTier.public;
  try {
    final value = jsonDecode(binding.disclosureJson);
    if (value is Map<Object?, Object?>) {
      return DisclosureTier.values.firstWhere(
        (item) => item.name == value['tier'],
        orElse: () => DisclosureTier.public,
      );
    }
  } on FormatException {
    // Preserve access to the editor when optional metadata is corrupt.
  }
  return DisclosureTier.public;
}

String _mediaTypeFor(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

String _slotLabel(VisualAssetSlot slot) => switch (slot) {
  VisualAssetSlot.portrait => '主肖像',
  VisualAssetSlot.fullBody => '全身图',
  VisualAssetSlot.alternatePortrait => '备用肖像',
  VisualAssetSlot.graphAvatar => '图谱头像',
  VisualAssetSlot.gallery => '图片集',
  VisualAssetSlot.emblem => '徽记',
  VisualAssetSlot.flag => '旗帜',
  VisualAssetSlot.cover => '封面',
  VisualAssetSlot.rulerPortrait => '统治者肖像',
  VisualAssetSlot.mapTexture => '地图纹理',
  VisualAssetSlot.worldBackground => '世界背景',
  VisualAssetSlot.loadingArtwork => '加载画面',
  VisualAssetSlot.illustration => '插图',
  VisualAssetSlot.thumbnail => '缩略图',
};

IconData _slotIcon(VisualAssetSlot slot) => switch (slot) {
  VisualAssetSlot.portrait ||
  VisualAssetSlot.alternatePortrait ||
  VisualAssetSlot.graphAvatar ||
  VisualAssetSlot.rulerPortrait => Icons.portrait_outlined,
  VisualAssetSlot.fullBody => Icons.accessibility_new,
  VisualAssetSlot.emblem => Icons.shield_outlined,
  VisualAssetSlot.flag => Icons.flag_outlined,
  VisualAssetSlot.mapTexture => Icons.map_outlined,
  VisualAssetSlot.cover ||
  VisualAssetSlot.worldBackground ||
  VisualAssetSlot.loadingArtwork => Icons.wallpaper_outlined,
  VisualAssetSlot.gallery ||
  VisualAssetSlot.illustration ||
  VisualAssetSlot.thumbnail => Icons.image_outlined,
};

String _treatmentLabel(ImageTreatmentPreset value) => switch (value) {
  ImageTreatmentPreset.original => '保留原图',
  ImageTreatmentPreset.softBlend => '柔和融合',
  ImageTreatmentPreset.hardCutout => '高反差剪贴',
  ImageTreatmentPreset.duotoneHalftone => '双色网点',
  ImageTreatmentPreset.engravedInk => '版画墨线',
};

String _disclosureLabel(DisclosureTier value) => switch (value) {
  DisclosureTier.public => '公开',
  DisclosureTier.familiar => '熟悉者可见',
  DisclosureTier.trusted => '信任者可见',
  DisclosureTier.secret => '秘密',
  DisclosureTier.creatorOnly => '仅创作者',
};

ImageTreatmentPreset _themeTreatment(WorldWeaverThemeId themeId) =>
    switch (themeId) {
      WorldWeaverThemeId.atlasParchment => ImageTreatmentPreset.softBlend,
      WorldWeaverThemeId.midnightChronicle => ImageTreatmentPreset.softBlend,
      WorldWeaverThemeId.kineticEditorial =>
        ImageTreatmentPreset.duotoneHalftone,
      WorldWeaverThemeId.illuminatedCodex => ImageTreatmentPreset.engravedInk,
    };

List<double>? _colorMatrix(ImageTreatmentPreset treatment) =>
    switch (treatment) {
      ImageTreatmentPreset.original || ImageTreatmentPreset.hardCutout => null,
      ImageTreatmentPreset.softBlend => const [
        0.92,
        0.04,
        0.02,
        0,
        6,
        0.03,
        0.9,
        0.03,
        0,
        4,
        0.02,
        0.05,
        0.86,
        0,
        2,
        0,
        0,
        0,
        1,
        0,
      ],
      ImageTreatmentPreset.duotoneHalftone => const [
        1.15,
        -0.15,
        0,
        0,
        0,
        -0.18,
        0.92,
        0.1,
        0,
        0,
        0,
        -0.22,
        1.08,
        0,
        8,
        0,
        0,
        0,
        1,
        0,
      ],
      ImageTreatmentPreset.engravedInk => const [
        0.38,
        0.5,
        0.12,
        0,
        8,
        0.38,
        0.5,
        0.12,
        0,
        3,
        0.34,
        0.46,
        0.1,
        0,
        -6,
        0,
        0,
        0,
        1,
        0,
      ],
    };

extension on VisualAssetPresentation {
  VisualAssetPresentation copyWith({
    double? cropLeft,
    double? cropTop,
    double? cropWidth,
    double? cropHeight,
    double? focalX,
    double? focalY,
    double? alphaThreshold,
    double? edgeFeather,
    ImageTreatmentPreset? treatment,
  }) {
    return VisualAssetPresentation(
      cropLeft: cropLeft ?? this.cropLeft,
      cropTop: cropTop ?? this.cropTop,
      cropWidth: cropWidth ?? this.cropWidth,
      cropHeight: cropHeight ?? this.cropHeight,
      focalX: focalX ?? this.focalX,
      focalY: focalY ?? this.focalY,
      rotationQuarterTurns: rotationQuarterTurns,
      opacity: opacity,
      alphaThreshold: alphaThreshold ?? this.alphaThreshold,
      edgeFeather: edgeFeather ?? this.edgeFeather,
      treatment: treatment ?? this.treatment,
    );
  }
}
