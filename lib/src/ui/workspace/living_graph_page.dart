import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import '../entity_relation_graph.dart';

enum LivingGraphMode { relations, knowledge, causality }

class LivingGraphPage extends ConsumerStatefulWidget {
  const LivingGraphPage({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<LivingGraphPage> createState() => _LivingGraphPageState();
}

class _LivingGraphPageState extends ConsumerState<LivingGraphPage> {
  LivingGraphMode _mode = LivingGraphMode.relations;
  String? _actorId;

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final entities =
        ref.watch(entitiesProvider(widget.projectId)).value ?? const [];
    final relations =
        ref.watch(relationsProvider(widget.projectId)).value ?? const [];
    final actions =
        ref.watch(projectActionsProvider(widget.projectId)).value ?? const [];
    final knowledge =
        ref.watch(projectKnowledgeProvider(widget.projectId)).value ?? const [];
    final interactions = project == null
        ? const <InteractionRecord>[]
        : ref
                  .watch(
                    interactionsProvider((
                      projectId: widget.projectId,
                      branchId: project.currentBranchId,
                    )),
                  )
                  .value ??
              const [];
    final events = project == null
        ? const <WorldEventRecord>[]
        : ref.watch(branchEventsProvider(project.currentBranchId)).value ??
              const [];
    return Column(
      children: [
        Container(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<LivingGraphMode>(
                segments: const [
                  ButtonSegment(
                    value: LivingGraphMode.relations,
                    icon: Icon(Icons.hub_outlined),
                    label: AppText('关系'),
                  ),
                  ButtonSegment(
                    value: LivingGraphMode.knowledge,
                    icon: Icon(Icons.visibility_outlined),
                    label: AppText('认知'),
                  ),
                  ButtonSegment(
                    value: LivingGraphMode.causality,
                    icon: Icon(Icons.account_tree_outlined),
                    label: AppText('因果'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (value) =>
                    setState(() => _mode = value.first),
              ),
              if (_mode == LivingGraphMode.knowledge)
                DropdownButton<String>(
                  value: entities.any((item) => item.id == _actorId)
                      ? _actorId
                      : null,
                  hint: const AppText('选择观察者'),
                  items: [
                    for (final entity in entities)
                      DropdownMenuItem(
                        value: entity.id,
                        child: AppText(entity.name),
                      ),
                  ],
                  onChanged: (value) => setState(() => _actorId = value),
                ),
              AppText(
                switch (_mode) {
                  LivingGraphMode.relations => '拖动节点整理人物与势力关系',
                  LivingGraphMode.knowledge => '查看角色知道、误解和尚未发现的事实',
                  LivingGraphMode.causality => '追踪行动、协商和正式事件之间的因果链',
                },
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: switch (_mode) {
              LivingGraphMode.relations => EntityRelationGraph(
                projectId: widget.projectId,
                database: ref.watch(databaseProvider),
                entities: entities
                    .map(entityFromRecord)
                    .toList(growable: false),
                relations: relations
                    .map(relationFromRecord)
                    .toList(growable: false),
                onEntityTap: (_) {},
                onRelationTap: (_) {},
              ),
              LivingGraphMode.knowledge => _KnowledgeGraph(
                entities: entities,
                knowledge: knowledge,
                actorId: _actorId ?? entities.firstOrNull?.id,
              ),
              LivingGraphMode.causality => _CausalityGraph(
                actions: actions,
                interactions: interactions,
                events: events,
                entities: entities,
              ),
            },
          ),
        ),
      ],
    );
  }
}

class _KnowledgeGraph extends StatelessWidget {
  const _KnowledgeGraph({
    required this.entities,
    required this.knowledge,
    required this.actorId,
  });
  final List<WorldEntityRecord> entities;
  final List<KnowledgeRecord> knowledge;
  final String? actorId;

  @override
  Widget build(BuildContext context) {
    final actor = entities.where((item) => item.id == actorId).firstOrNull;
    if (actor == null) {
      return const Center(child: AppText('选择一名角色后查看其认知网络。'));
    }
    final facts = knowledge
        .where((item) => item.observerId == actor.id)
        .take(40)
        .toList(growable: false);
    final nodes = <_GraphNode>[
      _GraphNode(
        id: actor.id,
        label: actor.name,
        subtitle: '观察者',
        icon: Icons.person,
        column: 0,
      ),
      for (final fact in facts)
        _GraphNode(
          id: fact.id,
          label: fact.content,
          subtitle:
              '${(fact.confidence * 100).round()}% 可信 · ${fact.visibility}',
          icon: fact.confidence < 0.6
              ? Icons.help_outline
              : Icons.lightbulb_outline,
          column: 1,
        ),
    ];
    final edges = [for (final fact in facts) _GraphEdge(actor.id, fact.id)];
    return _LivingGraphCanvas(nodes: nodes, edges: edges);
  }
}

class _CausalityGraph extends StatelessWidget {
  const _CausalityGraph({
    required this.actions,
    required this.interactions,
    required this.events,
    required this.entities,
  });
  final List<ActionProposalRecord> actions;
  final List<InteractionRecord> interactions;
  final List<WorldEventRecord> events;
  final List<WorldEntityRecord> entities;

  @override
  Widget build(BuildContext context) {
    final names = {for (final entity in entities) entity.id: entity.name};
    final visibleEvents = events.reversed
        .take(28)
        .toList(growable: false)
        .reversed;
    final sourceActionIds = visibleEvents
        .map((item) => item.sourceActionId)
        .whereType<String>()
        .toSet();
    final visibleActions = actions
        .where(
          (item) =>
              sourceActionIds.contains(item.id) || item.status != 'committed',
        )
        .take(20)
        .toList(growable: false);
    final visibleActionIds = visibleActions.map((item) => item.id).toSet();
    final visibleInteractions = interactions
        .where(
          (item) =>
              item.sourceActionId == null ||
              visibleActionIds.contains(item.sourceActionId),
        )
        .take(20)
        .toList(growable: false);
    final nodes = <_GraphNode>[
      for (final action in visibleActions)
        _GraphNode(
          id: action.id,
          label: names[action.actorId] ?? action.actionType,
          subtitle: '行动 · ${action.status}',
          icon: Icons.play_arrow_outlined,
          column: 0,
        ),
      for (final interaction in visibleInteractions)
        _GraphNode(
          id: interaction.id,
          label:
              '${names[interaction.initiatorId] ?? '未知对象'} · ${interaction.kind}',
          subtitle: '协商 · ${interaction.status}',
          icon: Icons.handshake_outlined,
          column: 1,
        ),
      for (final event in visibleEvents)
        _GraphNode(
          id: event.id,
          label: event.eventType,
          subtitle: '事件 #${event.sequence}',
          icon: Icons.bolt_outlined,
          column: 2,
        ),
    ];
    final nodeIds = nodes.map((item) => item.id).toSet();
    final edges = <_GraphEdge>[
      for (final interaction in visibleInteractions)
        if (interaction.sourceActionId != null &&
            nodeIds.contains(interaction.sourceActionId))
          _GraphEdge(interaction.sourceActionId!, interaction.id),
      for (final event in visibleEvents)
        if (event.sourceActionId != null &&
            nodeIds.contains(event.sourceActionId))
          _GraphEdge(event.sourceActionId!, event.id),
      for (final interaction in visibleInteractions)
        for (final event in visibleEvents)
          if (interaction.sourceActionId != null &&
              interaction.sourceActionId == event.sourceActionId)
            _GraphEdge(interaction.id, event.id),
    ];
    if (nodes.isEmpty) {
      return const Center(child: AppText('正式行动与事件出现后，因果链会显示在这里。'));
    }
    return _LivingGraphCanvas(nodes: nodes, edges: edges);
  }
}

class _GraphNode {
  const _GraphNode({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.column,
  });
  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final int column;
}

class _GraphEdge {
  const _GraphEdge(this.from, this.to);
  final String from;
  final String to;
}

class _LivingGraphCanvas extends StatelessWidget {
  const _LivingGraphCanvas({required this.nodes, required this.edges});
  final List<_GraphNode> nodes;
  final List<_GraphEdge> edges;

  @override
  Widget build(BuildContext context) {
    const nodeSize = Size(220, 78);
    final columnCount = math.max(
      1,
      nodes.map((item) => item.column).fold(0, math.max) + 1,
    );
    final byColumn = <int, List<_GraphNode>>{};
    for (final node in nodes) {
      byColumn.putIfAbsent(node.column, () => []).add(node);
    }
    final maxRows = byColumn.values.fold<int>(
      1,
      (value, items) => math.max(value, items.length),
    );
    final width = math.max(820.0, columnCount * 310.0);
    final height = math.max(580.0, maxRows * 108.0 + 80);
    final positions = <String, Offset>{};
    for (final entry in byColumn.entries) {
      for (var index = 0; index < entry.value.length; index++) {
        positions[entry.value[index].id] = Offset(
          50 + entry.key * 310.0,
          50 + index * 108.0,
        );
      }
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        child: InteractiveViewer(
          constrained: false,
          minScale: 0.45,
          maxScale: 2.5,
          boundaryMargin: const EdgeInsets.all(160),
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LivingEdgePainter(
                      edges: edges,
                      positions: positions,
                      nodeSize: nodeSize,
                      color: Theme.of(context).colorScheme.outline,
                      arrowColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                for (final node in nodes)
                  Positioned(
                    left: positions[node.id]!.dx,
                    top: positions[node.id]!.dy,
                    width: nodeSize.width,
                    height: nodeSize.height,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              node.icon,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    node.label,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  AppText(
                                    node.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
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
          ),
        ),
      ),
    );
  }
}

class _LivingEdgePainter extends CustomPainter {
  const _LivingEdgePainter({
    required this.edges,
    required this.positions,
    required this.nodeSize,
    required this.color,
    required this.arrowColor,
  });
  final List<_GraphEdge> edges;
  final Map<String, Offset> positions;
  final Size nodeSize;
  final Color color;
  final Color arrowColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final edge in edges) {
      final from = positions[edge.from];
      final to = positions[edge.to];
      if (from == null || to == null) continue;
      final start = Offset(
        from.dx + nodeSize.width,
        from.dy + nodeSize.height / 2,
      );
      final end = Offset(to.dx, to.dy + nodeSize.height / 2);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(start.dx + 65, start.dy, end.dx - 65, end.dy, end.dx, end.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final arrow = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(end.dx - 9, end.dy - 5)
        ..lineTo(end.dx - 9, end.dy + 5)
        ..close();
      canvas.drawPath(arrow, Paint()..color = arrowColor);
    }
  }

  @override
  bool shouldRepaint(covariant _LivingEdgePainter oldDelegate) =>
      oldDelegate.edges != edges || oldDelegate.positions != positions;
}
