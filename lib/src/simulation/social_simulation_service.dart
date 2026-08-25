import 'dart:convert';
import 'dart:math' as math;

import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../generated_content_quality.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import 'actor_view_service.dart';
import 'model_call_budget.dart';
import 'social_actor_policy.dart';

class SocialSimulationResult {
  const SocialSimulationResult({
    required this.invitedActors,
    required this.createdMessages,
    this.createdChannels = 0,
  });

  final int invitedActors;
  final int createdMessages;
  final int createdChannels;
}

class SocialReplyResult {
  const SocialReplyResult({
    required this.consideredActors,
    required this.createdMessages,
  });

  final int consideredActors;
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
      'continueConversation': {
        'type': 'boolean',
        'description': '当前发言是否留下了值得其他成员继续回应的问题、分歧或提议',
      },
      'channel': {
        'type': 'object',
        'required': ['action', 'title', 'inviteeIds'],
        'properties': {
          'action': {
            'type': 'string',
            'enum': ['none', 'direct', 'group'],
          },
          'title': {'type': 'string'},
          'inviteeIds': {
            'type': 'array',
            'items': {'type': 'string'},
          },
        },
      },
    },
  };

  static const _replyResponseSchema = <String, Object?>{
    'type': 'object',
    'required': ['message'],
    'properties': {
      'message': {'type': 'string'},
      'continueConversation': {
        'type': 'boolean',
        'description': '当前发言是否留下了值得其他成员继续回应的问题、分歧或提议',
      },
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
    var channels = await database.loadChatChannels(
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
    final typeNames = {
      for (final type in await database.loadEntityTypes(projectId))
        type.id: type.name,
    };
    final actors = records
        .map(entityFromRecord)
        .where(
          (entity) => isEligibleSocialActor(
            entity: entity,
            typeName: typeNames[entity.typeId] ?? '',
            gameType: preferences.gameType,
            worldName: project.name,
          ),
        )
        .toList(growable: false);
    final actorById = {for (final actor in actors) actor.id: actor};
    final candidates = records
        .where((record) {
          final entity = actorById[record.id];
          return entity != null &&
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
    final minimumParticipants = math.min(2, candidates.length);
    if (selected.length < minimumParticipants) {
      final remaining =
          candidates
              .where((candidate) => !selected.contains(candidate))
              .toList()
            ..shuffle(random);
      selected.addAll(remaining.take(minimumParticipants - selected.length));
    }
    selected.shuffle(random);
    final discussionLimit = math.min(
      selected.length,
      (2 +
              (sourceEventId != null ? 1 : 0) +
              (candidates.length >= 6 ? 1 : 0) +
              (candidates.length >= 10 ? 1 : 0))
          .clamp(1, 5)
          .toInt(),
    );
    if (selected.length > discussionLimit) {
      selected.removeRange(discussionLimit, selected.length);
    }
    var cursor = 0;
    var created = 0;
    var createdChannels = 0;
    var activeChannel = lobby;
    var keepConversationGoing = true;
    Future<void> worker() async {
      while (true) {
        if (!keepConversationGoing && created >= 2) return;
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
          final currentChannel = activeChannel;
          final activeMemberIds =
              currentChannel.kind == ChatChannelKind.publicLobby.name
              ? actorById.keys.toSet()
              : _decodeIds(currentChannel.memberIdsJson).toSet();
          final conversationalChannel = (activeMemberIds.contains(entity.id)
              ? currentChannel
              : lobby)!;
          final recentMessages = await database.loadChatMessages(
            conversationalChannel.id,
            limit: 18,
          );
          final relevantMessages = sourceEventId == null
              ? recentMessages
              : recentMessages
                    .where((message) => message.sourceEventId == sourceEventId)
                    .toList(growable: false);
          final transcript = relevantMessages
              .map(
                (message) =>
                    '${actorById[message.senderId]?.name ?? '系统'}：${message.body}',
              )
              .toList(growable: false);
          final eventText = visibleEvent == null
              ? '没有新的公开裁决。请结合自己最近知道的局势自然闲聊。'
              : visibleEvent.publicNarrative.trim().isNotEmpty
              ? visibleEvent.publicNarrative
              : visibleEvent.perceptionDeltas[entity.id]?.toString() ??
                    '你知道一件与自己有关、但不能公开细节的新进展。';
          final visibleInvitees = actorView.entities
              .where(
                (candidate) =>
                    candidate.id != entity.id &&
                    actorById.containsKey(candidate.id),
              )
              .map((candidate) => '${candidate.id}=${candidate.name}')
              .join('；');
          final visibleChannels = channels
              .where((channel) {
                if (channel.kind == ChatChannelKind.publicLobby.name) {
                  return true;
                }
                return _decodeIds(channel.memberIdsJson).contains(entity.id);
              })
              .map((channel) => channel.title)
              .join('、');
          final requestId = _uuid.v4();
          final request = ModelRequest(
            requestId: requestId,
            model: entity.seat.model!,
            systemPrompt:
                '你正在以“${entity.name}”的身份参加文字推演的场外聊天。'
                '只使用提供给你的已知信息，绝不暗示主持人秘密、他人私密行动或未知资料。'
                '若频道已有消息，这不是发表互不相干的独立感想：必须直接回应最近一位发言者，'
                '结合前面成员的话继续交谈；只有频道尚无消息时才主动开启话题。'
                '写一条自然、口语化、有立场的聊天消息；可以赞同、质疑、抱怨、试探或开玩笑。'
                '不要写旁白，不要解释自己是 AI，不要代替别人发言，控制在 30–160 个中文字符。'
                '如果你的话留下了明确问题、分歧、谈判空间或需要别人表态的提议，'
                '令 continueConversation=true；若已经形成结论、只是礼貌收尾或继续说只会重复，'
                '令 continueConversation=false。'
                '你还可以自行判断是否有充分理由建立私聊或群聊，例如共同阵营需要内部协调、'
                '两方需要私下试探、多人掌握共同秘密，或公开频道不适合继续讨论。'
                '普通闲聊多数时候应选择 channel.action=none；不要因为阵营存在就自动建群，'
                '不要重复建立已有群聊。确有剧情需要时，direct 只邀请一人，group 可邀请多人，'
                'inviteeIds 只能使用给出的可邀请对象 ID。',
            messages: [
              ModelMessage(
                role: ModelRole.user,
                content:
                    '当前频道：${conversationalChannel.title}\n'
                    '你的公开身份：${entity.summary}\n'
                    '你知道的近期事实：${actorView.knowledge.take(8).map((fact) => fact.content).join('；')}\n'
                    '本次话题：$eventText\n'
                    '你能识别并邀请的对象：${visibleInvitees.isEmpty ? '无' : visibleInvitees}\n'
                    '你已知的聊天频道：${visibleChannels.isEmpty ? '无' : visibleChannels}\n\n'
                    '本频道最近对话：\n'
                    '${transcript.isEmpty ? '（尚无消息，请自然开启话题）' : transcript.skip(math.max(0, transcript.length - 14)).join('\n')}\n\n'
                    '请接着最近一条消息回应；不要重复别人已经说过的话。',
              ),
            ],
            responseSchema: _responseSchema,
            temperature: 0.8,
            maxOutputTokens: 420,
          );
          final result = await _generateValidSocialResult(
            adapter: runtime.adapter,
            request: request,
            cancellation: cancellation,
          );
          if (result != null) {
            final body = (result.value['message'] as String? ?? '').trim();
            if (body.isEmpty) continue;
            var targetChannelId = conversationalChannel.id;
            var visibility =
                conversationalChannel.kind == ChatChannelKind.publicLobby.name
                ? VisibilityLevel.public
                : VisibilityLevel.restricted;
            ChatChannelRecord? resolvedChannel = conversationalChannel;
            if (createdChannels == 0) {
              final channelResult = await _resolveAiChannelDecision(
                projectId: projectId,
                branchId: project.currentBranchId,
                creator: entity,
                rawDecision: result.value['channel'],
                allowedInviteeIds: actorView.entities
                    .map((candidate) => candidate.id)
                    .where(actorById.containsKey)
                    .toSet(),
              );
              if (channelResult != null) {
                targetChannelId = channelResult.channelId;
                visibility = VisibilityLevel.restricted;
                if (channelResult.created) createdChannels++;
                channels = await database.loadChatChannels(
                  projectId: projectId,
                  branchId: project.currentBranchId,
                );
                resolvedChannel = channels
                    .where((channel) => channel.id == channelResult.channelId)
                    .firstOrNull;
              }
            }
            final delaySeconds = 6 + created * 7 + random.nextInt(7);
            await database.saveChatMessage(
              projectId: projectId,
              branchId: project.currentBranchId,
              channelId: targetChannelId,
              senderId: entity.id,
              body: body,
              visibility: visibility,
              sourceEventId: sourceEventId,
              deliverAt: DateTime.now().toUtc().add(
                Duration(seconds: delaySeconds),
              ),
            );
            created++;
            if (resolvedChannel != null) {
              activeChannel = resolvedChannel;
              final activeIds =
                  resolvedChannel.kind == ChatChannelKind.publicLobby.name
                  ? actorById.keys.toSet()
                  : _decodeIds(resolvedChannel.memberIdsJson).toSet();
              final remaining = selected.sublist(cursor);
              remaining.sort((left, right) {
                final leftMember = activeIds.contains(left.id);
                final rightMember = activeIds.contains(right.id);
                if (leftMember == rightMember) return 0;
                return leftMember ? -1 : 1;
              });
              selected.replaceRange(cursor, selected.length, remaining);
            }
            keepConversationGoing =
                result.value['continueConversation'] as bool? ??
                !_looksLikeConversationClosing(body);
          }
        } on AgentTurnCancelled {
          rethrow;
        } on Object {
          // One unavailable actor must not prevent the rest of the room from
          // reacting. Provider errors remain visible in normal model tools.
        }
      }
    }

    await worker();
    return SocialSimulationResult(
      invitedActors: selected.length,
      createdMessages: created,
      createdChannels: createdChannels,
    );
  }

  Future<SocialReplyResult> generateRepliesToMessage({
    required String projectId,
    required String channelId,
    required String sourceMessageId,
    int maxReplies = 5,
    AgentTurnCancellation? cancellation,
    void Function(int completed, int total, String? actorName)? onProgress,
  }) async {
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('找不到当前世界');
    final preferences = WorldPreferences.fromSettings(
      decodeJsonMap(project.settingsJson),
    );
    if (!preferences.socialSimulationEnabled) {
      return const SocialReplyResult(consideredActors: 0, createdMessages: 0);
    }
    final channels = await database.loadChatChannels(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    final channel = channels
        .where((candidate) => candidate.id == channelId)
        .firstOrNull;
    if (channel == null) {
      return const SocialReplyResult(consideredActors: 0, createdMessages: 0);
    }
    final recentMessages = await database.loadChatMessages(
      channelId,
      limit: 24,
    );
    final source = recentMessages
        .where((message) => message.id == sourceMessageId)
        .firstOrNull;
    if (source == null || source.senderId == null) {
      return const SocialReplyResult(consideredActors: 0, createdMessages: 0);
    }

    final records = await database.loadEntities(projectId);
    final typeNames = {
      for (final type in await database.loadEntityTypes(projectId))
        type.id: type.name,
    };
    final actors = records
        .map(entityFromRecord)
        .where(
          (entity) => isEligibleSocialActor(
            entity: entity,
            typeName: typeNames[entity.typeId] ?? '',
            gameType: preferences.gameType,
            worldName: project.name,
          ),
        )
        .toList(growable: false);
    final actorById = {for (final actor in actors) actor.id: actor};
    final memberIds = channel.kind == ChatChannelKind.publicLobby.name
        ? actorById.keys.toSet()
        : _decodeIds(channel.memberIdsJson).toSet();
    final candidates = records
        .where((record) {
          final actor = actorById[record.id];
          if (actor == null ||
              actor.id == source.senderId ||
              !memberIds.contains(actor.id)) {
            return false;
          }
          return {
                ControllerMode.aiAuto,
                ControllerMode.aiAssist,
              }.contains(actor.seat.mode) &&
              actor.seat.providerProfileId != null &&
              actor.seat.model?.trim().isNotEmpty == true;
        })
        .toList(growable: true);
    if (candidates.isEmpty) {
      return const SocialReplyResult(consideredActors: 0, createdMessages: 0);
    }

    final random = math.Random(Object.hash(sourceMessageId, channelId));
    candidates.shuffle(random);
    final sourceLooksOpen =
        source.body.contains(RegExp(r'[？?]')) ||
        source.body.contains(RegExp(r'(怎么|如何|为什么|是否|能否|觉得|意见|打算|提议)'));
    final adaptiveGroupLimit =
        (2 +
                (sourceLooksOpen ? 1 : 0) +
                (memberIds.length >= 5 ? 1 : 0) +
                (memberIds.length >= 9 ? 1 : 0))
            .clamp(2, 5)
            .toInt();
    final replyLimit = channel.kind == ChatChannelKind.direct.name
        ? 1
        : math.min(
            math.min(maxReplies.clamp(1, 5).toInt(), adaptiveGroupLimit),
            candidates.length,
          );
    final selected = candidates.take(replyLimit).toList(growable: false);
    final now = DateTime.now().toUtc();
    final transcript = recentMessages
        .where(
          (message) =>
              message.id == sourceMessageId || !message.deliverAt.isAfter(now),
        )
        .map(
          (message) =>
              '${actorById[message.senderId]?.name ?? '系统'}：${message.body}',
        )
        .toList(growable: true);
    var created = 0;
    for (var index = 0; index < selected.length; index++) {
      cancellation?.throwIfCancelled();
      final record = selected[index];
      final actor = entityFromRecord(record);
      onProgress?.call(index, selected.length, actor.name);
      try {
        final profile = await database.findProviderProfile(
          actor.seat.providerProfileId!,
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
        final actorView = await ActorViewService(
          database,
        ).build(projectId: projectId, actorId: actor.id, recentEventLimit: 8);
        final visibleMembers = memberIds
            .where(actorById.containsKey)
            .map((id) => actorById[id]!.name)
            .join('、');
        final requestId = _uuid.v4();
        final request = ModelRequest(
          requestId: requestId,
          model: actor.seat.model!,
          systemPrompt:
              '你正在以“${actor.name}”的身份参加文字推演中的聊天。'
              '这不是发表独立感想：你必须阅读最近对话，直接回应上一位发言者提出的问题、态度或暗示，'
              '可以追问、澄清、反驳、接梗、安慰或提出下一步话题。'
              '不得替其他成员发言，不得声称看见频道外的消息，也不得泄露主持人秘密、他人的私密行动或未知资料。'
              '只使用提供给你的自身已知信息和本频道消息。'
              '口吻应符合你的立场与人物背景，写 25–90 个中文字符；不要写旁白、动作描写、标题或“作为 AI”。'
              '如果你的回应留下了明确问题、分歧、谈判空间或需要别人表态的提议，'
              '令 continueConversation=true；若已经形成结论、只是礼貌收尾或继续说只会重复，'
              '令 continueConversation=false。',
          messages: [
            ModelMessage(
              role: ModelRole.user,
              content:
                  '频道：${channel.title}（${channel.kind}）\n'
                  '频道成员：${visibleMembers.isEmpty ? '公开频道成员' : visibleMembers}\n'
                  '你的公开身份：${actor.summary}\n'
                  '你自己知道的近期事实：'
                  '${actorView.knowledge.take(8).map((fact) => fact.content).join('；')}\n\n'
                  '最近对话：\n'
                  '${transcript.skip(math.max(0, transcript.length - 14)).join('\n')}\n\n'
                  '请紧接着上一条消息作出自然回应。若前面已有其他人回应，也要结合他们的话继续对话。',
            ),
          ],
          responseSchema: _replyResponseSchema,
          temperature: 0.82,
          maxOutputTokens: 320,
        );
        final result = await _generateValidSocialResult(
          adapter: runtime.adapter,
          request: request,
          cancellation: cancellation,
        );
        if (result != null) {
          cancellation?.throwIfCancelled();
          final body = (result.value['message'] as String? ?? '').trim();
          if (body.isEmpty) continue;
          final normalizedBody = _normalizeConversationLine(body);
          final duplicatesRecent = transcript
              .skip(math.max(0, transcript.length - 4))
              .map(_normalizeConversationLine)
              .contains(normalizedBody);
          if (duplicatesRecent) {
            if (created >= 2) break;
            continue;
          }
          final delaySeconds = 6 + created * 7 + random.nextInt(7);
          await database.saveChatMessage(
            projectId: projectId,
            branchId: project.currentBranchId,
            channelId: channelId,
            senderId: actor.id,
            body: body,
            visibility: channel.kind == ChatChannelKind.publicLobby.name
                ? VisibilityLevel.public
                : VisibilityLevel.restricted,
            deliverAt: now.add(Duration(seconds: delaySeconds)),
          );
          transcript.add('${actor.name}：$body');
          created += 1;
          final shouldContinue =
              result.value['continueConversation'] as bool? ??
              !_looksLikeConversationClosing(body);
          if (created >= 2 && !shouldContinue) break;
        }
      } on AgentTurnCancelled {
        rethrow;
      } on Object {
        // A single unavailable model must not stop other channel members from
        // responding to the player.
      }
      onProgress?.call(index + 1, selected.length, null);
    }
    return SocialReplyResult(
      consideredActors: selected.length,
      createdMessages: created,
    );
  }

  Future<StructuredModelResult?> _generateValidSocialResult({
    required ModelProviderAdapter adapter,
    required ModelRequest request,
    AgentTurnCancellation? cancellation,
  }) async {
    var currentRequest = request;
    for (var attempt = 0; attempt < 2; attempt++) {
      cancellation?.throwIfCancelled();
      final activeRequest = currentRequest;
      cancellation?.register(
        activeRequest.requestId,
        () => adapter.cancel(activeRequest.requestId),
      );
      try {
        final result = await adapter.generateStructured(activeRequest);
        cancellation?.throwIfCancelled();
        final body = (result.value['message'] as String? ?? '').trim();
        if (body.isNotEmpty && !isModelPlaceholderText(body)) {
          return result;
        }
        if (attempt == 1) return null;
        currentRequest = ModelRequest(
          requestId: '${request.requestId}.content-retry',
          model: request.model,
          systemPrompt:
              '${request.systemPrompt}\n\n'
              '上一份输出“$body”是测试占位文字或空内容，已被系统拒绝。'
              '请重新阅读角色身份、已知信息和最近对话，生成一条有实际语义、'
              '能承接当前谈话的角色发言。不得输出 Hello、test、'
              'This is a test message、This is a valid JSON response、'
              'Output fixed 或含义相同的占位内容。',
          messages: request.messages,
          temperature: request.temperature,
          maxOutputTokens: request.maxOutputTokens,
          responseSchema: request.responseSchema,
          reasoningMode: request.reasoningMode,
          onProgress: request.onProgress,
        );
      } finally {
        cancellation?.unregister(activeRequest.requestId);
      }
    }
    return null;
  }

  Future<_AiChannelResult?> _resolveAiChannelDecision({
    required String projectId,
    required String branchId,
    required WorldEntity creator,
    required Object? rawDecision,
    required Set<String> allowedInviteeIds,
  }) async {
    if (rawDecision is! Map<Object?, Object?>) return null;
    final decision = rawDecision.map(
      (key, value) => MapEntry(key.toString(), value),
    );
    final action = decision['action'] as String? ?? 'none';
    if (action != 'direct' && action != 'group') return null;
    final invitees = (decision['inviteeIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .where(allowedInviteeIds.contains)
        .where((id) => id != creator.id)
        .toSet();
    if (action == 'direct' && invitees.length != 1) return null;
    final members = <String>{creator.id, ...invitees}.toList()..sort();
    if (members.length < 2) return null;
    final kind = action == 'direct'
        ? ChatChannelKind.direct
        : ChatChannelKind.group;
    final channels = await database.loadChatChannels(
      projectId: projectId,
      branchId: branchId,
    );
    for (final channel in channels.where((item) => item.kind == kind.name)) {
      final existing = _decodeIds(channel.memberIdsJson)..sort();
      if (_sameIds(existing, members)) {
        return _AiChannelResult(channelId: channel.id, created: false);
      }
    }
    final rawTitle = (decision['title'] as String? ?? '').trim();
    final title = rawTitle.isEmpty
        ? (kind == ChatChannelKind.direct ? '私下交谈' : '临时讨论组')
        : rawTitle;
    final id = await database.createChatChannel(
      projectId: projectId,
      branchId: branchId,
      kind: kind,
      title: title,
      memberIds: members,
      createdById: creator.id,
    );
    return _AiChannelResult(channelId: id, created: true);
  }
}

class _AiChannelResult {
  const _AiChannelResult({required this.channelId, required this.created});

  final String channelId;
  final bool created;
}

String _normalizeConversationLine(String value) {
  var normalized = value.trim().toLowerCase();
  final speakerSeparator = normalized.indexOf('：');
  if (speakerSeparator >= 0 && speakerSeparator <= 30) {
    normalized = normalized.substring(speakerSeparator + 1);
  }
  return normalized.replaceAll(RegExp(r'[\s，。！？、,.!?：:“”"‘’]+'), '');
}

bool _looksLikeConversationClosing(String value) {
  final normalized = _normalizeConversationLine(value);
  return const [
    '先这样',
    '就这么定',
    '那就这样',
    '回头再说',
    '稍后再谈',
    '暂时没有补充',
    '没有其他意见',
    '告辞',
    '散会',
  ].any(normalized.contains);
}

List<String> _decodeIds(String value) {
  final decoded = jsonDecode(value);
  return decoded is List<Object?>
      ? decoded.whereType<String>().toList(growable: false)
      : <String>[];
}

bool _sameIds(List<String> left, List<String> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) return false;
  }
  return true;
}
