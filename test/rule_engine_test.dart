import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/rule_engine.dart';

void main() {
  const engine = RuleEngine();
  final entity = WorldEntity(
    id: 'nation-1',
    projectId: 'project-1',
    typeId: 'nation',
    name: '北境共和国',
    summary: '一个正在经历财政危机的共和国',
    values: const {'treasury': 100, 'stability': 60},
    tags: const {'republic'},
    seat: const AgentSeat(mode: ControllerMode.aiAssist),
  );

  test('deterministic rule applies effects only when conditions match', () {
    final rule = RuleDefinition(
      id: 'rule-1',
      projectId: 'project-1',
      name: '拨款',
      trigger: RuleTrigger.actionSubmitted,
      resolver: RuleResolver.deterministic,
      conditions: const [
        RuleCondition(
          fieldPath: 'treasury',
          operator: RuleOperator.greaterThanOrEqual,
          expected: 20,
        ),
      ],
      effects: const [
        RuleEffect(
          operator: RuleEffectOperator.decrement,
          fieldPath: 'treasury',
          value: 20,
        ),
        RuleEffect(
          operator: RuleEffectOperator.increment,
          fieldPath: 'stability',
          value: 5,
        ),
      ],
    );

    final resolution = engine.resolve(rule: rule, actor: entity, randomSeed: 7);
    final result = engine.apply(resolution: resolution, entity: entity);

    expect(resolution.shouldApply, isTrue);
    expect(result.entity.values['treasury'], 80);
    expect(result.entity.values['stability'], 65);
  });

  test('human rules remain proposals and cannot mutate state', () {
    final rule = RuleDefinition(
      id: 'rule-2',
      projectId: 'project-1',
      name: '外交危机',
      trigger: RuleTrigger.actionSubmitted,
      resolver: RuleResolver.human,
      conditions: const [],
      effects: const [
        RuleEffect(
          operator: RuleEffectOperator.set,
          fieldPath: 'stability',
          value: 0,
        ),
      ],
    );

    final resolution = engine.resolve(rule: rule, actor: entity, randomSeed: 1);
    final result = engine.apply(resolution: resolution, entity: entity);

    expect(resolution.requiresAdjudication, isTrue);
    expect(result.entity.values['stability'], 60);
  });
}
