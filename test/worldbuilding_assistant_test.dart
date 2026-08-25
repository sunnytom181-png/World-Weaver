import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/worldbuilding/worldbuilding_assistant.dart';

void main() {
  test(
    'AI request always carries world anchors even without an extra brief',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      const creationBrief = '在上世纪50年代，铁幕缓缓落下，东西方阵营围绕欧洲与殖民地展开长期角力。';
      final projectId = await database.createProject(
        name: '冷战热斗',
        description: creationBrief,
      );
      final overview = (await database.loadCanonDocuments(projectId)).single;
      expect(overview.body, contains(creationBrief));
      await database.saveProviderProfile(
        id: 'grounded-provider',
        name: '测试模型',
        providerKind: 'ollama',
        baseUrl: 'http://127.0.0.1:11434',
        defaultModel: 'test-model',
        credentialAlias: null,
        settings: const {'protocol': 'ollamaChat'},
      );
      final adapter = _CapturingWorldbuildingAdapter([
        {
          'summary': '围绕冷战格局补充可审核细节。',
          'questions': <Object?>[],
          'documents': <Object?>[],
          'entityTypes': <Object?>[],
          'entities': <Object?>[],
          'relations': <Object?>[],
          'conflicts': <Object?>[],
          'grounding': {
            'worldName': '冷战热斗',
            'creationBriefExcerpt': '在上世纪50年代',
            'focusDocumentTitle': '世界概览',
            'focusDocumentExcerpt': '在上世纪50年代',
            'retainedPremises': ['上世纪50年代', '东西方阵营长期角力'],
          },
        },
      ]);
      final assistant = WorldbuildingAssistant(
        database: database,
        credentials: MemoryCredentialStore(),
        adapterBuilder:
            ({
              required preset,
              required profileId,
              required displayName,
              required baseUrl,
              required apiKey,
              required customHeaders,
            }) => adapter,
      );

      final proposal = await assistant.generate(
        projectId: projectId,
        providerProfileId: 'grounded-provider',
        brief: '',
        contextDocumentId: overview.id,
      );

      expect(adapter.requests, hasLength(1));
      final request = adapter.requests.single;
      expect(request.systemPrompt, contains('不得另起一个无关世界'));
      expect(request.systemPrompt, contains('所有面向用户的输出字段都使用简体中文'));
      expect(request.messages.single.content, contains('世界名称：冷战热斗'));
      expect(request.messages.single.content, contains('创建简介：$creationBrief'));
      expect(request.messages.single.content, contains('用户未补充，请直接根据基础锚点扩写'));
      expect(request.messages.single.content, contains('标题：世界概览'));
      expect(request.temperature, 0.55);
      expect(proposal.grounding.worldName, '冷战热斗');
      expect(proposal.grounding.retainedPremises, isNotEmpty);
    },
  );

  test('government generation can reuse but never create factions', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const creationBrief = '两个阵营围绕大陆秩序展开长期竞争。';
    final projectId = await database.createProject(
      name: '阵营约束世界',
      description: creationBrief,
    );
    await database.saveProviderProfile(
      id: 'faction-guard-provider',
      name: '测试模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    const factionTypeId = 'faction-type';
    const existingFactionId = 'western-camp';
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
    await database.commitEntityChange(
      WorldEntity(
        id: existingFactionId,
        projectId: projectId,
        typeId: factionTypeId,
        name: '西方阵营',
        summary: '已有的西方联盟体系。',
        values: const {factionLevelKey: 'camp'},
        tags: const {'阵营'},
        seat: const AgentSeat(mode: ControllerMode.inactive),
      ),
      eventType: 'faction.created',
    );
    final adapter = _CapturingWorldbuildingAdapter([
      {
        'summary': '新增一个西方国家。',
        'questions': <Object?>[],
        'documents': <Object?>[],
        'entityTypes': <Object?>[],
        'entities': [
          {
            'kind': 'government',
            'name': '海岬共和国',
            'summary': '一个准备加入现有西方体系的共和国。',
            'reason': '',
            'tags': <Object?>[],
            'identity': '议会共和国',
            'affiliation': '西方',
            'goals': <Object?>[],
            'strengths': <Object?>[],
            'conflicts': <Object?>[],
            'secrets': <Object?>[],
            'details': <Object?>[],
          },
        ],
        'relations': <Object?>[],
        'factions': [
          {
            'key': 'western_democratic',
            'name': '西方民主阵营',
            'summary': '模型试图另建的近似阵营。',
            'parentKey': '',
            'memberNames': ['海岬共和国'],
          },
          {
            'key': 'cape_republic_faction',
            'name': '海岬共和国',
            'summary': '模型错误地把国家又建成阵营。',
            'parentKey': '',
            'memberNames': ['海岬共和国'],
          },
        ],
        'conflicts': <Object?>[],
        'grounding': {
          'worldName': '阵营约束世界',
          'creationBriefExcerpt': '两个阵营围绕大陆秩序',
          'focusDocumentTitle': '',
          'focusDocumentExcerpt': '',
          'retainedPremises': ['两个阵营', '大陆秩序'],
        },
      },
    ]);
    final assistant = WorldbuildingAssistant(
      database: database,
      credentials: MemoryCredentialStore(),
      adapterBuilder:
          ({
            required preset,
            required profileId,
            required displayName,
            required baseUrl,
            required apiKey,
            required customHeaders,
          }) => adapter,
    );

    final proposal = await assistant.generate(
      projectId: projectId,
      providerProfileId: 'faction-guard-provider',
      brief: '只生成一个新国家',
      focus: WorldbuildingFocus.governments,
    );

    expect(adapter.requests.single.systemPrompt, contains('绝对不得新建任何阵营或派系'));
    expect(
      adapter.requests.single.messages.single.content,
      contains('名称=西方阵营'),
    );
    expect(proposal.factions, hasLength(1));
    expect(proposal.factions.single.key, 'existing_western_camp');
    expect(proposal.factions.single.name, '西方阵营');
    expect(proposal.factions.single.summary, '已有的西方联盟体系。');
    expect(proposal.factions.single.memberNames, ['海岬共和国']);

    await assistant.applyAsDraft(
      projectId: projectId,
      proposal: proposal,
      selectedDocuments: const {},
      selectedEntityTypes: const {},
      selectedEntities: const {0},
      selectedFactions: const {0},
      focus: WorldbuildingFocus.governments,
    );
    final records = await database.loadEntities(projectId);
    expect(
      records.where((record) => record.typeId == factionTypeId),
      hasLength(1),
    );
    final country = entityFromRecord(
      records.singleWhere((record) => record.name == '海岬共和国'),
    );
    expect(factionIdsFromValues(country.values), contains(existingFactionId));
  });

  test('AI output with the wrong world anchor is rejected twice', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: '冷战热斗',
      description: '上世纪50年代的阵营对抗。',
    );
    await database.saveProviderProfile(
      id: 'ungrounded-provider',
      name: '测试模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    final wrong = {
      'summary': '无关世界',
      'questions': <Object?>[],
      'documents': <Object?>[],
      'entityTypes': <Object?>[],
      'entities': <Object?>[],
      'relations': <Object?>[],
      'conflicts': <Object?>[],
      'grounding': {
        'worldName': '悬浮群岛',
        'creationBriefExcerpt': '',
        'focusDocumentTitle': '',
        'focusDocumentExcerpt': '',
        'retainedPremises': ['以太石能源'],
      },
    };
    final adapter = _CapturingWorldbuildingAdapter([wrong, wrong]);
    final assistant = WorldbuildingAssistant(
      database: database,
      credentials: MemoryCredentialStore(),
      adapterBuilder:
          ({
            required preset,
            required profileId,
            required displayName,
            required baseUrl,
            required apiKey,
            required customHeaders,
          }) => adapter,
    );

    await expectLater(
      assistant.generate(
        projectId: projectId,
        providerProfileId: 'ungrounded-provider',
        brief: '',
      ),
      throwsFormatException,
    );
    expect(adapter.requests, hasLength(2));
  });

  test(
    'short immersive background is automatically expanded instead of rejected',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(
        name: '冷战热斗',
        description: '上世纪50年代的东西方阵营对抗。',
        narrativeDensity: NarrativeDensity.immersive,
      );
      await database.saveProviderProfile(
        id: 'immersive-provider',
        name: '测试模型',
        providerKind: 'ollama',
        baseUrl: 'http://127.0.0.1:11434',
        defaultModel: 'test-model',
        credentialAlias: null,
        settings: const {'protocol': 'ollamaChat'},
      );
      final expandedBody = List.filled(
        430,
        '扩写后的背景段落说明了制度成因、社会影响、阵营矛盾与可推演的现实后果。',
      ).join();
      final adapter = _CapturingWorldbuildingAdapter([
        {
          'summary': '围绕既有冷战前提扩写的短草案。',
          'questions': <Object?>[],
          'documents': [
            {
              'title': '世界格局',
              'body': '铁幕两侧的联盟在军备、工业和外交领域持续角力。',
              'reason': '补充创建简介中的阵营冲突',
            },
          ],
          'entityTypes': <Object?>[],
          'entities': <Object?>[],
          'relations': <Object?>[],
          'factions': <Object?>[],
          'conflicts': <Object?>[],
          'grounding': {
            'worldName': '冷战热斗',
            'creationBriefExcerpt': '上世纪50年代的东西方阵营对抗',
            'focusDocumentTitle': '',
            'focusDocumentExcerpt': '',
            'retainedPremises': ['上世纪50年代', '东西方阵营对抗'],
          },
        },
        {
          'summary': '围绕既有冷战前提扩写的沉浸草案。',
          'questions': <Object?>[],
          'documents': [
            {'title': '世界格局', 'body': expandedBody, 'reason': '补充创建简介中的阵营冲突'},
          ],
          'entityTypes': <Object?>[],
          'entities': <Object?>[],
          'relations': <Object?>[],
          'factions': <Object?>[],
          'conflicts': <Object?>[],
          'grounding': {
            'worldName': '冷战热斗',
            'creationBriefExcerpt': '上世纪50年代的东西方阵营对抗',
            'focusDocumentTitle': '',
            'focusDocumentExcerpt': '',
            'retainedPremises': ['上世纪50年代', '东西方阵营对抗'],
          },
        },
      ]);
      final assistant = WorldbuildingAssistant(
        database: database,
        credentials: MemoryCredentialStore(),
        adapterBuilder:
            ({
              required preset,
              required profileId,
              required displayName,
              required baseUrl,
              required apiKey,
              required customHeaders,
            }) => adapter,
      );

      final proposal = await assistant.generate(
        projectId: projectId,
        providerProfileId: 'immersive-provider',
        brief: '',
        focus: WorldbuildingFocus.background,
      );

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.first.systemPrompt, contains('沉浸模式硬性输出合同'));
      expect(adapter.requests.last.messages.single.content, contains('实测缺口'));
      expect(proposal.documents, hasLength(1));
      expect(proposal.documents.single.body.runes.length, greaterThan(2000));
      expect(proposal.qualityWarnings, isEmpty);
      expect(proposal.qualityWarnings.join(), isNot(contains('有 1 篇背景文档短于')));
    },
  );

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
        entities: const [],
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
      expect(energy.body, '潮汐晶体提供能源。');
      expect(energy.body, isNot(contains('AI 建议理由')));
      expect(types.map((item) => item.name), contains('航团'));
      expect(types.map((item) => item.name), isNot(contains('神殿')));
      expect(history.map((event) => event.eventType), [
        'canon.document.created',
        'entity_type.created',
      ]);
    },
  );

  test(
    'selected governments and characters become inactive AI drafts',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '政治世界');
      final project = (await database.findProject(projectId))!;
      final assistant = WorldbuildingAssistant(
        database: database,
        credentials: MemoryCredentialStore(),
      );
      const proposal = WorldbuildingProposal(
        summary: '两个可审核实体',
        questions: [],
        documents: [],
        entityTypes: [],
        entities: [
          SuggestedWorldEntity(
            kind: SuggestedEntityKind.government,
            name: '潮汐议会',
            summary: '控制群岛潮汐能源的选举政权。',
            reason: '为能源冲突提供制度主体',
            tags: ['群岛', '议会'],
            identity: '由七个港口选举代表组成',
            affiliation: '中央群岛',
            goals: ['统一能源配额'],
            strengths: ['潮汐晶体储备'],
            conflicts: ['外围岛屿抵制'],
            secrets: ['配额账本被篡改'],
          ),
          SuggestedWorldEntity(
            kind: SuggestedEntityKind.character,
            name: '林澜',
            summary: '负责调查失踪晶体的年轻审计官。',
            reason: '连接政权内部与外围冲突',
            tags: ['审计官'],
            identity: '潮汐议会审计官',
            affiliation: '潮汐议会',
            goals: ['找出账本篡改者'],
            strengths: ['熟悉港口账目'],
            conflicts: ['家族来自外围岛屿'],
            secrets: ['私藏一份原始账本'],
          ),
          SuggestedWorldEntity(
            kind: SuggestedEntityKind.character,
            name: '未选择角色',
            summary: '',
            reason: '',
            tags: [],
            identity: '',
            affiliation: '',
            goals: [],
            strengths: [],
            conflicts: [],
            secrets: [],
          ),
        ],
        relations: [
          SuggestedRelation(
            sourceName: '潮汐议会',
            targetName: '林澜',
            type: '委任',
            description: '议会委任林澜调查配额账本。',
            reason: '把角色目标与政权危机连接起来',
          ),
          SuggestedRelation(
            sourceName: '未选择角色',
            targetName: '林澜',
            type: '竞争',
            description: '',
            reason: '',
          ),
        ],
        conflicts: [],
      );

      await assistant.applyAsDraft(
        projectId: projectId,
        proposal: proposal,
        selectedDocuments: const {},
        selectedEntityTypes: const {},
        selectedEntities: const {0, 1},
        selectedRelations: const {0},
      );

      final types = await database.watchEntityTypes(projectId).first;
      final entities = (await database.loadEntities(
        projectId,
      )).map(entityFromRecord).toList(growable: false);
      final government = entities.singleWhere(
        (entity) => entity.name == '潮汐议会',
      );
      final character = entities.singleWhere((entity) => entity.name == '林澜');
      final history = await database.loadBranchHistory(project.currentBranchId);
      final relations = await database.loadRelations(projectId);

      expect(types.map((type) => type.name), containsAll(['政权', '角色']));
      expect(entities.map((entity) => entity.name), isNot(contains('未选择角色')));
      expect(government.seat.mode, ControllerMode.inactive);
      expect(government.tags, containsAll(['AI草稿', '群岛', '议会']));
      expect(government.values['system'], '由七个港口选举代表组成');
      expect(character.values['role'], '潮汐议会审计官');
      expect(character.values['secrets'], ['私藏一份原始账本']);
      expect(relations, hasLength(1));
      expect(relations.single.type, '委任');
      expect(relations.single.sourceId, government.id);
      expect(relations.single.targetId, character.id);
      expect(
        decodeJsonMap(relations.single.valuesJson)['description'],
        '议会委任林澜调查配额账本。',
      );
      expect(history.map((event) => event.eventType), [
        'entity.created',
        'entity.created',
        'relation.created',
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
      entities: [],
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

  test('relation with an unselected endpoint fails before any write', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '关系校验世界');
    final project = (await database.findProject(projectId))!;
    final assistant = WorldbuildingAssistant(
      database: database,
      credentials: MemoryCredentialStore(),
    );
    const proposal = WorldbuildingProposal(
      summary: '',
      questions: [],
      documents: [
        SuggestedCanonDocument(title: '背景草案', body: '背景', reason: '测试'),
      ],
      entityTypes: [],
      entities: [
        SuggestedWorldEntity(
          kind: SuggestedEntityKind.government,
          name: '已选择势力',
          summary: '',
          reason: '',
          tags: [],
          identity: '',
          affiliation: '',
          goals: [],
          strengths: [],
          conflicts: [],
          secrets: [],
        ),
        SuggestedWorldEntity(
          kind: SuggestedEntityKind.character,
          name: '未选择角色',
          summary: '',
          reason: '',
          tags: [],
          identity: '',
          affiliation: '',
          goals: [],
          strengths: [],
          conflicts: [],
          secrets: [],
        ),
      ],
      relations: [
        SuggestedRelation(
          sourceName: '已选择势力',
          targetName: '未选择角色',
          type: '追捕',
          description: '',
          reason: '',
        ),
      ],
      conflicts: [],
    );

    await expectLater(
      assistant.applyAsDraft(
        projectId: projectId,
        proposal: proposal,
        selectedDocuments: const {0},
        selectedEntityTypes: const {},
        selectedEntities: const {0},
        selectedRelations: const {0},
      ),
      throwsFormatException,
    );

    expect(await database.loadEntities(projectId), isEmpty);
    expect(await database.loadRelations(projectId), isEmpty);
    expect(
      (await database.loadCanonDocuments(projectId)).map((item) => item.title),
      ['世界概览'],
    );
    expect(await database.loadBranchHistory(project.currentBranchId), isEmpty);
  });
}

class _CapturingWorldbuildingAdapter implements ModelProviderAdapter {
  _CapturingWorldbuildingAdapter(this.responses);

  final List<Map<String, Object?>> responses;
  final List<ModelRequest> requests = [];

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true);

  @override
  String get displayName => '测试模型';

  @override
  String get id => 'worldbuilding-test';

  @override
  ProviderProtocol get protocol => ProviderProtocol.ollamaChat;

  @override
  void cancel(String requestId) {}

  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async =>
      const ModelUsage();

  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    requests.add(request);
    final index = (requests.length - 1).clamp(0, responses.length - 1);
    return StructuredModelResult(
      value: responses[index],
      rawText: '{}',
      repairAttempts: 0,
    );
  }

  @override
  Future<List<String>> listModels({String? requestId}) async => const [];

  @override
  Stream<ModelDelta> streamText(ModelRequest request) => const Stream.empty();

  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) async {
    return const ProviderConnectionResult(success: true, message: 'ok');
  }
}
