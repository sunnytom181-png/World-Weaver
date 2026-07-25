import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/context_builder.dart';

void main() {
  const builder = ContextBuilder();
  final actor = WorldEntity(
    id: 'agent-a',
    projectId: 'world',
    typeId: 'nation',
    name: '甲国',
    summary: '海洋国家',
    values: const {'treasury': 10},
    tags: const {},
    seat: const AgentSeat(mode: ControllerMode.aiAuto, goals: ['维持海上贸易']),
  );
  final event = SimulationEvent(
    id: 'event',
    projectId: 'world',
    branchId: 'main',
    sequence: 1,
    type: 'sabotage',
    truePayload: const {'culprit': '乙国'},
    publicNarrative: '北方铁路因暴雨中断。',
    perceptionDeltas: const {},
    createdAt: DateTime.utc(2026),
  );

  test('immersive context excludes true event payload', () {
    final result = builder.build(
      actor: actor,
      perspective: PerspectiveMode.immersive,
      canonExcerpts: const ['世界存在多个相互竞争的国家。'],
      knowledge: const [],
      recentEvents: [event],
      visibleRelations: const [],
    );

    expect(result.context, contains('北方铁路因暴雨中断'));
    expect(result.context, isNot(contains('culprit')));
    expect(result.context, isNot(contains('乙国')));
  });

  test('creator context includes true event payload', () {
    final result = builder.build(
      actor: actor,
      perspective: PerspectiveMode.creator,
      canonExcerpts: const [],
      knowledge: const [],
      recentEvents: [event],
      visibleRelations: const [],
    );

    expect(result.context, contains('culprit'));
    expect(result.context, contains('乙国'));
  });
}
