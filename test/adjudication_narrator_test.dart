import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/http_adapters.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/models/provider_catalog.dart';
import 'package:world_weaver/src/simulation/adjudication_narrator.dart';

void main() {
  late AppDatabase database;
  late MemoryCredentialStore credentials;
  late String projectId;
  late ProjectRecord project;
  late List<ActionProposal> actions;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    credentials = MemoryCredentialStore();
    projectId = await database.createProject(
      name: '群岛议会',
      description: '三个港口国家围绕航道和税权展开竞争。',
    );
    project = (await database.findProject(projectId))!;
    await database.saveProviderProfile(
      id: 'host-profile',
      name: '主持模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://host.invalid/v1',
      defaultModel: 'host-model',
      credentialAlias: null,
      settings: const {'protocol': 'openAiCompatible'},
    );
    for (final entity in const [
      WorldEntity(
        id: 'north',
        projectId: 'placeholder',
        typeId: 'nation',
        name: '北港同盟',
        summary: '控制北部航线。',
        values: {},
        tags: {},
        seat: AgentSeat(mode: ControllerMode.human),
      ),
      WorldEntity(
        id: 'south',
        projectId: 'placeholder',
        typeId: 'nation',
        name: '南湾议会',
        summary: '希望打破北港垄断。',
        values: {},
        tags: {},
        seat: AgentSeat(mode: ControllerMode.human),
      ),
    ]) {
      await database.saveEntity(
        WorldEntity(
          id: entity.id,
          projectId: projectId,
          typeId: entity.typeId,
          name: entity.name,
          summary: entity.summary,
          values: entity.values,
          tags: entity.tags,
          seat: entity.seat,
        ),
      );
    }
    actions = [
      ActionProposal(
        id: 'action-public',
        projectId: projectId,
        branchId: project.currentBranchId,
        actorId: 'north',
        actionType: '外交',
        intent: '公开邀请南湾议会谈判',
        arguments: const [],
        payload: const {},
        targetIds: const ['south'],
        requestedResources: const {},
        initiative: 2,
        visibility: VisibilityLevel.public,
        status: ActionStatus.awaitingApproval,
        createdAt: DateTime.utc(2026, 7, 26),
      ),
      ActionProposal(
        id: 'action-private',
        projectId: projectId,
        branchId: project.currentBranchId,
        actorId: 'south',
        actionType: '情报',
        intent: '秘密调查北港的航运账册',
        arguments: const [],
        payload: const {},
        targetIds: const ['north'],
        requestedResources: const {},
        initiative: 1,
        visibility: VisibilityLevel.private,
        status: ActionStatus.awaitingApproval,
        createdAt: DateTime.utc(2026, 7, 26, 0, 0, 1),
      ),
    ];
  });

  tearDown(() => database.close());

  test('AI host drafts every verdict but does not commit actions', () async {
    final adapter = _DraftAdapter(
      response:
          '{"summary":"谈判公开推进，暗线调查受到阻碍。","actions":['
          '{"actionId":"action-public","decision":"approve",'
          '"verdict":"邀请送达，但正式谈判需要双方继续投入政治资本。",'
          '"publicNarrative":"北港同盟向南湾议会发出会谈邀请。"},'
          '{"actionId":"action-private","decision":"reject",'
          '"verdict":"调查渠道尚未建立，贸然行动会暴露线人。",'
          '"publicNarrative":""}'
          ']}',
    );
    final narrator = AdjudicationNarrator(
      database: database,
      credentials: credentials,
      adapterBuilder:
          ({
            required ProviderPreset preset,
            required String profileId,
            required String displayName,
            required String baseUrl,
            required String? apiKey,
            required Map<String, String> customHeaders,
          }) => adapter,
    );

    final partials = <AdjudicationDraft>[];
    final draft = await narrator.generate(
      projectId: projectId,
      providerProfileId: 'host-profile',
      actions: actions,
      conflictActionIds: const {'action-private'},
      guidance: '秘密行动要保守处理。',
      onPartialDraft: (partial, completed, total) {
        expect(completed, 2);
        expect(total, 2);
        partials.add(partial);
      },
    );

    expect(draft.summary, contains('谈判公开推进'));
    expect(draft.actions, hasLength(2));
    expect(draft.actions.first.approved, isTrue);
    expect(draft.actions.last.approved, isFalse);
    expect(draft.actions.last.publicNarrative, isEmpty);
    expect(partials.single.actions, hasLength(2));
    expect(adapter.requests, hasLength(1));
    final request = adapter.requests.single;
    expect(request.systemPrompt, contains('不能替用户自动提交'));
    expect(request.systemPrompt, contains('不能把秘密行动写进公开叙事'));
    expect(request.messages.single.content, contains('群岛议会'));
    expect(request.messages.single.content, contains('action-private'));
    expect(request.messages.single.content, contains('秘密行动要保守处理'));
    expect(
      await database.loadBranchHistory(project.currentBranchId),
      isEmpty,
      reason: 'AI narrator must only return an editable draft.',
    );
  });

  test('draft is rejected when the model omits an action', () async {
    final adapter = _DraftAdapter(
      response:
          '{"summary":"不完整","actions":['
          '{"actionId":"action-public","decision":"approve",'
          '"verdict":"通过。","publicNarrative":"公开。"}'
          ']}',
    );
    final narrator = AdjudicationNarrator(
      database: database,
      credentials: credentials,
      adapterBuilder:
          ({
            required ProviderPreset preset,
            required String profileId,
            required String displayName,
            required String baseUrl,
            required String? apiKey,
            required Map<String, String> customHeaders,
          }) => adapter,
    );

    await expectLater(
      narrator.generate(
        projectId: projectId,
        providerProfileId: 'host-profile',
        actions: actions,
      ),
      throwsFormatException,
    );
  });

  test('short immersive verdict is retained without a length retry', () async {
    await database.updateProjectSettings(
      projectId: projectId,
      settings: const {'gameType': 'strategy', 'narrativeDensity': 'immersive'},
    );
    final adapter = _DraftAdapter(
      response:
          '{"summary":"简短裁定","actions":['
          '{"actionId":"action-public","decision":"approve",'
          '"verdict":"邀请已经送达，双方同意继续接触。",'
          '"publicNarrative":"北港同盟发出了邀请。"}'
          ']}',
    );
    final narrator = AdjudicationNarrator(
      database: database,
      credentials: credentials,
      adapterBuilder:
          ({
            required ProviderPreset preset,
            required String profileId,
            required String displayName,
            required String baseUrl,
            required String? apiKey,
            required Map<String, String> customHeaders,
          }) => adapter,
    );

    final draft = await narrator.generate(
      projectId: projectId,
      providerProfileId: 'host-profile',
      actions: [actions.first],
    );

    expect(draft.actions, hasLength(1));
    expect(draft.actions.single.verdict, contains('双方同意继续接触'));
    expect(draft.summary, contains('内容已保留'));
    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.systemPrompt, contains('1400–1650'));
    expect(adapter.requests.single.systemPrompt, contains('先完整写好 verdict'));
  });
}

class _DraftAdapter extends HttpModelProviderBase {
  _DraftAdapter({required this.response})
    : super(
        id: 'host-profile',
        displayName: '主持模型',
        baseUrl: 'https://host.invalid/v1',
        apiKey: null,
        customHeaders: const {},
      );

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
