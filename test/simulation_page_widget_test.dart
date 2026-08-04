import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';
import 'package:world_weaver/src/simulation/model_request_coordinator.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/simulation_page.dart';

void main() {
  testWidgets('simulation can activate configured but paused AI seats', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '席位启用世界');
    final project = (await database.findProject(projectId))!;
    final governmentType = (await database.loadEntityTypes(
      projectId,
    )).singleWhere((type) => type.name == '政权');
    await database.saveProviderProfile(
      id: 'provider',
      name: '模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    Future<void> save(String id, ControllerMode mode) {
      return database.saveEntity(
        WorldEntity(
          id: id,
          projectId: projectId,
          typeId: governmentType.id,
          name: id,
          summary: '',
          values: const {},
          tags: const {},
          seat: AgentSeat(
            mode: mode,
            providerProfileId: 'provider',
            model: 'test-model',
          ),
        ),
      );
    }

    await save('甲国', ControllerMode.aiAssist);
    await save('乙国', ControllerMode.inactive);
    final runId = await SimulationCoordinator(database).createStrategicTurn(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '第一回合',
      participantIds: const ['甲国', '乙国'],
      timeUnit: '月',
    );
    final requestCoordinator = ModelRequestCoordinator();
    addTearDown(requestCoordinator.dispose);
    final operation = requestCoordinator.begin(
      '测试提案进度',
      scopeKey: 'simulation-proposals:$projectId:$runId',
    );
    operation.updateProgress(
      const ModelOperationProgress(
        completed: 0,
        total: 2,
        activeLabels: ['甲国'],
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          modelRequestCoordinatorProvider.overrideWithValue(requestCoordinator),
        ],
        child: MaterialApp(
          home: Scaffold(body: SimulationPage(projectId: projectId)),
        ),
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('② 让 AI 提案（1 席）'), findsOneWidget);
    expect(find.text('启用已配模型（1）'), findsOneWidget);
    expect(find.text('AI 提案进度 · 0/2 席'), findsOneWidget);
    expect(find.textContaining('正在生成：甲国'), findsOneWidget);
    operation.updateProgress(
      const ModelOperationProgress(
        completed: 1,
        total: 2,
        warningCount: 1,
        activeLabels: ['乙国'],
      ),
    );
    await _pumpFrames(tester);
    expect(find.text('AI 提案进度 · 1/2 席'), findsOneWidget);
    expect(find.textContaining('1 项篇幅不足但已保留'), findsOneWidget);
    await tester.tap(find.text('启用已配模型（1）'));
    await _pumpFrames(tester);
    expect(find.text('② 让 AI 提案（2 席）'), findsOneWidget);
    expect(find.text('启用已配模型（1）'), findsNothing);
    expect(
      entityFromRecord((await database.findEntity('乙国'))!).seat.mode,
      ControllerMode.aiAssist,
    );
    operation.complete();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('turn dialog only lists actors allowed by the game type', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _expectParticipantDialog(
      tester,
      gameType: GameType.strategy,
      visibleName: '海岬共和国',
      hiddenNames: const ['林澜', '西方阵营'],
    );
    await _expectParticipantDialog(
      tester,
      gameType: GameType.character,
      visibleName: '林澜',
      hiddenNames: const ['海岬共和国', '西方阵营'],
    );
  });

  testWidgets(
    'simulation separates audit logs and requires host adjudication',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '群岛议会');
      final project = (await database.findProject(projectId))!;
      for (final entity in const [
        WorldEntity(
          id: 'north',
          projectId: 'placeholder',
          typeId: 'nation',
          name: '北港同盟',
          summary: '',
          values: {},
          tags: {},
          seat: AgentSeat(mode: ControllerMode.human),
        ),
        WorldEntity(
          id: 'south',
          projectId: 'placeholder',
          typeId: 'nation',
          name: '南湾议会',
          summary: '',
          values: {},
          tags: {},
          seat: AgentSeat(mode: ControllerMode.human),
        ),
      ]) {
        await database.saveEntity(
          WorldEntity(
            id: entity.id,
            projectId: projectId,
            typeId: entity.typeId,
            name: entity.name,
            summary: entity.summary,
            values: entity.values,
            tags: entity.tags,
            seat: entity.seat,
          ),
        );
      }
      await database.appendEvent(
        SimulationEvent(
          id: 'audit-only',
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'control.seat.configured',
          truePayload: const {},
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026, 7, 26),
        ),
      );
      final runId = await SimulationCoordinator(database).createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '第一回合',
        participantIds: const ['north', 'south'],
        timeUnit: '月',
      );
      await SimulationService(database).submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
        actorId: 'north',
        actionType: '外交',
        intent: '公开邀请南湾议会谈判',
        targetIds: const ['south'],
        visibility: VisibilityLevel.public,
      );
      final requestCoordinator = ModelRequestCoordinator();
      addTearDown(requestCoordinator.dispose);
      await database.saveWorkspaceDraft(
        projectId: projectId,
        branchId: project.currentBranchId,
        surface: 'strategic_adjudication',
        contextKey: runId,
        payload: const {
          'summary': '',
          'actionDecisions': {'action-placeholder': true},
          'ruleDecisions': <String, bool?>{},
          'verdicts': {'action-placeholder': ''},
          'publicNarratives': {'action-placeholder': ''},
        },
        status: 'generating',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(database),
            modelRequestCoordinatorProvider.overrideWithValue(
              requestCoordinator,
            ),
          ],
          child: MaterialApp(
            home: Scaffold(body: SimulationPage(projectId: projectId)),
          ),
        ),
      );
      await _pumpFrames(tester);

      expect(find.text('1 项待裁定'), findsOneWidget);
      expect(find.text('还没有推演结果'), findsOneWidget);
      expect(find.text('control.seat.configured'), findsNothing);

      await tester.tap(find.text('全部审计'));
      await _pumpFrames(tester);
      expect(find.text('角色控制配置已更新'), findsOneWidget);
      await tester.tap(find.text('角色控制配置已更新'));
      await _pumpFrames(tester);
      expect(find.text('这是一条角色控制配置记录，不属于推演剧情。'), findsOneWidget);

      await tester.tap(find.text('只看推演'));
      await _pumpFrames(tester);
      final verdictOperation = requestCoordinator.begin(
        '测试判词恢复',
        scopeKey: 'simulation-verdicts:$projectId:$runId',
      );
      verdictOperation.updateProgress(
        const ModelOperationProgress(
          completed: 0,
          total: 1,
          activeLabels: ['北港同盟'],
        ),
      );
      await tester.tap(find.text('③ 裁定 / AI 生成判词（1）'));
      await _pumpFrames(tester);

      expect(find.text('主持裁定 · 第一回合'), findsOneWidget);
      expect(find.text('判词生成进度：0/1 · 正在裁定 北港同盟'), findsOneWidget);
      expect(find.text('已恢复裁定表单，但其中还没有生成判词'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await _pumpFrames(tester);
      expect(find.text('AI 判词生成进度 · 0/1'), findsOneWidget);
      expect(find.text('返回裁定'), findsOneWidget);
      await tester.tap(find.text('返回裁定'));
      await _pumpFrames(tester);
      expect(find.text('判词生成进度：0/1 · 正在裁定 北港同盟'), findsOneWidget);
      verdictOperation.complete();
      await _pumpFrames(tester);
      expect(find.text('按行动者判定'), findsOneWidget);
      expect(find.text('北港同盟'), findsWidgets);
      expect(find.text('1 项行动 · 有待处理问题'), findsOneWidget);
      expect(find.text('AI 批量生成判词（推荐）'), findsOneWidget);
      expect(find.text('✨ 为所有国家生成判词'), findsOneWidget);
      expect(find.text('确认裁定并结算'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == '主持判词',
        ),
        findsNothing,
      );
      await tester.tap(find.text('北港同盟').last);
      await _pumpFrames(tester);
      final verdictField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == '主持判词',
      );
      expect(verdictField, findsOneWidget);
      await tester.enterText(verdictField, '谈判邀请成立，但双方需要在下一回合确定议程。');
      await tester.tap(find.text('确认裁定并结算'));
      await _pumpFrames(tester);

      expect(find.text('宏观回合结算'), findsOneWidget);
      await tester.tap(find.text('宏观回合结算'));
      await _pumpFrames(tester);
      expect(find.text('沉浸式查看本轮判词'), findsOneWidget);
      await tester.tap(find.text('沉浸式查看本轮判词'));
      await _pumpFrames(tester);
      expect(find.text('沉浸式判词阅读'), findsOneWidget);
      expect(find.text('主持判词'), findsOneWidget);
      expect(find.text('谈判邀请成立，但双方需要在下一回合确定议程。'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await _pumpFrames(tester);
      final history = await database.loadBranchHistory(project.currentBranchId);
      final committed = history.last;
      expect(committed.eventType, 'strategic.turn.committed');
      expect(committed.truePayloadJson, contains('谈判邀请成立，但双方需要在下一回合确定议程。'));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}

Future<void> _expectParticipantDialog(
  WidgetTester tester, {
  required GameType gameType,
  required String visibleName,
  required List<String> hiddenNames,
}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  final database = AppDatabase(NativeDatabase.memory());
  final projectId = await database.createProject(
    name: '${gameType.name}世界',
    gameType: gameType,
  );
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
  for (final entry in [
    ('government', '海岬共和国', governmentType.id),
    ('character', '林澜', characterType.id),
    ('faction', '西方阵营', factionTypeId),
  ]) {
    await database.saveEntity(
      WorldEntity(
        id: entry.$1,
        projectId: projectId,
        typeId: entry.$3,
        name: entry.$2,
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.inactive),
      ),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        home: Scaffold(body: SimulationPage(projectId: projectId)),
      ),
    ),
  );
  await _pumpFrames(tester);
  await tester.tap(find.text('① 开始新回合'));
  await _pumpFrames(tester);
  expect(find.text(visibleName), findsOneWidget);
  for (final hiddenName in hiddenNames) {
    expect(find.text(hiddenName), findsNothing);
  }
  await tester.tap(find.text('取消'));
  await _pumpFrames(tester);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
  await database.close();
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
