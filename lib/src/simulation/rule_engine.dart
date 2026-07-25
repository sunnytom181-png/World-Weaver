import 'dart:math';

import '../domain/models.dart';

class RuleResolution {
  const RuleResolution({
    required this.rule,
    required this.conditionsMatched,
    required this.requiresAdjudication,
    required this.succeeded,
    required this.explanation,
    this.probability,
    this.roll,
  });

  final RuleDefinition rule;
  final bool conditionsMatched;
  final bool requiresAdjudication;
  final bool succeeded;
  final String explanation;
  final double? probability;
  final double? roll;

  bool get shouldApply =>
      conditionsMatched && !requiresAdjudication && succeeded;
}

class RuleApplication {
  const RuleApplication({
    required this.entity,
    required this.generatedEventPayloads,
  });

  final WorldEntity entity;
  final List<Map<String, Object?>> generatedEventPayloads;
}

class RuleEngine {
  const RuleEngine();

  RuleResolution resolve({
    required RuleDefinition rule,
    required WorldEntity actor,
    required int randomSeed,
  }) {
    final conditionsMatched = rule.conditions.every(
      (condition) => _evaluateCondition(actor, condition),
    );
    if (!conditionsMatched) {
      return RuleResolution(
        rule: rule,
        conditionsMatched: false,
        requiresAdjudication: false,
        succeeded: false,
        explanation: '条件不满足',
      );
    }

    switch (rule.resolver) {
      case RuleResolver.human:
      case RuleResolver.aiSuggested:
        return RuleResolution(
          rule: rule,
          conditionsMatched: true,
          requiresAdjudication: true,
          succeeded: false,
          explanation: rule.resolver == RuleResolver.human
              ? '等待用户裁定'
              : '等待 AI 提供可解释的裁定建议',
        );
      case RuleResolver.weightedRandom:
        final probability = rule.successWeight.clamp(0, 1).toDouble();
        final roll = Random(randomSeed).nextDouble();
        final succeeded = roll <= probability;
        return RuleResolution(
          rule: rule,
          conditionsMatched: true,
          requiresAdjudication: false,
          succeeded: succeeded,
          probability: probability,
          roll: roll,
          explanation:
              '成功率 ${(probability * 100).toStringAsFixed(0)}%，'
              '掷值 ${(roll * 100).toStringAsFixed(1)}',
        );
      case RuleResolver.deterministic:
      case RuleResolver.formula:
        return RuleResolution(
          rule: rule,
          conditionsMatched: true,
          requiresAdjudication: false,
          succeeded: true,
          probability: 1,
          roll: 0,
          explanation: rule.resolver == RuleResolver.formula
              ? '公式与条件验证通过'
              : '固定规则验证通过',
        );
    }
  }

  RuleApplication apply({
    required RuleResolution resolution,
    required WorldEntity entity,
  }) {
    if (!resolution.shouldApply) {
      return RuleApplication(entity: entity, generatedEventPayloads: const []);
    }

    final values = Map<String, Object?>.from(entity.values);
    final tags = Set<String>.from(entity.tags);
    final generatedEvents = <Map<String, Object?>>[];
    for (final effect in resolution.rule.effects) {
      switch (effect.operator) {
        case RuleEffectOperator.set:
          _writeValue(values, effect.fieldPath, effect.value);
        case RuleEffectOperator.increment:
          _changeNumber(values, effect.fieldPath, effect.value, 1);
        case RuleEffectOperator.decrement:
          _changeNumber(values, effect.fieldPath, effect.value, -1);
        case RuleEffectOperator.addTag:
          if (effect.value is String) tags.add(effect.value! as String);
        case RuleEffectOperator.removeTag:
          if (effect.value is String) tags.remove(effect.value! as String);
        case RuleEffectOperator.createEvent:
          generatedEvents.add({
            'type': effect.fieldPath,
            'payload': effect.value,
            'sourceRuleId': resolution.rule.id,
          });
      }
    }

    return RuleApplication(
      entity: entity.copyWith(values: values, tags: tags),
      generatedEventPayloads: generatedEvents,
    );
  }

  bool _evaluateCondition(WorldEntity actor, RuleCondition condition) {
    final actual = _readValue(actor, condition.fieldPath);
    final expected = condition.expected;
    return switch (condition.operator) {
      RuleOperator.equals => actual == expected,
      RuleOperator.notEquals => actual != expected,
      RuleOperator.greaterThan =>
        actual is num && expected is num && actual > expected,
      RuleOperator.greaterThanOrEqual =>
        actual is num && expected is num && actual >= expected,
      RuleOperator.lessThan =>
        actual is num && expected is num && actual < expected,
      RuleOperator.lessThanOrEqual =>
        actual is num && expected is num && actual <= expected,
      RuleOperator.contains => switch (actual) {
        String value => value.contains(expected?.toString() ?? ''),
        Iterable<Object?> value => value.contains(expected),
        _ => false,
      },
      RuleOperator.exists => actual != null,
    };
  }

  Object? _readValue(WorldEntity actor, String path) {
    if (path == 'name') return actor.name;
    if (path == 'summary') return actor.summary;
    if (path == 'tags') return actor.tags;
    final normalized = path.startsWith('values.')
        ? path.substring('values.'.length)
        : path;
    Object? current = actor.values;
    for (final segment in normalized.split('.')) {
      if (current is! Map<String, Object?>) return null;
      current = current[segment];
    }
    return current;
  }

  void _writeValue(Map<String, Object?> values, String path, Object? value) {
    final normalized = path.startsWith('values.')
        ? path.substring('values.'.length)
        : path;
    final segments = normalized.split('.');
    var current = values;
    for (final segment in segments.take(segments.length - 1)) {
      final child = current[segment];
      if (child is Map<String, Object?>) {
        current = child;
      } else {
        final replacement = <String, Object?>{};
        current[segment] = replacement;
        current = replacement;
      }
    }
    current[segments.last] = value;
  }

  void _changeNumber(
    Map<String, Object?> values,
    String path,
    Object? delta,
    int direction,
  ) {
    final current = _readMapValue(values, path);
    if (current is! num || delta is! num) return;
    _writeValue(values, path, current + delta * direction);
  }

  Object? _readMapValue(Map<String, Object?> values, String path) {
    final normalized = path.startsWith('values.')
        ? path.substring('values.'.length)
        : path;
    Object? current = values;
    for (final segment in normalized.split('.')) {
      if (current is! Map<String, Object?>) return null;
      current = current[segment];
    }
    return current;
  }
}
