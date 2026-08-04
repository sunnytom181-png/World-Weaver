import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  late AppDatabase database;
  late String projectId;
  late ProjectRecord project;
  late WorldEntity actor;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    projectId = await database.createProject(name: '规则世界');
    project = (await database.findProject(projectId))!;
    actor = WorldEntity(
      id: 'actor-1',
      projectId: projectId,
      typeId: 'nation',
      name: '北境共和国',
      summary: '',
      values: const {'treasury': 100, 'stability': 60},
      tags: const {'republic'},
      seat: const AgentSeat(mode: ControllerMode.human),
    );
    await database.saveEntity(actor);
  });

  tearDown(() => database.close());

  test(
    'approving an action applies rules and records an auditable diff',
    () async {
      await database.saveRule(
        RuleDefinition(
          id: 'budget-rule',
          projectId: projectId,
          name: '行动预算',
          trigger: RuleTrigger.actionSubmitted,
          resolver: RuleResolver.deterministic,
          conditions: const [
            RuleCondition(
              fieldPath: 'treasury',
              operator: RuleOperator.greaterThanOrEqual,
              expected: 20,
            ),
          ],
          effects: const [
            RuleEffect(
              operator: RuleEffectOperator.decrement,
              fieldPath: 'treasury',
              value: 20,
            ),
            RuleEffect(
              operator: RuleEffectOperator.createEvent,
              fieldPath: 'budget.spent',
              value: {'amount': 20},
            ),
          ],
        ),
      );
      final service = SimulationService(database);
      await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        actorId: actor.id,
        actionType: 'invest',
        intent: '修建一座港口',
        visibility: VisibilityLevel.public,
      );
      final pending =
          (await database.watchPendingActions(projectId).first).single;

      final result = await service.approveAction(
        pending,
        publicNarrative: '共和国宣布兴建新港口。',
        adjudicationNarrative: '预算充足，工程获批；财政储备因此减少二十。',
        randomSeed: 42,
      );

      final savedActor = entityFromRecord(
        (await database.findEntity(actor.id))!,
      );
      final history = await database.loadBranchHistory(project.currentBranchId);
      final mainPayload = decodeJsonMap(history.first.truePayloadJson);
      final knowledge = await database.loadKnowledge(
        projectId: projectId,
        observerId: actor.id,
      );

      expect(result.entityChanged, isTrue);
      expect(result.appliedRuleIds, ['budget-rule']);
      expect(result.eventIds, hasLength(2));
      expect(savedActor.values['treasury'], 80);
      expect(history.map((event) => event.sequence), [1, 2]);
      expect(history.map((event) => event.eventType), [
        'invest',
        'budget.spent',
      ]);
      expect(mainPayload['stateDiff'], isA<Map<Object?, Object?>>());
      expect(mainPayload['ruleEvaluations'], isA<List<Object?>>());
      expect(mainPayload['adjudicationNarrative'], '预算充足，工程获批；财政储备因此减少二十。');
      expect(await database.watchPendingActions(projectId).first, isEmpty);
      expect(knowledge.single.content, contains('【本方行动结算】'));
      expect(knowledge.single.content, contains('本方原行动：修建一座港口'));
      expect(knowledge.single.content, contains('主持判词：预算充足，工程获批；财政储备因此减少二十。'));
      expect(knowledge.single.content, contains('情报边界'));
      expect(
        await database.loadKnowledge(
          projectId: projectId,
          observerId: 'another-country',
        ),
        isEmpty,
      );
      expect(knowledge.single.sourceEventId, history.first.id);
    },
  );

  test(
    'commitAction rolls back all materialized changes on event failure',
    () async {
      final service = SimulationService(database);
      final actionId = await service.submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        actorId: actor.id,
        actionType: 'duplicate',
        intent: '触发一次失败事务',
      );
      final changed = actor.copyWith(values: const {'treasury': 0});
      final duplicateEvent = SimulationEvent(
        id: 'same-event-id',
        projectId: projectId,
        branchId: project.currentBranchId,
        sequence: 0,
        type: 'test',
        actorId: actor.id,
        sourceActionId: actionId,
        truePayload: const {},
        publicNarrative: '',
        perceptionDeltas: const {},
        createdAt: DateTime.utc(2026),
      );

      await expectLater(
        database.commitAction(
          actionId: actionId,
          events: [duplicateEvent, duplicateEvent],
          materializedEntity: changed,
        ),
        throwsA(anything),
      );

      final savedActor = entityFromRecord(
        (await database.findEntity(actor.id))!,
      );
      final history = await database.loadBranchHistory(project.currentBranchId);
      final pending = await database.watchPendingActions(projectId).first;

      expect(savedActor.values['treasury'], 100);
      expect(history, isEmpty);
      expect(pending.single.id, actionId);
    },
  );

  test(
    'forking and switching branches rebuilds materialized entity state',
    () async {
      await database.saveRule(
        RuleDefinition(
          id: 'spend-rule',
          projectId: projectId,
          name: '每次行动消耗',
          trigger: RuleTrigger.actionSubmitted,
          resolver: RuleResolver.deterministic,
          conditions: const [],
          effects: const [
            RuleEffect(
              operator: RuleEffectOperator.decrement,
              fieldPath: 'treasury',
              value: 20,
            ),
          ],
        ),
      );
      final service = SimulationService(database);

      Future<void> commit(String intent) async {
        await service.submitAction(
          projectId: projectId,
          branchId: project.currentBranchId,
          actorId: actor.id,
          actionType: 'spend',
          intent: intent,
        );
        final pending =
            (await database.watchPendingActions(projectId).first).single;
        await service.approveAction(
          pending,
          publicNarrative: '',
          randomSeed: 7,
        );
      }

      await commit('第一次行动');
      await commit('第二次行动');
      final mainHistory = await database.loadBranchHistory(
        project.currentBranchId,
      );
      expect(
        entityFromRecord(
          (await database.findEntity(actor.id))!,
        ).values['treasury'],
        60,
      );

      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: mainHistory.first,
        name: '只发生第一次行动',
      );
      expect(
        entityFromRecord(
          (await database.findEntity(actor.id))!,
        ).values['treasury'],
        80,
      );

      await database.switchBranch(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      expect(
        entityFromRecord(
          (await database.findEntity(actor.id))!,
        ).values['treasury'],
        60,
      );

      await database.switchBranch(
        projectId: projectId,
        branchId: childBranchId,
      );
      expect(
        entityFromRecord(
          (await database.findEntity(actor.id))!,
        ).values['treasury'],
        80,
      );
    },
  );

  test(
    'relation rule effects commit atomically and replay across branches',
    () async {
      await database.saveEntity(
        WorldEntity(
          id: 'actor-2',
          projectId: projectId,
          typeId: 'nation',
          name: '南境联邦',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );
      await database.saveRelation(
        RelationEdge(
          id: 'alliance',
          projectId: projectId,
          sourceId: actor.id,
          targetId: 'actor-2',
          type: '盟友',
          values: const {'trust': 40},
        ),
      );
      await database.saveRule(
        RuleDefinition(
          id: 'trust-rule',
          projectId: projectId,
          name: '合作增进信任',
          trigger: RuleTrigger.actionSubmitted,
          resolver: RuleResolver.deterministic,
          conditions: const [
            RuleCondition(
              relationId: 'alliance',
              fieldPath: 'trust',
              operator: RuleOperator.greaterThanOrEqual,
              expected: 40,
            ),
          ],
          effects: const [
            RuleEffect(
              relationId: 'alliance',
              operator: RuleEffectOperator.increment,
              fieldPath: 'trust',
              formula: 'relation.trust * 0.25',
            ),
          ],
        ),
      );
      final service = SimulationService(database);

      Future<ActionCommitResult> commit(String intent) async {
        await service.submitAction(
          projectId: projectId,
          branchId: project.currentBranchId,
          actorId: actor.id,
          actionType: 'cooperate',
          intent: intent,
        );
        final pending =
            (await database.watchPendingActions(projectId).first).single;
        return service.approveAction(
          pending,
          publicNarrative: '',
          randomSeed: 3,
        );
      }

      final firstResult = await commit('第一次合作');
      await commit('第二次合作');
      final mainHistory = await database.loadBranchHistory(
        project.currentBranchId,
      );
      final mainRelation = relationFromRecord(
        (await database.loadRelations(projectId)).single,
      );

      expect(firstResult.relationChanged, isTrue);
      expect(mainRelation.values['trust'], 62.5);
      expect(
        decodeJsonMap(mainHistory.first.truePayloadJson)['relationDiff'],
        isA<Map<Object?, Object?>>(),
      );

      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: mainHistory.first,
        name: '一次合作',
      );
      expect(
        relationFromRecord(
          (await database.loadRelations(projectId)).single,
        ).values['trust'],
        50,
      );

      await database.switchBranch(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      expect(
        relationFromRecord(
          (await database.loadRelations(projectId)).single,
        ).values['trust'],
        62.5,
      );
      await database.switchBranch(
        projectId: projectId,
        branchId: childBranchId,
      );
      expect(
        relationFromRecord(
          (await database.loadRelations(projectId)).single,
        ).values['trust'],
        50,
      );
    },
  );
}
