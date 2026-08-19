import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/app.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/provider_profile_secrets.dart';
import 'package:world_weaver/src/models/structured_reasoning.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/project_home_screen.dart';
import 'package:world_weaver/src/ui/workspace_guided_tour.dart';
import 'package:world_weaver/src/ui/workspace/workspace_screen.dart';

void main() {
  testWidgets('shows the local-first project home', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const WorldWeaverApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('世界织机'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);
    expect(find.text('新建空白世界'), findsOneWidget);
    expect(find.text('三步开始'), findsOneWidget);
    expect(find.text('创建第一个世界'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == '第 1 步，写下一句话。先创建空白世界；题材、时代和尺度都不受限制。',
      ),
      findsOneWidget,
    );
    for (final label in const ['设置', '新建空白世界', '导入 .worldsim', '创建第一个世界']) {
      final target = find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      );
      expect(target, findsOneWidget);
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    }

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('全局设置'), findsOneWidget);
    expect(find.text('重新开始教程'), findsOneWidget);
    expect(find.text('模型服务'), findsOneWidget);
    expect(find.textContaining('尚未添加模型服务'), findsOneWidget);
    expect(find.textContaining('密钥不会进入世界数据库'), findsOneWidget);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'deleting a world requires two confirmations and its exact name',
    (tester) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final projectId = await database.createProject(name: '要删除的世界');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: const MaterialApp(home: ProjectHomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('更多世界操作'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除世界'));
      await tester.pumpAndSettle();
      expect(find.text('删除“要删除的世界”？'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(await database.findProject(projectId), isNotNull);

      await tester.tap(find.byTooltip('更多世界操作'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除世界'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('继续删除'));
      await tester.pumpAndSettle();
      expect(find.text('最后确认'), findsOneWidget);

      FilledButton deleteButton() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '永久删除'),
      );

      expect(deleteButton().onPressed, isNull);
      await tester.enterText(find.byType(TextField), '写错的名称');
      await tester.pump();
      expect(deleteButton().onPressed, isNull);
      await tester.enterText(find.byType(TextField), '要删除的世界');
      await tester.pump();
      expect(deleteButton().onPressed, isNotNull);
      await tester.tap(find.widgetWithText(FilledButton, '永久删除'));
      await tester.pumpAndSettle();

      expect(await database.findProject(projectId), isNull);
      expect(find.text('要删除的世界'), findsNothing);
      expect(find.textContaining('已从本机删除'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );

  testWidgets('complete tutorial can be reopened from settings', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.createProject(name: '设置教程世界');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const WorldWeaverApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('重新开始教程'));
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(WorkspaceGuidedTour), findsOneWidget);
    expect(find.text('先看清这几个入口'), findsOneWidget);
    expect(find.text('工作台地图'), findsOneWidget);

    await tester.tap(find.text('下一步'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('世界志保存已经确认的设定'), findsOneWidget);

    await tester.tap(find.byTooltip('退出教程').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(WorkspaceGuidedTour), findsNothing);
    expect(find.text('设置教程世界'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('tutorial completes across all pages at mobile width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '教程世界');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: WorkspaceScreen(projectId: projectId, startTutorial: true),
        ),
      ),
    );
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(WorkspaceGuidedTour), findsOneWidget);
    for (final title in const [
      '世界志保存已经确认的设定',
      'AI 先写草稿，你来决定要不要用',
      '角色和政权都在这里',
      '关系图表示行动者之间的联系',
      '阵营单独管理，也可以分层',
      '从这里创建场景或推进回合',
      '发生过的事按顺序记在这里',
      '在这里分配人类或 AI 控制',
    ]) {
      await tester.tap(find.widgetWithText(FilledButton, '下一步'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(title), findsOneWidget);
      final layoutException = tester.takeException();
      expect(
        layoutException,
        isNull,
        reason:
            '$title\n'
            '${layoutException is FlutterError ? layoutException.toStringDeep() : layoutException?.toString()}',
      );
    }

    await tester.tap(find.widgetWithText(FilledButton, '完成教程'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(WorkspaceGuidedTour), findsNothing);
    expect(find.text('世界志'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('home settings stores provider secrets outside the database', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final credentials = MemoryCredentialStore();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          credentialStoreProvider.overrideWithValue(credentials),
        ],
        child: const WorldWeaverApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加模型服务'));
    await tester.pumpAndSettle();

    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    await tester.enterText(field('默认模型或接入点 ID'), 'test-model');
    await tester.enterText(field('API 密钥'), 'test-api-key');
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );

    final profiles = (await tester.runAsync(
      () => database.watchProviderProfiles().first,
    ))!;
    expect(profiles, hasLength(1));
    expect(profiles.single.defaultModel, 'test-model');
    expect(profiles.single.credentialAlias, isNotNull);
    expect(profiles.single.settingsJson, isNot(contains('test-api-key')));
    expect(
      structuredReasoningStrategyFromSettings(
        decodeProviderSettings(profiles.single.settingsJson),
      ),
      StructuredReasoningStrategy.automatic,
    );
    expect(
      await credentials.read(profiles.single.credentialAlias!),
      'test-api-key',
    );
    expect(find.textContaining('OpenAI · test-model'), findsOneWidget);

    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('生成策略').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('OpenAI 的生成策略'), findsOneWidget);
    await tester.tap(find.text('自动（推荐）').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('深度规划').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    final updatedProfile = await database.findProviderProfile(
      profiles.single.id,
    );
    expect(
      structuredReasoningStrategyFromSettings(
        decodeProviderSettings(updatedProfile!.settingsJson),
      ),
      StructuredReasoningStrategy.deliberate,
    );

    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除模型服务'));
    await tester.pumpAndSettle();
    expect(find.textContaining('删除“OpenAI”'), findsOneWidget);
    expect(await database.findProviderProfile(profiles.single.id), isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, '删除模型服务'));
    await tester.pumpAndSettle();
    expect(await database.findProviderProfile(profiles.single.id), isNull);
    expect(await credentials.read(profiles.single.credentialAlias!), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  test('light and dark themes meet normal-text contrast', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final colors = theme.colorScheme;
      expect(
        _contrastRatio(colors.primary, colors.onPrimary),
        greaterThan(4.5),
      );
      expect(_contrastRatio(colors.primary, colors.surface), greaterThan(4.5));
      expect(
        _contrastRatio(colors.onSurface, colors.surface),
        greaterThan(4.5),
      );
    }
  });

  testWidgets('home reflows at 200 percent text and supports keyboard entry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const ProjectHomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final layoutException = tester.takeException();
    expect(
      layoutException,
      isNull,
      reason: layoutException is FlutterError
          ? layoutException.toStringDeep()
          : layoutException?.toString(),
    );
    for (
      var index = 0;
      index < 4 && find.text('创建第一个世界').evaluate().isEmpty;
      index++
    ) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pump();
    }
    expect(find.text('创建第一个世界'), findsOneWidget);
    expect(find.text('开始推演'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(FocusManager.instance.primaryFocus, isNotNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('keyboard opens create flow and empty name shows an error', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const WorldWeaverApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('创建空白世界'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '创建世界'));
    await tester.pump();
    expect(find.text('请输入世界名称'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('workspace remains usable at mobile width and 200 percent text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '大字世界');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: WorkspaceScreen(projectId: projectId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final workspaceLayoutException = tester.takeException();
    expect(
      workspaceLayoutException,
      isNull,
      reason: workspaceLayoutException is FlutterError
          ? workspaceLayoutException.toStringDeep()
          : workspaceLayoutException?.toString(),
    );
    expect(find.text('大字世界'), findsOneWidget);
    expect(find.text('世界'), findsWidgets);
    expect(find.text('下一步：建立第一个行动者'), findsOneWidget);
    expect(find.byTooltip('返回项目列表'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('tablet dark layout uses the wide workspace without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '平板深色世界');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: WorkspaceScreen(projectId: projectId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final layoutException = tester.takeException();
    expect(
      layoutException,
      isNull,
      reason: layoutException is FlutterError
          ? layoutException.toStringDeep()
          : layoutException?.toString(),
    );
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('平板深色世界'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
