import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/simulation/social_simulation_service.dart';

void main() {
  test(
    'AI may create one story-driven group with only visible actors',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(
        name: '外交测试',
        gameType: GameType.strategy,
      );
      final project = (await database.findProject(projectId))!;
      final governmentType = (await database.loadEntityTypes(
        projectId,
      )).singleWhere((type) => type.name == '政权');
      await database.saveProviderProfile(
        id: 'social-model',
        name: '社交模型',
        providerKind: 'ollama',
        baseUrl: 'http://localhost',
        defaultModel: 'test-model',
        credentialAlias: null,
        settings: const {'protocol': 'ollamaChat'},
      );
      const firstId = 'east';
      const secondId = 'west';
      await database.commitEntityChange(
        WorldEntity(
          id: firstId,
          projectId: projectId,
          typeId: governmentType.id,
          name: '东方共和国',
          summary: '希望进行内部协调。',
          values: const {},
          tags: const {},
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'social-model',
            model: 'test-model',
          ),
          playPolicy: const ActorPlayPolicy(
            participation: ActorParticipation.participant,
            confirmedByHost: true,
          ),
        ),
        eventType: 'entity.created',
      );
      await database.commitEntityChange(
        WorldEntity(
          id: secondId,
          projectId: projectId,
          typeId: governmentType.id,
          name: '西方共和国',
          summary: '可以被邀请。',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
          playPolicy: const ActorPlayPolicy(
            participation: ActorParticipation.participant,
            confirmedByHost: true,
          ),
        ),
        eventType: 'entity.created',
      );

      final result = await SocialSimulationService(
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
            }) => _SocialAdapter(secondId),
      ).generatePublicDiscussion(projectId: projectId, ambient: true);

      expect(result.createdChannels, 1);
      expect(result.createdMessages, 1);
      final channels = await database.loadChatChannels(
        projectId: projectId,
        branchId: project.currentBranchId,
      );
      final group = channels.singleWhere(
        (channel) => channel.kind == ChatChannelKind.group.name,
      );
      expect(group.title, '临时协调群');
      expect(group.memberIdsJson, contains(firstId));
      expect(group.memberIdsJson, contains(secondId));
      final messages = await database.watchChatMessages(group.id).first;
      expect(messages.single.senderId, firstId);
      expect(messages.single.visibility, VisibilityLevel.restricted.name);

      final playerMessageId = await database.saveChatMessage(
        projectId: projectId,
        branchId: project.currentBranchId,
        channelId: group.id,
        senderId: secondId,
        body: '你说的后续安排具体是指什么？',
        visibility: VisibilityLevel.restricted,
      );
      final replyResult =
          await SocialSimulationService(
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
                }) => _SocialAdapter(secondId),
          ).generateRepliesToMessage(
            projectId: projectId,
            channelId: group.id,
            sourceMessageId: playerMessageId,
          );

      expect(replyResult.consideredActors, 1);
      expect(replyResult.createdMessages, 1);
      final conversation = await database.loadChatMessages(group.id);
      expect(
        conversation.any(
          (message) =>
              message.senderId == firstId &&
              message.body == '我是说先核对彼此的条件，再决定是否继续合作。',
        ),
        isTrue,
      );
    },
  );

  test('group replies form a bounded sequential AI conversation', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: '连续对话测试',
      gameType: GameType.strategy,
    );
    final project = (await database.findProject(projectId))!;
    final governmentType = (await database.loadEntityTypes(
      projectId,
    )).singleWhere((type) => type.name == '政权');
    await database.saveProviderProfile(
      id: 'conversation-model',
      name: '连续对话模型',
      providerKind: 'ollama',
      baseUrl: 'http://localhost',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );

    Future<void> saveActor(
      String id,
      String name, {
      required ControllerMode mode,
    }) {
      return database.commitEntityChange(
        WorldEntity(
          id: id,
          projectId: projectId,
          typeId: governmentType.id,
          name: name,
          summary: '$name的公开背景。',
          values: const {},
          tags: const {},
          seat: AgentSeat(
            mode: mode,
            providerProfileId: mode == ControllerMode.human
                ? null
                : 'conversation-model',
            model: mode == ControllerMode.human ? null : 'test-model',
          ),
          playPolicy: const ActorPlayPolicy(
            participation: ActorParticipation.participant,
            confirmedByHost: true,
          ),
        ),
        eventType: 'entity.created',
      );
    }

    await saveActor('player', '西德', mode: ControllerMode.human);
    await saveActor('france', '法国', mode: ControllerMode.aiAuto);
    await saveActor('italy', '意大利', mode: ControllerMode.aiAuto);
    await saveActor('outsider', '频道外国家', mode: ControllerMode.aiAuto);
    final channelId = await database.createChatChannel(
      projectId: projectId,
      branchId: project.currentBranchId,
      kind: ChatChannelKind.group,
      title: '欧洲协调群',
      memberIds: const ['player', 'france', 'italy'],
    );
    final sourceMessageId = await database.saveChatMessage(
      projectId: projectId,
      branchId: project.currentBranchId,
      channelId: channelId,
      senderId: 'player',
      body: '各位觉得我们下一步应该怎么协调？',
      visibility: VisibilityLevel.restricted,
    );
    final adapter = _SequentialConversationAdapter();
    final result =
        await SocialSimulationService(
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
        ).generateRepliesToMessage(
          projectId: projectId,
          channelId: channelId,
          sourceMessageId: sourceMessageId,
        );

    expect(result.consideredActors, 2);
    expect(result.createdMessages, 2);
    expect(adapter.callCount, 2);
    expect(adapter.secondRequestSawFirstReply, isTrue);
    final messages = await database.loadChatMessages(channelId);
    expect(
      messages.map((message) => message.body),
      containsAllInOrder([
        '各位觉得我们下一步应该怎么协调？',
        '第一位先回应：应当先交换各自关切，再确定议程。',
        '第二位接着回应：同意先列议程，但能源问题必须优先。',
      ]),
    );
  });

  test('ambient AI chat reads the previous AI line before speaking', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: '环境接话测试',
      gameType: GameType.strategy,
    );
    final project = (await database.findProject(projectId))!;
    final governmentType = (await database.loadEntityTypes(
      projectId,
    )).singleWhere((type) => type.name == '政权');
    await database.saveProviderProfile(
      id: 'ambient-model',
      name: '环境对话模型',
      providerKind: 'ollama',
      baseUrl: 'http://localhost',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );
    for (final entry in const [('a', '甲国'), ('b', '乙国')]) {
      await database.commitEntityChange(
        WorldEntity(
          id: entry.$1,
          projectId: projectId,
          typeId: governmentType.id,
          name: entry.$2,
          summary: '${entry.$2}的公开背景。',
          values: const {},
          tags: const {},
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'ambient-model',
            model: 'test-model',
          ),
          playPolicy: const ActorPlayPolicy(
            participation: ActorParticipation.participant,
            confirmedByHost: true,
          ),
        ),
        eventType: 'entity.created',
      );
    }
    final adapter = _SequentialAmbientAdapter();
    final result = await SocialSimulationService(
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
    ).generatePublicDiscussion(projectId: projectId, ambient: true);

    expect(result.invitedActors, 2);
    expect(result.createdMessages, 2);
    expect(adapter.secondRequestSawFirstReply, isTrue);
    final lobby =
        (await database.loadChatChannels(
          projectId: projectId,
          branchId: project.currentBranchId,
        )).singleWhere(
          (channel) => channel.kind == ChatChannelKind.publicLobby.name,
        );
    final messages = await database.loadChatMessages(lobby.id);
    expect(
      messages.map((message) => message.body),
      containsAllInOrder(['甲方先说：最近的局势值得我们重新谈谈合作。', '乙方接话：可以谈，但先把彼此的底线说清楚。']),
    );
  });
}

class _SocialAdapter implements ModelProviderAdapter {
  _SocialAdapter(this.inviteeId);

  final String inviteeId;
  int replyCalls = 0;

  @override
  String get id => 'social-test';
  @override
  String get displayName => 'Social test';
  @override
  ProviderProtocol get protocol => ProviderProtocol.ollamaChat;
  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true);
  @override
  void cancel(String requestId) {}
  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async =>
      const ModelUsage();
  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    final properties =
        request.responseSchema?['properties'] as Map<Object?, Object?>?;
    final createsChannel = properties?.containsKey('channel') == true;
    if (createsChannel) {
      expect(request.messages.single.content, contains(inviteeId));
    } else {
      replyCalls += 1;
      expect(request.messages.single.content, contains('后续安排具体是指什么'));
      expect(request.systemPrompt, contains('直接回应上一位发言者'));
      if (replyCalls == 1) {
        return const StructuredModelResult(
          value: {'message': 'Hello'},
          rawText: '{}',
          repairAttempts: 0,
        );
      }
      expect(request.systemPrompt, contains('测试占位文字'));
    }
    return StructuredModelResult(
      value: createsChannel
          ? {
              'message': '我们换个地方谈谈后续安排。',
              'channel': {
                'action': 'group',
                'title': '临时协调群',
                'inviteeIds': [inviteeId],
              },
            }
          : {'message': '我是说先核对彼此的条件，再决定是否继续合作。'},
      rawText: '{}',
      repairAttempts: 0,
    );
  }

  @override
  Future<List<String>> listModels({String? requestId}) async => const [];
  @override
  Stream<ModelDelta> streamText(ModelRequest request) => const Stream.empty();
  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) async =>
      const ProviderConnectionResult(success: true, message: 'ok');
}

class _SequentialConversationAdapter implements ModelProviderAdapter {
  int callCount = 0;
  bool secondRequestSawFirstReply = false;

  @override
  String get id => 'sequential-social-test';
  @override
  String get displayName => 'Sequential social test';
  @override
  ProviderProtocol get protocol => ProviderProtocol.ollamaChat;
  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true);
  @override
  void cancel(String requestId) {}
  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async =>
      const ModelUsage();
  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    callCount += 1;
    if (callCount == 1) {
      expect(request.messages.single.content, contains('下一步应该怎么协调'));
      return const StructuredModelResult(
        value: {
          'message': '第一位先回应：应当先交换各自关切，再确定议程。',
          'continueConversation': true,
        },
        rawText: '{}',
        repairAttempts: 0,
      );
    }
    secondRequestSawFirstReply = request.messages.single.content.contains(
      '第一位先回应：应当先交换各自关切，再确定议程。',
    );
    return const StructuredModelResult(
      value: {
        'message': '第二位接着回应：同意先列议程，但能源问题必须优先。',
        'continueConversation': false,
      },
      rawText: '{}',
      repairAttempts: 0,
    );
  }

  @override
  Future<List<String>> listModels({String? requestId}) async => const [];
  @override
  Stream<ModelDelta> streamText(ModelRequest request) => const Stream.empty();
  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) async =>
      const ProviderConnectionResult(success: true, message: 'ok');
}

class _SequentialAmbientAdapter implements ModelProviderAdapter {
  int callCount = 0;
  bool secondRequestSawFirstReply = false;

  @override
  String get id => 'sequential-ambient-test';
  @override
  String get displayName => 'Sequential ambient test';
  @override
  ProviderProtocol get protocol => ProviderProtocol.ollamaChat;
  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true);
  @override
  void cancel(String requestId) {}
  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async =>
      const ModelUsage();
  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    callCount += 1;
    if (callCount == 1) {
      return const StructuredModelResult(
        value: {
          'message': '甲方先说：最近的局势值得我们重新谈谈合作。',
          'continueConversation': true,
          'channel': {'action': 'none', 'title': '', 'inviteeIds': <String>[]},
        },
        rawText: '{}',
        repairAttempts: 0,
      );
    }
    secondRequestSawFirstReply = request.messages.single.content.contains(
      '甲方先说：最近的局势值得我们重新谈谈合作。',
    );
    return const StructuredModelResult(
      value: {
        'message': '乙方接话：可以谈，但先把彼此的底线说清楚。',
        'continueConversation': false,
        'channel': {'action': 'none', 'title': '', 'inviteeIds': <String>[]},
      },
      rawText: '{}',
      repairAttempts: 0,
    );
  }

  @override
  Future<List<String>> listModels({String? requestId}) async => const [];
  @override
  Stream<ModelDelta> streamText(ModelRequest request) => const Stream.empty();
  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) async =>
      const ProviderConnectionResult(success: true, message: 'ok');
}
