import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    '500 entities, 10,000 events, and 20 branches remain operable',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final timings = <String, int>{};

      final projectId = await database.createProject(name: '大型世界性能基线');
      final project = (await database.findProject(projectId))!;
      final mainBranchId = project.currentBranchId;
      await database.saveEntityType(
        EntityTypeDefinition(
          id: 'benchmark-type',
          projectId: projectId,
          name: '基准实体',
          icon: 'category',
          fields: const [],
        ),
      );

      await _measure(timings, 'seed500EntitiesMs', () async {
        await database.transaction(() async {
          for (var index = 0; index < 500; index++) {
            await database.saveEntity(
              WorldEntity(
                id: 'entity-$index',
                projectId: projectId,
                typeId: 'benchmark-type',
                name: index == 417 ? '赤潮观测站' : '基准实体 $index',
                summary: '用于大型世界容量验证的实体记录 $index',
                values: {'index': index, 'resource': index * 3},
                tags: {'benchmark', 'group-${index % 20}'},
                seat: const AgentSeat(mode: ControllerMode.human),
              ),
            );
          }
        });
      });

      final startedAt = DateTime.utc(2026);
      final events = List.generate(
        10000,
        (index) => SimulationEvent(
          id: 'event-$index',
          projectId: projectId,
          branchId: mainBranchId,
          sequence: 0,
          type: 'benchmark.tick',
          truePayload: {'index': index, 'cycle': index ~/ 100},
          publicNarrative: index == 8765 ? '银湾议会通过远航决议' : '大型世界基准事件 $index',
          perceptionDeltas: const {},
          createdAt: startedAt.add(Duration(seconds: index)),
        ),
      );
      await _measure(
        timings,
        'append10000EventsMs',
        () => database.appendEvents(events),
      );

      late List<WorldEventRecord> history;
      await _measure(timings, 'openHistoryMs', () async {
        history = await database.loadBranchHistory(mainBranchId);
      });
      expect(history, hasLength(10000));

      await _measure(timings, 'searchMs', () async {
        final entityResults = await database.searchWorld(
          projectId: projectId,
          branchId: mainBranchId,
          query: '赤潮观测站',
        );
        final eventResults = await database.searchWorld(
          projectId: projectId,
          branchId: mainBranchId,
          query: '银湾议会 远航决议',
        );
        expect(
          entityResults.any(
            (result) =>
                result.kind == 'entity' && result.recordId == 'entity-417',
          ),
          isTrue,
        );
        expect(
          eventResults.any(
            (result) =>
                result.kind == 'event' && result.recordId == 'event-8765',
          ),
          isTrue,
        );
      });

      final branchIds = <String>[];
      await _measure(timings, 'createAndSwitch20BranchesMs', () async {
        for (var index = 0; index < 20; index++) {
          final branchId = await database.forkBranch(
            projectId: projectId,
            fromBranchId: mainBranchId,
            atEvent: history[500 + index * 450],
            name: '容量分支 ${index + 1}',
          );
          branchIds.add(branchId);
          await database.switchBranch(
            projectId: projectId,
            branchId: mainBranchId,
          );
        }
      });
      expect(branchIds, hasLength(20));

      await _measure(timings, 'continueSimulationMs', () async {
        final targetBranchId = branchIds.last;
        await database.switchBranch(
          projectId: projectId,
          branchId: targetBranchId,
        );
        await database.appendEvent(
          SimulationEvent(
            id: 'continued-event',
            projectId: projectId,
            branchId: targetBranchId,
            sequence: 0,
            type: 'benchmark.continued',
            truePayload: const {'continued': true},
            publicNarrative: '分支继续推演',
            perceptionDeltas: const {},
            createdAt: DateTime.utc(2026, 1, 2),
          ),
        );
      });

      final checkpoints = await database.loadCheckpoints(projectId);
      final branches = await (database.select(
        database.branchRecords,
      )..where((row) => row.projectId.equals(projectId))).get();
      expect(checkpoints.length, greaterThanOrEqualTo(40));
      expect(branches, hasLength(21));
      expect(timings['seed500EntitiesMs']!, lessThan(30000));
      expect(timings['append10000EventsMs']!, lessThan(120000));
      expect(timings['openHistoryMs']!, lessThan(10000));
      expect(timings['searchMs']!, lessThan(5000));
      expect(timings['createAndSwitch20BranchesMs']!, lessThan(120000));
      expect(timings['continueSimulationMs']!, lessThan(10000));

      // Keep this line machine-readable so later runs can compare baselines.
      // ignore: avoid_print
      print(
        'WORLD_WEAVER_BENCHMARK ${jsonEncode({'entities': 500, 'events': 10000, 'branches': branches.length, 'checkpoints': checkpoints.length, ...timings})}',
      );
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}

Future<void> _measure(
  Map<String, int> timings,
  String name,
  Future<void> Function() action,
) async {
  final stopwatch = Stopwatch()..start();
  await action();
  stopwatch.stop();
  timings[name] = stopwatch.elapsedMilliseconds;
}
