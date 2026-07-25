import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import '../state/providers.dart';

class RuleStudioDialog extends ConsumerWidget {
  const RuleStudioDialog({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(rulesProvider(projectId));
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '规则工作室',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const Text('固定数值由规则处理；开放问题再交给 AI 或人类裁定。'),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _createRule(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('新建规则'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: rules.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return const Card(
                        child: Center(child: Text('还没有规则。实体状态不会被 AI 直接修改。')),
                      );
                    }
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final record = items[index];
                        final rule = RuleDefinition.fromJson(
                          decodeJsonMap(record.definitionJson),
                        );
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(
                                rule.resolver == RuleResolver.human
                                    ? Icons.gavel_outlined
                                    : Icons.functions,
                              ),
                            ),
                            title: Text(rule.name),
                            subtitle: Text(
                              '${_triggerLabel(rule.trigger)} · '
                              '${_resolverLabel(rule.resolver)} · '
                              '${rule.conditions.length} 条条件 / '
                              '${rule.effects.length} 个效果',
                            ),
                            trailing: Chip(
                              label: Text(rule.enabled ? '启用' : '停用'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: Text(error.toString())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createRule(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final description = TextEditingController();
    final conditionPath = TextEditingController(text: 'treasury');
    final conditionValue = TextEditingController(text: '0');
    final effectPath = TextEditingController(text: 'treasury');
    final effectValue = TextEditingController(text: '1');
    var trigger = RuleTrigger.actionSubmitted;
    var resolver = RuleResolver.deterministic;
    var operator = RuleOperator.greaterThanOrEqual;
    var effectOperator = RuleEffectOperator.increment;
    var enabled = true;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('新建可视化规则'),
          content: SizedBox(
            width: 700,
            height: 590,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: '规则名称'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: description,
                    decoration: const InputDecoration(labelText: '说明'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<RuleTrigger>(
                          initialValue: trigger,
                          decoration: const InputDecoration(labelText: '触发时机'),
                          items: RuleTrigger.values
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(_triggerLabel(value)),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => trigger = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<RuleResolver>(
                          initialValue: resolver,
                          decoration: const InputDecoration(labelText: '裁定方式'),
                          items: RuleResolver.values
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(_resolverLabel(value)),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => resolver = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '条件',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: conditionPath,
                          decoration: const InputDecoration(labelText: '字段路径'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<RuleOperator>(
                          initialValue: operator,
                          decoration: const InputDecoration(labelText: '比较'),
                          items: RuleOperator.values
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(_operatorLabel(value)),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => operator = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: conditionValue,
                          decoration: const InputDecoration(labelText: '值'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '成功后的效果',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<RuleEffectOperator>(
                          initialValue: effectOperator,
                          decoration: const InputDecoration(labelText: '操作'),
                          items: RuleEffectOperator.values
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(_effectLabel(value)),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => effectOperator = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: effectPath,
                          decoration: const InputDecoration(
                            labelText: '字段路径/事件类型',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: effectValue,
                          decoration: const InputDecoration(labelText: '值'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: enabled,
                    title: const Text('创建后立即启用'),
                    onChanged: (value) {
                      setDialogState(() => enabled = value);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('创建规则'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    await ref
        .read(databaseProvider)
        .commitRule(
          RuleDefinition(
            id: const Uuid().v4(),
            projectId: projectId,
            name: name.text.trim(),
            description: description.text.trim(),
            trigger: trigger,
            resolver: resolver,
            conditions: [
              RuleCondition(
                fieldPath: conditionPath.text.trim(),
                operator: operator,
                expected: _parseScalar(conditionValue.text),
              ),
            ],
            effects: [
              RuleEffect(
                operator: effectOperator,
                fieldPath: effectPath.text.trim(),
                value: _parseScalar(effectValue.text),
              ),
            ],
            enabled: enabled,
          ),
        );
  }
}

Object? _parseScalar(String value) {
  final normalized = value.trim();
  if (normalized == 'true') return true;
  if (normalized == 'false') return false;
  return num.tryParse(normalized) ?? normalized;
}

String _triggerLabel(RuleTrigger trigger) => switch (trigger) {
  RuleTrigger.turnStart => '回合开始',
  RuleTrigger.actionSubmitted => '提交行动',
  RuleTrigger.eventCommitted => '事件提交',
  RuleTrigger.turnEnd => '回合结束',
  RuleTrigger.sceneClosed => '场景关闭',
};

String _resolverLabel(RuleResolver resolver) => switch (resolver) {
  RuleResolver.deterministic => '固定规则',
  RuleResolver.formula => '公式',
  RuleResolver.weightedRandom => '加权随机',
  RuleResolver.aiSuggested => 'AI 建议',
  RuleResolver.human => '人类裁定',
};

String _operatorLabel(RuleOperator operator) => switch (operator) {
  RuleOperator.equals => '等于',
  RuleOperator.notEquals => '不等于',
  RuleOperator.greaterThan => '大于',
  RuleOperator.greaterThanOrEqual => '大于等于',
  RuleOperator.lessThan => '小于',
  RuleOperator.lessThanOrEqual => '小于等于',
  RuleOperator.contains => '包含',
  RuleOperator.exists => '存在',
};

String _effectLabel(RuleEffectOperator operator) => switch (operator) {
  RuleEffectOperator.set => '设置',
  RuleEffectOperator.increment => '增加',
  RuleEffectOperator.decrement => '减少',
  RuleEffectOperator.addTag => '添加标签',
  RuleEffectOperator.removeTag => '移除标签',
  RuleEffectOperator.createEvent => '创建事件',
};
