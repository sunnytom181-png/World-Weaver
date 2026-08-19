import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/data/project_snapshot_migrations.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/context_builder.dart';
import 'package:world_weaver/src/simulation/long_term_memory_service.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  test(
    'stage summaries stay public, searchable, branch-aware, and portable',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '长期记忆世界');
      final project = (await database.findProject(projectId))!;
      for (var index = 1; index <= 3; index++) {
        await database.appendEvent(
          SimulationEvent(
            id: 'event-$index',
            projectId: projectId,
            branchId: project.currentBranchId,
            sequence: 0,
            type: 'stage.$index',
            truePayload: {'secret': index == 2 ? 'TOP_SECRET_PAYLOAD' : 'none'},
            publicNarrative: index == 2 ? '' : '公开进展 $index',
            perceptionDeltas: const {},
            createdAt: DateTime.utc(2026, 1, index),
          ),
        );
      }
      final service = LongTermMemoryService(database);
      final first = await service.refreshStageSummary(
        projectId: projectId,
        branchId: project.currentBranchId,
        minimumEventCount: 3,
      );

      expect(first, isNotNull);
      expect(first!.startSequence, 1);
      expect(first.endSequence, 3);
      expect(first.content, contains('公开进展 1'));
      expect(first.content, contains('stage.2'));
      expect(first.content, isNot(contains('TOP_SECRET_PAYLOAD')));
      expect(
        (await database.searchWorld(
          projectId: projectId,
          query: '公开进展',
        )).any((result) => result.kind == 'memorySummary'),
        isTrue,
      );
      expect(
        (await service.retrieve(
          projectId: projectId,
          branchId: project.currentBranchId,
          query: '公开进展',
        )).single.id,
        first.id,
      );

      final context = const ContextBuilder().build(
        actor: WorldEntity(
          id: 'observer',
          projectId: projectId,
          typeId: 'person',
          name: '观察者',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
        perspective: PerspectiveMode.immersive,
        canonExcerpts: const [],
        knowledge: const [],
        recentEvents: const [],
        visibleRelations: const [],
        longTermSummaries: [first],
      );
      expect(context.context, contains('# 长期阶段记忆'));
      expect(context.context, isNot(contains('TOP_SECRET_PAYLOAD')));

      final history = await database.loadBranchHistory(project.currentBranchId);
      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: history.last,
        name: '记忆子分支',
      );
      await database.appendEvent(
        SimulationEvent(
          id: 'child-event',
          projectId: projectId,
          branchId: childBranchId,
          sequence: 0,
          type: 'child.stage',
          truePayload: const {},
          publicNarrative: '子分支公开进展',
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026, 2),
        ),
      );
      await service.refreshStageSummary(
        projectId: projectId,
        branchId: childBranchId,
        includePartial: true,
      );
      expect(
        await database.loadMemorySummaries(
          projectId: projectId,
          branchId: childBranchId,
          kind: MemorySummaryKind.stage,
        ),
        hasLength(2),
      );

      await database.switchBranch(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      expect(
        await database.loadMemorySummaries(
          projectId: projectId,
          kind: MemorySummaryKind.stage,
        ),
        hasLength(1),
      );
      await database.switchBranch(
        projectId: projectId,
        branchId: childBranchId,
      );

      final snapshot = await database.exportProjectSnapshot(projectId);
      expect(
        snapshot['snapshotVersion'],
        ProjectSnapshotMigrations.currentVersion,
      );
      final importedId = await database.importProjectSnapshot(snapshot);
      expect(
        await database.loadMemorySummaries(
          projectId: importedId,
          kind: MemorySummaryKind.stage,
        ),
        hasLength(2),
      );
    },
  );

  test(
    'releasing a human seat creates a private secret-safe handoff',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '席位交接世界');
      final project = (await database.findProject(projectId))!;
      const actorId = 'handoff-actor';
      await database.saveEntityType(
        EntityTypeDefinition(
          id: 'person',
          projectId: projectId,
          name: '人物',
          icon: 'person',
          fields: const [],
        ),
      );
      final actor = WorldEntity(
        id: actorId,
        projectId: projectId,
        typeId: 'person',
        name: '守门人',
        summary: '负责城门',
        values: const {
          'influence': 7,
          'api_key': 'SUPER_SECRET_KEY',
          'password': 'UNSAFE_PASSWORD',
        },
        tags: const {'城防'},
        seat: const AgentSeat(mode: ControllerMode.human, goals: ['守住北门']),
      );
      await database.saveEntity(actor);
      await database.upsertKnowledge(
        KnowledgeFact(
          id: 'known-fact',
          projectId: projectId,
          observerId: actorId,
          factKey: 'north-gate',
          content: '北门守军已经换防',
          confidence: 0.9,
          visibility: VisibilityLevel.private,
          discoveredAt: DateTime.utc(2026, 3, 1),
        ),
      );
      await database.appendEvent(
        SimulationEvent(
          id: 'handoff-source-event',
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'creator.private.decision',
          truePayload: const {
            'secret': 'CREATOR_ONLY_PAYLOAD',
            'draft': 'UNCOMMITTED_DRAFT',
          },
          publicNarrative: '城门外出现了新的商队。',
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026, 3, 2),
        ),
      );

      await SimulationService(database).setSeatMode(
        record: (await database.findEntity(actorId))!,
        mode: ControllerMode.aiAssist,
      );

      final records = await database.loadMemorySummaries(
        projectId: projectId,
        branchId: project.currentBranchId,
        kind: MemorySummaryKind.handoff,
        observerId: actorId,
      );
      expect(records, hasLength(1));
      final handoff = memorySummaryFromRecord(records.single);
      expect(handoff.visibility, VisibilityLevel.private);
      expect(handoff.observerId, actorId);
      expect(handoff.content, contains('守住北门'));
      expect(handoff.content, contains('influence: 7'));
      expect(handoff.content, contains('北门守军已经换防'));
      expect(handoff.content, contains('城门外出现了新的商队'));
      expect(handoff.content, contains('已从交接简报中隐藏'));
      expect(handoff.content, isNot(contains('SUPER_SECRET_KEY')));
      expect(handoff.content, isNot(contains('UNSAFE_PASSWORD')));
      expect(handoff.content, isNot(contains('CREATOR_ONLY_PAYLOAD')));
      expect(handoff.content, isNot(contains('UNCOMMITTED_DRAFT')));
      expect(
        entityFromRecord((await database.findEntity(actorId))!).seat.mode,
        ControllerMode.aiAssist,
      );
      final context = const ContextBuilder().build(
        actor: actor,
        perspective: PerspectiveMode.immersive,
        canonExcerpts: const [],
        knowledge: const [],
        recentEvents: const [],
        visibleRelations: const [],
        longTermSummaries: [handoff],
      );
      expect(context.context, contains('# 席位交接简报'));
      expect(context.context, contains('北门守军已经换防'));

      await SimulationService(database).setSeatMode(
        record: (await database.findEntity(actorId))!,
        mode: ControllerMode.aiAuto,
      );
      expect(
        await database.loadMemorySummaries(
          projectId: projectId,
          kind: MemorySummaryKind.handoff,
          observerId: actorId,
        ),
        hasLength(1),
      );

      await SimulationService(database).setSeatMode(
        record: (await database.findEntity(actorId))!,
        mode: ControllerMode.human,
      );
      await SimulationService(database).setSeatMode(
        record: (await database.findEntity(actorId))!,
        mode: ControllerMode.aiAssist,
      );
      expect(
        entityFromRecord((await database.findEntity(actorId))!).seat.mode,
        ControllerMode.aiAuto,
      );
      expect(
        await database.loadMemorySummaries(
          projectId: projectId,
          kind: MemorySummaryKind.handoff,
          observerId: actorId,
        ),
        hasLength(3),
      );
    },
  );

  test(
    'seat release rolls back when its handoff cannot be committed',
    () async {
      final database = _FailingHandoffDatabase();
      addTearDown(database.close);
      final projectId = await database.createProject(name: '交接回滚世界');
      final project = (await database.findProject(projectId))!;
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
          name: '待交接角色',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );

      await expectLater(
        SimulationService(database).setSeatMode(
          record: (await database.findEntity('actor'))!,
          mode: ControllerMode.aiAssist,
        ),
        throwsStateError,
      );

      expect(
        entityFromRecord((await database.findEntity('actor'))!).seat.mode,
        ControllerMode.human,
      );
      expect(
        await database.loadBranchHistory(project.currentBranchId),
        isEmpty,
      );
      expect(await database.loadMemorySummaries(projectId: projectId), isEmpty);
    },
  );
}

class _FailingHandoffDatabase extends AppDatabase {
  _FailingHandoffDatabase() : super(NativeDatabase.memory());

  @override
  Future<int> commitMemorySummary(MemorySummary summary) {
    throw StateError('forced handoff failure');
  }
}
