import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_database.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../../state/providers.dart';

class WorldCanvasPage extends ConsumerStatefulWidget {
  const WorldCanvasPage({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<WorldCanvasPage> createState() => _WorldCanvasPageState();
}

class _WorldCanvasPageState extends ConsumerState<WorldCanvasPage> {
  static const _surface = 'world_canvas';
  static const _canvasSize = Size(1800, 1100);

  final _transform = TransformationController();
  final _nodes = <String, _CanvasNode>{};
  final _edges = <_CanvasEdge>[];
  final _selection = <String>{};
  Timer? _saveTimer;
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  @override
  void didUpdateWidget(covariant WorldCanvasPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _nodes.clear();
      _edges.clear();
      _selection.clear();
      _loaded = false;
      unawaited(_restore());
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entities =
        ref.watch(entitiesProvider(widget.projectId)).value ?? const [];
    final documents =
        ref.watch(canonDocumentsProvider(widget.projectId)).value ?? const [];
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final events = project == null
        ? const <WorldEventRecord>[]
        : ref.watch(branchEventsProvider(project.currentBranchId)).value ??
              const [];
    final maps =
        ref.watch(worldMapsProvider(widget.projectId)).value ?? const [];
    final live = _CanvasLiveIndex(
      entities: entities,
      documents: documents,
      events: events,
      maps: maps,
    );
    final wide = MediaQuery.sizeOf(context).width >= 760;

    return Column(
      children: [
        _CanvasToolbar(
          selectedCount: _selection.length,
          onAdd: () => _showAdd(context, live),
          onConnect: _selection.length == 2 ? _connectSelected : null,
          onGroup: _selection.length >= 2 ? _groupSelected : null,
          onConfirmRelation: _canConfirmEntityRelation(live)
              ? () => _confirmRelation(context, live)
              : null,
          onArrange: _nodes.isEmpty ? null : _autoArrange,
          onDelete: _selection.isEmpty ? null : _removeSelected,
          onResetView: _resetView,
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  child: _loaded
                      ? InteractiveViewer(
                          transformationController: _transform,
                          constrained: false,
                          minScale: 0.35,
                          maxScale: 2.5,
                          boundaryMargin: const EdgeInsets.all(240),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onLongPressStart: (details) => _showAdd(
                              context,
                              live,
                              position: details.localPosition,
                            ),
                            onTap: () => setState(_selection.clear),
                            child: SizedBox.fromSize(
                              size: _canvasSize,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _CanvasPainter(
                                        nodes: _nodes,
                                        edges: _edges,
                                        selected: _selection,
                                      ),
                                    ),
                                  ),
                                  for (final node in _nodes.values)
                                    Positioned(
                                      left: node.position.dx,
                                      top: node.position.dy,
                                      width: 196,
                                      height: 104,
                                      child: _CanvasNodeCard(
                                        node: node,
                                        title: live.titleFor(node),
                                        selected: _selection.contains(node.id),
                                        onTap: () => _toggleSelection(node.id),
                                        onDrag: (delta) =>
                                            _moveNode(node.id, delta),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                ),
              ),
              if (_nodes.isEmpty && _loaded)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.dashboard_customize_outlined,
                                  size: 48,
                                ),
                                const SizedBox(height: 12),
                                AppText(
                                  '把人物、国家、地点、事件和文档放到同一张构思画布',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                const AppText(
                                  '节点只引用原始资料；画布连线在你确认前不会变成正式世界关系。',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!wide && _selection.isNotEmpty)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: Card(
                      margin: const EdgeInsets.all(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppText('已选择 ${_selection.length} 个节点'),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => setState(_selection.clear),
                              child: const AppText('取消选择'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _restore() async {
    final draft = await ref
        .read(databaseProvider)
        .loadWorkspaceDraft(
          projectId: widget.projectId,
          surface: _surface,
          contextKey: 'main',
        );
    if (!mounted) return;
    if (draft != null) {
      final payload = decodeJsonMap(draft.payloadJson);
      final rawNodes = payload['nodes'] as List<Object?>? ?? const [];
      final rawEdges = payload['edges'] as List<Object?>? ?? const [];
      for (final raw in rawNodes.whereType<Map<Object?, Object?>>()) {
        final node = _CanvasNode.fromJson(raw);
        _nodes[node.id] = node;
      }
      for (final raw in rawEdges.whereType<Map<Object?, Object?>>()) {
        final edge = _CanvasEdge.fromJson(raw);
        if (_nodes.containsKey(edge.sourceId) &&
            _nodes.containsKey(edge.targetId)) {
          _edges.add(edge);
        }
      }
    }
    setState(() => _loaded = true);
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(
        ref
            .read(databaseProvider)
            .saveWorkspaceDraft(
              projectId: widget.projectId,
              surface: _surface,
              contextKey: 'main',
              payload: {
                'version': 1,
                'nodes': [for (final node in _nodes.values) node.toJson()],
                'edges': [for (final edge in _edges) edge.toJson()],
              },
              status: 'layout',
            ),
      );
    });
  }

  Future<void> _showAdd(
    BuildContext context,
    _CanvasLiveIndex live, {
    Offset? position,
  }) async {
    final choice = await showModalBottomSheet<_CanvasAddChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) => _CanvasAddSheet(live: live),
    );
    if (choice == null) return;
    final nodePosition = position ?? _nextPosition();
    final id = choice.kind == _CanvasNodeKind.note
        ? const Uuid().v4()
        : '${choice.kind.name}:${choice.referenceId}';
    if (_nodes.containsKey(id)) {
      setState(() {
        _selection
          ..clear()
          ..add(id);
      });
      return;
    }
    setState(() {
      _nodes[id] = _CanvasNode(
        id: id,
        kind: choice.kind,
        referenceId: choice.referenceId,
        note: choice.note,
        position: Offset(
          nodePosition.dx.clamp(0, _canvasSize.width - 196),
          nodePosition.dy.clamp(0, _canvasSize.height - 104),
        ),
      );
      _selection
        ..clear()
        ..add(id);
    });
    _scheduleSave();
  }

  Offset _nextPosition() {
    final index = _nodes.length;
    return Offset(90 + (index % 6) * 250, 90 + (index ~/ 6) * 150);
  }

  void _toggleSelection(String id) {
    setState(() {
      if (!_selection.add(id)) _selection.remove(id);
    });
  }

  void _moveNode(String id, Offset delta) {
    final node = _nodes[id];
    if (node == null) return;
    final scale = _transform.value.getMaxScaleOnAxis();
    final next = node.position + delta / scale;
    setState(() {
      _nodes[id] = node.copyWith(
        position: Offset(
          next.dx.clamp(0, _canvasSize.width - 196),
          next.dy.clamp(0, _canvasSize.height - 104),
        ),
      );
    });
    _scheduleSave();
  }

  void _connectSelected() {
    final ids = _selection.toList(growable: false);
    if (ids.length != 2 ||
        _edges.any(
          (edge) =>
              edge.sourceId == ids[0] && edge.targetId == ids[1] ||
              edge.sourceId == ids[1] && edge.targetId == ids[0],
        )) {
      return;
    }
    setState(() {
      _edges.add(
        _CanvasEdge(id: const Uuid().v4(), sourceId: ids[0], targetId: ids[1]),
      );
    });
    _scheduleSave();
  }

  void _groupSelected() {
    final groupId = const Uuid().v4();
    setState(() {
      for (final id in _selection) {
        final node = _nodes[id];
        if (node != null) _nodes[id] = node.copyWith(groupId: groupId);
      }
    });
    _scheduleSave();
  }

  bool _canConfirmEntityRelation(_CanvasLiveIndex live) {
    if (_selection.length != 2) return false;
    return _selection
        .map((id) => _nodes[id])
        .whereType<_CanvasNode>()
        .every((node) => node.kind == _CanvasNodeKind.entity);
  }

  Future<void> _confirmRelation(
    BuildContext context,
    _CanvasLiveIndex live,
  ) async {
    final selected = _selection.map((id) => _nodes[id]!).toList();
    final type = await _askRelationType(context);
    if (type == null) return;
    await ref
        .read(databaseProvider)
        .commitRelation(
          RelationEdge(
            id: const Uuid().v4(),
            projectId: widget.projectId,
            sourceId: selected[0].referenceId!,
            targetId: selected[1].referenceId!,
            type: type,
          ),
        );
    if (mounted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            '已建立正式关系：${live.titleFor(selected[0])} → ${live.titleFor(selected[1])}',
          ),
        ),
      );
    }
  }

  void _autoArrange() {
    final nodes = _nodes.values.toList(growable: false);
    setState(() {
      for (var index = 0; index < nodes.length; index++) {
        _nodes[nodes[index].id] = nodes[index].copyWith(
          position: Offset(90 + (index % 6) * 250, 90 + (index ~/ 6) * 150),
        );
      }
    });
    _scheduleSave();
  }

  void _removeSelected() {
    setState(() {
      _nodes.removeWhere((id, node) => _selection.contains(id));
      _edges.removeWhere(
        (edge) =>
            _selection.contains(edge.sourceId) ||
            _selection.contains(edge.targetId),
      );
      _selection.clear();
    });
    _scheduleSave();
  }

  void _resetView() {
    _transform.value = Matrix4.identity();
  }
}

class _CanvasToolbar extends StatelessWidget {
  const _CanvasToolbar({
    required this.selectedCount,
    required this.onAdd,
    required this.onConnect,
    required this.onGroup,
    required this.onConfirmRelation,
    required this.onArrange,
    required this.onDelete,
    required this.onResetView,
  });

  final int selectedCount;
  final VoidCallback onAdd;
  final VoidCallback? onConnect;
  final VoidCallback? onGroup;
  final VoidCallback? onConfirmRelation;
  final VoidCallback? onArrange;
  final VoidCallback? onDelete;
  final VoidCallback onResetView;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: SizedBox(
        height: 58,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          children: [
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const AppText('添加节点'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onConnect,
              icon: const Icon(Icons.timeline),
              label: const AppText('构思连线'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onConfirmRelation,
              icon: const Icon(Icons.link),
              label: const AppText('确认正式关系'),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: '分组所选节点',
              onPressed: onGroup,
              icon: const Icon(Icons.folder_copy_outlined),
            ),
            IconButton(
              tooltip: '自动排列',
              onPressed: onArrange,
              icon: const Icon(Icons.auto_awesome_mosaic_outlined),
            ),
            IconButton(
              tooltip: '复位视图',
              onPressed: onResetView,
              icon: const Icon(Icons.center_focus_strong),
            ),
            IconButton(
              tooltip: selectedCount == 0 ? '请先选择节点' : '移除所选画布节点',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _CanvasNodeCard extends StatelessWidget {
  const _CanvasNodeCard({
    required this.node,
    required this.title,
    required this.selected,
    required this.onTap,
    required this.onDrag,
  });

  final _CanvasNode node;
  final String title;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      onPanUpdate: (details) => onDrag(details.delta),
      child: Card(
        elevation: selected ? 6 : 1,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(_kindIcon(node.kind), size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    AppText(
                      _kindLabel(node.kind),
                      style: Theme.of(context).textTheme.labelSmall,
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
}

class _CanvasPainter extends CustomPainter {
  const _CanvasPainter({
    required this.nodes,
    required this.edges,
    required this.selected,
  });

  final Map<String, _CanvasNode> nodes;
  final List<_CanvasEdge> edges;
  final Set<String> selected;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..strokeWidth = 1
      ..color = const Color(0x18000000);
    for (var x = 0.0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final groups = <String, List<_CanvasNode>>{};
    for (final node in nodes.values) {
      final groupId = node.groupId;
      if (groupId != null) groups.putIfAbsent(groupId, () => []).add(node);
    }
    for (final group in groups.values) {
      final left = group.map((item) => item.position.dx).reduce(math.min) - 18;
      final top = group.map((item) => item.position.dy).reduce(math.min) - 18;
      final right =
          group.map((item) => item.position.dx + 196).reduce(math.max) + 18;
      final bottom =
          group.map((item) => item.position.dy + 104).reduce(math.max) + 18;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, top, right, bottom),
          const Radius.circular(18),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0x446A6F7A),
      );
    }
    for (final edge in edges) {
      final source = nodes[edge.sourceId];
      final target = nodes[edge.targetId];
      if (source == null || target == null) continue;
      final start = source.position + const Offset(98, 52);
      final end = target.position + const Offset(98, 52);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          (start.dx + end.dx) / 2,
          start.dy,
          (start.dx + end.dx) / 2,
          end.dy,
          end.dx,
          end.dy,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x8851637C),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) => true;
}

class _CanvasAddSheet extends StatefulWidget {
  const _CanvasAddSheet({required this.live});

  final _CanvasLiveIndex live;

  @override
  State<_CanvasAddSheet> createState() => _CanvasAddSheetState();
}

class _CanvasAddSheetState extends State<_CanvasAddSheet> {
  var _kind = _CanvasNodeKind.entity;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.live.optionsFor(_kind);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText('添加到世界画布', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<_CanvasNodeKind>(
                segments: [
                  for (final kind in _CanvasNodeKind.values)
                    ButtonSegment(
                      value: kind,
                      icon: Icon(_kindIcon(kind)),
                      label: AppText(_kindLabel(kind)),
                    ),
                ],
                selected: {_kind},
                onSelectionChanged: (value) =>
                    setState(() => _kind = value.single),
              ),
            ),
            const SizedBox(height: 12),
            if (_kind == _CanvasNodeKind.note) ...[
              TextField(
                controller: _note,
                autofocus: true,
                maxLines: 4,
                decoration: const InputDecoration(labelText: '便签内容'),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () {
                    final text = _note.text.trim();
                    if (text.isNotEmpty) {
                      Navigator.pop(
                        context,
                        _CanvasAddChoice(kind: _kind, note: text),
                      );
                    }
                  },
                  child: const AppText('添加便签'),
                ),
              ),
            ] else if (options.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: AppText('当前世界还没有这类内容。'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    return ListTile(
                      leading: Icon(_kindIcon(_kind)),
                      title: AppText(option.$2),
                      onTap: () => Navigator.pop(
                        context,
                        _CanvasAddChoice(kind: _kind, referenceId: option.$1),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CanvasLiveIndex {
  const _CanvasLiveIndex({
    required this.entities,
    required this.documents,
    required this.events,
    required this.maps,
  });

  final List<WorldEntityRecord> entities;
  final List<CanonDocumentRecord> documents;
  final List<WorldEventRecord> events;
  final List<WorldMapRecord> maps;

  List<(String, String)> optionsFor(_CanvasNodeKind kind) => switch (kind) {
    _CanvasNodeKind.entity => [
      for (final item in entities) (item.id, item.name),
    ],
    _CanvasNodeKind.document => [
      for (final item in documents) (item.id, item.title),
    ],
    _CanvasNodeKind.event => [
      for (final item in events.reversed.take(80))
        (
          item.id,
          item.publicNarrative.trim().isEmpty
              ? '#${item.sequence} ${item.eventType}'
              : item.publicNarrative,
        ),
    ],
    _CanvasNodeKind.map => [for (final item in maps) (item.id, item.name)],
    _CanvasNodeKind.note => const [],
  };

  String titleFor(_CanvasNode node) {
    if (node.kind == _CanvasNodeKind.note) return node.note;
    return optionsFor(
          node.kind,
        ).where((item) => item.$1 == node.referenceId).firstOrNull?.$2 ??
        '已删除的引用';
  }
}

enum _CanvasNodeKind { entity, document, event, map, note }

class _CanvasNode {
  const _CanvasNode({
    required this.id,
    required this.kind,
    required this.position,
    this.referenceId,
    this.note = '',
    this.groupId,
  });

  final String id;
  final _CanvasNodeKind kind;
  final String? referenceId;
  final String note;
  final Offset position;
  final String? groupId;

  _CanvasNode copyWith({Offset? position, String? groupId}) => _CanvasNode(
    id: id,
    kind: kind,
    referenceId: referenceId,
    note: note,
    position: position ?? this.position,
    groupId: groupId ?? this.groupId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    if (referenceId != null) 'referenceId': referenceId,
    'note': note,
    'x': position.dx,
    'y': position.dy,
    if (groupId != null) 'groupId': groupId,
  };

  factory _CanvasNode.fromJson(Map<Object?, Object?> json) => _CanvasNode(
    id: json['id']?.toString() ?? const Uuid().v4(),
    kind: _CanvasNodeKind.values.firstWhere(
      (value) => value.name == json['kind'],
      orElse: () => _CanvasNodeKind.note,
    ),
    referenceId: json['referenceId'] as String?,
    note: json['note'] as String? ?? '',
    position: Offset(
      (json['x'] as num?)?.toDouble() ?? 80,
      (json['y'] as num?)?.toDouble() ?? 80,
    ),
    groupId: json['groupId'] as String?,
  );
}

class _CanvasEdge {
  const _CanvasEdge({
    required this.id,
    required this.sourceId,
    required this.targetId,
  });

  final String id;
  final String sourceId;
  final String targetId;

  Map<String, Object?> toJson() => {
    'id': id,
    'sourceId': sourceId,
    'targetId': targetId,
  };

  factory _CanvasEdge.fromJson(Map<Object?, Object?> json) => _CanvasEdge(
    id: json['id']?.toString() ?? const Uuid().v4(),
    sourceId: json['sourceId']?.toString() ?? '',
    targetId: json['targetId']?.toString() ?? '',
  );
}

class _CanvasAddChoice {
  const _CanvasAddChoice({
    required this.kind,
    this.referenceId,
    this.note = '',
  });

  final _CanvasNodeKind kind;
  final String? referenceId;
  final String note;
}

Future<String?> _askRelationType(BuildContext context) async {
  final controller = TextEditingController(text: '关联');
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const AppText('确认成正式关系'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: '关系类型'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('取消'),
        ),
        FilledButton(
          onPressed: () {
            final value = controller.text.trim();
            if (value.isNotEmpty) Navigator.pop(context, value);
          },
          child: const AppText('建立正式关系'),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

IconData _kindIcon(_CanvasNodeKind kind) => switch (kind) {
  _CanvasNodeKind.entity => Icons.person_outline,
  _CanvasNodeKind.document => Icons.description_outlined,
  _CanvasNodeKind.event => Icons.bolt_outlined,
  _CanvasNodeKind.map => Icons.map_outlined,
  _CanvasNodeKind.note => Icons.sticky_note_2_outlined,
};

String _kindLabel(_CanvasNodeKind kind) => switch (kind) {
  _CanvasNodeKind.entity => '人物 / 国家',
  _CanvasNodeKind.document => '设定文档',
  _CanvasNodeKind.event => '推演事件',
  _CanvasNodeKind.map => '地图',
  _CanvasNodeKind.note => '构思便签',
};
