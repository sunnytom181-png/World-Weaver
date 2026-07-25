import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/context_builder.dart';
import 'package:world_weaver/src/simulation/long_term_memory_service.dart';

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
      expect(snapshot['snapshotVersion'], 3);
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
}
