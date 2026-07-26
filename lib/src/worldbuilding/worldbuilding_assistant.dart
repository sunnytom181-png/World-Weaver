import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import '../simulation/model_call_budget.dart';
import 'faction_assistant.dart';

enum WorldbuildingFocus {
  mixed,
  background,
  governments,
  characters,
  connections,
}

extension WorldbuildingFocusPresentation on WorldbuildingFocus {
  String get label => switch (this) {
    WorldbuildingFocus.mixed => '综合规划',
    WorldbuildingFocus.background => '世界背景',
    WorldbuildingFocus.governments => '政权与势力',
    WorldbuildingFocus.characters => '角色与人物',
    WorldbuildingFocus.connections => '关系与阵营',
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
    WorldbuildingFocus.connections =>
      '只规划已有实体与本次提供候选实体之间的关系、顶层大阵营和下级派系。'
          'documents、entityTypes、entities 必须返回空数组。',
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

  Map<String, Object?> toJson() => {
    'title': title,
    'body': body,
    'reason': reason,
  };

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

  Map<String, Object?> toJson() => {
    'name': name,
    'description': description,
    'fields': fields.map((field) => field.toJson()).toList(growable: false),
  };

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
    this.details = const [],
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
  final List<SuggestedEntityDetail> details;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'name': name,
    'summary': summary,
    'reason': reason,
    'tags': tags,
    'identity': identity,
    'affiliation': affiliation,
    'goals': goals,
    'strengths': strengths,
    'conflicts': conflicts,
    'secrets': secrets,
    'details': details.map((detail) => detail.toJson()).toList(growable: false),
  };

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
      details: (json['details'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(SuggestedEntityDetail.fromJson)
          .toList(growable: false),
    );
  }
}

class SuggestedEntityDetail {
  const SuggestedEntityDetail({
    required this.key,
    required this.label,
    required this.body,
  });

  final String key;
  final String label;
  final String body;

  Map<String, Object?> toJson() => {'key': key, 'label': label, 'body': body};

  factory SuggestedEntityDetail.fromJson(Map<String, Object?> json) {
    return SuggestedEntityDetail(
      key: json['key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      body: json['body'] as String? ?? '',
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

  Map<String, Object?> toJson() => {
    'sourceName': sourceName,
    'targetName': targetName,
    'type': type,
    'description': description,
    'reason': reason,
  };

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

class SuggestedFactionDraft {
  const SuggestedFactionDraft({
    required this.key,
    required this.name,
    required this.summary,
    required this.parentKey,
    required this.memberNames,
  });

  final String key;
  final String name;
  final String summary;
  final String? parentKey;
  final List<String> memberNames;

  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'summary': summary,
    'parentKey': parentKey ?? '',
    'memberNames': memberNames,
  };

  factory SuggestedFactionDraft.fromJson(Map<String, Object?> json) {
    final rawParent = (json['parentKey'] as String? ?? '').trim();
    return SuggestedFactionDraft(
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      parentKey: rawParent.isEmpty ? null : rawParent,
      memberNames: (json['memberNames'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
    );
  }
}

class WorldbuildingGrounding {
  const WorldbuildingGrounding({
    required this.worldName,
    required this.creationBriefExcerpt,
    required this.focusDocumentTitle,
    required this.focusDocumentExcerpt,
    required this.retainedPremises,
  });

  static const empty = WorldbuildingGrounding(
    worldName: '',
    creationBriefExcerpt: '',
    focusDocumentTitle: '',
    focusDocumentExcerpt: '',
    retainedPremises: [],
  );

  final String worldName;
  final String creationBriefExcerpt;
  final String focusDocumentTitle;
  final String focusDocumentExcerpt;
  final List<String> retainedPremises;

  Map<String, Object?> toJson() => {
    'worldName': worldName,
    'creationBriefExcerpt': creationBriefExcerpt,
    'focusDocumentTitle': focusDocumentTitle,
    'focusDocumentExcerpt': focusDocumentExcerpt,
    'retainedPremises': retainedPremises,
  };

  factory WorldbuildingGrounding.fromJson(Map<String, Object?> json) {
    return WorldbuildingGrounding(
      worldName: json['worldName'] as String? ?? '',
      creationBriefExcerpt: json['creationBriefExcerpt'] as String? ?? '',
      focusDocumentTitle: json['focusDocumentTitle'] as String? ?? '',
      focusDocumentExcerpt: json['focusDocumentExcerpt'] as String? ?? '',
      retainedPremises: (json['retainedPremises'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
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
    this.factions = const [],
    this.grounding = WorldbuildingGrounding.empty,
  });

  final String summary;
  final List<String> questions;
  final List<SuggestedCanonDocument> documents;
  final List<SuggestedEntityType> entityTypes;
  final List<SuggestedWorldEntity> entities;
  final List<String> conflicts;
  final List<SuggestedRelation> relations;
  final List<SuggestedFactionDraft> factions;
  final WorldbuildingGrounding grounding;

  Map<String, Object?> toJson() => {
    'summary': summary,
    'questions': questions,
    'documents': documents
        .map((document) => document.toJson())
        .toList(growable: false),
    'entityTypes': entityTypes
        .map((entityType) => entityType.toJson())
        .toList(growable: false),
    'entities': entities
        .map((entity) => entity.toJson())
        .toList(growable: false),
    'conflicts': conflicts,
    'relations': relations
        .map((relation) => relation.toJson())
        .toList(growable: false),
    'factions': factions
        .map((faction) => faction.toJson())
        .toList(growable: false),
    'grounding': grounding.toJson(),
  };

  factory WorldbuildingProposal.fromJson(Map<String, Object?> json) {
    final rawGrounding = json['grounding'];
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
      factions: (json['factions'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(SuggestedFactionDraft.fromJson)
          .toList(growable: false),
      grounding: rawGrounding is Map<Object?, Object?>
          ? WorldbuildingGrounding.fromJson(
              rawGrounding.map((key, value) => MapEntry(key.toString(), value)),
            )
          : WorldbuildingGrounding.empty,
    );
  }
}

class WorldbuildingApplySummary {
  const WorldbuildingApplySummary({
    required this.documentCount,
    required this.entityTypeCount,
    required this.entityCount,
    required this.relationCount,
    this.factionCount = 0,
    this.membershipCount = 0,
  });

  final int documentCount;
  final int entityTypeCount;
  final int entityCount;
  final int relationCount;
  final int factionCount;
  final int membershipCount;
}

class WorldbuildingAssistant {
  WorldbuildingAssistant({
    required this.database,
    required this.credentials,
    this.adapterBuilder,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final ModelAdapterBuilder? adapterBuilder;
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
      'factions',
      'conflicts',
      'grounding',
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
            'details',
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
            'details': {
              'type': 'array',
              'items': {
                'type': 'object',
                'required': ['key', 'label', 'body'],
                'properties': {
                  'key': {'type': 'string'},
                  'label': {'type': 'string'},
                  'body': {'type': 'string'},
                },
              },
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
      'factions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['key', 'name', 'summary', 'parentKey', 'memberNames'],
          'properties': {
            'key': {'type': 'string'},
            'name': {'type': 'string'},
            'summary': {'type': 'string'},
            'parentKey': {'type': 'string'},
            'memberNames': {
              'type': 'array',
              'items': {'type': 'string'},
            },
          },
        },
      },
      'conflicts': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'grounding': {
        'type': 'object',
        'required': [
          'worldName',
          'creationBriefExcerpt',
          'focusDocumentTitle',
          'focusDocumentExcerpt',
          'retainedPremises',
        ],
        'properties': {
          'worldName': {'type': 'string'},
          'creationBriefExcerpt': {'type': 'string'},
          'focusDocumentTitle': {'type': 'string'},
          'focusDocumentExcerpt': {'type': 'string'},
          'retainedPremises': {
            'type': 'array',
            'items': {'type': 'string'},
          },
        },
      },
    },
  };

  Future<WorldbuildingProposal> generate({
    required String projectId,
    required String providerProfileId,
    required String brief,
    WorldbuildingFocus focus = WorldbuildingFocus.mixed,
    bool includeRelations = true,
    bool includeFactions = true,
    String? contextDocumentId,
    AgentTurnCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('找不到当前世界');
    final profile = await database.findProviderProfile(providerProfileId);
    if (profile == null) throw StateError('找不到模型配置');
    if (profile.defaultModel.trim().isEmpty) {
      throw StateError('请先为模型配置填写默认模型');
    }
    final runtime = adapterBuilder == null
        ? await resolveProviderRuntime(
            profile: profile,
            credentials: credentials,
          )
        : await resolveProviderRuntime(
            profile: profile,
            credentials: credentials,
            adapterBuilder: adapterBuilder!,
          );
    final documents = await database.loadCanonDocuments(projectId);
    final focusDocument = contextDocumentId == null
        ? null
        : documents
              .where((document) => document.id == contextDocumentId)
              .firstOrNull;
    final currentCanon = documents
        .where(
          (document) =>
              document.status == CanonStatus.canon.name &&
              document.id != focusDocument?.id,
        )
        .map((document) => '# ${document.title}\n${document.body}')
        .join('\n\n');
    final entityRecords = await database.loadEntities(projectId);
    final entityTypes = (await database.loadEntityTypes(
      projectId,
    )).map(entityTypeFromRecord).toList(growable: false);
    final currentEntities = entityRecords
        .map(
          (entity) =>
              '- ${entity.name}${entity.summary.isEmpty ? '' : '：${entity.summary}'}',
        )
        .join('\n');
    final availableEntitySchemas = entityTypes
        .map(
          (type) =>
              '${type.name}：'
              '${type.fields.map((field) => '${field.key}=${field.label}').join('；')}',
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
    final factionInstruction = includeFactions
        ? '用户要求规划阵营与派系。'
              '当 focus 为综合规划、政权与势力或关系与阵营时，factions 同时规划顶层大阵营'
              '和下级派系；顶层 parentKey 返回空字符串，下级派系用 parentKey 引用本次唯一 key。'
              'memberNames 只能精确引用已有实体、本次 entities，或补充构想明确列出的候选实体名称。'
              '其他 focus 的 factions 返回空数组。'
        : '用户本阶段不要求规划阵营；factions 必须返回空数组。';
    final projectSettings = decodeJsonMap(project.settingsJson);
    final preferences = WorldPreferences.fromSettings(projectSettings);
    final immersive =
        preferences.narrativeDensity == NarrativeDensity.immersive;
    final responseLanguageInstruction =
        projectSettings['contentLanguage'] == 'en'
        ? 'Use English for every user-facing field in the response. '
              'Preserve proper nouns and quoted grounding excerpts exactly.'
        : '所有面向用户的输出字段都使用简体中文；专有名词和 grounding 原文摘录保持原样。';
    final normalizedBrief = brief.trim();
    final creationBrief = project.description.trim();
    final focusDocumentContext = focusDocument == null
        ? '（未指定当前重点文档）'
        : '标题：${focusDocument.title}\n'
              '状态：${focusDocument.status}\n'
              '正文：\n${focusDocument.body}';
    final profileInstruction = immersive
        ? projectSettings['contentLanguage'] == 'en'
              ? 'This world uses immersive dossiers. A primary playable entity should total '
                    'roughly 3,500–5,500 English words across summary, identity, lists, and details; '
                    'a secondary entity should total 1,200–2,000 words. Background documents should '
                    'be 1,300–2,600 words each. Use details to fill every relevant built-in schema key.'
              : '当前世界使用沉浸资料。主要参演实体的 summary、identity、各列表与 details 合计'
                    '必须达到 5000–8000 个中文字符；次要实体达到 1800–3000 字。'
                    '其中总览写 800–1200 字，每个核心 details 分区写 400–800 字。'
                    '世界背景每篇写 2000–4000 字；若本次专门生成背景，应以多篇文档组成'
                    ' 8000–15000 字的完整设定。details 必须按下方内置模板的 key 逐项填写，'
                    '不得只写几句标签式概括。大阵营写 2000–3500 字，下级派系写 1000–2000 字。'
        : projectSettings['contentLanguage'] == 'en'
        ? 'Keep dossiers compact but concrete. Use details for every field needed to run a turn.'
        : '当前世界使用简洁资料。仍需逐项填写与推演直接相关的模板字段，避免只写一句空泛简介。';
    final request = ModelRequest(
      requestId: _uuid.v4(),
      model: profile.defaultModel,
      systemPrompt:
          '你是一个严谨的世界观共同创作者。不得替用户决定最终设定。'
          '识别缺失信息和已有矛盾，输出可以逐项审核的草案。'
          '不要假设固定题材，不要把建议写成已经发生的正式事实。'
          '政权和角色必须彼此有可用于叙事或推演的差异，避免空泛套话。'
          '政权和角色会使用应用内置实体类型，不要在 entityTypes 中重复建议“政权”或“角色”。'
          '世界名称、创建简介、当前重点文档和正式设定是必须遵守的基础锚点。'
          '除非用户在本次补充构想中明确提出修改，否则不得更换时代、题材、地理形态、'
          '科技水平、超自然规则或核心历史前提；不得另起一个无关世界。'
          '补充构想为空时，直接依据基础锚点补充合理细节。'
          '补充构想与基础锚点冲突时，把冲突列入 conflicts 和 questions，不要静默覆盖。'
          'grounding.worldName 必须原样返回世界名称；creationBriefExcerpt 必须从创建简介中'
          '原文摘录一段（简介为空时返回空字符串）；focusDocumentTitle 必须原样返回当前重点'
          '文档标题（未指定时返回空字符串）；focusDocumentExcerpt 必须从当前重点文档正文'
          '原文摘录一段（未指定或正文为空时返回空字符串）；retainedPremises 列出本次确实'
          '沿用的前提。'
          '$factionInstruction'
          '$profileInstruction'
          '${focus.promptInstruction}'
          '$relationInstruction\n'
          '$responseLanguageInstruction',
      messages: [
        ModelMessage(
          role: ModelRole.user,
          content:
              '世界基础锚点（必须遵守）：\n'
              '世界名称：${project.name}\n'
              '创建简介：${creationBrief.isEmpty ? '（未填写）' : creationBrief}\n\n'
              '本次补充构想（可选，只能在基础锚点上补充）：\n'
              '${normalizedBrief.isEmpty ? '（用户未补充，请直接根据基础锚点扩写）' : normalizedBrief}\n\n'
              '当前重点文档：\n$focusDocumentContext\n\n'
              '其他当前正式设定：\n'
              '${currentCanon.isEmpty ? '（目前为空）' : currentCanon}\n\n'
              '当前已有实体：\n'
              '${currentEntities.isEmpty ? '（目前为空）' : currentEntities}\n\n'
              '可用内置实体模板（details.key 必须从这些 key 中选择）：\n'
              '${availableEntitySchemas.isEmpty ? '（暂无）' : availableEntitySchemas}\n\n'
              '当前已有关系：\n'
              '${currentRelations.isEmpty ? '（目前为空）' : currentRelations}',
        ),
      ],
      responseSchema: responseSchema,
      temperature: 0.55,
      maxOutputTokens: immersive ? 14000 : 5200,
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
                  '上一次输出不符合 JSON 结构、基础锚点或本世界的资料字数要求。'
                  '务必只输出一个有效 JSON 对象，并把不足的正文扩写到指定长度。',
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
        final proposal = WorldbuildingProposal.fromJson(result.value);
        _validateGrounding(
          proposal: proposal,
          project: project,
          focusDocument: focusDocument,
        );
        _validateNarrativeDepth(
          proposal: proposal,
          preferences: preferences,
          focus: focus,
          english: projectSettings['contentLanguage'] == 'en',
        );
        return proposal;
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

  Future<WorldbuildingProposal> generateCompleteWorld({
    required String projectId,
    required String providerProfileId,
    required String brief,
    String? contextDocumentId,
    AgentTurnCancellation? cancellation,
    Future<void> Function(
      WorldbuildingProposal proposal,
      int completed,
      int total,
      String label,
    )?
    onStage,
  }) async {
    const total = 4;
    final background = await generate(
      projectId: projectId,
      providerProfileId: providerProfileId,
      brief: brief,
      focus: WorldbuildingFocus.background,
      includeRelations: false,
      includeFactions: false,
      contextDocumentId: contextDocumentId,
      cancellation: cancellation,
    );
    await onStage?.call(background, 1, total, '世界背景');

    final backgroundContext =
        '$brief\n\n以下内容是同一轮尚未写入世界的背景草案，请据此继续，不要另起世界：\n'
        '${background.summary}\n'
        '${background.documents.map((item) => '《${item.title}》：${_excerpt(item.body, 800)}').join('\n')}';
    final governments = await generate(
      projectId: projectId,
      providerProfileId: providerProfileId,
      brief: backgroundContext,
      focus: WorldbuildingFocus.governments,
      includeRelations: true,
      includeFactions: false,
      contextDocumentId: contextDocumentId,
      cancellation: cancellation,
    );
    await onStage?.call(
      _mergeProposals([background, governments]),
      2,
      total,
      '政权与势力',
    );

    final governmentContext =
        '$backgroundContext\n\n以下政权也是同一轮候选资料，角色必须与它们处于同一个世界：\n'
        '${governments.entities.map((item) => '${item.name}：${_excerpt(item.summary, 900)}').join('\n')}';
    final characters = await generate(
      projectId: projectId,
      providerProfileId: providerProfileId,
      brief: governmentContext,
      focus: WorldbuildingFocus.characters,
      includeRelations: true,
      includeFactions: false,
      contextDocumentId: contextDocumentId,
      cancellation: cancellation,
    );
    await onStage?.call(
      _mergeProposals([background, governments, characters]),
      3,
      total,
      '角色与人物',
    );

    final allCandidates = [...governments.entities, ...characters.entities];
    final connectionContext =
        '$brief\n\n以下实体是同一轮已经生成、尚未写入世界的候选实体。'
        '只能使用这些精确名称规划跨实体关系、顶层阵营和下级派系，不要创造新实体：\n'
        '${allCandidates.map((item) => '- ${item.name}（${item.kind.label}）：${_excerpt(item.summary, 360)}').join('\n')}';
    final connections = await generate(
      projectId: projectId,
      providerProfileId: providerProfileId,
      brief: connectionContext,
      focus: WorldbuildingFocus.connections,
      includeRelations: true,
      includeFactions: true,
      contextDocumentId: contextDocumentId,
      cancellation: cancellation,
    );
    final complete = _mergeProposals([
      background,
      governments,
      characters,
      connections,
    ]);
    await onStage?.call(complete, 4, total, '关系与阵营');
    return complete;
  }

  WorldbuildingProposal _mergeProposals(List<WorldbuildingProposal> proposals) {
    return WorldbuildingProposal(
      summary: proposals
          .map((proposal) => proposal.summary.trim())
          .where((value) => value.isNotEmpty)
          .join('\n\n'),
      questions: _uniqueStrings(
        proposals.expand((proposal) => proposal.questions),
      ),
      documents: _uniqueBy(
        proposals.expand((proposal) => proposal.documents),
        (item) => item.title,
      ),
      entityTypes: _uniqueBy(
        proposals.expand((proposal) => proposal.entityTypes),
        (item) => item.name,
      ),
      entities: _uniqueBy(
        proposals.expand((proposal) => proposal.entities),
        (item) => item.name,
      ),
      relations: _uniqueBy(
        proposals.expand((proposal) => proposal.relations),
        (item) => '${item.sourceName}|${item.targetName}|${item.type}',
      ),
      factions: _uniqueBy(
        proposals.expand((proposal) => proposal.factions),
        (item) => item.name,
      ),
      conflicts: _uniqueStrings(
        proposals.expand((proposal) => proposal.conflicts),
      ),
      grounding: proposals.first.grounding,
    );
  }

  List<T> _uniqueBy<T>(Iterable<T> values, String Function(T value) keyOf) {
    final seen = <String>{};
    return [
      for (final value in values)
        if (seen.add(keyOf(value).trim().toLowerCase())) value,
    ];
  }

  List<String> _uniqueStrings(Iterable<String> values) {
    final seen = <String>{};
    return [
      for (final value in values)
        if (value.trim().isNotEmpty && seen.add(value.trim().toLowerCase()))
          value,
    ];
  }

  String _excerpt(String value, int length) {
    final runes = value.runes.toList(growable: false);
    if (runes.length <= length) return value;
    return '${String.fromCharCodes(runes.take(length))}…';
  }

  void _validateNarrativeDepth({
    required WorldbuildingProposal proposal,
    required WorldPreferences preferences,
    required WorldbuildingFocus focus,
    required bool english,
  }) {
    if (preferences.narrativeDensity != NarrativeDensity.immersive) return;
    int length(String value) => english
        ? RegExp(r"\b[\w'-]+\b").allMatches(value).length
        : value.runes
              .where((rune) => String.fromCharCode(rune).trim().isNotEmpty)
              .length;
    final isBackground =
        focus == WorldbuildingFocus.background ||
        focus == WorldbuildingFocus.mixed;
    if (isBackground) {
      final total = proposal.documents.fold<int>(
        0,
        (sum, item) => sum + length(item.body),
      );
      final minimumPerDocument = english ? 1100 : 2000;
      if (proposal.documents.isEmpty ||
          proposal.documents.any(
            (item) => length(item.body) < minimumPerDocument,
          )) {
        throw FormatException(
          english
              ? 'Each immersive background document must contain at least 1,100 words.'
              : '沉浸模式的每篇背景文档必须至少达到 2000 字。',
        );
      }
      final minimumTotal = english ? 4500 : 8000;
      if (focus == WorldbuildingFocus.background && total < minimumTotal) {
        throw FormatException(
          english
              ? 'The complete background set must contain at least 4,500 words.'
              : '沉浸模式的整套背景文档必须至少达到 8000 字。',
        );
      }
    }
    final isEntityStage =
        focus == WorldbuildingFocus.governments ||
        focus == WorldbuildingFocus.characters ||
        focus == WorldbuildingFocus.mixed;
    if (isEntityStage && proposal.entities.isNotEmpty) {
      int dossierLength(SuggestedWorldEntity item) => length(
        [
          item.summary,
          item.identity,
          item.affiliation,
          ...item.goals,
          ...item.strengths,
          ...item.conflicts,
          ...item.secrets,
          ...item.details.map((detail) => detail.body),
        ].join('\n'),
      );

      final lengths = proposal.entities.map(dossierLength).toList();
      final secondaryMinimum = english ? 1000 : 1800;
      final primaryMinimum = english ? 3000 : 5000;
      if (lengths.any((value) => value < secondaryMinimum) ||
          lengths.every((value) => value < primaryMinimum)) {
        throw FormatException(
          english
              ? 'Immersive dossiers need at least 1,000 words each and one primary dossier of at least 3,000 words.'
              : '沉浸模式的实体资料每个至少 1800 字，并且至少一个主要实体达到 5000 字。',
        );
      }
    }
    if (proposal.factions.isNotEmpty) {
      for (final faction in proposal.factions) {
        final minimum = faction.parentKey == null
            ? (english ? 1300 : 2000)
            : (english ? 650 : 1000);
        if (length(faction.summary) < minimum) {
          throw FormatException(
            english
                ? 'Immersive faction dossiers are shorter than required.'
                : '沉浸模式的阵营或下级派系资料短于规定字数。',
          );
        }
      }
    }
  }

  void _validateGrounding({
    required WorldbuildingProposal proposal,
    required ProjectRecord project,
    required CanonDocumentRecord? focusDocument,
  }) {
    final grounding = proposal.grounding;
    if (grounding.worldName.trim() != project.name.trim()) {
      throw const FormatException('模型没有正确沿用世界名称');
    }
    final creationBrief = project.description.trim();
    final excerpt = grounding.creationBriefExcerpt.trim();
    if (creationBrief.isEmpty) {
      if (excerpt.isNotEmpty) {
        throw const FormatException('模型引用了并不存在的创建简介');
      }
    } else if (excerpt.isEmpty || !creationBrief.contains(excerpt)) {
      throw const FormatException('模型没有引用创建简介中的原始锚点');
    }
    if (creationBrief.length >= 8 && excerpt.length < 8) {
      throw const FormatException('模型引用的创建简介锚点过短');
    }
    final expectedFocusTitle = focusDocument?.title.trim() ?? '';
    if (grounding.focusDocumentTitle.trim() != expectedFocusTitle) {
      throw const FormatException('模型没有正确识别当前重点文档');
    }
    final focusBody = focusDocument?.body.trim() ?? '';
    final focusExcerpt = grounding.focusDocumentExcerpt.trim();
    if (focusBody.isEmpty) {
      if (focusExcerpt.isNotEmpty) {
        throw const FormatException('模型引用了并不存在的重点文档正文');
      }
    } else if (focusExcerpt.isEmpty || !focusBody.contains(focusExcerpt)) {
      throw const FormatException('模型没有引用当前重点文档中的原始锚点');
    }
    if (focusBody.length >= 8 && focusExcerpt.length < 8) {
      throw const FormatException('模型引用的重点文档锚点过短');
    }
    if (grounding.retainedPremises
        .where((premise) => premise.trim().isNotEmpty)
        .isEmpty) {
      throw const FormatException('模型没有说明本次沿用了哪些基础前提');
    }
  }

  Future<WorldbuildingApplySummary> applyAsDraft({
    required String projectId,
    required WorldbuildingProposal proposal,
    required Set<int> selectedDocuments,
    required Set<int> selectedEntityTypes,
    Set<int> selectedEntities = const {},
    Set<int> selectedRelations = const {},
    Set<int> selectedFactions = const {},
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
    if (selectedFactions.any(
      (index) => index < 0 || index >= proposal.factions.length,
    )) {
      throw RangeError('至少一个阵营选择超出草案范围');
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
    final factionSummary = selectedFactions.isEmpty
        ? null
        : await FactionAssistant(
            database: database,
            credentials: credentials,
            adapterBuilder: adapterBuilder,
            uuid: _uuid,
          ).apply(
            projectId: projectId,
            proposal: FactionProposal(
              summary: proposal.summary,
              factions: [
                for (final faction in proposal.factions)
                  FactionSuggestion(
                    key: faction.key,
                    name: faction.name,
                    summary: faction.summary,
                    parentKey: faction.parentKey,
                    memberNames: faction.memberNames,
                  ),
              ],
            ),
            selectedIndexes: selectedFactions,
          );
    return WorldbuildingApplySummary(
      documentCount: selectedDocuments.length,
      entityTypeCount: selectedEntityTypes.length,
      entityCount: selectedEntities.length,
      relationCount: selectedRelations.length,
      factionCount: factionSummary?.factionCount ?? 0,
      membershipCount: factionSummary?.membershipCount ?? 0,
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

  static Map<String, Object?> _valuesFor(SuggestedWorldEntity entity) {
    final values = <String, Object?>{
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
    const reserved = {
      'system',
      'role',
      'territory',
      'affiliation',
      'goals',
      'strengths',
      'conflicts',
      'secrets',
    };
    for (final detail in entity.details) {
      final key = detail.key.trim();
      final body = detail.body.trim();
      if (key.isNotEmpty && body.isNotEmpty && !reserved.contains(key)) {
        values[key] = body;
      }
    }
    return values;
  }
}
