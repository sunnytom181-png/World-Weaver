import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  late AppDatabase database;
  late String projectId;
  late ProjectRecord project;
  late SimulationCoordinator coordinator;

  const entities = [
    WorldEntity(
      id: 'nation',
      projectId: 'placeholder',
      typeId: 'type',
      name: '国家',
      summary: '',
      values: {'treasury': 100},
      tags: {},
      seat: AgentSeat(mode: ControllerMode.human),
    ),
    WorldEntity(
      id: 'organization',
      projectId: 'placeholder',
      typeId: 'type',
      name: '组织',
      summary: '',
      values: {'treasury': 50},
      tags: {},
      seat: AgentSeat(mode: ControllerMode.human),
    ),
    WorldEntity(
      id: 'person-a',
      projectId: 'placeholder',
      typeId: 'type',
      name: '人物甲',
      summary: '',
      values: {'initiative': 2},
      tags: {},
      seat: AgentSeat(mode: ControllerMode.human),
    ),
    WorldEntity(
      id: 'person-b',
      projectId: 'placeholder',
      typeId: 'type',
      name: '人物乙',
      summary: '',
      values: {'initiative': 9},
      tags: {},
      seat: AgentSeat(mode: ControllerMode.human),
    ),
  ];

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    projectId = await database.createProject(name: '双尺度世界');
    project = (await database.findProject(projectId))!;
    coordinator = SimulationCoordinator(database);
    for (final entity in entities) {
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
  });

  tearDown(() => database.close());

  test(
    'strategic commands commit together with conflicts and state changes',
    () async {
      await database.saveRule(
        RuleDefinition(
          id: 'turn-cost',
          projectId: projectId,
          name: '回合行动成本',
          trigger: RuleTrigger.actionSubmitted,
          resolver: RuleResolver.deterministic,
          conditions: const [],
          effects: const [
            RuleEffect(
              operator: RuleEffectOperator.decrement,
              fieldPath: 'treasury',
              value: 5,
            ),
          ],
        ),
      );
      final runId = await coordinator.createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '第一季度',
        participantIds: const ['nation', 'organization'],
        timeUnit: '季度',
      );
      final service = SimulationService(database);
      await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
        actorId: 'nation',
        actionType: 'pressure',
        intent: '向组织施压',
        targetIds: const ['organization'],
        visibility: VisibilityLevel.public,
      );
      await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
        actorId: 'organization',
        actionType: 'counter',
        intent: '反制国家压力',
        targetIds: const ['nation'],
        visibility: VisibilityLevel.private,
      );
      final pending = await database.loadPendingActions(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
      );
      final nationAction = pending.singleWhere(
        (record) => record.actorId == 'nation',
      );
      expect(
        () => service.approveAction(pending.first, publicNarrative: '不应单独提交'),
        throwsStateError,
      );

      final preview = await coordinator.previewStrategicTurn(
        runId: runId,
        randomSeed: 10,
      );
      expect(preview.conflicts.single.reciprocal, isTrue);
      await expectLater(
        coordinator.commitStrategicTurn(runId: runId, randomSeed: 10),
        throwsStateError,
      );
      final result = await coordinator.commitStrategicTurn(
        runId: runId,
        adjudication: StrategicTurnAdjudication(
          actionDecisions: {
            for (final action in preview.actions) action.id: true,
          },
        ),
        publicNarratives: {nationAction.id: '国家宣布采取经济措施。'},
        adjudicationNotes: {nationAction.id: '施压成立，但会提高双方下一轮谈判成本。'},
        adjudicationSummary: '双方的经济对抗公开升级，秘密反制仍在继续。',
        randomSeed: 10,
      );

      final history = await database.loadBranchHistory(project.currentBranchId);
      final payload = decodeJsonMap(history.single.truePayloadJson);
      final savedNation = entityFromRecord(
        (await database.findEntity('nation'))!,
      );
      final savedOrganization = entityFromRecord(
        (await database.findEntity('organization'))!,
      );
      final run = simulationRunFromRecord(
        (await database.findSimulationRun(runId))!,
      );

      expect(result.actionCount, 2);
      expect(result.committedActionCount, 2);
      expect(result.rejectedActionCount, 0);
      expect(result.conflicts.single.reciprocal, isTrue);
      expect(result.changedEntityIds, containsAll(['nation', 'organization']));
      expect(result.worldTime.step, 1);
      expect(result.worldTime.unit, '季度');
      expect(history.single.eventType, 'strategic.turn.committed');
      expect(history.single.publicNarrative, '国家宣布采取经济措施。');
      expect((payload['actions'] as List<Object?>), hasLength(2));
      expect((payload['conflicts'] as List<Object?>), hasLength(1));
      expect(payload['adjudicationSummary'], '双方的经济对抗公开升级，秘密反制仍在继续。');
      final savedNationAction = (payload['actions'] as List<Object?>)
          .whereType<Map<Object?, Object?>>()
          .singleWhere((action) => action['actionId'] == nationAction.id);
      expect(savedNationAction['adjudicationNarrative'], '施压成立，但会提高双方下一轮谈判成本。');
      final nationKnowledge = await database.loadKnowledge(
        projectId: projectId,
        observerId: 'nation',
      );
      final organizationKnowledge = await database.loadKnowledge(
        projectId: projectId,
        observerId: 'organization',
      );
      expect(
        nationKnowledge.single.content,
        contains('主持判词：施压成立，但会提高双方下一轮谈判成本。'),
      );
      expect(
        organizationKnowledge.single.content,
        isNot(contains('施压成立，但会提高双方下一轮谈判成本。')),
      );
      expect(organizationKnowledge.single.content, contains('本方原行动：反制国家压力'));
      expect(savedNation.values['treasury'], 95);
      expect(savedOrganization.values['treasury'], 45);
      expect(run.status, SimulationRunStatus.completed);
      expect(run.currentStep, 1);
      expect(
        database
            .worldClockFromProject((await database.findProject(projectId))!)
            .toJson(),
        result.worldTime.toJson(),
      );
      expect(payload['settingsDiff'], isA<Map<Object?, Object?>>());
      expect(
        await database.loadPendingActions(
          projectId: projectId,
          branchId: project.currentBranchId,
          simulationRunId: runId,
        ),
        isEmpty,
      );

      final secondRunId = await coordinator.createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '第二季度',
        participantIds: const ['nation'],
        timeUnit: '季度',
      );
      await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: secondRunId,
        actorId: 'nation',
        actionType: 'wait',
        intent: '等待下一季度',
      );
      final secondResult = await coordinator.commitStrategicTurn(
        runId: secondRunId,
        randomSeed: 11,
      );
      expect(secondResult.worldTime.step, 2);
      final secondHistory = await database.loadBranchHistory(
        project.currentBranchId,
      );
      await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: secondHistory.first,
        name: '第一季度分支',
      );
      expect(
        database
            .worldClockFromProject((await database.findProject(projectId))!)
            .step,
        1,
      );
    },
  );

  test(
    'scene limits participants and closes back into the same macro time',
    () async {
      final runId = await coordinator.createScene(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '码头密谈',
        participantIds: const ['person-a', 'person-b'],
        locationId: 'harbor',
        stepLimit: 3,
      );
      final service = SimulationService(database);
      await expectLater(
        service.submitAction(
          projectId: projectId,
          branchId: project.currentBranchId,
          simulationRunId: runId,
          actorId: 'nation',
          actionType: 'intrude',
          intent: '闯入场景',
        ),
        throwsStateError,
      );
      await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
        actorId: 'person-a',
        actionType: 'speak',
        intent: '提出合作条件',
      );
      await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
        actorId: 'person-b',
        actionType: 'interrupt',
        intent: '抢先打断谈判',
      );
      final queue = await database.loadPendingActions(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
      );
      expect(queue.map((record) => record.actorId), ['person-b', 'person-a']);
      await expectLater(
        service.approveAction(queue.last, publicNarrative: ''),
        throwsStateError,
      );
      await service.rejectAction(queue.first);
      expect(
        (await database.loadKnowledge(
          projectId: projectId,
          observerId: 'person-b',
        )).single.content,
        contains('裁定结果：被主持驳回'),
      );
      expect(
        await database.loadKnowledge(
          projectId: projectId,
          observerId: 'person-a',
        ),
        isEmpty,
      );
      await service.approveAction(queue.last, publicNarrative: '');
      expect(
        simulationRunFromRecord(
          (await database.findSimulationRun(runId))!,
        ).currentStep,
        1,
      );

      final closeEventId = await coordinator.closeScene(
        runId: runId,
        outcome: '两人同意交换情报。',
        publicNarrative: '码头会面平静结束。',
      );

      final history = await database.loadBranchHistory(project.currentBranchId);
      final closePayload = decodeJsonMap(history.last.truePayloadJson);
      final run = simulationRunFromRecord(
        (await database.findSimulationRun(runId))!,
      );
      final personBKnowledge = await database.loadKnowledge(
        projectId: projectId,
        observerId: 'person-b',
      );

      expect(history.map((event) => event.eventType), [
        'speak',
        'scene.closed',
      ]);
      expect(history.last.id, closeEventId);
      expect(closePayload['macroTimeAdvanced'], isFalse);
      expect(closePayload['steps'], 1);
      expect(closePayload['worldTime'], {'step': 0, 'unit': '回合'});
      expect(run.anchorTimeStep, 0);
      expect(
        database
            .worldClockFromProject((await database.findProject(projectId))!)
            .step,
        0,
      );
      expect(run.status, SimulationRunStatus.completed);
      expect(
        personBKnowledge.map((fact) => fact.content),
        contains('两人同意交换情报。'),
      );
      expect(
        personBKnowledge.map((fact) => fact.content).join('\n'),
        contains('裁定结果：被主持驳回'),
      );
    },
  );

  test('human rule decisions are closed before a strategic commit', () async {
    await database.saveRule(
      RuleDefinition(
        id: 'human-cost',
        projectId: projectId,
        name: '人工确认成本',
        trigger: RuleTrigger.actionSubmitted,
        resolver: RuleResolver.human,
        conditions: const [],
        effects: const [
          RuleEffect(
            operator: RuleEffectOperator.decrement,
            fieldPath: 'treasury',
            value: 10,
          ),
        ],
      ),
    );
    final runId = await coordinator.createStrategicTurn(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '人工裁定回合',
      participantIds: const ['nation'],
      timeUnit: '月',
    );
    await SimulationService(database).submitAction(
      projectId: projectId,
      branchId: project.currentBranchId,
      simulationRunId: runId,
      actorId: 'nation',
      actionType: 'spend',
      intent: '申请一笔特别预算',
    );

    final preview = await coordinator.previewStrategicTurn(
      runId: runId,
      randomSeed: 20,
    );
    expect(preview.ruleAdjudications, hasLength(1));
    await expectLater(
      coordinator.commitStrategicTurn(runId: runId, randomSeed: 20),
      throwsStateError,
    );

    final request = preview.ruleAdjudications.single;
    final result = await coordinator.commitStrategicTurn(
      runId: runId,
      adjudication: StrategicTurnAdjudication(
        ruleDecisions: {request.id: true},
      ),
      randomSeed: preview.randomSeed,
    );
    final savedNation = entityFromRecord(
      (await database.findEntity('nation'))!,
    );
    final history = await database.loadBranchHistory(project.currentBranchId);
    final payload = decodeJsonMap(history.single.truePayloadJson);
    final actions = payload['actions']! as List<Object?>;
    final action = actions.single as Map<Object?, Object?>;
    final evaluations = action['ruleEvaluations']! as List<Object?>;
    final evaluation = evaluations.single as Map<Object?, Object?>;

    expect(result.pendingAdjudicationRuleIds, isEmpty);
    expect(result.adjudicatedRuleIds, ['human-cost']);
    expect(savedNation.values['treasury'], 90);
    expect(evaluation['adjudicationDecision'], 'apply');
    expect(evaluation['applied'], isTrue);
  });

  test(
    'invalid strategic commands can be rejected and close the turn',
    () async {
      final runId = await coordinator.createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '资源预检',
        participantIds: const ['nation'],
        timeUnit: '月',
      );
      await SimulationService(database).submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
        actorId: 'nation',
        actionType: 'overspend',
        intent: '花费超额预算',
        requestedResources: const {'treasury': 200},
      );
      final preview = await coordinator.previewStrategicTurn(runId: runId);
      final action = preview.actions.single;

      expect(preview.validationIssues, contains(action.id));
      await expectLater(
        coordinator.commitStrategicTurn(
          runId: runId,
          randomSeed: preview.randomSeed,
        ),
        throwsStateError,
      );
      final result = await coordinator.commitStrategicTurn(
        runId: runId,
        adjudication: StrategicTurnAdjudication(
          actionDecisions: {action.id: false},
        ),
        randomSeed: preview.randomSeed,
      );
      final history = await database.loadBranchHistory(project.currentBranchId);
      final payload = decodeJsonMap(history.single.truePayloadJson);
      final actions = payload['actions']! as List<Object?>;

      expect(result.committedActionCount, 0);
      expect(result.rejectedActionCount, 1);
      expect((actions.single as Map<Object?, Object?>)['status'], 'rejected');
      expect(
        simulationRunFromRecord(
          (await database.findSimulationRun(runId))!,
        ).status,
        SimulationRunStatus.completed,
      );
    },
  );
}
