import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/timeline_page.dart';

void main() {
  testWidgets('story timeline hides audit noise behind the system log', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '时间线世界');
    final project = (await database.findProject(projectId))!;

    await database.appendEvent(
      SimulationEvent(
        id: 'audit-entity',
        projectId: projectId,
        branchId: project.currentBranchId,
        sequence: 0,
        type: 'entity.created',
        truePayload: const {'entityName': '审计用政权'},
        publicNarrative: '',
        perceptionDeltas: const {},
        createdAt: DateTime.utc(2026, 7, 1),
      ),
    );
    await database.appendEvent(
      SimulationEvent(
        id: 'story-turn',
        projectId: projectId,
        branchId: project.currentBranchId,
        sequence: 0,
        type: 'strategic.turn.committed',
        truePayload: const {
          'title': '边境危机',
          'worldTime': {'step': 2, 'unit': '月'},
          'actions': <Object?>[],
        },
        publicNarrative: '停火协议在清晨生效，边境部队开始后撤。',
        perceptionDeltas: const {},
        createdAt: DateTime.utc(2026, 7, 2),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(home: TimelinePage(projectId: projectId)),
      ),
    );
    for (var index = 0; index < 6; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('剧情时间线'), findsOneWidget);
    expect(find.text('边境危机'), findsOneWidget);
    expect(find.text('停火协议在清晨生效，边境部队开始后撤。'), findsOneWidget);
    expect(find.text('世界时间 · 第 2 月'), findsOneWidget);
    expect(find.text('创建实体'), findsNothing);
    expect(find.textContaining('审计用政权'), findsNothing);

    await tester.tap(find.text('系统记录'));
    await tester.pumpAndSettle();

    expect(find.text('系统记录与历史分支'), findsOneWidget);
    expect(find.text('创建实体'), findsOneWidget);
    expect(find.textContaining('审计用政权'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
