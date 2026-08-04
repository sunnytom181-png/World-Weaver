import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/data/entity_dossier_projection.dart';
import 'package:world_weaver/src/data/reader_projection.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  test(
    'dossier filters fields and images through public and actor lenses',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '档案视角测试');
      final project = (await database.findProject(projectId))!;
      const typeId = 'dossier-character';
      final type = EntityTypeDefinition(
        id: typeId,
        projectId: projectId,
        name: '角色',
        icon: 'person',
        fields: const [
          EntityFieldDefinition(
            key: 'reputation',
            label: '声望',
            kind: FieldKind.number,
            defaultDisclosure: DisclosureTier.public,
          ),
          EntityFieldDefinition(
            key: 'goal',
            label: '当前目标',
            kind: FieldKind.longText,
            defaultDisclosure: DisclosureTier.familiar,
          ),
          EntityFieldDefinition(
            key: 'secret',
            label: '秘密',
            kind: FieldKind.longText,
            defaultDisclosure: DisclosureTier.secret,
          ),
        ],
      );
      await database.saveEntityType(type);
      const viewerId = 'viewer';
      const targetId = 'target';
      await database.saveEntity(
        WorldEntity(
          id: viewerId,
          projectId: projectId,
          typeId: typeId,
          name: '观察者',
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );
      await database.saveEntity(
        WorldEntity(
          id: targetId,
          projectId: projectId,
          typeId: typeId,
          name: '目标人物',
          summary: '不公开的简介',
          values: const {'reputation': 72, 'goal': '保护城邦', 'secret': '王位继承人'},
          tags: const {'统治者'},
          seat: const AgentSeat(mode: ControllerMode.aiAssist),
          disclosure: const EntityDisclosurePolicy(
            summary: DisclosureTier.secret,
            fieldTiers: {
              'reputation': DisclosureTier.public,
              'goal': DisclosureTier.familiar,
              'secret': DisclosureTier.secret,
            },
          ),
        ),
      );
      await database.saveRelation(
        RelationEdge(
          id: 'trust',
          projectId: projectId,
          sourceId: viewerId,
          targetId: targetId,
          type: '盟友',
          values: const {'trust': 80},
        ),
      );
      await database.appendEvent(
        SimulationEvent(
          id: 'target-event',
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'goal.changed',
          actorId: targetId,
          truePayload: const {'entityId': targetId},
          publicNarrative: '目标人物宣布保护城邦。',
          perceptionDeltas: const {},
          createdAt: DateTime.utc(2026, 8, 5),
        ),
      );
      final publicAttachment = await AttachmentService(database).add(
        projectId: projectId,
        fileName: 'public.png',
        mediaType: 'image/png',
        bytes: const [1],
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: targetId,
      );
      final secretAttachment = await AttachmentService(database).add(
        projectId: projectId,
        fileName: 'secret.png',
        mediaType: 'image/png',
        bytes: const [2],
        ownerKind: AttachmentOwnerKind.entity,
        ownerId: targetId,
      );
      await database.saveVisualAssetBinding(
        VisualAssetBindingRecordsCompanion.insert(
          id: 'public-portrait',
          projectId: projectId,
          ownerKind: AttachmentOwnerKind.entity.name,
          ownerId: const Value(targetId),
          slot: VisualAssetSlot.portrait.name,
          sourceAttachmentId: publicAttachment,
          disclosureJson: Value(
            jsonEncode({'tier': DisclosureTier.public.name}),
          ),
          updatedAt: DateTime.utc(2026, 8, 5),
        ),
      );
      await database.saveVisualAssetBinding(
        VisualAssetBindingRecordsCompanion.insert(
          id: 'secret-full-body',
          projectId: projectId,
          ownerKind: AttachmentOwnerKind.entity.name,
          ownerId: const Value(targetId),
          slot: VisualAssetSlot.fullBody.name,
          sourceAttachmentId: secretAttachment,
          disclosureJson: Value(
            jsonEncode({
              'tier': DisclosureTier.secret.name,
              'audienceIds': [viewerId],
            }),
          ),
          updatedAt: DateTime.utc(2026, 8, 5),
        ),
      );

      final service = EntityDossierService(database);
      final public = await service.build(
        projectId: projectId,
        entityId: targetId,
        lens: const ReaderLens.public(),
      );
      final actor = await service.build(
        projectId: projectId,
        entityId: targetId,
        lens: const ReaderLens.actor(viewerId),
      );
      final omniscient = await service.build(
        projectId: projectId,
        entityId: targetId,
      );

      expect(public.summary, isEmpty);
      expect(public.fields.map((item) => item.key), ['reputation']);
      expect(public.visualAssets.map((item) => item.id), ['public-portrait']);
      expect(
        actor.fields.map((item) => item.key),
        containsAll(['reputation', 'goal']),
      );
      expect(actor.fields.map((item) => item.key), isNot(contains('secret')));
      expect(actor.visualAssets, hasLength(2));
      expect(omniscient.summary, '不公开的简介');
      expect(omniscient.fields, hasLength(3));
      expect(omniscient.currentGoals, ['保护城邦']);
      expect(omniscient.recentEvents, hasLength(1));
    },
  );
}
