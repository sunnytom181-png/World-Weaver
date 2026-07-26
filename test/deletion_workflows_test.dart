import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/mappers.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/provider_profile_deletion_service.dart';
import 'package:world_weaver/src/models/provider_profile_secrets.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'deleting a provider unbinds seats and removes secure credentials',
    () async {
      final projectId = await database.createProject(name: '模型删除测试');
      await _createType(database, projectId);
      await database.saveProviderProfile(
        id: 'provider-delete',
        name: '待删除服务',
        providerKind: 'custom_openai',
        baseUrl: 'https://example.invalid/v1',
        defaultModel: 'model-a',
        credentialAlias: 'provider-key',
        settings: settingsWithCustomHeaders(
          settings: const {'protocol': 'openAiCompatible'},
          references: const [
            ProviderCustomHeaderReference(
              name: 'X-Workspace-Key',
              credentialAlias: 'custom-header-key',
            ),
          ],
        ),
      );
      await database.saveProviderProfile(
        id: 'provider-keep',
        name: '保留服务',
        providerKind: 'deepseek',
        baseUrl: 'https://api.deepseek.com',
        defaultModel: 'deepseek-chat',
        credentialAlias: null,
        settings: const {'protocol': 'openAiCompatible'},
      );
      await database.saveModelPrice(
        providerProfileId: 'provider-delete',
        model: 'model-a',
        inputUsdPerMillion: 1,
        outputUsdPerMillion: 2,
      );
      await database.commitEntityChange(
        _entity(
          projectId,
          id: 'primary-seat',
          name: '主模型席位',
          seat: const AgentSeat(
            mode: ControllerMode.aiAuto,
            providerProfileId: 'provider-delete',
            model: 'model-a',
          ),
        ),
        eventType: 'entity.created',
      );
      await database.commitEntityChange(
        _entity(
          projectId,
          id: 'fallback-seat',
          name: '备用模型席位',
          seat: const AgentSeat(
            mode: ControllerMode.aiAssist,
            providerProfileId: 'provider-keep',
            model: 'deepseek-chat',
            fallbackProviderProfileId: 'provider-delete',
            fallbackModel: 'model-a',
            fallbackEnabled: true,
          ),
        ),
        eventType: 'entity.created',
      );

      final credentials = MemoryCredentialStore();
      await credentials.write('provider-key', 'test-provider-secret');
      await credentials.write('custom-header-key', 'test-header-secret');
      final service = ProviderProfileDeletionService(
        database: database,
        credentials: credentials,
      );

      final impact = await service.inspect('provider-delete');
      expect(impact.primarySeatCount, 1);
      expect(impact.fallbackSeatCount, 1);
      expect(impact.modelPriceCount, 1);

      final result = await service.delete('provider-delete');

      expect(result.credentialsFullyRemoved, isTrue);
      expect(await database.findProviderProfile('provider-delete'), isNull);
      expect(await database.findProviderProfile('provider-keep'), isNotNull);
      expect(await database.loadModelPrices(), isEmpty);
      expect(await credentials.read('provider-key'), isNull);
      expect(await credentials.read('custom-header-key'), isNull);

      final primary = entityFromRecord(
        (await database.findEntity('primary-seat'))!,
      );
      expect(primary.seat.mode, ControllerMode.inactive);
      expect(primary.seat.providerProfileId, isNull);
      expect(primary.seat.model, isNull);

      final fallback = entityFromRecord(
        (await database.findEntity('fallback-seat'))!,
      );
      expect(fallback.seat.mode, ControllerMode.aiAssist);
      expect(fallback.seat.providerProfileId, 'provider-keep');
      expect(fallback.seat.fallbackProviderProfileId, isNull);
      expect(fallback.seat.fallbackEnabled, isFalse);

      final project = (await database.findProject(projectId))!;
      final history = await database.loadBranchHistory(project.currentBranchId);
      expect(
        history
            .where((event) => event.eventType == 'control.provider.removed')
            .length,
        2,
      );
    },
  );

  test(
    'deleting an entity cleans live references and follows branch replay',
    () async {
      final projectId = await database.createProject(name: '实体删除测试');
      await _createType(database, projectId);
      await database.commitEntityChange(
        _entity(
          projectId,
          id: 'entity-a',
          name: '待删除政权',
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
        eventType: 'entity.created',
      );
      await database.commitEntityChange(
        _entity(
          projectId,
          id: 'entity-b',
          name: '保留政权',
          values: const {
            'rival': 'entity-a',
            'contacts': ['entity-a', 'entity-c'],
          },
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
        eventType: 'entity.created',
      );
      await database.commitRelation(
        RelationEdge(
          id: 'relation-a-b',
          projectId: projectId,
          sourceId: 'entity-a',
          targetId: 'entity-b',
          type: '敌对',
        ),
      );
      await database.commitPerspectiveChange(
        projectId: projectId,
        perspective: PerspectiveMode.immersive,
        immersiveEntityId: 'entity-a',
      );
      final mainProject = (await database.findProject(projectId))!;
      final baseline = await database.loadBranchHistory(
        mainProject.currentBranchId,
      );
      final childBranchId = await database.forkBranch(
        projectId: projectId,
        fromBranchId: mainProject.currentBranchId,
        atEvent: baseline.last,
        name: '删除分支',
      );

      await database.saveActionProposal(
        ActionProposal(
          id: 'pending-action',
          projectId: projectId,
          branchId: childBranchId,
          actorId: 'entity-b',
          actionType: 'attack',
          intent: '针对待删除政权',
          arguments: const [],
          payload: const {},
          targetIds: const ['entity-a'],
          visibility: VisibilityLevel.public,
          status: ActionStatus.proposed,
          createdAt: DateTime.utc(2026, 7, 26),
        ),
      );
      await database.upsertKnowledge(
        KnowledgeFact(
          id: 'knowledge-a',
          projectId: projectId,
          observerId: 'entity-a',
          factKey: 'private-plan',
          content: '测试认知',
          confidence: 1,
          visibility: VisibilityLevel.private,
          discoveredAt: DateTime.utc(2026, 7, 26),
        ),
      );
      await database.saveAttachment(
        WorldAttachment(
          id: 'attachment-a',
          projectId: projectId,
          ownerKind: AttachmentOwnerKind.entity,
          ownerId: 'entity-a',
          fileName: '政权资料.txt',
          mediaType: 'text/plain',
          byteLength: 1,
          sha256: 'placeholder',
          content: Uint8List.fromList([1]),
          createdAt: DateTime.utc(2026, 7, 26),
        ),
      );

      final impact = await database.inspectEntityDeletion(
        projectId: projectId,
        entityId: 'entity-a',
      );
      expect(impact.relationCount, 1);
      expect(impact.referencingEntityCount, 1);
      expect(impact.pendingActionCount, 1);
      expect(impact.knowledgeCount, 1);
      expect(impact.attachmentCount, 1);

      await database.deleteEntity(projectId: projectId, entityId: 'entity-a');

      expect(await database.findEntity('entity-a'), isNull);
      expect(await database.loadRelations(projectId), isEmpty);
      expect(
        await database.loadPendingActions(
          projectId: projectId,
          branchId: childBranchId,
        ),
        isEmpty,
      );
      expect(
        await database.loadKnowledge(
          projectId: projectId,
          observerId: 'entity-a',
        ),
        isEmpty,
      );
      expect(await database.findAttachment('attachment-a'), isNull);
      final survivor = entityFromRecord(
        (await database.findEntity('entity-b'))!,
      );
      expect(survivor.values['rival'], isNull);
      expect(survivor.values['contacts'], ['entity-c']);
      final childSettings = decodeJsonMap(
        (await database.findProject(projectId))!.settingsJson,
      );
      expect(childSettings['perspective'], PerspectiveMode.creator.name);
      expect(childSettings['immersiveEntityId'], isNull);

      await database.switchBranch(
        projectId: projectId,
        branchId: mainProject.currentBranchId,
      );
      expect(await database.findEntity('entity-a'), isNotNull);
      expect((await database.loadRelations(projectId)).single.type, '敌对');
      final mainSurvivor = entityFromRecord(
        (await database.findEntity('entity-b'))!,
      );
      expect(mainSurvivor.values['rival'], 'entity-a');
      expect(mainSurvivor.values['contacts'], ['entity-a', 'entity-c']);
      final mainSettings = decodeJsonMap(
        (await database.findProject(projectId))!.settingsJson,
      );
      expect(mainSettings['perspective'], PerspectiveMode.immersive.name);
      expect(mainSettings['immersiveEntityId'], 'entity-a');

      await database.switchBranch(
        projectId: projectId,
        branchId: childBranchId,
      );
      expect(await database.findEntity('entity-a'), isNull);
      expect(await database.loadRelations(projectId), isEmpty);
    },
  );
}

Future<void> _createType(AppDatabase database, String projectId) {
  return database.commitEntityType(
    EntityTypeDefinition(
      id: 'government-type-$projectId',
      projectId: projectId,
      name: '政权',
      icon: 'flag',
      fields: const [],
    ),
  );
}

WorldEntity _entity(
  String projectId, {
  required String id,
  required String name,
  required AgentSeat seat,
  Map<String, Object?> values = const {},
}) {
  return WorldEntity(
    id: id,
    projectId: projectId,
    typeId: 'government-type-$projectId',
    name: name,
    summary: '',
    values: values,
    tags: const {},
    seat: seat,
  );
}
