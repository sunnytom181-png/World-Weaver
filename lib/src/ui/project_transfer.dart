import 'dart:io';

import 'package:disk_usage/disk_usage.dart';
import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart' as share;

import '../data/app_database.dart';
import '../data/worldsim_archive_service.dart';
import '../state/providers.dart';

abstract final class ProjectTransfer {
  static const _worldsimType = file_selector.XTypeGroup(
    label: 'WorldSim 世界项目',
    extensions: ['worldsim'],
    mimeTypes: ['application/octet-stream'],
    uniformTypeIdentifiers: ['public.data'],
  );

  static Future<String?> importProject(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final selected = await file_selector.openFile(
      acceptedTypeGroups: const [_worldsimType],
      confirmButtonText: '导入',
    );
    if (selected == null || !context.mounted) return null;
    final password = await _passwordDialog(
      context,
      title: '解锁世界项目',
      actionLabel: '解密并导入',
      helperText: appText(context, '项目将以新的本地世界导入；现有项目不会被覆盖。'),
    );
    if (password == null || !context.mounted) return null;

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: AppText('正在验证并解密世界项目…')));
    try {
      final projectId = await WorldsimArchiveService(
        ref.read(databaseProvider),
        availableStorageBytes: _availableStorageBytes,
      ).importProject(bytes: await selected.readAsBytes(), password: password);
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(content: AppText('世界项目已作为新项目导入')),
        );
      }
      return projectId;
    } on WorldsimArchiveException catch (error) {
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(SnackBar(content: AppText(error.message)));
      }
      return null;
    } on Object catch (error) {
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(SnackBar(content: AppText('导入失败：$error')));
      }
      return null;
    }
  }

  static Future<void> exportProject(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
  ) async {
    final password = await _passwordDialog(
      context,
      title: '加密导出世界',
      actionLabel: '创建加密文件',
      helperText: appText(context, 'API 密钥、凭据别名和模型服务私有设置不会写入导出文件。'),
      confirmPassword: true,
    );
    if (password == null || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: AppText('正在打包并加密完整世界…')));
    try {
      final bytes = await WorldsimArchiveService(
        ref.read(databaseProvider),
      ).exportProject(projectId: project.id, password: password);
      if (!context.mounted) return;
      final fileName = '${_safeFileName(project.name)}.worldsim';
      if (Platform.isAndroid || Platform.isIOS) {
        final renderBox = context.findRenderObject();
        Rect? origin;
        if (renderBox is RenderBox) {
          origin = renderBox.localToGlobal(Offset.zero) & renderBox.size;
        }
        await share.SharePlus.instance.share(
          share.ShareParams(
            title: '导出世界项目',
            files: [
              share.XFile.fromData(bytes, mimeType: 'application/octet-stream'),
            ],
            fileNameOverrides: [fileName],
            sharePositionOrigin: origin,
          ),
        );
      } else {
        final location = await file_selector.getSaveLocation(
          suggestedName: fileName,
          acceptedTypeGroups: const [_worldsimType],
          confirmButtonText: '保存',
        );
        if (location == null) {
          if (context.mounted) messenger.hideCurrentSnackBar();
          return;
        }
        await file_selector.XFile.fromData(
          bytes,
          mimeType: 'application/octet-stream',
        ).saveTo(location.path);
      }
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(const SnackBar(content: AppText('加密世界项目已导出')));
      }
    } on WorldsimArchiveException catch (error) {
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(SnackBar(content: AppText(error.message)));
      }
    } on Object catch (error) {
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(SnackBar(content: AppText('导出失败：$error')));
      }
    }
  }

  static Future<String?> _passwordDialog(
    BuildContext context, {
    required String title,
    required String actionLabel,
    required String helperText,
    bool confirmPassword = false,
  }) async {
    final password = TextEditingController();
    final confirmation = TextEditingController();
    var obscure = true;
    String? errorText;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText(title),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(helperText),
                const SizedBox(height: 16),
                TextField(
                  controller: password,
                  autofocus: true,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: appText(context, '口令'),
                    errorText: errorText,
                    helperText: confirmPassword ? '至少 8 个字符；请妥善保存。' : null,
                    suffixIcon: IconButton(
                      tooltip: obscure ? '显示口令' : '隐藏口令',
                      onPressed: () {
                        setDialogState(() => obscure = !obscure);
                      },
                      icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                if (confirmPassword) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmation,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: appText(context, '再次输入口令'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () {
                final value = password.text;
                if (value.length < 8) {
                  setDialogState(() => errorText = '口令至少需要 8 个字符');
                  return;
                }
                if (confirmPassword && value != confirmation.text) {
                  setDialogState(() => errorText = '两次输入的口令不一致');
                  return;
                }
                Navigator.pop(dialogContext, value);
              },
              child: AppText(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

String _safeFileName(String name) {
  final normalized = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
  return normalized.isEmpty ? 'world' : normalized;
}

Future<int?> _availableStorageBytes() async {
  try {
    return await DiskUsage.freeSpace();
  } on Object {
    return null;
  }
}
