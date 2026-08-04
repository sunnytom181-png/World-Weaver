import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import 'app_database.dart';

class AttachmentException implements Exception {
  const AttachmentException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AttachmentService {
  AttachmentService(this.database, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  static const maxAttachmentBytes = 32 * 1024 * 1024;
  static const maxProjectAttachmentBytes = 256 * 1024 * 1024;

  final AppDatabase database;
  final Uuid _uuid;

  Future<String> add({
    required String projectId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
    AttachmentOwnerKind ownerKind = AttachmentOwnerKind.project,
    String? ownerId,
  }) async {
    final normalizedName = _validatedFileName(fileName);
    final normalizedMediaType = _validatedMediaType(mediaType);
    if (bytes.isEmpty) {
      throw const AttachmentException('不能添加空附件');
    }
    if (bytes.length > maxAttachmentBytes) {
      throw const AttachmentException('单个附件不能超过 32 MiB');
    }
    final content = Uint8List.fromList(bytes);
    final digest = await Sha256().hash(content);
    final sha256 = _hex(digest.bytes);
    final attachment = WorldAttachment(
      id: _uuid.v4(),
      projectId: projectId,
      ownerKind: ownerKind,
      ownerId: ownerId,
      fileName: normalizedName,
      mediaType: normalizedMediaType,
      byteLength: content.length,
      sha256: sha256,
      content: content,
      createdAt: DateTime.now().toUtc(),
    );

    return database.transaction(() async {
      final project = await database.findProject(projectId);
      if (project == null) throw const AttachmentException('附件所属世界不存在');
      await _validateOwner(attachment);
      final existing = await database.loadAttachments(projectId);
      final usedBytes = existing.fold<int>(
        0,
        (total, record) => total + record.byteLength,
      );
      if (usedBytes + content.length > maxProjectAttachmentBytes) {
        throw const AttachmentException('单个世界的附件总量不能超过 256 MiB');
      }
      await database.saveAttachment(attachment);
      await database.appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'attachment.added',
          truePayload: {
            'attachmentId': attachment.id,
            'fileName': attachment.fileName,
            'mediaType': attachment.mediaType,
            'byteLength': attachment.byteLength,
            'sha256': attachment.sha256,
            'ownerKind': attachment.ownerKind.name,
            if (attachment.ownerId != null) 'ownerId': attachment.ownerId,
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: attachment.createdAt,
        ),
      );
      return attachment.id;
    });
  }

  Future<void> remove({
    required String projectId,
    required String attachmentId,
  }) {
    return database.transaction(() async {
      final project = await database.findProject(projectId);
      if (project == null) throw const AttachmentException('附件所属世界不存在');
      final attachment = await database.findAttachment(attachmentId);
      if (attachment == null || attachment.projectId != projectId) {
        throw const AttachmentException('附件不存在或不属于当前世界');
      }
      final bindings = await database.loadVisualAssetBindings(projectId);
      final derivedAttachmentIds = bindings
          .where((binding) => binding.sourceAttachmentId == attachmentId)
          .map((binding) => binding.derivedAttachmentId)
          .whereType<String>()
          .where((id) => id != attachmentId)
          .toSet();
      await database.clearAttachmentFieldReferences(
        projectId: projectId,
        attachmentId: attachmentId,
      );
      await database.deleteAttachment(attachmentId);
      for (final derivedId in derivedAttachmentIds) {
        await database.deleteAttachment(derivedId);
      }
      await database.appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'attachment.removed',
          truePayload: {
            'attachmentId': attachment.id,
            'fileName': attachment.fileName,
            'mediaType': attachment.mediaType,
            'byteLength': attachment.byteLength,
            'sha256': attachment.sha256,
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: DateTime.now().toUtc(),
        ),
      );
    });
  }

  Future<void> _validateOwner(WorldAttachment attachment) async {
    final ownerId = attachment.ownerId;
    if (attachment.ownerKind == AttachmentOwnerKind.project) {
      if (ownerId != null) {
        throw const AttachmentException('项目级附件不能指定所有者 ID');
      }
      return;
    }
    if (ownerId == null || ownerId.trim().isEmpty) {
      throw const AttachmentException('该附件类型必须指定所有者');
    }
    final belongs = switch (attachment.ownerKind) {
      AttachmentOwnerKind.project => true,
      AttachmentOwnerKind.entity =>
        (await database.findEntity(ownerId))?.projectId == attachment.projectId,
      AttachmentOwnerKind.canonDocument =>
        await (database.select(database.canonDocumentRecords)..where(
                  (row) =>
                      row.id.equals(ownerId) &
                      row.projectId.equals(attachment.projectId),
                ))
                .getSingleOrNull() !=
            null,
      AttachmentOwnerKind.event =>
        await (database.select(database.worldEventRecords)..where(
                  (row) =>
                      row.id.equals(ownerId) &
                      row.projectId.equals(attachment.projectId),
                ))
                .getSingleOrNull() !=
            null,
      AttachmentOwnerKind.worldMap =>
        await (database.select(database.worldMapRecords)..where(
                  (row) =>
                      row.id.equals(ownerId) &
                      row.projectId.equals(attachment.projectId),
                ))
                .getSingleOrNull() !=
            null,
    };
    if (!belongs) {
      throw const AttachmentException('附件所有者不存在或不属于当前世界');
    }
  }
}

String _validatedFileName(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty ||
      normalized.length > 255 ||
      normalized.contains('/') ||
      normalized.contains('\\') ||
      normalized.contains('\x00') ||
      normalized == '.' ||
      normalized == '..') {
    throw const AttachmentException('附件文件名无效');
  }
  return normalized;
}

String _validatedMediaType(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) return 'application/octet-stream';
  if (normalized.length > 255 ||
      !RegExp(
        r'^[a-z0-9][a-z0-9!#$&^_.+-]*/[a-z0-9][a-z0-9!#$&^_.+-]*$',
      ).hasMatch(normalized)) {
    throw const AttachmentException('附件媒体类型无效');
  }
  return normalized;
}

String _hex(List<int> bytes) =>
    bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();
