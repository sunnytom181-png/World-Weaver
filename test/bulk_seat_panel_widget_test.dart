import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/control_page.dart';

void main() {
  testWidgets('bulk seat panel configures actors but never lists factions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '批量面板世界');
    final types = await database.loadEntityTypes(projectId);
    final governmentType = types.singleWhere((type) => type.name == '政权');
    final characterType = types.singleWhere((type) => type.name == '角色');
    const factionTypeId = 'faction-type';
    await database.commitEntityType(
      EntityTypeDefinition(
        id: factionTypeId,
        projectId: projectId,
        name: factionTypeName,
        icon: 'account_tree',
        description: factionTypeDescription,
        fields: const [],
      ),
    );
    await database.saveProviderProfile(
      id: 'provider',
      name: '本地模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'qwen-test',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    Future<void> save(String id, String typeId) {
      return database.saveEntity(
        WorldEntity(
          id: id,
          projectId: projectId,
          typeId: typeId,
          name: id,
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
      );
    }

    await save('海岬共和国', governmentType.id);
    await save('林澜', characterType.id);
    await save('西方阵营', factionTypeId);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(
            body: ControlPage(projectId: projectId, onOpenTutorial: () {}),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);

    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await _pumpFrames(tester);
    await tester.tap(find.text('批量配置'));
    await _pumpFrames(tester);
    expect(find.text('批量配置 AI 模型'), findsOneWidget);
    expect(find.text('已选择 2 个实体'), findsOneWidget);
    expect(find.text('海岬共和国'), findsWidgets);
    expect(find.text('林澜'), findsWidgets);
    expect(find.text('西方阵营'), findsNothing);
    expect(find.text('qwen-test'), findsOneWidget);
    expect(find.text('统一设为 AI 建议，人类确认'), findsOneWidget);
    await tester.tap(find.text('应用到 2 个实体'));
    await _pumpFrames(tester);

    final actors = (await database.loadEntities(projectId))
        .where((record) => record.typeId != factionTypeId)
        .map(entityFromRecord)
        .toList(growable: false);
    expect(actors, hasLength(2));
    expect(
      actors.every(
        (entity) =>
            entity.seat.providerProfileId == 'provider' &&
            entity.seat.model == 'qwen-test' &&
            entity.seat.mode == ControllerMode.aiAssist,
      ),
      isTrue,
    );
    final faction = entityFromRecord(
      (await database.loadEntities(
        projectId,
      )).singleWhere((record) => record.typeId == factionTypeId),
    );
    expect(faction.seat.providerProfileId, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 14; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
