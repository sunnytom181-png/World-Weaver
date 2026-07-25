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

  test('any condition mode succeeds when one condition matches', () {
    final rule = RuleDefinition(
      id: 'rule-any',
      projectId: 'project-1',
      name: '危机响应',
      trigger: RuleTrigger.actionSubmitted,
      resolver: RuleResolver.deterministic,
      conditionMode: RuleConditionMode.any,
      conditions: const [
        RuleCondition(
          fieldPath: 'treasury',
          operator: RuleOperator.lessThan,
          expected: 20,
        ),
        RuleCondition(
          fieldPath: 'stability',
          operator: RuleOperator.greaterThan,
          expected: 50,
        ),
      ],
      effects: const [],
    );

    final resolution = engine.resolve(rule: rule, actor: entity, randomSeed: 1);

    expect(resolution.conditionsMatched, isTrue);
    expect(resolution.shouldApply, isTrue);
  });

  test('formula resolver evaluates entity fields', () {
    final rule = RuleDefinition(
      id: 'rule-formula',
      projectId: 'project-1',
      name: '财政门槛',
      trigger: RuleTrigger.actionSubmitted,
      resolver: RuleResolver.formula,
      formula: 'treasury / 2 + stability >= 100 && tags.republic',
      conditions: const [],
      effects: const [],
    );

    final resolution = engine.resolve(rule: rule, actor: entity, randomSeed: 1);

    expect(resolution.formulaResult, isTrue);
    expect(resolution.shouldApply, isTrue);
  });

  test('effect formulas observe preceding effects', () {
    final rule = RuleDefinition(
      id: 'rule-effect-formula',
      projectId: 'project-1',
      name: '连续结算',
      trigger: RuleTrigger.actionSubmitted,
      resolver: RuleResolver.deterministic,
      conditions: const [],
      effects: const [
        RuleEffect(
          operator: RuleEffectOperator.decrement,
          fieldPath: 'treasury',
          formula: 'treasury * 0.2',
        ),
        RuleEffect(
          operator: RuleEffectOperator.set,
          fieldPath: 'stability',
          formula: 'treasury / 2',
        ),
      ],
    );

    final resolution = engine.resolve(rule: rule, actor: entity, randomSeed: 1);
    final result = engine.apply(resolution: resolution, entity: entity);

    expect(result.entity.values['treasury'], 80);
    expect(result.entity.values['stability'], 40);
  });

  test('conditions and formula effects can target relation properties', () {
    const relation = RelationEdge(
      id: 'relation-1',
      projectId: 'project-1',
      sourceId: 'nation-1',
      targetId: 'nation-2',
      type: '盟友',
      values: {'trust': 40},
    );
    final rule = RuleDefinition(
      id: 'rule-relation',
      projectId: 'project-1',
      name: '巩固同盟',
      trigger: RuleTrigger.actionSubmitted,
      resolver: RuleResolver.deterministic,
      conditions: const [
        RuleCondition(
          relationId: 'relation-1',
          fieldPath: 'trust',
          operator: RuleOperator.greaterThanOrEqual,
          expected: 40,
        ),
      ],
      effects: const [
        RuleEffect(
          relationId: 'relation-1',
          operator: RuleEffectOperator.increment,
          fieldPath: 'trust',
          formula: 'relation.trust * 0.25',
        ),
      ],
    );

    final resolution = engine.resolve(
      rule: rule,
      actor: entity,
      randomSeed: 1,
      relations: const [relation],
    );
    final result = engine.apply(
      resolution: resolution,
      entity: entity,
      relations: const [relation],
    );

    expect(resolution.shouldApply, isTrue);
    expect(result.relations.single.values['trust'], 50);
    expect(result.entity.values, entity.values);
  });

  test('new rule fields round-trip and old payloads keep defaults', () {
    final rule = RuleDefinition(
      id: 'rule-json',
      projectId: 'project-1',
      name: '公式规则',
      trigger: RuleTrigger.turnStart,
      resolver: RuleResolver.formula,
      conditionMode: RuleConditionMode.any,
      formula: 'treasury > 0',
      conditions: const [],
      effects: const [
        RuleEffect(
          operator: RuleEffectOperator.set,
          fieldPath: 'stability',
          formula: 'stability + 1',
          relationId: 'relation-1',
        ),
      ],
    );

    final restored = RuleDefinition.fromJson(rule.toJson());
    expect(restored.conditionMode, RuleConditionMode.any);
    expect(restored.formula, 'treasury > 0');
    expect(restored.effects.single.formula, 'stability + 1');
    expect(restored.effects.single.relationId, 'relation-1');

    final legacy = RuleDefinition.fromJson({
      'id': 'legacy',
      'projectId': 'project-1',
      'name': '旧规则',
      'trigger': 'turnStart',
      'resolver': 'deterministic',
      'conditions': <Object?>[],
      'effects': <Object?>[],
    });
    expect(legacy.conditionMode, RuleConditionMode.all);
    expect(legacy.formula, isNull);
  });
}
