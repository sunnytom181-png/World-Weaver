import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/local_publish_service.dart';
import '../../data/reader_projection.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import 'workspace_feature_scene.dart';

class WritingPage extends ConsumerStatefulWidget {
  const WritingPage({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends ConsumerState<WritingPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _selectedManuscriptId;
  String? _selectedSectionId;
  String? _boundSectionId;
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _notes = TextEditingController();
  final List<Map<String, Object?>> _linkedRefs = [];
  Timer? _saveTimer;
  var _saveStatus = '已保存';
  var _mobilePane = 1;
  ReaderLensKind _readerLens = ReaderLensKind.public;
  String? _readerActorId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _title.addListener(_scheduleSave);
    _body.addListener(_scheduleSave);
    _notes.addListener(_scheduleSave);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _tabController.dispose();
    _title.dispose();
    _body.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WWWorkspaceFeatureScene(
      kind: WorkspaceFeatureKind.writing,
      title: '写作空间',
      subtitle: '把世界分支、人物与推演事件整理成章节，并在作者视角与读者视角之间切换。',
      child: Column(
        children: [
          Container(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: TabBar(
              controller: _tabController,
              tabAlignment: TabAlignment.fill,
              tabs: const [
                Tab(icon: Icon(Icons.edit_note_outlined), text: '写作空间'),
                Tab(icon: Icon(Icons.auto_stories_outlined), text: '阅读与发布'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildStudio(context), _buildReader(context)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudio(BuildContext context) {
    final manuscripts =
        ref.watch(manuscriptsProvider(widget.projectId)).value ?? const [];
    final selectedManuscript =
        manuscripts
            .where((item) => item.id == _selectedManuscriptId)
            .firstOrNull ??
        manuscripts.firstOrNull;
    if (selectedManuscript == null) {
      return _EmptyWriting(onCreate: _createManuscript);
    }
    if (_selectedManuscriptId != selectedManuscript.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedManuscriptId = selectedManuscript.id;
            _selectedSectionId = null;
            _boundSectionId = null;
          });
        }
      });
    }
    final sections =
        ref.watch(manuscriptSectionsProvider(selectedManuscript.id)).value ??
        const [];
    final selectedSection =
        sections.where((item) => item.id == _selectedSectionId).firstOrNull ??
        sections.firstOrNull;
    if (selectedSection != null && _boundSectionId != selectedSection.id) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _bindSection(selectedSection),
      );
    }
    final width = MediaQuery.sizeOf(context).width;
    final outline = _WritingOutline(
      manuscripts: manuscripts,
      selectedManuscriptId: selectedManuscript.id,
      sections: sections,
      selectedSectionId: selectedSection?.id,
      onManuscriptSelected: (id) => setState(() {
        _selectedManuscriptId = id;
        _selectedSectionId = null;
        _boundSectionId = null;
      }),
      onSectionSelected: (id) => setState(() {
        _selectedSectionId = id;
        _boundSectionId = null;
      }),
      onAddManuscript: _createManuscript,
      onAddSection: () => _createSection(selectedManuscript, sections.length),
      onReorderSections: (oldIndex, newIndex) =>
          _reorderSections(sections, oldIndex, newIndex),
    );
    final editor = selectedSection == null
        ? _NoSection(onCreate: () => _createSection(selectedManuscript, 0))
        : _MarkdownEditor(
            title: _title,
            body: _body,
            saveStatus: _saveStatus,
            entities:
                ref.watch(entitiesProvider(widget.projectId)).value ?? const [],
            events: _currentEvents(),
            onInsert: _insertAtSelection,
            onInsertEntity: _insertEntity,
            onInsertEvent: _insertEvent,
          );
    final inspector = selectedSection == null
        ? const SizedBox.shrink()
        : _WritingInspector(
            body: _body.text,
            notes: _notes,
            linkedRefs: _linkedRefs,
          );
    if (width < 720) {
      final panes = [outline, editor, inspector];
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.format_list_bulleted),
                  label: AppText('大纲'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.edit_outlined),
                  label: AppText('正文'),
                ),
                ButtonSegment(
                  value: 2,
                  icon: Icon(Icons.preview_outlined),
                  label: AppText('预览'),
                ),
              ],
              selected: {_mobilePane},
              onSelectionChanged: (value) =>
                  setState(() => _mobilePane = value.first),
            ),
          ),
          Expanded(child: panes[_mobilePane]),
        ],
      );
    }
    if (width < 1080) {
      return Row(
        children: [
          SizedBox(width: 250, child: outline),
          VerticalDivider(color: Theme.of(context).colorScheme.outlineVariant),
          Expanded(child: editor),
        ],
      );
    }
    return Row(
      children: [
        SizedBox(width: 250, child: outline),
        VerticalDivider(color: Theme.of(context).colorScheme.outlineVariant),
        Expanded(flex: 5, child: editor),
        VerticalDivider(color: Theme.of(context).colorScheme.outlineVariant),
        SizedBox(width: 340, child: inspector),
      ],
    );
  }

  Future<void> _reorderSections(
    List<ManuscriptSectionRecord> sections,
    int oldIndex,
    int newIndex,
  ) async {
    if (oldIndex == newIndex) return;
    final reordered = [...sections];
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex.clamp(0, reordered.length).toInt(), moved);
    final database = ref.read(databaseProvider);
    for (var index = 0; index < reordered.length; index++) {
      final section = reordered[index];
      if (section.sortOrder == index) continue;
      await database.saveManuscriptSection(
        id: section.id,
        projectId: section.projectId,
        manuscriptId: section.manuscriptId,
        parentSectionId: section.parentSectionId,
        sortOrder: index,
        title: section.title,
        bodyMarkdown: section.bodyMarkdown,
        notes: section.notes,
        status: section.status,
        linkedRefs: _decodeRefs(section.linkedRefsJson),
        sourceBranchId: section.sourceBranchId,
      );
    }
  }

  Widget _buildReader(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    if (project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final documents =
        ref.watch(canonDocumentsProvider(widget.projectId)).value ?? const [];
    final entities =
        ref.watch(entitiesProvider(widget.projectId)).value ?? const [];
    final relations =
        ref.watch(relationsProvider(widget.projectId)).value ?? const [];
    final maps =
        ref.watch(worldMapsProvider(widget.projectId)).value ?? const [];
    final events =
        ref.watch(branchEventsProvider(project.currentBranchId)).value ??
        const [];
    final manuscripts =
        ref.watch(manuscriptsProvider(widget.projectId)).value ?? const [];
    final attachments =
        ref.watch(attachmentsProvider(widget.projectId)).value ?? const [];
    final features = <MapFeatureRecord>[
      for (final map in maps)
        ...ref.watch(mapFeaturesProvider(map.id)).value ?? const [],
    ];
    final sections = <String, List<ManuscriptSectionRecord>>{
      for (final manuscript in manuscripts)
        manuscript.id:
            ref.watch(manuscriptSectionsProvider(manuscript.id)).value ??
            const [],
    };
    final knowledge =
        _readerLens == ReaderLensKind.actor && _readerActorId != null
        ? ref
                  .watch(
                    entityKnowledgeProvider((
                      projectId: widget.projectId,
                      observerId: _readerActorId!,
                    )),
                  )
                  .value ??
              const <KnowledgeFact>[]
        : const <KnowledgeFact>[];
    final lens = switch (_readerLens) {
      ReaderLensKind.public => const ReaderLens.public(),
      ReaderLensKind.omniscient => const ReaderLens.omniscient(),
      ReaderLensKind.actor => ReaderLens.actor(
        _readerActorId ?? entities.firstOrNull?.id ?? '',
      ),
    };
    final projection = ReaderProjection.build(
      project: project,
      lens: lens,
      documents: documents,
      entities: entities,
      relations: relations,
      maps: maps,
      mapFeatures: features,
      events: events,
      manuscripts: manuscripts,
      manuscriptSections: sections,
      actorKnowledge: knowledge,
    );
    return Column(
      children: [
        _ReaderToolbar(
          lens: _readerLens,
          actorId: _readerActorId,
          entities: entities,
          onLensChanged: (kind) => setState(() {
            _readerLens = kind;
            if (kind == ReaderLensKind.actor) {
              _readerActorId ??= entities.firstOrNull?.id;
            }
          }),
          onActorChanged: (id) => setState(() => _readerActorId = id),
          onExportHtml: () => _exportHtml(projection, attachments),
          onExportMarkdown: () => _exportMarkdown(projection),
        ),
        Expanded(child: _ReaderView(projection: projection)),
      ],
    );
  }

  List<WorldEventRecord> _currentEvents() {
    final project = ref.read(projectProvider(widget.projectId)).value;
    if (project == null) return const [];
    return ref.read(branchEventsProvider(project.currentBranchId)).value ??
        const [];
  }

  void _bindSection(ManuscriptSectionRecord section) {
    if (!mounted) return;
    _saveTimer?.cancel();
    setState(() {
      _boundSectionId = section.id;
      _selectedSectionId = section.id;
      _title.text = section.title;
      _body.text = section.bodyMarkdown;
      _notes.text = section.notes;
      _linkedRefs
        ..clear()
        ..addAll(_decodeRefs(section.linkedRefsJson));
      _saveStatus = '已保存';
    });
  }

  void _scheduleSave() {
    if (_boundSectionId == null) return;
    if (mounted) setState(() => _saveStatus = '等待保存…');
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 650), _saveCurrentSection);
  }

  Future<void> _saveCurrentSection() async {
    final manuscriptId = _selectedManuscriptId;
    final sectionId = _boundSectionId;
    if (manuscriptId == null || sectionId == null) return;
    if (mounted) setState(() => _saveStatus = '正在保存…');
    final sections =
        ref.read(manuscriptSectionsProvider(manuscriptId)).value ?? const [];
    final existing = sections.where((item) => item.id == sectionId).firstOrNull;
    if (existing == null) return;
    await ref
        .read(databaseProvider)
        .saveManuscriptSection(
          id: existing.id,
          projectId: widget.projectId,
          manuscriptId: manuscriptId,
          parentSectionId: existing.parentSectionId,
          sortOrder: existing.sortOrder,
          title: _title.text,
          bodyMarkdown: _body.text,
          notes: _notes.text,
          status: existing.status,
          linkedRefs: _linkedRefs,
          sourceBranchId: existing.sourceBranchId,
        );
    if (mounted) setState(() => _saveStatus = '已保存');
  }

  Future<void> _createManuscript() async {
    final title = TextEditingController(text: '未命名作品');
    final synopsis = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('新建作品'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                autofocus: true,
                decoration: const InputDecoration(labelText: '作品名称'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: synopsis,
                maxLines: 3,
                decoration: const InputDecoration(labelText: '简介'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('创建'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final project = ref.read(projectProvider(widget.projectId)).value;
    final id = await ref
        .read(databaseProvider)
        .saveManuscript(
          projectId: widget.projectId,
          title: title.text,
          synopsis: synopsis.text,
          sourceBranchId: project?.currentBranchId,
        );
    await ref
        .read(databaseProvider)
        .saveManuscriptSection(
          projectId: widget.projectId,
          manuscriptId: id,
          sortOrder: 0,
          title: '第一章',
          bodyMarkdown: '',
          sourceBranchId: project?.currentBranchId,
        );
    if (mounted) setState(() => _selectedManuscriptId = id);
  }

  Future<void> _createSection(
    ManuscriptRecord manuscript,
    int sortOrder,
  ) async {
    final project = ref.read(projectProvider(widget.projectId)).value;
    final id = await ref
        .read(databaseProvider)
        .saveManuscriptSection(
          projectId: widget.projectId,
          manuscriptId: manuscript.id,
          sortOrder: sortOrder,
          title: '新章节',
          bodyMarkdown: '',
          sourceBranchId: project?.currentBranchId,
        );
    if (mounted) {
      setState(() {
        _selectedSectionId = id;
        _boundSectionId = null;
      });
    }
  }

  void _insertAtSelection(String before, [String after = '']) {
    final selection = _body.selection;
    final start = selection.isValid ? selection.start : _body.text.length;
    final end = selection.isValid ? selection.end : _body.text.length;
    final selected = _body.text.substring(start, end);
    final replacement = '$before$selected$after';
    _body.value = TextEditingValue(
      text: _body.text.replaceRange(start, end, replacement),
      selection: TextSelection.collapsed(offset: start + replacement.length),
    );
  }

  void _insertEntity(WorldEntityRecord entity) {
    _linkedRefs.removeWhere((item) => item['id'] == entity.id);
    _linkedRefs.add({'kind': 'entity', 'id': entity.id, 'label': entity.name});
    _insertAtSelection('[${entity.name}](world://entity/${entity.id})');
  }

  void _insertEvent(WorldEventRecord event) {
    _linkedRefs.removeWhere((item) => item['id'] == event.id);
    _linkedRefs.add({
      'kind': 'event',
      'id': event.id,
      'label': event.eventType,
    });
    _insertAtSelection(
      '\n> 推演事件 #${event.sequence} · ${event.eventType}\n> ${event.publicNarrative.trim().isEmpty ? '该事件没有公开叙事。' : event.publicNarrative}\n',
    );
  }

  Future<void> _exportHtml(
    ReaderProjection projection,
    List<AttachmentRecord> attachments,
  ) async {
    final path = await const LocalPublishService().exportHtml(
      projection: projection,
      attachments: attachments,
      appearance: ref.read(
        effectiveProjectAppearanceProvider(widget.projectId),
      ),
    );
    if (path != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText('离线 HTML 已导出：$path')));
    }
  }

  Future<void> _exportMarkdown(ReaderProjection projection) async {
    final path = await const LocalPublishService().exportMarkdownFolder(
      projection: projection,
    );
    if (path != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText('Markdown 已导出：$path')));
    }
  }
}

class _EmptyWriting extends StatelessWidget {
  const _EmptyWriting({required this.onCreate});
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_note_outlined, size: 46, color: colors.primary),
                const SizedBox(height: 16),
                AppText(
                  '把活世界写成作品',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                AppText(
                  '在章节中引用人物、地点和已经发生的推演事件。写作内容不会因为切换分支而丢失。',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add),
                  label: const AppText('创建第一部作品'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WritingOutline extends StatelessWidget {
  const _WritingOutline({
    required this.manuscripts,
    required this.selectedManuscriptId,
    required this.sections,
    required this.selectedSectionId,
    required this.onManuscriptSelected,
    required this.onSectionSelected,
    required this.onAddManuscript,
    required this.onAddSection,
    required this.onReorderSections,
  });
  final List<ManuscriptRecord> manuscripts;
  final String selectedManuscriptId;
  final List<ManuscriptSectionRecord> sections;
  final String? selectedSectionId;
  final ValueChanged<String> onManuscriptSelected;
  final ValueChanged<String> onSectionSelected;
  final VoidCallback onAddManuscript;
  final VoidCallback onAddSection;
  final void Function(int oldIndex, int newIndex) onReorderSections;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: DropdownButtonFormField<String>(
            initialValue: selectedManuscriptId,
            decoration: const InputDecoration(labelText: '作品'),
            items: [
              for (final manuscript in manuscripts)
                DropdownMenuItem(
                  value: manuscript.id,
                  child: AppText(manuscript.title),
                ),
            ],
            onChanged: (value) {
              if (value != null) onManuscriptSelected(value);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  '章节大纲',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: '添加作品',
                onPressed: onAddManuscript,
                icon: const Icon(Icons.library_add_outlined),
              ),
              IconButton.filledTonal(
                tooltip: '添加章节',
                onPressed: onAddSection,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: sections.length,
            onReorderItem: onReorderSections,
            itemBuilder: (context, index) {
              final section = sections[index];
              return ListTile(
                key: ValueKey(section.id),
                selected: section.id == selectedSectionId,
                leading: const Icon(Icons.drag_indicator),
                title: AppText(
                  section.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: AppText(
                  section.status == 'draft' ? '草稿' : section.status,
                ),
                onTap: () => onSectionSelected(section.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NoSection extends StatelessWidget {
  const _NoSection({required this.onCreate});
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton.icon(
      onPressed: onCreate,
      icon: const Icon(Icons.add),
      label: const AppText('添加章节'),
    ),
  );
}

class _MarkdownEditor extends StatelessWidget {
  const _MarkdownEditor({
    required this.title,
    required this.body,
    required this.saveStatus,
    required this.entities,
    required this.events,
    required this.onInsert,
    required this.onInsertEntity,
    required this.onInsertEvent,
  });
  final TextEditingController title;
  final TextEditingController body;
  final String saveStatus;
  final List<WorldEntityRecord> entities;
  final List<WorldEventRecord> events;
  final void Function(String before, [String after]) onInsert;
  final ValueChanged<WorldEntityRecord> onInsertEntity;
  final ValueChanged<WorldEventRecord> onInsertEvent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: title,
                  style: Theme.of(context).textTheme.titleLarge,
                  decoration: const InputDecoration(labelText: '章节标题'),
                ),
              ),
              const SizedBox(width: 12),
              AppText(
                saveStatus,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: saveStatus == '已保存' ? colors.primary : colors.tertiary,
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              IconButton(
                tooltip: '标题',
                onPressed: () => onInsert('## '),
                icon: const Icon(Icons.title),
              ),
              IconButton(
                tooltip: '粗体',
                onPressed: () => onInsert('**', '**'),
                icon: const Icon(Icons.format_bold),
              ),
              IconButton(
                tooltip: '引用',
                onPressed: () => onInsert('> '),
                icon: const Icon(Icons.format_quote),
              ),
              IconButton(
                tooltip: '列表',
                onPressed: () => onInsert('- '),
                icon: const Icon(Icons.format_list_bulleted),
              ),
              IconButton(
                tooltip: '分隔线',
                onPressed: () => onInsert('\n---\n'),
                icon: const Icon(Icons.horizontal_rule),
              ),
              PopupMenuButton<String>(
                tooltip: '引用人物',
                icon: const Icon(Icons.person_add_alt),
                onSelected: (id) {
                  final entity = entities
                      .where((item) => item.id == id)
                      .firstOrNull;
                  if (entity != null) onInsertEntity(entity);
                },
                itemBuilder: (context) => [
                  for (final entity in entities)
                    PopupMenuItem(
                      value: entity.id,
                      child: AppText(entity.name),
                    ),
                ],
              ),
              PopupMenuButton<String>(
                tooltip: '引用推演事件',
                icon: const Icon(Icons.bolt_outlined),
                onSelected: (id) {
                  final event = events
                      .where((item) => item.id == id)
                      .firstOrNull;
                  if (event != null) onInsertEvent(event);
                },
                itemBuilder: (context) => [
                  for (final event in events.reversed.take(20))
                    PopupMenuItem(
                      value: event.id,
                      child: AppText('#${event.sequence} ${event.eventType}'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: TextField(
              controller: body,
              expands: true,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                hintText: '从这一章开始写。使用工具栏引用人物或已经发生的事件。',
                alignLabelWithHint: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WritingInspector extends StatefulWidget {
  const _WritingInspector({
    required this.body,
    required this.notes,
    required this.linkedRefs,
  });
  final String body;
  final TextEditingController notes;
  final List<Map<String, Object?>> linkedRefs;

  @override
  State<_WritingInspector> createState() => _WritingInspectorState();
}

class _WritingInspectorState extends State<_WritingInspector> {
  var _tab = 0;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: AppText('预览')),
              ButtonSegment(value: 1, label: AppText('笔记')),
              ButtonSegment(value: 2, label: AppText('引用')),
            ],
            selected: {_tab},
            onSelectionChanged: (value) => setState(() => _tab = value.first),
          ),
        ),
        Expanded(
          child: switch (_tab) {
            0 => Markdown(
              data: widget.body,
              selectable: true,
              padding: const EdgeInsets.all(16),
            ),
            1 => Padding(
              padding: const EdgeInsets.all(14),
              child: TextField(
                controller: widget.notes,
                expands: true,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(hintText: '人物动机、伏笔、修改提醒……'),
              ),
            ),
            _ => ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final ref in widget.linkedRefs)
                  ListTile(
                    leading: Icon(
                      ref['kind'] == 'event'
                          ? Icons.bolt_outlined
                          : Icons.person_outline,
                    ),
                    title: AppText(
                      ref['label']?.toString() ?? ref['id']?.toString() ?? '引用',
                    ),
                  ),
                if (widget.linkedRefs.isEmpty) const AppText('这一章还没有关联世界内容。'),
              ],
            ),
          },
        ),
      ],
    );
  }
}

class _ReaderToolbar extends StatelessWidget {
  const _ReaderToolbar({
    required this.lens,
    required this.actorId,
    required this.entities,
    required this.onLensChanged,
    required this.onActorChanged,
    required this.onExportHtml,
    required this.onExportMarkdown,
  });
  final ReaderLensKind lens;
  final String? actorId;
  final List<WorldEntityRecord> entities;
  final ValueChanged<ReaderLensKind> onLensChanged;
  final ValueChanged<String?> onActorChanged;
  final VoidCallback onExportHtml;
  final VoidCallback onExportMarkdown;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<ReaderLensKind>(
            segments: const [
              ButtonSegment(value: ReaderLensKind.public, label: AppText('公开')),
              ButtonSegment(
                value: ReaderLensKind.omniscient,
                label: AppText('全知'),
              ),
              ButtonSegment(value: ReaderLensKind.actor, label: AppText('角色')),
            ],
            selected: {lens},
            onSelectionChanged: (value) => onLensChanged(value.first),
          ),
          if (lens == ReaderLensKind.actor)
            DropdownButton<String>(
              value: entities.any((item) => item.id == actorId)
                  ? actorId
                  : null,
              hint: const AppText('选择角色'),
              items: [
                for (final entity in entities)
                  DropdownMenuItem(
                    value: entity.id,
                    child: AppText(entity.name),
                  ),
              ],
              onChanged: onActorChanged,
            ),
          OutlinedButton.icon(
            onPressed: onExportHtml,
            icon: const Icon(Icons.html),
            label: const AppText('离线 HTML'),
          ),
          OutlinedButton.icon(
            onPressed: onExportMarkdown,
            icon: const Icon(Icons.folder_zip_outlined),
            label: const AppText('Markdown 文件夹'),
          ),
        ],
      ),
    );
  }
}

class _ReaderView extends StatelessWidget {
  const _ReaderView({required this.projection});
  final ReaderProjection projection;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 60),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WORLD WEAVER READER',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 8),
                AppText(
                  projection.title,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                AppText(
                  projection.description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 26),
                for (final section in projection.sections) ...[
                  Divider(color: colors.outlineVariant),
                  const SizedBox(height: 16),
                  AppText(
                    section.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  MarkdownBody(data: section.markdown, selectable: true),
                  const SizedBox(height: 24),
                ],
                if (projection.sections.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: AppText('当前视角没有可以阅读的公开内容。'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

List<Map<String, Object?>> _decodeRefs(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List<Object?>) return const [];
  return decoded
      .whereType<Map<Object?, Object?>>()
      .map((item) => item.map((key, value) => MapEntry(key.toString(), value)))
      .toList(growable: false);
}
