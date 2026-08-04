import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../../simulation/social_actor_policy.dart';
import '../../simulation/social_simulation_service.dart';
import '../../simulation/model_call_budget.dart';
import '../../simulation/model_request_coordinator.dart';
import '../../state/providers.dart';
import 'workspace_feature_scene.dart';

class SocialPage extends ConsumerStatefulWidget {
  const SocialPage({super.key, required this.projectId, this.viewerId});

  final String projectId;
  final String? viewerId;

  @override
  ConsumerState<SocialPage> createState() => _SocialPageState();
}

class _SocialPageState extends ConsumerState<SocialPage> {
  String? _selectedChannelId;
  bool _generatingSocial = false;
  Timer? _deliveryTimer;
  DateTime? _scheduledDelivery;

  @override
  void dispose() {
    _deliveryTimer?.cancel();
    super.dispose();
  }

  void _scheduleDeliveryRefresh(List<ChatMessageRecord> messages) {
    final now = DateTime.now().toUtc();
    final pending =
        messages
            .map((message) => message.deliverAt)
            .where((deliverAt) => deliverAt.isAfter(now))
            .toList(growable: false)
          ..sort();
    final next = pending.firstOrNull;
    if (next == null) {
      _deliveryTimer?.cancel();
      _deliveryTimer = null;
      _scheduledDelivery = null;
      return;
    }
    if (_deliveryTimer?.isActive == true && _scheduledDelivery == next) return;
    _deliveryTimer?.cancel();
    _scheduledDelivery = next;
    _deliveryTimer = Timer(next.difference(now), () {
      _deliveryTimer = null;
      _scheduledDelivery = null;
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    if (project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final preferences = WorldPreferences.fromSettings(
      decodeJsonMap(project.settingsJson),
    );
    final typeRecords =
        ref.watch(entityTypesProvider(widget.projectId)).value ?? const [];
    final typeNames = {for (final type in typeRecords) type.id: type.name};
    final entityNames = <String, String>{};
    if (widget.viewerId == null) {
      final rawEntities =
          ref.watch(entitiesProvider(widget.projectId)).value ?? const [];
      final seenNames = <String>{};
      for (final record in rawEntities) {
        final entity = entityFromRecord(record);
        if (isEligibleSocialActor(
              entity: entity,
              typeName: typeNames[entity.typeId] ?? '',
              gameType: preferences.gameType,
              worldName: project.name,
            ) &&
            seenNames.add(entity.name.trim().toLowerCase())) {
          entityNames[entity.id] = entity.name;
        }
      }
    } else {
      final actorView = ref
          .watch(
            actorViewProvider((
              projectId: widget.projectId,
              actorId: widget.viewerId!,
            )),
          )
          .value;
      if (actorView == null) {
        return const Center(child: CircularProgressIndicator());
      }
      final seenNames = <String>{};
      for (final entity in actorView.entities) {
        if (entity.name.trim() != project.name.trim() &&
            isSocialActorType(
              typeNames[entity.typeId] ?? '',
              preferences.gameType,
            ) &&
            seenNames.add(entity.name.trim().toLowerCase())) {
          entityNames[entity.id] = entity.name;
        }
      }
    }
    final request = (
      projectId: widget.projectId,
      branchId: project.currentBranchId,
    );
    final socialScopeKey = 'social-chat:${widget.projectId}';
    final socialOperation =
        (ref.watch(activeModelOperationsProvider).value ?? const [])
            .where((operation) => operation.scopeKey == socialScopeKey)
            .firstOrNull;
    final generatingSocial = _generatingSocial || socialOperation != null;
    final channels = ref.watch(chatChannelsProvider(request));
    final interactions = ref.watch(interactionsProvider(request));
    return WWWorkspaceFeatureScene(
      kind: WorkspaceFeatureKind.communication,
      title: '场外通讯',
      subtitle: '闲聊营造氛围，正式协商产生需要明确回应、可追溯的世界后果。',
      child: DefaultTabController(
        length: 2,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: math.max(760, constraints.maxWidth),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                '场外通讯',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              const AppText(
                                '闲聊负责氛围；交易、结盟与谈判必须走正式协商，另一方明确回复后才成立。',
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _createChannel(
                            context,
                            project.currentBranchId,
                            entityNames,
                          ),
                          icon: const Icon(Icons.add_comment_outlined),
                          label: const AppText('新建群聊'),
                        ),
                        if (widget.viewerId == null) ...[
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: generatingSocial
                                ? null
                                : () => _generateAmbientChat(context),
                            icon: generatingSocial
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome_outlined),
                            label: const AppText('让 AI 闲聊'),
                          ),
                        ],
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: entityNames.length < 2
                              ? null
                              : () => _createInteraction(
                                  context,
                                  project.currentBranchId,
                                  entityNames,
                                ),
                          icon: const Icon(Icons.handshake_outlined),
                          label: const AppText('发起正式协商'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (socialOperation != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: AppText('AI 闲聊仍在后台生成，离开本页后返回也会继续显示状态。'),
                    ),
                    TextButton.icon(
                      onPressed: () => ref
                          .read(modelRequestCoordinatorProvider)
                          .cancel(socialOperation.id),
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const AppText('停止'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(icon: Icon(Icons.forum_outlined), text: '聊天'),
                  Tab(icon: Icon(Icons.handshake_outlined), text: '正式协商'),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    channels.when(
                      data: (items) => _buildChat(
                        context,
                        project.currentBranchId,
                        items,
                        entityNames,
                      ),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: AppText('$error')),
                    ),
                    interactions.when(
                      data: (items) =>
                          _buildInteractions(context, items, entityNames),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: AppText('$error')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateAmbientChat(BuildContext context) async {
    final coordinator = ref.read(modelRequestCoordinatorProvider);
    final scopeKey = 'social-chat:${widget.projectId}';
    if (coordinator.operationForScope(scopeKey) != null) return;
    setState(() => _generatingSocial = true);
    final operation = coordinator.begin('AI 场外闲聊', scopeKey: scopeKey);
    operation.updateProgress(
      const ModelOperationProgress(
        completed: 0,
        total: 1,
        activeLabels: ['参演者讨论'],
      ),
    );
    try {
      final result = await SocialSimulationService(
        database: ref.read(databaseProvider),
        credentials: ref.read(credentialStoreProvider),
      ).generatePublicDiscussion(projectId: widget.projectId, ambient: true);
      operation.updateProgress(
        const ModelOperationProgress(completed: 1, total: 1),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              result.createdMessages == 0
                  ? '没有可用的 AI 参演者，或本次没有人想发言。'
                  : '${result.invitedActors} 位参演者参与，'
                        '${result.createdMessages} 条消息会按对话顺序错开出现。'
                        '${result.createdChannels > 0 ? '其中有人根据当前局势新建了 ${result.createdChannels} 个私聊或群聊。' : ''}',
            ),
          ),
        );
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText('$error')));
      }
    } finally {
      operation.complete();
      if (mounted) setState(() => _generatingSocial = false);
    }
  }

  Widget _buildChat(
    BuildContext context,
    String branchId,
    List<ChatChannelRecord> allChannels,
    Map<String, String> entityNames,
  ) {
    final viewerId = widget.viewerId;
    final channels = allChannels
        .where((channel) {
          if (viewerId == null ||
              channel.kind == ChatChannelKind.publicLobby.name) {
            return true;
          }
          return _stringList(channel.memberIdsJson).contains(viewerId);
        })
        .toList(growable: false);
    if (channels.isEmpty) {
      return const Center(child: AppText('还没有可见聊天。可以先创建一个群聊。'));
    }
    final selected =
        channels
            .where((channel) => channel.id == _selectedChannelId)
            .firstOrNull ??
        channels.first;
    final replyOperations =
        (ref.watch(activeModelOperationsProvider).value ?? const [])
            .where(
              (operation) =>
                  operation.scopeKey?.startsWith(
                    'social-replies:${selected.id}:',
                  ) ==
                  true,
            )
            .toList(growable: false);
    if (_selectedChannelId != selected.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedChannelId = selected.id);
      });
    }
    final messages = ref.watch(chatMessagesProvider(selected.id));
    final members = _stringList(selected.memberIdsJson);
    final allowedSenders = viewerId == null
        ? selected.kind == ChatChannelKind.publicLobby.name
              ? entityNames.keys.toList(growable: false)
              : members.where(entityNames.containsKey).toList(growable: false)
        : entityNames.containsKey(viewerId)
        ? [viewerId]
        : const <String>[];
    return Row(
      children: [
        SizedBox(
          width: 230,
          child: Card(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                for (final channel in channels)
                  ListTile(
                    selected: channel.id == selected.id,
                    leading: Icon(
                      channel.kind == ChatChannelKind.direct.name
                          ? Icons.person_outline
                          : channel.kind == ChatChannelKind.publicLobby.name
                          ? Icons.public
                          : Icons.groups_outlined,
                    ),
                    title: AppText(channel.title),
                    onTap: () {
                      setState(() => _selectedChannelId = channel.id);
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: Column(
              children: [
                ListTile(
                  title: AppText(selected.title),
                  subtitle: AppText(
                    members.isEmpty
                        ? '公开频道'
                        : members
                              .map((id) => entityNames[id] ?? '未知成员')
                              .join('、'),
                  ),
                  trailing: replyOperations.isEmpty
                      ? null
                      : Wrap(
                          spacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            AppText(
                              replyOperations.length == 1
                                  ? 'AI 正在组织回应'
                                  : '${replyOperations.length} 组 AI 正在回应',
                            ),
                            IconButton(
                              tooltip: appText(context, '停止回应'),
                              onPressed: () {
                                final coordinator = ref.read(
                                  modelRequestCoordinatorProvider,
                                );
                                for (final operation in replyOperations) {
                                  coordinator.cancel(operation.id);
                                }
                              },
                              icon: const Icon(Icons.stop_circle_outlined),
                            ),
                          ],
                        ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: messages.when(
                    data: (items) {
                      _scheduleDeliveryRefresh(items);
                      final delivered = items
                          .where(
                            (message) => !message.deliverAt.isAfter(
                              DateTime.now().toUtc(),
                            ),
                          )
                          .toList(growable: false);
                      if (delivered.isEmpty) {
                        return const Center(child: AppText('这里还没人说话。'));
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: delivered.length,
                        itemBuilder: (context, index) {
                          final message = delivered[index];
                          return ListTile(
                            dense: true,
                            leading: const CircleAvatar(
                              child: Icon(Icons.person_outline, size: 18),
                            ),
                            title: AppText(
                              entityNames[message.senderId] ?? '系统',
                            ),
                            subtitle: SelectableText(message.body),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(child: AppText('$error')),
                  ),
                ),
                if (allowedSenders.isNotEmpty)
                  _ChatComposer(
                    senderIds: allowedSenders,
                    entityNames: entityNames,
                    onSend: (senderId, body) => _sendMessageAndTriggerReplies(
                      context: context,
                      branchId: branchId,
                      channel: selected,
                      senderId: senderId,
                      body: body,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _sendMessageAndTriggerReplies({
    required BuildContext context,
    required String branchId,
    required ChatChannelRecord channel,
    required String senderId,
    required String body,
  }) async {
    final database = ref.read(databaseProvider);
    final sourceMessageId = await database.saveChatMessage(
      projectId: widget.projectId,
      branchId: branchId,
      channelId: channel.id,
      senderId: senderId,
      body: body,
      visibility: channel.kind == ChatChannelKind.publicLobby.name
          ? VisibilityLevel.public
          : VisibilityLevel.restricted,
    );
    final coordinator = ref.read(modelRequestCoordinatorProvider);
    final operation = coordinator.begin(
      'AI 聊天回应：${channel.title}',
      scopeKey: 'social-replies:${channel.id}:$sourceMessageId',
    );
    final service = SocialSimulationService(
      database: database,
      credentials: ref.read(credentialStoreProvider),
    );
    unawaited(() async {
      try {
        final result = await service.generateRepliesToMessage(
          projectId: widget.projectId,
          channelId: channel.id,
          sourceMessageId: sourceMessageId,
          cancellation: operation.cancellation,
          onProgress: (completed, total, actorName) {
            operation.updateProgress(
              ModelOperationProgress(
                completed: completed,
                total: total,
                activeLabels: actorName == null ? const [] : [actorName],
                detail: actorName == null ? null : '$actorName 正在阅读对话',
              ),
            );
          },
        );
        if (context.mounted && result.consideredActors == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: AppText('这个频道里没有可回应的 AI 成员。')),
          );
        } else if (context.mounted && result.createdMessages == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: AppText('AI 成员本次没有成功生成回应，请检查其模型配置。')),
          );
        }
      } on AgentTurnCancelled {
        // The user explicitly stopped the pending replies.
      } on Object catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: AppText('$error')));
        }
      } finally {
        operation.complete();
      }
    }());
  }

  Widget _buildInteractions(
    BuildContext context,
    List<InteractionRecord> allItems,
    Map<String, String> entityNames,
  ) {
    final viewerId = widget.viewerId;
    final items = allItems
        .where((item) {
          if (viewerId == null) return true;
          return item.initiatorId == viewerId ||
              _stringList(item.targetIdsJson).contains(viewerId);
        })
        .toList(growable: false);
    if (items.isEmpty) {
      return const Center(child: AppText('尚无正式协商。交易和谈判不会被默认判定成功。'));
    }
    final threads = <String, List<InteractionRecord>>{};
    for (final item in items) {
      final participants = <String>{
        item.initiatorId,
        ..._stringList(item.targetIdsJson),
      }.toList(growable: false)..sort();
      final key = '${item.kind}:${participants.join('|')}';
      threads.putIfAbsent(key, () => []).add(item);
    }
    final threadItems = threads.values.toList(growable: false)
      ..sort(
        (left, right) => right.first.updatedAt.compareTo(left.first.updatedAt),
      );
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: threadItems.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final thread = threadItems[index];
        final latest = thread.first;
        final participants = <String>{
          for (final item in thread) item.initiatorId,
          for (final item in thread) ..._stringList(item.targetIdsJson),
        }.toList(growable: false);
        final actionable = thread.where((item) {
          final targets = _stringList(item.targetIdsJson);
          return item.status == InteractionStatus.awaitingResponse.name &&
              (viewerId == null || targets.contains(viewerId));
        }).firstOrNull;
        return Card.outlined(
          child: ExpansionTile(
            leading: const Icon(Icons.handshake_outlined),
            title: AppText(
              participants.map((id) => entityNames[id] ?? '未知对象').join(' ↔ '),
            ),
            subtitle: AppText(
              '${_interactionKindLabel(latest.kind)} · '
              '${_interactionStatusLabel(latest.status)} · '
              '${thread.length} 轮往来',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
            children: [
              for (final entry in thread.reversed.indexed) ...[
                _InteractionRound(
                  number: entry.$1 + 1,
                  item: entry.$2,
                  entityNames: entityNames,
                ),
                if (entry.$1 < thread.length - 1) const Divider(height: 24),
              ],
              if (actionable != null) ...[
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppText('等待你的决定'),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _respondInteraction(
                        actionable.id,
                        InteractionStatus.accepted,
                        '接受该提案',
                      ),
                      child: const AppText('接受'),
                    ),
                    OutlinedButton(
                      onPressed: () => _respondInteraction(
                        actionable.id,
                        InteractionStatus.rejected,
                        '拒绝该提案',
                      ),
                      child: const AppText('拒绝'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          _counterInteraction(context, actionable.id),
                      child: const AppText('提出还价'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _createChannel(
    BuildContext context,
    String branchId,
    Map<String, String> entityNames,
  ) async {
    final title = TextEditingController();
    final members = <String>{if (widget.viewerId != null) widget.viewerId!};
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('新建群聊'),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: InputDecoration(
                    labelText: appText(context, '群聊名称'),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in entityNames.entries)
                      FilterChip(
                        label: AppText(entry.value),
                        selected: members.contains(entry.key),
                        onSelected: entry.key == widget.viewerId
                            ? null
                            : (selected) {
                                setDialogState(() {
                                  selected
                                      ? members.add(entry.key)
                                      : members.remove(entry.key);
                                });
                              },
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                title.text.trim().isNotEmpty && members.length >= 2,
              ),
              child: const AppText('创建'),
            ),
          ],
        ),
      ),
    );
    final channelTitle = title.text.trim();
    title.dispose();
    if (accepted != true) return;
    final id = await ref
        .read(databaseProvider)
        .createChatChannel(
          projectId: widget.projectId,
          branchId: branchId,
          kind: members.length == 2
              ? ChatChannelKind.direct
              : ChatChannelKind.group,
          title: channelTitle,
          memberIds: members.toList(growable: false),
          createdById: widget.viewerId,
        );
    if (mounted) setState(() => _selectedChannelId = id);
  }

  Future<void> _createInteraction(
    BuildContext context,
    String branchId,
    Map<String, String> entityNames,
  ) async {
    var initiatorId = widget.viewerId ?? entityNames.keys.first;
    var kind = InteractionKind.negotiation;
    final targets = <String>{};
    final body = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('发起正式协商'),
          content: SizedBox(
            width: 580,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: initiatorId,
                  decoration: InputDecoration(
                    labelText: appText(context, '发起方'),
                  ),
                  items: entityNames.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: AppText(entry.value),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: widget.viewerId != null
                      ? null
                      : (value) {
                          if (value != null) {
                            setDialogState(() {
                              initiatorId = value;
                              targets.remove(value);
                            });
                          }
                        },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<InteractionKind>(
                  initialValue: kind,
                  decoration: InputDecoration(
                    labelText: appText(context, '协商类型'),
                  ),
                  items: InteractionKind.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: AppText(_interactionKindLabel(value.name)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => kind = value);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in entityNames.entries)
                      if (entry.key != initiatorId)
                        FilterChip(
                          label: AppText(entry.value),
                          selected: targets.contains(entry.key),
                          onSelected: (selected) {
                            setDialogState(() {
                              selected
                                  ? targets.add(entry.key)
                                  : targets.remove(entry.key);
                            });
                          },
                        ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: body,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: appText(context, '提案内容与条件'),
                    hintText: appText(context, '写明交换条件、期限和希望对方作出的承诺。'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                targets.isNotEmpty && body.text.trim().isNotEmpty,
              ),
              child: const AppText('送达对方'),
            ),
          ],
        ),
      ),
    );
    final content = body.text.trim();
    body.dispose();
    if (accepted != true) return;
    await ref
        .read(databaseProvider)
        .createInteraction(
          projectId: widget.projectId,
          branchId: branchId,
          initiatorId: initiatorId,
          targetIds: targets.toList(growable: false),
          kind: kind,
          request: {'body': content},
          visibility: VisibilityLevel.restricted,
        );
  }

  Future<void> _respondInteraction(
    String id,
    InteractionStatus status,
    String body,
  ) {
    return ref
        .read(databaseProvider)
        .respondToInteraction(
          interactionId: id,
          status: status,
          response: {'body': body},
          responderId: widget.viewerId,
        );
  }

  Future<void> _counterInteraction(BuildContext context, String id) async {
    final body = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('提出还价'),
        content: TextField(
          controller: body,
          minLines: 3,
          maxLines: 7,
          decoration: InputDecoration(labelText: appText(context, '新的条件')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, body.text.trim().isNotEmpty),
            child: const AppText('送出还价'),
          ),
        ],
      ),
    );
    final content = body.text.trim();
    body.dispose();
    if (accepted == true) {
      await _respondInteraction(id, InteractionStatus.countered, content);
    }
  }
}

class _InteractionRound extends StatelessWidget {
  const _InteractionRound({
    required this.number,
    required this.item,
    required this.entityNames,
  });

  final int number;
  final InteractionRecord item;
  final Map<String, String> entityNames;

  @override
  Widget build(BuildContext context) {
    final request = decodeJsonMap(item.requestJson);
    final response = decodeJsonMap(item.responseJson);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 13, child: AppText('$number')),
              const SizedBox(width: 10),
              Expanded(
                child: AppText(
                  entityNames[item.initiatorId] ?? '未知发起者',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Chip(
                label: AppText(_interactionStatusLabel(item.status)),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: SelectableText(request['body']?.toString() ?? '未填写内容'),
          ),
          if (response.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(_responseText(response, entityNames)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatComposer extends StatefulWidget {
  const _ChatComposer({
    required this.senderIds,
    required this.entityNames,
    required this.onSend,
  });

  final List<String> senderIds;
  final Map<String, String> entityNames;
  final Future<void> Function(String senderId, String body) onSend;

  @override
  State<_ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<_ChatComposer> {
  final _body = TextEditingController();
  late String _senderId = widget.senderIds.first;
  bool _sending = false;

  @override
  void didUpdateWidget(covariant _ChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.senderIds.contains(_senderId)) {
      _senderId = widget.senderIds.first;
    }
  }

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          if (widget.senderIds.length > 1)
            SizedBox(
              width: 150,
              child: DropdownButtonFormField<String>(
                initialValue: _senderId,
                items: widget.senderIds
                    .map(
                      (id) => DropdownMenuItem(
                        value: id,
                        child: AppText(widget.entityNames[id] ?? id),
                      ),
                    )
                    .toList(growable: false),
                onChanged: _sending
                    ? null
                    : (value) {
                        if (value != null) setState(() => _senderId = value);
                      },
              ),
            ),
          if (widget.senderIds.length > 1) const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _body,
              enabled: !_sending,
              decoration: InputDecoration(hintText: appText(context, '说点什么……')),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send_outlined),
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final body = _body.text.trim();
    if (body.isEmpty) return;
    setState(() => _sending = true);
    try {
      await widget.onSend(_senderId, body);
      _body.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

List<String> _stringList(String json) {
  final decoded = jsonDecode(json);
  return decoded is List<Object?>
      ? decoded.whereType<String>().toList(growable: false)
      : const [];
}

String _interactionKindLabel(String value) => switch (value) {
  'trade' => '交易',
  'alliance' => '结盟',
  'support' => '支援',
  'invitation' => '邀请',
  _ => '谈判',
};

String _interactionStatusLabel(String value) => switch (value) {
  'accepted' => '已接受',
  'rejected' => '已拒绝',
  'countered' => '对方提出还价',
  'expired' => '已过期',
  'resolved' => '已完成',
  _ => '等待对方回复',
};

String _responseText(
  Map<String, Object?> response,
  Map<String, String> entityNames,
) {
  final responses = response['responses'] as Map<Object?, Object?>? ?? const {};
  if (responses.isEmpty) {
    return '回复：${response['body']?.toString() ?? response}';
  }
  return responses.entries
      .map((entry) {
        final value = entry.value as Map<Object?, Object?>? ?? const {};
        final status = _interactionStatusLabel(
          value['status']?.toString() ?? '',
        );
        return '${entityNames[entry.key.toString()] ?? '未知回复方'}：$status'
            '${value['body'] == null ? '' : '\n${value['body']}'}';
      })
      .join('\n\n');
}
