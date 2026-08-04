import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/social_actor_policy.dart';

void main() {
  WorldEntity entity(
    String name, {
    ActorPlayPolicy policy = const ActorPlayPolicy(),
  }) {
    return WorldEntity(
      id: name,
      projectId: 'world',
      typeId: 'type',
      name: name,
      summary: '',
      values: const {},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.inactive),
      playPolicy: policy,
    );
  }

  test(
    'strategy chat accepts governments but never factions or world name',
    () {
      expect(isSocialActorType('政权', GameType.strategy), isTrue);
      expect(isSocialActorType('角色', GameType.strategy), isFalse);
      expect(isSocialActorType('阵营/派系', GameType.strategy), isFalse);
      expect(
        isEligibleSocialActor(
          entity: entity('东方共和国'),
          typeName: '政权',
          gameType: GameType.strategy,
          worldName: '冷战热斗',
        ),
        isTrue,
      );
      expect(
        isEligibleSocialActor(
          entity: entity('冷战热斗'),
          typeName: '政权',
          gameType: GameType.strategy,
          worldName: '冷战热斗',
        ),
        isFalse,
      );
    },
  );

  test('character chat reverses the eligible actor type', () {
    expect(isSocialActorType('角色', GameType.character), isTrue);
    expect(isSocialActorType('政权', GameType.character), isFalse);
  });

  test('host-confirmed NPC cannot speak in ambient chat', () {
    final npc = entity(
      '外交官',
      policy: const ActorPlayPolicy(
        participation: ActorParticipation.npc,
        confirmedByHost: true,
      ),
    );
    expect(
      isEligibleSocialActor(
        entity: npc,
        typeName: '角色',
        gameType: GameType.character,
        worldName: '人物本',
      ),
      isFalse,
    );
  });
}
