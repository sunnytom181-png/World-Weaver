import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/appearance_service.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/world_weaver_theme.dart';

void main() {
  group('appearance profile', () {
    test('defaults to kinetic editorial and survives JSON round trip', () {
      const profile = AppearanceProfile.defaults;

      expect(profile.themeId, WorldWeaverThemeId.kineticEditorial);
      expect(AppearanceProfile.fromJson(profile.toJson()), profile);
    });

    test('all four themes expose distinct semantic tokens', () {
      final primaryColors = <Color>{};
      for (final themeId in WorldWeaverThemeId.values) {
        final profile = AppearanceProfile.defaults.copyWith(themeId: themeId);
        final tokens = WorldWeaverThemeFactory.tokens(
          profile,
          WorldWeaverThemeFactory.nativeBrightness(themeId),
        );
        primaryColors.add(tokens.primary);
        final theme = AppTheme.build(profile, Brightness.light);
        expect(theme.extension<WorldWeaverThemeTokens>(), isNotNull);
      }

      expect(primaryColors, hasLength(4));
    });
  });

  group('appearance persistence', () {
    late AppDatabase database;
    late AppearanceService service;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      service = AppearanceService(database);
    });

    tearDown(() => database.close());

    test('project override stays separate from the global default', () async {
      final projectId = await database.createProject(name: '视觉测试世界');
      final global = AppearanceProfile.defaults.copyWith(
        themeId: WorldWeaverThemeId.atlasParchment,
      );
      final project = AppearanceProfile.defaults.copyWith(
        themeId: WorldWeaverThemeId.illuminatedCodex,
        motionLevel: MotionLevel.subtle,
      );

      await service.saveGlobalProfile(global);
      await service.saveProjectProfile(projectId: projectId, profile: project);

      expect(await service.loadGlobalProfile(), global);
      final selection = await service.loadProjectSelection(projectId);
      expect(selection.followsGlobal, isFalse);
      expect(selection.profile, project);

      await service.followGlobal(projectId);
      expect(
        (await service.loadProjectSelection(projectId)).followsGlobal,
        isTrue,
      );
    });

    test('custom presets can be saved, replaced and removed', () async {
      final first = AppearanceProfile.defaults.copyWith(
        name: '冷色档案',
        themeId: WorldWeaverThemeId.kineticEditorial,
      );
      await service.saveCustomPreset(first);
      await service.saveCustomPreset(
        first.copyWith(motionLevel: MotionLevel.showcase),
      );

      final presets = await service.loadCustomPresets();
      expect(presets, hasLength(1));
      expect(presets.single.motionLevel, MotionLevel.showcase);

      await service.deleteCustomPreset('冷色档案');
      expect(await service.loadCustomPresets(), isEmpty);
    });

    test(
      'world snapshot keeps presentation and remaps visual assets',
      () async {
        final projectId = await database.createProject(name: '带图片的世界');
        final entities = await database.watchEntities(projectId).first;
        final ownerId = entities.isEmpty
            ? await _createEntity(database, projectId)
            : entities.first.id;
        final attachmentId = await AttachmentService(database).add(
          projectId: projectId,
          fileName: 'portrait.png',
          mediaType: 'image/png',
          bytes: Uint8List.fromList(const [1, 2, 3, 4]),
          ownerKind: AttachmentOwnerKind.entity,
          ownerId: ownerId,
        );
        await service.saveProjectProfile(
          projectId: projectId,
          profile: AppearanceProfile.defaults.copyWith(
            themeId: WorldWeaverThemeId.midnightChronicle,
          ),
        );
        await database.saveVisualAssetBinding(
          VisualAssetBindingRecordsCompanion.insert(
            id: 'portrait-binding',
            projectId: projectId,
            ownerKind: AttachmentOwnerKind.entity.name,
            ownerId: Value(ownerId),
            slot: VisualAssetSlot.portrait.name,
            sourceAttachmentId: attachmentId,
            cropJson: Value(
              jsonEncode(const VisualAssetPresentation().toJson()),
            ),
            updatedAt: DateTime.utc(2026, 8, 5),
          ),
        );

        final snapshot = await database.exportProjectSnapshot(projectId);
        final importedId = await database.importProjectSnapshot(snapshot);
        final importedPresentation = await database.loadProjectPresentation(
          importedId,
        );
        final importedBindings = await database.loadVisualAssetBindings(
          importedId,
        );

        expect(importedPresentation?.followsGlobal, isFalse);
        expect(
          AppearanceProfile.fromJson(
            jsonDecode(importedPresentation!.profileJson)
                as Map<String, Object?>,
          ).themeId,
          WorldWeaverThemeId.midnightChronicle,
        );
        expect(importedBindings, hasLength(1));
        expect(importedBindings.single.projectId, importedId);
        expect(importedBindings.single.ownerId, isNot(ownerId));
        expect(importedBindings.single.sourceAttachmentId, isNot(attachmentId));
        expect(
          await database.findAttachment(
            importedBindings.single.sourceAttachmentId,
          ),
          isNotNull,
        );
      },
    );

    test('schema v12 upgrade creates appearance and visual tables', () async {
      await database.close();
      final directory = await Directory.systemTemp.createTemp(
        'world-weaver-appearance-migration-',
      );
      addTearDown(() async {
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      });
      final file = File(p.join(directory.path, 'world-weaver.sqlite'));
      final source = AppDatabase(NativeDatabase(file));
      final projectId = await source.createProject(name: '旧版视觉世界');
      await source.customStatement('DROP TABLE app_preference_records');
      await source.customStatement('DROP TABLE project_presentation_records');
      await source.customStatement('DROP TABLE visual_asset_binding_records');
      await source.customStatement('PRAGMA user_version = 12');
      await source.close();

      database = AppDatabase(NativeDatabase(file));
      service = AppearanceService(database);
      addTearDown(() async {
        await database.close();
        database = AppDatabase(NativeDatabase.memory());
        service = AppearanceService(database);
      });
      await service.saveGlobalProfile(
        AppearanceProfile.defaults.copyWith(
          themeId: WorldWeaverThemeId.atlasParchment,
        ),
      );
      await service.saveProjectProfile(
        projectId: projectId,
        profile: AppearanceProfile.defaults,
      );

      expect(
        (await service.loadGlobalProfile()).themeId,
        WorldWeaverThemeId.atlasParchment,
      );
      expect(await database.loadProjectPresentation(projectId), isNotNull);
      expect(
        await database.loadSchemaMigrationHistory(),
        containsPair(13, 'appearance-profiles-and-visual-assets'),
      );
    });
  });
}

Future<String> _createEntity(AppDatabase database, String projectId) async {
  final type = (await database.watchEntityTypes(projectId).first).first;
  const entityId = 'appearance-test-entity';
  await database.saveEntity(
    WorldEntity(
      id: entityId,
      projectId: projectId,
      typeId: type.id,
      name: '角色',
      summary: '',
      values: const {},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.human),
    ),
  );
  return entityId;
}
