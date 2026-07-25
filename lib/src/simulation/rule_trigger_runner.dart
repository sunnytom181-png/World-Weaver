import 'package:collection/collection.dart';

import '../domain/models.dart';
import 'rule_engine.dart';

class RuleTriggerBatchResult {
  const RuleTriggerBatchResult({
    required this.entities,
    required this.relations,
    required this.changedEntities,
    required this.changedRelations,
    required this.stateDiff,
    required this.relationDiff,
    required this.evaluations,
    required this.generatedEventPayloads,
    required this.appliedRuleIds,
    required this.pendingRuleIds,
  });

  final List<WorldEntity> entities;
  final List<RelationEdge> relations;
  final List<WorldEntity> changedEntities;
  final List<RelationEdge> changedRelations;
  final Map<String, Object?> stateDiff;
  final Map<String, Object?> relationDiff;
  final List<Map<String, Object?>> evaluations;
  final List<Map<String, Object?>> generatedEventPayloads;
  final List<String> appliedRuleIds;
  final List<String> pendingRuleIds;

  bool get hasEvaluations => evaluations.isNotEmpty;
}

/// Resolves non-action lifecycle triggers once, in the requested order.
///
/// Generated events do not recursively run `eventCommitted` rules. This keeps
/// one lifecycle transition finite and makes its random seeds reproducible.
class RuleTriggerRunner {
  const RuleTriggerRunner();

  RuleTriggerBatchResult run({
    required List<RuleTrigger> triggers,
    required List<RuleDefinition> rules,
    required List<WorldEntity> entities,
    required List<RelationEdge> relations,
    required int randomSeed,
  }) {
    final initialEntities = {for (final entity in entities) entity.id: entity};
    final currentEntities = Map<String, WorldEntity>.of(initialEntities);
    final initialRelations = relations;
    var currentRelations = relations;
    final evaluations = <Map<String, Object?>>[];
    final generatedEvents = <Map<String, Object?>>[];
    final appliedRuleIds = <String>[];
    final pendingRuleIds = <String>[];
    var seedOffset = 0;
    const engine = RuleEngine();

    for (final trigger in triggers) {
      final matchingRules = rules
          .where((rule) => rule.trigger == trigger)
          .toList(growable: false);
      for (final entityId in initialEntities.keys) {
        var currentEntity = currentEntities[entityId]!;
        for (final rule in matchingRules) {
          final seed = randomSeed + seedOffset++;
          final resolution = engine.resolve(
            rule: rule,
            actor: currentEntity,
            randomSeed: seed,
            relations: currentRelations,
          );
          final application = engine.apply(
            resolution: resolution,
            entity: currentEntity,
            relations: currentRelations,
          );
          currentEntity = application.entity;
          currentRelations = application.relations;
          if (resolution.shouldApply) appliedRuleIds.add(rule.id);
          if (resolution.requiresAdjudication) pendingRuleIds.add(rule.id);
          evaluations.add({
            'trigger': trigger.name,
            'actorId': entityId,
            'ruleId': rule.id,
            'ruleName': rule.name,
            'conditionsMatched': resolution.conditionsMatched,
            'requiresAdjudication': resolution.requiresAdjudication,
            'succeeded': resolution.succeeded,
            'applied': resolution.shouldApply,
            'explanation': resolution.explanation,
            if (resolution.probability != null)
              'probability': resolution.probability,
            if (resolution.roll != null) 'roll': resolution.roll,
            'randomSeed': seed,
          });
          for (final generated in application.generatedEventPayloads) {
            generatedEvents.add({
              ...generated,
              'actorId': entityId,
              'trigger': trigger.name,
              'randomSeed': seed,
            });
          }
        }
        currentEntities[entityId] = currentEntity;
      }
    }

    const deepEquality = DeepCollectionEquality();
    const unorderedEquality = DeepCollectionEquality.unordered();
    final changedEntities = <WorldEntity>[];
    final stateDiff = <String, Object?>{};
    for (final entry in currentEntities.entries) {
      final before = initialEntities[entry.key]!;
      final after = entry.value;
      final changed =
          !deepEquality.equals(before.values, after.values) ||
          !unorderedEquality.equals(before.tags, after.tags);
      if (!changed) continue;
      changedEntities.add(after);
      stateDiff[entry.key] = {
        'before': _stateSnapshot(before),
        'after': _stateSnapshot(after),
      };
    }

    final initialRelationMap = {
      for (final relation in initialRelations) relation.id: relation,
    };
    final changedRelations = currentRelations
        .where(
          (relation) => !deepEquality.equals(
            initialRelationMap[relation.id]?.values,
            relation.values,
          ),
        )
        .toList(growable: false);
    final relationDiff = <String, Object?>{
      for (final relation in changedRelations)
        relation.id: {
          'before': _relationSnapshot(initialRelationMap[relation.id]!),
          'after': _relationSnapshot(relation),
        },
    };

    return RuleTriggerBatchResult(
      entities: currentEntities.values.toList(growable: false),
      relations: currentRelations,
      changedEntities: changedEntities,
      changedRelations: changedRelations,
      stateDiff: stateDiff,
      relationDiff: relationDiff,
      evaluations: evaluations,
      generatedEventPayloads: generatedEvents,
      appliedRuleIds: appliedRuleIds.toSet().toList(growable: false),
      pendingRuleIds: pendingRuleIds.toSet().toList(growable: false),
    );
  }
}

Map<String, Object?> _stateSnapshot(WorldEntity entity) {
  return {
    'values': entity.values,
    'tags': entity.tags.toList(growable: false)..sort(),
  };
}

Map<String, Object?> _relationSnapshot(RelationEdge relation) {
  return {
    'id': relation.id,
    'projectId': relation.projectId,
    'sourceId': relation.sourceId,
    'targetId': relation.targetId,
    'type': relation.type,
    'values': relation.values,
    'visibility': relation.visibility.name,
  };
}
