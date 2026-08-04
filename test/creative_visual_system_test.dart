import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/data/local_publish_service.dart';
import 'package:world_weaver/src/data/reader_projection.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'world canvas stays a draft and does not create world history',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(
        name: '画布测试',
        gameType: GameType.strategy,
      );
      final project = (await database.findProject(projectId))!;
      final before = await database.loadBranchHistory(project.currentBranchId);

      await database.saveWorkspaceDraft(
        projectId: projectId,
        surface: 'world_canvas',
        payload: {
          'version': 1,
          'nodes': [
            {
              'id': 'node-1',
              'kind': 'entity',
              'referenceId': 'entity-1',
              'x': 120.0,
              'y': 80.0,
            },
          ],
          'edges': const [],
        },
      );

      final draft = await database.loadWorkspaceDraft(
        projectId: projectId,
        surface: 'world_canvas',
      );
      final after = await database.loadBranchHistory(project.currentBranchId);
      expect(draft, isNotNull);
      expect(decodeJsonMap(draft!.payloadJson)['version'], 1);
      expect(after, hasLength(before.length));
    },
  );

  test('imageReference survives entity template serialization', () {
    const definition = EntityTypeDefinition(
      id: 'character',
      projectId: 'project',
      name: '人物',
      icon: 'person',
      fields: [
        EntityFieldDefinition(
          key: 'portrait_gallery',
          label: '旅行画像',
          kind: FieldKind.imageReference,
        ),
      ],
    );
    final restored = EntityTypeDefinition.fromJson(definition.toJson());
    expect(restored.fields.single.kind, FieldKind.imageReference);
  });

  test('offline HTML follows all four themes and honors reduced motion', () {
    const projection = ReaderProjection(
      title: '瓦洛里亚',
      description: '离线世界档案',
      lens: ReaderLens.public(),
      sections: [
        ReaderSection(
          id: 'intro',
          kind: 'canon',
          title: '世界概览',
          markdown: '一段公开内容。',
          relatedIds: [],
        ),
      ],
    );
    const service = LocalPublishService();
    for (final themeId in WorldWeaverThemeId.values) {
      final html = service.buildHtml(
        projection: projection,
        attachments: const [],
        appearance: AppearanceProfile(
          themeId: themeId,
          motionLevel: MotionLevel.off,
        ),
      );
      expect(html, contains('WORLD WEAVER'));
      expect(html, contains('公开视角'));
      expect(html, contains('animation:none!important'));
    }
  });

  test(
    'deleting an image clears field and derived visual references',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(
        name: '图片引用测试',
        gameType: GameType.character,
      );
      await database.saveEntityType(
        EntityTypeDefinition(
          id: 'character',
          projectId: projectId,
          name: '人物',
          icon: 'person',
          fields: const [],
        ),
      );
      const entityId = 'character-1';
      await database.saveEntity(
        WorldEntity(
          id: entityId,
          projectId: projectId,
          typeId: 'character',
          name: '测试人物',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
      );
      final attachments = AttachmentService(database);
      final sourceId = await attachments.add(
        projectId: projectId,
        fileName: 'portrait.bin',
        mediaType: 'application/octet-stream',
        bytes: const [1, 2, 3],
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: entityId,
      );
      final derivedId = await attachments.add(
        projectId: projectId,
        fileName: 'portrait-derived.bin',
        mediaType: 'application/octet-stream',
        bytes: const [4, 5, 6],
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: entityId,
      );
      await database.saveEntity(
        WorldEntity(
          id: entityId,
          projectId: projectId,
          typeId: 'character',
          name: '测试人物',
          summary: '',
          values: {'customImage': sourceId},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
      );
      await database.saveVisualAssetBinding(
        VisualAssetBindingRecordsCompanion.insert(
          id: 'binding-1',
          projectId: projectId,
          ownerKind: AttachmentOwnerKind.entity.name,
          ownerId: const Value(entityId),
          slot: VisualAssetSlot.portrait.name,
          sourceAttachmentId: sourceId,
          derivedAttachmentId: Value(derivedId),
          updatedAt: DateTime.now().toUtc(),
        ),
      );

      final impact = await database.inspectAttachmentReferences(
        projectId: projectId,
        attachmentId: sourceId,
      );
      expect(impact.visualBindingCount, 1);
      expect(impact.entityFieldCount, 1);

      await attachments.remove(projectId: projectId, attachmentId: sourceId);
      expect(await database.findAttachment(sourceId), isNull);
      expect(await database.findAttachment(derivedId), isNull);
      expect(await database.loadVisualAssetBindings(projectId), isEmpty);
      final restored = (await database.findEntity(entityId))!;
      expect(
        decodeJsonMap(restored.valuesJson),
        isNot(contains('customImage')),
      );
    },
  );
}
