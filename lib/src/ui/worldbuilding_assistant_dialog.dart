import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../simulation/model_request_coordinator.dart';
import '../state/providers.dart';
import '../worldbuilding/worldbuilding_assistant.dart';

class WorldbuildingAssistantDialog extends ConsumerStatefulWidget {
  const WorldbuildingAssistantDialog({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<WorldbuildingAssistantDialog> createState() =>
      _WorldbuildingAssistantDialogState();
}

class _WorldbuildingAssistantDialogState
    extends ConsumerState<WorldbuildingAssistantDialog> {
  final _brief = TextEditingController();
  String? _profileId;
  WorldbuildingProposal? _proposal;
  Set<int> _selectedDocuments = {};
  Set<int> _selectedTypes = {};
  bool _running = false;
  ModelOperationHandle? _operation;
  String? _error;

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
            data: (items) => _buildContent(context, items),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Center(child: Text(error.toString())),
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
              child: Text(
                'AI 世界观助手',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: '关闭',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text('AI 只生成待审核草案；不会直接修改正式世界。'),
        const SizedBox(height: 20),
        if (profiles.isEmpty)
          const Expanded(child: Center(child: Text('请先在“控制”页添加模型服务并填写默认模型。')))
        else ...[
          DropdownButtonFormField<String>(
            initialValue: selectedProfile,
            decoration: const InputDecoration(labelText: '使用模型配置'),
            items: profiles
                .map(
                  (profile) => DropdownMenuItem(
                    value: profile.id,
                    child: Text(
                      '${profile.name} · '
                      '${profile.defaultModel.isEmpty ? '未选择模型' : profile.defaultModel}',
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) => setState(() => _profileId = value),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: TextField(
              controller: _brief,
              expands: true,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                labelText: '告诉 AI 你正在构思什么',
                alignLabelWithHint: true,
                hintText:
                    '例如：这是一个没有昼夜交替的群岛世界。'
                    '我想先补全能源、政治势力和航海规则，但不要替我决定宗教。',
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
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
                child: Text(_running ? '取消生成' : '取消'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _running || _brief.text.trim().isEmpty
                    ? null
                    : () => _generate(selectedProfile!),
                icon: _running
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(_running ? '正在构思…' : '生成可审核草案'),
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
              child: Text(
                '审核 AI 草案',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: '关闭',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(proposal.summary),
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
                    title: Text(question),
                  ),
                const SizedBox(height: 12),
              ],
              if (proposal.conflicts.isNotEmpty) ...[
                const _SectionTitle('发现的潜在矛盾'),
                for (final conflict in proposal.conflicts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.warning_amber),
                    title: Text(conflict),
                  ),
                const SizedBox(height: 12),
              ],
              const _SectionTitle('设定文档草案'),
              for (var index = 0; index < proposal.documents.length; index++)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _selectedDocuments.contains(index),
                  title: Text(proposal.documents[index].title),
                  subtitle: Text(proposal.documents[index].reason),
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
                  title: Text(proposal.entityTypes[index].name),
                  subtitle: Text(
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _proposal = null),
              child: const Text('返回修改'),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _selectedDocuments.isEmpty && _selectedTypes.isEmpty
                  ? null
                  : _apply,
              child: const Text('作为草稿加入世界'),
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
        .begin('世界观共创助手');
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
    await WorldbuildingAssistant(
      database: ref.read(databaseProvider),
      credentials: ref.read(credentialStoreProvider),
    ).applyAsDraft(
      projectId: widget.projectId,
      proposal: _proposal!,
      selectedDocuments: _selectedDocuments,
      selectedEntityTypes: _selectedTypes,
    );
    if (mounted) Navigator.pop(context);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
