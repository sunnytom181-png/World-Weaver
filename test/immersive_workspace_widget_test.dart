import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/workspace_screen.dart';

void main() {
  testWidgets('immersive workspace hides creator surfaces and private truth', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '沉浸工作台世界');
    await database.saveEntityType(
      EntityTypeDefinition(
        id: 'person',
        projectId: projectId,
        name: '人物',
        icon: 'person',
        fields: const [],
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'actor',
        projectId: projectId,
        typeId: 'person',
        name: '可扮演角色',
        summary: '只知道自己的世界',
        values: const {'体力': 8},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.human, goals: ['找到商队']),
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'secret-actor',
        projectId: projectId,
        typeId: 'person',
        name: '不应出现的秘密实体',
        summary: '',
        values: const {'秘密': '幕后真相'},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.aiAuto),
      ),
    );
    await database.upsertKnowledge(
      KnowledgeFact(
        id: 'known',
        projectId: projectId,
        observerId: 'actor',
        factKey: 'market',
        content: '商队会经过旧市场',
        confidence: 0.8,
        visibility: VisibilityLevel.private,
        discoveredAt: DateTime.utc(2026, 5, 1),
      ),
    );
    final project = (await database.findProject(projectId))!;
    await database.appendEvent(
      SimulationEvent(
        id: 'public-event',
        projectId: projectId,
        branchId: project.currentBranchId,
        sequence: 0,
        type: 'world.changed',
        truePayload: const {'secret': 'CREATOR_TRUTH'},
        publicNarrative: '旧市场今天提前开门。',
        perceptionDeltas: const {},
        createdAt: DateTime.utc(2026, 5, 2),
      ),
    );
    await database.commitPerspectiveChange(
      projectId: projectId,
      perspective: PerspectiveMode.immersive,
      immersiveEntityId: 'actor',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(home: WorkspaceScreen(projectId: projectId)),
      ),
    );
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('沉浸身份'), findsWidgets);
    expect(find.text('可扮演角色'), findsWidgets);
    expect(find.text('行动台'), findsOneWidget);
    expect(find.text('身份与目标'), findsOneWidget);
    expect(find.text('情报与关系'), findsOneWidget);
    expect(find.text('简报与历史'), findsOneWidget);

    await tester.tap(find.text('情报与关系'));
    await tester.pumpAndSettle();
    expect(find.text('商队会经过旧市场'), findsOneWidget);
    expect(find.text('不应出现的秘密实体'), findsNothing);
    expect(find.textContaining('CREATOR_TRUTH'), findsNothing);

    await tester.tap(find.text('简报与历史'));
    await tester.pumpAndSettle();
    expect(find.text('旧市场今天提前开门。'), findsOneWidget);
    expect(find.text('世界'), findsNothing);
    expect(find.text('实体'), findsNothing);
    expect(find.text('推演'), findsNothing);
    expect(find.text('时间线'), findsNothing);
    expect(find.text('控制'), findsNothing);

    await tester.tap(find.byTooltip('返回创作者视角'));
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('世界'), findsWidgets);
    expect(find.text('控制'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
