import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/data/project_snapshot_migrations.dart';

void main() {
  test(
    'every supported snapshot version migrates through the registry',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '快照迁移源');
      final current = await database.exportProjectSnapshot(projectId);

      for (final version in [1, 2, 3, 4, 5, 6, 7]) {
        final legacy = Map<String, Object?>.from(current)
          ..['snapshotVersion'] = version;
        if (version < 7) {
          legacy.remove('manuscripts');
          legacy.remove('manuscriptSections');
        }
        if (version < 8) {
          legacy.remove('projectPresentation');
          legacy.remove('visualAssetBindings');
        }
        if (version < 6) {
          legacy.remove('worldMaps');
          legacy.remove('mapLayers');
          legacy.remove('mapFeatures');
        }
        if (version < 4) legacy.remove('attachments');
        if (version < 3) legacy.remove('memorySummaries');
        if (version < 2) legacy.remove('simulationRuns');

        final migrated = ProjectSnapshotMigrations.migrate(legacy);
        expect(
          migrated['snapshotVersion'],
          ProjectSnapshotMigrations.currentVersion,
        );
        expect(migrated['simulationRuns'], isA<List<Object?>>());
        expect(migrated['memorySummaries'], isA<List<Object?>>());
        expect(migrated['attachments'], isA<List<Object?>>());
        expect(migrated['worldMaps'], isA<List<Object?>>());
        expect(migrated['manuscripts'], isA<List<Object?>>());
        expect(migrated['projectPresentation'], isA<Map<String, Object?>>());
        expect(migrated['visualAssetBindings'], isA<List<Object?>>());
        expect(await database.importProjectSnapshot(legacy), isNotEmpty);
      }
      expect(await database.watchProjects().first, hasLength(8));
    },
  );

  test('future and malformed snapshot versions are rejected', () {
    expect(
      () => ProjectSnapshotMigrations.migrate({
        'snapshotVersion': ProjectSnapshotMigrations.currentVersion + 1,
      }),
      throwsFormatException,
    );
    expect(
      () => ProjectSnapshotMigrations.migrate(const {}),
      throwsFormatException,
    );
  });
}
