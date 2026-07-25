import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'schema v3 upgrade creates budget, memory, and world-time fields',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'world-weaver-budget-migration-',
      );
      addTearDown(() async {
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      });
      final file = File(p.join(directory.path, 'world-weaver.sqlite'));
      final source = AppDatabase(NativeDatabase(file));
      await source.createProject(name: '预算迁移世界');
      await source.customStatement('DROP TABLE model_usage_records');
      await source.customStatement('DROP TABLE auto_run_records');
      await source.customStatement('DROP TABLE model_price_records');
      await source.customStatement('DROP TABLE memory_summary_records');
      await source.customStatement(
        'ALTER TABLE simulation_run_records DROP COLUMN anchor_time_step',
      );
      await source.customStatement('PRAGMA user_version = 3');
      await source.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      await migrated.saveModelPrice(
        providerProfileId: 'provider',
        model: 'model',
        inputUsdPerMillion: 1,
        outputUsdPerMillion: 2,
      );

      final prices = await migrated.loadModelPrices();
      expect(prices.single.model, 'model');
      expect(
        await migrated.loadMemorySummaries(
          projectId: (await migrated.watchProjects().first).single.id,
        ),
        isEmpty,
      );
    },
  );

  test('database reopen safely pauses an interrupted auto-run', () async {
    final directory = await Directory.systemTemp.createTemp(
      'world-weaver-budget-recovery-',
    );
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
    final file = File(p.join(directory.path, 'world-weaver.sqlite'));
    final source = AppDatabase(NativeDatabase(file));
    final projectId = await source.createProject(name: '恢复世界');
    final project = (await source.findProject(projectId))!;
    final runId = await source.createSimulationRun(
      projectId: projectId,
      branchId: project.currentBranchId,
      scale: SimulationScale.scene,
      title: '中断场景',
      participantIds: const [],
      stepLimit: 5,
    );
    final autoRunId = await source.createAutoRun(
      projectId: projectId,
      branchId: project.currentBranchId,
      simulationRunId: runId,
      scale: SimulationScale.scene,
      maxSteps: 2,
      maxTokens: 1000,
      maxCostMicrousd: null,
      maxConcurrent: 1,
    );
    await source.close();

    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final session = await reopened.findAutoRun(autoRunId);

    expect(session?.status, AutoRunStatus.paused.name);
    expect(session?.stopReason, AutoRunStopReason.appRestarted.name);
  });

  test('schema v5 upgrade creates attachment and migration metadata', () async {
    final directory = await Directory.systemTemp.createTemp(
      'world-weaver-attachment-migration-',
    );
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
    final file = File(p.join(directory.path, 'world-weaver.sqlite'));
    final source = AppDatabase(NativeDatabase(file));
    final projectId = await source.createProject(name: '附件迁移世界');
    await source.customStatement('DROP TABLE attachment_records');
    await source.customStatement('DROP TABLE archive_import_records');
    await source.customStatement('DROP TABLE schema_migration_records');
    await source.customStatement('PRAGMA user_version = 5');
    await source.close();

    final migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    await AttachmentService(migrated).add(
      projectId: projectId,
      fileName: 'migration.txt',
      mediaType: 'text/plain',
      bytes: const [1, 2, 3],
    );
    await migrated.recordArchiveImport(
      archiveId: 'migration-archive',
      projectId: projectId,
    );

    expect(await migrated.loadAttachments(projectId), hasLength(1));
    expect(
      await migrated.loadSchemaMigrationHistory(),
      AppDatabase.schemaMigrationNames,
    );
    expect(
      (await migrated.findArchiveImport('migration-archive'))?.projectId,
      projectId,
    );
  });
}
