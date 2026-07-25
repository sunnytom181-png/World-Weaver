import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/http_adapters.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/models/provider_catalog.dart';
import 'package:world_weaver/src/models/provider_runtime.dart';
import 'package:world_weaver/src/simulation/auto_run_controller.dart';
import 'package:world_weaver/src/simulation/model_request_coordinator.dart';
import 'package:world_weaver/src/simulation/simulation_coordinator.dart';

void main() {
  late AppDatabase database;
  late MemoryCredentialStore credentials;
  late String projectId;
  late ProjectRecord project;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    credentials = MemoryCredentialStore();
    projectId = await database.createProject(name: '自动运行世界');
    project = (await database.findProject(projectId))!;
    await database.saveProviderProfile(
      id: 'provider',
      name: '离线模型',
      providerKind: 'custom_openai',
      baseUrl: 'https://invalid.example/v1',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'openAiCompatible'},
    );
    await database.saveEntity(
      WorldEntity(
        id: 'actor',
        projectId: projectId,
        typeId: 'nation',
        name: '北境',
        summary: '自动席位',
        values: const {'initiative': 10},
        tags: const {},
        seat: const AgentSeat(
          mode: ControllerMode.aiAuto,
          providerProfileId: 'provider',
          model: 'test-model',
          maxOutputTokens: 20,
        ),
      ),
    );
  });

  tearDown(() => database.close());

  test('scene auto-run commits steps and reconciles reported usage', () async {
    await _savePrice(database);
    final runId = await SimulationCoordinator(database).createScene(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '边境会谈',
      participantIds: const ['actor'],
      stepLimit: 5,
    );
    final adapter = _AutoRunAdapter();
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(
        maxSteps: 2,
        maxTokens: 10000,
        maxConcurrent: 1,
        maxCostUsd: 1,
      ),
    );
    final session = await _waitForTerminal(database, projectId, autoRunId);

    expect(session.status, AutoRunStatus.completed.name);
    expect(session.stopReason, AutoRunStopReason.stepLimit.name);
    expect(session.completedSteps, 2);
    expect(session.inputTokens, 20);
    expect(session.outputTokens, 10);
    expect(session.totalTokens, 30);
    expect(session.costMicrousd, 40);
    expect(session.unknownCostCount, 0);
    expect(adapter.requests, 2);
    expect(
      simulationRunFromRecord(
        (await database.findSimulationRun(runId))!,
      ).currentStep,
      2,
    );
    final usages = await database.watchModelUsage(autoRunId).first;
    expect(usages, hasLength(2));
    expect(usages.every((usage) => !usage.estimated), isTrue);
    final pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
      simulationRunId: runId,
    );
    expect(pending, isEmpty);
    final snapshot = await database.exportProjectSnapshot(projectId);
    expect(snapshot.containsKey('modelPrices'), isFalse);
    expect(snapshot.containsKey('modelUsage'), isFalse);
    expect(snapshot.containsKey('autoRuns'), isFalse);
    controller.dispose();
  });

  test('strategic auto-run creates and completes bounded turns', () async {
    await _savePrice(database);
    final runId = await SimulationCoordinator(database).createStrategicTurn(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '春季回合',
      participantIds: const ['actor'],
      timeUnit: '月',
    );
    final adapter = _AutoRunAdapter();
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(
        maxSteps: 2,
        maxTokens: 10000,
        maxConcurrent: 1,
      ),
    );
    final session = await _waitForTerminal(database, projectId, autoRunId);

    expect(session.status, AutoRunStatus.completed.name);
    expect(session.completedSteps, 2);
    expect(adapter.requests, 2);
    final runs = await database.watchSimulationRuns(projectId).first;
    final strategic = runs
        .map(simulationRunFromRecord)
        .where((run) => run.scale == SimulationScale.strategic)
        .toList();
    expect(strategic, hasLength(2));
    expect(
      strategic.every((run) => run.status == SimulationRunStatus.completed),
      isTrue,
    );
    final history = await database.loadBranchHistory(project.currentBranchId);
    expect(
      history
          .where((event) => event.eventType == 'strategic.turn.committed')
          .length,
      2,
    );
    controller.dispose();
  });

  test('cost limit blocks an unpriced model before request dispatch', () async {
    final runId = await SimulationCoordinator(database).createScene(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '缺价场景',
      participantIds: const ['actor'],
    );
    final adapter = _AutoRunAdapter();
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(
        maxSteps: 1,
        maxTokens: 10000,
        maxConcurrent: 1,
        maxCostUsd: 0.01,
      ),
    );
    final session = await _waitForTerminal(database, projectId, autoRunId);

    expect(session.status, AutoRunStatus.stopped.name);
    expect(session.stopReason, AutoRunStopReason.unknownPrice.name);
    expect(session.totalTokens, 0);
    expect(adapter.requests, 0);
    controller.dispose();
  });

  test('token reservation blocks a call before request dispatch', () async {
    await _savePrice(database);
    final runId = await SimulationCoordinator(database).createScene(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '低预算场景',
      participantIds: const ['actor'],
    );
    final adapter = _AutoRunAdapter();
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(maxSteps: 1, maxTokens: 1, maxConcurrent: 1),
    );
    final session = await _waitForTerminal(database, projectId, autoRunId);

    expect(session.status, AutoRunStatus.stopped.name);
    expect(session.stopReason, AutoRunStopReason.tokenLimit.name);
    expect(session.totalTokens, 0);
    expect(adapter.requests, 0);
    controller.dispose();
  });

  test('pause cancels an in-flight draft and leaves no action', () async {
    await _savePrice(database);
    final runId = await SimulationCoordinator(database).createScene(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '可暂停场景',
      participantIds: const ['actor'],
    );
    final adapter = _AutoRunAdapter(blockUntilCancelled: true);
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(
        maxSteps: 1,
        maxTokens: 10000,
        maxConcurrent: 1,
      ),
    );
    await adapter.started.future.timeout(const Duration(seconds: 5));
    await controller.pause(autoRunId);
    final session = (await database.findAutoRun(autoRunId))!;

    expect(session.status, AutoRunStatus.paused.name);
    expect(session.stopReason, AutoRunStopReason.userPaused.name);
    expect(session.completedSteps, 0);
    expect(session.totalTokens, greaterThan(0));
    final pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
      simulationRunId: runId,
    );
    expect(pending, isEmpty);
    expect(adapter.cancelled, isTrue);
    controller.dispose();
  });

  test('central cancellation pauses an in-flight automatic run', () async {
    await _savePrice(database);
    final runId = await SimulationCoordinator(database).createScene(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '中央取消场景',
      participantIds: const ['actor'],
    );
    final adapter = _AutoRunAdapter(blockUntilCancelled: true);
    final requestCoordinator = ModelRequestCoordinator();
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      requestCoordinator: requestCoordinator,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(
        maxSteps: 1,
        maxTokens: 10000,
        maxConcurrent: 1,
      ),
    );
    await adapter.started.future.timeout(const Duration(seconds: 5));
    expect(requestCoordinator.activeOperations, hasLength(1));
    expect(requestCoordinator.cancelAll(), 1);
    final session = await _waitForTerminal(database, projectId, autoRunId);

    expect(session.status, AutoRunStatus.paused.name);
    expect(session.stopReason, AutoRunStopReason.userPaused.name);
    expect(adapter.cancelled, isTrue);
    for (
      var attempt = 0;
      attempt < 50 && requestCoordinator.activeOperations.isNotEmpty;
      attempt++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(requestCoordinator.activeOperations, isEmpty);
    controller.dispose();
    requestCoordinator.dispose();
  });

  test(
    'scene auto-run stops before an event lifecycle rule needs adjudication',
    () async {
      await database.saveRule(
        RuleDefinition(
          id: 'manual-event-rule',
          projectId: projectId,
          name: '事件后人工确认',
          trigger: RuleTrigger.eventCommitted,
          resolver: RuleResolver.human,
          conditions: const [],
          effects: const [],
        ),
      );
      final runId = await SimulationCoordinator(database).createScene(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '人工事件规则场景',
        participantIds: const ['actor'],
      );
      final adapter = _AutoRunAdapter();
      final controller = AutoRunController(
        database: database,
        credentials: credentials,
        adapterBuilder: _builderFor(adapter),
      );

      final autoRunId = await controller.start(
        projectId: projectId,
        simulationRunId: runId,
        policy: const AutoRunPolicy(
          maxSteps: 1,
          maxTokens: 10000,
          maxConcurrent: 1,
        ),
      );
      final session = await _waitForTerminal(database, projectId, autoRunId);

      expect(session.status, AutoRunStatus.stopped.name);
      expect(session.stopReason, AutoRunStopReason.needsAdjudication.name);
      expect(adapter.requests, 1);
      expect(
        await database.loadPendingActions(
          projectId: projectId,
          branchId: project.currentBranchId,
          simulationRunId: runId,
        ),
        hasLength(1),
      );
      controller.dispose();
    },
  );

  test('strategic auto-run stops before manual lifecycle rules', () async {
    await database.saveRule(
      RuleDefinition(
        id: 'manual-turn-rule',
        projectId: projectId,
        name: '回合结束人工确认',
        trigger: RuleTrigger.turnEnd,
        resolver: RuleResolver.aiSuggested,
        conditions: const [],
        effects: const [],
      ),
    );
    final runId = await SimulationCoordinator(database).createStrategicTurn(
      projectId: projectId,
      branchId: project.currentBranchId,
      title: '人工生命周期回合',
      participantIds: const ['actor'],
      timeUnit: '月',
    );
    final adapter = _AutoRunAdapter();
    final controller = AutoRunController(
      database: database,
      credentials: credentials,
      adapterBuilder: _builderFor(adapter),
    );

    final autoRunId = await controller.start(
      projectId: projectId,
      simulationRunId: runId,
      policy: const AutoRunPolicy(
        maxSteps: 1,
        maxTokens: 10000,
        maxConcurrent: 1,
      ),
    );
    final session = await _waitForTerminal(database, projectId, autoRunId);

    expect(session.status, AutoRunStatus.stopped.name);
    expect(session.stopReason, AutoRunStopReason.needsAdjudication.name);
    expect(adapter.requests, 0);
    controller.dispose();
  });

  test(
    'authorized fallback reserves and records both model attempts',
    () async {
      await _savePrice(database);
      await database.saveProviderProfile(
        id: 'fallback',
        name: '备用离线模型',
        providerKind: 'custom_openai',
        baseUrl: 'https://fallback.invalid/v1',
        defaultModel: 'fallback-model',
        credentialAlias: null,
        settings: const {'protocol': 'openAiCompatible'},
      );
      await database.saveModelPrice(
        providerProfileId: 'fallback',
        model: 'fallback-model',
        inputUsdPerMillion: 1,
        outputUsdPerMillion: 2,
      );
      final actor = entityFromRecord((await database.findEntity('actor'))!);
      await database.saveEntity(
        actor.copyWith(
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'provider',
            model: 'test-model',
            maxOutputTokens: 20,
            fallbackProviderProfileId: 'fallback',
            fallbackModel: 'fallback-model',
            fallbackEnabled: true,
          ),
        ),
      );
      final runId = await SimulationCoordinator(database).createScene(
        projectId: projectId,
        branchId: project.currentBranchId,
        title: '备用模型场景',
        participantIds: const ['actor'],
      );
      final primary = _AutoRunAdapter(response: 'invalid');
      final fallback = _AutoRunAdapter();
      final controller = AutoRunController(
        database: database,
        credentials: credentials,
        adapterBuilder: _builderForMap({
          'provider': primary,
          'fallback': fallback,
        }),
      );

      final autoRunId = await controller.start(
        projectId: projectId,
        simulationRunId: runId,
        policy: const AutoRunPolicy(
          maxSteps: 1,
          maxTokens: 10000,
          maxConcurrent: 1,
          maxCostUsd: 1,
        ),
      );
      final session = await _waitForTerminal(database, projectId, autoRunId);
      final usages = await database.watchModelUsage(autoRunId).first;

      expect(session.status, AutoRunStatus.completed.name);
      expect(primary.requests, 3);
      expect(fallback.requests, 1);
      expect(usages, hasLength(2));
      expect(usages.first.succeeded, isFalse);
      expect(usages.first.estimated, isTrue);
      expect(usages.last.fallback, isTrue);
      expect(usages.last.succeeded, isTrue);
      controller.dispose();
    },
  );
}

Future<void> _savePrice(AppDatabase database) {
  return database.saveModelPrice(
    providerProfileId: 'provider',
    model: 'test-model',
    inputUsdPerMillion: 1,
    outputUsdPerMillion: 2,
    sourceLabel: '离线测试',
  );
}

ModelAdapterBuilder _builderFor(_AutoRunAdapter adapter) {
  return ({
    required ProviderPreset preset,
    required String profileId,
    required String displayName,
    required String baseUrl,
    required String? apiKey,
    required Map<String, String> customHeaders,
  }) {
    return adapter;
  };
}

ModelAdapterBuilder _builderForMap(Map<String, _AutoRunAdapter> adapters) {
  return ({
    required ProviderPreset preset,
    required String profileId,
    required String displayName,
    required String baseUrl,
    required String? apiKey,
    required Map<String, String> customHeaders,
  }) {
    return adapters[profileId]!;
  };
}

Future<AutoRunRecord> _waitForTerminal(
  AppDatabase database,
  String projectId,
  String autoRunId,
) {
  return database
      .watchAutoRuns(projectId)
      .map((items) => items.firstWhere((item) => item.id == autoRunId))
      .firstWhere((item) => item.status != AutoRunStatus.running.name)
      .timeout(const Duration(seconds: 10));
}

class _AutoRunAdapter extends HttpModelProviderBase {
  _AutoRunAdapter({
    this.blockUntilCancelled = false,
    this.response =
        '{"actionType":"advance","intent":"向目标推进",'
        '"arguments":[],"targetIds":[],"requestedResources":{},'
        '"visibility":"private"}',
  }) : super(
         id: 'provider',
         displayName: '离线模型',
         baseUrl: 'https://invalid.example',
         apiKey: null,
       );

  final bool blockUntilCancelled;
  final String response;
  final Completer<void> started = Completer<void>();
  final Completer<void> _cancelGate = Completer<void>();
  int requests = 0;
  bool cancelled = false;

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true, usageReporting: true);

  @override
  ProviderProtocol get protocol => ProviderProtocol.openAiCompatible;

  @override
  Future<List<String>> listModels({String? requestId}) async => const [
    'test-model',
  ];

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    requests++;
    if (!started.isCompleted) started.complete();
    if (blockUntilCancelled) {
      await _cancelGate.future;
      if (cancelled) throw StateError('cancelled');
    }
    yield ModelDelta(
      text: response,
      done: true,
      usage: const ModelUsage(
        inputTokens: 10,
        outputTokens: 5,
        totalTokens: 15,
      ),
    );
  }

  @override
  void cancel(String requestId) {
    cancelled = true;
    if (!_cancelGate.isCompleted) _cancelGate.complete();
  }
}
