import '../domain/models.dart';

bool isFactionContainerType(String typeName) {
  final normalized = typeName.trim().toLowerCase();
  return normalized.contains('阵营') ||
      normalized.contains('派系') ||
      normalized.contains('faction') ||
      normalized == 'camp' ||
      normalized == 'bloc';
}

bool isCharacterActorType(String typeName) {
  final normalized = typeName.trim().toLowerCase();
  return normalized.contains('角色') ||
      normalized.contains('人物') ||
      normalized.contains('character') ||
      normalized == 'person';
}

bool isGovernmentActorType(String typeName) {
  final normalized = typeName.trim().toLowerCase();
  return normalized.contains('政权') ||
      normalized.contains('国家') ||
      normalized.contains('government') ||
      normalized == 'state' ||
      normalized.contains('regime');
}

bool isEligibleSimulationParticipant({
  required WorldEntity entity,
  required String typeName,
  required GameType gameType,
}) {
  // 阵营和派系是归属容器，不是能够自行提交行动的扮演席位。
  if (isFactionContainerType(typeName)) return false;

  // 主持人明确调整过参演策略时，允许政权与角色跨模式成为特殊席位，
  // 但仍然不允许把阵营容器提升为行动者。
  if (entity.playPolicy.confirmedByHost) {
    return entity.playPolicy.participation == ActorParticipation.participant;
  }

  if (gameType == GameType.character) {
    return isCharacterActorType(typeName);
  }

  // 国策本排除人物；政权、国家以及用户自建的非人物势力类型可以参演。
  return !isCharacterActorType(typeName);
}
