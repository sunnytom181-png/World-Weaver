const factionTypeName = '阵营/派系';
const factionTypeDescription = 'World-Weaver 内置的阵营与派系层级';
const factionParentIdKey = 'parentFactionId';
const factionLevelKey = 'factionLevel';
const factionMembershipIdsKey = 'factionIds';

String? factionParentIdFromValues(Map<String, Object?> values) {
  final value = values[factionParentIdKey];
  return value is String && value.trim().isNotEmpty ? value : null;
}

List<String> factionIdsFromValues(Map<String, Object?> values) {
  final value = values[factionMembershipIdsKey];
  if (value is! List<Object?>) return const [];
  return value
      .whereType<String>()
      .where((item) => item.trim().isNotEmpty)
      .toSet()
      .toList(growable: false);
}
