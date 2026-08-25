import 'dart:async';

import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import 'model_call_budget.dart';

class AdjudicationActionDraft {
  const AdjudicationActionDraft({
    required this.actionId,
    required this.approved,
    required this.verdict,
    required this.publicNarrative,
  });

  final String actionId;
  final bool approved;
  final String verdict;
  final String publicNarrative;
}

class AdjudicationDraft {
  const AdjudicationDraft({required this.summary, required this.actions});

  final String summary;
  final List<AdjudicationActionDraft> actions;
}

class AdjudicationNarrator {
  AdjudicationNarrator({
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
    'required': ['summary', 'actions'],
    'properties': {
      'summary': {'type': 'string'},
      'actions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['actionId', 'decision', 'verdict', 'publicNarrative'],
          'properties': {
            'actionId': {'type': 'string'},
            'decision': {
              'type': 'string',
              'enum': ['approve', 'reject'],
            },
            'verdict': {'type': 'string'},
            'publicNarrative': {'type': 'string'},
          },
        },
      },
    },
  };

  Future<AdjudicationDraft> generate({
    required String projectId,
    required String providerProfileId,
    required List<ActionProposal> actions,
    Map<String, bool> currentDecisions = const {},
    Set<String> conflictActionIds = const {},
    Map<String, String> validationIssues = const {},
    String guidance = '',
    AgentTurnCancellation? cancellation,
    void Function(int completed, int total, String? actionId)? onProgress,
    FutureOr<void> Function(
      AdjudicationDraft partial,
      int completed,
      int total,
    )?
    onPartialDraft,
  }) async {
    if (actions.isEmpty) throw StateError('没有可以裁定的行动');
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
    final entityRecords = await database.loadEntities(projectId);
    final entityNames = {
      for (final entity in entityRecords) entity.id: entity.name,
    };
    final documents = await database.loadCanonDocuments(projectId);
    final canon = documents
        .where((document) => document.status == CanonStatus.canon.name)
        .take(6)
        .map(
          (document) => '# ${document.title}\n${_bounded(document.body, 2400)}',
        )
        .join('\n\n');
    final projectSettings = decodeJsonMap(project.settingsJson);
    final preferences = WorldPreferences.fromSettings(projectSettings);
    final immersive =
        preferences.narrativeDensity == NarrativeDensity.immersive;
    final english = projectSettings['contentLanguage'] == 'en';
    final languageInstruction = english
        ? 'Use English for summary, verdict, and publicNarrative.'
        : 'summary、verdict 和 publicNarrative 全部使用简体中文。';
    final densityInstruction = immersive
        ? english
              ? 'Target 950–1050 substantive English words for each verdict so '
                    'the final result remains within the accepted 850–1200-word range. '
                    'Write developed paragraphs covering the ruling, causal chain, '
                    'implementation, reactions, costs, uncertainty, immediate consequences, '
                    'and future hooks. Do not return an outline.'
              : '当前世界使用沉浸模式。每项 verdict 以 1400–1650 个中文字符为首轮写作目标，'
                    '最终允许范围为 1200–1800 个中文字符。请写成七段连续判词：'
                    '裁定结论约 120–160 字；设定与资源依据约 180–220 字；'
                    '因果链约 220–260 字；实际执行过程约 280–340 字；'
                    '相关方反应约 180–240 字；资源、政治代价与不确定性约 220–280 字；'
                    '立即后果和后续钩子约 180–240 字。'
                    '不要写成提纲，不要用几句概括充数，也不要重复原行动凑字数。'
                    '先完整写好 verdict，再封装进 JSON；JSON 转义时不得删节正文。'
                    'publicNarrative 可以略短，但要有具体场景、可观察变化和各方公开反应。'
        : projectSettings['contentLanguage'] == 'en'
        ? 'Keep each verdict concise, around 100–200 words.'
        : '当前世界使用简洁模式。每项 verdict 控制在 150–300 个中文字符，清楚交代结果、理由和代价。';
    final actionLines = actions
        .map(
          (action) => {
            'actionId': action.id,
            'actor': entityNames[action.actorId] ?? action.actorId,
            'actionType': action.actionType,
            'intent': action.intent,
            'arguments': action.arguments,
            'targets': action.targetIds
                .map((id) => entityNames[id] ?? id)
                .toList(growable: false),
            'requestedResources': action.requestedResources,
            'visibility': action.visibility.name,
            'currentDecision': (currentDecisions[action.id] ?? true)
                ? 'approve'
                : 'reject',
            'inConflict': conflictActionIds.contains(action.id),
            if (validationIssues[action.id] != null)
              'validationIssue': validationIssues[action.id],
          },
        )
        .toList(growable: false);
    final systemPrompt =
        '你是文字推演的主持人，只负责起草可编辑的裁定建议和判词。'
        '先判断行动在已有设定、资源、冲突与因果上是否成立，再说明成功、受阻或被驳回的原因。'
        '不能替用户自动提交，不能把秘密行动写进公开叙事，不能凭空加入足以改写世界的重大设定。'
        '同一回合的行动要互相影响：合作可以形成助力，竞争要体现反制和代价。'
        'verdict 写给创作者看，应包含结果、原因、代价或后续钩子；'
        'publicNarrative 只写世界中可以公开观察到的结果，私密或受限行动无法公开时返回空字符串。'
        '对每个输入 actionId 恰好返回一项，不得更换或遗漏 ID。'
        '$densityInstruction'
        '$languageInstruction';
    ModelRequest buildRequest({
      required List<ActionProposal> requestedActions,
      required String requestId,
    }) {
      final focusedInstruction = requestedActions.length == actions.length
          ? ''
          : '\n本次只裁定 actionId=${requestedActions.single.id}。'
                '你仍需阅读同回合全部行动来判断相互影响，但 actions 数组只能返回这一项。';
      return ModelRequest(
        requestId: requestId,
        model: profile.defaultModel,
        systemPrompt: systemPrompt,
        messages: [
          ModelMessage(
            role: ModelRole.user,
            content:
                '世界：${project.name}\n'
                '创建简介：${project.description}\n\n'
                '正式设定：\n${canon.isEmpty ? '（暂无）' : canon}\n\n'
                '本轮行动：\n$actionLines\n\n'
                '创作者补充要求：\n'
                '${guidance.trim().isEmpty ? '（无，请按现有设定公平裁定）' : guidance.trim()}'
                '$focusedInstruction',
          ),
        ],
        responseSchema: responseSchema,
        temperature: 0.45,
        maxOutputTokens: immersive ? 4200 : 3600,
      );
    }

    if (!immersive) {
      onProgress?.call(0, actions.length, null);
      final requestId = _uuid.v4();
      final request = buildRequest(
        requestedActions: actions,
        requestId: requestId,
      );
      cancellation?.register(
        requestId,
        () => runtime.adapter.cancel(requestId),
      );
      try {
        final result = await runtime.adapter.generateStructured(request);
        cancellation?.throwIfCancelled();
        final draft = _parse(result.value, actions);
        await onPartialDraft?.call(draft, actions.length, actions.length);
        onProgress?.call(actions.length, actions.length, null);
        return draft;
      } finally {
        cancellation?.unregister(requestId);
      }
    }

    final drafts = <AdjudicationActionDraft>[];
    final summaries = <String>[];
    var lengthWarningCount = 0;
    int verdictLength(String value) => english
        ? RegExp(r"\b[\w'-]+\b").allMatches(value).length
        : value.runes.length;
    final minimumVerdictLength = english ? 850 : 1200;
    final maximumVerdictLength = english ? 1200 : 1800;
    final verdictUnit = english ? 'English words' : '个中文字符';
    for (final action in actions) {
      onProgress?.call(drafts.length, actions.length, action.id);
      cancellation?.throwIfCancelled();
      final requestId = _uuid.v4();
      final request = buildRequest(
        requestedActions: [action],
        requestId: requestId,
      );
      cancellation?.register(
        requestId,
        () => runtime.adapter.cancel(requestId),
      );
      late final AdjudicationDraft acceptedDraft;
      try {
        final result = await runtime.adapter.generateStructured(request);
        cancellation?.throwIfCancelled();
        acceptedDraft = _parse(result.value, [action]);
      } finally {
        cancellation?.unregister(requestId);
      }
      final finalLength = verdictLength(acceptedDraft.actions.single.verdict);
      if (finalLength < minimumVerdictLength ||
          finalLength > maximumVerdictLength) {
        lengthWarningCount += 1;
      }
      drafts.addAll(acceptedDraft.actions);
      if (acceptedDraft.summary.isNotEmpty) {
        summaries.add(acceptedDraft.summary);
      }
      await onPartialDraft?.call(
        AdjudicationDraft(
          summary: summaries.join('\n'),
          actions: List.unmodifiable(drafts),
        ),
        drafts.length,
        actions.length,
      );
      onProgress?.call(drafts.length, actions.length, null);
    }
    if (lengthWarningCount > 0) {
      summaries.add(
        '$lengthWarningCount 项判词未达到沉浸模式 '
        '$minimumVerdictLength–$maximumVerdictLength $verdictUnit 目标，'
        '内容已保留，请在确认结算前审阅或补写。',
      );
    }
    return AdjudicationDraft(summary: summaries.join('\n'), actions: drafts);
  }

  AdjudicationDraft _parse(
    Map<String, Object?> json,
    List<ActionProposal> inputActions,
  ) {
    final expectedIds = inputActions.map((action) => action.id).toSet();
    final rawActions = json['actions'];
    if (rawActions is! List<Object?>) {
      throw const FormatException('模型没有返回行动裁定列表');
    }
    final drafts = <AdjudicationActionDraft>[];
    final seenIds = <String>{};
    for (final raw in rawActions.whereType<Map<Object?, Object?>>()) {
      final actionId = raw['actionId'] as String? ?? '';
      if (!expectedIds.contains(actionId) || !seenIds.add(actionId)) {
        throw const FormatException('模型返回了未知或重复的行动 ID');
      }
      final verdict = (raw['verdict'] as String? ?? '').trim();
      if (verdict.isEmpty) throw const FormatException('模型没有给出判词');
      drafts.add(
        AdjudicationActionDraft(
          actionId: actionId,
          approved: raw['decision'] != 'reject',
          verdict: verdict,
          publicNarrative: (raw['publicNarrative'] as String? ?? '').trim(),
        ),
      );
    }
    if (seenIds.length != expectedIds.length) {
      throw const FormatException('模型遗漏了部分行动裁定');
    }
    return AdjudicationDraft(
      summary: (json['summary'] as String? ?? '').trim(),
      actions: drafts,
    );
  }
}

String _bounded(String value, int maxLength) {
  if (value.length <= maxLength) return value;
  return '${value.substring(0, maxLength)}…';
}
