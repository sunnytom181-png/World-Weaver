import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import '../attachment_library_dialog.dart';
import '../rule_studio_dialog.dart';
import '../worldbuilding_assistant_dialog.dart';

class WorldPage extends ConsumerStatefulWidget {
  const WorldPage({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends ConsumerState<WorldPage> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(canonDocumentsProvider(widget.projectId));
    final entities = ref.watch(entitiesProvider(widget.projectId));
    return documents.when(
      data: (items) {
        final selectedId = items.any((item) => item.id == _selectedId)
            ? _selectedId
            : items.firstOrNull?.id;
        final selected = items
            .where((item) => item.id == selectedId)
            .firstOrNull;
        final isWide = MediaQuery.sizeOf(context).width >= 760;
        final largeTextMobile =
            !isWide && MediaQuery.textScalerOf(context).scale(1) > 1.5;
        void selectDocument(String id) {
          setState(() => _selectedId = id);
        }

        final header = _PageHeader(
          onAdd: () => _editDocument(context, null),
          onAssist: () => _showAssistant(context),
          onAttachments: () => showDialog<void>(
            context: context,
            builder: (context) =>
                AttachmentLibraryDialog(projectId: widget.projectId),
          ),
          onRules: () => showDialog<void>(
            context: context,
            builder: (context) => RuleStudioDialog(projectId: widget.projectId),
          ),
        );
        final viewer = _DocumentViewer(
          document: selected,
          onEdit: selected == null
              ? null
              : () => _editDocument(context, selected),
        );
        final showGuide = entities.value?.isEmpty ?? false;
        if (largeTextMobile) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              header,
              if (showGuide) ...[
                const SizedBox(height: 12),
                const _WorldGettingStartedCard(),
              ],
              const SizedBox(height: 18),
              SizedBox(
                height: 88,
                child: _DocumentChips(
                  documents: items,
                  selectedId: selectedId,
                  onSelected: selectDocument,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(height: 420, child: viewer),
            ],
          );
        }
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              if (showGuide) ...[
                const SizedBox(height: 12),
                const _WorldGettingStartedCard(),
              ],
              const SizedBox(height: 18),
              Expanded(
                child: isWide
                    ? Row(
                        children: [
                          SizedBox(
                            width: 260,
                            child: _DocumentList(
                              documents: items,
                              selectedId: selectedId,
                              onSelected: selectDocument,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: viewer),
                        ],
                      )
                    : Column(
                        children: [
                          SizedBox(
                            height: 64,
                            child: _DocumentChips(
                              documents: items,
                              selectedId: selectedId,
                              onSelected: selectDocument,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(child: viewer),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
    );
  }

  Future<void> _editDocument(
    BuildContext context,
    CanonDocumentRecord? existing,
  ) async {
    final title = TextEditingController(text: existing?.title);
    final body = TextEditingController(text: existing?.body);
    var status = enumByName(
      CanonStatus.values,
      existing?.status,
      CanonStatus.draft,
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? '新建设定文档' : '编辑设定文档'),
          content: SizedBox(
            width: 680,
            height: 540,
            child: Column(
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: '标题'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CanonStatus>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: '状态'),
                  items: const [
                    DropdownMenuItem(
                      value: CanonStatus.draft,
                      child: Text('草稿 — 不进入 AI 正式上下文'),
                    ),
                    DropdownMenuItem(
                      value: CanonStatus.canon,
                      child: Text('正式设定'),
                    ),
                    DropdownMenuItem(
                      value: CanonStatus.retired,
                      child: Text('已废弃'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => status = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TextField(
                    controller: body,
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      labelText: '内容（支持 Markdown）',
                      alignLabelWithHint: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    final id = existing?.id ?? const Uuid().v4();
    await ref
        .read(databaseProvider)
        .commitCanonDocument(
          id: id,
          projectId: widget.projectId,
          title: title.text.trim(),
          body: body.text,
          status: status,
          sortOrder: existing?.sortOrder ?? 0,
        );
    if (mounted) setState(() => _selectedId = id);
  }

  void _showAssistant(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) =>
          WorldbuildingAssistantDialog(projectId: widget.projectId),
    );
  }
}

class _WorldGettingStartedCard extends StatelessWidget {
  const _WorldGettingStartedCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: '新手下一步。先编辑世界概览，再到实体页建立第一个行动者，最后从推演页开始场景或宏观回合。',
      child: ExcludeSemantics(
        child: Card(
          color: colors.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.route_outlined, color: colors.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '下一步：建立第一个行动者',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '先编辑默认的“世界概览”，再到“实体”页建立人物、组织或国家；'
                        '准备好后从“推演”页开始场景或宏观回合。',
                        style: TextStyle(color: colors.onSecondaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.onAdd,
    required this.onAssist,
    required this.onAttachments,
    required this.onRules,
  });

  final VoidCallback onAdd;
  final VoidCallback onAssist;
  final VoidCallback onAttachments;
  final VoidCallback onRules;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            '世界设定',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '只有标记为“正式”的内容会进入 AI 的世界上下文。',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final actions = <Widget>[
      FilledButton.tonalIcon(
        onPressed: onAssist,
        icon: const Icon(Icons.auto_awesome),
        label: const Text('AI 协助'),
      ),
      FilledButton.tonalIcon(
        onPressed: onRules,
        icon: const Icon(Icons.rule_outlined),
        label: const Text('规则工作室'),
      ),
      FilledButton.tonalIcon(
        onPressed: onAttachments,
        icon: const Icon(Icons.attach_file),
        label: const Text('资源附件'),
      ),
      FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('新建文档'),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var index = 0; index < actions.length; index++) ...[
                      actions[index],
                      if (index < actions.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ],
          );
        }
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(width: 420, child: title),
            ...actions,
          ],
        );
      },
    );
  }
}

class _DocumentList extends StatelessWidget {
  const _DocumentList({
    required this.documents,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CanonDocumentRecord> documents;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final document = documents[index];
          return ListTile(
            selected: document.id == selectedId,
            selectedTileColor: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            leading: Icon(_statusIcon(document.status)),
            title: Text(document.title),
            subtitle: Text(_statusLabel(document.status)),
            onTap: () => onSelected(document.id),
          );
        },
      ),
    );
  }
}

class _DocumentChips extends StatelessWidget {
  const _DocumentChips({
    required this.documents,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CanonDocumentRecord> documents;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: documents.length,
      separatorBuilder: (context, index) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final document = documents[index];
        return ChoiceChip(
          label: Text(document.title),
          selected: document.id == selectedId,
          onSelected: (_) => onSelected(document.id),
        );
      },
    );
  }
}

class _DocumentViewer extends StatelessWidget {
  const _DocumentViewer({required this.document, required this.onEdit});

  final CanonDocumentRecord? document;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final document = this.document;
    if (document == null) {
      return const Card(child: Center(child: Text('新建第一份世界设定')));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    document.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                Chip(
                  avatar: Icon(_statusIcon(document.status), size: 16),
                  label: Text(_statusLabel(document.status)),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onEdit,
                  tooltip: '编辑',
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            const Divider(height: 28),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  document.body,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _statusIcon(String status) => switch (status) {
  'canon' => Icons.verified_outlined,
  'retired' => Icons.archive_outlined,
  _ => Icons.drafts_outlined,
};

String _statusLabel(String status) => switch (status) {
  'canon' => '正式',
  'retired' => '废弃',
  _ => '草稿',
};
