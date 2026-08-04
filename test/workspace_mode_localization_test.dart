import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/localization/app_locale.dart';
import 'package:world_weaver/src/localization/translations_en.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/project_home_screen.dart';
import 'package:world_weaver/src/ui/workspace/workspace_mode.dart';
import 'package:world_weaver/src/ui/workspace/workspace_screen.dart';

void main() {
  test(
    'workspace mode defaults preserve old projects and support new worlds',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      final legacyId = await database.createProject(name: '旧世界');
      final simpleId = await database.createProject(
        name: '新手世界',
        workspaceMode: WorkspaceMode.simple.name,
      );
      final englishId = await database.createProject(
        name: 'Harbor of Ash',
        workspaceMode: WorkspaceMode.simple.name,
        contentLanguage: 'en',
      );

      final legacy = await database.findProject(legacyId);
      final simple = await database.findProject(simpleId);
      final english = await database.findProject(englishId);
      final englishOverview = (await database.loadCanonDocuments(
        englishId,
      )).single;
      expect(WorkspaceMode.fromProject(legacy), WorkspaceMode.advanced);
      expect(WorkspaceMode.fromProject(simple), WorkspaceMode.simple);
      expect(decodeJsonMap(english!.settingsJson)['contentLanguage'], 'en');
      expect(englishOverview.title, 'World Overview');
      expect(englishOverview.body, contains('Start defining your world here.'));
    },
  );

  test('dynamic interface phrases translate without changing their values', () {
    expect(translateEnglish('第 1 步'), 'Step 1');
    expect(translateEnglish('1 份设定文档'), 'Lore documents: 1');
    expect(translateEnglish('还差 2 名行动者'), 'Actors still needed: 2');
    expect(
      translateEnglish('DeepSeek · model\n已启用'),
      'DeepSeek · model\nEnabled',
    );
    expect(translateEnglish('更新于 07月26日 15:15'), 'Updated 07月26日 15:15');
    expect(translateEnglish(r'输入 $1.2500 / 100万'), r'Input $1.2500 / 1M');
    expect(translateEnglish(r'输出 $3.5000 / 100万'), r'Output $3.5000 / 1M');
    expect(translateEnglish('世界脉搏'), 'World pulse');
    expect(translateEnglish('互动地图'), 'Interactive maps');
    expect(translateEnglish('写作空间'), 'Writing studio');
    expect(translateEnglish('认知'), 'Knowledge');
    expect(translateEnglish('事件 #12'), 'Event #12');
  });

  testWidgets('simple mode keeps one world and can reveal advanced tools', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: '轻量世界',
      description: '一座断电后的海港城。',
      workspaceMode: WorkspaceMode.simple.name,
    );
    final documentsBefore = await database.loadCanonDocuments(projectId);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(home: WorkspaceScreen(projectId: projectId)),
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('从这里开始'), findsWidgets);
    expect(find.text('三步建好第一个可玩的世界。每一步都可以先写一点，以后再慢慢补。'), findsOneWidget);
    expect(find.text('阵营与派系'), findsNothing);
    expect(find.text('时间线'), findsNothing);
    expect(find.text('控制'), findsNothing);

    await tester.tap(find.text('完整'));
    await _pumpFrames(tester);

    expect(find.text('世界志'), findsWidgets);
    expect(find.text('阵营与派系'), findsWidgets);
    expect(find.text('时间线'), findsWidgets);
    expect(find.text('控制'), findsWidgets);
    final project = await database.findProject(projectId);
    final documentsAfter = await database.loadCanonDocuments(projectId);
    expect(WorkspaceMode.fromProject(project), WorkspaceMode.advanced);
    expect(
      documentsAfter.map((document) => document.id),
      documentsBefore.map((document) => document.id),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('English covers the home, settings, and world creation flow', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: AppLocaleScope(
          language: AppLanguage.english,
          onLanguageChanged: (_) {},
          child: const MaterialApp(home: ProjectHomeScreen()),
        ),
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('World-Weaver'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('New blank world'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await _pumpFrames(tester);
    expect(find.text('Global settings'), findsOneWidget);
    expect(find.text('Interface language'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pumpFrames(tester);

    await tester.tap(find.text('New blank world'));
    await _pumpFrames(tester);
    expect(find.text('Create a blank world'), findsOneWidget);
    expect(find.text('World name'), findsOneWidget);
    expect(find.text('Simple mode'), findsOneWidget);
    expect(find.text('Advanced mode'), findsOneWidget);

    final visibleChinese = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? '')
        .where((text) => RegExp(r'[\u3400-\u9fff]').hasMatch(text))
        .toList(growable: false);
    expect(visibleChinese, isEmpty, reason: visibleChinese.join('\n'));

    await tester.tap(find.text('Cancel'));
    await _pumpFrames(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('English simple mode has no untranslated interface labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: 'Harbor of Ash',
      description: 'A stormbound city divided between three rival councils.',
      workspaceMode: WorkspaceMode.simple.name,
      contentLanguage: 'en',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: AppLocaleScope(
          language: AppLanguage.english,
          onLanguageChanged: (_) {},
          child: MaterialApp(home: WorkspaceScreen(projectId: projectId)),
        ),
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('Start from here'), findsWidgets);
    expect(find.text('Step 1'), findsOneWidget);
    expect(find.textContaining('Lore documents: 1'), findsOneWidget);
    final visibleChinese = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? '')
        .where((text) => RegExp(r'[\u3400-\u9fff]').hasMatch(text))
        .toList(growable: false);
    expect(visibleChinese, isEmpty, reason: visibleChinese.join('\n'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('English advanced workspace seeds English content and AI brief', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: 'Harbor of Ash',
      description: 'A stormbound city divided between three rival councils.',
      workspaceMode: WorkspaceMode.advanced.name,
      contentLanguage: 'en',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: AppLocaleScope(
          language: AppLanguage.english,
          onLanguageChanged: (_) {},
          child: MaterialApp(home: WorkspaceScreen(projectId: projectId)),
        ),
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('World Bible'), findsWidgets);
    expect(find.text('World Overview'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Please expand this world background, list its main conflicts, social '
      'order, and the questions I need to decide.',
    );
    final visibleChinese = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? '')
        .where((text) => RegExp(r'[\u3400-\u9fff]').hasMatch(text))
        .toList(growable: false);
    expect(visibleChinese, isEmpty, reason: visibleChinese.join('\n'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('English simulation guide has no untranslated interface labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(
      name: 'Harbor of Ash',
      description: 'Rival councils compete over the last open sea lane.',
      workspaceMode: WorkspaceMode.advanced.name,
      contentLanguage: 'en',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: AppLocaleScope(
          language: AppLanguage.english,
          onLanguageChanged: (_) {},
          child: MaterialApp(home: WorkspaceScreen(projectId: projectId)),
        ),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(find.byIcon(Icons.play_circle_outline).first);
    await _pumpFrames(tester);

    expect(find.text('Start turn'), findsOneWidget);
    expect(find.text('Collect actions'), findsOneWidget);
    expect(find.text('Host adjudication'), findsOneWidget);
    expect(find.text('① Start a new turn'), findsOneWidget);
    expect(find.text('Add an action yourself'), findsOneWidget);
    final visibleChinese = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? '')
        .where((text) => RegExp(r'[\u3400-\u9fff]').hasMatch(text))
        .toList(growable: false);
    expect(visibleChinese, isEmpty, reason: visibleChinese.join('\n'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
