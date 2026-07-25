import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'FTS5 searches materialized content and respects branch event history',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '搜索世界');
      final project = (await database.findProject(projectId))!;
      await database.commitEntityType(
        EntityTypeDefinition(
          id: 'type',
          projectId: projectId,
          name: '星际舰队',
          icon: 'rocket',
          description: '远航组织',
          fields: const [],
        ),
      );
      await database.commitEntityChange(
        WorldEntity(
          id: 'entity',
          projectId: projectId,
          typeId: 'type',
          name: '曙光号',
          summary: '探索柯伊伯带的远航舰',
          values: const {'captain': '林岚'},
          tags: const {'飞船', '探索'},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
        eventType: 'entity.created',
      );
      await database.commitRule(
        RuleDefinition(
          id: 'rule',
          projectId: projectId,
          name: '燃料守恒',
          trigger: RuleTrigger.actionSubmitted,
          resolver: RuleResolver.deterministic,
          conditions: const [],
          effects: const [],
        ),
      );
      await database.appendEvent(
        SimulationEvent(
          id: 'main-event',
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'exploration',
          truePayload: const {'result': '发现冰晶遗迹'},
          publicNarrative: '曙光号发现冰晶遗迹。',
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026),
        ),
      );

      final entityResults = await database.searchWorld(
        projectId: projectId,
        branchId: project.currentBranchId,
        query: '柯伊伯 探索',
      );
      expect(
        entityResults.map((result) => result.recordId),
        contains('entity'),
      );
      final ruleResults = await database.searchWorld(
        projectId: projectId,
        query: '燃料守恒',
      );
      expect(
        ruleResults.where((result) => result.kind == 'rule').single.recordId,
        'rule',
      );

      final history = await database.loadBranchHistory(project.currentBranchId);
      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: history.last,
        name: '秘密子分支',
      );
      await database.appendEvent(
        SimulationEvent(
          id: 'child-secret-event',
          projectId: projectId,
          branchId: childBranchId,
          sequence: 0,
          type: 'secret',
          truePayload: const {'result': '发现暗物质港口'},
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026, 1, 2),
        ),
      );

      expect(
        await database.searchWorld(
          projectId: projectId,
          branchId: project.currentBranchId,
          query: '暗物质港口',
        ),
        isEmpty,
      );
      expect(
        (await database.searchWorld(
          projectId: projectId,
          branchId: childBranchId,
          query: '暗物质港口',
        )).single.recordId,
        'child-secret-event',
      );
      await expectLater(
        database.searchWorld(projectId: projectId, query: '" OR *'),
        completes,
      );
    },
  );

  test('schema v2 upgrade rebuilds the FTS5 index', () async {
    final directory = await Directory.systemTemp.createTemp(
      'world-weaver-migration-',
    );
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
    final databaseFile = File(p.join(directory.path, 'world-weaver.sqlite'));
    final source = AppDatabase(NativeDatabase(databaseFile));
    final projectId = await source.createProject(name: '迁移搜索世界');
    await source.saveEntityType(
      EntityTypeDefinition(
        id: 'migration-type',
        projectId: projectId,
        name: '地点',
        icon: 'place',
        fields: const [],
      ),
    );
    await source.saveEntity(
      WorldEntity(
        id: 'migration-entity',
        projectId: projectId,
        typeId: 'migration-type',
        name: '云海档案馆',
        summary: '升级后应可检索',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.human),
      ),
    );
    await source.customStatement('DROP TABLE world_search');
    await source.customStatement('DROP TABLE checkpoint_records');
    await source.customStatement('DROP TABLE model_usage_records');
    await source.customStatement('DROP TABLE auto_run_records');
    await source.customStatement('DROP TABLE model_price_records');
    await source.customStatement('DROP TABLE memory_summary_records');
    await source.customStatement(
      'ALTER TABLE simulation_run_records DROP COLUMN anchor_time_step',
    );
    await source.customStatement('PRAGMA user_version = 2');
    await source.close();

    final migrated = AppDatabase(NativeDatabase(databaseFile));
    addTearDown(migrated.close);
    final results = await migrated.searchWorld(
      projectId: projectId,
      query: '云海档案馆',
    );

    expect(
      results.any(
        (result) =>
            result.kind == 'entity' && result.recordId == 'migration-entity',
      ),
      isTrue,
    );
  });
}
