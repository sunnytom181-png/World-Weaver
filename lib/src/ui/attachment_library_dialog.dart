import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/attachment_service.dart';
import '../state/providers.dart';

class AttachmentLibraryDialog extends ConsumerWidget {
  const AttachmentLibraryDialog({super.key, required this.projectId});

  static const _resourceType = file_selector.XTypeGroup(label: '资源附件');

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachments = ref.watch(attachmentsProvider(projectId));
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                          '资源附件',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const AppText('附件保存在本机数据库中，只随完整加密 .worldsim 存档迁移。'),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _add(context, ref),
                    icon: const Icon(Icons.attach_file),
                    label: const AppText('添加附件'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: appText(context, '关闭'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: AppText('单文件上限 32 MiB')),
                  Chip(label: AppText('单世界上限 256 MiB')),
                  Chip(label: AppText('SHA-256 完整性校验')),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: attachments.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return const Center(
                        child: AppText('尚未添加地图、图片、音频或其他资源附件。'),
                      );
                    }
                    final total = items.fold<int>(
                      0,
                      (sum, item) => sum + item.byteLength,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '共 ${items.length} 个文件 · ${_formatBytes(total)}',
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.separated(
                            itemCount: items.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  child: Icon(_mediaIcon(item.mediaType)),
                                ),
                                title: AppText(item.fileName),
                                subtitle: AppText(
                                  '${item.mediaType} · '
                                  '${_formatBytes(item.byteLength)}\n'
                                  'SHA-256 ${item.sha256.substring(0, 16)}…',
                                ),
                                isThreeLine: true,
                                trailing: Wrap(
                                  spacing: 4,
                                  children: [
                                    IconButton(
                                      tooltip: appText(context, '另存附件'),
                                      onPressed: () => _saveAs(context, item),
                                      icon: const Icon(Icons.download_outlined),
                                    ),
                                    IconButton(
                                      tooltip: appText(context, '删除附件'),
                                      onPressed: () =>
                                          _remove(context, ref, item),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: AppText(error.toString())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    try {
      final selected = await file_selector.openFile(
        acceptedTypeGroups: const [_resourceType],
        confirmButtonText: '添加',
      );
      if (selected == null) return;
      final bytes = await selected.readAsBytes();
      await AttachmentService(ref.read(databaseProvider)).add(
        projectId: projectId,
        fileName: selected.name,
        mediaType: selected.mimeType ?? 'application/octet-stream',
        bytes: bytes,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('附件已加入世界资源库')));
      }
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _saveAs(
    BuildContext context,
    AttachmentRecord attachment,
  ) async {
    try {
      final location = await file_selector.getSaveLocation(
        suggestedName: attachment.fileName,
        confirmButtonText: '保存',
      );
      if (location == null) return;
      await file_selector.XFile.fromData(
        attachment.content,
        name: attachment.fileName,
        mimeType: attachment.mediaType,
      ).saveTo(location.path);
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    AttachmentRecord attachment,
  ) async {
    final impact = await ref
        .read(databaseProvider)
        .inspectAttachmentReferences(
          projectId: projectId,
          attachmentId: attachment.id,
        );
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('删除资源附件？'),
        content: AppText(
          '将从当前世界删除“${attachment.fileName}”。'
          '${impact.hasReferences ? '同时解除 ${impact.visualBindingCount} 个视觉槽位和 ${impact.entityFieldCount} 个图片字段引用。' : ''}'
          '历史事件仅保留名称、大小和哈希审计。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await AttachmentService(
        ref.read(databaseProvider),
      ).remove(projectId: projectId, attachmentId: attachment.id);
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }
}

IconData _mediaIcon(String mediaType) {
  if (mediaType.startsWith('image/')) return Icons.image_outlined;
  if (mediaType.startsWith('audio/')) return Icons.audio_file_outlined;
  if (mediaType.startsWith('video/')) return Icons.video_file_outlined;
  if (mediaType == 'application/pdf') return Icons.picture_as_pdf_outlined;
  return Icons.insert_drive_file_outlined;
}

String _formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';
  }
  if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KiB';
  return '$bytes B';
}

void _showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText(error.toString())));
}
