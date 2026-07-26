import 'dart:convert';

import '../domain/models.dart';
import 'app_database.dart';

EntityTypeDefinition entityTypeFromRecord(EntityTypeRecord record) {
  final decoded = jsonDecode(record.fieldsJson);
  return EntityTypeDefinition(
    id: record.id,
    projectId: record.projectId,
    name: record.name,
    icon: record.icon,
    description: record.description,
    fields: decoded is List<Object?>
        ? decoded
              .whereType<Map<String, Object?>>()
              .map(EntityFieldDefinition.fromJson)
              .toList(growable: false)
        : const [],
  );
}

WorldEntity entityFromRecord(WorldEntityRecord record) {
  final tags = jsonDecode(record.tagsJson);
  return WorldEntity(
    id: record.id,
    projectId: record.projectId,
    typeId: record.typeId,
    name: record.name,
    summary: record.summary,
    values: decodeJsonMap(record.valuesJson),
    tags: tags is List<Object?> ? tags.whereType<String>().toSet() : {},
    seat: AgentSeat.fromJson(decodeJsonMap(record.seatJson)),
    playPolicy: ActorPlayPolicy.fromJson(
      decodeJsonMap(record.playPolicyJson),
    ),
    disclosure: EntityDisclosurePolicy.fromJson(
      decodeJsonMap(record.disclosureJson),
    ),
  );
}

RelationEdge relationFromRecord(RelationRecord record) {
  return RelationEdge(
    id: record.id,
    projectId: record.projectId,
    sourceId: record.sourceId,
    targetId: record.targetId,
    type: record.type,
    values: decodeJsonMap(record.valuesJson),
    visibility: enumByName(
      VisibilityLevel.values,
      record.visibility,
      VisibilityLevel.public,
    ),
  );
}

ActionProposal actionFromRecord(ActionProposalRecord record) {
  final value = decodeJsonMap(record.proposalJson);
  final resources = value['requestedResources'];
  return ActionProposal(
    id: record.id,
    projectId: record.projectId,
    branchId: record.branchId,
    simulationRunId: record.simulationRunId,
    actorId: record.actorId,
    actionType: record.actionType,
    intent: value['intent'] as String? ?? '',
    arguments: (value['arguments'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(growable: false),
    payload: (value['payload'] as Map<Object?, Object?>? ?? const {}).map(
      (key, item) => MapEntry(key.toString(), item),
    ),
    targetIds: (value['targetIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(growable: false),
    requestedResources: (resources as Map<Object?, Object?>? ?? const {}).map(
      (key, item) => MapEntry(
        key.toString(),
        item is num ? item : num.tryParse(item.toString()) ?? 0,
      ),
    ),
    initiative: (value['initiative'] as num?)?.toInt() ?? 0,
    visibility: enumByName(
      VisibilityLevel.values,
      value['visibility'],
      VisibilityLevel.private,
    ),
    status: enumByName(
      ActionStatus.values,
      record.status,
      ActionStatus.proposed,
    ),
    createdAt: record.createdAt,
  );
}

SimulationRun simulationRunFromRecord(SimulationRunRecord record) {
  final participants = jsonDecode(record.participantIdsJson);
  return SimulationRun(
    id: record.id,
    projectId: record.projectId,
    branchId: record.branchId,
    scale: enumByName(
      SimulationScale.values,
      record.scale,
      SimulationScale.strategic,
    ),
    title: record.title,
    status: enumByName(
      SimulationRunStatus.values,
      record.status,
      SimulationRunStatus.cancelled,
    ),
    participantIds: participants is List<Object?>
        ? participants.whereType<String>().toList(growable: false)
        : const [],
    locationId: record.locationId,
    linkedEventId: record.linkedEventId,
    timeUnit: record.timeUnit,
    anchorTimeStep: record.anchorTimeStep,
    stepLimit: record.stepLimit,
    currentStep: record.currentStep,
    createdAt: record.createdAt,
    completedAt: record.completedAt,
  );
}

MemorySummary memorySummaryFromRecord(MemorySummaryRecord record) {
  final sourceEventIds = jsonDecode(record.sourceEventIdsJson);
  return MemorySummary(
    id: record.id,
    projectId: record.projectId,
    branchId: record.branchId,
    kind: enumByName(
      MemorySummaryKind.values,
      record.kind,
      MemorySummaryKind.stage,
    ),
    title: record.title,
    content: record.content,
    startSequence: record.startSequence,
    endSequence: record.endSequence,
    sourceEventIds: sourceEventIds is List<Object?>
        ? sourceEventIds.whereType<String>().toList(growable: false)
        : const [],
    visibility: enumByName(
      VisibilityLevel.values,
      record.visibility,
      VisibilityLevel.public,
    ),
    observerId: record.observerId,
    createdAt: record.createdAt,
  );
}

SimulationEvent eventFromRecord(WorldEventRecord record) {
  final deltas = decodeJsonMap(record.perceptionDeltasJson);
  return SimulationEvent(
    id: record.id,
    projectId: record.projectId,
    branchId: record.branchId,
    sequence: record.sequence,
    type: record.eventType,
    actorId: record.actorId,
    sourceActionId: record.sourceActionId,
    truePayload: decodeJsonMap(record.truePayloadJson),
    publicNarrative: record.publicNarrative,
    perceptionDeltas: deltas.map(
      (key, value) => MapEntry(
        key,
        (value as Map<Object?, Object?>? ?? const {}).map(
          (innerKey, innerValue) => MapEntry(innerKey.toString(), innerValue),
        ),
      ),
    ),
    createdAt: record.createdAt,
    randomSeed: record.randomSeed,
  );
}

KnowledgeFact knowledgeFromRecord(KnowledgeRecord record) {
  return KnowledgeFact(
    id: record.id,
    projectId: record.projectId,
    observerId: record.observerId,
    factKey: record.factKey,
    content: record.content,
    confidence: record.confidence,
    visibility: enumByName(
      VisibilityLevel.values,
      record.visibility,
      VisibilityLevel.private,
    ),
    sourceEventId: record.sourceEventId,
    discoveredAt: record.discoveredAt,
  );
}
