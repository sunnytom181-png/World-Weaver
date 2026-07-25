import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('creates a world with a main branch and canon document', () async {
    final projectId = await database.createProject(name: '测试世界');
    final project = await database.findProject(projectId);
    final documents = await database.watchCanonDocuments(projectId).first;

    expect(project?.name, '测试世界');
    expect(project?.currentBranchId, isNotEmpty);
    expect(documents.single.title, '世界概览');
  });

  test('appends immutable events and forks without changing parent', () async {
    final projectId = await database.createProject(name: '分支世界');
    final project = (await database.findProject(projectId))!;
    final first = SimulationEvent(
      id: 'event-1',
      projectId: projectId,
      branchId: project.currentBranchId,
      sequence: 0,
      type: 'policy',
      truePayload: const {'result': 'passed'},
      publicNarrative: '议案通过。',
      perceptionDeltas: const {},
      createdAt: DateTime.utc(2026),
    );
    await database.appendEvent(first);
    final parentEvents = await database
        .watchBranchEvents(project.currentBranchId)
        .first;
    final forkId = await database.forkBranch(
      projectId: projectId,
      fromBranchId: project.currentBranchId,
      atEvent: parentEvents.single,
      name: '另一种历史',
    );

    final inherited = await database.loadBranchHistory(forkId);
    final unchangedParent = await database.loadBranchHistory(
      project.currentBranchId,
    );

    expect(inherited.map((event) => event.id), ['event-1']);
    expect(unchangedParent.map((event) => event.id), ['event-1']);
  });

  test('fork history stays continuous and supports nested branches', () async {
    final projectId = await database.createProject(name: '连续分支');
    final project = (await database.findProject(projectId))!;

    Future<WorldEventRecord> append(String branchId, String id) async {
      await database.appendEvent(
        SimulationEvent(
          id: id,
          projectId: projectId,
          branchId: branchId,
          sequence: 0,
          type: 'test',
          truePayload: {'id': id},
          publicNarrative: id,
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026),
        ),
      );
      return (await database.loadBranchHistory(branchId)).last;
    }

    final mainEvent1 = await append(project.currentBranchId, 'main-1');
    await append(project.currentBranchId, 'main-2');
    final branchA = await database.forkBranch(
      projectId: projectId,
      fromBranchId: project.currentBranchId,
      atEvent: mainEvent1,
      name: '分支 A',
    );
    final branchAEvent = await append(branchA, 'a-2');
    final branchB = await database.forkBranch(
      projectId: projectId,
      fromBranchId: branchA,
      atEvent: branchAEvent,
      name: '分支 B',
    );
    await append(branchB, 'b-3');

    final branchAHistory = await database.loadBranchHistory(branchA);
    final branchBHistory = await database.loadBranchHistory(branchB);
    final mainHistory = await database.loadBranchHistory(
      project.currentBranchId,
    );

    expect(branchAHistory.map((event) => (event.id, event.sequence)), [
      ('main-1', 1),
      ('a-2', 2),
    ]);
    expect(branchBHistory.map((event) => (event.id, event.sequence)), [
      ('main-1', 1),
      ('a-2', 2),
      ('b-3', 3),
    ]);
    expect(mainHistory.map((event) => event.id), ['main-1', 'main-2']);
  });

  test('switchBranch only accepts branches from the same project', () async {
    final firstId = await database.createProject(name: '世界一');
    final secondId = await database.createProject(name: '世界二');
    final first = (await database.findProject(firstId))!;
    final second = (await database.findProject(secondId))!;

    await database.switchBranch(
      projectId: firstId,
      branchId: first.currentBranchId,
    );
    expect(
      () => database.switchBranch(
        projectId: firstId,
        branchId: second.currentBranchId,
      ),
      throwsStateError,
    );
  });
}
