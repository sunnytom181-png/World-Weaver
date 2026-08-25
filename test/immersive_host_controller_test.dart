import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/simulation/immersive_host_controller.dart';
import 'package:world_weaver/src/simulation/model_request_coordinator.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';

void main() {
  test(
    'AI host announces the quota and waits for the controlled player',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final requestCoordinator = ModelRequestCoordinator();
      addTearDown(database.close);
      addTearDown(requestCoordinator.dispose);
      final projectId = await database.createProject(
        name: '自动主持测试',
        gameType: GameType.strategy,
      );
      await database.saveProviderProfile(
        id: 'host-profile',
        name: '主持模型',
        providerKind: 'custom_openai',
        baseUrl: 'https://host.invalid/v1',
        defaultModel: 'host-model',
        credentialAlias: null,
        settings: const {'protocol': 'openAiCompatible'},
      );
      await database.saveEntityType(
        EntityTypeDefinition(
          id: 'government',
          projectId: projectId,
          name: '政权',
          icon: 'account_balance',
          fields: const [],
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: 'player-country',
          projectId: projectId,
          typeId: 'government',
          name: '玩家国',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );
      final project = (await database.findProject(projectId))!;
      await database.commitPerspectiveChange(
        projectId: projectId,
        perspective: PerspectiveMode.immersive,
        immersiveEntityId: 'player-country',
        immersiveHost: const ImmersiveHostConfig(
          enabled: true,
          providerProfileId: 'host-profile',
          actionsPerSeat: 2,
        ).toJson(),
      );
      final runId = await SimulationCoordinator(database).createStrategicTurn(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '第一回合',
        participantIds: const ['player-country'],
        timeUnit: '月',
      );

      await ImmersiveHostController(
        database: database,
        credentials: MemoryCredentialStore(),
        requestCoordinator: requestCoordinator,
      ).sync(
        projectId: projectId,
        humanActorId: 'player-country',
        simulationRunId: runId,
      );

      final draft = await database.loadWorkspaceDraft(
        projectId: projectId,
        surface: ImmersiveHostController.draftSurface,
        contextKey: runId,
      );
      expect(draft?.status, 'collecting');
      final payload = decodeJsonMap(draft!.payloadJson);
      expect(payload['actionsPerSeat'], 2);
      expect(payload['detail'], contains('尚需 2 项'));
      final participants = payload['participants'] as List<Object?>;
      expect(participants, hasLength(1));
      expect((participants.single as Map<Object?, Object?>)['submitted'], 0);

      final history = await database.loadBranchHistory(project.currentBranchId);
      expect(
        history.where((event) => event.eventType == 'host.round.announced'),
        hasLength(1),
      );

      await ImmersiveHostController(
        database: database,
        credentials: MemoryCredentialStore(),
        requestCoordinator: requestCoordinator,
      ).sync(
        projectId: projectId,
        humanActorId: 'player-country',
        simulationRunId: runId,
      );
      final repeatedHistory = await database.loadBranchHistory(
        project.currentBranchId,
      );
      expect(
        repeatedHistory.where(
          (event) => event.eventType == 'host.round.announced',
        ),
        hasLength(1),
      );
    },
  );
}
