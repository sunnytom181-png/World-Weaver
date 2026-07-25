import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  test(
    'turn start, turn end, and event commit rules are atomic and replayable',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final setup = await _createActor(database, '生命周期世界');
      await database.saveRule(
        _incrementRule(setup.projectId, 'turn-start', RuleTrigger.turnStart, 1),
      );
      await database.saveRule(
        _incrementRule(
          setup.projectId,
          'event-committed',
          RuleTrigger.eventCommitted,
          10,
        ),
      );
      await database.saveRule(
        _incrementRule(setup.projectId, 'turn-end', RuleTrigger.turnEnd, 100),
      );

      final coordinator = SimulationCoordinator(database);
      final runId = await coordinator.createStrategicTurn(
        projectId: setup.projectId,
        branchId: setup.branchId,
        title: '第一回合',
        participantIds: [setup.actorId],
        timeUnit: '月',
      );
      expect(await _score(database, setup.actorId), 11);

      await SimulationService(database).submitAction(
        projectId: setup.projectId,
        branchId: setup.branchId,
        actorId: setup.actorId,
        actionType: 'wait',
        intent: '等待局势变化',
        simulationRunId: runId,
      );
      final result = await coordinator.commitStrategicTurn(
        runId: runId,
        randomSeed: 42,
      );

      expect(result.pendingAdjudicationRuleIds, isEmpty);
      expect(await _score(database, setup.actorId), 121);
      final history = await database.loadBranchHistory(setup.branchId);
      expect(history.map((event) => event.eventType), [
        'rule.trigger.turnStart',
        'strategic.turn.committed',
      ]);
      final startPayload = decodeJsonMap(history.first.truePayloadJson);
      final endPayload = decodeJsonMap(history.last.truePayloadJson);
      expect(startPayload['ruleEvaluations'], hasLength(2));
      expect(endPayload['lifecycleRuleEvaluations'], hasLength(2));
      expect(
        (startPayload['stateDiff'] as Map<Object?, Object?>).keys,
        contains(setup.actorId),
      );

      final snapshot = await database.exportProjectSnapshot(setup.projectId);
      final importedId = await database.importProjectSnapshot(snapshot);
      final importedActor = (await database.loadEntities(importedId)).single;
      expect(entityFromRecord(importedActor).values['score'], 121);
    },
  );

  test(
    'scene close rules and event commit rules share one transaction',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final setup = await _createActor(database, '场景生命周期世界');
      await database.saveRule(
        _incrementRule(
          setup.projectId,
          'scene-close',
          RuleTrigger.sceneClosed,
          1,
        ),
      );
      await database.saveRule(
        _incrementRule(
          setup.projectId,
          'event-committed',
          RuleTrigger.eventCommitted,
          10,
        ),
      );

      final coordinator = SimulationCoordinator(database);
      final runId = await coordinator.createScene(
        projectId: setup.projectId,
        branchId: setup.branchId,
        title: '城门会面',
        participantIds: [setup.actorId],
      );
      await coordinator.closeScene(
        runId: runId,
        outcome: '会面结束',
        publicNarrative: '双方离开城门。',
      );

      expect(await _score(database, setup.actorId), 11);
      final history = await database.loadBranchHistory(setup.branchId);
      expect(history.single.eventType, 'scene.closed');
      final payload = decodeJsonMap(history.single.truePayloadJson);
      expect(payload['ruleEvaluations'], hasLength(2));
      expect(
        (payload['stateDiff'] as Map<Object?, Object?>).keys,
        contains(setup.actorId),
      );
    },
  );

  test('lifecycle rules requiring adjudication never mutate state', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final setup = await _createActor(database, '安全生命周期世界');
    await database.saveRule(
      RuleDefinition(
        id: 'manual-turn-start',
        projectId: setup.projectId,
        name: '人工决定开局变化',
        trigger: RuleTrigger.turnStart,
        resolver: RuleResolver.human,
        conditions: const [],
        effects: const [
          RuleEffect(
            operator: RuleEffectOperator.increment,
            fieldPath: 'score',
            value: 999,
          ),
        ],
      ),
    );

    await SimulationCoordinator(database).createStrategicTurn(
      projectId: setup.projectId,
      branchId: setup.branchId,
      title: '待裁定回合',
      participantIds: [setup.actorId],
      timeUnit: '季',
    );

    expect(await _score(database, setup.actorId), 0);
    final history = await database.loadBranchHistory(setup.branchId);
    final payload = decodeJsonMap(history.single.truePayloadJson);
    expect(payload['pendingAdjudicationRuleIds'], ['manual-turn-start']);
    final evaluation =
        (payload['ruleEvaluations'] as List<Object?>).single
            as Map<Object?, Object?>;
    expect(evaluation['requiresAdjudication'], isTrue);
    expect(evaluation['applied'], isFalse);
  });
}

Future<({String projectId, String branchId, String actorId})> _createActor(
  AppDatabase database,
  String name,
) async {
  final projectId = await database.createProject(name: name);
  final project = (await database.findProject(projectId))!;
  const actorId = 'actor';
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
      id: actorId,
      projectId: projectId,
      typeId: 'person',
      name: '参与者',
      summary: '',
      values: const {'score': 0},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.human),
    ),
  );
  return (
    projectId: projectId,
    branchId: project.currentBranchId,
    actorId: actorId,
  );
}

RuleDefinition _incrementRule(
  String projectId,
  String id,
  RuleTrigger trigger,
  num amount,
) {
  return RuleDefinition(
    id: id,
    projectId: projectId,
    name: id,
    trigger: trigger,
    resolver: RuleResolver.deterministic,
    conditions: const [],
    effects: [
      RuleEffect(
        operator: RuleEffectOperator.increment,
        fieldPath: 'score',
        value: amount,
      ),
    ],
  );
}

Future<Object?> _score(AppDatabase database, String actorId) async {
  return entityFromRecord(
    (await database.findEntity(actorId))!,
  ).values['score'];
}
