import '../domain/models.dart';

String buildPrivateOutcomeMemory({
  required ActionProposal action,
  required bool approved,
  String adjudicationNarrative = '',
  String publicNarrative = '',
  bool stateChanged = false,
}) {
  final verdict = adjudicationNarrative.trim();
  final publicResult = publicNarrative.trim();
  final buffer = StringBuffer()
    ..writeln('【本方行动结算】')
    ..writeln('行动类型：${action.actionType}')
    ..writeln('本方原行动：${action.intent}')
    ..writeln('裁定结果：${approved ? '通过并进入结算' : '被主持驳回'}')
    ..writeln('主持判词：${verdict.isEmpty ? '主持未填写详细判词；只能确认上述裁定状态。' : verdict}');
  if (publicResult.isNotEmpty) {
    buffer.writeln('公开结果：$publicResult');
  }
  if (stateChanged) {
    buffer.writeln('状态变化：本方正式状态已经更新，后续行动应以“当前身份”中的最新状态字段为准。');
  }
  buffer.writeln('情报边界：这份记录只属于本席位，不代表你知道其他行动者的私密行动、判词或后台状态。');
  return buffer.toString().trimRight();
}
