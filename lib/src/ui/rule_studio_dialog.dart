import 'dart:convert';

import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../simulation/rule_engine.dart';
import '../state/providers.dart';

class RuleStudioDialog extends ConsumerWidget {
  const RuleStudioDialog({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(rulesProvider(projectId));
    final entities =
        (ref.watch(entitiesProvider(projectId)).value ??
                const <WorldEntityRecord>[])
            .map(entityFromRecord)
            .toList(growable: false);
    final relations =
        (ref.watch(relationsProvider(projectId)).value ??
                const <RelationRecord>[])
            .map(relationFromRecord)
            .toList(growable: false);
    final entityNames = {for (final entity in entities) entity.id: entity.name};
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040, maxHeight: 780),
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
                        AppText(
                          '规则工作室',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const AppText('组合条件、公式与随机裁定都先预览，再进入正式推演。'),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        _openEditor(context, relations, entityNames),
                    icon: const Icon(Icons.add),
                    label: const AppText('新建规则'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: appText(context, '关闭'),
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
                        child: Center(child: AppText('还没有规则。创建后可先用实体状态进行模拟。')),
                      );
                    }
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final rule = RuleDefinition.fromJson(
                          decodeJsonMap(items[index].definitionJson),
                        );
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openEditor(
                              context,
                              relations,
                              entityNames,
                              initial: rule,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    child: Icon(_resolverIcon(rule.resolver)),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: AppText(
                                                rule.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Chip(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              label: AppText(
                                                rule.enabled ? '启用' : '停用',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        AppText(
                                          '${_triggerLabel(rule.trigger)} · '
                                          '${_resolverLabel(rule.resolver)} · '
                                          '${rule.conditionMode == RuleConditionMode.all ? '全部满足' : '任一满足'} · '
                                          '${rule.conditions.length} 条条件 / '
                                          '${rule.effects.length} 个效果',
                                        ),
                                        if (rule.description.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          AppText(
                                            rule.description,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton.filledTonal(
                                    tooltip: entities.isEmpty
                                        ? '请先创建实体'
                                        : '模拟规则',
                                    onPressed: entities.isEmpty
                                        ? null
                                        : () => _openSimulation(
                                            context,
                                            rule,
                                            entities,
                                            relations,
                                          ),
                                    icon: const Icon(Icons.science_outlined),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: AppText(error.toString())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    List<RelationEdge> relations,
    Map<String, String> entityNames, {
    RuleDefinition? initial,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => RuleEditorDialog(
        projectId: projectId,
        relations: relations,
        entityNames: entityNames,
        initialRule: initial,
      ),
    );
  }

  Future<void> _openSimulation(
    BuildContext context,
    RuleDefinition rule,
    List<WorldEntity> entities,
    List<RelationEdge> relations,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => RuleSimulationDialog(
        rule: rule,
        entities: entities,
        relations: relations,
      ),
    );
  }
}

class RuleEditorDialog extends ConsumerStatefulWidget {
  const RuleEditorDialog({
    super.key,
    required this.projectId,
    required this.relations,
    required this.entityNames,
    this.initialRule,
  });

  final String projectId;
  final List<RelationEdge> relations;
  final Map<String, String> entityNames;
  final RuleDefinition? initialRule;

  @override
  ConsumerState<RuleEditorDialog> createState() => _RuleEditorDialogState();
}

class _RuleEditorDialogState extends ConsumerState<RuleEditorDialog> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _formula;
  late RuleTrigger _trigger;
  late RuleResolver _resolver;
  late RuleConditionMode _conditionMode;
  late bool _enabled;
  late double _successWeight;
  late final List<_ConditionDraft> _conditions;
  late final List<_EffectDraft> _effects;
  bool _saving = false;

  bool get _editing => widget.initialRule != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRule;
    _name = TextEditingController(text: initial?.name ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _formula = TextEditingController(text: initial?.formula ?? '');
    _trigger = initial?.trigger ?? RuleTrigger.actionSubmitted;
    _resolver = initial?.resolver ?? RuleResolver.deterministic;
    _conditionMode = initial?.conditionMode ?? RuleConditionMode.all;
    _enabled = initial?.enabled ?? true;
    _successWeight = initial?.successWeight ?? 0.5;
    _conditions = [
      for (final condition
          in initial?.conditions ??
              const [
                RuleCondition(
                  fieldPath: 'values.influence',
                  operator: RuleOperator.greaterThanOrEqual,
                  expected: 0,
                ),
              ])
        _ConditionDraft.fromCondition(condition),
    ];
    _effects = [
      for (final effect
          in initial?.effects ??
              const [
                RuleEffect(
                  operator: RuleEffectOperator.increment,
                  fieldPath: 'influence',
                  value: 1,
                ),
              ])
        _EffectDraft.fromEffect(effect),
    ];
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _formula.dispose();
    for (final condition in _conditions) {
      condition.dispose();
    }
    for (final effect in _effects) {
      effect.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText(_editing ? '编辑规则' : '新建规则'),
      content: SizedBox(
        width: 860,
        height: 650,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                autofocus: !_editing,
                decoration: InputDecoration(
                  labelText: appText(context, '规则名称'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _description,
                decoration: InputDecoration(labelText: appText(context, '说明')),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<RuleTrigger>(
                      initialValue: _trigger,
                      decoration: InputDecoration(
                        labelText: appText(context, '触发时机'),
                      ),
                      items: RuleTrigger.values
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: AppText(_triggerLabel(value)),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _trigger = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<RuleResolver>(
                      initialValue: _resolver,
                      decoration: InputDecoration(
                        labelText: appText(context, '裁定方式'),
                      ),
                      items: RuleResolver.values
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: AppText(_resolverLabel(value)),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _resolver = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              if (_trigger != RuleTrigger.actionSubmitted) ...[
                const SizedBox(height: 8),
                const AppText(
                  '生命周期触发器会自动执行固定、公式或随机规则；'
                  '需要 AI 建议或人类裁定的规则请使用“提交行动”。',
                ),
              ],
              if (_resolver == RuleResolver.formula) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _formula,
                  decoration: InputDecoration(
                    labelText: appText(context, '裁定公式'),
                    hintText: 'treasury / 2 + stability >= 100',
                    helperText: appText(
                      context,
                      '支持 + - * / %、比较、&&、||、!、括号及 min/max/abs/clamp',
                    ),
                  ),
                ),
              ],
              if (_resolver == RuleResolver.weightedRandom) ...[
                const SizedBox(height: 10),
                AppText('成功概率 ${(_successWeight * 100).toStringAsFixed(0)}%'),
                Slider(
                  value: _successWeight,
                  divisions: 20,
                  label: '${(_successWeight * 100).toStringAsFixed(0)}%',
                  onChanged: (value) => setState(() => _successWeight = value),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  const AppText(
                    '条件',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 14),
                  SegmentedButton<RuleConditionMode>(
                    segments: const [
                      ButtonSegment(
                        value: RuleConditionMode.all,
                        label: AppText('全部满足'),
                      ),
                      ButtonSegment(
                        value: RuleConditionMode.any,
                        label: AppText('任一满足'),
                      ),
                    ],
                    selected: {_conditionMode},
                    onSelectionChanged: (value) {
                      setState(() => _conditionMode = value.single);
                    },
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _addCondition,
                    icon: const Icon(Icons.add),
                    label: const AppText('添加条件'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_conditions.isEmpty)
                const _EmptyRuleSection(message: '没有条件时始终匹配')
              else
                for (var index = 0; index < _conditions.length; index++) ...[
                  _conditionRow(index),
                  const SizedBox(height: 8),
                ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const AppText(
                    '成功后的效果',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _addEffect,
                    icon: const Icon(Icons.add),
                    label: const AppText('添加效果'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_effects.isEmpty)
                const _EmptyRuleSection(message: '没有效果时只进行裁定，不改变状态')
              else
                for (var index = 0; index < _effects.length; index++) ...[
                  _effectRow(index),
                  const SizedBox(height: 8),
                ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _enabled,
                title: const AppText('启用规则'),
                subtitle: const AppText('停用的规则不会参与正式推演'),
                onChanged: (value) => setState(() => _enabled = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (_editing)
          TextButton.icon(
            onPressed: _saving ? null : _delete,
            icon: const Icon(Icons.delete_outline),
            label: const AppText('删除'),
          ),
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const AppText('取消'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: AppText(_saving ? '保存中…' : '保存规则'),
        ),
      ],
    );
  }

  Widget _conditionRow(int index) {
    final draft = _conditions[index];
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            _relationTargetDropdown(
              relationId: draft.relationId,
              label: '读取对象',
              onChanged: (value) => setState(() => draft.relationId = value),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: draft.path,
                    decoration: InputDecoration(
                      labelText: appText(context, '字段路径'),
                      hintText: draft.relationId == null
                          ? 'treasury 或 tags.crisis'
                          : 'trust 或 influence',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<RuleOperator>(
                    initialValue: draft.operator,
                    decoration: InputDecoration(
                      labelText: appText(context, '比较'),
                    ),
                    items: RuleOperator.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: AppText(_operatorLabel(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => draft.operator = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: draft.expected,
                    enabled: draft.operator != RuleOperator.exists,
                    decoration: InputDecoration(
                      labelText: appText(context, '期望值'),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: appText(context, '移除条件'),
                  onPressed: () {
                    setState(() => _conditions.removeAt(index).dispose());
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _effectRow(int index) {
    final draft = _effects[index];
    final operators = draft.relationId == null
        ? RuleEffectOperator.values
        : const [
            RuleEffectOperator.set,
            RuleEffectOperator.increment,
            RuleEffectOperator.decrement,
          ];
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _relationTargetDropdown(
                    relationId: draft.relationId,
                    label: '作用对象',
                    onChanged: (value) {
                      setState(() {
                        draft.relationId = value;
                        if (value != null &&
                            !const {
                              RuleEffectOperator.set,
                              RuleEffectOperator.increment,
                              RuleEffectOperator.decrement,
                            }.contains(draft.operator)) {
                          draft.operator = RuleEffectOperator.set;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<RuleEffectOperator>(
                    initialValue: draft.operator,
                    decoration: InputDecoration(
                      labelText: appText(context, '操作'),
                    ),
                    items: operators
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: AppText(_effectLabel(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => draft.operator = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: draft.path,
                    decoration: InputDecoration(
                      labelText: draft.relationId == null
                          ? '字段路径 / 事件类型'
                          : '关系属性路径',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: appText(context, '移除效果'),
                  onPressed: () {
                    setState(() => _effects.removeAt(index).dispose());
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: AppText('固定值')),
                    ButtonSegment(value: true, label: AppText('公式')),
                  ],
                  selected: {draft.useFormula},
                  onSelectionChanged: (value) {
                    setState(() => draft.useFormula = value.single);
                  },
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: draft.value,
                    decoration: InputDecoration(
                      labelText: draft.useFormula ? '效果公式' : '值',
                      hintText: draft.useFormula
                          ? draft.relationId == null
                                ? 'treasury * 0.1'
                                : 'relation.trust + 5'
                          : '数字、true/false 或文本',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _relationTargetDropdown({
    required String? relationId,
    required String label,
    required ValueChanged<String?> onChanged,
  }) {
    const entityTarget = '__entity__';
    return DropdownButtonFormField<String>(
      initialValue: relationId ?? entityTarget,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: entityTarget, child: AppText('当前行动实体')),
        for (final relation in widget.relations)
          DropdownMenuItem(
            value: relation.id,
            child: AppText(
              '${relation.type} · '
              '${widget.entityNames[relation.sourceId] ?? relation.sourceId} → '
              '${widget.entityNames[relation.targetId] ?? relation.targetId}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (value) => onChanged(value == entityTarget ? null : value),
    );
  }

  void _addCondition() {
    setState(() {
      _conditions.add(
        _ConditionDraft(
          path: TextEditingController(),
          expected: TextEditingController(),
          operator: RuleOperator.equals,
        ),
      );
    });
  }

  void _addEffect() {
    setState(() {
      _effects.add(
        _EffectDraft(
          path: TextEditingController(),
          value: TextEditingController(),
          operator: RuleEffectOperator.set,
        ),
      );
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      _showMessage('请填写规则名称');
      return;
    }
    if (_resolver == RuleResolver.formula && _formula.text.trim().isEmpty) {
      _showMessage('公式裁定需要填写表达式');
      return;
    }
    if (_trigger != RuleTrigger.actionSubmitted &&
        {RuleResolver.aiSuggested, RuleResolver.human}.contains(_resolver)) {
      _showMessage('需要 AI 建议或人类裁定的规则只能使用“提交行动”触发器');
      return;
    }
    if (_conditions.any((draft) => draft.path.text.trim().isEmpty)) {
      _showMessage('条件字段路径不能为空');
      return;
    }
    if (_effects.any((draft) => draft.path.text.trim().isEmpty)) {
      _showMessage('效果字段路径或事件类型不能为空');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(databaseProvider)
          .commitRule(
            RuleDefinition(
              id: widget.initialRule?.id ?? const Uuid().v4(),
              projectId: widget.projectId,
              name: name,
              description: _description.text.trim(),
              trigger: _trigger,
              resolver: _resolver,
              conditions: _conditions
                  .map(
                    (draft) => RuleCondition(
                      fieldPath: draft.path.text.trim(),
                      operator: draft.operator,
                      relationId: draft.relationId,
                      expected: draft.operator == RuleOperator.exists
                          ? null
                          : _parseScalar(draft.expected.text),
                    ),
                  )
                  .toList(growable: false),
              effects: _effects
                  .map(
                    (draft) => RuleEffect(
                      operator: draft.operator,
                      fieldPath: draft.path.text.trim(),
                      value: draft.useFormula
                          ? null
                          : _parseScalar(draft.value.text),
                      formula: draft.useFormula
                          ? draft.value.text.trim()
                          : null,
                      relationId: draft.relationId,
                    ),
                  )
                  .toList(growable: false),
              enabled: _enabled,
              successWeight: _successWeight,
              conditionMode: _conditionMode,
              formula: _resolver == RuleResolver.formula
                  ? _formula.text.trim()
                  : null,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage('$error');
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('删除规则？'),
        content: AppText('“${widget.initialRule!.name}”将从当前分支删除，并留下可回放事件。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(databaseProvider)
          .deleteRule(
            projectId: widget.projectId,
            ruleId: widget.initialRule!.id,
          );
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage('$error');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: AppText(message)));
  }
}

class RuleSimulationDialog extends StatefulWidget {
  const RuleSimulationDialog({
    super.key,
    required this.rule,
    required this.entities,
    required this.relations,
  });

  final RuleDefinition rule;
  final List<WorldEntity> entities;
  final List<RelationEdge> relations;

  @override
  State<RuleSimulationDialog> createState() => _RuleSimulationDialogState();
}

class _RuleSimulationDialogState extends State<RuleSimulationDialog> {
  late String _entityId;
  late final TextEditingController _seed;
  RuleResolution? _resolution;
  RuleApplication? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _entityId = widget.entities.first.id;
    _seed = TextEditingController(text: '42');
    _simulate();
  }

  @override
  void dispose() {
    _seed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entity = widget.entities.firstWhere((item) => item.id == _entityId);
    return AlertDialog(
      title: AppText('模拟 · ${widget.rule.name}'),
      content: SizedBox(
        width: 760,
        height: 590,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _entityId,
                    decoration: InputDecoration(
                      labelText: appText(context, '测试实体'),
                    ),
                    items: widget.entities
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: AppText(item.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _entityId = value);
                      _simulate();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _seed,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: appText(context, '随机种子'),
                    ),
                    onChanged: (value) => _simulate(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: _error != null
                    ? Card(
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: AppText(_error!),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _ResultChip(
                                label: '条件',
                                value: _resolution?.conditionsMatched == true
                                    ? '匹配'
                                    : '不匹配',
                                positive:
                                    _resolution?.conditionsMatched == true,
                              ),
                              _ResultChip(
                                label: '裁定',
                                value: _resolution?.requiresAdjudication == true
                                    ? '等待人工'
                                    : _resolution?.succeeded == true
                                    ? '成功'
                                    : '失败',
                                positive: _resolution?.succeeded == true,
                              ),
                              if (_resolution?.probability != null)
                                Chip(
                                  label: AppText(
                                    '概率 ${(_resolution!.probability! * 100).toStringAsFixed(1)}%',
                                  ),
                                ),
                              if (_resolution?.roll != null)
                                Chip(
                                  label: AppText(
                                    '掷值 ${(_resolution!.roll! * 100).toStringAsFixed(1)}%',
                                  ),
                                ),
                              if (_resolution?.formulaResult != null)
                                Chip(
                                  label: AppText(
                                    '公式结果 ${_resolution!.formulaResult}',
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          AppText(_resolution?.explanation ?? ''),
                          const SizedBox(height: 16),
                          AppText(
                            '状态对比 · ${entity.name}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _JsonPanel(
                                  title: '执行前',
                                  value: {
                                    'values': entity.values,
                                    'tags': entity.tags.toList()..sort(),
                                    if (widget.relations.isNotEmpty)
                                      'relations': {
                                        for (final relation in widget.relations)
                                          relation.id: relation.values,
                                      },
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _JsonPanel(
                                  title: '执行后（仅预览）',
                                  value: {
                                    'values':
                                        _result?.entity.values ?? entity.values,
                                    'tags':
                                        (_result?.entity.tags ?? entity.tags)
                                            .toList()
                                          ..sort(),
                                    if ((_result?.relations ?? widget.relations)
                                        .isNotEmpty)
                                      'relations': {
                                        for (final relation
                                            in _result?.relations ??
                                                widget.relations)
                                          relation.id: relation.values,
                                      },
                                    if (_result
                                            ?.generatedEventPayloads
                                            .isNotEmpty ==
                                        true)
                                      'events': _result!.generatedEventPayloads,
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const AppText('模拟不会写入数据库，也不会生成正式事件。'),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('关闭'),
        ),
      ],
    );
  }

  void _simulate() {
    final seed = int.tryParse(_seed.text) ?? 0;
    final entity = widget.entities.firstWhere((item) => item.id == _entityId);
    try {
      const engine = RuleEngine();
      final resolution = engine.resolve(
        rule: widget.rule,
        actor: entity,
        randomSeed: seed,
        relations: widget.relations,
      );
      final result = engine.apply(
        resolution: resolution,
        entity: entity,
        relations: widget.relations,
      );
      if (!mounted) return;
      setState(() {
        _resolution = resolution;
        _result = result;
        _error = null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _resolution = null;
        _result = null;
        _error = '$error';
      });
    }
  }
}

class _ConditionDraft {
  _ConditionDraft({
    required this.path,
    required this.expected,
    required this.operator,
    this.relationId,
  });

  factory _ConditionDraft.fromCondition(RuleCondition condition) {
    return _ConditionDraft(
      path: TextEditingController(text: condition.fieldPath),
      expected: TextEditingController(text: '${condition.expected ?? ''}'),
      operator: condition.operator,
      relationId: condition.relationId,
    );
  }

  final TextEditingController path;
  final TextEditingController expected;
  RuleOperator operator;
  String? relationId;

  void dispose() {
    path.dispose();
    expected.dispose();
  }
}

class _EffectDraft {
  _EffectDraft({
    required this.path,
    required this.value,
    required this.operator,
    this.useFormula = false,
    this.relationId,
  });

  factory _EffectDraft.fromEffect(RuleEffect effect) {
    return _EffectDraft(
      path: TextEditingController(text: effect.fieldPath),
      value: TextEditingController(
        text: effect.formula ?? '${effect.value ?? ''}',
      ),
      operator: effect.operator,
      useFormula: effect.formula != null,
      relationId: effect.relationId,
    );
  }

  final TextEditingController path;
  final TextEditingController value;
  RuleEffectOperator operator;
  bool useFormula;
  String? relationId;

  void dispose() {
    path.dispose();
    value.dispose();
  }
}

class _EmptyRuleSection extends StatelessWidget {
  const _EmptyRuleSection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: AppText(message),
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({
    required this.label,
    required this.value,
    required this.positive,
  });

  final String label;
  final String value;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        positive ? Icons.check_circle_outline : Icons.cancel_outlined,
        size: 18,
      ),
      label: AppText('$label：$value'),
    );
  }
}

class _JsonPanel extends StatelessWidget {
  const _JsonPanel({required this.title, required this.value});

  final String title;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    const encoder = JsonEncoder.withIndent('  ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          SelectableText(
            encoder.convert(value),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}

Object? _parseScalar(String value) {
  final normalized = value.trim();
  if (normalized == 'true') return true;
  if (normalized == 'false') return false;
  if (normalized == 'null') return null;
  return num.tryParse(normalized) ?? normalized;
}

IconData _resolverIcon(RuleResolver resolver) => switch (resolver) {
  RuleResolver.deterministic => Icons.rule_outlined,
  RuleResolver.formula => Icons.functions,
  RuleResolver.weightedRandom => Icons.casino_outlined,
  RuleResolver.aiSuggested => Icons.auto_awesome_outlined,
  RuleResolver.human => Icons.gavel_outlined,
};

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
