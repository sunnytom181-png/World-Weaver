import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'checkpoint restores a base branch and replays child events after it',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '检查点世界');
      final project = (await database.findProject(projectId))!;
      await database.commitEntityType(
        EntityTypeDefinition(
          id: 'type',
          projectId: projectId,
          name: '人物',
          icon: 'person',
          fields: const [],
        ),
      );
      await database.commitEntityChange(
        WorldEntity(
          id: 'entity',
          projectId: projectId,
          typeId: 'type',
          name: '主线姓名',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
        eventType: 'entity.created',
      );
      final checkpointId = await database.createCheckpoint(
        projectId: projectId,
      );
      final checkpoints = await database.loadCheckpoints(projectId);
      expect(checkpoints.single.id, checkpointId);
      expect(checkpoints.single.sequence, 2);

      final history = await database.loadBranchHistory(project.currentBranchId);
      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: history.last,
        name: '检查点子分支',
      );
      final childEntity = entityFromRecord(
        (await database.findEntity('entity'))!,
      ).copyWith(name: '子线姓名');
      await database.commitEntityChange(
        childEntity,
        eventType: 'entity.updated',
      );

      await database.switchBranch(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      expect((await database.findEntity('entity'))?.name, '主线姓名');

      await database.switchBranch(
        projectId: projectId,
        branchId: childBranchId,
      );
      expect((await database.findEntity('entity'))?.name, '子线姓名');
    },
  );

  test('creates a read-only checkpoint every 250 formal events', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '周期检查点');
    final project = (await database.findProject(projectId))!;
    final events = List.generate(
      AppDatabase.checkpointInterval,
      (index) => SimulationEvent(
        id: 'event-$index',
        projectId: projectId,
        branchId: project.currentBranchId,
        sequence: 0,
        type: 'benchmark',
        truePayload: {'index': index},
        publicNarrative: '事件 $index',
        perceptionDeltas: const {},
        createdAt: DateTime.utc(2026).add(Duration(seconds: index)),
      ),
    );

    final sequences = await database.appendEvents(events);
    final checkpoints = await database.loadCheckpoints(projectId);

    expect(sequences.last, AppDatabase.checkpointInterval);
    expect(checkpoints.single.sequence, AppDatabase.checkpointInterval);
    expect(checkpoints.single.eventId, events.last.id);
    expect(checkpoints.single.snapshotData, isNotEmpty);
  });
}
