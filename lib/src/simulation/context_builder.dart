import '../domain/models.dart';
import 'actor_view_service.dart';

class AgentContext {
  const AgentContext({
    required this.systemPrompt,
    required this.context,
    required this.allowedActionSchema,
  });

  final String systemPrompt;
  final String context;
  final Map<String, Object?> allowedActionSchema;
}

class ContextBuilder {
  const ContextBuilder();

  AgentContext build({
    required WorldEntity actor,
    required PerspectiveMode perspective,
    required List<String> canonExcerpts,
    required List<KnowledgeFact> knowledge,
    required List<SimulationEvent> recentEvents,
    required List<RelationEdge> visibleRelations,
    List<ActorVisibleEntity> visibleEntities = const [],
    List<MemorySummary> longTermSummaries = const [],
  }) {
    final buffer = StringBuffer()..writeln('# 正式世界设定');
    for (final excerpt in canonExcerpts) {
      buffer.writeln(excerpt);
    }
    buffer
      ..writeln()
      ..writeln('# 当前身份')
      ..writeln('名称：${actor.name}')
      ..writeln('简介：${actor.summary}')
      ..writeln('目标：${actor.seat.goals.join('；')}')
      ..writeln('状态：${actor.values}')
      ..writeln()
      ..writeln('# 你所知道的事实');
    for (final fact in knowledge) {
      buffer.writeln(
        '- ${fact.content}（可信度 ${(fact.confidence * 100).round()}%）',
      );
    }

    buffer
      ..writeln()
      ..writeln('# 可见关系');
    for (final relation in visibleRelations) {
      buffer.writeln(
        '- ${relation.sourceId} —${relation.type}→ '
        '${relation.targetId} ${relation.values}',
      );
    }

    if (visibleEntities.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('# 你所了解的其他行动者');
      for (final entity in visibleEntities.where(
        (item) => item.id != actor.id,
      )) {
        buffer.writeln(
          '- ${entity.name}（实体 ID：${entity.id}）'
          '${entity.summary.isEmpty ? '' : '：${entity.summary}'}'
          '${entity.values.isEmpty ? '' : '；已知资料：${entity.values}'}',
        );
      }
    }

    if (longTermSummaries.isNotEmpty) {
      final handoffs = longTermSummaries.where(
        (summary) => summary.kind == MemorySummaryKind.handoff,
      );
      if (handoffs.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln('# 席位交接简报');
        for (final summary in handoffs) {
          buffer
            ..writeln('## ${summary.title}')
            ..writeln(summary.content);
        }
      }
      final stages = longTermSummaries.where(
        (summary) => summary.kind == MemorySummaryKind.stage,
      );
      if (stages.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln('# 长期阶段记忆');
        for (final summary in stages) {
          buffer
            ..writeln('## ${summary.title}')
            ..writeln(summary.content);
        }
      }
    }

    buffer
      ..writeln()
      ..writeln('# 近期事件');
    for (final event in recentEvents) {
      if (perspective == PerspectiveMode.creator) {
        buffer.writeln(
          '- [真实] ${event.type}: ${event.truePayload} '
          '${event.publicNarrative}',
        );
      } else if (event.publicNarrative.isNotEmpty) {
        buffer.writeln('- ${event.publicNarrative}');
      }
    }

    return AgentContext(
      systemPrompt:
          '${actor.seat.systemPrompt}\n'
          '你只能基于提供的信息行动。不要声明行动已经成功，'
          '只提交行动提案并说明理由、目标、资源与保密等级。'
          'targetIds 只能填写其他行动者的实体 ID，绝不能填写当前身份自身的 ID。',
      context: buffer.toString(),
      allowedActionSchema: const {
        'type': 'object',
        'required': [
          'actionType',
          'intent',
          'arguments',
          'targetIds',
          'requestedResources',
          'visibility',
        ],
        'properties': {
          'actionType': {'type': 'string'},
          'intent': {'type': 'string'},
          'arguments': {
            'type': 'array',
            'items': {'type': 'string'},
          },
          'targetIds': {
            'type': 'array',
            'items': {
              'type': 'string',
              'description': '目标行动者的实体 ID，不得使用当前身份自身的 ID',
            },
          },
          'requestedResources': {'type': 'object'},
          'visibility': {
            'type': 'string',
            'enum': ['private', 'restricted', 'public'],
          },
        },
      },
    );
  }
}
