import 'translations_en_generated.dart';

final Map<String, String> _englishTranslations = {
  ...generatedEnglishTranslations,
  '世界织机': 'World-Weaver',
  '设置': 'Settings',
  '全局设置': 'Global settings',
  '简体中文': 'Simplified Chinese',
  '语言': 'Language',
  '界面语言': 'Interface language',
  '取消': 'Cancel',
  '关闭': 'Close',
  '保存': 'Save',
  '返回': 'Back',
  '创建': 'Create',
  '删除': 'Delete',
  '编辑': 'Edit',
  '确认': 'Confirm',
  '下一步': 'Next',
  '上一步': 'Previous',
  '完成': 'Finish',
  '开始': 'Start',
  '设定': 'Lore',
  '角色': 'Cast',
  '文游': 'Play',
  '世界': 'World',
  '世界志': 'World Bible',
  '实体': 'Entities',
  '人物与政权': 'Characters & Governments',
  '阵营': 'Factions',
  '阵营与派系': 'Factions & Groups',
  '推演': 'Simulation',
  '时间线': 'Timeline',
  '控制': 'Control',
  '控制台': 'Control',
  '新手教程': 'Beginner tour',
  '重新开始教程': 'Restart tutorial',
  '创建空白世界': 'Create a blank world',
  '创建世界': 'Create world',
  '新建空白世界': 'New blank world',
  '导入 .worldsim': 'Import .worldsim',
  '世界名称': 'World name',
  '例如：群星坠落之后': 'For example: After the Stars Fell',
  '请输入世界名称': 'Enter a world name',
  '一句话构想（可留空）': 'One-line premise (optional)',
  '先写最重要的一点，细节可以以后再补。':
      'Start with the most important idea. You can add details later.',
  '帮助与学习': 'Help & learning',
  '完整模式': 'Advanced mode',
  '简化模式': 'Simple mode',
  '简化': 'Simple',
  '完整': 'Advanced',
  '综合规划': 'Plan everything',
  '世界背景': 'World background',
  '政权与势力': 'Governments & powers',
  '角色与人物': 'Characters',
  '政权': 'Government',
  '人物、组织和国家可以由不同模型扮演。你负责确认设定，需要时也能亲自接管。':
      'Characters, organizations, and nations can be played by different models. '
      'You approve the canon and can take control whenever needed.',
  '密钥不会进入世界数据库、日志、Git 或 .worldsim 存档。连接测试可能产生服务商请求和少量费用。':
      'Keys never enter the world database, logs, Git, or .worldsim archives. '
      'Connection tests may send a provider request and incur a small charge.',
  '下一步：建立第一个行动者。先完成世界概览，再到“人物与政权”中建立角色或组织。':
      'Next: create your first actor. Finish the world overview, then add a '
      'character or organization under Characters & Governments.',
  r'${documents.length} 份设定文档': r'Lore documents: ${documents.length}',
  r'${entities.length} 个角色或政权 · ${relations.length} 条关系':
      r'Actors: ${entities.length} · Relations: ${relations.length}',
  r'还差 ${2 - entities.length} 名行动者':
      r'Actors still needed: ${2 - entities.length}',
  '请补充这份世界背景，列出主要冲突、社会秩序和需要我决定的问题。':
      'Please expand this world background, list its main conflicts, social '
      'order, and the questions I need to decide.',
};

final List<_TranslationPattern> _translationPatterns = _englishTranslations
    .entries
    .where((entry) => entry.key.contains(r'$'))
    .map(_TranslationPattern.fromEntry)
    .toList(growable: false);

String translateEnglish(String source) {
  final exact = _englishTranslations[source];
  if (exact != null) return exact;
  for (final pattern in _translationPatterns) {
    final translated = pattern.apply(source);
    if (translated != null) return translated;
  }
  if (source.startsWith('更新于 ')) {
    return 'Updated ${source.substring('更新于 '.length)}';
  }
  if (source.endsWith('\n已启用')) {
    return '${source.substring(0, source.length - '\n已启用'.length)}\nEnabled';
  }
  if (source.endsWith('\n已停用')) {
    return '${source.substring(0, source.length - '\n已停用'.length)}\nDisabled';
  }
  return source;
}

class _TranslationPattern {
  _TranslationPattern(this.pattern, this.translation);

  factory _TranslationPattern.fromEntry(MapEntry<String, String> entry) {
    final placeholders = RegExp(r'\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_.]*');
    final sourceParts = <String>[];
    var offset = 0;
    for (final match in placeholders.allMatches(entry.key)) {
      sourceParts.add(RegExp.escape(entry.key.substring(offset, match.start)));
      sourceParts.add('(.*?)');
      offset = match.end;
    }
    sourceParts.add(RegExp.escape(entry.key.substring(offset)));
    return _TranslationPattern(
      RegExp('^${sourceParts.join()}\$', dotAll: true),
      entry.value,
    );
  }

  final RegExp pattern;
  final String translation;

  String? apply(String source) {
    final match = pattern.firstMatch(source);
    if (match == null) return null;
    var capture = 1;
    return translation.replaceAllMapped(
      RegExp(r'\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_.]*'),
      (_) => match.group(capture++) ?? '',
    );
  }
}
