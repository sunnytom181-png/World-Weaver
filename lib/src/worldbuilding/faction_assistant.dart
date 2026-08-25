import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../factions/faction_schema.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import '../simulation/model_call_budget.dart';

String normalizedFactionName(String value) {
  return value.trim().toLowerCase().replaceAll(
    RegExp(r'[\s\p{P}\p{S}_]+', unicode: true),
    '',
  );
}

String factionNameCore(String value) {
  var normalized = normalizedFactionName(value);
  const genericTerms = [
    'democratic',
    '民主',
    '阵营',
    '派系',
    '集团',
    '联盟',
    '共同体',
    'coalition',
    'alliance',
    'faction',
    'bloc',
    'camp',
    'group',
  ];
  for (final term in genericTerms) {
    normalized = normalized.replaceAll(term, '');
  }
  return normalized;
}

bool factionNamesLikelyEquivalent(String left, String right) {
  final normalizedLeft = normalizedFactionName(left);
  final normalizedRight = normalizedFactionName(right);
  if (normalizedLeft.isEmpty || normalizedRight.isEmpty) return false;
  if (normalizedLeft == normalizedRight) return true;
  final leftCore = factionNameCore(left);
  final rightCore = factionNameCore(right);
  if (leftCore.isEmpty || rightCore.isEmpty) return false;
  if (leftCore == rightCore) return true;
  final shorter = leftCore.length <= rightCore.length ? leftCore : rightCore;
  final longer = leftCore.length <= rightCore.length ? rightCore : leftCore;
  return shorter.runes.length >= 2 && longer.contains(shorter);
}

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
    String? enrichFactionId,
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
    final typeRecords = await database.loadEntityTypes(projectId);
    final factionTypeIds = typeRecords
        .where((type) => type.name == factionTypeName)
        .map((type) => type.id)
        .toSet();
    final allEntities = (await database.loadEntities(
      projectId,
    )).map(entityFromRecord).toList(growable: false);
    final existingFactions = allEntities
        .where((entity) => factionTypeIds.contains(entity.typeId))
        .toList(growable: false);
    final entities = allEntities
        .where((entity) => !factionTypeIds.contains(entity.typeId))
        .toList(growable: false);
    String existingKey(WorldEntity faction) =>
        'existing_${faction.id.replaceAll('-', '_')}';
    final existingFactionContext = existingFactions
        .map((faction) {
          final parentId = factionParentIdFromValues(faction.values);
          final parent = existingFactions
              .where((candidate) => candidate.id == parentId)
              .firstOrNull;
          final members = entities
              .where(
                (entity) =>
                    factionIdsFromValues(entity.values).contains(faction.id),
              )
              .map((entity) => entity.name)
              .join('、');
          return '- key=${existingKey(faction)}；名称=${faction.name}；'
              '上级=${parent == null ? '无' : '${parent.name}（${existingKey(parent)}）'}；'
              '现有成员=${members.isEmpty ? '暂无' : members}；简介=${faction.summary}';
        })
        .join('\n');
    final enrichTarget = existingFactions
        .where((faction) => faction.id == enrichFactionId)
        .firstOrNull;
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
          '这是增量规划：不得把已有阵营改名后重新创建，不得返回同名副本。'
          '为实体安排归属时，先判断它是否适合当前已有阵营或派系；只要已有条目在理念、'
          '利益、组织关系或剧情定位上能够容纳它，就复用该条目并补充 memberNames。'
          '只有确实不存在合适归属时才能新建阵营；名称近似、上下位概念重叠或成员范围基本'
          '相同的条目视为已有阵营，不得另建。不得创建与政权或角色同名的阵营。'
          '需要给现有阵营补充成员或添加下级派系时，必须沿用所给 existing_ key 和精确名称；'
          '新阵营才创建新的 key。新派系若挂在现有阵营下，必须同时返回该现有阵营条目作为父节点。'
          '${enrichTarget == null ? '' : '本次只丰富现有阵营“${enrichTarget.name}”：沿用其 existing_ key 和精确名称，扩写 summary，可以补充合理成员；不要返回其他阵营。'}'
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
              '当前已有阵营树（必须复用，不得从头重建）：\n'
              '${existingFactionContext.isEmpty ? '（暂无，可以首次规划）' : existingFactionContext}\n\n'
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
    Set<String> enrichExistingNames = const {},
    bool allowCreate = true,
  }) async {
    _validate(proposal);
    final typeRecords = await database.loadEntityTypes(projectId);
    final factionType = typeRecords
        .where((type) => type.name == factionTypeName)
        .firstOrNull;
    final typeId = factionType?.id ?? _uuid.v4();
    final allRecords = await database.loadEntities(projectId);
    final existingFactionsByName = {
      for (final record in allRecords)
        if (record.typeId == factionType?.id)
          record.name.trim().toLowerCase(): record,
    };
    final membersByName = {
      for (final record in allRecords)
        if (record.typeId != factionType?.id)
          record.name.trim().toLowerCase(): entityFromRecord(record),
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
    final existingMatchByKey = {
      for (final faction in selected)
        faction.key.trim():
            existingFactionsByName[faction.name.trim().toLowerCase()] ??
            existingFactionsByName.values
                .where(
                  (record) =>
                      factionNamesLikelyEquivalent(record.name, faction.name),
                )
                .firstOrNull,
    };
    final applicable = selected
        .where(
          (faction) =>
              allowCreate || existingMatchByKey[faction.key.trim()] != null,
        )
        .toList(growable: false);
    for (final faction in applicable) {
      if (existingMatchByKey[faction.key.trim()] == null &&
          membersByName.containsKey(faction.name.trim().toLowerCase())) {
        throw FormatException('“${faction.name}”已经是政权或角色，不能再创建为阵营/派系');
      }
    }
    if (applicable.isEmpty) {
      return const FactionApplySummary(factionCount: 0, membershipCount: 0);
    }
    final selectedKeys = applicable
        .map((faction) => faction.key.trim())
        .toSet();
    final idsByKey = {
      for (final faction in applicable)
        faction.key.trim():
            existingMatchByKey[faction.key.trim()]?.id ?? _uuid.v4(),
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
      for (final faction in applicable) {
        final parentKey = faction.parentKey?.trim();
        final existing = existingMatchByKey[faction.key.trim()];
        final existingEntity = existing == null
            ? null
            : entityFromRecord(existing);
        final values = <String, Object?>{
          ...?existingEntity?.values,
          factionLevelKey: parentKey == null
              ? (existingEntity?.values[factionLevelKey] ?? 'camp')
              : 'faction',
          if (parentKey != null && selectedKeys.contains(parentKey))
            factionParentIdKey: idsByKey[parentKey],
        };
        await database.commitEntityChange(
          WorldEntity(
            id: idsByKey[faction.key.trim()]!,
            projectId: projectId,
            typeId: typeId,
            name: existingEntity?.name ?? faction.name.trim(),
            summary:
                existingEntity != null &&
                    !enrichExistingNames.contains(
                      faction.name.trim().toLowerCase(),
                    ) &&
                    !enrichExistingNames.contains(
                      existingEntity.name.trim().toLowerCase(),
                    )
                ? existingEntity.summary
                : faction.summary.trim(),
            values: values,
            tags: existingEntity?.tags ?? const {'阵营', 'AI草稿'},
            seat: const AgentSeat(mode: ControllerMode.inactive),
            playPolicy: const ActorPlayPolicy(
              participation: ActorParticipation.npc,
              confirmedByHost: true,
            ),
          ),
          eventType: existing == null ? 'faction.created' : 'faction.updated',
        );
      }
      for (final faction in applicable) {
        final factionId = idsByKey[faction.key.trim()]!;
        for (final memberName in faction.memberNames) {
          final memberKey = memberName.trim().toLowerCase();
          final member = membersByName[memberKey];
          if (member == null) continue;
          final factionIds = factionIdsFromValues(member.values).toSet()
            ..add(factionId);
          final updatedMember = member.copyWith(
            values: Map<String, Object?>.from(member.values)
              ..[factionMembershipIdsKey] = factionIds.toList(growable: false),
          );
          await database.commitEntityChange(
            updatedMember,
            eventType: 'faction.membership.updated',
          );
          membersByName[memberKey] = updatedMember;
          memberships++;
        }
      }
    });
    return FactionApplySummary(
      factionCount: idsByKey.values.toSet().length,
      membershipCount: memberships,
    );
  }
}
