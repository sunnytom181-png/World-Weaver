import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/simulation_page.dart';

void main() {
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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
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
      await tester.tap(find.text('③ 审阅并裁定（1）'));
      await _pumpFrames(tester);

      expect(find.text('主持裁定 · 第一回合'), findsOneWidget);
      expect(find.text('北港同盟 · 外交'), findsWidgets);
      expect(find.text('AI 起草全部判词'), findsOneWidget);
      expect(find.text('确认裁定并结算'), findsOneWidget);
      final verdictField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == '主持判词',
      );
      expect(verdictField, findsOneWidget);
      await tester.enterText(verdictField, '谈判邀请成立，但双方需要在下一回合确定议程。');
      await tester.tap(find.text('确认裁定并结算'));
      await _pumpFrames(tester);

      expect(find.text('宏观回合结算'), findsOneWidget);
      final history = await database.loadBranchHistory(project.currentBranchId);
      final committed = history.last;
      expect(committed.eventType, 'strategic.turn.committed');
      expect(committed.truePayloadJson, contains('谈判邀请成立，但双方需要在下一回合确定议程。'));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
