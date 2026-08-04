import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/entity_dossier_projection.dart';
import 'package:world_weaver/src/data/reader_projection.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/workspace/entity_dossier_scenes.dart';
import 'package:world_weaver/src/ui/world_weaver_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'capture all four entity dossier compositions with equal actions',
    (tester) async {
      await _loadGoldenCjkFont();
      final fixture = _buildFixture();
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
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(
                profile,
                WorldWeaverThemeFactory.nativeBrightness(themeId),
              ),
              home: WorldWeaverThemeScope(
                profile: profile,
                child: Center(
                  child: EntityDossierScene(
                    projection: fixture.projection,
                    entity: fixture.entity,
                    portrait: fixture.portrait,
                    portraitBinding: fixture.binding,
                    factionNames: const ['叶冠议会', '王室改革派'],
                    stateValues: const {'身份': '瓦洛里亚女王', '民众支持': 63, '政治稳定': 72},
                    onClose: () {},
                    onAction: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          final context = tester.element(find.byType(MaterialApp));
          await tester.runAsync(() async {
            await Future.wait([
              precacheImage(
                const AssetImage('assets/themes/atlas-world-map.png'),
                context,
              ),
              precacheImage(
                const AssetImage('assets/themes/illuminated-codex-spread.png'),
                context,
              ),
              precacheImage(MemoryImage(fixture.portrait.content), context),
            ]);
          });
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), null);
          for (final action in const [
            'visual',
            'model',
            'edit',
            'enrich',
            'delete',
          ]) {
            expect(
              find.byKey(ValueKey('entity-dossier-action-$action')),
              findsOneWidget,
            );
          }
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/${themeId.name}_entity_dossier_${target.name}.png',
            ),
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 1));
        }
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

({
  EntityDossierProjection projection,
  WorldEntity entity,
  AttachmentRecord portrait,
  VisualAssetBindingRecord binding,
})
_buildFixture() {
  final bytes = File('test/fixtures/valoria-ruler.png').readAsBytesSync();
  final now = DateTime.utc(2026, 8, 5);
  final portrait = AttachmentRecord(
    id: 'portrait',
    projectId: 'valoria-world',
    ownerKind: AttachmentOwnerKind.entity.name,
    ownerId: 'valoria-ruler',
    fileName: 'valoria-ruler.png',
    mediaType: 'image/png',
    byteLength: bytes.length,
    sha256: 'golden-fixture',
    content: bytes,
    createdAt: now,
  );
  final binding = VisualAssetBindingRecord(
    id: 'portrait-binding',
    projectId: 'valoria-world',
    ownerKind: AttachmentOwnerKind.entity.name,
    ownerId: 'valoria-ruler',
    slot: VisualAssetSlot.portrait.name,
    sourceAttachmentId: portrait.id,
    cropJson: jsonEncode(
      const VisualAssetPresentation(
        cropLeft: 0.04,
        cropWidth: 0.92,
        focalX: 0.56,
        focalY: 0.34,
      ).toJson(),
    ),
    treatmentJson: '{}',
    disclosureJson: '{}',
    themeOverridesJson: '{}',
    updatedAt: now,
  );
  final entity = WorldEntity(
    id: 'valoria-ruler',
    projectId: 'valoria-world',
    typeId: 'government',
    name: '艾蕾娅·林冠',
    summary: '瓦洛里亚女王，在位二十三年，以平衡传统贵族与城市改革派维系王国稳定。',
    seat: const AgentSeat(mode: ControllerMode.human),
    values: const {
      '目标': '巩固王权，平衡贵族与教会的权力',
      '综合国力': 72,
      '经济实力': 61,
      '军事势力': 54,
      '民众支持': 63,
    },
    tags: const {'统治者', '改革派'},
  );
  final relations = [
    const EntityDossierRelation(
      id: 'relation-1',
      otherEntityId: 'minister',
      otherName: '海伦·瓦西亚斯',
      type: '支持',
      outgoing: true,
      values: {'strength': 74},
    ),
    const EntityDossierRelation(
      id: 'relation-2',
      otherEntityId: 'general',
      otherName: '雷纳德·杜蒙',
      type: '观察',
      outgoing: true,
      values: {'strength': 48},
    ),
    const EntityDossierRelation(
      id: 'relation-3',
      otherEntityId: 'church',
      otherName: '圣冠教会',
      type: '紧张',
      outgoing: true,
      values: {'strength': -35},
    ),
    const EntityDossierRelation(
      id: 'relation-4',
      otherEntityId: 'league',
      otherName: '北境贵族联盟',
      type: '反对',
      outgoing: true,
      values: {'strength': -61},
    ),
  ];
  final events = [
    for (var i = 0; i < 5; i++)
      WorldEventRecord(
        id: 'event-$i',
        projectId: 'valoria-world',
        branchId: 'main',
        sequence: 14 + i,
        eventType: 'world.state.changed',
        actorId: entity.id,
        truePayloadJson: '{}',
        publicNarrative: const [
          '贵族联盟要求限制王权。',
          '城市商会宣布支持林冠改革。',
          '边境屯兵升级，军部保持中立。',
          '秘密谈判破裂，教会公开质疑改革。',
          '民众支持上升，王室议会进入表决。',
        ][i],
        perceptionDeltasJson: '{}',
        createdAt: DateTime.utc(1952, 6, 13 + i),
      ),
  ];
  final projection = EntityDossierProjection(
    entityId: entity.id,
    name: entity.name,
    typeName: '国家统治者',
    summary: entity.summary,
    branchName: '林冠之路（主线）',
    worldTime: '1952.06.17',
    tags: entity.tags,
    fields: const [
      EntityDossierField(
        key: 'power',
        label: '综合国力',
        value: 72,
        disclosure: DisclosureTier.public,
      ),
      EntityDossierField(
        key: 'economy',
        label: '经济实力',
        value: 61,
        disclosure: DisclosureTier.public,
      ),
      EntityDossierField(
        key: 'opposition',
        label: '反对势力',
        value: '活跃',
        disclosure: DisclosureTier.secret,
      ),
      EntityDossierField(
        key: 'leak',
        label: '谍报渗透',
        value: '风险中',
        disclosure: DisclosureTier.creatorOnly,
      ),
    ],
    currentGoals: const ['巩固王权，平衡贵族与教会的权力'],
    metrics: const {'综合国力': 72, '经济实力': 61, '军事势力': 54, '民众支持': 63},
    relations: relations,
    recentEvents: events.reversed.toList(growable: false),
    mapReferences: const [
      EntityDossierMapReference(
        mapId: 'valoria-map',
        mapName: '瓦洛里亚大陆政治地图',
        featureId: 'capital',
        featureLabel: '林冠王都',
      ),
    ],
    visualAssets: [binding],
    lens: const ReaderLens.omniscient(),
  );
  return (
    projection: projection,
    entity: entity,
    portrait: portrait,
    binding: binding,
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
  final iconFile = candidates.map(File.new).where((file) => file.existsSync()).firstOrNull;
  if (iconFile == null) return;
  final bytes = iconFile.readAsBytesSync();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();
}
