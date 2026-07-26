import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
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
  });

  final String projectId;
  final WorldbuildingFocus initialFocus;
  final String initialBrief;
  final String? contextDocumentId;

  @override
  ConsumerState<WorldbuildingAssistantDialog> createState() =>
      _WorldbuildingAssistantDialogState();
}

class _WorldbuildingAssistantDialogState
    extends ConsumerState<WorldbuildingAssistantDialog> {
  late final TextEditingController _brief;
  String? _profileId;
  late WorldbuildingFocus _focus;
  WorldbuildingProposal? _proposal;
  Set<int> _selectedDocuments = {};
  Set<int> _selectedTypes = {};
  Set<int> _selectedEntities = {};
  Set<int> _selectedRelations = {};
  bool _includeRelations = true;
  bool _running = false;
  bool _applying = false;
  ModelOperationHandle? _operation;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus = widget.initialFocus;
    _brief = TextEditingController(text: widget.initialBrief);
  }

  @override
  void dispose() {
    _operation?.cancel();
    _brief.dispose();
    super.dispose();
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
        const SizedBox(height: 20),
        if (profiles.isEmpty)
          const Expanded(
            child: Center(child: AppText('请先在“控制”页添加模型服务并填写默认模型。')),
          )
        else ...[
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
              if (value != null) setState(() => _focus = value);
            },
          ),
          const SizedBox(height: 14),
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
            onChanged: (value) => setState(() => _profileId = value),
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _includeRelations,
            title: const AppText('同时规划实体与关系图'),
            subtitle: const AppText('AI 会提出可选的政权、角色和关系；审核时可逐项取消，也可以关闭后完全手动创建。'),
            onChanged: _running
                ? null
                : (value) => setState(() => _includeRelations = value),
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
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: _running
                    ? () => _operation?.cancel()
                    : () => Navigator.pop(context),
                child: AppText(_running ? '取消生成' : '取消'),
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
                          : () => setState(_selectedRelations.clear),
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
                  : () => setState(() {
                      _proposal = null;
                      _error = null;
                    }),
              child: const AppText('返回修改'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed:
                  _applying ||
                      (_selectedDocuments.isEmpty &&
                          _selectedTypes.isEmpty &&
                          _selectedEntities.isEmpty &&
                          _selectedRelations.isEmpty)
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
    setState(() {
      _running = true;
      _error = null;
    });
    final operation = ref
        .read(modelRequestCoordinatorProvider)
        .begin('AI 设定草稿');
    _operation = operation;
    try {
      final proposal =
          await WorldbuildingAssistant(
            database: ref.read(databaseProvider),
            credentials: ref.read(credentialStoreProvider),
          ).generate(
            projectId: widget.projectId,
            providerProfileId: profileId,
            brief: _brief.text.trim(),
            focus: _focus,
            includeRelations: _includeRelations,
            contextDocumentId: widget.contextDocumentId,
            cancellation: operation.cancellation,
          );
      if (!mounted) return;
      setState(() {
        _proposal = proposal;
        _selectedDocuments = {
          for (var i = 0; i < proposal.documents.length; i++) i,
        };
        _selectedTypes = {
          for (var i = 0; i < proposal.entityTypes.length; i++) i,
        };
        _selectedEntities = {
          for (var i = 0; i < proposal.entities.length; i++) i,
        };
        _selectedRelations = {
          for (var i = 0; i < proposal.relations.length; i++) i,
        };
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      operation.complete();
      if (identical(_operation, operation)) _operation = null;
      if (mounted) setState(() => _running = false);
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
            database: ref.read(databaseProvider),
            credentials: ref.read(credentialStoreProvider),
          ).applyAsDraft(
            projectId: widget.projectId,
            proposal: _proposal!,
            selectedDocuments: _selectedDocuments,
            selectedEntityTypes: _selectedTypes,
            selectedEntities: _selectedEntities,
            selectedRelations: _selectedRelations,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              '已加入 ${summary.documentCount} 篇背景草稿、'
              '${summary.entityCount} 个实体和 '
              '${summary.relationCount} 条关系。'
              '${summary.relationCount > 0 ? '可到“人物与政权 → 关系图”查看。' : ''}',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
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
