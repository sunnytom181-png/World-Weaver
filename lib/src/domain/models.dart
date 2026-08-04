import 'dart:convert';
import 'dart:typed_data';

enum CanonStatus { draft, canon, retired }

enum GameType { strategy, character }

enum NarrativeDensity { concise, immersive }

enum ActorParticipation { participant, npc, supporting }

enum LoyaltyPolicy { ordinary, absolute }

enum DisclosureTier { public, familiar, trusted, secret, creatorOnly }

enum ChatChannelKind { publicLobby, group, direct }

enum InteractionKind { negotiation, trade, alliance, support, invitation }

enum InteractionStatus {
  awaitingResponse,
  accepted,
  rejected,
  countered,
  expired,
  resolved,
}

enum FieldKind {
  shortText,
  longText,
  number,
  boolean,
  enumeration,
  entityReference,
  list,
  resource,
  dateTime,
  imageReference,
}

enum ControllerMode { aiAuto, aiAssist, human, inactive }

enum PerspectiveMode { creator, immersive }

enum HostAuthorityKind { flow, adjudication, narration, canonManagement }

enum AuthorityController { ai, human }

enum ActionStatus {
  draft,
  proposed,
  validating,
  awaitingApproval,
  approved,
  rejected,
  committed,
  failed,
}

enum RuleTrigger {
  turnStart,
  actionSubmitted,
  eventCommitted,
  turnEnd,
  sceneClosed,
}

enum RuleResolver { deterministic, formula, weightedRandom, aiSuggested, human }

enum RuleConditionMode { all, any }

enum MemorySummaryKind { stage, handoff }

enum AttachmentOwnerKind { project, canonDocument, entity, event, worldMap }

enum RuleOperator {
  equals,
  notEquals,
  greaterThan,
  greaterThanOrEqual,
  lessThan,
  lessThanOrEqual,
  contains,
  exists,
}

enum RuleEffectOperator {
  set,
  increment,
  decrement,
  addTag,
  removeTag,
  createEvent,
}

enum SimulationScale { scene, strategic }

enum SimulationRunStatus {
  active,
  collecting,
  adjudicating,
  paused,
  completed,
  cancelled,
}

enum AutoRunStatus { running, paused, stopped, completed, failed }

enum AutoRunStopReason {
  userPaused,
  appRestarted,
  stepLimit,
  tokenLimit,
  costLimit,
  unknownPrice,
  simulationCompleted,
  needsAdjudication,
  modelFailure,
  noEligibleSeats,
  branchChanged,
}

enum VisibilityLevel { private, restricted, public, creatorOnly }

T enumByName<T extends Enum>(Iterable<T> values, Object? raw, T fallback) {
  if (raw is! String) return fallback;
  return values.firstWhere(
    (value) => value.name == raw,
    orElse: () => fallback,
  );
}

class WorldPreferences {
  const WorldPreferences({
    this.gameType = GameType.strategy,
    this.narrativeDensity = NarrativeDensity.concise,
    this.socialSimulationEnabled = true,
    this.ambientChatChance = 0.35,
  });

  final GameType gameType;
  final NarrativeDensity narrativeDensity;
  final bool socialSimulationEnabled;
  final double ambientChatChance;

  factory WorldPreferences.fromSettings(Map<String, Object?> settings) {
    final rawChance =
        (settings['ambientChatChance'] as num?)?.toDouble() ?? 0.35;
    return WorldPreferences(
      gameType: enumByName(
        GameType.values,
        settings['gameType'],
        GameType.strategy,
      ),
      narrativeDensity: enumByName(
        NarrativeDensity.values,
        settings['narrativeDensity'],
        NarrativeDensity.concise,
      ),
      socialSimulationEnabled:
          settings['socialSimulationEnabled'] as bool? ?? true,
      ambientChatChance: rawChance.clamp(0, 1),
    );
  }

  Map<String, Object?> applyTo(Map<String, Object?> settings) {
    return Map<String, Object?>.from(settings)
      ..['gameType'] = gameType.name
      ..['narrativeDensity'] = narrativeDensity.name
      ..['socialSimulationEnabled'] = socialSimulationEnabled
      ..['ambientChatChance'] = ambientChatChance;
  }
}

class ActorPlayPolicy {
  const ActorPlayPolicy({
    this.participation = ActorParticipation.npc,
    this.principalId,
    this.loyalty = LoyaltyPolicy.ordinary,
    this.confirmedByHost = false,
  });

  final ActorParticipation participation;
  final String? principalId;
  final LoyaltyPolicy loyalty;
  final bool confirmedByHost;

  bool get canActIndependently =>
      participation == ActorParticipation.participant;

  bool get blocksBetrayal =>
      principalId != null &&
      loyalty == LoyaltyPolicy.absolute &&
      confirmedByHost;

  Map<String, Object?> toJson() => {
    'participation': participation.name,
    if (principalId != null) 'principalId': principalId,
    'loyalty': loyalty.name,
    'confirmedByHost': confirmedByHost,
  };

  factory ActorPlayPolicy.fromJson(Map<String, Object?> json) {
    return ActorPlayPolicy(
      participation: enumByName(
        ActorParticipation.values,
        json['participation'],
        ActorParticipation.npc,
      ),
      principalId: json['principalId'] as String?,
      loyalty: enumByName(
        LoyaltyPolicy.values,
        json['loyalty'],
        LoyaltyPolicy.ordinary,
      ),
      confirmedByHost: json['confirmedByHost'] as bool? ?? false,
    );
  }
}

class EntityDisclosurePolicy {
  const EntityDisclosurePolicy({
    this.summary = DisclosureTier.public,
    this.fieldTiers = const {},
  });

  final DisclosureTier summary;
  final Map<String, DisclosureTier> fieldTiers;

  DisclosureTier tierFor(String fieldKey) =>
      fieldTiers[fieldKey] ?? DisclosureTier.creatorOnly;

  Map<String, Object?> toJson() => {
    'summary': summary.name,
    'fieldTiers': {
      for (final entry in fieldTiers.entries) entry.key: entry.value.name,
    },
  };

  factory EntityDisclosurePolicy.fromJson(Map<String, Object?> json) {
    final rawTiers = json['fieldTiers'];
    return EntityDisclosurePolicy(
      summary: enumByName(
        DisclosureTier.values,
        json['summary'],
        DisclosureTier.public,
      ),
      fieldTiers: rawTiers is Map<Object?, Object?>
          ? {
              for (final entry in rawTiers.entries)
                entry.key.toString(): enumByName(
                  DisclosureTier.values,
                  entry.value,
                  DisclosureTier.creatorOnly,
                ),
            }
          : const {},
    );
  }
}

class EntityFieldDefinition {
  const EntityFieldDefinition({
    required this.key,
    required this.label,
    required this.kind,
    this.description = '',
    this.required = false,
    this.defaultValue,
    this.options = const [],
    this.defaultDisclosure = DisclosureTier.creatorOnly,
  });

  final String key;
  final String label;
  final FieldKind kind;
  final String description;
  final bool required;
  final Object? defaultValue;
  final List<String> options;
  final DisclosureTier defaultDisclosure;

  Map<String, Object?> toJson() => {
    'key': key,
    'label': label,
    'kind': kind.name,
    'description': description,
    'required': required,
    'defaultValue': defaultValue,
    'options': options,
    'defaultDisclosure': defaultDisclosure.name,
  };

  factory EntityFieldDefinition.fromJson(Map<String, Object?> json) {
    return EntityFieldDefinition(
      key: json['key'] as String,
      label: json['label'] as String,
      kind: enumByName(FieldKind.values, json['kind'], FieldKind.shortText),
      description: json['description'] as String? ?? '',
      required: json['required'] as bool? ?? false,
      defaultValue: json['defaultValue'],
      options: (json['options'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      defaultDisclosure: enumByName(
        DisclosureTier.values,
        json['defaultDisclosure'],
        DisclosureTier.creatorOnly,
      ),
    );
  }
}

class EntityTypeDefinition {
  const EntityTypeDefinition({
    required this.id,
    required this.projectId,
    required this.name,
    required this.icon,
    required this.fields,
    this.description = '',
  });

  final String id;
  final String projectId;
  final String name;
  final String icon;
  final String description;
  final List<EntityFieldDefinition> fields;

  Map<String, Object?> toJson() => {
    'id': id,
    'projectId': projectId,
    'name': name,
    'icon': icon,
    'description': description,
    'fields': fields.map((field) => field.toJson()).toList(),
  };

  factory EntityTypeDefinition.fromJson(Map<String, Object?> json) {
    return EntityTypeDefinition(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'category',
      description: json['description'] as String? ?? '',
      fields: (json['fields'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(EntityFieldDefinition.fromJson)
          .toList(growable: false),
    );
  }
}

class AgentSeat {
  const AgentSeat({
    required this.mode,
    this.providerProfileId,
    this.model,
    this.systemPrompt = '',
    this.goals = const [],
    this.maxOutputTokens = 1200,
    this.temperature = 0.8,
    this.fallbackProviderProfileId,
    this.fallbackModel,
    this.fallbackEnabled = false,
  });

  final ControllerMode mode;
  final String? providerProfileId;
  final String? model;
  final String systemPrompt;
  final List<String> goals;
  final int maxOutputTokens;
  final double temperature;
  final String? fallbackProviderProfileId;
  final String? fallbackModel;
  final bool fallbackEnabled;

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'providerProfileId': providerProfileId,
    'model': model,
    'systemPrompt': systemPrompt,
    'goals': goals,
    'maxOutputTokens': maxOutputTokens,
    'temperature': temperature,
    'fallbackProviderProfileId': fallbackProviderProfileId,
    'fallbackModel': fallbackModel,
    'fallbackEnabled': fallbackEnabled,
  };

  factory AgentSeat.fromJson(Map<String, Object?> json) {
    return AgentSeat(
      mode: enumByName(
        ControllerMode.values,
        json['mode'],
        ControllerMode.aiAssist,
      ),
      providerProfileId: json['providerProfileId'] as String?,
      model: json['model'] as String?,
      systemPrompt: json['systemPrompt'] as String? ?? '',
      goals: (json['goals'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      maxOutputTokens: (json['maxOutputTokens'] as num?)?.toInt() ?? 1200,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.8,
      fallbackProviderProfileId: json['fallbackProviderProfileId'] as String?,
      fallbackModel: json['fallbackModel'] as String?,
      fallbackEnabled: json['fallbackEnabled'] as bool? ?? false,
    );
  }
}

class WorldEntity {
  const WorldEntity({
    required this.id,
    required this.projectId,
    required this.typeId,
    required this.name,
    required this.summary,
    required this.values,
    required this.tags,
    required this.seat,
    this.playPolicy = const ActorPlayPolicy(),
    this.disclosure = const EntityDisclosurePolicy(),
  });

  final String id;
  final String projectId;
  final String typeId;
  final String name;
  final String summary;
  final Map<String, Object?> values;
  final Set<String> tags;
  final AgentSeat seat;
  final ActorPlayPolicy playPolicy;
  final EntityDisclosurePolicy disclosure;

  WorldEntity copyWith({
    String? name,
    String? summary,
    Map<String, Object?>? values,
    Set<String>? tags,
    AgentSeat? seat,
    ActorPlayPolicy? playPolicy,
    EntityDisclosurePolicy? disclosure,
  }) {
    return WorldEntity(
      id: id,
      projectId: projectId,
      typeId: typeId,
      name: name ?? this.name,
      summary: summary ?? this.summary,
      values: values ?? this.values,
      tags: tags ?? this.tags,
      seat: seat ?? this.seat,
      playPolicy: playPolicy ?? this.playPolicy,
      disclosure: disclosure ?? this.disclosure,
    );
  }
}

class RelationEdge {
  const RelationEdge({
    required this.id,
    required this.projectId,
    required this.sourceId,
    required this.targetId,
    required this.type,
    this.values = const {},
    this.visibility = VisibilityLevel.public,
  });

  final String id;
  final String projectId;
  final String sourceId;
  final String targetId;
  final String type;
  final Map<String, Object?> values;
  final VisibilityLevel visibility;
}

class HostAuthority {
  const HostAuthority({
    this.flow = AuthorityController.ai,
    this.adjudication = AuthorityController.human,
    this.narration = AuthorityController.ai,
    this.canonManagement = AuthorityController.human,
  });

  final AuthorityController flow;
  final AuthorityController adjudication;
  final AuthorityController narration;
  final AuthorityController canonManagement;

  AuthorityController controllerFor(HostAuthorityKind kind) => switch (kind) {
    HostAuthorityKind.flow => flow,
    HostAuthorityKind.adjudication => adjudication,
    HostAuthorityKind.narration => narration,
    HostAuthorityKind.canonManagement => canonManagement,
  };

  Map<String, Object?> toJson() => {
    'flow': flow.name,
    'adjudication': adjudication.name,
    'narration': narration.name,
    'canonManagement': canonManagement.name,
  };

  factory HostAuthority.fromJson(Map<String, Object?> json) {
    return HostAuthority(
      flow: enumByName(
        AuthorityController.values,
        json['flow'],
        AuthorityController.ai,
      ),
      adjudication: enumByName(
        AuthorityController.values,
        json['adjudication'],
        AuthorityController.human,
      ),
      narration: enumByName(
        AuthorityController.values,
        json['narration'],
        AuthorityController.ai,
      ),
      canonManagement: enumByName(
        AuthorityController.values,
        json['canonManagement'],
        AuthorityController.human,
      ),
    );
  }
}

class ActionProposal {
  const ActionProposal({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.actorId,
    required this.actionType,
    required this.intent,
    required this.arguments,
    required this.payload,
    required this.visibility,
    required this.status,
    required this.createdAt,
    this.simulationRunId,
    this.targetIds = const [],
    this.requestedResources = const {},
    this.initiative = 0,
  });

  final String id;
  final String projectId;
  final String branchId;
  final String? simulationRunId;
  final String actorId;
  final String actionType;
  final String intent;
  final List<String> arguments;
  final Map<String, Object?> payload;
  final List<String> targetIds;
  final Map<String, num> requestedResources;
  final int initiative;
  final VisibilityLevel visibility;
  final ActionStatus status;
  final DateTime createdAt;
}

class SimulationRun {
  const SimulationRun({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.scale,
    required this.title,
    required this.status,
    required this.participantIds,
    required this.stepLimit,
    required this.currentStep,
    required this.createdAt,
    this.locationId,
    this.linkedEventId,
    this.timeUnit,
    this.anchorTimeStep = 0,
    this.completedAt,
  });

  final String id;
  final String projectId;
  final String branchId;
  final SimulationScale scale;
  final String title;
  final SimulationRunStatus status;
  final List<String> participantIds;
  final String? locationId;
  final String? linkedEventId;
  final String? timeUnit;
  final int anchorTimeStep;
  final int stepLimit;
  final int currentStep;
  final DateTime createdAt;
  final DateTime? completedAt;
}

class WorldClockState {
  const WorldClockState({
    this.step = 0,
    this.unit = '回合',
    this.lastAdvancedRunId,
  });

  final int step;
  final String unit;
  final String? lastAdvancedRunId;

  String get label => '第 $step $unit';

  Map<String, Object?> toJson() => {
    'step': step,
    'unit': unit,
    if (lastAdvancedRunId != null) 'lastAdvancedRunId': lastAdvancedRunId,
  };

  factory WorldClockState.fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) return const WorldClockState();
    final step = (raw['step'] as num?)?.toInt() ?? 0;
    final unit = raw['unit'] as String? ?? '回合';
    return WorldClockState(
      step: step < 0 ? 0 : step,
      unit: unit.trim().isEmpty ? '回合' : unit,
      lastAdvancedRunId: raw['lastAdvancedRunId'] as String?,
    );
  }
}

class MemorySummary {
  const MemorySummary({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.kind,
    required this.title,
    required this.content,
    required this.startSequence,
    required this.endSequence,
    required this.sourceEventIds,
    required this.visibility,
    required this.createdAt,
    this.observerId,
  });

  final String id;
  final String projectId;
  final String branchId;
  final MemorySummaryKind kind;
  final String title;
  final String content;
  final int startSequence;
  final int endSequence;
  final List<String> sourceEventIds;
  final VisibilityLevel visibility;
  final DateTime createdAt;
  final String? observerId;

  Map<String, Object?> toJson() => {
    'id': id,
    'projectId': projectId,
    'branchId': branchId,
    'kind': kind.name,
    'title': title,
    'content': content,
    'startSequence': startSequence,
    'endSequence': endSequence,
    'sourceEventIds': sourceEventIds,
    'visibility': visibility.name,
    'createdAt': createdAt.toIso8601String(),
    if (observerId != null) 'observerId': observerId,
  };
}

class RuleCondition {
  const RuleCondition({
    required this.fieldPath,
    required this.operator,
    this.expected,
    this.relationId,
  });

  final String fieldPath;
  final RuleOperator operator;
  final Object? expected;
  final String? relationId;

  Map<String, Object?> toJson() => {
    'fieldPath': fieldPath,
    'operator': operator.name,
    'expected': expected,
    if (relationId != null) 'relationId': relationId,
  };

  factory RuleCondition.fromJson(Map<String, Object?> json) => RuleCondition(
    fieldPath: json['fieldPath'] as String,
    operator: enumByName(
      RuleOperator.values,
      json['operator'],
      RuleOperator.equals,
    ),
    expected: json['expected'],
    relationId: json['relationId'] as String?,
  );
}

class RuleEffect {
  const RuleEffect({
    required this.operator,
    required this.fieldPath,
    this.value,
    this.formula,
    this.relationId,
  });

  final RuleEffectOperator operator;
  final String fieldPath;
  final Object? value;
  final String? formula;
  final String? relationId;

  Map<String, Object?> toJson() => {
    'operator': operator.name,
    'fieldPath': fieldPath,
    'value': value,
    if (formula != null) 'formula': formula,
    if (relationId != null) 'relationId': relationId,
  };

  factory RuleEffect.fromJson(Map<String, Object?> json) => RuleEffect(
    operator: enumByName(
      RuleEffectOperator.values,
      json['operator'],
      RuleEffectOperator.set,
    ),
    fieldPath: json['fieldPath'] as String,
    value: json['value'],
    formula: json['formula'] as String?,
    relationId: json['relationId'] as String?,
  );
}

class RuleDefinition {
  const RuleDefinition({
    required this.id,
    required this.projectId,
    required this.name,
    required this.trigger,
    required this.resolver,
    required this.conditions,
    required this.effects,
    this.description = '',
    this.enabled = true,
    this.successWeight = 0.5,
    this.conditionMode = RuleConditionMode.all,
    this.formula,
  });

  final String id;
  final String projectId;
  final String name;
  final String description;
  final RuleTrigger trigger;
  final RuleResolver resolver;
  final List<RuleCondition> conditions;
  final List<RuleEffect> effects;
  final bool enabled;
  final double successWeight;
  final RuleConditionMode conditionMode;
  final String? formula;

  Map<String, Object?> toJson() => {
    'id': id,
    'projectId': projectId,
    'name': name,
    'description': description,
    'trigger': trigger.name,
    'resolver': resolver.name,
    'conditions': conditions.map((item) => item.toJson()).toList(),
    'effects': effects.map((item) => item.toJson()).toList(),
    'enabled': enabled,
    'successWeight': successWeight,
    'conditionMode': conditionMode.name,
    if (formula != null) 'formula': formula,
  };

  factory RuleDefinition.fromJson(Map<String, Object?> json) => RuleDefinition(
    id: json['id'] as String,
    projectId: json['projectId'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    trigger: enumByName(
      RuleTrigger.values,
      json['trigger'],
      RuleTrigger.actionSubmitted,
    ),
    resolver: enumByName(
      RuleResolver.values,
      json['resolver'],
      RuleResolver.deterministic,
    ),
    conditions: (json['conditions'] as List<Object?>? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(RuleCondition.fromJson)
        .toList(growable: false),
    effects: (json['effects'] as List<Object?>? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(RuleEffect.fromJson)
        .toList(growable: false),
    enabled: json['enabled'] as bool? ?? true,
    successWeight: (json['successWeight'] as num?)?.toDouble() ?? 0.5,
    conditionMode: enumByName(
      RuleConditionMode.values,
      json['conditionMode'],
      RuleConditionMode.all,
    ),
    formula: json['formula'] as String?,
  );
}

class SimulationEvent {
  const SimulationEvent({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.sequence,
    required this.type,
    required this.truePayload,
    required this.publicNarrative,
    required this.perceptionDeltas,
    required this.createdAt,
    this.actorId,
    this.sourceActionId,
    this.randomSeed,
  });

  final String id;
  final String projectId;
  final String branchId;
  final int sequence;
  final String type;
  final String? actorId;
  final String? sourceActionId;
  final Map<String, Object?> truePayload;
  final String publicNarrative;
  final Map<String, Map<String, Object?>> perceptionDeltas;
  final DateTime createdAt;
  final int? randomSeed;
}

class KnowledgeFact {
  const KnowledgeFact({
    required this.id,
    required this.projectId,
    required this.observerId,
    required this.factKey,
    required this.content,
    required this.confidence,
    required this.visibility,
    required this.discoveredAt,
    this.sourceEventId,
  });

  final String id;
  final String projectId;
  final String observerId;
  final String factKey;
  final String content;
  final double confidence;
  final VisibilityLevel visibility;
  final DateTime discoveredAt;
  final String? sourceEventId;
}

class WorldAttachment {
  const WorldAttachment({
    required this.id,
    required this.projectId,
    required this.ownerKind,
    required this.fileName,
    required this.mediaType,
    required this.byteLength,
    required this.sha256,
    required this.content,
    required this.createdAt,
    this.ownerId,
  });

  final String id;
  final String projectId;
  final AttachmentOwnerKind ownerKind;
  final String? ownerId;
  final String fileName;
  final String mediaType;
  final int byteLength;
  final String sha256;
  final Uint8List content;
  final DateTime createdAt;
}

class AutoRunBudget {
  const AutoRunBudget({
    this.maxStrategicTurns = 5,
    this.maxSceneSteps = 20,
    this.maxTokens = 50000,
    this.maxConcurrentRequests = 3,
    this.maxEstimatedCost,
  });

  final int maxStrategicTurns;
  final int maxSceneSteps;
  final int maxTokens;
  final int maxConcurrentRequests;
  final double? maxEstimatedCost;
}

String encodeJson(Object? value) => jsonEncode(value);

Map<String, Object?> decodeJsonMap(String value) {
  return (jsonDecode(value) as Map<Object?, Object?>).map(
    (key, item) => MapEntry(key.toString(), item),
  );
}
