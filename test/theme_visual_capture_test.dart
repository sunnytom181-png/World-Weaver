import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/appearance.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/themed_surfaces.dart';
import 'package:world_weaver/src/ui/workspace/world_home_page.dart';
import 'package:world_weaver/src/ui/world_weaver_theme.dart';

void main() {
  testWidgets(
    'capture kinetic editorial world home',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(
        name: '瓦洛里亚',
        gameType: GameType.strategy,
      );
      await database.saveEntityType(
        EntityTypeDefinition(
          id: 'government',
          projectId: projectId,
          name: '国家',
          icon: 'account_balance',
          fields: [],
        ),
      );
      await database.commitEntityChange(
        WorldEntity(
          id: 'valoria',
          projectId: projectId,
          typeId: 'government',
          name: '瓦洛里亚王国',
          summary: '处在改革与传统交锋中的大陆强国。',
          values: const {'综合国力': 72, '民众支持': 63},
          tags: const {'王国', '主线'},
          seat: const AgentSeat(mode: ControllerMode.aiAssist),
        ),
        eventType: 'entity.created',
      );

      const profile = AppearanceProfile(
        themeId: WorldWeaverThemeId.kineticEditorial,
        motionLevel: MotionLevel.off,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(profile, Brightness.light),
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
      await tester.pump(const Duration(milliseconds: 300));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/kinetic_world_home.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
    // Manual visual-regression capture; enable only when updating UI history.
    skip: true,
  );
}
