import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import '../simulation/model_call_budget.dart';

enum WorldbuildingFocus { mixed, background, governments, characters }

extension WorldbuildingFocusPresentation on WorldbuildingFocus {
  String get label => switch (this) {
    WorldbuildingFocus.mixed => '综合规划',
    WorldbuildingFocus.background => '世界背景',
    WorldbuildingFocus.governments => '政权与势力',
    WorldbuildingFocus.characters => '角色与人物',
  };

  String get promptInstruction => switch (this) {
    WorldbuildingFocus.mixed => '同时提出世界背景文档、必要的实体类型，以及可直接审核的政权和角色草稿。',
    WorldbuildingFocus.background =>
      '重点提出历史、地理、社会、文化、科技或超自然规则等世界背景文档。'
          '除非用户明确要求，否则 entities 返回空数组。',
    WorldbuildingFocus.governments =>
      '重点提出相互有张力的政权、国家、组织或势力草稿；kind 必须为 government。'
          '可以附带解释它们所需的背景文档。',
    WorldbuildingFocus.characters =>
      '重点提出有明确欲望、弱点、关系钩子和秘密的角色草稿；kind 必须为 character。'
          '可以附带解释角色处境所需的背景文档。',
  };
}

enum SuggestedEntityKind { government, character }

extension SuggestedEntityKindPresentation on SuggestedEntityKind {
  String get label => switch (this) {
    SuggestedEntityKind.government => '政权',
    SuggestedEntityKind.character => '角色',
  };
}

class SuggestedCanonDocument {
  const SuggestedCanonDocument({
    required this.title,
    required this.body,
    required this.reason,
  });

  final String title;
  final String body;
  final String reason;

  factory SuggestedCanonDocument.fromJson(Map<String, Object?> json) {
    return SuggestedCanonDocument(
      title: json['title'] as String? ?? '未命名设定',
      body: json['body'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
    );
  }
}

class SuggestedEntityType {
  const SuggestedEntityType({
    required this.name,
    required this.description,
    required this.fields,
  });

  final String name;
  final String description;
  final List<EntityFieldDefinition> fields;

  factory SuggestedEntityType.fromJson(Map<String, Object?> json) {
    final fields = <EntityFieldDefinition>[];
    for (final value
        in (json['fields'] as List<Object?>? ?? const [])
            .whereType<Map<String, Object?>>()) {
      fields.add(
        EntityFieldDefinition(
          key: value['key'] as String? ?? 'field',
          label: value['label'] as String? ?? '字段',
          kind: enumByName(
            FieldKind.values,
            value['kind'],
            FieldKind.shortText,
          ),
          description: value['description'] as String? ?? '',
        ),
      );
    }
    return SuggestedEntityType(
      name: json['name'] as String? ?? '新实体类型',
      description: json['description'] as String? ?? '',
      fields: fields,
    );
  }
}

class SuggestedWorldEntity {
  const SuggestedWorldEntity({
    required this.kind,
    required this.name,
    required this.summary,
    required this.reason,
    required this.tags,
    required this.identity,
    required this.affiliation,
    required this.goals,
    required this.strengths,
    required this.conflicts,
    required this.secrets,
  });

  final SuggestedEntityKind kind;
  final String name;
  final String summary;
  final String reason;
  final List<String> tags;
  final String identity;
  final String affiliation;
  final List<String> goals;
  final List<String> strengths;
  final List<String> conflicts;
  final List<String> secrets;

  factory SuggestedWorldEntity.fromJson(Map<String, Object?> json) {
    List<String> strings(String key) =>
        (json[key] as List<Object?>? ?? const []).whereType<String>().toList(
          growable: false,
        );

    return SuggestedWorldEntity(
      kind: enumByName(
        SuggestedEntityKind.values,
        json['kind'],
        SuggestedEntityKind.character,
      ),
      name: json['name'] as String? ?? '未命名实体',
      summary: json['summary'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      tags: strings('tags'),
      identity: json['identity'] as String? ?? '',
      affiliation: json['affiliation'] as String? ?? '',
      goals: strings('goals'),
      strengths: strings('strengths'),
      conflicts: strings('conflicts'),
      secrets: strings('secrets'),
    );
  }
}

class SuggestedRelation {
  const SuggestedRelation({
    required this.sourceName,
    required this.targetName,
    required this.type,
    required this.description,
    required this.reason,
  });

  final String sourceName;
  final String targetName;
  final String type;
  final String description;
  final String reason;

  factory SuggestedRelation.fromJson(Map<String, Object?> json) {
    return SuggestedRelation(
      sourceName: json['sourceName'] as String? ?? '',
      targetName: json['targetName'] as String? ?? '',
      type: json['type'] as String? ?? '',
      description: json['description'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
    );
  }
}

class WorldbuildingProposal {
  const WorldbuildingProposal({
    required this.summary,
    required this.questions,
    required this.documents,
    required this.entityTypes,
    required this.entities,
    required this.conflicts,
    this.relations = const [],
  });

  final String summary;
  final List<String> questions;
  final List<SuggestedCanonDocument> documents;
  final List<SuggestedEntityType> entityTypes;
  final List<SuggestedWorldEntity> entities;
  final List<String> conflicts;
  final List<SuggestedRelation> relations;

  factory WorldbuildingProposal.fromJson(Map<String, Object?> json) {
    return WorldbuildingProposal(
      summary: json['summary'] as String? ?? '',
      questions: (json['questions'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      documents: (json['documents'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(SuggestedCanonDocument.fromJson)
          .toList(growable: false),
      entityTypes: (json['entityTypes'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(SuggestedEntityType.fromJson)
          .toList(growable: false),
      entities: (json['entities'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(SuggestedWorldEntity.fromJson)
          .toList(growable: false),
      conflicts: (json['conflicts'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      relations: (json['relations'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(SuggestedRelation.fromJson)
          .toList(growable: false),
    );
  }
}

class WorldbuildingApplySummary {
  const WorldbuildingApplySummary({
    required this.documentCount,
    required this.entityTypeCount,
    required this.entityCount,
    required this.relationCount,
  });

  final int documentCount;
  final int entityTypeCount;
  final int entityCount;
  final int relationCount;
}

class WorldbuildingAssistant {
  WorldbuildingAssistant({
    required this.database,
    required this.credentials,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final Uuid _uuid;

  static const responseSchema = <String, Object?>{
    'type': 'object',
    'required': [
      'summary',
      'questions',
      'documents',
      'entityTypes',
      'entities',
      'relations',
      'conflicts',
    ],
    'properties': {
      'summary': {'type': 'string'},
      'questions': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'documents': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['title', 'body', 'reason'],
          'properties': {
            'title': {'type': 'string'},
            'body': {'type': 'string'},
            'reason': {'type': 'string'},
          },
        },
      },
      'entityTypes': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['name', 'description', 'fields'],
          'properties': {
            'name': {'type': 'string'},
            'description': {'type': 'string'},
            'fields': {
              'type': 'array',
              'items': {
                'type': 'object',
                'required': ['key', 'label', 'kind', 'description'],
                'properties': {
                  'key': {'type': 'string'},
                  'label': {'type': 'string'},
                  'kind': {
                    'type': 'string',
                    'enum': [
                      'shortText',
                      'longText',
                      'number',
                      'boolean',
                      'enumeration',
                      'entityReference',
                      'list',
                      'resource',
                      'dateTime',
                    ],
                  },
                  'description': {'type': 'string'},
                },
              },
            },
          },
        },
      },
      'entities': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': [
            'kind',
            'name',
            'summary',
            'reason',
            'tags',
            'identity',
            'affiliation',
            'goals',
            'strengths',
            'conflicts',
            'secrets',
          ],
          'properties': {
            'kind': {
              'type': 'string',
              'enum': ['government', 'character'],
            },
            'name': {'type': 'string'},
            'summary': {'type': 'string'},
            'reason': {'type': 'string'},
            'tags': {
              'type': 'array',
              'items': {'type': 'string'},
            },
            'identity': {'type': 'string'},
            'affiliation': {'type': 'string'},
            'goals': {
              'type': 'array',
              'items': {'type': 'string'},
            },
            'strengths': {
              'type': 'array',
              'items': {'type': 'string'},
            },
            'conflicts': {
              'type': 'array',
              'items': {'type': 'string'},
            },
            'secrets': {
              'type': 'array',
              'items': {'type': 'string'},
            },
          },
        },
      },
      'relations': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': [
            'sourceName',
            'targetName',
            'type',
            'description',
            'reason',
          ],
          'properties': {
            'sourceName': {'type': 'string'},
            'targetName': {'type': 'string'},
            'type': {'type': 'string'},
            'description': {'type': 'string'},
            'reason': {'type': 'string'},
          },
        },
      },
      'conflicts': {
        'type': 'array',
        'items': {'type': 'string'},
      },
    },
  };

  Future<WorldbuildingProposal> generate({
    required String projectId,
    required String providerProfileId,
    required String brief,
    WorldbuildingFocus focus = WorldbuildingFocus.mixed,
    bool includeRelations = true,
    AgentTurnCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    final profile = await database.findProviderProfile(providerProfileId);
    if (profile == null) throw StateError('找不到模型配置');
    if (profile.defaultModel.trim().isEmpty) {
      throw StateError('请先为模型配置填写默认模型');
    }
    final runtime = await resolveProviderRuntime(
      profile: profile,
      credentials: credentials,
    );
    final documents = await database.loadCanonDocuments(projectId);
    final currentCanon = documents
        .where((document) => document.status == CanonStatus.canon.name)
        .map((document) => '# ${document.title}\n${document.body}')
        .join('\n\n');
    final entityRecords = await database.loadEntities(projectId);
    final currentEntities = entityRecords
        .map(
          (entity) =>
              '- ${entity.name}${entity.summary.isEmpty ? '' : '：${entity.summary}'}',
        )
        .join('\n');
    final entityNames = {
      for (final entity in entityRecords) entity.id: entity.name,
    };
    final currentRelations = (await database.loadRelations(projectId))
        .map(
          (relation) =>
              '- ${entityNames[relation.sourceId] ?? '未知实体'} '
              '—${relation.type}→ '
              '${entityNames[relation.targetId] ?? '未知实体'}',
        )
        .join('\n');
    final relationInstruction = includeRelations
        ? '用户已明确选择同时规划关系图。'
              '可以建议少量支撑背景的政权或角色，并在 relations 中给出有叙事作用的有向关系。'
              '关系端点必须精确使用当前已有实体或本次 entities 中的名称；避免重复现有同类关系。'
        : '用户选择不让 AI 规划关系图；relations 必须返回空数组。';
    final request = ModelRequest(
      requestId: _uuid.v4(),
      model: profile.defaultModel,
      systemPrompt:
          '你是一个严谨的世界观共同创作者。不得替用户决定最终设定。'
          '识别缺失信息和已有矛盾，输出可以逐项审核的草案。'
          '不要假设固定题材，不要把建议写成已经发生的正式事实。'
          '政权和角色必须彼此有可用于叙事或推演的差异，避免空泛套话。'
          '政权和角色会使用应用内置实体类型，不要在 entityTypes 中重复建议“政权”或“角色”。'
          '${focus.promptInstruction}'
          '$relationInstruction',
      messages: [
        ModelMessage(
          role: ModelRole.user,
          content:
              '用户的新构想：\n$brief\n\n'
              '当前正式设定：\n'
              '${currentCanon.isEmpty ? '（目前为空）' : currentCanon}\n\n'
              '当前已有实体：\n'
              '${currentEntities.isEmpty ? '（目前为空）' : currentEntities}\n\n'
              '当前已有关系：\n'
              '${currentRelations.isEmpty ? '（目前为空）' : currentRelations}',
        ),
      ],
      responseSchema: responseSchema,
      temperature: 0.75,
      maxOutputTokens: 4200,
    );

    Object? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      cancellation?.throwIfCancelled();
      final attemptRequest = attempt == 0
          ? request
          : ModelRequest(
              requestId: _uuid.v4(),
              model: request.model,
              systemPrompt:
                  '${request.systemPrompt}\n'
                  '上一次输出无法解析。务必只输出一个有效 JSON 对象。',
              messages: request.messages,
              responseSchema: responseSchema,
              temperature: 0.4,
              maxOutputTokens: request.maxOutputTokens,
            );
      try {
        cancellation?.register(
          attemptRequest.requestId,
          () => runtime.adapter.cancel(attemptRequest.requestId),
        );
        final result = await runtime.adapter.generateStructured(attemptRequest);
        cancellation?.throwIfCancelled();
        return WorldbuildingProposal.fromJson(result.value);
      } on AgentTurnCancelled {
        rethrow;
      } on Object catch (error) {
        lastError = error;
      } finally {
        cancellation?.unregister(attemptRequest.requestId);
      }
    }
    throw FormatException('模型两次未返回有效世界观草案：$lastError');
  }

  Future<WorldbuildingApplySummary> applyAsDraft({
    required String projectId,
    required WorldbuildingProposal proposal,
    required Set<int> selectedDocuments,
    required Set<int> selectedEntityTypes,
    Set<int> selectedEntities = const {},
    Set<int> selectedRelations = const {},
  }) async {
    if (selectedDocuments.any(
      (index) => index < 0 || index >= proposal.documents.length,
    )) {
      throw RangeError('至少一个设定文档选择超出草案范围');
    }
    if (selectedEntityTypes.any(
      (index) => index < 0 || index >= proposal.entityTypes.length,
    )) {
      throw RangeError('至少一个实体类型选择超出草案范围');
    }
    if (selectedEntities.any(
      (index) => index < 0 || index >= proposal.entities.length,
    )) {
      throw RangeError('至少一个政权或角色选择超出草案范围');
    }
    if (selectedRelations.any(
      (index) => index < 0 || index >= proposal.relations.length,
    )) {
      throw RangeError('至少一个关系选择超出草案范围');
    }
    if (selectedEntities.any(
      (index) => proposal.entities[index].name.trim().isEmpty,
    )) {
      throw const FormatException('政权或角色草案名称不能为空');
    }
    final existingEntities = await database.loadEntities(projectId);
    final existingIdsByName = <String, String>{};
    for (final entity in existingEntities) {
      existingIdsByName.putIfAbsent(
        _normalizeEntityName(entity.name),
        () => entity.id,
      );
    }
    final proposedNames = <String>{};
    for (final index in selectedEntities) {
      final normalized = _normalizeEntityName(proposal.entities[index].name);
      if (!proposedNames.add(normalized)) {
        throw const FormatException('政权或角色草案中存在重名实体');
      }
      if (existingIdsByName.containsKey(normalized)) {
        throw FormatException(
          '实体“${proposal.entities[index].name}”已经存在；请取消该实体草案或修改名称后重试',
        );
      }
    }
    final availableNames = {...existingIdsByName.keys, ...proposedNames};
    for (final index in selectedRelations) {
      final relation = proposal.relations[index];
      final sourceName = _normalizeEntityName(relation.sourceName);
      final targetName = _normalizeEntityName(relation.targetName);
      if (sourceName.isEmpty ||
          targetName.isEmpty ||
          relation.type.trim().isEmpty) {
        throw const FormatException('关系草案必须包含起点、终点和关系类型');
      }
      if (sourceName == targetName) {
        throw FormatException('关系“${relation.type}”不能连接同一个实体');
      }
      if (!availableNames.contains(sourceName) ||
          !availableNames.contains(targetName)) {
        throw FormatException(
          '关系“${relation.sourceName} → ${relation.targetName}”的端点未被选择或不存在',
        );
      }
    }
    final selectedKinds = selectedEntities
        .map((index) => proposal.entities[index].kind)
        .toSet();
    await database.transaction(() async {
      var sortOrder = (await database.loadCanonDocuments(projectId)).length;
      for (final index in selectedDocuments.toList()..sort()) {
        final document = proposal.documents[index];
        await database.commitCanonDocument(
          id: _uuid.v4(),
          projectId: projectId,
          title: document.title,
          body:
              '${document.body}\n\n'
              '> AI 建议理由：${document.reason}',
          status: CanonStatus.draft,
          sortOrder: sortOrder++,
        );
      }
      for (final index in selectedEntityTypes.toList()..sort()) {
        final type = proposal.entityTypes[index];
        final matchingKind = SuggestedEntityKind.values
            .where(selectedKinds.contains)
            .where((kind) => kind.label == type.name)
            .firstOrNull;
        await database.commitEntityType(
          EntityTypeDefinition(
            id: _uuid.v4(),
            projectId: projectId,
            name: type.name,
            icon: 'auto_awesome',
            description: type.description,
            fields: matchingKind == null
                ? type.fields
                : _mergeFields(type.fields, _fieldsFor(matchingKind)),
          ),
        );
      }
      final typeIds = <SuggestedEntityKind, String>{};
      final existingTypes = await database.watchEntityTypes(projectId).first;
      for (final kind in SuggestedEntityKind.values.where(
        selectedKinds.contains,
      )) {
        final typeName = kind.label;
        final existing = existingTypes
            .where((type) => type.name == typeName)
            .firstOrNull;
        if (existing != null) {
          typeIds[kind] = existing.id;
          continue;
        }
        final typeId = _uuid.v4();
        await database.commitEntityType(
          EntityTypeDefinition(
            id: typeId,
            projectId: projectId,
            name: typeName,
            icon: kind == SuggestedEntityKind.government
                ? 'account_balance'
                : 'person',
            description: kind == SuggestedEntityKind.government
                ? '国家、政权、组织和政治势力'
                : '人物、代理人和关键角色',
            fields: _fieldsFor(kind),
          ),
        );
        typeIds[kind] = typeId;
      }
      final entityIdsByName = Map<String, String>.from(existingIdsByName);
      for (final index in selectedEntities.toList()..sort()) {
        final entity = proposal.entities[index];
        final entityId = _uuid.v4();
        await database.commitEntityChange(
          WorldEntity(
            id: entityId,
            projectId: projectId,
            typeId: typeIds[entity.kind]!,
            name: entity.name,
            summary:
                '${entity.summary}\n\n'
                'AI 建议理由：${entity.reason}',
            values: _valuesFor(entity),
            tags: {...entity.tags, 'AI草稿'},
            seat: const AgentSeat(mode: ControllerMode.inactive),
          ),
          eventType: 'entity.created',
        );
        entityIdsByName[_normalizeEntityName(entity.name)] = entityId;
      }
      for (final index in selectedRelations.toList()..sort()) {
        final relation = proposal.relations[index];
        await database.commitRelation(
          RelationEdge(
            id: _uuid.v4(),
            projectId: projectId,
            sourceId:
                entityIdsByName[_normalizeEntityName(relation.sourceName)]!,
            targetId:
                entityIdsByName[_normalizeEntityName(relation.targetName)]!,
            type: relation.type.trim(),
            values: {
              if (relation.description.trim().isNotEmpty)
                'description': relation.description.trim(),
              if (relation.reason.trim().isNotEmpty)
                'aiReason': relation.reason.trim(),
              'source': 'AI草稿审核',
            },
          ),
        );
      }
    });
    return WorldbuildingApplySummary(
      documentCount: selectedDocuments.length,
      entityTypeCount: selectedEntityTypes.length,
      entityCount: selectedEntities.length,
      relationCount: selectedRelations.length,
    );
  }

  static String _normalizeEntityName(String value) =>
      value.trim().toLowerCase();

  static List<EntityFieldDefinition> _fieldsFor(SuggestedEntityKind kind) => [
    EntityFieldDefinition(
      key: kind == SuggestedEntityKind.government ? 'system' : 'role',
      label: kind == SuggestedEntityKind.government ? '制度与定位' : '身份与定位',
      kind: FieldKind.longText,
    ),
    EntityFieldDefinition(
      key: kind == SuggestedEntityKind.government ? 'territory' : 'affiliation',
      label: kind == SuggestedEntityKind.government ? '核心地域' : '所属与关系',
      kind: FieldKind.longText,
    ),
    const EntityFieldDefinition(
      key: 'goals',
      label: '目标',
      kind: FieldKind.list,
    ),
    const EntityFieldDefinition(
      key: 'strengths',
      label: '资源与优势',
      kind: FieldKind.list,
    ),
    const EntityFieldDefinition(
      key: 'conflicts',
      label: '矛盾与弱点',
      kind: FieldKind.list,
    ),
    const EntityFieldDefinition(
      key: 'secrets',
      label: '秘密与伏笔',
      kind: FieldKind.list,
    ),
  ];

  static List<EntityFieldDefinition> _mergeFields(
    List<EntityFieldDefinition> current,
    List<EntityFieldDefinition> required,
  ) {
    final keys = current.map((field) => field.key).toSet();
    return [
      ...current,
      ...required.where((field) => !keys.contains(field.key)),
    ];
  }

  static Map<String, Object?> _valuesFor(SuggestedWorldEntity entity) => {
    if (entity.kind == SuggestedEntityKind.government)
      'system': entity.identity
    else
      'role': entity.identity,
    if (entity.kind == SuggestedEntityKind.government)
      'territory': entity.affiliation
    else
      'affiliation': entity.affiliation,
    'goals': entity.goals,
    'strengths': entity.strengths,
    'conflicts': entity.conflicts,
    'secrets': entity.secrets,
  };
}
