/// Returns whether a model response is a generic test or JSON-repair
/// placeholder rather than usable application content.
bool isModelPlaceholderText(String value) {
  final normalized = value.trim().toLowerCase().replaceAll(
    RegExp(r'[`*_#\s，。！？、,.!?：:;"“”‘’()（）]+'),
    '',
  );
  return const {
    'hello',
    'test',
    'testmessage',
    'thisisatestmessage',
    'thisisavalidjsonresponse',
    'validjsonresponse',
    'outputfixed',
    'jsonfixed',
    '这是一条测试消息',
    '测试消息',
    '输出已修复',
  }.contains(normalized);
}
