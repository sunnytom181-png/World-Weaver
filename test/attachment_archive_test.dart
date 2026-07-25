import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/data/worldsim_archive_service.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'attachments are audited, searchable, encrypted, and remapped',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '附件迁移世界');
      final project = (await database.findProject(projectId))!;
      await database.saveEntityType(
        EntityTypeDefinition(
          id: 'place',
          projectId: projectId,
          name: '地点',
          icon: 'place',
          fields: const [],
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: 'harbor',
          projectId: projectId,
          typeId: 'place',
          name: '港口',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
      );
      const bytes = <int>[0, 1, 2, 3, 4, 250, 251, 252];
      final attachmentId = await AttachmentService(database).add(
        projectId: projectId,
        fileName: 'harbor-map.bin',
        mediaType: 'application/octet-stream',
        bytes: bytes,
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: 'harbor',
      );

      final attachment = (await database.loadAttachments(projectId)).single;
      expect(attachment.id, attachmentId);
      expect(attachment.content, bytes);
      expect(attachment.sha256, hasLength(64));
      final searchResults = await database.searchWorld(
        projectId: projectId,
        query: 'harbor-map',
      );
      expect(
        searchResults.any(
          (result) =>
              result.kind == 'attachment' && result.recordId == attachmentId,
        ),
        isTrue,
      );
      expect(
        (await database.loadBranchHistory(
          project.currentBranchId,
        )).last.eventType,
        'attachment.added',
      );

      final archiveService = WorldsimArchiveService(
        database,
        kdfMemory: 1024,
        kdfIterations: 1,
      );
      final archive = await archiveService.exportProject(
        projectId: projectId,
        password: 'attachments-password',
      );
      final envelope = utf8.decode(archive);
      expect(envelope, isNot(contains('harbor-map.bin')));
      expect(envelope, isNot(contains(base64Encode(bytes))));

      final importedProjectId = await archiveService.importProject(
        bytes: archive,
        password: 'attachments-password',
      );
      final importedAttachments = await database.loadAttachments(
        importedProjectId,
      );
      final importedEntities = await database.loadEntities(importedProjectId);
      expect(importedAttachments, hasLength(1));
      expect(importedAttachments.single.content, bytes);
      expect(importedAttachments.single.fileName, 'harbor-map.bin');
      expect(
        importedAttachments.single.ownerId,
        importedEntities.singleWhere((entity) => entity.name == '港口').id,
      );
      await expectLater(
        archiveService.importProject(
          bytes: archive,
          password: 'attachments-password',
        ),
        throwsA(
          isA<WorldsimArchiveException>().having(
            (error) => error.message,
            'message',
            contains('已经导入'),
          ),
        ),
      );
    },
  );

  test(
    'attachment limits, hash validation, and storage preflight fail safely',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '附件边界世界');
      final service = AttachmentService(database);

      await expectLater(
        service.add(
          projectId: projectId,
          fileName: '../escape.txt',
          mediaType: 'text/plain',
          bytes: const [1],
        ),
        throwsA(isA<AttachmentException>()),
      );
      await expectLater(
        service.add(
          projectId: projectId,
          fileName: 'empty.txt',
          mediaType: 'text/plain',
          bytes: const [],
        ),
        throwsA(isA<AttachmentException>()),
      );
      expect(await database.loadAttachments(projectId), isEmpty);

      await service.add(
        projectId: projectId,
        fileName: 'safe.txt',
        mediaType: 'text/plain',
        bytes: utf8.encode('safe attachment'),
      );
      final snapshot = await database.exportProjectSnapshot(projectId);
      final attachment =
          (snapshot['attachments']! as List<Object?>).single
              as Map<String, Object?>;
      attachment['content'] = base64Encode(utf8.encode('tampered'));
      await expectLater(
        database.importProjectSnapshot(snapshot),
        throwsA(isA<FormatException>()),
      );
      attachment['content'] = base64Encode(utf8.encode('safe attachment'));
      attachment['ownerKind'] = 'unknown';
      await expectLater(
        database.importProjectSnapshot(snapshot),
        throwsA(isA<FormatException>()),
      );
      expect(await database.watchProjects().first, hasLength(1));

      final exporter = WorldsimArchiveService(
        database,
        kdfMemory: 1024,
        kdfIterations: 1,
      );
      final archive = await exporter.exportProject(
        projectId: projectId,
        password: 'storage-password',
      );
      final constrainedImporter = WorldsimArchiveService(
        database,
        kdfMemory: 1024,
        kdfIterations: 1,
        availableStorageBytes: () async => 0,
      );
      await expectLater(
        constrainedImporter.importProject(
          bytes: archive,
          password: 'storage-password',
        ),
        throwsA(
          isA<WorldsimArchiveException>().having(
            (error) => error.message,
            'message',
            contains('存储空间不足'),
          ),
        ),
      );
      expect(await database.watchProjects().first, hasLength(1));
    },
  );
}
