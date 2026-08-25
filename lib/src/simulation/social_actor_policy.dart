import '../domain/models.dart';
import 'actor_participation_policy.dart';

bool isSocialActorType(String typeName, GameType gameType) {
  if (isFactionContainerType(typeName)) return false;
  return gameType == GameType.character
      ? isCharacterActorType(typeName)
      : isGovernmentActorType(typeName);
}

bool isEligibleSocialActor({
  required WorldEntity entity,
  required String typeName,
  required GameType gameType,
  required String worldName,
}) {
  if (entity.name.trim() == worldName.trim()) return false;
  if (!isSocialActorType(typeName, gameType)) return false;
  if (entity.playPolicy.confirmedByHost) {
    return entity.playPolicy.participation == ActorParticipation.participant;
  }
  return entity.playPolicy.participation != ActorParticipation.supporting;
}
