import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/rule_studio_dialog.dart';
import 'package:world_weaver/src/ui/workspace/entities_page.dart';

void main() {
  testWidgets('entity workbench switches between cards, list, and graph', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await _seedWorld(database);
    await database.saveProviderProfile(
      id: 'provider-test',
      name: '测试模型',
      providerKind: 'ollama',
      baseUrl: 'http://127.0.0.1:11434',
      defaultModel: 'test-model',
      credentialAlias: null,
      settings: const {'protocol': 'ollamaChat'},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(body: EntitiesPage(projectId: projectId)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('卡片'), findsOneWidget);
    expect(find.text('列表'), findsOneWidget);
    expect(find.text('关系图'), findsOneWidget);
    expect(find.text('AI 生成政权 / 角色'), findsOneWidget);

    await tester.tap(find.text('AI 生成政权 / 角色'));
    await tester.pumpAndSettle();
    expect(find.text('AI 设定草稿'), findsOneWidget);
    expect(find.text('政权与势力'), findsOneWidget);
    final generateButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '生成草稿'),
    );
    expect(generateButton.onPressed, isNotNull);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('关系图'));
    await tester.pumpAndSettle();
    expect(find.text('盟友'), findsOneWidget);
    expect(find.textContaining('拖动画布'), findsOneWidget);

    await tester.tap(find.text('盟友'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('编辑关系'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '保存关系'), findsOneWidget);
    await tester.tap(find.text('取消').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('entity deletion requires two confirmations', (tester) async {
    tester.view.physicalSize = const Size(1280, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await _seedWorld(database);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(body: EntitiesPage(projectId: projectId)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('编辑实体'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, '删除'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(TextButton, '删除'));
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '删除'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('删除“乙国”？'), findsOneWidget);
    expect(await database.findEntity('entity-b'), isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, '继续删除'));
    await tester.pumpAndSettle();
    expect(find.text('最后确认'), findsOneWidget);
    final destructiveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '永久删除'),
    );
    expect(destructiveButton.onPressed, isNull);

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == '人物或政权名称',
      ),
      '乙国',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '永久删除'));
    await tester.pumpAndSettle();

    expect(await database.findEntity('entity-b'), isNull);
    expect(await database.findEntity('entity-a'), isNotNull);
    expect(find.text('已删除 乙国'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('rule studio edits composed formulas and simulates safely', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await _seedWorld(database);
    await database.commitRule(
      RuleDefinition(
        id: 'rule-formula',
        projectId: projectId,
        name: '公式门槛',
        description: '验证组合条件和公式效果',
        trigger: RuleTrigger.actionSubmitted,
        resolver: RuleResolver.formula,
        conditionMode: RuleConditionMode.any,
        formula: 'influence >= 10',
        conditions: const [
          RuleCondition(
            fieldPath: 'influence',
            operator: RuleOperator.greaterThanOrEqual,
            expected: 10,
          ),
          RuleCondition(
            fieldPath: 'treasury',
            operator: RuleOperator.greaterThan,
            expected: 1000,
          ),
        ],
        effects: const [
          RuleEffect(
            relationId: 'relation-alliance',
            operator: RuleEffectOperator.increment,
            fieldPath: 'trust',
            formula: 'relation.trust * 0.1',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(body: RuleStudioDialog(projectId: projectId)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('任一满足'), findsOneWidget);
    await tester.tap(find.text('公式门槛').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('添加条件'), findsOneWidget);
    expect(find.text('添加效果'), findsOneWidget);
    expect(find.text('裁定公式'), findsOneWidget);
    expect(find.textContaining('盟友 · 甲国 → 乙国'), findsWidgets);

    await tester.tap(find.text('取消').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('模拟规则'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('模拟 · 公式门槛'), findsOneWidget);
    expect(find.textContaining('执行后（仅预览）'), findsOneWidget);
    expect(find.textContaining('模拟不会写入数据库'), findsOneWidget);
    await tester.tap(find.text('关闭').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  });
}

Future<String> _seedWorld(AppDatabase database) async {
  final projectId = await database.createProject(name: '工作室测试世界');
  await database.commitEntityType(
    EntityTypeDefinition(
      id: 'type-nation',
      projectId: projectId,
      name: '国家',
      icon: 'public',
      fields: const [],
    ),
  );
  await database.saveEntity(
    WorldEntity(
      id: 'entity-a',
      projectId: projectId,
      typeId: 'type-nation',
      name: '甲国',
      summary: '北方政体',
      values: const {'influence': 50, 'treasury': 100},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.human),
    ),
  );
  await database.saveEntity(
    WorldEntity(
      id: 'entity-b',
      projectId: projectId,
      typeId: 'type-nation',
      name: '乙国',
      summary: '南方政体',
      values: const {'influence': 30, 'treasury': 80},
      tags: const {},
      seat: const AgentSeat(mode: ControllerMode.aiAssist),
    ),
  );
  await database.commitRelation(
    RelationEdge(
      id: 'relation-alliance',
      projectId: projectId,
      sourceId: 'entity-a',
      targetId: 'entity-b',
      type: '盟友',
      values: const {'trust': 80},
    ),
  );
  return projectId;
}
