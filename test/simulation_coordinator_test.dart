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
      values: {},
      tags: {},
      seat: AgentSeat(mode: ControllerMode.human),
    ),
    WorldEntity(
      id: 'person-b',
      projectId: 'placeholder',
      typeId: 'type',
      name: '人物乙',
      summary: '',
      values: {},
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
      expect(
        () => service.approveAction(pending.first, publicNarrative: '不应单独提交'),
        throwsStateError,
      );

      final result = await coordinator.commitStrategicTurn(
        runId: runId,
        publicNarratives: {pending.first.id: '国家宣布采取经济措施。'},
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
      expect(result.conflicts.single['reciprocal'], isTrue);
      expect(result.changedEntityIds, containsAll(['nation', 'organization']));
      expect(history.single.eventType, 'strategic.turn.committed');
      expect(history.single.publicNarrative, '国家宣布采取经济措施。');
      expect((payload['actions'] as List<Object?>), hasLength(2));
      expect((payload['conflicts'] as List<Object?>), hasLength(1));
      expect(savedNation.values['treasury'], 95);
      expect(savedOrganization.values['treasury'], 45);
      expect(run.status, SimulationRunStatus.completed);
      expect(run.currentStep, 1);
      expect(
        await database.loadPendingActions(
          projectId: projectId,
          branchId: project.currentBranchId,
          simulationRunId: runId,
        ),
        isEmpty,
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
      final pending = (await database.loadPendingActions(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: runId,
      )).single;
      await service.approveAction(pending, publicNarrative: '');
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
      expect(run.status, SimulationRunStatus.completed);
      expect(personBKnowledge.single.content, '两人同意交换情报。');
    },
  );
}
