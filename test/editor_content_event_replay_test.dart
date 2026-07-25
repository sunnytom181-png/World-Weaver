import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'documents, types, relations, and rules follow branch replay and import',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '编辑器分支世界');
      final project = (await database.findProject(projectId))!;

      const baseTypeId = 'type-base';
      await database.commitEntityType(
        EntityTypeDefinition(
          id: baseTypeId,
          projectId: projectId,
          name: '国家',
          icon: 'flag',
          description: '主线类型',
          fields: const [
            EntityFieldDefinition(
              key: 'power',
              label: '实力',
              kind: FieldKind.number,
            ),
          ],
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: 'entity-a',
          projectId: projectId,
          typeId: baseTypeId,
          name: '甲国',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: 'entity-b',
          projectId: projectId,
          typeId: baseTypeId,
          name: '乙国',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );
      await database.commitCanonDocument(
        id: 'document-base',
        projectId: projectId,
        title: '主线文档',
        body: '主线内容',
        status: CanonStatus.canon,
      );
      await database.commitRelation(
        RelationEdge(
          id: 'relation-base',
          projectId: projectId,
          sourceId: 'entity-a',
          targetId: 'entity-b',
          type: '盟友',
          values: const {'trust': 80},
        ),
      );
      await database.commitRule(_rule(projectId, 'rule-base', '主线规则'));

      final baselineHistory = await database.loadBranchHistory(
        project.currentBranchId,
      );
      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: project.currentBranchId,
        atEvent: baselineHistory.last,
        name: '编辑器子分支',
      );

      await database.commitCanonDocument(
        id: 'document-base',
        projectId: projectId,
        title: '子线文档',
        body: '子线内容',
        status: CanonStatus.draft,
      );
      await database.commitEntityType(
        EntityTypeDefinition(
          id: baseTypeId,
          projectId: projectId,
          name: '子线国家类型',
          icon: 'public',
          description: '子线类型',
          fields: const [],
        ),
      );
      await database.commitRelation(
        RelationEdge(
          id: 'relation-base',
          projectId: projectId,
          sourceId: 'entity-a',
          targetId: 'entity-b',
          type: '敌对',
          values: const {'trust': -20},
          visibility: VisibilityLevel.private,
        ),
      );
      await database.commitRule(_rule(projectId, 'rule-base', '子线规则'));

      await database.commitCanonDocument(
        id: 'document-child',
        projectId: projectId,
        title: '仅子线文档',
        body: '只存在于子线',
        status: CanonStatus.canon,
      );
      await database.commitEntityType(
        EntityTypeDefinition(
          id: 'type-child',
          projectId: projectId,
          name: '仅子线类型',
          icon: 'category',
          fields: const [],
        ),
      );
      await database.commitRelation(
        RelationEdge(
          id: 'relation-child',
          projectId: projectId,
          sourceId: 'entity-b',
          targetId: 'entity-a',
          type: '仅子线关系',
        ),
      );
      await database.commitRule(_rule(projectId, 'rule-child', '仅子线规则'));
      await database.deleteRelation(
        projectId: projectId,
        relationId: 'relation-base',
      );
      await database.deleteRule(projectId: projectId, ruleId: 'rule-base');

      expect(
        (await database.searchWorld(projectId: projectId, query: '敌对')).where(
          (result) =>
              result.kind == 'relation' && result.recordId == 'relation-base',
        ),
        isEmpty,
      );
      expect(
        (await database.searchWorld(projectId: projectId, query: '子线规则')).where(
          (result) => result.kind == 'rule' && result.recordId == 'rule-base',
        ),
        isEmpty,
      );

      await _expectEditorState(
        database,
        projectId,
        documentNames: const ['世界概览', '主线文档'],
        typeNames: const ['国家'],
        relationNames: const ['盟友'],
        ruleNames: const ['主线规则'],
        switchTo: project.currentBranchId,
      );
      await _expectEditorState(
        database,
        projectId,
        documentNames: const ['世界概览', '子线文档', '仅子线文档'],
        typeNames: const ['子线国家类型', '仅子线类型'],
        relationNames: const ['仅子线关系'],
        ruleNames: const ['仅子线规则'],
        switchTo: childBranchId,
      );

      final childHistory = await database.loadBranchHistory(childBranchId);
      expect(
        childHistory
            .where((event) => event.eventType.startsWith('canon.document.'))
            .map((event) => event.eventType),
        [
          'canon.document.created',
          'canon.document.updated',
          'canon.document.created',
        ],
      );
      expect(
        childHistory.map((event) => event.sequence),
        List<int>.generate(childHistory.length, (index) => index + 1),
      );
      expect(
        childHistory
            .where(
              (event) =>
                  event.eventType == 'relation.deleted' ||
                  event.eventType == 'rule.deleted',
            )
            .map((event) => event.eventType),
        ['relation.deleted', 'rule.deleted'],
      );

      final snapshot = await database.exportProjectSnapshot(projectId);
      final importedProjectId = await database.importProjectSnapshot(snapshot);
      final importedBranches = await database
          .watchBranches(importedProjectId)
          .first;
      final importedMain = importedBranches.singleWhere(
        (branch) => branch.name == '主时间线',
      );
      final importedChild = importedBranches.singleWhere(
        (branch) => branch.name == '编辑器子分支',
      );
      await _expectEditorState(
        database,
        importedProjectId,
        documentNames: const ['世界概览', '主线文档'],
        typeNames: const ['国家'],
        relationNames: const ['盟友'],
        ruleNames: const ['主线规则'],
        switchTo: importedMain.id,
      );
      await _expectEditorState(
        database,
        importedProjectId,
        documentNames: const ['世界概览', '子线文档', '仅子线文档'],
        typeNames: const ['子线国家类型', '仅子线类型'],
        relationNames: const ['仅子线关系'],
        ruleNames: const ['仅子线规则'],
        switchTo: importedChild.id,
      );
    },
  );
}

RuleDefinition _rule(String projectId, String id, String name) {
  return RuleDefinition(
    id: id,
    projectId: projectId,
    name: name,
    trigger: RuleTrigger.actionSubmitted,
    resolver: RuleResolver.deterministic,
    conditions: const [],
    effects: const [],
  );
}

Future<void> _expectEditorState(
  AppDatabase database,
  String projectId, {
  required List<String> documentNames,
  required List<String> typeNames,
  required List<String> relationNames,
  required List<String> ruleNames,
  required String switchTo,
}) async {
  await database.switchBranch(projectId: projectId, branchId: switchTo);
  final documents = await database.loadCanonDocuments(projectId);
  final types = await database.watchEntityTypes(projectId).first;
  final relations = await database.loadRelations(projectId);
  final rules = await database.watchRules(projectId).first;

  expect(
    documents.map((record) => record.title).toSet(),
    documentNames.toSet(),
  );
  expect(types.map((record) => record.name).toSet(), typeNames.toSet());
  expect(relations.map((record) => record.type).toSet(), relationNames.toSet());
  expect(rules.map((record) => record.name).toSet(), ruleNames.toSet());
}
