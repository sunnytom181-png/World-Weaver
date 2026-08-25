import 'dart:async';
import 'dart:math' as math;

import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/adapter_factory.dart';
import '../models/credential_store.dart';
import '../models/model_failover.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import 'actor_participation_policy.dart';
import 'actor_view_service.dart';
import 'context_builder.dart';
import 'long_term_memory_service.dart';
import 'model_call_budget.dart';

class AgentTurnResult {
  const AgentTurnResult({
    required this.entityId,
    required this.entityName,
    required this.success,
    required this.message,
    this.actionId,
    this.actionIds = const [],
    this.budgetStopReason,
    this.cancelled = false,
    this.qualityWarningCount = 0,
    this.proposals = const [],
  });

  final String entityId;
  final String entityName;
  final bool success;
  final String message;
  final String? actionId;
  final List<String> actionIds;
  final ModelBudgetStopReason? budgetStopReason;
  final bool cancelled;
  final int qualityWarningCount;
  final List<ActionProposal> proposals;
}

class AgentTurnProgress {
  const AgentTurnProgress({
    required this.completed,
    required this.total,
    required this.failed,
    required this.warningCount,
    required this.activeNames,
    this.lastCompletedName,
  });

  final int completed;
  final int total;
  final int failed;
  final int warningCount;
  final List<String> activeNames;
  final String? lastCompletedName;
}

class AgentTurnRunner {
  AgentTurnRunner({
    required this.database,
    required this.credentials,
    this.adapterBuilder = ModelAdapterFactory.create,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final ModelAdapterBuilder adapterBuilder;
  final Uuid _uuid;
  final ContextBuilder _contextBuilder = const ContextBuilder();

  Future<List<AgentTurnResult>> runEligibleSeats({
    required String projectId,
    int maxConcurrent = 3,
    String? simulationRunId,
    int? maxActions,
    int actionsPerSeat = 1,
    bool includeAssist = true,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
    void Function(AgentTurnProgress progress)? onProgress,
  }) async {
    if (maxConcurrent < 1 || maxConcurrent > 5) {
      throw ArgumentError.value(
        maxConcurrent,
        'maxConcurrent',
        '并发上限必须在 1–5 之间',
      );
    }
    if (maxActions != null && maxActions < 1) {
      return const [];
    }
    if (actionsPerSeat < 1 || actionsPerSeat > 5) {
      throw ArgumentError.value(
        actionsPerSeat,
        'actionsPerSeat',
        '每个席位每轮行动数必须在 1–5 之间',
      );
    }
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    SimulationRun? run;
    if (simulationRunId != null) {
      final runRecord = await database.findSimulationRun(simulationRunId);
      if (runRecord == null ||
          runRecord.projectId != projectId ||
          runRecord.branchId != project.currentBranchId) {
        throw StateError('当前推演不存在或不属于当前历史分支');
      }
      run = simulationRunFromRecord(runRecord);
    }
    final records = await database.loadEntities(projectId);
    final typeRecords = await database.loadEntityTypes(projectId);
    final typeNames = {for (final type in typeRecords) type.id: type.name};
    final preferences = WorldPreferences.fromSettings(
      decodeJsonMap(project.settingsJson),
    );
    final eligible = records
        .where((record) {
          final entity = entityFromRecord(record);
          final seat = entity.seat;
          return (seat.mode == ControllerMode.aiAuto ||
                  (includeAssist && seat.mode == ControllerMode.aiAssist)) &&
              _participates(
                entity,
                typeNames[entity.typeId] ?? '',
                preferences.gameType,
              ) &&
              seat.providerProfileId != null &&
              seat.model != null &&
              (run == null ||
                  run.participantIds.isEmpty ||
                  run.participantIds.contains(entity.id));
        })
        .take(maxActions ?? records.length)
        .toList(growable: false);

    final results = <AgentTurnResult>[];
    var completed = 0;
    var failed = 0;
    var warningCount = 0;
    final activeNames = <String>{};
    void emitProgress({String? lastCompletedName}) {
      onProgress?.call(
        AgentTurnProgress(
          completed: completed,
          total: eligible.length,
          failed: failed,
          warningCount: warningCount,
          activeNames: List.unmodifiable(activeNames),
          lastCompletedName: lastCompletedName,
        ),
      );
    }

    emitProgress();
    for (var index = 0; index < eligible.length; index += maxConcurrent) {
      cancellation?.throwIfCancelled();
      final end = (index + maxConcurrent).clamp(0, eligible.length);
      final batch = eligible.sublist(index, end);
      results.addAll(
        await Future.wait(
          batch.map((record) async {
            final name = record.name;
            activeNames.add(name);
            emitProgress();
            final result = await runSeat(
              project: project,
              record: record,
              simulationRunId: simulationRunId,
              actionsPerSeat: actionsPerSeat,
              budget: budget,
              cancellation: cancellation,
            );
            activeNames.remove(name);
            completed += 1;
            if (!result.success) failed += 1;
            warningCount += result.qualityWarningCount;
            emitProgress(lastCompletedName: name);
            return result;
          }),
        ),
      );
    }
    return results;
  }

  Future<AgentTurnResult> runSeat({
    required ProjectRecord project,
    required WorldEntityRecord record,
    String? simulationRunId,
    int actionsPerSeat = 1,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
    bool persistActions = true,
  }) async {
    if (actionsPerSeat < 1 || actionsPerSeat > 5) {
      throw ArgumentError.value(
        actionsPerSeat,
        'actionsPerSeat',
        '每个席位每轮行动数必须在 1–5 之间',
      );
    }
    final actor = entityFromRecord(record);
    try {
      cancellation?.throwIfCancelled();
      final projectSettings = decodeJsonMap(project.settingsJson);
      final preferences = WorldPreferences.fromSettings(projectSettings);
      if (simulationRunId != null) {
        final typeName =
            (await database.loadEntityTypes(
              project.id,
            )).where((type) => type.id == actor.typeId).firstOrNull?.name ??
            '';
        if (!isEligibleSimulationParticipant(
          entity: actor,
          typeName: typeName,
          gameType: preferences.gameType,
        )) {
          throw StateError('该实体在当前文游模式下不能作为行动者');
        }
      }
      final profileId = actor.seat.providerProfileId;
      final model = actor.seat.model;
      if (profileId == null || model == null || model.isEmpty) {
        throw StateError('席位尚未分配模型');
      }
      final profile = await database.findProviderProfile(profileId);
      if (profile == null) throw StateError('模型配置已不存在');
      final primaryRuntime = await resolveProviderRuntime(
        profile: profile,
        credentials: credentials,
        adapterBuilder: adapterBuilder,
      );
      final actorView = await ActorViewService(
        database,
      ).build(projectId: project.id, actorId: actor.id, recentEventLimit: 20);
      final longTermSummaries = await LongTermMemoryService(database).retrieve(
        projectId: project.id,
        branchId: project.currentBranchId,
        query: [
          actor.name,
          actor.summary,
          ...actor.tags,
          ...actor.seat.goals,
        ].join(' '),
      );
      final latestHandoff = await LongTermMemoryService(database).latestHandoff(
        projectId: project.id,
        branchId: project.currentBranchId,
        actorId: actor.id,
      );
      final context = _contextBuilder.build(
        actor: actor,
        perspective: PerspectiveMode.immersive,
        canonExcerpts: actorView.canonExcerpts,
        knowledge: actorView.knowledge,
        recentEvents: actorView.recentEvents,
        visibleRelations: actorView.relations,
        visibleEntities: actorView.entities,
        longTermSummaries: [?latestHandoff, ...longTermSummaries],
      );
      final immersive =
          preferences.narrativeDensity == NarrativeDensity.immersive;
      final english = projectSettings['contentLanguage'] == 'en';
      int narrativeLength(String value) => english
          ? RegExp(r"\b[\w'-]+\b").allMatches(value).length
          : value.trim().runes.length;
      final minimumActionLength = english ? 700 : 1000;
      final maximumActionLength = english ? 1000 : 1400;
      final request = ModelRequest(
        requestId: _uuid.v4(),
        model: model,
        systemPrompt: context.systemPrompt,
        messages: [
          ModelMessage(
            role: ModelRole.user,
            content:
                '${context.context}\n\n'
                '${_actionRequestInstruction(actionsPerSeat, immersive: immersive, english: english)}',
          ),
        ],
        temperature: actor.seat.temperature,
        maxOutputTokens: immersive
            ? math.max(actor.seat.maxOutputTokens, 2400 * actionsPerSeat + 800)
            : actor.seat.maxOutputTokens,
        responseSchema: actionsPerSeat == 1
            ? context.allowedActionSchema
            : _multiActionSchema(
                context.allowedActionSchema,
                actionsPerSeat: actionsPerSeat,
              ),
      );
      StructuredModelResult structuredResult;
      var usedFallback = false;
      try {
        structuredResult = await _invokeStructured(
          project: project,
          profile: profile,
          adapter: primaryRuntime.adapter,
          model: model,
          request: request,
          simulationRunId: simulationRunId,
          fallback: false,
          budget: budget,
          cancellation: cancellation,
        );
      } on ModelBudgetException {
        rethrow;
      } on AgentTurnCancelled {
        rethrow;
      } on Object catch (primaryError) {
        final canFallback =
            actor.seat.fallbackEnabled &&
            fallbackEligibleFailureKinds.contains(
              classifyModelFailure(primaryError),
            );
        if (!canFallback) rethrow;
        try {
          structuredResult = await _runFallback(
            project: project,
            actor: actor,
            request: request,
            simulationRunId: simulationRunId,
            budget: budget,
            cancellation: cancellation,
          );
          usedFallback = true;
        } on ModelBudgetException {
          rethrow;
        } on AgentTurnCancelled {
          rethrow;
        } on Object catch (fallbackError) {
          throw ModelFailoverException(
            primaryError: primaryError,
            fallbackError: fallbackError,
          );
        }
      }
      final json = structuredResult.value;
      cancellation?.throwIfCancelled();
      final actionJsons = _actionJsons(json, actionsPerSeat: actionsPerSeat);
      final lengthWarnings = <int, String>{};
      if (immersive) {
        final unit = english ? 'English words' : '个中文字符';
        final finalLengths = actionJsons
            .map((action) => narrativeLength(action['intent'] as String? ?? ''))
            .toList(growable: false);
        for (var index = 0; index < finalLengths.length; index++) {
          final length = finalLengths[index];
          if (length < minimumActionLength || length > maximumActionLength) {
            lengthWarnings[index] =
                '篇幅为 $length $unit，未达到沉浸目标 '
                '$minimumActionLength–$maximumActionLength $unit；内容已保留，可在裁定前审阅。';
          }
        }
      }
      final createdAt = DateTime.now().toUtc();
      final actions = [
        for (var index = 0; index < actionJsons.length; index++)
          _actionFromJson(
            actionJsons[index],
            id: _uuid.v4(),
            project: project,
            simulationRunId: simulationRunId,
            actorId: actor.id,
            createdAt: createdAt.add(Duration(microseconds: index)),
            qualityWarning: lengthWarnings[index],
          ),
      ];
      for (final action in actions) {
        _validateControlBoundary(actor, action);
      }
      final latestProject = await database.findProject(project.id);
      if (latestProject == null ||
          latestProject.currentBranchId != project.currentBranchId) {
        throw StateError('模型生成期间历史分支已切换，行动提案未提交');
      }
      if (simulationRunId != null) {
        final latestRunRecord = await database.findSimulationRun(
          simulationRunId,
        );
        if (latestRunRecord == null) {
          throw StateError('模型生成期间推演已结束，行动提案未提交');
        }
        final latestRun = simulationRunFromRecord(latestRunRecord);
        final acceptsAction = latestRun.scale == SimulationScale.scene
            ? latestRun.status == SimulationRunStatus.active
            : latestRun.status == SimulationRunStatus.collecting;
        if (!acceptsAction) {
          throw StateError('模型生成期间推演已暂停或结束，行动提案未提交');
        }
      }
      cancellation?.throwIfCancelled();
      if (persistActions) {
        final interactionJobs =
            <({String interactionId, ActionProposal action})>[];
        await database.transaction(() async {
          await database.saveActionProposals(actions);
          for (final action in actions) {
            final interactionKind = _interactionKind(action);
            if (interactionKind == null || action.targetIds.isEmpty) continue;
            final interactionId = await database.createInteraction(
              projectId: action.projectId,
              branchId: action.branchId,
              simulationRunId: action.simulationRunId,
              sourceActionId: action.id,
              initiatorId: action.actorId,
              targetIds: action.targetIds,
              kind: interactionKind,
              request: {
                'body': action.intent,
                'arguments': action.arguments,
                'requestedResources': action.requestedResources,
              },
              visibility: action.visibility == VisibilityLevel.public
                  ? VisibilityLevel.public
                  : VisibilityLevel.restricted,
            );
            interactionJobs.add((interactionId: interactionId, action: action));
          }
        });
        await _collectAiInteractionResponses(
          project: project,
          jobs: interactionJobs,
          cancellation: cancellation,
        );
      }
      final actionIds = actions
          .map((action) => action.id)
          .toList(growable: false);
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: true,
        message: usedFallback
            ? '主模型失败，已按预先授权使用备用模型${persistActions ? '提交' : '生成'} '
                  '${actions.length} 项行动${persistActions ? '提案' : '建议'}'
                  '${lengthWarnings.isEmpty ? '' : '（${lengthWarnings.length} 项篇幅不足，已保留）'}'
            : '已${persistActions ? '提交' : '生成'} ${actions.length} 项行动'
                  '${persistActions ? '提案' : '建议'}'
                  '${lengthWarnings.isEmpty ? '' : '（${lengthWarnings.length} 项篇幅不足，已保留）'}',
        actionId: actionIds.first,
        actionIds: actionIds,
        qualityWarningCount: lengthWarnings.length,
        proposals: actions,
      );
    } on ModelBudgetException catch (error) {
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: false,
        message: error.message,
        budgetStopReason: error.reason,
      );
    } on AgentTurnCancelled {
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: false,
        message: '自动运行已暂停',
        cancelled: true,
      );
    } on Object catch (error) {
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: false,
        message: error.toString(),
      );
    }
  }

  String _actionRequestInstruction(
    int actionsPerSeat, {
    required bool immersive,
    required bool english,
  }) {
    final densityInstruction = immersive
        ? english
              ? 'Target 850–950 substantive English words for each action so '
                    'the final result remains within the accepted 700–1000-word range. '
                    'Write five developed paragraphs covering purpose and judgment, '
                    'execution, resources and coordination, risks and contingencies, '
                    'then expected reactions and follow-up. Do not return an outline.'
              : '每项行动以 1150–1300 个中文字符为首轮写作目标，最终允许范围为 '
                    '1000–1400 个中文字符。请把 intent 写成五段连续、可以直接交给主持人阅读的正文：'
                    '第一段交代目标、局势判断与理由，约 180–220 字；'
                    '第二段写执行顺序、地点、时间和责任方，约 380–450 字；'
                    '第三段写人员、资金、物资、情报与协同，约 220–280 字；'
                    '第四段写暴露风险、失败条件和至少两套预案，约 220–280 字；'
                    '第五段写对其他参演者的预判、公开口径与后续安排，约 180–220 字。'
                    '不要只列提纲，不要用短句堆砌，也不要提前宣称行动成功。'
                    '先完整写好 intent，再封装进 JSON；JSON 转义时不得删节正文。'
                    'arguments 只列关键依据，不能分走 intent 的正文。'
        : english
        ? 'Keep each action concise and concrete.'
        : '每项行动保持在 120–250 个中文字符，具体而不空泛。';
    if (actionsPerSeat == 1) {
      return '$densityInstruction\n'
          '现在请基于自己的目标提交这一回合最重要的一项行动。';
    }
    return '$densityInstruction\n'
        '现在请基于自己的目标提交 $actionsPerSeat 项彼此不同、可以同时推进的行动。'
        '第一项应是本轮主行动，其余行动应分别承担外交、情报、资源、舆论、支援或应变等不同作用；'
        '不要把同一件事换句话重复，也不要宣称行动已经成功。'
        '按 actions 数组返回，必须给足 $actionsPerSeat 项。';
  }

  bool _participates(WorldEntity entity, String typeName, GameType gameType) {
    return isEligibleSimulationParticipant(
      entity: entity,
      typeName: typeName,
      gameType: gameType,
    );
  }

  void _validateControlBoundary(WorldEntity actor, ActionProposal action) {
    final principalId = actor.playPolicy.principalId;
    if (!actor.playPolicy.blocksBetrayal ||
        principalId == null ||
        !action.targetIds.contains(principalId)) {
      return;
    }
    final text = '${action.actionType} ${action.intent}'.toLowerCase();
    const hostileMarkers = [
      '背叛',
      '叛变',
      '夺权',
      '政变',
      '推翻',
      '攻击',
      '刺杀',
      'betray',
      'defect',
      'coup',
      'overthrow',
      'attack',
      'assassinate',
    ];
    if (hostileMarkers.any(text.contains)) {
      throw const FormatException('行动违反了主持确认的绝对忠诚/共享控制边界');
    }
  }

  InteractionKind? _interactionKind(ActionProposal action) {
    final text = '${action.actionType} ${action.intent}'.toLowerCase();
    if (text.contains('交易') ||
        text.contains('贸易') ||
        text.contains('购买') ||
        text.contains('出售') ||
        text.contains('trade')) {
      return InteractionKind.trade;
    }
    if (text.contains('结盟') ||
        text.contains('同盟') ||
        text.contains('联盟') ||
        text.contains('alliance')) {
      return InteractionKind.alliance;
    }
    if (text.contains('支援') ||
        text.contains('援助') ||
        text.contains('support')) {
      return InteractionKind.support;
    }
    if (text.contains('邀请') || text.contains('invitation')) {
      return InteractionKind.invitation;
    }
    if (text.contains('谈判') ||
        text.contains('协商') ||
        text.contains('交涉') ||
        text.contains('negotiat')) {
      return InteractionKind.negotiation;
    }
    return null;
  }

  Future<void> _collectAiInteractionResponses({
    required ProjectRecord project,
    required List<({String interactionId, ActionProposal action})> jobs,
    AgentTurnCancellation? cancellation,
  }) async {
    final tasks =
        <({String interactionId, ActionProposal action, String targetId})>[
          for (final job in jobs)
            for (final targetId in job.action.targetIds)
              (
                interactionId: job.interactionId,
                action: job.action,
                targetId: targetId,
              ),
        ];
    var cursor = 0;
    Future<void> worker() async {
      while (true) {
        final index = cursor++;
        if (index >= tasks.length) return;
        cancellation?.throwIfCancelled();
        final task = tasks[index];
        final targetRecord = await database.findEntity(task.targetId);
        if (targetRecord == null) continue;
        final target = entityFromRecord(targetRecord);
        if (!{
              ControllerMode.aiAuto,
              ControllerMode.aiAssist,
            }.contains(target.seat.mode) ||
            target.seat.providerProfileId == null ||
            target.seat.model?.trim().isNotEmpty != true) {
          continue;
        }
        try {
          final profile = await database.findProviderProfile(
            target.seat.providerProfileId!,
          );
          if (profile == null) continue;
          final runtime = await resolveProviderRuntime(
            profile: profile,
            credentials: credentials,
            adapterBuilder: adapterBuilder,
          );
          final view = await ActorViewService(database).build(
            projectId: project.id,
            actorId: target.id,
            recentEventLimit: 12,
          );
          final requestId = _uuid.v4();
          final request = ModelRequest(
            requestId: requestId,
            model: target.seat.model!,
            systemPrompt:
                '你正在扮演“${target.name}”，刚收到另一位参演者的正式协商。'
                '只能依据自己的目标、已知事实和对方明确送达的提案作决定。'
                '不得使用主持人秘密或其他参演者未公开的资料。'
                'decision 只能是 accept、reject 或 counter；body 要写清理由，'
                'counter 时必须给出可以执行的新条件。',
            messages: [
              ModelMessage(
                role: ModelRole.user,
                content:
                    '你的目标：${target.seat.goals.join('；')}\n'
                    '你的已知事实：${view.knowledge.take(10).map((fact) => fact.content).join('；')}\n'
                    '对方提案：${task.action.intent}\n'
                    '补充依据：${task.action.arguments.join('；')}',
              ),
            ],
            responseSchema: const {
              'type': 'object',
              'required': ['decision', 'body'],
              'properties': {
                'decision': {
                  'type': 'string',
                  'enum': ['accept', 'reject', 'counter'],
                },
                'body': {'type': 'string'},
              },
            },
            temperature: target.seat.temperature,
            maxOutputTokens: 900,
          );
          cancellation?.register(
            requestId,
            () => runtime.adapter.cancel(requestId),
          );
          try {
            final result = await runtime.adapter.generateStructured(request);
            final decision = result.value['decision'];
            final status = switch (decision) {
              'accept' => InteractionStatus.accepted,
              'counter' => InteractionStatus.countered,
              _ => InteractionStatus.rejected,
            };
            final deliberateSeconds =
                5 +
                task.interactionId.codeUnits.fold<int>(
                      0,
                      (sum, value) => sum + value,
                    ) %
                    8;
            await Future<void>.delayed(Duration(seconds: deliberateSeconds));
            cancellation?.throwIfCancelled();
            await database.respondToInteraction(
              interactionId: task.interactionId,
              responderId: target.id,
              status: status,
              response: {
                'body': (result.value['body'] as String? ?? '').trim(),
              },
            );
          } finally {
            cancellation?.unregister(requestId);
          }
        } on AgentTurnCancelled {
          rethrow;
        } on Object {
          // Human-controlled or temporarily unavailable counterparts remain in
          // awaitingResponse and can answer from the communications page.
        }
      }
    }

    await Future.wait([
      for (var i = 0; i < math.min(2, tasks.length); i++) worker(),
    ]);
  }

  Map<String, Object?> _multiActionSchema(
    Map<String, Object?> actionSchema, {
    required int actionsPerSeat,
  }) {
    return {
      'type': 'object',
      'required': ['actions'],
      'properties': {
        'actions': {
          'type': 'array',
          'minItems': actionsPerSeat,
          'maxItems': actionsPerSeat,
          'items': actionSchema,
        },
      },
    };
  }

  List<Map<String, Object?>> _actionJsons(
    Map<String, Object?> json, {
    required int actionsPerSeat,
  }) {
    if (actionsPerSeat == 1 && json['actions'] is! List<Object?>) {
      return [json];
    }
    final rawActions = json['actions'];
    if (rawActions is! List<Object?>) {
      throw const FormatException('模型没有返回 actions 行动列表');
    }
    final actions = rawActions
        .whereType<Map<Object?, Object?>>()
        .map(
          (item) => item.map((key, value) => MapEntry(key.toString(), value)),
        )
        .take(actionsPerSeat)
        .toList(growable: false);
    if (actions.length != actionsPerSeat) {
      throw FormatException(
        '模型应返回 $actionsPerSeat 项行动，实际返回 ${actions.length} 项',
      );
    }
    return actions;
  }

  ActionProposal _actionFromJson(
    Map<String, Object?> json, {
    required String id,
    required ProjectRecord project,
    required String? simulationRunId,
    required String actorId,
    required DateTime createdAt,
    String? qualityWarning,
  }) {
    final resources = json['requestedResources'];
    final action = ActionProposal(
      id: id,
      projectId: project.id,
      branchId: project.currentBranchId,
      simulationRunId: simulationRunId,
      actorId: actorId,
      actionType: json['actionType'] as String? ?? '自由行动',
      intent: json['intent'] as String? ?? '',
      arguments: (json['arguments'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      payload: qualityWarning == null
          ? const {}
          : {'qualityWarning': qualityWarning},
      targetIds:
          ((json['targetIds'] as List<Object?>? ?? const [])
                  .whereType<String>()
                  .where((targetId) => targetId != actorId)
                  .toSet()
                  .toList()
                ..sort())
              .toList(growable: false),
      requestedResources: (resources as Map<Object?, Object?>? ?? const {}).map(
        (key, value) => MapEntry(
          key.toString(),
          value is num ? value : num.tryParse(value.toString()) ?? 0,
        ),
      ),
      visibility: enumByName(
        VisibilityLevel.values,
        json['visibility'],
        VisibilityLevel.private,
      ),
      status: ActionStatus.awaitingApproval,
      createdAt: createdAt,
    );
    if (action.intent.trim().isEmpty) {
      throw const FormatException('模型没有给出行动意图');
    }
    return action;
  }

  Future<StructuredModelResult> _runFallback({
    required ProjectRecord project,
    required WorldEntity actor,
    required ModelRequest request,
    required String? simulationRunId,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
  }) async {
    final profileId = actor.seat.fallbackProviderProfileId;
    if (profileId == null) {
      throw StateError('已启用备用模型，但尚未选择备用服务');
    }
    final profile = await database.findProviderProfile(profileId);
    if (profile == null) throw StateError('备用模型配置已不存在');
    final model = actor.seat.fallbackModel?.trim().isNotEmpty == true
        ? actor.seat.fallbackModel!.trim()
        : profile.defaultModel.trim();
    if (model.isEmpty) throw StateError('备用模型名称为空');
    if (profileId == actor.seat.providerProfileId &&
        model == actor.seat.model?.trim()) {
      throw StateError('备用模型不能与主模型完全相同');
    }
    final runtime = await resolveProviderRuntime(
      profile: profile,
      credentials: credentials,
      adapterBuilder: adapterBuilder,
    );
    final fallbackRequest = ModelRequest(
      requestId: '${request.requestId}.fallback',
      model: model,
      systemPrompt: request.systemPrompt,
      messages: request.messages,
      temperature: request.temperature,
      maxOutputTokens: request.maxOutputTokens,
      responseSchema: request.responseSchema,
    );
    return _invokeStructured(
      project: project,
      profile: profile,
      adapter: runtime.adapter,
      model: model,
      request: fallbackRequest,
      simulationRunId: simulationRunId,
      fallback: true,
      budget: budget,
      cancellation: cancellation,
    );
  }

  Future<StructuredModelResult> _invokeStructured({
    required ProjectRecord project,
    required ProviderProfileRecord profile,
    required ModelProviderAdapter adapter,
    required String model,
    required ModelRequest request,
    required String? simulationRunId,
    required bool fallback,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    ModelCallPermit? permit;
    if (budget != null) {
      final estimate = await adapter.estimateUsage(request);
      cancellation?.throwIfCancelled();
      permit = await budget.reserve(
        ModelCallDescriptor(
          requestId: request.requestId,
          projectId: project.id,
          branchId: project.currentBranchId,
          simulationRunId: simulationRunId,
          providerProfileId: profile.id,
          providerKind: profile.providerKind,
          model: model,
          estimatedUsage: estimate.scaled(3),
          fallback: fallback,
        ),
      );
    }
    cancellation?.register(
      request.requestId,
      () => adapter.cancel(request.requestId),
    );
    try {
      final result = await adapter.generateStructured(request);
      cancellation?.throwIfCancelled();
      if (permit != null) {
        await budget!.settle(
          permit,
          actualUsage: result.usage,
          succeeded: true,
          outcome: 'completed',
        );
      }
      cancellation?.throwIfCancelled();
      return result;
    } on Object catch (error) {
      if (permit != null) {
        await budget!.settle(
          permit,
          actualUsage: null,
          succeeded: false,
          outcome: cancellation?.isCancelled == true
              ? ModelFailureKind.cancelled.name
              : classifyModelFailure(error).name,
        );
      }
      if (cancellation?.isCancelled == true) {
        throw const AgentTurnCancelled();
      }
      rethrow;
    } finally {
      cancellation?.unregister(request.requestId);
    }
  }
}
