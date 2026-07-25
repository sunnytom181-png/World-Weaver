import 'dart:math';

import '../domain/models.dart';
import 'formula_engine.dart';

class RuleResolution {
  const RuleResolution({
    required this.rule,
    required this.conditionsMatched,
    required this.requiresAdjudication,
    required this.succeeded,
    required this.explanation,
    this.probability,
    this.roll,
    this.formulaResult,
  });

  final RuleDefinition rule;
  final bool conditionsMatched;
  final bool requiresAdjudication;
  final bool succeeded;
  final String explanation;
  final double? probability;
  final double? roll;
  final Object? formulaResult;

  bool get shouldApply =>
      conditionsMatched && !requiresAdjudication && succeeded;
}

class RuleApplication {
  const RuleApplication({
    required this.entity,
    required this.relations,
    required this.generatedEventPayloads,
  });

  final WorldEntity entity;
  final List<RelationEdge> relations;
  final List<Map<String, Object?>> generatedEventPayloads;
}

class RuleEngine {
  const RuleEngine();

  RuleResolution resolve({
    required RuleDefinition rule,
    required WorldEntity actor,
    required int randomSeed,
    List<RelationEdge> relations = const [],
  }) {
    final conditionResults = rule.conditions
        .map((condition) => _evaluateCondition(actor, relations, condition))
        .toList(growable: false);
    final conditionsMatched =
        conditionResults.isEmpty ||
        switch (rule.conditionMode) {
          RuleConditionMode.all => conditionResults.every((value) => value),
          RuleConditionMode.any => conditionResults.any((value) => value),
        };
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
        return RuleResolution(
          rule: rule,
          conditionsMatched: true,
          requiresAdjudication: false,
          succeeded: true,
          probability: 1,
          roll: 0,
          explanation: '固定规则验证通过',
        );
      case RuleResolver.formula:
        final formula = rule.formula?.trim() ?? '';
        if (formula.isEmpty) {
          return RuleResolution(
            rule: rule,
            conditionsMatched: true,
            requiresAdjudication: false,
            succeeded: false,
            explanation: '公式规则尚未填写表达式',
          );
        }
        try {
          final result = const FormulaEngine().evaluate(
            formula,
            resolveVariable: (name) =>
                _readFormulaVariable(actor, relations, name),
          );
          final succeeded = FormulaEngine.truthy(result);
          return RuleResolution(
            rule: rule,
            conditionsMatched: true,
            requiresAdjudication: false,
            succeeded: succeeded,
            probability: succeeded ? 1 : 0,
            roll: 0,
            formulaResult: result,
            explanation: '公式结果：$result',
          );
        } on FormulaException catch (error) {
          return RuleResolution(
            rule: rule,
            conditionsMatched: true,
            requiresAdjudication: false,
            succeeded: false,
            explanation: '公式错误：$error',
          );
        }
    }
  }

  RuleApplication apply({
    required RuleResolution resolution,
    required WorldEntity entity,
    List<RelationEdge> relations = const [],
  }) {
    if (!resolution.shouldApply) {
      return RuleApplication(
        entity: entity,
        relations: relations,
        generatedEventPayloads: const [],
      );
    }

    final values = Map<String, Object?>.from(entity.values);
    final tags = Set<String>.from(entity.tags);
    final materializedRelations = relations.toList(growable: false);
    final generatedEvents = <Map<String, Object?>>[];
    for (final effect in resolution.rule.effects) {
      final currentEntity = entity.copyWith(values: values, tags: tags);
      final relationIndex = effect.relationId == null
          ? -1
          : materializedRelations.indexWhere(
              (relation) => relation.id == effect.relationId,
            );
      final currentRelation = relationIndex < 0
          ? null
          : materializedRelations[relationIndex];
      final value = effect.formula?.trim().isNotEmpty == true
          ? const FormulaEngine().evaluate(
              effect.formula!.trim(),
              resolveVariable: (name) => _readEffectFormulaVariable(
                currentEntity,
                materializedRelations,
                currentRelation,
                name,
              ),
            )
          : effect.value;
      if (effect.relationId != null) {
        if (currentRelation != null) {
          materializedRelations[relationIndex] = _applyRelationEffect(
            currentRelation,
            effect,
            value,
          );
        }
        continue;
      }
      switch (effect.operator) {
        case RuleEffectOperator.set:
          _writeValue(values, effect.fieldPath, value);
        case RuleEffectOperator.increment:
          _changeNumber(values, effect.fieldPath, value, 1);
        case RuleEffectOperator.decrement:
          _changeNumber(values, effect.fieldPath, value, -1);
        case RuleEffectOperator.addTag:
          if (value is String) tags.add(value);
        case RuleEffectOperator.removeTag:
          if (value is String) tags.remove(value);
        case RuleEffectOperator.createEvent:
          generatedEvents.add({
            'type': effect.fieldPath,
            'payload': value,
            'sourceRuleId': resolution.rule.id,
          });
      }
    }

    return RuleApplication(
      entity: entity.copyWith(values: values, tags: tags),
      relations: materializedRelations,
      generatedEventPayloads: generatedEvents,
    );
  }

  bool _evaluateCondition(
    WorldEntity actor,
    List<RelationEdge> relations,
    RuleCondition condition,
  ) {
    final relation = condition.relationId == null
        ? null
        : relations
              .where((item) => item.id == condition.relationId)
              .firstOrNull;
    final actual = condition.relationId == null
        ? _readValue(actor, condition.fieldPath)
        : relation == null
        ? null
        : _readMapValue(relation.values, condition.fieldPath);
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
    if (path.startsWith('tags.')) {
      return actor.tags.contains(path.substring('tags.'.length));
    }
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

  Object? _readFormulaVariable(
    WorldEntity actor,
    List<RelationEdge> relations,
    String path,
  ) {
    if (path.startsWith('relations.')) {
      final segments = path.split('.');
      if (segments.length < 3) return null;
      final relation = relations
          .where((item) => item.id == segments[1])
          .firstOrNull;
      if (relation == null) return null;
      return _readMapValue(relation.values, segments.skip(2).join('.'));
    }
    return _readValue(actor, path);
  }

  Object? _readEffectFormulaVariable(
    WorldEntity actor,
    List<RelationEdge> relations,
    RelationEdge? currentRelation,
    String path,
  ) {
    if (path.startsWith('relation.') && currentRelation != null) {
      return _readMapValue(
        currentRelation.values,
        path.substring('relation.'.length),
      );
    }
    return _readFormulaVariable(actor, relations, path);
  }

  RelationEdge _applyRelationEffect(
    RelationEdge relation,
    RuleEffect effect,
    Object? value,
  ) {
    final values = Map<String, Object?>.from(relation.values);
    switch (effect.operator) {
      case RuleEffectOperator.set:
        _writeValue(values, effect.fieldPath, value);
      case RuleEffectOperator.increment:
        _changeNumber(values, effect.fieldPath, value, 1);
      case RuleEffectOperator.decrement:
        _changeNumber(values, effect.fieldPath, value, -1);
      case RuleEffectOperator.addTag:
      case RuleEffectOperator.removeTag:
      case RuleEffectOperator.createEvent:
        return relation;
    }
    return RelationEdge(
      id: relation.id,
      projectId: relation.projectId,
      sourceId: relation.sourceId,
      targetId: relation.targetId,
      type: relation.type,
      values: values,
      visibility: relation.visibility,
    );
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
