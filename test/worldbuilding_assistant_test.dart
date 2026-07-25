import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/worldbuilding/worldbuilding_assistant.dart';

void main() {
  test(
    'selected AI suggestions are applied only as auditable drafts',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '共创世界');
      final project = (await database.findProject(projectId))!;
      final assistant = WorldbuildingAssistant(
        database: database,
        credentials: MemoryCredentialStore(),
      );
      final proposal = WorldbuildingProposal(
        summary: '两个可选方向',
        questions: const ['能源是否稀缺？'],
        conflicts: const ['旧设定称能源无限'],
        documents: const [
          SuggestedCanonDocument(
            title: '能源制度',
            body: '潮汐晶体提供能源。',
            reason: '回应用户的能源问题',
          ),
          SuggestedCanonDocument(
            title: '宗教制度',
            body: '由模型自行决定的宗教。',
            reason: '用户没有授权决定',
          ),
        ],
        entityTypes: const [
          SuggestedEntityType(
            name: '航团',
            description: '跨岛运输组织',
            fields: [
              EntityFieldDefinition(
                key: 'fleet',
                label: '船队规模',
                kind: FieldKind.number,
              ),
            ],
          ),
          SuggestedEntityType(name: '神殿', description: '未被用户选择', fields: []),
        ],
      );

      await assistant.applyAsDraft(
        projectId: projectId,
        proposal: proposal,
        selectedDocuments: const {0},
        selectedEntityTypes: const {0},
      );

      final documents = await database.loadCanonDocuments(projectId);
      final types = await database.watchEntityTypes(projectId).first;
      final history = await database.loadBranchHistory(project.currentBranchId);
      final energy = documents.singleWhere((item) => item.title == '能源制度');

      expect(documents.map((item) => item.title), contains('能源制度'));
      expect(documents.map((item) => item.title), isNot(contains('宗教制度')));
      expect(energy.status, CanonStatus.draft.name);
      expect(energy.body, contains('> AI 建议理由：回应用户的能源问题'));
      expect(types.map((item) => item.name), contains('航团'));
      expect(types.map((item) => item.name), isNot(contains('神殿')));
      expect(history.map((event) => event.eventType), [
        'canon.document.created',
        'entity_type.created',
      ]);
    },
  );

  test('invalid AI selection fails before writing any draft', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '失败共创世界');
    final project = (await database.findProject(projectId))!;
    final assistant = WorldbuildingAssistant(
      database: database,
      credentials: MemoryCredentialStore(),
    );
    const proposal = WorldbuildingProposal(
      summary: '',
      questions: [],
      documents: [SuggestedCanonDocument(title: '合法草案', body: '', reason: '')],
      entityTypes: [],
      conflicts: [],
    );

    await expectLater(
      assistant.applyAsDraft(
        projectId: projectId,
        proposal: proposal,
        selectedDocuments: const {0, 9},
        selectedEntityTypes: const {},
      ),
      throwsRangeError,
    );

    expect(
      (await database.loadCanonDocuments(projectId)).map((item) => item.title),
      ['世界概览'],
    );
    expect(await database.loadBranchHistory(project.currentBranchId), isEmpty);
  });
}
