import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../domain/models.dart';
import '../simulation/model_request_coordinator.dart';
import '../state/providers.dart';
import '../worldbuilding/worldbuilding_assistant.dart';
import 'motion.dart';

class WorldbuildingAssistantDialog extends ConsumerStatefulWidget {
  const WorldbuildingAssistantDialog({
    super.key,
    required this.projectId,
    this.initialFocus = WorldbuildingFocus.mixed,
    this.initialBrief = '',
    this.contextDocumentId,
    this.completeWorldBuild = false,
  });

  final String projectId;
  final WorldbuildingFocus initialFocus;
  final String initialBrief;
  final String? contextDocumentId;
  final bool completeWorldBuild;

  @override
  ConsumerState<WorldbuildingAssistantDialog> createState() =>
      _WorldbuildingAssistantDialogState();
}

class _WorldbuildingAssistantDialogState
    extends ConsumerState<WorldbuildingAssistantDialog> {
  static const _draftSurface = 'worldbuilding_assistant';

  late final TextEditingController _brief;
  late final AppDatabase _database;
  String? _profileId;
  late WorldbuildingFocus _focus;
  WorldbuildingProposal? _proposal;
  Set<int> _selectedDocuments = {};
  Set<int> _selectedTypes = {};
  Set<int> _selectedEntities = {};
  Set<int> _selectedRelations = {};
  Set<int> _selectedFactions = {};
  bool _includeRelations = true;
  bool _running = false;
  bool _applying = false;
  ModelOperationHandle? _operation;
  String? _error;
  Timer? _draftTimer;
  bool _restoredDraft = false;
  bool _restoringDraft = true;
  bool _draftFinalized = false;
  String? _stageLabel;

  @override
  void initState() {
    super.initState();
    _database = ref.read(databaseProvider);
    _focus = widget.initialFocus;
    _brief = TextEditingController(text: widget.initialBrief);
    _brief.addListener(_scheduleDraftSave);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreDraft());
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    if (!_restoringDraft && !_draftFinalized) {
      unawaited(_persistDraft());
    }
    _brief.removeListener(_scheduleDraftSave);
    _brief.dispose();
    super.dispose();
  }

  String get _draftContext =>
      widget.contextDocumentId ?? widget.initialFocus.name;

  void _scheduleDraftSave() {
    if (_restoringDraft) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 450), () {
      unawaited(_persistDraft());
    });
  }

  Map<String, Object?> _draftPayload({WorldbuildingProposal? proposal}) {
    final activeProposal = proposal ?? _proposal;
    return {
      'brief': _brief.text,
      'profileId': _profileId,
      'focus': _focus.name,
      'includeRelations': _includeRelations,
      if (activeProposal != null) 'proposal': activeProposal.toJson(),
      'selectedDocuments': _selectedDocuments.toList(growable: false),
      'selectedTypes': _selectedTypes.toList(growable: false),
      'selectedEntities': _selectedEntities.toList(growable: false),
      'selectedRelations': _selectedRelations.toList(growable: false),
      'selectedFactions': _selectedFactions.toList(growable: false),
    };
  }

  Future<void> _persistDraft({
    WorldbuildingProposal? proposal,
    String status = 'editing',
  }) {
    return _database.saveWorkspaceDraft(
      projectId: widget.projectId,
      surface: _draftSurface,
      contextKey: _draftContext,
      payload: _draftPayload(proposal: proposal),
      status: status,
    );
  }

  Future<void> _restoreDraft() async {
    final draft = await _database.loadWorkspaceDraft(
      projectId: widget.projectId,
      surface: _draftSurface,
      contextKey: _draftContext,
    );
    if (!mounted) return;
    if (draft == null) {
      setState(() => _restoringDraft = false);
      return;
    }
    final payload = decodeJsonMap(draft.payloadJson);
    final rawProposal = payload['proposal'];
    final restoredProposal = rawProposal is Map<Object?, Object?>
        ? WorldbuildingProposal.fromJson(
            rawProposal.map((key, value) => MapEntry(key.toString(), value)),
          )
        : null;
    Set<int> indexes(String key) => (payload[key] as List<Object?>? ?? const [])
        .whereType<num>()
        .map((value) => value.toInt())
        .toSet();
    setState(() {
      _brief.text = payload['brief'] as String? ?? _brief.text;
      _profileId = payload['profileId'] as String?;
      _focus = WorldbuildingFocus.values.firstWhere(
        (value) => value.name == payload['focus'],
        orElse: () => widget.initialFocus,
      );
      _includeRelations = payload['includeRelations'] as bool? ?? true;
      _proposal = restoredProposal;
      _selectedDocuments = indexes('selectedDocuments');
      _selectedTypes = indexes('selectedTypes');
      _selectedEntities = indexes('selectedEntities');
      _selectedRelations = indexes('selectedRelations');
      _selectedFactions = indexes('selectedFactions');
      _restoredDraft = true;
      _restoringDraft = false;
    });
  }

  Future<void> _discardDraft() async {
    _draftTimer?.cancel();
    _draftFinalized = true;
    await _database.deleteWorkspaceDraft(
      projectId: widget.projectId,
      surface: _draftSurface,
      contextKey: _draftContext,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(providerProfilesProvider);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: profiles.when(
            data: (items) => SoftSwap(
              child: KeyedSubtree(
                key: ValueKey(_proposal == null ? 'brief' : 'proposal'),
                child: _buildContent(context, items),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                Center(child: AppText(error.toString())),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<ProviderProfileRecord> profiles,
  ) {
    final proposal = _proposal;
    if (proposal != null) return _buildProposal(context, proposal);
    final selectedProfile = profiles.any((item) => item.id == _profileId)
        ? _profileId
        : profiles.firstOrNull?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                'AI 设定草稿',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: appText(context, '关闭'),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const AppText('生成结果先进入草稿，确认后才会写入正式设定。'),
        if (_restoredDraft) ...[
          const SizedBox(height: 10),
          _DraftRecoveredBanner(onDiscard: _discardDraft),
        ],
        const SizedBox(height: 20),
        if (profiles.isEmpty)
          const Expanded(
            child: Center(child: AppText('请先在“控制”页添加模型服务并填写默认模型。')),
          )
        else ...[
          if (widget.completeWorldBuild) ...[
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.account_tree_outlined),
              title: AppText('分四阶段生成完整资料'),
              subtitle: AppText('依次生成世界背景、政权、角色、关系与阵营；每一部分完成后都会保存在本次草稿中。'),
            ),
            const SizedBox(height: 8),
          ] else ...[
            DropdownButtonFormField<WorldbuildingFocus>(
              initialValue: _focus,
              decoration: InputDecoration(
                labelText: appText(context, '本次让 AI 帮你写什么'),
              ),
              items: WorldbuildingFocus.values
                  .map(
                    (focus) => DropdownMenuItem(
                      value: focus,
                      child: AppText(focus.label),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _focus = value);
                  _scheduleDraftSave();
                }
              },
            ),
            const SizedBox(height: 14),
          ],
          DropdownButtonFormField<String>(
            initialValue: selectedProfile,
            decoration: InputDecoration(labelText: appText(context, '使用模型配置')),
            items: profiles
                .map(
                  (profile) => DropdownMenuItem(
                    value: profile.id,
                    child: AppText(
                      '${profile.name} · '
                      '${profile.defaultModel.isEmpty ? '未选择模型' : profile.defaultModel}',
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              setState(() => _profileId = value);
              _scheduleDraftSave();
            },
          ),
          const SizedBox(height: 14),
          if (!widget.completeWorldBuild)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _includeRelations,
              title: const AppText('同时规划实体与关系图'),
              subtitle: const AppText(
                'AI 会提出可选的政权、角色和关系；审核时可逐项取消，也可以关闭后完全手动创建。',
              ),
              onChanged: _running
                  ? null
                  : (value) {
                      setState(() => _includeRelations = value);
                      _scheduleDraftSave();
                    },
            ),
          const SizedBox(height: 6),
          Expanded(
            child: TextField(
              controller: _brief,
              expands: true,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                labelText: appText(context, '补充构想（可选）'),
                alignLabelWithHint: true,
                hintText: appText(
                  context,
                  '可以继续补充新的细节或要求。留空时，AI 会直接根据世界名称、'
                  '创建简介和当前文档扩写。',
                ),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            AppText(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_running && _stageLabel != null) ...[
            const SizedBox(height: 12),
            AppText(_stageLabel!),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: _running
                    ? () => _operation?.cancel()
                    : () => Navigator.pop(context),
                child: AppText(_running ? '取消生成' : '保存并关闭'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _running ? null : () => _generate(selectedProfile!),
                icon: _running
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: AppText(_running ? '正在生成…' : '生成草稿'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildProposal(BuildContext context, WorldbuildingProposal proposal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                '审核 AI 草案',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: appText(context, '关闭'),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AppText(proposal.summary),
        if (_restoredDraft) ...[
          const SizedBox(height: 10),
          _DraftRecoveredBanner(onDiscard: _discardDraft),
        ],
        if (proposal.grounding.retainedPremises.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  '本次沿用的基础',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                for (final premise in proposal.grounding.retainedPremises)
                  if (premise.trim().isNotEmpty) AppText('• ${premise.trim()}'),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              if (proposal.questions.isNotEmpty) ...[
                const _SectionTitle('需要你决定的问题'),
                for (final question in proposal.questions)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.help_outline),
                    title: AppText(question),
                  ),
                const SizedBox(height: 12),
              ],
              if (proposal.conflicts.isNotEmpty) ...[
                const _SectionTitle('发现的潜在矛盾'),
                for (final conflict in proposal.conflicts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.warning_amber),
                    title: AppText(conflict),
                  ),
                const SizedBox(height: 12),
              ],
              const _SectionTitle('设定文档草案'),
              for (var index = 0; index < proposal.documents.length; index++)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _selectedDocuments.contains(index),
                  title: AppText(proposal.documents[index].title),
                  subtitle: AppText(proposal.documents[index].reason),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedDocuments.add(index);
                      } else {
                        _selectedDocuments.remove(index);
                      }
                    });
                    _scheduleDraftSave();
                  },
                ),
              const SizedBox(height: 12),
              const _SectionTitle('实体类型草案'),
              for (var index = 0; index < proposal.entityTypes.length; index++)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _selectedTypes.contains(index),
                  title: AppText(proposal.entityTypes[index].name),
                  subtitle: AppText(
                    '${proposal.entityTypes[index].description}\n'
                    '${proposal.entityTypes[index].fields.map((field) => field.label).join('、')}',
                  ),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedTypes.add(index);
                      } else {
                        _selectedTypes.remove(index);
                      }
                    });
                    _scheduleDraftSave();
                  },
                ),
              if (proposal.entities.isNotEmpty) ...[
                const SizedBox(height: 12),
                const _SectionTitle('政权与角色草案'),
                for (var index = 0; index < proposal.entities.length; index++)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _selectedEntities.contains(index),
                    title: AppText(
                      '${proposal.entities[index].kind.label} · '
                      '${proposal.entities[index].name}',
                    ),
                    subtitle: AppText(
                      '${proposal.entities[index].summary}\n'
                      '建议理由：${proposal.entities[index].reason}',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onChanged: _applying
                        ? null
                        : (checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedEntities.add(index);
                              } else {
                                _selectedEntities.remove(index);
                                _removeRelationsUsing(
                                  proposal.entities[index].name,
                                  proposal,
                                );
                              }
                            });
                            _scheduleDraftSave();
                          },
                  ),
              ],
              if (proposal.relations.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: _SectionTitle('关系草案（可选）')),
                    TextButton(
                      onPressed: _applying
                          ? null
                          : () {
                              setState(_selectedRelations.clear);
                              _scheduleDraftSave();
                            },
                      child: const AppText('全部不选'),
                    ),
                  ],
                ),
                AppText(
                  '只会加入你勾选的关系；不选择仍可稍后在实体页手动创建。',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                for (var index = 0; index < proposal.relations.length; index++)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _selectedRelations.contains(index),
                    secondary: const Icon(Icons.share_outlined),
                    title: AppText(
                      '${proposal.relations[index].sourceName} '
                      '—${proposal.relations[index].type}→ '
                      '${proposal.relations[index].targetName}',
                    ),
                    subtitle: AppText(
                      '${proposal.relations[index].description}\n'
                      '建议理由：${proposal.relations[index].reason}',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onChanged: _applying
                        ? null
                        : (checked) =>
                              _selectRelation(index, checked == true, proposal),
                  ),
              ],
              if (proposal.factions.isNotEmpty) ...[
                const SizedBox(height: 12),
                const _SectionTitle('阵营与下级派系草案'),
                for (var index = 0; index < proposal.factions.length; index++)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _selectedFactions.contains(index),
                    secondary: Icon(
                      proposal.factions[index].parentKey == null
                          ? Icons.groups_outlined
                          : Icons.call_split,
                    ),
                    title: AppText(
                      '${proposal.factions[index].parentKey == null ? '大阵营' : '下级派系'}'
                      ' · ${proposal.factions[index].name}',
                    ),
                    subtitle: AppText(
                      '${proposal.factions[index].summary}\n'
                      '建议成员：${proposal.factions[index].memberNames.isEmpty ? '暂无' : proposal.factions[index].memberNames.join('、')}',
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onChanged: _applying
                        ? null
                        : (checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedFactions.add(index);
                                var parentKey =
                                    proposal.factions[index].parentKey;
                                while (parentKey != null) {
                                  final parentIndex = proposal.factions
                                      .indexWhere(
                                        (item) => item.key == parentKey,
                                      );
                                  if (parentIndex < 0) break;
                                  _selectedFactions.add(parentIndex);
                                  parentKey =
                                      proposal.factions[parentIndex].parentKey;
                                }
                              } else {
                                final removedKey = proposal.factions[index].key;
                                _selectedFactions.removeWhere(
                                  (candidate) =>
                                      candidate == index ||
                                      proposal.factions[candidate].parentKey ==
                                          removedKey,
                                );
                              }
                            });
                            _scheduleDraftSave();
                          },
                  ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                AppText(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(
              onPressed: _applying
                  ? null
                  : () {
                      setState(() {
                        _proposal = null;
                        _error = null;
                        _restoredDraft = false;
                      });
                      _scheduleDraftSave();
                    },
              child: const AppText('返回修改'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed:
                  _applying ||
                      (_selectedDocuments.isEmpty &&
                          _selectedTypes.isEmpty &&
                          _selectedEntities.isEmpty &&
                          _selectedRelations.isEmpty &&
                          _selectedFactions.isEmpty)
                  ? null
                  : _apply,
              icon: _applying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.playlist_add_check),
              label: AppText(_applying ? '正在加入…' : '审核通过并加入世界'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _generate(String profileId) async {
    final brief = _brief.text.trim();
    final focus = widget.completeWorldBuild ? WorldbuildingFocus.mixed : _focus;
    final includeRelations = _includeRelations;
    final credentials = ref.read(credentialStoreProvider);
    _profileId = profileId;
    setState(() {
      _running = true;
      _error = null;
    });
    await _persistDraft(status: 'generating');
    final operation = ref
        .read(modelRequestCoordinatorProvider)
        .begin('AI 设定草稿');
    _operation = operation;
    try {
      final assistant = WorldbuildingAssistant(
        database: _database,
        credentials: credentials,
      );
      final proposal = widget.completeWorldBuild
          ? await assistant.generateCompleteWorld(
              projectId: widget.projectId,
              providerProfileId: profileId,
              brief: brief,
              contextDocumentId: widget.contextDocumentId,
              cancellation: operation.cancellation,
              onStage: (partial, completed, total, label) async {
                if (mounted) {
                  setState(() {
                    _stageLabel = '已完成 $completed/$total：$label';
                  });
                }
                await _persistDraft(proposal: partial, status: 'generating');
              },
            )
          : await assistant.generate(
              projectId: widget.projectId,
              providerProfileId: profileId,
              brief: brief,
              focus: focus,
              includeRelations: includeRelations,
              contextDocumentId: widget.contextDocumentId,
              cancellation: operation.cancellation,
            );
      final selectedDocuments = {
        for (var i = 0; i < proposal.documents.length; i++) i,
      };
      final selectedTypes = {
        for (var i = 0; i < proposal.entityTypes.length; i++) i,
      };
      final selectedEntities = {
        for (var i = 0; i < proposal.entities.length; i++) i,
      };
      final selectedRelations = {
        for (var i = 0; i < proposal.relations.length; i++) i,
      };
      final selectedFactions = {
        for (var i = 0; i < proposal.factions.length; i++) i,
      };
      await _database.saveWorkspaceDraft(
        projectId: widget.projectId,
        surface: _draftSurface,
        contextKey: _draftContext,
        payload: {
          'brief': brief,
          'profileId': profileId,
          'focus': focus.name,
          'includeRelations': includeRelations,
          'proposal': proposal.toJson(),
          'selectedDocuments': selectedDocuments.toList(growable: false),
          'selectedTypes': selectedTypes.toList(growable: false),
          'selectedEntities': selectedEntities.toList(growable: false),
          'selectedRelations': selectedRelations.toList(growable: false),
          'selectedFactions': selectedFactions.toList(growable: false),
        },
        status: 'ready',
      );
      if (!mounted) return;
      setState(() {
        _proposal = proposal;
        _selectedDocuments = selectedDocuments;
        _selectedTypes = selectedTypes;
        _selectedEntities = selectedEntities;
        _selectedRelations = selectedRelations;
        _selectedFactions = selectedFactions;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = _displayError(error));
        await _persistDraft();
      }
    } finally {
      operation.complete();
      if (identical(_operation, operation)) _operation = null;
      if (mounted) {
        setState(() {
          _running = false;
          _stageLabel = null;
        });
      }
    }
  }

  Future<void> _apply() async {
    setState(() {
      _applying = true;
      _error = null;
    });
    try {
      final summary =
          await WorldbuildingAssistant(
            database: _database,
            credentials: ref.read(credentialStoreProvider),
          ).applyAsDraft(
            projectId: widget.projectId,
            proposal: _proposal!,
            selectedDocuments: _selectedDocuments,
            selectedEntityTypes: _selectedTypes,
            selectedEntities: _selectedEntities,
            selectedRelations: _selectedRelations,
            selectedFactions: _selectedFactions,
          );
      _draftTimer?.cancel();
      _draftFinalized = true;
      await _database.deleteWorkspaceDraft(
        projectId: widget.projectId,
        surface: _draftSurface,
        contextKey: _draftContext,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              '已加入 ${summary.documentCount} 篇背景草稿、'
              '${summary.entityCount} 个实体和 '
              '${summary.relationCount} 条关系。'
              '${summary.factionCount > 0 ? '另加入 ${summary.factionCount} 个阵营 / 派系。' : ''}'
              '${summary.relationCount > 0 ? '可到“人物与政权 → 关系图”查看。' : ''}',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = _displayError(error));
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  void _selectRelation(
    int index,
    bool selected,
    WorldbuildingProposal proposal,
  ) {
    setState(() {
      if (!selected) {
        _selectedRelations.remove(index);
        return;
      }
      _selectedRelations.add(index);
      final relation = proposal.relations[index];
      for (
        var entityIndex = 0;
        entityIndex < proposal.entities.length;
        entityIndex++
      ) {
        final entityName = _normalizeName(proposal.entities[entityIndex].name);
        if (entityName == _normalizeName(relation.sourceName) ||
            entityName == _normalizeName(relation.targetName)) {
          _selectedEntities.add(entityIndex);
        }
      }
    });
    _scheduleDraftSave();
  }

  void _removeRelationsUsing(
    String entityName,
    WorldbuildingProposal proposal,
  ) {
    final normalized = _normalizeName(entityName);
    _selectedRelations.removeWhere((index) {
      final relation = proposal.relations[index];
      return _normalizeName(relation.sourceName) == normalized ||
          _normalizeName(relation.targetName) == normalized;
    });
  }

  String _normalizeName(String value) => value.trim().toLowerCase();
}

String _displayError(Object error) {
  if (error is FormatException) return error.message;
  return error.toString();
}

class _DraftRecoveredBanner extends StatelessWidget {
  const _DraftRecoveredBanner({required this.onDiscard});

  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.restore_rounded,
            size: 18,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          const Expanded(child: AppText('已恢复上次未完成的草稿。关闭窗口也会继续保留。')),
          TextButton(onPressed: onDiscard, child: const AppText('放弃草稿')),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: AppText(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
