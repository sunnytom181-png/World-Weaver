import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/http_adapters.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/models/provider_catalog.dart';
import 'package:world_weaver/src/models/provider_profile_secrets.dart';
import 'package:world_weaver/src/simulation/agent_turn_runner.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  late AppDatabase database;
  late MemoryCredentialStore credentials;
  late String projectId;
  late ProjectRecord project;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    credentials = MemoryCredentialStore();
    projectId = await database.createProject(name: '备用模型世界');
    project = (await database.findProject(projectId))!;
  });

  tearDown(() => database.close());

  test(
    'seat uses one pre-authorized fallback and submits its action',
    () async {
      final headerReferences = await storeCustomHeaders(
        credentials: credentials,
        profileId: 'primary',
        headers: const [
          PendingCustomHeader(name: 'X-Private', value: 'runtime-secret'),
        ],
      );
      await database.saveProviderProfile(
        id: 'primary',
        name: '主模型',
        providerKind: 'custom_openai',
        baseUrl: 'https://primary.invalid/v1',
        defaultModel: 'primary-model',
        credentialAlias: null,
        settings: settingsWithCustomHeaders(
          settings: const {'protocol': 'openAiCompatible'},
          references: headerReferences,
        ),
      );
      await database.saveProviderProfile(
        id: 'fallback',
        name: '备用模型',
        providerKind: 'custom_openai',
        baseUrl: 'https://fallback.invalid/v1',
        defaultModel: 'fallback-model',
        credentialAlias: null,
        settings: settingsWithCustomHeaders(
          settings: const {'protocol': 'openAiCompatible'},
          references: const [],
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: 'actor',
          projectId: projectId,
          typeId: 'nation',
          name: '北境',
          summary: '测试席位',
          values: const {},
          tags: const {},
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'primary',
            model: 'primary-model',
            fallbackProviderProfileId: 'fallback',
            fallbackModel: 'fallback-model',
            fallbackEnabled: true,
          ),
        ),
      );

      final adapters = <String, _RecordedModelAdapter>{};
      ModelProviderAdapter builder({
        required ProviderPreset preset,
        required String profileId,
        required String displayName,
        required String baseUrl,
        required String? apiKey,
        required Map<String, String> customHeaders,
      }) {
        return adapters.putIfAbsent(
          profileId,
          () => _RecordedModelAdapter(
            id: profileId,
            response: profileId == 'primary'
                ? 'invalid'
                : '{"actionType":"move","intent":"向北推进",'
                      '"arguments":[],"targetIds":[],'
                      '"requestedResources":{},"visibility":"private"}',
            customHeaders: customHeaders,
          ),
        );
      }

      final result =
          await AgentTurnRunner(
            database: database,
            credentials: credentials,
            adapterBuilder: builder,
          ).runSeat(
            project: project,
            record: (await database.findEntity('actor'))!,
          );

      expect(result.success, isTrue);
      expect(result.message, contains('备用模型'));
      expect(adapters['primary']?.customHeaders['X-Private'], 'runtime-secret');
      expect(adapters['primary']?.requests, hasLength(3));
      expect(adapters['fallback']?.requests, hasLength(1));
      expect(
        adapters['fallback']?.requests.single.requestId,
        endsWith('.fallback'),
      );
      final pending = await database.loadPendingActions(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      expect(pending, hasLength(1));
    },
  );

  test(
    'seat without authorization does not construct or call fallback',
    () async {
      await database.saveProviderProfile(
        id: 'primary',
        name: '主模型',
        providerKind: 'custom_openai',
        baseUrl: 'https://primary.invalid/v1',
        defaultModel: 'primary-model',
        credentialAlias: null,
        settings: settingsWithCustomHeaders(
          settings: const {'protocol': 'openAiCompatible'},
          references: const [],
        ),
      );
      await database.saveProviderProfile(
        id: 'fallback',
        name: '备用模型',
        providerKind: 'custom_openai',
        baseUrl: 'https://fallback.invalid/v1',
        defaultModel: 'fallback-model',
        credentialAlias: null,
        settings: settingsWithCustomHeaders(
          settings: const {'protocol': 'openAiCompatible'},
          references: const [],
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: 'actor-no-fallback',
          projectId: projectId,
          typeId: 'nation',
          name: '南境',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'primary',
            model: 'primary-model',
            fallbackProviderProfileId: 'fallback',
            fallbackModel: 'fallback-model',
            fallbackEnabled: false,
          ),
        ),
      );
      final builtProfiles = <String>[];
      ModelProviderAdapter builder({
        required ProviderPreset preset,
        required String profileId,
        required String displayName,
        required String baseUrl,
        required String? apiKey,
        required Map<String, String> customHeaders,
      }) {
        builtProfiles.add(profileId);
        return _RecordedModelAdapter(
          id: profileId,
          response: 'invalid',
          customHeaders: customHeaders,
        );
      }

      final result =
          await AgentTurnRunner(
            database: database,
            credentials: credentials,
            adapterBuilder: builder,
          ).runSeat(
            project: project,
            record: (await database.findEntity('actor-no-fallback'))!,
          );

      expect(result.success, isFalse);
      expect(builtProfiles, ['primary']);
    },
  );

  test('short immersive action is kept without a length retry', () async {
    await database.updateProjectSettings(
      projectId: projectId,
      settings: const {'gameType': 'strategy', 'narrativeDensity': 'immersive'},
    );
    project = (await database.findProject(projectId))!;
    await database.saveProviderProfile(
      id: 'short-provider',
      name: '短文本模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://short.invalid/v1',
      defaultModel: 'short-model',
      credentialAlias: null,
      settings: settingsWithCustomHeaders(
        settings: const {'protocol': 'openAiCompatible'},
        references: const [],
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'short-actor',
        projectId: projectId,
        typeId: 'nation',
        name: '短篇国',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(
          mode: ControllerMode.aiAssist,
          providerProfileId: 'short-provider',
          model: 'short-model',
        ),
      ),
    );
    final adapter = _RecordedModelAdapter(
      id: 'short-provider',
      response:
          '{"actionType":"diplomacy","intent":"提出一项具体但很短的谈判方案。",'
          '"arguments":[],"targetIds":[],"requestedResources":{},'
          '"visibility":"public"}',
      customHeaders: const {},
    );

    final result =
        await AgentTurnRunner(
          database: database,
          credentials: credentials,
          adapterBuilder:
              ({
                required preset,
                required profileId,
                required displayName,
                required baseUrl,
                required apiKey,
                required customHeaders,
              }) => adapter,
        ).runSeat(
          project: project,
          record: (await database.findEntity('short-actor'))!,
        );

    expect(result.success, isTrue);
    expect(result.qualityWarningCount, 1);
    expect(result.message, contains('篇幅不足，已保留'));
    expect(adapter.requests, hasLength(1));
    expect(
      adapter.requests.single.messages.single.content,
      contains('1150–1300'),
    );
    expect(
      adapter.requests.single.messages.single.content,
      contains('先完整写好 intent'),
    );
    final pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    expect(pending, hasLength(1));
    final action = actionFromRecord(pending.single);
    expect(action.intent, contains('谈判方案'));
    expect(action.payload['qualityWarning'], contains('未达到沉浸目标'));
  });

  test('seat preview returns a proposal without submitting it', () async {
    await database.saveProviderProfile(
      id: 'preview-provider',
      name: '预览模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://preview.invalid/v1',
      defaultModel: 'preview-model',
      credentialAlias: null,
      settings: settingsWithCustomHeaders(
        settings: const {'protocol': 'openAiCompatible'},
        references: const [],
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'preview-actor',
        projectId: projectId,
        typeId: 'nation',
        name: '预览国',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(
          mode: ControllerMode.aiAssist,
          providerProfileId: 'preview-provider',
          model: 'preview-model',
        ),
      ),
    );
    final adapter = _RecordedModelAdapter(
      id: 'preview-provider',
      response:
          '{"actionType":"planning","intent":"先审阅这份行动建议。",'
          '"arguments":[],"targetIds":[],"requestedResources":{},'
          '"visibility":"private"}',
      customHeaders: const {},
    );

    final result =
        await AgentTurnRunner(
          database: database,
          credentials: credentials,
          adapterBuilder:
              ({
                required preset,
                required profileId,
                required displayName,
                required baseUrl,
                required apiKey,
                required customHeaders,
              }) => adapter,
        ).runSeat(
          project: project,
          record: (await database.findEntity('preview-actor'))!,
          persistActions: false,
        );

    expect(result.success, isTrue);
    expect(result.proposals, hasLength(1));
    expect(result.message, contains('生成'));
    final pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    expect(pending, isEmpty);
  });

  test(
    'three seats use three protocols without crossing private context',
    () async {
      final configurations = [
        (
          entityId: 'openai-seat',
          profileId: 'openai-profile',
          providerKind: 'openai',
          protocol: ProviderProtocol.openAiResponses,
        ),
        (
          entityId: 'anthropic-seat',
          profileId: 'anthropic-profile',
          providerKind: 'anthropic',
          protocol: ProviderProtocol.anthropicMessages,
        ),
        (
          entityId: 'gemini-seat',
          profileId: 'gemini-profile',
          providerKind: 'gemini',
          protocol: ProviderProtocol.geminiGenerateContent,
        ),
      ];
      for (final configuration in configurations) {
        await database.saveProviderProfile(
          id: configuration.profileId,
          name: configuration.profileId,
          providerKind: configuration.providerKind,
          baseUrl: 'https://${configuration.providerKind}.invalid',
          defaultModel: '${configuration.providerKind}-model',
          credentialAlias: null,
          settings: const {},
        );
        await database.saveEntity(
          WorldEntity(
            id: configuration.entityId,
            projectId: projectId,
            typeId: 'faction',
            name: configuration.entityId,
            summary: '',
            values: const {},
            tags: const {},
            seat: AgentSeat(
              mode: ControllerMode.aiAuto,
              providerProfileId: configuration.profileId,
              model: '${configuration.providerKind}-model',
            ),
          ),
        );
        await database.upsertKnowledge(
          KnowledgeFact(
            id: 'knowledge-${configuration.entityId}',
            projectId: projectId,
            observerId: configuration.entityId,
            factKey: 'private-plan',
            content: 'SECRET-${configuration.entityId}',
            confidence: 1,
            visibility: VisibilityLevel.private,
            discoveredAt: DateTime.utc(2026, 7, 25),
          ),
        );
      }

      final adapters = <String, _RecordedModelAdapter>{};
      final protocols = <String, ProviderProtocol>{};
      ModelProviderAdapter builder({
        required ProviderPreset preset,
        required String profileId,
        required String displayName,
        required String baseUrl,
        required String? apiKey,
        required Map<String, String> customHeaders,
      }) {
        protocols[profileId] = preset.protocol;
        return adapters.putIfAbsent(
          profileId,
          () => _RecordedModelAdapter(
            id: profileId,
            response:
                '{"actionType":"plan","intent":"执行 $profileId 计划",'
                '"arguments":[],"targetIds":[],'
                '"requestedResources":{},"visibility":"private"}',
            customHeaders: customHeaders,
          ),
        );
      }

      final results = await AgentTurnRunner(
        database: database,
        credentials: credentials,
        adapterBuilder: builder,
      ).runEligibleSeats(projectId: projectId, maxConcurrent: 3);

      expect(results, hasLength(3));
      expect(results.every((result) => result.success), isTrue);
      expect(
        await database.loadPendingActions(
          projectId: projectId,
          branchId: project.currentBranchId,
        ),
        hasLength(3),
      );
      for (final configuration in configurations) {
        expect(protocols[configuration.profileId], configuration.protocol);
        final context = adapters[configuration.profileId]!
            .requests
            .single
            .messages
            .single
            .content;
        expect(context, contains('SECRET-${configuration.entityId}'));
        for (final other in configurations.where(
          (item) => item.entityId != configuration.entityId,
        )) {
          expect(context, isNot(contains('SECRET-${other.entityId}')));
        }
      }
    },
  );

  test('one seat can submit three distinct actions in the same turn', () async {
    await database.saveProviderProfile(
      id: 'multi-profile',
      name: '多行动模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://multi.invalid/v1',
      defaultModel: 'multi-model',
      credentialAlias: null,
      settings: const {'protocol': 'openAiCompatible'},
    );
    await database.saveEntity(
      WorldEntity(
        id: 'multi-actor',
        projectId: projectId,
        typeId: 'nation',
        name: '海湾议会',
        summary: '同时经营外交、财政与情报。',
        values: const {},
        tags: const {},
        seat: const AgentSeat(
          mode: ControllerMode.aiAuto,
          providerProfileId: 'multi-profile',
          model: 'multi-model',
        ),
      ),
    );
    final adapter = _RecordedModelAdapter(
      id: 'multi-profile',
      response:
          '{"actions":['
          '{"actionType":"diplomacy","intent":"邀请邻国举行会谈",'
          '"arguments":[],"targetIds":[],"requestedResources":{},'
          '"visibility":"public"},'
          '{"actionType":"economy","intent":"调整港口税率",'
          '"arguments":[],"targetIds":[],"requestedResources":{},'
          '"visibility":"private"},'
          '{"actionType":"intelligence","intent":"调查走私网络",'
          '"arguments":[],"targetIds":[],"requestedResources":{},'
          '"visibility":"private"}'
          ']}',
      customHeaders: const {},
    );

    final result =
        await AgentTurnRunner(
          database: database,
          credentials: credentials,
          adapterBuilder:
              ({
                required preset,
                required profileId,
                required displayName,
                required baseUrl,
                required apiKey,
                required customHeaders,
              }) => adapter,
        ).runSeat(
          project: project,
          record: (await database.findEntity('multi-actor'))!,
          actionsPerSeat: 3,
        );

    expect(result.success, isTrue);
    expect(result.actionIds, hasLength(3));
    expect(result.actionId, result.actionIds.first);
    expect(
      adapter.requests.single.responseSchema?['properties'],
      contains('actions'),
    );
    expect(
      adapter.requests.single.messages.single.content,
      contains('必须给足 3 项'),
    );
    final pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    expect(pending, hasLength(3));
    expect(
      pending.map(actionFromRecord).map((action) => action.intent).toSet(),
      hasLength(3),
    );
  });

  test('AI action drops its own actor ID from negotiation targets', () async {
    await database.saveProviderProfile(
      id: 'self-target-provider',
      name: '自指测试模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://self-target.invalid/v1',
      defaultModel: 'self-target-model',
      credentialAlias: null,
      settings: settingsWithCustomHeaders(
        settings: const {'protocol': 'openAiCompatible'},
        references: const [],
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'self-target-actor',
        projectId: projectId,
        typeId: 'nation',
        name: '自指国',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(
          mode: ControllerMode.aiAssist,
          providerProfileId: 'self-target-provider',
          model: 'self-target-model',
        ),
      ),
    );
    final adapter = _RecordedModelAdapter(
      id: 'self-target-provider',
      response:
          '{"actionType":"trade","intent":"向自己提出并接受交易",'
          '"arguments":[],"targetIds":["self-target-actor"],'
          '"requestedResources":{},"visibility":"restricted"}',
      customHeaders: const {},
    );

    final result =
        await AgentTurnRunner(
          database: database,
          credentials: credentials,
          adapterBuilder:
              ({
                required preset,
                required profileId,
                required displayName,
                required baseUrl,
                required apiKey,
                required customHeaders,
              }) => adapter,
        ).runSeat(
          project: project,
          record: (await database.findEntity('self-target-actor'))!,
        );

    expect(result.success, isTrue);
    final pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    expect(actionFromRecord(pending.single).targetIds, isEmpty);
    expect(
      await database.loadInteractions(
        projectId: projectId,
        branchId: project.currentBranchId,
      ),
      isEmpty,
    );
    expect(adapter.requests, hasLength(1));
  });

  test('released seat resumes from its secret-safe handoff brief', () async {
    await database.saveEntityType(
      EntityTypeDefinition(
        id: 'person',
        projectId: projectId,
        name: '人物',
        icon: 'person',
        fields: const [],
      ),
    );
    await database.saveProviderProfile(
      id: 'primary',
      name: '主模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://primary.invalid/v1',
      defaultModel: 'primary-model',
      credentialAlias: null,
      settings: settingsWithCustomHeaders(
        settings: const {'protocol': 'openAiCompatible'},
        references: const [],
      ),
    );
    await database.saveEntity(
      WorldEntity(
        id: 'handoff-actor',
        projectId: projectId,
        typeId: 'person',
        name: '交接角色',
        summary: '',
        values: const {'status': 'ready'},
        tags: const {},
        seat: const AgentSeat(
          mode: ControllerMode.human,
          providerProfileId: 'primary',
          model: 'primary-model',
          goals: ['继续巡逻'],
        ),
      ),
    );
    await database.appendEvent(
      SimulationEvent(
        id: 'handoff-public-event',
        projectId: projectId,
        branchId: project.currentBranchId,
        sequence: 0,
        type: 'scene.result',
        truePayload: const {'creatorSecret': 'DO_NOT_SEND'},
        publicNarrative: '港口的钟声已经响起。',
        perceptionDeltas: const {},
        createdAt: DateTime.utc(2026, 4, 1),
      ),
    );
    await SimulationService(database).setSeatMode(
      record: (await database.findEntity('handoff-actor'))!,
      mode: ControllerMode.aiAssist,
    );
    final adapter = _RecordedModelAdapter(
      id: 'primary',
      response:
          '{"actionType":"patrol","intent":"继续巡逻",'
          '"arguments":[],"targetIds":[],"requestedResources":{},'
          '"visibility":"private"}',
      customHeaders: const {},
    );

    final result =
        await AgentTurnRunner(
          database: database,
          credentials: credentials,
          adapterBuilder:
              ({
                required preset,
                required profileId,
                required displayName,
                required baseUrl,
                required apiKey,
                required customHeaders,
              }) => adapter,
        ).runSeat(
          project: project,
          record: (await database.findEntity('handoff-actor'))!,
        );

    expect(result.success, isTrue);
    expect(adapter.requests, hasLength(1));
    final sentContext = adapter.requests.single.messages.single.content;
    expect(sentContext, contains('# 席位交接简报'));
    expect(sentContext, contains('港口的钟声已经响起'));
    expect(sentContext, isNot(contains('DO_NOT_SEND')));
  });
}

class _RecordedModelAdapter extends HttpModelProviderBase {
  _RecordedModelAdapter({
    required super.id,
    required this.response,
    required super.customHeaders,
  }) : super(displayName: id, baseUrl: 'https://invalid.example', apiKey: null);

  final String response;
  final List<ModelRequest> requests = [];

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true);

  @override
  ProviderProtocol get protocol => ProviderProtocol.openAiCompatible;

  @override
  Future<List<String>> listModels({String? requestId}) async => const [];

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    requests.add(request);
    yield ModelDelta(text: response, done: true);
  }
}
