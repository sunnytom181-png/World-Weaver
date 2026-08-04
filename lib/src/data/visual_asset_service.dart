import 'dart:convert';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/appearance.dart';
import '../domain/models.dart';
import 'app_database.dart';
import 'attachment_service.dart';

class VisualAssetException implements Exception {
  const VisualAssetException(this.message);
  final String message;

  @override
  String toString() => message;
}

class VisualAssetService {
  VisualAssetService(this.database, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final Uuid _uuid;

  Future<String> addImage({
    required String projectId,
    required AttachmentOwnerKind ownerKind,
    required String? ownerId,
    required VisualAssetSlot slot,
    required String fileName,
    required String mediaType,
    required Uint8List bytes,
    VisualAssetPresentation presentation = const VisualAssetPresentation(),
    DisclosureTier disclosure = DisclosureTier.public,
  }) async {
    if (!const {'image/jpeg', 'image/png', 'image/webp'}.contains(mediaType)) {
      throw const VisualAssetException('仅支持 JPEG、PNG 和 WebP 图片');
    }
    await _validateImage(bytes);
    return database.transaction(() async {
      final existing = await database.findVisualAssetBinding(
        projectId: projectId,
        ownerKind: ownerKind.name,
        ownerId: ownerId,
        slot: slot.name,
      );
      final sourceAttachmentId = await AttachmentService(database).add(
        projectId: projectId,
        fileName: fileName,
        mediaType: mediaType,
        bytes: bytes,
        ownerKind: ownerKind,
        ownerId: ownerId,
      );
      final id = existing?.id ?? _uuid.v4();
      await database.saveVisualAssetBinding(
        VisualAssetBindingRecordsCompanion.insert(
          id: id,
          projectId: projectId,
          ownerKind: ownerKind.name,
          ownerId: Value(ownerId),
          slot: slot.name,
          sourceAttachmentId: sourceAttachmentId,
          cropJson: Value(jsonEncode(presentation.toJson())),
          treatmentJson: Value(
            jsonEncode({'preset': presentation.treatment.name}),
          ),
          disclosureJson: Value(
            jsonEncode({'tier': disclosure.name, 'audienceIds': <String>[]}),
          ),
          themeOverridesJson: const Value('{}'),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      if (existing != null) {
        final derivedId = existing.derivedAttachmentId;
        if (derivedId != null) {
          await AttachmentService(
            database,
          ).remove(projectId: projectId, attachmentId: derivedId);
        }
        await AttachmentService(database).remove(
          projectId: projectId,
          attachmentId: existing.sourceAttachmentId,
        );
      }
      return id;
    });
  }

  Future<void> updatePresentation({
    required VisualAssetBindingRecord binding,
    required VisualAssetPresentation presentation,
    required DisclosureTier disclosure,
  }) {
    return database.saveVisualAssetBinding(
      VisualAssetBindingRecordsCompanion.insert(
        id: binding.id,
        projectId: binding.projectId,
        ownerKind: binding.ownerKind,
        ownerId: Value(binding.ownerId),
        slot: binding.slot,
        sourceAttachmentId: binding.sourceAttachmentId,
        derivedAttachmentId: Value(binding.derivedAttachmentId),
        cropJson: Value(jsonEncode(presentation.toJson())),
        treatmentJson: Value(
          jsonEncode({'preset': presentation.treatment.name}),
        ),
        disclosureJson: Value(
          jsonEncode({'tier': disclosure.name, 'audienceIds': <String>[]}),
        ),
        themeOverridesJson: Value(binding.themeOverridesJson),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> removeBinding(VisualAssetBindingRecord binding) async {
    await database.transaction(() async {
      await database.deleteVisualAssetBinding(binding.id);
      final derivedId = binding.derivedAttachmentId;
      if (derivedId != null) {
        await AttachmentService(
          database,
        ).remove(projectId: binding.projectId, attachmentId: derivedId);
      }
      await AttachmentService(database).remove(
        projectId: binding.projectId,
        attachmentId: binding.sourceAttachmentId,
      );
    });
  }

  Future<void> attachDerivedImage({
    required VisualAssetBindingRecord binding,
    required Uint8List pngBytes,
    required String modelVersion,
  }) async {
    await _validateImage(pngBytes);
    await database.transaction(() async {
      final previousDerivedId = binding.derivedAttachmentId;
      final derivedId = await AttachmentService(database).add(
        projectId: binding.projectId,
        fileName: '${binding.slot}-cutout.png',
        mediaType: 'image/png',
        bytes: pngBytes,
        ownerKind: AttachmentOwnerKind.values.byName(binding.ownerKind),
        ownerId: binding.ownerId,
      );
      await database.saveVisualAssetBinding(
        VisualAssetBindingRecordsCompanion.insert(
          id: binding.id,
          projectId: binding.projectId,
          ownerKind: binding.ownerKind,
          ownerId: Value(binding.ownerId),
          slot: binding.slot,
          sourceAttachmentId: binding.sourceAttachmentId,
          derivedAttachmentId: Value(derivedId),
          cropJson: Value(binding.cropJson),
          treatmentJson: Value(
            jsonEncode({
              ..._jsonMap(binding.treatmentJson),
              'mattingModel': modelVersion,
            }),
          ),
          disclosureJson: Value(binding.disclosureJson),
          themeOverridesJson: Value(binding.themeOverridesJson),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      if (previousDerivedId != null) {
        await AttachmentService(
          database,
        ).remove(projectId: binding.projectId, attachmentId: previousDerivedId);
      }
    });
  }

  Future<void> _validateImage(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > AttachmentService.maxAttachmentBytes) {
      throw const VisualAssetException('图片为空或超过 32 MiB');
    }
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final width = frame.image.width;
      final height = frame.image.height;
      frame.image.dispose();
      codec.dispose();
      if (width < 32 || height < 32) {
        throw const VisualAssetException('图片尺寸至少需要 32×32');
      }
      if (width > 12000 || height > 12000) {
        throw const VisualAssetException('图片尺寸过大，请先缩小到 12000 像素以内');
      }
    } on VisualAssetException {
      rethrow;
    } on Object {
      throw const VisualAssetException('无法读取该图片，请换一张重试');
    }
  }
}

Map<String, Object?> _jsonMap(String value) {
  try {
    final decoded = jsonDecode(value);
    if (decoded is Map<Object?, Object?>) {
      return decoded.map((key, item) => MapEntry(key.toString(), item));
    }
  } on FormatException {
    // Ignore corrupt optional treatment metadata and preserve the image.
  }
  return <String, Object?>{};
}
