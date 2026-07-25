import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'entity, seat, and host authority changes follow branch replay',
    () async {
      final projectId = await database.createProject(name: '事件化编辑');
      final project = (await database.findProject(projectId))!;
      const typeId = 'character-type';
      await database.saveEntityType(
        EntityTypeDefinition(
          id: typeId,
          projectId: projectId,
          name: '人物',
          icon: 'person',
          fields: const [],
        ),
      );

      final baseEntity = WorldEntity(
        id: 'entity-a',
        projectId: projectId,
        typeId: typeId,
        name: '基础人物',
        summary: '分叉前状态',
        values: const {'influence': 1},
        tags: const {'base'},
        seat: const AgentSeat(mode: ControllerMode.aiAssist),
      );
      await database.commitEntityChange(
        baseEntity,
        eventType: 'entity.created',
      );
      final createdEvent = (await database.loadBranchHistory(
        project.currentBranchId,
      )).single;

      await database.commitEntityChange(
        baseEntity.copyWith(
          name: '主线人物',
          summary: '主线编辑',
          values: const {'influence': 2},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
        eventType: 'entity.updated',
      );
      await database.commitHostAuthorityChange(
        projectId: projectId,
        authority: const HostAuthority(flow: AuthorityController.human),
        kind: HostAuthorityKind.flow,
      );

      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: createdEvent,
        name: '子分支',
      );
      expect(
        entityFromRecord((await database.findEntity(baseEntity.id))!).name,
        '基础人物',
      );
      expect(
        _authorityOf((await database.findProject(projectId))!).flow,
        AuthorityController.ai,
      );

      await database.commitEntityChange(
        baseEntity.copyWith(
          name: '子线人物',
          summary: '子线编辑',
          values: const {'influence': 3},
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'private-provider-profile',
            model: 'private-model',
            fallbackProviderProfileId: 'private-fallback-profile',
            fallbackEnabled: true,
          ),
        ),
        eventType: 'control.seat.configured',
      );
      await database.commitHostAuthorityChange(
        projectId: projectId,
        authority: const HostAuthority(narration: AuthorityController.human),
        kind: HostAuthorityKind.narration,
      );
      await database.commitEntityChange(
        WorldEntity(
          id: 'entity-b',
          projectId: projectId,
          typeId: typeId,
          name: '只存在于子线',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
        eventType: 'entity.created',
      );

      await database.switchBranch(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      final mainEntity = entityFromRecord(
        (await database.findEntity(baseEntity.id))!,
      );
      final mainAuthority = _authorityOf(
        (await database.findProject(projectId))!,
      );
      expect(mainEntity.name, '主线人物');
      expect(mainEntity.values['influence'], 2);
      expect(mainEntity.seat.mode, ControllerMode.human);
      expect(await database.findEntity('entity-b'), isNull);
      expect(mainAuthority.flow, AuthorityController.human);
      expect(mainAuthority.narration, AuthorityController.ai);

      await database.switchBranch(
        projectId: projectId,
        branchId: childBranchId,
      );
      final childEntity = entityFromRecord(
        (await database.findEntity(baseEntity.id))!,
      );
      final childAuthority = _authorityOf(
        (await database.findProject(projectId))!,
      );
      expect(childEntity.name, '子线人物');
      expect(childEntity.values['influence'], 3);
      expect(childEntity.seat.mode, ControllerMode.aiAuto);
      expect(await database.findEntity('entity-b'), isNotNull);
      expect(childAuthority.flow, AuthorityController.ai);
      expect(childAuthority.narration, AuthorityController.human);

      final mainTypes = (await database.loadBranchHistory(
        project.currentBranchId,
      )).map((event) => event.eventType);
      final childTypes = (await database.loadBranchHistory(
        childBranchId,
      )).map((event) => event.eventType);
      expect(mainTypes, [
        'entity.created',
        'entity.updated',
        'control.host_authority.changed',
      ]);
      expect(childTypes, [
        'entity.created',
        'control.seat.configured',
        'control.host_authority.changed',
        'entity.created',
      ]);

      await database.switchBranch(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      final snapshot = await database.exportProjectSnapshot(projectId);
      final exportedEvents = snapshot['events']! as List<Map<String, Object?>>;
      final seatEvent = exportedEvents.singleWhere(
        (event) => event['eventType'] == 'control.seat.configured',
      );
      final seatPayload = seatEvent['truePayload']! as Map<String, Object?>;
      final seatDiff =
          (seatPayload['stateDiff']! as Map<String, Object?>)[baseEntity.id]!
              as Map<String, Object?>;
      final after = seatDiff['after']! as Map<String, Object?>;
      final exportedSeat = after['seat']! as Map<String, Object?>;
      expect(exportedSeat['providerProfileId'], isNull);
      expect(exportedSeat['fallbackProviderProfileId'], isNull);
      expect(exportedSeat['fallbackEnabled'], isFalse);

      final importedProjectId = await database.importProjectSnapshot(snapshot);
      final importedBranches = await database
          .watchBranches(importedProjectId)
          .first;
      final importedMain = importedBranches.singleWhere(
        (branch) => branch.name == '主时间线',
      );
      final importedChild = importedBranches.singleWhere(
        (branch) => branch.name == '子分支',
      );
      await database.switchBranch(
        projectId: importedProjectId,
        branchId: importedChild.id,
      );
      final importedChildEntities = await database.loadEntities(
        importedProjectId,
      );
      expect(
        importedChildEntities.map((record) => record.name),
        containsAll(['子线人物', '只存在于子线']),
      );
      final remappedChildOnly = importedChildEntities.singleWhere(
        (record) => record.name == '只存在于子线',
      );
      expect(remappedChildOnly.id, isNot(baseEntity.id));
      expect(remappedChildOnly.id, isNot('entity-b'));
      expect(
        _authorityOf(
          (await database.findProject(importedProjectId))!,
        ).narration,
        AuthorityController.human,
      );

      await database.switchBranch(
        projectId: importedProjectId,
        branchId: importedMain.id,
      );
      final importedMainEntities = await database.loadEntities(
        importedProjectId,
      );
      expect(importedMainEntities.map((record) => record.name), ['主线人物']);
    },
  );
}

HostAuthority _authorityOf(ProjectRecord project) {
  final settings = decodeJsonMap(project.settingsJson);
  final rawAuthority = settings['hostAuthority'];
  return HostAuthority.fromJson(
    rawAuthority is Map<Object?, Object?>
        ? rawAuthority.map((key, value) => MapEntry(key.toString(), value))
        : const {},
  );
}
