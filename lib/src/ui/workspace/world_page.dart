import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import '../attachment_library_dialog.dart';
import '../motion.dart';
import '../rule_studio_dialog.dart';
import '../worldbuilding_assistant_dialog.dart';

class WorldPage extends ConsumerStatefulWidget {
  const WorldPage({
    super.key,
    required this.projectId,
    this.tutorialAiTargetKey,
  });

  final String projectId;
  final GlobalKey? tutorialAiTargetKey;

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
        final premiumLayout =
            MediaQuery.sizeOf(context).width >= 1050 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.4;
        final largeTextMobile =
            !isWide && MediaQuery.textScalerOf(context).scale(1) > 1.5;
        void selectDocument(String id) {
          setState(() => _selectedId = id);
        }

        if (premiumLayout) {
          return _PremiumWorldStudio(
            documents: items,
            selected: selected,
            selectedId: selectedId,
            showGuide: entities.value?.isEmpty ?? false,
            onSelected: selectDocument,
            onAdd: () => _editDocument(context, null),
            onEdit: selected == null
                ? null
                : () => _editDocument(context, selected),
            onAssist: (brief) => _showAssistant(
              context,
              initialBrief: brief,
              contextDocumentId: selected?.id,
            ),
            onCompleteBuild: () => _showAssistant(
              context,
              completeWorldBuild: true,
              initialBrief:
                  '请一键完善这个世界所需的核心资料：分篇补全世界背景，'
                  '创建主要参演政权与关键角色，规划大阵营和下级派系，'
                  '补充成员归属与有叙事作用的关系。所有内容必须沿用世界名称、创建简介和已有正式设定。',
            ),
            onAttachments: () => showDialog<void>(
              context: context,
              builder: (context) =>
                  AttachmentLibraryDialog(projectId: widget.projectId),
            ),
            onRules: () => showDialog<void>(
              context: context,
              builder: (context) =>
                  RuleStudioDialog(projectId: widget.projectId),
            ),
            tutorialAiTargetKey: widget.tutorialAiTargetKey,
          );
        }

        final header = _PageHeader(
          onAdd: () => _editDocument(context, null),
          onAssist: () =>
              _showAssistant(context, contextDocumentId: selected?.id),
          onCompleteBuild: () => _showAssistant(
            context,
            completeWorldBuild: true,
            initialBrief:
                '请一键完善这个世界所需的核心资料：分篇补全世界背景，'
                '创建主要参演政权与关键角色，规划大阵营和下级派系，'
                '补充成员归属与有叙事作用的关系。所有内容必须沿用世界名称、创建简介和已有正式设定。',
          ),
          onAttachments: () => showDialog<void>(
            context: context,
            builder: (context) =>
                AttachmentLibraryDialog(projectId: widget.projectId),
          ),
          onRules: () => showDialog<void>(
            context: context,
            builder: (context) => RuleStudioDialog(projectId: widget.projectId),
          ),
          tutorialAiTargetKey: widget.tutorialAiTargetKey,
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
      error: (error, stackTrace) => Center(child: AppText(error.toString())),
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
          title: AppText(existing == null ? '新建设定文档' : '编辑设定文档'),
          content: SizedBox(
            width: 680,
            height: 540,
            child: Column(
              children: [
                TextField(
                  controller: title,
                  decoration: InputDecoration(
                    labelText: appText(context, '标题'),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CanonStatus>(
                  initialValue: status,
                  decoration: InputDecoration(
                    labelText: appText(context, '状态'),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: CanonStatus.draft,
                      child: AppText('草稿 — 不进入 AI 正式上下文'),
                    ),
                    DropdownMenuItem(
                      value: CanonStatus.canon,
                      child: AppText('正式设定'),
                    ),
                    DropdownMenuItem(
                      value: CanonStatus.retired,
                      child: AppText('已废弃'),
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
                    decoration: InputDecoration(
                      labelText: appText(context, '内容（支持 Markdown）'),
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
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const AppText('保存'),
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

  void _showAssistant(
    BuildContext context, {
    String initialBrief = '',
    String? contextDocumentId,
    bool completeWorldBuild = false,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => WorldbuildingAssistantDialog(
        projectId: widget.projectId,
        initialBrief: initialBrief,
        contextDocumentId: contextDocumentId,
        completeWorldBuild: completeWorldBuild,
      ),
    );
  }
}

class _PremiumWorldStudio extends StatelessWidget {
  const _PremiumWorldStudio({
    required this.documents,
    required this.selected,
    required this.selectedId,
    required this.showGuide,
    required this.onSelected,
    required this.onAdd,
    required this.onEdit,
    required this.onAssist,
    required this.onCompleteBuild,
    required this.onAttachments,
    required this.onRules,
    required this.tutorialAiTargetKey,
  });

  final List<CanonDocumentRecord> documents;
  final CanonDocumentRecord? selected;
  final String? selectedId;
  final bool showGuide;
  final ValueChanged<String> onSelected;
  final VoidCallback onAdd;
  final VoidCallback? onEdit;
  final ValueChanged<String> onAssist;
  final VoidCallback onCompleteBuild;
  final VoidCallback onAttachments;
  final VoidCallback onRules;
  final GlobalKey? tutorialAiTargetKey;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surface,
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            color: colors.surfaceContainerLowest,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        '世界设定',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      AppText(
                        '只有标记为“正式”的内容会进入 AI 的世界上下文。',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: appText(context, '更多世界工具'),
                  onSelected: (value) {
                    switch (value) {
                      case 'rules':
                        onRules();
                        break;
                      case 'attachments':
                        onAttachments();
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'rules', child: AppText('规则工作室')),
                    PopupMenuItem(value: 'attachments', child: AppText('资源附件')),
                  ],
                  icon: const Icon(Icons.more_horiz),
                ),
                const SizedBox(width: 4),
                PressableScale(
                  child: OutlinedButton.icon(
                    onPressed: onCompleteBuild,
                    icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
                    label: const AppText('AI 一键完善资料'),
                  ),
                ),
                const SizedBox(width: 8),
                KeyedSubtree(
                  key: tutorialAiTargetKey,
                  child: PressableScale(
                    child: FilledButton.tonalIcon(
                      onPressed: () => onAssist(
                        selected == null
                            ? ''
                            : '请围绕“${selected!.title}”补充世界背景，'
                                  '保持与已有正式设定一致，并明确列出待确认之处。',
                      ),
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: const AppText('AI 协助'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PressableScale(
                  child: FilledButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add, size: 18),
                    label: const AppText('新建文档'),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: colors.outlineVariant),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 240,
                  child: _PremiumDocumentIndex(
                    documents: documents,
                    selectedId: selectedId,
                    onSelected: onSelected,
                  ),
                ),
                VerticalDivider(color: colors.outlineVariant),
                Expanded(
                  child: _PremiumDocumentViewer(
                    document: selected,
                    showGuide: showGuide,
                    onEdit: onEdit,
                  ),
                ),
                VerticalDivider(color: colors.outlineVariant),
                SizedBox(
                  width: 296,
                  child: _WorldContextAssistant(
                    document: selected,
                    onAssist: onAssist,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumDocumentIndex extends StatelessWidget {
  const _PremiumDocumentIndex({
    required this.documents,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CanonDocumentRecord> documents;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerLowest,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    '文档大纲',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                AppText(
                  '${documents.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          for (final document in documents)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: InkWell(
                onTap: () => onSelected(document.id),
                borderRadius: BorderRadius.circular(7),
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.easeOut,
                  constraints: const BoxConstraints(minHeight: 54),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: document.id == selectedId
                        ? colors.primaryContainer
                        : Colors.transparent,
                    border: Border(
                      left: BorderSide(
                        color: document.id == selectedId
                            ? colors.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _statusIcon(document.status),
                        size: 17,
                        color: document.id == selectedId
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              document.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontWeight: document.id == selectedId
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                            AppText(
                              _statusLabel(document.status),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PremiumDocumentViewer extends StatelessWidget {
  const _PremiumDocumentViewer({
    required this.document,
    required this.showGuide,
    required this.onEdit,
  });

  final CanonDocumentRecord? document;
  final bool showGuide;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final document = this.document;
    if (document == null) {
      return const Center(child: AppText('新建第一份世界设定'));
    }
    return ColoredBox(
      color: colors.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(42, 30, 42, 64),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppText(
                      document.title,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  Chip(
                    avatar: Icon(_statusIcon(document.status), size: 15),
                    label: AppText(_statusLabel(document.status)),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: appText(context, '编辑'),
                    onPressed: onEdit,
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              if (showGuide) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.route_outlined,
                        size: 19,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: AppText(
                          '下一步：建立第一个行动者。先完成世界概览，'
                          '再到“人物与政权”中建立角色或组织。',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
              ],
              SelectableText(
                document.body,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldContextAssistant extends StatefulWidget {
  const _WorldContextAssistant({
    required this.document,
    required this.onAssist,
  });

  final CanonDocumentRecord? document;
  final ValueChanged<String> onAssist;

  @override
  State<_WorldContextAssistant> createState() => _WorldContextAssistantState();
}

class _WorldContextAssistantState extends State<_WorldContextAssistant> {
  late final TextEditingController _prompt;
  String? _seededPrompt;

  @override
  void initState() {
    super.initState();
    _prompt = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextSeed = appText(context, '请补充这份世界背景，列出主要冲突、社会秩序和需要我决定的问题。');
    if (_prompt.text.isEmpty || _prompt.text == _seededPrompt) {
      _prompt.text = nextSeed;
      _seededPrompt = nextSeed;
    }
  }

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerLowest,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        children: [
          AppText('AI 背景草稿', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 2),
          AppText(
            widget.document == null
                ? '参考当前正式世界设定'
                : '当前文档：${widget.document!.title}',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _prompt,
            minLines: 5,
            maxLines: 7,
            maxLength: 260,
            decoration: InputDecoration(
              hintText: appText(context, '告诉 AI 想补充哪一部分…'),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          PressableScale(
            child: FilledButton.icon(
              onPressed: () => widget.onAssist(_prompt.text.trim()),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const AppText('生成待审核草案'),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  '生成内容先保存在草稿里，确认后才会写入正式设定。',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
      label: '新手下一步。先编辑世界概览，再到实体页建立第一个行动者，最后从推演页开始第一个回合。',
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
                      AppText(
                        '下一步：建立第一个行动者',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      AppText(
                        '先编辑默认的“世界概览”，再到“实体”页建立人物、组织或国家；'
                        '准备好后从“推演”页开始第一个回合。',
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
    required this.onCompleteBuild,
    required this.onAttachments,
    required this.onRules,
    required this.tutorialAiTargetKey,
  });

  final VoidCallback onAdd;
  final VoidCallback onAssist;
  final VoidCallback onCompleteBuild;
  final VoidCallback onAttachments;
  final VoidCallback onRules;
  final GlobalKey? tutorialAiTargetKey;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: AppText(
            '世界设定',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 4),
        AppText(
          '只有标记为“正式”的内容会进入 AI 的世界上下文。',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final actions = <Widget>[
      OutlinedButton.icon(
        onPressed: onCompleteBuild,
        icon: const Icon(Icons.auto_fix_high_outlined),
        label: const AppText('AI 一键完善资料'),
      ),
      KeyedSubtree(
        key: tutorialAiTargetKey,
        child: FilledButton.tonalIcon(
          onPressed: onAssist,
          icon: const Icon(Icons.auto_awesome),
          label: const AppText('AI 协助'),
        ),
      ),
      FilledButton.tonalIcon(
        onPressed: onRules,
        icon: const Icon(Icons.rule_outlined),
        label: const AppText('规则工作室'),
      ),
      FilledButton.tonalIcon(
        onPressed: onAttachments,
        icon: const Icon(Icons.attach_file),
        label: const AppText('资源附件'),
      ),
      FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.note_add_outlined),
        label: const AppText('新建文档'),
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
            title: AppText(document.title),
            subtitle: AppText(_statusLabel(document.status)),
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
          label: AppText(document.title),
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
      return const Card(child: Center(child: AppText('新建第一份世界设定')));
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
                  child: AppText(
                    document.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                Chip(
                  avatar: Icon(_statusIcon(document.status), size: 16),
                  label: AppText(_statusLabel(document.status)),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onEdit,
                  tooltip: appText(context, '编辑'),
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
