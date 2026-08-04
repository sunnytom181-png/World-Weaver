import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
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
}
