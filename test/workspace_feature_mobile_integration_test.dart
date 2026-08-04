import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/workspace/living_graph_page.dart';
import 'package:world_weaver/src/ui/workspace/map_page.dart';
import 'package:world_weaver/src/ui/workspace/simulation_hub_page.dart';
import 'package:world_weaver/src/ui/workspace/social_page.dart';
import 'package:world_weaver/src/ui/workspace/workspace_feature_scene.dart';
import 'package:world_weaver/src/ui/workspace/writing_page.dart';
import 'package:world_weaver/src/ui/world_weaver_theme.dart';

void main() {
  testWidgets(
    'all feature workspaces remain usable at 412x915 in four themes',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      final database = AppDatabase(NativeDatabase.memory());
      final projectId = await _createFixture(database);

      final pages = <(WorkspaceFeatureKind, Widget Function())>[
        (WorkspaceFeatureKind.map, () => MapPage(projectId: projectId)),
        (
          WorkspaceFeatureKind.graph,
          () => LivingGraphPage(projectId: projectId),
        ),
        (
          WorkspaceFeatureKind.simulation,
          () => SimulationHubPage(
            projectId: projectId,
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
        (WorkspaceFeatureKind.writing, () => WritingPage(projectId: projectId)),
        (
          WorkspaceFeatureKind.communication,
          () => SocialPage(projectId: projectId),
        ),
      ];

      for (final themeId in WorldWeaverThemeId.values) {
        final profile = AppearanceProfile(
          themeId: themeId,
          motionLevel: MotionLevel.off,
        );
        for (final page in pages) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [databaseProvider.overrideWithValue(database)],
              child: MaterialApp(
                theme: AppTheme.build(
                  profile,
                  WorldWeaverThemeFactory.nativeBrightness(themeId),
                ),
                home: WorldWeaverThemeScope(profile: profile, child: page.$2()),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 30));
          expect(
            find.byKey(
              ValueKey('feature-scene-${themeId.name}-${page.$1.name}'),
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), null);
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
}

Future<String> _createFixture(AppDatabase database) async {
  final projectId = await database.createProject(
    name: '瓦洛里亚王国',
    description: '移动端四主题覆盖测试。',
    gameType: GameType.strategy,
  );
  await database.saveEntityType(
    EntityTypeDefinition(
      id: 'government',
      projectId: projectId,
      name: '国家与人物',
      icon: 'account_balance',
      fields: const [],
    ),
  );
  for (final item in const [('valoria', '瓦洛里亚王国'), ('league', '北境贵族联盟')]) {
    await database.commitEntityChange(
      WorldEntity(
        id: item.$1,
        projectId: projectId,
        typeId: 'government',
        name: item.$2,
        summary: '移动端场景测试角色',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.aiAssist),
      ),
      eventType: 'entity.created',
    );
  }
  return projectId;
}
