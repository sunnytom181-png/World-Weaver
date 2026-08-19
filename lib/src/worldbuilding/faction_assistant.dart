import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../factions/faction_schema.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import '../simulation/model_call_budget.dart';

class FactionSuggestion {
  const FactionSuggestion({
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

  factory FactionSuggestion.fromJson(Map<String, Object?> json) {
    return FactionSuggestion(
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      parentKey: (json['parentKey'] as String?)?.trim().isEmpty == true
          ? null
          : json['parentKey'] as String?,
      memberNames: (json['memberNames'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
    );
  }
}

class FactionProposal {
  const FactionProposal({required this.summary, required this.factions});

  final String summary;
  final List<FactionSuggestion> factions;

  factory FactionProposal.fromJson(Map<String, Object?> json) {
    return FactionProposal(
      summary: json['summary'] as String? ?? '',
      factions: (json['factions'] as List<Object?>? ?? const [])
          .whereType<Map<String, Object?>>()
          .map(FactionSuggestion.fromJson)
          .toList(growable: false),
    );
  }
}

class FactionApplySummary {
  const FactionApplySummary({
    required this.factionCount,
    required this.membershipCount,
  });

  final int factionCount;
  final int membershipCount;
}

class FactionAssistant {
  FactionAssistant({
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
    'required': ['summary', 'factions'],
    'properties': {
      'summary': {'type': 'string'},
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
    },
  };

  Future<FactionProposal> generate({
    required String projectId,
    required String providerProfileId,
    String brief = '',
    AgentTurnCancellation? cancellation,
  }) async {
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('找不到当前世界');
    final profile = await database.findProviderProfile(providerProfileId);
    if (profile == null || profile.defaultModel.trim().isEmpty) {
      throw StateError('请先选择已经配置默认模型的服务');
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
    final settings = decodeJsonMap(project.settingsJson);
    final preferences = WorldPreferences.fromSettings(settings);
    final immersive =
        preferences.narrativeDensity == NarrativeDensity.immersive;
    final english = settings['contentLanguage'] == 'en';
    final entities = (await database.loadEntities(projectId))
        .map(entityFromRecord)
        .where((entity) => !entity.tags.contains('阵营'))
        .toList(growable: false);
    final documents = await database.loadCanonDocuments(projectId);
    final canon = documents
        .where((document) => document.status == CanonStatus.canon.name)
        .take(8)
        .map((document) => '# ${document.title}\n${document.body}')
        .join('\n\n');
    final densityInstruction = immersive
        ? english
              ? 'Write each major camp in 1,300–2,300 words and each child faction '
                    'in 700–1,300 words. Cover origins, ideology, organization, interests, '
                    'internal disputes, methods, resources, public image, secrets, and plot hooks.'
              : '大阵营 summary 必须写 2000–3500 个中文字符，下级派系写 1000–2000 字。'
                    '逐项交代起源、共同理念、组织结构、现实利益、内部争议、行动方式、'
                    '资源、公众形象、秘密与剧情钩子，不能只写口号。'
        : english
        ? 'Keep each entry concise but concrete and playable.'
        : '每个条目保持简洁，但要写清利益、组织方式、内部矛盾和可推演目标。';
    final requestId = _uuid.v4();
    final request = ModelRequest(
      requestId: requestId,
      model: profile.defaultModel,
      systemPrompt:
          '你负责为一个已经存在的文字推演世界起草阵营树。'
          '顶层条目的 parentKey 必须为空字符串；下级派系必须通过 parentKey 指向本次返回的 key。'
          'key 使用简短稳定的 ASCII 标识且不得重复。'
          'memberNames 只能精确引用提供的已有实体名称，不得虚构成员。'
          '不同阵营必须有真实的利益冲突或合作基础，不能只是换名字的同一种组织。'
          '$densityInstruction'
          '${english ? ' Use English for all user-facing text.' : ' 所有面向用户的文字使用简体中文。'}',
      messages: [
        ModelMessage(
          role: ModelRole.user,
          content:
              '世界：${project.name}\n'
              '创建简介：${project.description}\n\n'
              '正式设定：\n${canon.isEmpty ? '（暂无）' : canon}\n\n'
              '可分配的已有实体：\n'
              '${entities.map((entity) => '- ${entity.name}：${entity.summary}').join('\n')}\n\n'
              '补充要求：${brief.trim().isEmpty ? '（无）' : brief.trim()}',
        ),
      ],
      responseSchema: responseSchema,
      temperature: 0.55,
      maxOutputTokens: immersive ? 14000 : 5000,
    );
    cancellation?.register(requestId, () => runtime.adapter.cancel(requestId));
    try {
      final result = await runtime.adapter.generateStructured(request);
      cancellation?.throwIfCancelled();
      final proposal = FactionProposal.fromJson(result.value);
      _validate(proposal);
      return proposal;
    } finally {
      cancellation?.unregister(requestId);
    }
  }

  void _validate(FactionProposal proposal) {
    if (proposal.factions.isEmpty) {
      throw const FormatException('模型没有返回任何阵营');
    }
    final keys = <String>{};
    for (final faction in proposal.factions) {
      if (faction.key.trim().isEmpty ||
          faction.name.trim().isEmpty ||
          !keys.add(faction.key.trim())) {
        throw const FormatException('阵营 key 或名称为空，或存在重复 key');
      }
    }
    for (final faction in proposal.factions) {
      final parentKey = faction.parentKey?.trim();
      if (parentKey != null &&
          (parentKey == faction.key.trim() || !keys.contains(parentKey))) {
        throw FormatException('“${faction.name}”引用了无效的上级阵营');
      }
    }
    final byKey = {
      for (final faction in proposal.factions) faction.key.trim(): faction,
    };
    for (final faction in proposal.factions) {
      final visited = <String>{faction.key.trim()};
      var parentKey = faction.parentKey?.trim();
      while (parentKey != null) {
        if (!visited.add(parentKey)) {
          throw FormatException('“${faction.name}”所在的阵营层级形成了循环');
        }
        parentKey = byKey[parentKey]?.parentKey?.trim();
      }
    }
  }

  Future<FactionApplySummary> apply({
    required String projectId,
    required FactionProposal proposal,
    required Set<int> selectedIndexes,
  }) async {
    _validate(proposal);
    final typeRecords = await database.loadEntityTypes(projectId);
    final factionType = typeRecords
        .where((type) => type.name == factionTypeName)
        .firstOrNull;
    final typeId = factionType?.id ?? _uuid.v4();
    final allRecords = await database.loadEntities(projectId);
    final existingByName = {
      for (final record in allRecords) record.name.trim().toLowerCase(): record,
    };
    final selectedKeySet = selectedIndexes
        .where((index) => index >= 0 && index < proposal.factions.length)
        .map((index) => proposal.factions[index].key.trim())
        .toSet();
    final byKey = {
      for (final faction in proposal.factions) faction.key.trim(): faction,
    };
    for (final selectedKey in selectedKeySet.toList(growable: false)) {
      var parentKey = byKey[selectedKey]?.parentKey?.trim();
      while (parentKey != null && selectedKeySet.add(parentKey)) {
        parentKey = byKey[parentKey]?.parentKey?.trim();
      }
    }
    final selected = proposal.factions
        .where((faction) => selectedKeySet.contains(faction.key.trim()))
        .toList(growable: false);
    final selectedKeys = selected.map((faction) => faction.key.trim()).toSet();
    final idsByKey = {
      for (final faction in selected) faction.key.trim(): _uuid.v4(),
    };
    var memberships = 0;
    await database.transaction(() async {
      if (factionType == null) {
        await database.commitEntityType(
          EntityTypeDefinition(
            id: typeId,
            projectId: projectId,
            name: factionTypeName,
            icon: 'account_tree',
            description: factionTypeDescription,
            fields: const [],
          ),
        );
      }
      for (final faction in selected) {
        final parentKey = faction.parentKey?.trim();
        final values = <String, Object?>{
          factionLevelKey: parentKey == null ? 'camp' : 'faction',
          if (parentKey != null && selectedKeys.contains(parentKey))
            factionParentIdKey: idsByKey[parentKey],
        };
        await database.commitEntityChange(
          WorldEntity(
            id: idsByKey[faction.key.trim()]!,
            projectId: projectId,
            typeId: typeId,
            name: faction.name.trim(),
            summary: faction.summary.trim(),
            values: values,
            tags: const {'阵营', 'AI草稿'},
            seat: const AgentSeat(mode: ControllerMode.inactive),
            playPolicy: const ActorPlayPolicy(
              participation: ActorParticipation.npc,
              confirmedByHost: true,
            ),
          ),
          eventType: 'faction.created',
        );
      }
      for (final faction in selected) {
        final factionId = idsByKey[faction.key.trim()]!;
        for (final memberName in faction.memberNames) {
          final record = existingByName[memberName.trim().toLowerCase()];
          if (record == null) continue;
          final member = entityFromRecord(record);
          final factionIds = factionIdsFromValues(member.values).toSet()
            ..add(factionId);
          await database.commitEntityChange(
            member.copyWith(
              values: Map<String, Object?>.from(
                member.values,
              )..[factionMembershipIdsKey] = factionIds.toList(growable: false),
            ),
            eventType: 'faction.membership.updated',
          );
          memberships++;
        }
      }
    });
    return FactionApplySummary(
      factionCount: selected.length,
      membershipCount: memberships,
    );
  }
}
