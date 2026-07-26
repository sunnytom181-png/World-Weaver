import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/factions/faction_schema.dart';

void main() {
  test('reads parent faction and unique memberships from entity values', () {
    final values = <String, Object?>{
      factionParentIdKey: 'parent',
      factionMembershipIdsKey: ['camp', 'branch', 'camp', '', 12],
    };

    expect(factionParentIdFromValues(values), 'parent');
    expect(factionIdsFromValues(values), ['camp', 'branch']);
  });

  test('ignores malformed faction fields', () {
    expect(factionParentIdFromValues({factionParentIdKey: 7}), isNull);
    expect(
      factionIdsFromValues({factionMembershipIdsKey: 'not-a-list'}),
      isEmpty,
    );
  });
}
