import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';
import 'package:world_weaver/src/simulation/actor_participation_policy.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';

void main() {
  WorldEntity actor({
    required String id,
    required String typeId,
    ActorPlayPolicy policy = const ActorPlayPolicy(),
  }) {
    return WorldEntity(
      id: id,
      projectId: 'world',
      typeId: typeId,
      name: id,
      summary: '',
      values: const {},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.inactive),
      playPolicy: policy,
    );
  }

  test('faction containers can never become simulation actors', () {
    final faction = actor(
      id: '西方阵营',
      typeId: 'faction',
      policy: const ActorPlayPolicy(
        participation: ActorParticipation.participant,
        confirmedByHost: true,
      ),
    );
    for (final gameType in GameType.values) {
      expect(
        isEligibleSimulationParticipant(
          entity: faction,
          typeName: factionTypeName,
          gameType: gameType,
        ),
        isFalse,
      );
    }
  });

  test(
    'game type chooses default actors and preserves explicit exceptions',
    () {
      final government = actor(id: '共和国', typeId: 'government');
      final character = actor(id: '调查员', typeId: 'character');
      expect(
        isEligibleSimulationParticipant(
          entity: government,
          typeName: '政权',
          gameType: GameType.strategy,
        ),
        isTrue,
      );
      expect(
        isEligibleSimulationParticipant(
          entity: character,
          typeName: '角色',
          gameType: GameType.strategy,
        ),
        isFalse,
      );
      expect(
        isEligibleSimulationParticipant(
          entity: character,
          typeName: '角色',
          gameType: GameType.character,
        ),
        isTrue,
      );
      expect(
        isEligibleSimulationParticipant(
          entity: government,
          typeName: '政权',
          gameType: GameType.character,
        ),
        isFalse,
      );

      final explicitCharacter = actor(
        id: '摄政者',
        typeId: 'character',
        policy: const ActorPlayPolicy(
          participation: ActorParticipation.participant,
          confirmedByHost: true,
        ),
      );
      expect(
        isEligibleSimulationParticipant(
          entity: explicitCharacter,
          typeName: '角色',
          gameType: GameType.strategy,
        ),
        isTrue,
      );
    },
  );

  test('coordinator rejects factions before a run is written', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '国策世界');
    final project = (await database.findProject(projectId))!;
    const factionTypeId = 'faction-type';
    await database.commitEntityType(
      EntityTypeDefinition(
        id: factionTypeId,
        projectId: projectId,
        name: factionTypeName,
        icon: 'account_tree',
        description: factionTypeDescription,
        fields: const [],
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'western-camp',
        projectId: projectId,
        typeId: factionTypeId,
        name: '西方阵营',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.aiAuto),
        playPolicy: const ActorPlayPolicy(
          participation: ActorParticipation.participant,
          confirmedByHost: true,
        ),
      ),
    );

    await expectLater(
      SimulationCoordinator(database).createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '错误回合',
        participantIds: const ['western-camp'],
        timeUnit: '月',
      ),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('阵营/派系只能作为归属容器'),
        ),
      ),
    );
    expect(await database.watchSimulationRuns(projectId).first, isEmpty);
  });

  test('character game rejects governments and accepts characters', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: '个人世界',
      gameType: GameType.character,
    );
    final project = (await database.findProject(projectId))!;
    final types = await database.loadEntityTypes(projectId);
    final governmentType = types.singleWhere((type) => type.name == '政权');
    final characterType = types.singleWhere((type) => type.name == '角色');
    Future<void> save(String id, String typeId) {
      return database.saveEntity(
        WorldEntity(
          id: id,
          projectId: projectId,
          typeId: typeId,
          name: id,
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
      );
    }

    await save('北方政府', governmentType.id);
    await save('林澜', characterType.id);
    final coordinator = SimulationCoordinator(database);
    await expectLater(
      coordinator.createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '错误角色回合',
        participantIds: const ['北方政府'],
        timeUnit: '幕',
      ),
      throwsStateError,
    );
    final runId = await coordinator.createStrategicTurn(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '角色回合',
      participantIds: const ['林澜'],
      timeUnit: '幕',
    );
    expect(runId, isNotEmpty);
  });
}
