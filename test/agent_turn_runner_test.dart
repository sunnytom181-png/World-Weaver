import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/http_adapters.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/models/provider_catalog.dart';
import 'package:world_weaver/src/models/provider_profile_secrets.dart';
import 'package:world_weaver/src/simulation/agent_turn_runner.dart';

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
  Future<List<String>> listModels() async => const [];

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    requests.add(request);
    yield ModelDelta(text: response, done: true);
  }
}
