import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/app.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/project_home_screen.dart';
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
    for (final label in const ['新建空白世界', '导入 .worldsim', '创建第一个世界']) {
      final target = find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      );
      expect(target, findsOneWidget);
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    }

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
