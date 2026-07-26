import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../localization/app_locale.dart';

import '../data/app_database.dart';
import '../domain/models.dart';

class EntityRelationGraph extends StatefulWidget {
  const EntityRelationGraph({
    super.key,
    required this.projectId,
    required this.database,
    required this.entities,
    required this.relations,
    required this.onEntityTap,
    required this.onRelationTap,
  });

  final String projectId;
  final AppDatabase database;
  final List<WorldEntity> entities;
  final List<RelationEdge> relations;
  final ValueChanged<WorldEntity> onEntityTap;
  final ValueChanged<RelationEdge> onRelationTap;

  @override
  State<EntityRelationGraph> createState() => _EntityRelationGraphState();
}

class _EntityRelationGraphState extends State<EntityRelationGraph> {
  static const _draftSurface = 'relation_graph_layout';

  final Map<String, Offset> _normalizedPositions = {};
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _restorePositions();
  }

  @override
  void didUpdateWidget(covariant EntityRelationGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = widget.entities.map((entity) => entity.id).toSet();
    _normalizedPositions.removeWhere((id, _) => !ids.contains(id));
    if (oldWidget.projectId != widget.projectId) {
      _normalizedPositions.clear();
      _restorePositions();
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  Future<void> _restorePositions() async {
    final draft = await widget.database.loadWorkspaceDraft(
      projectId: widget.projectId,
      surface: _draftSurface,
      contextKey: 'main',
    );
    if (!mounted || draft == null) return;
    final payload = decodeJsonMap(draft.payloadJson);
    final rawPositions =
        payload['positions'] as Map<Object?, Object?>? ?? const {};
    setState(() {
      for (final entry in rawPositions.entries) {
        final value = entry.value as Map<Object?, Object?>?;
        final x = (value?['x'] as num?)?.toDouble();
        final y = (value?['y'] as num?)?.toDouble();
        if (x != null && y != null) {
          _normalizedPositions[entry.key.toString()] = Offset(
            x.clamp(0, 1),
            y.clamp(0, 1),
          );
        }
      }
    });
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      unawaited(
        widget.database.saveWorkspaceDraft(
          projectId: widget.projectId,
          surface: _draftSurface,
          contextKey: 'main',
          payload: {
            'positions': {
              for (final entry in _normalizedPositions.entries)
                entry.key: {'x': entry.value.dx, 'y': entry.value.dy},
            },
          },
          status: 'layout',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entities.isEmpty) {
      return const Center(child: AppText('暂无实体可绘制'));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final graphWidth = math.max(900.0, constraints.maxWidth);
        final graphHeight = math.max(
          620.0,
          260 + widget.entities.length * 55.0,
        );
        final center = Offset(graphWidth / 2, graphHeight / 2);
        final radius = math.min(graphWidth, graphHeight) * 0.34;
        const nodeSize = Size(184, 88);
        final positions = <String, Offset>{};
        for (var index = 0; index < widget.entities.length; index++) {
          final entity = widget.entities[index];
          final saved = _normalizedPositions[entity.id];
          if (saved != null) {
            positions[entity.id] = Offset(
              saved.dx * (graphWidth - nodeSize.width),
              saved.dy * (graphHeight - nodeSize.height),
            );
            continue;
          }
          final angle =
              -math.pi / 2 + (2 * math.pi * index / widget.entities.length);
          final position = Offset(
            center.dx + math.cos(angle) * radius - nodeSize.width / 2,
            center.dy + math.sin(angle) * radius - nodeSize.height / 2,
          );
          positions[entity.id] = position;
          _normalizedPositions[entity.id] = Offset(
            (position.dx / (graphWidth - nodeSize.width)).clamp(0, 1),
            (position.dy / (graphHeight - nodeSize.height)).clamp(0, 1),
          );
        }
        final visibleRelations = widget.relations
            .where(
              (relation) =>
                  positions.containsKey(relation.sourceId) &&
                  positions.containsKey(relation.targetId),
            )
            .toList(growable: false);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surfaceContainerLowest.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: InteractiveViewer(
              constrained: false,
              minScale: 0.45,
              maxScale: 2.5,
              boundaryMargin: const EdgeInsets.all(160),
              child: SizedBox(
                width: graphWidth,
                height: graphHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RelationPainter(
                          relations: visibleRelations,
                          positions: positions,
                          nodeSize: nodeSize,
                          lineColor: Theme.of(context).colorScheme.outline,
                          arrowColor: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    for (final relation in visibleRelations)
                      _RelationLabel(
                        relation: relation,
                        source: positions[relation.sourceId]!,
                        target: positions[relation.targetId]!,
                        nodeSize: nodeSize,
                        onTap: () => widget.onRelationTap(relation),
                      ),
                    for (final entity in widget.entities)
                      Positioned(
                        left: positions[entity.id]!.dx,
                        top: positions[entity.id]!.dy,
                        width: nodeSize.width,
                        height: nodeSize.height,
                        child: _EntityNode(
                          entity: entity,
                          onTap: () => widget.onEntityTap(entity),
                          onPanUpdate: (delta) {
                            final current = positions[entity.id]!;
                            final next = Offset(
                              (current.dx + delta.dx).clamp(
                                0,
                                graphWidth - nodeSize.width,
                              ),
                              (current.dy + delta.dy).clamp(
                                0,
                                graphHeight - nodeSize.height,
                              ),
                            );
                            setState(() {
                              _normalizedPositions[entity.id] = Offset(
                                next.dx / (graphWidth - nodeSize.width),
                                next.dy / (graphHeight - nodeSize.height),
                              );
                            });
                            _scheduleSave();
                          },
                        ),
                      ),
                    Positioned(
                      left: 18,
                      top: 16,
                      child: Semantics(
                        label: '关系图操作说明',
                        child: const Chip(
                          avatar: Icon(Icons.pan_tool_alt_outlined, size: 17),
                          label: AppText('拖动节点排版 · 拖动画布 · 滚轮缩放'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EntityNode extends StatelessWidget {
  const _EntityNode({
    required this.entity,
    required this.onTap,
    required this.onPanUpdate,
  });

  final WorldEntity entity;
  final VoidCallback onTap;
  final ValueChanged<Offset> onPanUpdate;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '实体 ${entity.name}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) => onPanUpdate(details.delta),
        child: Card(
          elevation: 4,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    child: AppText(entity.name.characters.firstOrNull ?? '?'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          entity.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        AppText(
                          entity.summary.isEmpty ? '暂无简介' : entity.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RelationLabel extends StatelessWidget {
  const _RelationLabel({
    required this.relation,
    required this.source,
    required this.target,
    required this.nodeSize,
    required this.onTap,
  });

  final RelationEdge relation;
  final Offset source;
  final Offset target;
  final Size nodeSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sourceCenter = source + nodeSize.center(Offset.zero);
    final targetCenter = target + nodeSize.center(Offset.zero);
    final midpoint = (sourceCenter + targetCenter) / 2;
    return Positioned(
      left: midpoint.dx - 58,
      top: midpoint.dy - 19,
      width: 116,
      height: 38,
      child: Semantics(
        button: true,
        label: '关系 ${relation.type}',
        child: Material(
          color: Theme.of(context).colorScheme.secondaryContainer,
          shape: const StadiumBorder(),
          elevation: 2,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: AppText(
                  relation.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RelationPainter extends CustomPainter {
  const _RelationPainter({
    required this.relations,
    required this.positions,
    required this.nodeSize,
    required this.lineColor,
    required this.arrowColor,
  });

  final List<RelationEdge> relations;
  final Map<String, Offset> positions;
  final Size nodeSize;
  final Color lineColor;
  final Color arrowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    final arrowPaint = Paint()
      ..color = arrowColor
      ..style = PaintingStyle.fill;
    for (final relation in relations) {
      final source =
          positions[relation.sourceId]! + nodeSize.center(Offset.zero);
      final target =
          positions[relation.targetId]! + nodeSize.center(Offset.zero);
      final vector = target - source;
      final distance = vector.distance;
      if (distance == 0) continue;
      final direction = vector / distance;
      final start = source + direction * 54;
      final end = target - direction * 58;
      canvas.drawLine(start, end, linePaint);

      final perpendicular = Offset(-direction.dy, direction.dx);
      final arrowPath = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(
          end.dx - direction.dx * 12 + perpendicular.dx * 6,
          end.dy - direction.dy * 12 + perpendicular.dy * 6,
        )
        ..lineTo(
          end.dx - direction.dx * 12 - perpendicular.dx * 6,
          end.dy - direction.dy * 12 - perpendicular.dy * 6,
        )
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RelationPainter oldDelegate) {
    return oldDelegate.relations != relations ||
        oldDelegate.positions != positions ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.arrowColor != arrowColor;
  }
}
