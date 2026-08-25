import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/model_request_coordinator.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/social_page.dart';

void main() {
  testWidgets('formal negotiations are grouped into participant threads', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '协商世界');
    final project = (await database.findProject(projectId))!;
    final governmentType = (await database.loadEntityTypes(
      projectId,
    )).singleWhere((type) => type.name == '政权');
    for (final entry in const [('a', '甲国'), ('b', '乙国')]) {
      await database.saveEntity(
        WorldEntity(
          id: entry.$1,
          projectId: projectId,
          typeId: governmentType.id,
          name: entry.$2,
          summary: '',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.human),
        ),
      );
    }
    for (var index = 0; index < 3; index++) {
      final id = await database.createInteraction(
        projectId: projectId,
        branchId: project.currentBranchId,
        initiatorId: 'a',
        targetIds: const ['b'],
        kind: InteractionKind.trade,
        request: {'body': '第 ${index + 1} 次报价'},
        visibility: VisibilityLevel.restricted,
      );
      if (index < 2) {
        await database.respondToInteraction(
          interactionId: id,
          status: index == 0
              ? InteractionStatus.countered
              : InteractionStatus.rejected,
          response: {'body': index == 0 ? '要求提高报价' : '暂不接受'},
        );
      }
    }
    final requestCoordinator = ModelRequestCoordinator();
    addTearDown(requestCoordinator.dispose);
    final socialOperation = requestCoordinator.begin(
      'AI 场外闲聊',
      scopeKey: 'social-chat:$projectId',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          modelRequestCoordinatorProvider.overrideWithValue(requestCoordinator),
        ],
        child: MaterialApp(
          home: Scaffold(body: SocialPage(projectId: projectId)),
        ),
      ),
    );
    await _pumpFrames(tester);
    expect(
      find.text('AI 闲聊仍在后台生成，离开本页后返回也会继续显示状态。'),
      findsOneWidget,
    );
    socialOperation.complete();
    await _pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is Tab && widget.text == '正式协商',
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('甲国 ↔ 乙国'), findsOneWidget);
    expect(find.textContaining('3 轮往来'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
