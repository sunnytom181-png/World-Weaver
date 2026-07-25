import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import '../simulation/model_call_budget.dart';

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

class WorldbuildingProposal {
  const WorldbuildingProposal({
    required this.summary,
    required this.questions,
    required this.documents,
    required this.entityTypes,
    required this.conflicts,
  });

  final String summary;
  final List<String> questions;
  final List<SuggestedCanonDocument> documents;
  final List<SuggestedEntityType> entityTypes;
  final List<String> conflicts;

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
      conflicts: (json['conflicts'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
    );
  }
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
    final request = ModelRequest(
      requestId: _uuid.v4(),
      model: profile.defaultModel,
      systemPrompt:
          '你是一个严谨的世界观共同创作者。不得替用户决定最终设定。'
          '识别缺失信息和已有矛盾，输出可以逐项审核的草案。'
          '不要假设固定题材，不要把建议写成已经发生的正式事实。',
      messages: [
        ModelMessage(
          role: ModelRole.user,
          content:
              '用户的新构想：\n$brief\n\n'
              '当前正式设定：\n'
              '${currentCanon.isEmpty ? '（目前为空）' : currentCanon}',
        ),
      ],
      responseSchema: responseSchema,
      temperature: 0.75,
      maxOutputTokens: 3200,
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

  Future<void> applyAsDraft({
    required String projectId,
    required WorldbuildingProposal proposal,
    required Set<int> selectedDocuments,
    required Set<int> selectedEntityTypes,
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
        await database.commitEntityType(
          EntityTypeDefinition(
            id: _uuid.v4(),
            projectId: projectId,
            name: type.name,
            icon: 'auto_awesome',
            description: type.description,
            fields: type.fields,
          ),
        );
      }
    });
  }
}
