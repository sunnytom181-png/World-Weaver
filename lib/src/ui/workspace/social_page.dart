import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../../simulation/social_simulation_service.dart';
import '../../state/providers.dart';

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
    final entityNames = <String, String>{};
    if (widget.viewerId == null) {
      final rawEntities =
          ref.watch(entitiesProvider(widget.projectId)).value ?? const [];
      entityNames.addAll({
        for (final entity in rawEntities) entity.id: entity.name,
      });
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
      entityNames.addAll({
        for (final entity in actorView.entities) entity.id: entity.name,
      });
    }
    final request = (
      projectId: widget.projectId,
      branchId: project.currentBranchId,
    );
    final channels = ref.watch(chatChannelsProvider(request));
    final interactions = ref.watch(interactionsProvider(request));
    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        '场外通讯',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      const AppText('闲聊负责氛围；交易、结盟与谈判必须走正式协商，另一方明确回复后才成立。'),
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
                    onPressed: _generatingSocial
                        ? null
                        : () => _generateAmbientChat(context),
                    icon: _generatingSocial
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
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
    );
  }

  Future<void> _generateAmbientChat(BuildContext context) async {
    setState(() => _generatingSocial = true);
    try {
      final result = await SocialSimulationService(
        database: ref.read(databaseProvider),
        credentials: ref.read(credentialStoreProvider),
      ).generatePublicDiscussion(projectId: widget.projectId, ambient: true);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              result.createdMessages == 0
                  ? '没有可用的 AI 参演者，或本次没有人想发言。'
                  : '${result.invitedActors} 位参演者参与，'
                        '${result.createdMessages} 条消息会在 4–18 秒内陆续出现。',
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
    if (_selectedChannelId != selected.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedChannelId = selected.id);
      });
    }
    final messages = ref.watch(chatMessagesProvider(selected.id));
    final members = _stringList(selected.memberIdsJson);
    final allowedSenders = viewerId == null
        ? members.isEmpty
              ? entityNames.keys.toList(growable: false)
              : members.where(entityNames.containsKey).toList(growable: false)
        : [viewerId];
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
                    onSend: (senderId, body) {
                      return ref
                          .read(databaseProvider)
                          .saveChatMessage(
                            projectId: widget.projectId,
                            branchId: branchId,
                            channelId: selected.id,
                            senderId: senderId,
                            body: body,
                            visibility:
                                selected.kind ==
                                    ChatChannelKind.publicLobby.name
                                ? VisibilityLevel.public
                                : VisibilityLevel.restricted,
                          );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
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
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final targets = _stringList(item.targetIdsJson);
        final request = decodeJsonMap(item.requestJson);
        final response = decodeJsonMap(item.responseJson);
        final awaiting =
            item.status == InteractionStatus.awaitingResponse.name &&
            (viewerId == null || targets.contains(viewerId));
        return Card.outlined(
          child: ExpansionTile(
            leading: const Icon(Icons.handshake_outlined),
            title: AppText(
              '${entityNames[item.initiatorId] ?? '未知发起者'} → '
              '${targets.map((id) => entityNames[id] ?? '未知对象').join('、')}',
            ),
            subtitle: AppText(
              '${_interactionKindLabel(item.kind)} · ${_interactionStatusLabel(item.status)}',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SelectableText(request['body']?.toString() ?? '未填写内容'),
              ),
              if (response.isNotEmpty) ...[
                const Divider(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SelectableText(_responseText(response, entityNames)),
                ),
              ],
              if (awaiting) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _respondInteraction(
                        item.id,
                        InteractionStatus.accepted,
                        '接受该提案',
                      ),
                      child: const AppText('接受'),
                    ),
                    OutlinedButton(
                      onPressed: () => _respondInteraction(
                        item.id,
                        InteractionStatus.rejected,
                        '拒绝该提案',
                      ),
                      child: const AppText('拒绝'),
                    ),
                    OutlinedButton(
                      onPressed: () => _counterInteraction(context, item.id),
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
