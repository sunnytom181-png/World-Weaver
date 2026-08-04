import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/appearance_workshop.dart';
import 'package:world_weaver/src/ui/workspace/map_page.dart';
import 'package:world_weaver/src/ui/workspace/workspace_feature_scene.dart';
import 'package:world_weaver/src/ui/world_weaver_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'all themes preserve feature actions and expose distinct scenes',
    (tester) async {
      var actions = 0;
      for (final themeId in WorldWeaverThemeId.values) {
        final profile = AppearanceProfile(
          themeId: themeId,
          motionLevel: MotionLevel.off,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(
              profile,
              WorldWeaverThemeFactory.nativeBrightness(themeId),
            ),
            home: WorldWeaverThemeScope(
              profile: profile,
              child: WWWorkspaceFeatureScene(
                kind: WorkspaceFeatureKind.graph,
                title: '活世界图谱',
                subtitle: '关系、认知、因果与家族使用同一批世界事实。',
                actions: [
                  TextButton(
                    key: const ValueKey('stable-feature-action'),
                    onPressed: () => actions += 1,
                    child: const Text('查看因果'),
                  ),
                ],
                child: const Center(child: Text('GRAPH CORE')),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          find.byKey(ValueKey('feature-scene-${themeId.name}-graph')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('stable-feature-action')));
        expect(actions, themeId.index + 1);
      }
    },
  );

  testWidgets('map viewport survives theme recomposition', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final projectId = await _createMapFixture(database);

    Future<void> pump(AppearanceProfile profile) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            theme: AppTheme.build(
              profile,
              WorldWeaverThemeFactory.nativeBrightness(profile.themeId),
            ),
            home: WorldWeaverThemeScope(
              profile: profile,
              child: MapPage(projectId: projectId),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }

    await pump(
      const AppearanceProfile(
        themeId: WorldWeaverThemeId.atlasParchment,
        motionLevel: MotionLevel.off,
      ),
    );
    final before = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    final controller = before.transformationController!;
    controller.value = Matrix4.identity()
      ..translateByDouble(42, 18, 0, 1)
      ..scaleByDouble(1.4, 1.4, 1, 1);
    final expected = List<double>.of(controller.value.storage);

    await pump(
      const AppearanceProfile(
        themeId: WorldWeaverThemeId.midnightChronicle,
        motionLevel: MotionLevel.off,
      ),
    );
    final after = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(identical(after.transformationController, controller), isTrue);
    expect(after.transformationController!.value.storage, expected);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await database.close();
  });

  testWidgets(
    'capture themed interactive map on desktop and mobile',
    (tester) async {
      await _loadGoldenFonts();
      final database = AppDatabase(NativeDatabase.memory());
      final projectId = await _createMapFixture(database);
      final selectedTheme = Platform.environment['WW_GOLDEN_THEME'];
      final selectedTarget = Platform.environment['WW_GOLDEN_TARGET'];

      // Warm the attachment stream once so the first desktop capture represents
      // the loaded workspace rather than its one-frame database subscription.
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      const warmProfile = AppearanceProfile(
        themeId: WorldWeaverThemeId.atlasParchment,
        motionLevel: MotionLevel.off,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            theme: AppTheme.build(
              warmProfile,
              WorldWeaverThemeFactory.nativeBrightness(warmProfile.themeId),
            ),
            home: const WorldWeaverThemeScope(
              profile: warmProfile,
              child: SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            theme: AppTheme.build(
              warmProfile,
              WorldWeaverThemeFactory.nativeBrightness(warmProfile.themeId),
            ),
            home: WorldWeaverThemeScope(
              profile: warmProfile,
              child: MapPage(projectId: projectId),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));

      for (final themeId in WorldWeaverThemeId.values.where(
        (value) => selectedTheme == null || value.name == selectedTheme,
      )) {
        for (final target
            in const [
              (name: 'desktop', size: Size(1440, 900)),
              (name: 'mobile', size: Size(412, 915)),
            ].where(
              (value) => selectedTarget == null || value.name == selectedTarget,
            )) {
          tester.view.physicalSize = target.size;
          tester.view.devicePixelRatio = 1;
          final profile = AppearanceProfile(
            themeId: themeId,
            motionLevel: MotionLevel.off,
          );
          await tester.pumpWidget(
            ProviderScope(
              overrides: [databaseProvider.overrideWithValue(database)],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.build(
                  profile,
                  WorldWeaverThemeFactory.nativeBrightness(themeId),
                ),
                home: WorldWeaverThemeScope(
                  profile: profile,
                  child: MapPage(projectId: projectId),
                ),
              ),
            ),
          );
          await tester.pump();
          final imageContext = tester.element(find.byType(MaterialApp));
          await tester.runAsync(() async {
            await Future.wait([
              precacheImage(
                const AssetImage('assets/themes/atlas-world-map.png'),
                imageContext,
              ),
              precacheImage(
                const AssetImage('assets/themes/illuminated-codex-spread.png'),
                imageContext,
              ),
            ]);
            await Future<void>.delayed(const Duration(milliseconds: 40));
          });
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pumpAndSettle(const Duration(milliseconds: 50));
          expect(tester.takeException(), null);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/${themeId.name}_interactive_map_${target.name}.png',
            ),
          );
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await database.close();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  testWidgets('capture the composition-aware theme workshop', (tester) async {
    await _loadGoldenFonts();
    final database = AppDatabase(NativeDatabase.memory());
    final projectId = await database.createProject(
      name: '瓦洛里亚王国',
      description: '主题工坊视觉测试。',
      gameType: GameType.strategy,
    );
    const profile = AppearanceProfile(
      themeId: WorldWeaverThemeId.kineticEditorial,
      motionLevel: MotionLevel.off,
    );
    for (final target in const [
      (name: 'desktop', size: Size(1440, 900)),
      (name: 'mobile', size: Size(412, 915)),
    ]) {
      tester.view.physicalSize = target.size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            theme: AppTheme.build(
              profile,
              WorldWeaverThemeFactory.nativeBrightness(profile.themeId),
            ),
            home: WorldWeaverThemeScope(
              profile: profile,
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppearanceWorkshopSummary(projectId: projectId),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(find.text('打开主题工坊'));
      await tester.pumpAndSettle(const Duration(milliseconds: 40));
      expect(tester.takeException(), null);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/theme_workshop_${target.name}.png'),
      );
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle(const Duration(milliseconds: 40));
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await database.close();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<String> _createMapFixture(AppDatabase database) async {
  final projectId = await database.createProject(
    name: '瓦洛里亚王国',
    description: '边境、城市与秘密路线正在同一张地图上演化。',
    gameType: GameType.strategy,
  );
  await database.saveEntityType(
    EntityTypeDefinition(
      id: 'map-actor',
      projectId: projectId,
      name: '人物与政权',
      icon: 'account_balance',
      fields: const [],
    ),
  );
  for (final entity in const [
    ('valoria', '瓦洛里亚王国'),
    ('north-league', '北境贵族联盟'),
  ]) {
    await database.commitEntityChange(
      WorldEntity(
        id: entity.$1,
        projectId: projectId,
        typeId: 'map-actor',
        name: entity.$2,
        summary: '地图视角测试实体',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.aiAssist),
      ),
      eventType: 'entity.created',
    );
  }
  final attachmentId = await AttachmentService(database).add(
    projectId: projectId,
    fileName: 'valoria-map.png',
    mediaType: 'image/png',
    bytes: File('assets/themes/atlas-world-map.png').readAsBytesSync(),
    ownerKind: AttachmentOwnerKind.project,
  );
  final mapId = await database.createWorldMap(
    projectId: projectId,
    name: '瓦洛里亚政治地图',
    baseAttachmentId: attachmentId,
  );
  // createWorldMap already provisions the editable default layer. The golden
  // focuses on the themed workspace composition; feature editing is covered by
  // the map store tests.
  assert(mapId.isNotEmpty);
  return projectId;
}

Future<void> _loadGoldenFonts() async {
  final cjk = File(r'C:\Windows\Fonts\msyh.ttc');
  if (cjk.existsSync()) {
    final bytes = cjk.readAsBytesSync();
    Future<ByteData> data() async => ByteData.view(bytes.buffer);
    for (final family in const [
      'Microsoft YaHei UI',
      'Microsoft YaHei',
      'SimSun',
      'sans-serif',
      'serif',
    ]) {
      await (FontLoader(family)..addFont(data())).load();
    }
  }
  final iconFile = File(
    r'E:\CodexData\world-weaver\toolchains\flutter-3.44.8\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
  );
  if (iconFile.existsSync()) {
    final bytes = iconFile.readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}
