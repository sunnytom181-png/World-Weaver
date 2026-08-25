import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/worldbuilding/faction_assistant.dart';

void main() {
  test(
    'incremental faction apply reuses existing tree and adds members',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '增量阵营世界');
      final governmentType = (await database.loadEntityTypes(
        projectId,
      )).singleWhere((type) => type.name == '政权');
      const factionTypeId = 'faction-type';
      const existingFactionId = 'existing-camp';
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
      WorldEntity government(String id, String name, List<String> factionIds) =>
          WorldEntity(
            id: id,
            projectId: projectId,
            typeId: governmentType.id,
            name: name,
            summary: '',
            values: {factionMembershipIdsKey: factionIds},
            tags: const {},
            seat: const AgentSeat(mode: ControllerMode.human),
          );
      await database.commitEntityChange(
        government('east-a', '甲国', const [existingFactionId]),
        eventType: 'entity.created',
      );
      await database.commitEntityChange(
        government('east-b', '乙国', const []),
        eventType: 'entity.created',
      );
      await database.commitEntityChange(
        WorldEntity(
          id: existingFactionId,
          projectId: projectId,
          typeId: factionTypeId,
          name: '东方阵营',
          summary: '原有简介必须保留。',
          values: const {factionLevelKey: 'camp'},
          tags: const {'阵营'},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
        eventType: 'faction.created',
      );

      const proposal = FactionProposal(
        summary: '在原树上补充',
        factions: [
          FactionSuggestion(
            key: 'existing_east',
            name: '东方阵营',
            summary: '模型不应覆盖原简介。',
            parentKey: null,
            memberNames: ['甲国', '乙国'],
          ),
          FactionSuggestion(
            key: 'reformers',
            name: '改革协调派',
            summary: '新增下级派系。',
            parentKey: 'existing_east',
            memberNames: ['乙国'],
          ),
          FactionSuggestion(
            key: 'east_alias',
            name: '东方共同阵营',
            summary: '这是模型误写的近似重复名称。',
            parentKey: null,
            memberNames: [],
          ),
        ],
      );
      await FactionAssistant(
        database: database,
        credentials: MemoryCredentialStore(),
      ).apply(
        projectId: projectId,
        proposal: proposal,
        selectedIndexes: {0, 1, 2},
      );

      final records = await database.loadEntities(projectId);
      final factions = records
          .where((record) => record.typeId == factionTypeId)
          .map(entityFromRecord)
          .toList();
      expect(factions, hasLength(2));
      final existing = factions.singleWhere((item) => item.name == '东方阵营');
      final child = factions.singleWhere((item) => item.name == '改革协调派');
      expect(existing.id, existingFactionId);
      expect(existing.summary, '原有简介必须保留。');
      expect(factionParentIdFromValues(child.values), existingFactionId);
      final second = entityFromRecord(
        records.singleWhere((record) => record.id == 'east-b'),
      );
      expect(
        factionIdsFromValues(second.values),
        containsAll([existingFactionId, child.id]),
      );
    },
  );
}
