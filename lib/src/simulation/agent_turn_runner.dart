import 'dart:async';

import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/adapter_factory.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_catalog.dart';
import 'context_builder.dart';

class AgentTurnResult {
  const AgentTurnResult({
    required this.entityId,
    required this.entityName,
    required this.success,
    required this.message,
    this.actionId,
  });

  final String entityId;
  final String entityName;
  final bool success;
  final String message;
  final String? actionId;
}

class AgentTurnRunner {
  AgentTurnRunner({
    required this.database,
    required this.credentials,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final Uuid _uuid;
  final ContextBuilder _contextBuilder = const ContextBuilder();

  Future<List<AgentTurnResult>> runEligibleSeats({
    required String projectId,
    int maxConcurrent = 3,
    String? simulationRunId,
  }) async {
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
    final eligible = records
        .where((record) {
          final entity = entityFromRecord(record);
          final seat = entity.seat;
          return (seat.mode == ControllerMode.aiAuto ||
                  seat.mode == ControllerMode.aiAssist) &&
              seat.providerProfileId != null &&
              seat.model != null &&
              (run == null ||
                  run.participantIds.isEmpty ||
                  run.participantIds.contains(entity.id));
        })
        .toList(growable: false);

    final results = <AgentTurnResult>[];
    for (var index = 0; index < eligible.length; index += maxConcurrent) {
      final end = (index + maxConcurrent).clamp(0, eligible.length);
      final batch = eligible.sublist(index, end);
      results.addAll(
        await Future.wait(
          batch.map(
            (record) => runSeat(
              project: project,
              record: record,
              simulationRunId: simulationRunId,
            ),
          ),
        ),
      );
    }
    return results;
  }

  Future<AgentTurnResult> runSeat({
    required ProjectRecord project,
    required WorldEntityRecord record,
    String? simulationRunId,
  }) async {
    final actor = entityFromRecord(record);
    try {
      final profileId = actor.seat.providerProfileId;
      final model = actor.seat.model;
      if (profileId == null || model == null || model.isEmpty) {
        throw StateError('席位尚未分配模型');
      }
      final profile = await database.findProviderProfile(profileId);
      if (profile == null) throw StateError('模型配置已不存在');
      final key = profile.credentialAlias == null
          ? null
          : await credentials.read(profile.credentialAlias!);
      final adapter = ModelAdapterFactory.create(
        preset: ProviderCatalog.byId(profile.providerKind),
        profileId: profile.id,
        displayName: profile.name,
        baseUrl: profile.baseUrl,
        apiKey: key,
      );
      final documents = await database.loadCanonDocuments(project.id);
      final knowledge = await database.loadKnowledge(
        projectId: project.id,
        observerId: actor.id,
      );
      final relationRecords = await database.loadRelations(project.id);
      final relations = relationRecords
          .map(relationFromRecord)
          .where(
            (relation) =>
                relation.visibility == VisibilityLevel.public ||
                relation.sourceId == actor.id ||
                relation.targetId == actor.id,
          )
          .toList(growable: false);
      final history = await database.loadBranchHistory(project.currentBranchId);
      final recentEvents = history
          .skip(history.length > 20 ? history.length - 20 : 0)
          .map(eventFromRecord)
          .toList(growable: false);
      final context = _contextBuilder.build(
        actor: actor,
        perspective: PerspectiveMode.immersive,
        canonExcerpts: documents
            .where((document) => document.status == CanonStatus.canon.name)
            .map((document) => '# ${document.title}\n${document.body}')
            .toList(growable: false),
        knowledge: knowledge,
        recentEvents: recentEvents,
        visibleRelations: relations,
      );
      final result = await adapter.generateStructured(
        ModelRequest(
          requestId: _uuid.v4(),
          model: model,
          systemPrompt: context.systemPrompt,
          messages: [
            ModelMessage(
              role: ModelRole.user,
              content:
                  '${context.context}\n\n'
                  '现在请基于自己的目标提交这一回合最重要的一项行动。',
            ),
          ],
          temperature: actor.seat.temperature,
          maxOutputTokens: actor.seat.maxOutputTokens,
          responseSchema: context.allowedActionSchema,
        ),
      );
      final json = result.value;
      final actionId = _uuid.v4();
      final resources = json['requestedResources'];
      final action = ActionProposal(
        id: actionId,
        projectId: project.id,
        branchId: project.currentBranchId,
        simulationRunId: simulationRunId,
        actorId: actor.id,
        actionType: json['actionType'] as String? ?? '自由行动',
        intent: json['intent'] as String? ?? '',
        arguments: (json['arguments'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
        payload: const {},
        targetIds: (json['targetIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
        requestedResources: (resources as Map<Object?, Object?>? ?? const {})
            .map(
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
        createdAt: DateTime.now().toUtc(),
      );
      if (action.intent.trim().isEmpty) {
        throw const FormatException('模型没有给出行动意图');
      }
      await database.saveActionProposal(action);
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: true,
        message: '已提交行动提案',
        actionId: actionId,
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
}
