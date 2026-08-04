import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/immersive_host_controller.dart';

void main() {
  test('entity-bound perspective is audited, replayed, and remapped', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '沉浸分支世界');
    final project = (await database.findProject(projectId))!;
    await database.saveEntityType(
      EntityTypeDefinition(
        id: 'person-type',
        projectId: projectId,
        name: '人物',
        icon: 'person',
        fields: const [],
      ),
    );
    for (final entity in [
      WorldEntity(
        id: 'actor-a',
        projectId: projectId,
        typeId: 'person-type',
        name: '甲',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.human),
      ),
      WorldEntity(
        id: 'actor-b',
        projectId: projectId,
        typeId: 'person-type',
        name: '乙',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.human),
      ),
    ]) {
      await database.commitEntityChange(entity, eventType: 'entity.created');
    }
    final baseHistory = await database.loadBranchHistory(
      project.currentBranchId,
    );
    final forkPoint = baseHistory.last;

    await database.commitPerspectiveChange(
      projectId: projectId,
      perspective: PerspectiveMode.immersive,
      immersiveEntityId: 'actor-a',
    );
    expect(_perspective(database, projectId), completes);
    expect(await _perspective(database, projectId), (
      mode: PerspectiveMode.immersive,
      entityId: 'actor-a',
    ));

    final childBranchId = await database.forkBranch(
      projectId: projectId,
      fromBranchId: project.currentBranchId,
      atEvent: forkPoint,
      name: '乙视角',
    );
    expect(await _perspective(database, projectId), (
      mode: PerspectiveMode.creator,
      entityId: null,
    ));
    await database.commitPerspectiveChange(
      projectId: projectId,
      perspective: PerspectiveMode.immersive,
      immersiveEntityId: 'actor-b',
    );

    await database.switchBranch(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    expect(await _perspective(database, projectId), (
      mode: PerspectiveMode.immersive,
      entityId: 'actor-a',
    ));
    await database.switchBranch(projectId: projectId, branchId: childBranchId);
    expect(await _perspective(database, projectId), (
      mode: PerspectiveMode.immersive,
      entityId: 'actor-b',
    ));
    final childHistory = await database.loadBranchHistory(childBranchId);
    final perspectiveEvent = childHistory.last;
    expect(perspectiveEvent.eventType, 'control.perspective.changed');
    final payload = decodeJsonMap(perspectiveEvent.truePayloadJson);
    expect(
      (payload['settingsDiff'] as Map<Object?, Object?>).keys,
      containsAll(['perspective', 'immersiveEntityId']),
    );

    final snapshot = await database.exportProjectSnapshot(projectId);
    final importedProjectId = await database.importProjectSnapshot(snapshot);
    final importedEntities = await database.loadEntities(importedProjectId);
    final importedB = importedEntities.singleWhere((item) => item.name == '乙');
    expect(await _perspective(database, importedProjectId), (
      mode: PerspectiveMode.immersive,
      entityId: importedB.id,
    ));

    await database.commitPerspectiveChange(
      projectId: importedProjectId,
      perspective: PerspectiveMode.creator,
    );
    expect(await _perspective(database, importedProjectId), (
      mode: PerspectiveMode.creator,
      entityId: null,
    ));
  });

  test('immersive perspective rejects a missing or foreign entity', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final firstProjectId = await database.createProject(name: '第一世界');
    final secondProjectId = await database.createProject(name: '第二世界');
    await database.saveEntity(
      WorldEntity(
        id: 'foreign-actor',
        projectId: secondProjectId,
        typeId: 'person',
        name: '外部实体',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.human),
      ),
    );

    await expectLater(
      database.commitPerspectiveChange(
        projectId: firstProjectId,
        perspective: PerspectiveMode.immersive,
      ),
      throwsArgumentError,
    );
    await expectLater(
      database.commitPerspectiveChange(
        projectId: firstProjectId,
        perspective: PerspectiveMode.immersive,
        immersiveEntityId: 'foreign-actor',
      ),
      throwsStateError,
    );
  });

  test(
    'takeover stores the selected AI host and restores human authority',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '自动主持世界');
      await database.saveEntity(
        WorldEntity(
          id: 'country',
          projectId: projectId,
          typeId: 'government',
          name: '测试国',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );

      await database.commitPerspectiveChange(
        projectId: projectId,
        perspective: PerspectiveMode.immersive,
        immersiveEntityId: 'country',
        immersiveHost: const ImmersiveHostConfig(
          enabled: true,
          providerProfileId: 'host-profile',
          actionsPerSeat: 3,
        ).toJson(),
      );

      var project = (await database.findProject(projectId))!;
      var settings = decodeJsonMap(project.settingsJson);
      final host = ImmersiveHostConfig.fromSettings(settings);
      final authority = HostAuthority.fromJson(
        (settings['hostAuthority'] as Map<Object?, Object?>).map(
          (key, value) => MapEntry(key.toString(), value),
        ),
      );
      expect(host.enabled, isTrue);
      expect(host.providerProfileId, 'host-profile');
      expect(host.actionsPerSeat, 3);
      expect(
        HostAuthorityKind.values.map(authority.controllerFor),
        everyElement(AuthorityController.ai),
      );

      await database.commitPerspectiveChange(
        projectId: projectId,
        perspective: PerspectiveMode.creator,
      );
      project = (await database.findProject(projectId))!;
      settings = decodeJsonMap(project.settingsJson);
      expect(ImmersiveHostConfig.fromSettings(settings).enabled, isFalse);
      final restoredAuthority = HostAuthority.fromJson(
        (settings['hostAuthority'] as Map<Object?, Object?>).map(
          (key, value) => MapEntry(key.toString(), value),
        ),
      );
      expect(
        HostAuthorityKind.values.map(restoredAuthority.controllerFor),
        everyElement(AuthorityController.human),
      );
    },
  );
}

Future<({PerspectiveMode mode, String? entityId})> _perspective(
  AppDatabase database,
  String projectId,
) async {
  final project = (await database.findProject(projectId))!;
  final settings = decodeJsonMap(project.settingsJson);
  return (
    mode: enumByName(
      PerspectiveMode.values,
      settings['perspective'],
      PerspectiveMode.creator,
    ),
    entityId: settings['immersiveEntityId'] as String?,
  );
}
