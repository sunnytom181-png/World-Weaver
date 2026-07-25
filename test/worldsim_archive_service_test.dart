import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/data/worldsim_archive_service.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/simulation_service.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  test('encrypted archive round-trips a project without credentials', () async {
    final projectId = await database.createProject(name: '秘密测试世界');
    final project = (await database.findProject(projectId))!;
    await database.saveProviderProfile(
      id: 'profile-secret',
      name: '私人模型配置',
      providerKind: 'openai',
      baseUrl: 'https://private.example',
      defaultModel: 'private-model',
      credentialAlias: 'credential-alias-must-not-export',
      settings: const {'privateHeader': 'secret-header-value'},
    );
    await database.saveEntityType(
      EntityTypeDefinition(
        id: 'nation-type',
        projectId: projectId,
        name: '国家',
        icon: 'flag',
        fields: const [
          EntityFieldDefinition(
            key: 'treasury',
            label: '国库',
            kind: FieldKind.resource,
          ),
        ],
      ),
    );
    final firstEntity = WorldEntity(
      id: 'nation-a',
      projectId: projectId,
      typeId: 'nation-type',
      name: '甲国',
      summary: '测试国家',
      values: const {'treasury': 100},
      tags: const {'coastal'},
      seat: const AgentSeat(
        mode: ControllerMode.aiAssist,
        providerProfileId: 'profile-secret',
        model: 'private-model',
        fallbackProviderProfileId: 'profile-secret',
        fallbackEnabled: true,
      ),
    );
    final secondEntity = WorldEntity(
      id: 'nation-b',
      projectId: projectId,
      typeId: 'nation-type',
      name: '乙国',
      summary: '',
      values: const {'treasury': 50},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.human),
    );
    await database.saveEntity(firstEntity);
    await database.saveEntity(secondEntity);
    await database.saveRelation(
      RelationEdge(
        id: 'relation-1',
        projectId: projectId,
        sourceId: firstEntity.id,
        targetId: secondEntity.id,
        type: '贸易伙伴',
      ),
    );
    await database.saveRule(
      RuleDefinition(
        id: 'rule-1',
        projectId: projectId,
        name: '行动成本',
        trigger: RuleTrigger.actionSubmitted,
        resolver: RuleResolver.deterministic,
        conditions: const [],
        effects: const [
          RuleEffect(
            operator: RuleEffectOperator.decrement,
            fieldPath: 'treasury',
            value: 10,
          ),
        ],
      ),
    );
    final simulation = SimulationService(database);
    await simulation.submitAction(
      projectId: projectId,
      branchId: project.currentBranchId,
      actorId: firstEntity.id,
      actionType: 'trade',
      intent: '与乙国签署贸易协定',
      targetIds: [secondEntity.id],
      visibility: VisibilityLevel.public,
    );
    final pending =
        (await database.watchPendingActions(projectId).first).single;
    await simulation.approveAction(
      pending,
      publicNarrative: '两国宣布签署贸易协定。',
      randomSeed: 11,
    );

    final archiveService = WorldsimArchiveService(
      database,
      kdfMemory: 1024,
      kdfIterations: 1,
    );
    final bytes = await archiveService.exportProject(
      projectId: projectId,
      password: 'correct horse battery staple',
    );
    final rawEnvelope = utf8.decode(bytes);

    expect(rawEnvelope, isNot(contains('秘密测试世界')));
    expect(rawEnvelope, isNot(contains('credential-alias-must-not-export')));
    expect(rawEnvelope, isNot(contains('secret-header-value')));

    final importedId = await archiveService.importProject(
      bytes: bytes,
      password: 'correct horse battery staple',
    );
    final importedProject = (await database.findProject(importedId))!;
    final importedEntities = (await database.loadEntities(
      importedId,
    )).map(entityFromRecord).toList(growable: false);
    final importedRelations = await database.loadRelations(importedId);
    final importedHistory = await database.loadBranchHistory(
      importedProject.currentBranchId,
    );
    final importedKnowledge = await database.loadKnowledge(
      projectId: importedId,
      observerId: importedEntities
          .singleWhere((entity) => entity.name == '甲国')
          .id,
    );

    expect(importedId, isNot(projectId));
    expect(importedProject.name, '秘密测试世界');
    expect(importedEntities, hasLength(2));
    expect(
      importedEntities
          .singleWhere((entity) => entity.name == '甲国')
          .values['treasury'],
      90,
    );
    expect(
      importedEntities
          .singleWhere((entity) => entity.name == '甲国')
          .seat
          .providerProfileId,
      isNull,
    );
    expect(
      importedEntities
          .singleWhere((entity) => entity.name == '甲国')
          .seat
          .fallbackEnabled,
      isFalse,
    );
    expect(importedRelations, hasLength(1));
    expect(importedRelations.single.projectId, importedId);
    expect(importedHistory.single.publicNarrative, '两国宣布签署贸易协定。');
    expect(importedKnowledge.single.content, '与乙国签署贸易协定');
    expect(importedKnowledge.single.sourceEventId, importedHistory.single.id);
    expect(await database.watchProjects().first, hasLength(2));
    expect(await database.watchProviderProfiles().first, hasLength(1));
  });

  test('wrong password and tampering are rejected without importing', () async {
    final projectId = await database.createProject(name: '完整性测试');
    final service = WorldsimArchiveService(
      database,
      kdfMemory: 1024,
      kdfIterations: 1,
    );
    final bytes = await service.exportProject(
      projectId: projectId,
      password: 'password-123',
    );

    await expectLater(
      service.importProject(bytes: bytes, password: 'wrong-password'),
      throwsA(
        isA<WorldsimArchiveException>().having(
          (error) => error.message,
          'message',
          contains('口令错误'),
        ),
      ),
    );
    final tampered = bytes.toList(growable: false);
    tampered[tampered.length ~/ 2] ^= 1;
    await expectLater(
      service.importProject(bytes: tampered, password: 'password-123'),
      throwsA(isA<WorldsimArchiveException>()),
    );
    expect(await database.watchProjects().first, hasLength(1));
  });
}
