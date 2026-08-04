import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/attachment_service.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/themed_surfaces.dart';
import 'package:world_weaver/src/ui/workspace/world_home_page.dart';
import 'package:world_weaver/src/ui/world_weaver_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'capture all four world-home compositions',
    (tester) async {
      await _loadGoldenCjkFont();
      final database = AppDatabase(NativeDatabase.memory());
      final projectId = await _createValoriaFixture(database);
      final selectedTheme = Platform.environment['WW_GOLDEN_THEME'];
      final selectedTarget = Platform.environment['WW_GOLDEN_TARGET'];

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
                  child: WWThemedBackdrop(
                    child: WorldHomePage(
                      projectId: projectId,
                      onNavigate: (_) {},
                      onOpenCreateTab: (_) {},
                      onUseAdvancedMode: () {},
                    ),
                  ),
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
              precacheImage(
                MemoryImage(
                  File('test/fixtures/valoria-ruler.png').readAsBytesSync(),
                ),
                imageContext,
              ),
              precacheImage(
                MemoryImage(
                  File('test/fixtures/valoria-emblem.png').readAsBytesSync(),
                ),
                imageContext,
              ),
              precacheImage(
                MemoryImage(
                  File('assets/themes/atlas-world-map.png').readAsBytesSync(),
                ),
                imageContext,
              ),
            ]);
          });
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), null);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/${themeId.name}_world_home_${target.name}.png',
            ),
          );
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 1));
      await database.close();
      await tester.pump(const Duration(milliseconds: 1));
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

Future<void> _loadGoldenCjkFont() async {
  final fontFile = File(r'C:\Windows\Fonts\msyh.ttc');
  if (!fontFile.existsSync()) return;
  final bytes = fontFile.readAsBytesSync();
  Future<ByteData> fontData() async => ByteData.view(bytes.buffer);
  for (final family in const [
    'Microsoft YaHei UI',
    'Microsoft YaHei',
    'SimSun',
    'sans-serif',
    'serif',
  ]) {
    await (FontLoader(family)..addFont(fontData())).load();
  }
  await _loadMaterialIcons();
}

Future<void> _loadMaterialIcons() async {
  final candidates = <String>[
    if (Platform.environment['FLUTTER_ROOT'] case final root?)
      '$root\\bin\\cache\\artifacts\\material_fonts\\MaterialIcons-Regular.otf',
    r'E:\CodexData\world-weaver\toolchains\flutter-3.44.8\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
  ];
  final iconFile = candidates
      .map(File.new)
      .where((file) => file.existsSync())
      .firstOrNull;
  if (iconFile == null) return;
  final bytes = iconFile.readAsBytesSync();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
}

Future<String> _createValoriaFixture(AppDatabase database) async {
  final projectId = await database.createProject(
    name: '瓦洛里亚王国',
    description: '根系深藏，叶冠向光。一个在传统、改革与边境危机之间持续演化的大陆强国。',
    gameType: GameType.strategy,
  );
  final project = await database.findProject(projectId);
  final branchId = project!.currentBranchId;
  await database.saveEntityType(
    EntityTypeDefinition(
      id: 'government',
      projectId: projectId,
      name: '国家与人物',
      icon: 'account_balance',
      fields: const [],
    ),
  );
  final entities = <WorldEntity>[
    WorldEntity(
      id: 'valoria',
      projectId: projectId,
      typeId: 'government',
      name: '艾蕾娅·林冠',
      summary: '瓦洛里亚女王，在位二十三年，以平衡传统贵族与城市改革派维系王国稳定。',
      values: const {'综合国力': 72, '经济实力': 61, '军事实力': 54, '民众支持': 63},
      tags: const {'统治者', '主线'},
      seat: const AgentSeat(mode: ControllerMode.aiAssist),
    ),
    WorldEntity(
      id: 'chancellor',
      projectId: projectId,
      typeId: 'government',
      name: '海伦·瓦西里斯',
      summary: '主张加速财政改革的大法官。',
      values: const {'影响力': 68},
      tags: const {'改革派'},
      seat: const AgentSeat(mode: ControllerMode.aiAssist),
    ),
    WorldEntity(
      id: 'marshal',
      projectId: projectId,
      typeId: 'government',
      name: '雷纳德·杜蒙',
      summary: '谨慎而强硬的陆军元帅。',
      values: const {'影响力': 57},
      tags: const {'军方'},
      seat: const AgentSeat(mode: ControllerMode.aiAssist),
    ),
    WorldEntity(
      id: 'church',
      projectId: projectId,
      typeId: 'government',
      name: '圣冠教会',
      summary: '传统秩序的守护者。',
      values: const {'影响力': 71},
      tags: const {'宗教'},
      seat: const AgentSeat(mode: ControllerMode.aiAssist),
    ),
    WorldEntity(
      id: 'league',
      projectId: projectId,
      typeId: 'government',
      name: '北境贵族联盟',
      summary: '反对税制改革的边境贵族集团。',
      values: const {'影响力': 66},
      tags: const {'贵族'},
      seat: const AgentSeat(mode: ControllerMode.aiAssist),
    ),
  ];
  for (final entity in entities) {
    await database.commitEntityChange(entity, eventType: 'entity.created');
  }
  for (final relation in const [
    ('rel-1', 'chancellor', '盟友支持'),
    ('rel-2', 'marshal', '谨慎支持'),
    ('rel-3', 'church', '政治紧张'),
    ('rel-4', 'league', '公开反对'),
  ]) {
    await database.commitRelation(
      RelationEdge(
        id: relation.$1,
        projectId: projectId,
        sourceId: 'valoria',
        targetId: relation.$2,
        type: relation.$3,
      ),
    );
  }
  for (final event in const [
    '财政改革提案获得城市议会支持',
    '王室税令引发北境贵族公开反对',
    '教会发布谴责声明，要求限制王权',
    '贵族联盟动摇，军方保持中立',
    '城市商会宣布支持林冠改革',
  ]) {
    await database.appendEvent(
      SimulationEvent(
        id: 'event-${event.hashCode}',
        projectId: projectId,
        branchId: branchId,
        sequence: 0,
        type: 'world.state.changed',
        actorId: 'valoria',
        truePayload: const {},
        publicNarrative: event,
        perceptionDeltas: const {},
        createdAt: DateTime.utc(1952, 6, 17),
      ),
    );
  }

  final attachmentService = AttachmentService(database);
  final mapAttachmentId = await attachmentService.add(
    projectId: projectId,
    fileName: 'valoria-map.png',
    mediaType: 'image/png',
    bytes: File('assets/themes/atlas-world-map.png').readAsBytesSync(),
    ownerKind: AttachmentOwnerKind.project,
  );
  await database.createWorldMap(
    projectId: projectId,
    name: '瓦洛里亚大陆政治地图',
    baseAttachmentId: mapAttachmentId,
  );
  final portraitAttachmentId = await attachmentService.add(
    projectId: projectId,
    fileName: 'valoria-ruler.png',
    mediaType: 'image/png',
    bytes: File('test/fixtures/valoria-ruler.png').readAsBytesSync(),
    ownerKind: AttachmentOwnerKind.entity,
    ownerId: 'valoria',
  );
  final emblemAttachmentId = await attachmentService.add(
    projectId: projectId,
    fileName: 'valoria-emblem.png',
    mediaType: 'image/png',
    bytes: File('test/fixtures/valoria-emblem.png').readAsBytesSync(),
    ownerKind: AttachmentOwnerKind.entity,
    ownerId: 'valoria',
  );
  final now = DateTime.utc(2026, 8, 5);
  await database.saveVisualAssetBinding(
    VisualAssetBindingRecordsCompanion.insert(
      id: 'visual-portrait',
      projectId: projectId,
      ownerKind: AttachmentOwnerKind.entity.name,
      ownerId: const Value('valoria'),
      slot: VisualAssetSlot.portrait.name,
      sourceAttachmentId: portraitAttachmentId,
      cropJson: Value(
        jsonEncode(
          const VisualAssetPresentation(
            cropLeft: 0.08,
            cropWidth: 0.84,
            focalX: 0.58,
            focalY: 0.35,
          ).toJson(),
        ),
      ),
      updatedAt: now,
    ),
  );
  await database.saveVisualAssetBinding(
    VisualAssetBindingRecordsCompanion.insert(
      id: 'visual-emblem',
      projectId: projectId,
      ownerKind: AttachmentOwnerKind.entity.name,
      ownerId: const Value('valoria'),
      slot: VisualAssetSlot.emblem.name,
      sourceAttachmentId: emblemAttachmentId,
      cropJson: Value(jsonEncode(const VisualAssetPresentation().toJson())),
      updatedAt: now,
    ),
  );
  return projectId;
}
