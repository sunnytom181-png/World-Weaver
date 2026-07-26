import 'dart:math' as math;

import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import 'actor_view_service.dart';
import 'model_call_budget.dart';

class SocialSimulationResult {
  const SocialSimulationResult({
    required this.invitedActors,
    required this.createdMessages,
  });

  final int invitedActors;
  final int createdMessages;
}

class SocialSimulationService {
  SocialSimulationService({
    required this.database,
    required this.credentials,
    this.adapterBuilder,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final ModelAdapterBuilder? adapterBuilder;
  final Uuid _uuid;

  static const _responseSchema = <String, Object?>{
    'type': 'object',
    'required': ['message'],
    'properties': {
      'message': {'type': 'string'},
    },
  };

  Future<SocialSimulationResult> generatePublicDiscussion({
    required String projectId,
    String? sourceEventId,
    bool ambient = false,
    AgentTurnCancellation? cancellation,
  }) async {
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('找不到当前世界');
    final preferences = WorldPreferences.fromSettings(
      decodeJsonMap(project.settingsJson),
    );
    if (!preferences.socialSimulationEnabled) {
      return const SocialSimulationResult(invitedActors: 0, createdMessages: 0);
    }
    final channels = await database.loadChatChannels(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    var lobby = channels
        .where((channel) => channel.kind == ChatChannelKind.publicLobby.name)
        .firstOrNull;
    if (lobby == null) {
      final id = await database.createChatChannel(
        projectId: projectId,
        branchId: project.currentBranchId,
        kind: ChatChannelKind.publicLobby,
        title: '公共闲聊',
        memberIds: const [],
      );
      lobby = (await database.loadChatChannels(
        projectId: projectId,
        branchId: project.currentBranchId,
      )).where((channel) => channel.id == id).first;
    }
    final records = await database.loadEntities(projectId);
    final candidates = records
        .where((record) {
          final entity = entityFromRecord(record);
          return entity.playPolicy.participation ==
                  ActorParticipation.participant &&
              {
                ControllerMode.aiAuto,
                ControllerMode.aiAssist,
              }.contains(entity.seat.mode) &&
              entity.seat.providerProfileId != null &&
              entity.seat.model?.trim().isNotEmpty == true;
        })
        .toList(growable: false);
    if (candidates.isEmpty) {
      return const SocialSimulationResult(invitedActors: 0, createdMessages: 0);
    }
    final seed = Object.hash(
      projectId,
      sourceEventId ?? 'ambient',
      DateTime.now().toUtc().day,
    );
    final random = math.Random(seed);
    final participationRate = 0.6 + random.nextDouble() * 0.2;
    final selected = candidates
        .where((_) => random.nextDouble() <= participationRate)
        .toList();
    if (selected.isEmpty) {
      selected.add(candidates[random.nextInt(candidates.length)]);
    }
    var cursor = 0;
    var created = 0;
    Future<void> worker() async {
      while (true) {
        final index = cursor++;
        if (index >= selected.length) return;
        cancellation?.throwIfCancelled();
        final record = selected[index];
        final entity = entityFromRecord(record);
        try {
          final profile = await database.findProviderProfile(
            entity.seat.providerProfileId!,
          );
          if (profile == null) continue;
          final runtime = adapterBuilder == null
              ? await resolveProviderRuntime(
                  profile: profile,
                  credentials: credentials,
                )
              : await resolveProviderRuntime(
                  profile: profile,
                  credentials: credentials,
                  adapterBuilder: adapterBuilder!,
                );
          final actorView = await ActorViewService(database).build(
            projectId: projectId,
            actorId: entity.id,
            recentEventLimit: 8,
          );
          final visibleEvent = sourceEventId == null
              ? null
              : actorView.recentEvents
                    .where((event) => event.id == sourceEventId)
                    .firstOrNull;
          if (!ambient && sourceEventId != null && visibleEvent == null) {
            continue;
          }
          final eventText = visibleEvent == null
              ? '没有新的公开裁决。请结合自己最近知道的局势自然闲聊。'
              : visibleEvent.publicNarrative.trim().isNotEmpty
              ? visibleEvent.publicNarrative
              : visibleEvent.perceptionDeltas[entity.id]?.toString() ??
                    '你知道一件与自己有关、但不能公开细节的新进展。';
          final requestId = _uuid.v4();
          final request = ModelRequest(
            requestId: requestId,
            model: entity.seat.model!,
            systemPrompt:
                '你正在以“${entity.name}”的身份参加文字推演的场外聊天。'
                '只使用提供给你的已知信息，绝不暗示主持人秘密、他人私密行动或未知资料。'
                '写一条自然、口语化、有立场的聊天消息；可以赞同、质疑、抱怨、试探或开玩笑。'
                '不要写旁白，不要解释自己是 AI，不要代替别人发言，控制在 30–160 个中文字符。',
            messages: [
              ModelMessage(
                role: ModelRole.user,
                content:
                    '你的公开身份：${entity.summary}\n'
                    '你知道的近期事实：${actorView.knowledge.take(8).map((fact) => fact.content).join('；')}\n'
                    '本次话题：$eventText',
              ),
            ],
            responseSchema: _responseSchema,
            temperature: 0.8,
            maxOutputTokens: 260,
          );
          cancellation?.register(
            requestId,
            () => runtime.adapter.cancel(requestId),
          );
          try {
            final result = await runtime.adapter.generateStructured(request);
            final body = (result.value['message'] as String? ?? '').trim();
            if (body.isEmpty) continue;
            final delaySeconds = 4 + random.nextInt(15);
            await database.saveChatMessage(
              projectId: projectId,
              branchId: project.currentBranchId,
              channelId: lobby!.id,
              senderId: entity.id,
              body: body,
              visibility: VisibilityLevel.public,
              sourceEventId: sourceEventId,
              deliverAt: DateTime.now().toUtc().add(
                Duration(seconds: delaySeconds),
              ),
            );
            created++;
          } finally {
            cancellation?.unregister(requestId);
          }
        } on AgentTurnCancelled {
          rethrow;
        } on Object {
          // One unavailable actor must not prevent the rest of the room from
          // reacting. Provider errors remain visible in normal model tools.
        }
      }
    }

    await Future.wait([
      for (var i = 0; i < math.min(2, selected.length); i++) worker(),
    ]);
    return SocialSimulationResult(
      invitedActors: selected.length,
      createdMessages: created,
    );
  }
}
