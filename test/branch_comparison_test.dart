import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/branch_comparison_service.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'branch comparison reports divergent events and materialized state',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '分支比较世界');
      final project = (await database.findProject(projectId))!;
      final mainBranchId = project.currentBranchId;
      await database.commitEntityType(
        EntityTypeDefinition(
          id: 'nation',
          projectId: projectId,
          name: '国家',
          icon: 'flag',
          fields: const [],
        ),
      );
      final base = WorldEntity(
        id: 'north',
        projectId: projectId,
        typeId: 'nation',
        name: '北境',
        summary: '',
        values: const {'influence': 1},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.human),
      );
      await database.commitEntityChange(base, eventType: 'entity.created');
      final commonHistory = await database.loadBranchHistory(mainBranchId);
      final forkPoint = commonHistory.last;

      await database.commitEntityChange(
        base.copyWith(values: const {'influence': 2}),
        eventType: 'entity.updated',
      );
      await database.commitHostAuthorityChange(
        projectId: projectId,
        authority: const HostAuthority(flow: AuthorityController.human),
        kind: HostAuthorityKind.flow,
      );

      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: mainBranchId,
        atEvent: forkPoint,
        name: '南线',
      );
      await database.commitEntityChange(
        base.copyWith(values: const {'influence': 3}),
        eventType: 'entity.updated',
      );
      await database.commitRule(
        RuleDefinition(
          id: 'child-rule',
          projectId: projectId,
          name: '南线规则',
          trigger: RuleTrigger.turnStart,
          resolver: RuleResolver.deterministic,
          conditions: const [],
          effects: const [],
        ),
      );

      final comparison = await BranchComparisonService(database).compare(
        projectId: projectId,
        leftBranchId: mainBranchId,
        rightBranchId: childBranchId,
      );

      expect(comparison.commonEventCount, commonHistory.length);
      expect(comparison.commonAncestorEventId, forkPoint.id);
      expect(comparison.leftEvents, hasLength(2));
      expect(comparison.rightEvents, hasLength(2));
      expect(
        comparison.stateChanges.any(
          (change) =>
              change.stateKind == BranchStateKind.entity &&
              change.recordId == 'north' &&
              change.changeKind == BranchChangeKind.modified &&
              change.changedFields.contains('values'),
        ),
        isTrue,
      );
      expect(
        comparison.stateChanges.any(
          (change) =>
              change.stateKind == BranchStateKind.setting &&
              change.recordId == 'hostAuthority' &&
              change.changeKind == BranchChangeKind.leftOnly,
        ),
        isTrue,
      );
      expect(
        comparison.stateChanges.any(
          (change) =>
              change.stateKind == BranchStateKind.rule &&
              change.recordId == 'child-rule' &&
              change.changeKind == BranchChangeKind.rightOnly,
        ),
        isTrue,
      );
      expect(
        (await database.findProject(projectId))!.currentBranchId,
        childBranchId,
      );
    },
  );
}
