import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import '../state/providers.dart';

class RelationEditorDialog extends ConsumerStatefulWidget {
  const RelationEditorDialog({
    super.key,
    required this.projectId,
    required this.entities,
    this.initialRelation,
  });

  final String projectId;
  final List<WorldEntity> entities;
  final RelationEdge? initialRelation;

  @override
  ConsumerState<RelationEditorDialog> createState() =>
      _RelationEditorDialogState();
}

class _RelationEditorDialogState extends ConsumerState<RelationEditorDialog> {
  late String _sourceId;
  late String _targetId;
  late VisibilityLevel _visibility;
  late final TextEditingController _type;
  late final List<_RelationPropertyDraft> _properties;
  bool _saving = false;

  bool get _editing => widget.initialRelation != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRelation;
    _sourceId = initial?.sourceId ?? widget.entities.first.id;
    _targetId =
        initial?.targetId ??
        widget.entities.firstWhere((entity) => entity.id != _sourceId).id;
    _visibility = initial?.visibility ?? VisibilityLevel.public;
    _type = TextEditingController(text: initial?.type ?? '');
    _properties = [
      for (final entry
          in (initial?.values ?? const <String, Object?>{}).entries)
        _RelationPropertyDraft(
          keyController: TextEditingController(text: entry.key),
          valueController: TextEditingController(text: '${entry.value}'),
        ),
    ];
  }

  @override
  void dispose() {
    _type.dispose();
    for (final property in _properties) {
      property.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText(_editing ? '编辑关系' : '新建关系'),
      content: SizedBox(
        width: 680,
        height: 500,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _entityDropdown(source: true)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.arrow_forward),
                ),
                Expanded(child: _entityDropdown(source: false)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _type,
                    autofocus: !_editing,
                    decoration: InputDecoration(
                      labelText: appText(context, '关系类型'),
                      hintText: appText(context, '盟友、从属、敌对、亲属……'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<VisibilityLevel>(
                    initialValue: _visibility,
                    decoration: InputDecoration(
                      labelText: appText(context, '可见性'),
                    ),
                    items: VisibilityLevel.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: AppText(_visibilityLabel(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _visibility = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const AppText(
                  '关系属性',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _properties.add(
                        _RelationPropertyDraft(
                          keyController: TextEditingController(),
                          valueController: TextEditingController(),
                        ),
                      );
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const AppText('添加属性'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _properties.isEmpty
                  ? const Center(child: AppText('可选：添加信任度、距离、强度等属性'))
                  : ListView.separated(
                      itemCount: _properties.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final property = _properties[index];
                        return Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: property.keyController,
                                decoration: InputDecoration(
                                  labelText: appText(context, '属性键'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: property.valueController,
                                decoration: InputDecoration(
                                  labelText: appText(context, '值'),
                                  helperText: appText(
                                    context,
                                    '自动识别数字和 true/false',
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: appText(context, '移除属性'),
                              onPressed: () {
                                setState(() {
                                  _properties.removeAt(index).dispose();
                                });
                              },
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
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
          child: AppText(_saving ? '保存中…' : '保存关系'),
        ),
      ],
    );
  }

  Widget _entityDropdown({required bool source}) {
    final selected = source ? _sourceId : _targetId;
    return DropdownButtonFormField<String>(
      initialValue: selected,
      decoration: InputDecoration(labelText: source ? '来源实体' : '目标实体'),
      items: widget.entities
          .map(
            (entity) => DropdownMenuItem(
              value: entity.id,
              child: AppText(entity.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(growable: false),
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          if (source) {
            _sourceId = value;
          } else {
            _targetId = value;
          }
        });
      },
    );
  }

  Future<void> _save() async {
    final type = _type.text.trim();
    if (type.isEmpty) {
      _showMessage('请填写关系类型');
      return;
    }
    if (_sourceId == _targetId) {
      _showMessage('来源实体和目标实体不能相同');
      return;
    }
    final values = <String, Object?>{};
    for (final property in _properties) {
      final key = property.keyController.text.trim();
      if (key.isEmpty) continue;
      if (values.containsKey(key)) {
        _showMessage('属性键“$key”重复');
        return;
      }
      values[key] = _parseScalar(property.valueController.text);
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(databaseProvider)
          .commitRelation(
            RelationEdge(
              id: widget.initialRelation?.id ?? const Uuid().v4(),
              projectId: widget.projectId,
              sourceId: _sourceId,
              targetId: _targetId,
              type: type,
              values: values,
              visibility: _visibility,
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
        title: const AppText('删除关系？'),
        content: AppText('“${widget.initialRelation!.type}”将从当前分支删除，并留下可回放事件。'),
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
          .deleteRelation(
            projectId: widget.projectId,
            relationId: widget.initialRelation!.id,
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

class _RelationPropertyDraft {
  _RelationPropertyDraft({
    required this.keyController,
    required this.valueController,
  });

  final TextEditingController keyController;
  final TextEditingController valueController;

  void dispose() {
    keyController.dispose();
    valueController.dispose();
  }
}

Object? _parseScalar(String value) {
  final normalized = value.trim();
  if (normalized == 'true') return true;
  if (normalized == 'false') return false;
  if (normalized == 'null') return null;
  return num.tryParse(normalized) ?? normalized;
}

String _visibilityLabel(VisibilityLevel visibility) => switch (visibility) {
  VisibilityLevel.private => '私密',
  VisibilityLevel.restricted => '受限',
  VisibilityLevel.public => '公开',
  VisibilityLevel.creatorOnly => '仅创作者',
};
