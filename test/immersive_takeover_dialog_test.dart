import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/simulation/immersive_host_controller.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/workspace/control_page.dart';

void main() {
  testWidgets('takeover explains AI hosting and lists only usable profiles', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 980);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '接管测试世界');
    final governmentType = (await database.loadEntityTypes(
      projectId,
    )).singleWhere((type) => type.name == '政权');
    await database.saveEntity(
      WorldEntity(
        id: 'country',
        projectId: projectId,
        typeId: governmentType.id,
        name: '海岬共和国',
        summary: '',
        values: const {},
        tags: const {},
        seat: const AgentSeat(mode: ControllerMode.aiAuto),
      ),
    );
    await database.saveProviderProfile(
      id: 'usable',
      name: '可用 API',
      providerKind: 'custom_openai',
      baseUrl: 'https://usable.invalid/v1',
      defaultModel: 'usable-model',
      credentialAlias: null,
      settings: const {'protocol': 'openAiCompatible'},
    );
    await database.saveProviderProfile(
      id: 'disabled',
      name: '已停用 API',
      providerKind: 'custom_openai',
      baseUrl: 'https://disabled.invalid/v1',
      defaultModel: 'disabled-model',
      credentialAlias: null,
      settings: const {'protocol': 'openAiCompatible'},
      enabled: false,
    );
    await database.saveProviderProfile(
      id: 'model-less',
      name: '未选模型 API',
      providerKind: 'custom_openai',
      baseUrl: 'https://empty.invalid/v1',
      defaultModel: '',
      credentialAlias: null,
      settings: const {'protocol': 'openAiCompatible'},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(
            body: ControlPage(projectId: projectId, onOpenTutorial: () {}),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(find.text('沉浸'));
    await _pumpFrames(tester);

    expect(find.text('接管一个参演者'), findsOneWidget);
    expect(find.textContaining('AI 主持会接替你原来的工作'), findsOneWidget);
    expect(find.text('可用 API · usable-model'), findsOneWidget);
    expect(find.textContaining('已停用 API'), findsNothing);
    expect(find.textContaining('未选模型 API'), findsNothing);

    await tester.tap(find.text('确认接管'));
    await _pumpFrames(tester);
    final project = (await database.findProject(projectId))!;
    final settings = decodeJsonMap(project.settingsJson);
    final host = ImmersiveHostConfig.fromSettings(settings);
    expect(settings['perspective'], PerspectiveMode.immersive.name);
    expect(settings['immersiveEntityId'], 'country');
    expect(host.enabled, isTrue);
    expect(host.providerProfileId, 'usable');
    expect(host.actionsPerSeat, 3);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
