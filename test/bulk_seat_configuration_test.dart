import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  test('bulk model assignment preserves each seat custom settings', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '批量配装世界');
    final types = await database.loadEntityTypes(projectId);
    final governmentType = types.singleWhere((type) => type.name == '政权');
    final characterType = types.singleWhere((type) => type.name == '角色');
    await database.saveProviderProfile(
      id: 'bulk-provider',
      name: '批量模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'bulk-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    await database.saveProviderProfile(
      id: 'fallback-provider',
      name: '备用模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'fallback-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    Future<void> saveActor(String id, String typeId, ControllerMode mode) {
      return database.saveEntity(
        WorldEntity(
          id: id,
          projectId: projectId,
          typeId: typeId,
          name: id,
          summary: '',
          values: const {},
          tags: const {},
          seat: AgentSeat(
            mode: mode,
            providerProfileId: 'old-provider',
            model: 'old-model',
            systemPrompt: '保留$id的身份提示',
            goals: ['保留$id的目标'],
            maxOutputTokens: 3456,
            temperature: 1.1,
            fallbackProviderProfileId: 'fallback-provider',
            fallbackModel: 'fallback-model',
            fallbackEnabled: true,
          ),
        ),
      );
    }

    await saveActor('海岬共和国', governmentType.id, ControllerMode.human);
    await saveActor('林澜', characterType.id, ControllerMode.inactive);
    final records = await database.loadEntities(projectId);
    final count = await SimulationService(database).configureSeatsBulk(
      records: records,
      providerProfileId: 'bulk-provider',
      model: 'bulk-model',
    );

    expect(count, 2);
    final updated = (await database.loadEntities(
      projectId,
    )).map(entityFromRecord).toList(growable: false);
    final government = updated.singleWhere((entity) => entity.name == '海岬共和国');
    final character = updated.singleWhere((entity) => entity.name == '林澜');
    expect(government.seat.mode, ControllerMode.human);
    expect(character.seat.mode, ControllerMode.inactive);
    for (final entity in updated) {
      expect(entity.seat.providerProfileId, 'bulk-provider');
      expect(entity.seat.model, 'bulk-model');
      expect(entity.seat.systemPrompt, contains(entity.name));
      expect(entity.seat.goals.single, contains(entity.name));
      expect(entity.seat.maxOutputTokens, 3456);
      expect(entity.seat.temperature, 1.1);
      expect(entity.seat.fallbackProviderProfileId, 'fallback-provider');
      expect(entity.seat.fallbackModel, 'fallback-model');
      expect(entity.seat.fallbackEnabled, isTrue);
    }
    final project = (await database.findProject(projectId))!;
    final history = await database.loadBranchHistory(project.currentBranchId);
    expect(
      history.where(
        (event) => event.eventType == 'control.seat.bulk_configured',
      ),
      hasLength(2),
    );
  });

  test(
    'bulk assignment can change mode but rejects faction containers',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '批量模式世界');
      final governmentType = (await database.loadEntityTypes(
        projectId,
      )).singleWhere((type) => type.name == '政权');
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
      await database.saveProviderProfile(
        id: 'provider',
        name: '模型',
        providerKind: 'ollama',
        baseUrl: 'http://127.0.0.1:11434',
        defaultModel: 'model',
        credentialAlias: null,
        settings: const {'protocol': 'ollamaChat'},
      );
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

      await save('共和国', governmentType.id);
      await save('西方阵营', factionTypeId);
      final records = await database.loadEntities(projectId);
      final government = records.singleWhere((record) => record.name == '共和国');
      final faction = records.singleWhere((record) => record.name == '西方阵营');
      await SimulationService(database).configureSeatsBulk(
        records: [government],
        providerProfileId: 'provider',
        model: 'model',
        mode: ControllerMode.aiAuto,
      );
      expect(
        entityFromRecord((await database.findEntity(government.id))!).seat.mode,
        ControllerMode.aiAuto,
      );
      await expectLater(
        SimulationService(database).configureSeatsBulk(
          records: [faction],
          providerProfileId: 'provider',
          model: 'model',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('阵营/派系'),
          ),
        ),
      );
    },
  );
}
