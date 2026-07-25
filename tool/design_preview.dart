import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/state/providers.dart';
import 'package:world_weaver/src/ui/app_theme.dart';
import 'package:world_weaver/src/ui/workspace/workspace_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase(NativeDatabase.memory());
  final projectId = await _seedDesignPreview(database);
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '世界织机 · 设计预览',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        home: WorkspaceScreen(projectId: projectId),
      ),
    ),
  );
}

Future<String> _seedDesignPreview(AppDatabase database) async {
  final projectId = await database.createProject(
    name: '冷战',
    description: '1947 年后，两个阵营在核威慑下争夺世界秩序。',
  );
  await database.commitEntityType(
    EntityTypeDefinition(
      id: 'preview-government',
      projectId: projectId,
      name: '政权',
      icon: 'flag',
      description: '国家、联盟与政治集团。',
      fields: const [
        EntityFieldDefinition(
          key: 'ideology',
          label: '意识形态',
          kind: FieldKind.longText,
        ),
        EntityFieldDefinition(
          key: 'members',
          label: '成员',
          kind: FieldKind.list,
        ),
      ],
    ),
  );
  await database.commitEntityType(
    EntityTypeDefinition(
      id: 'preview-character',
      projectId: projectId,
      name: '角色',
      icon: 'person',
      description: '推动世界变化的关键人物。',
      fields: const [],
    ),
  );
  const entities = [
    WorldEntity(
      id: 'warsaw-pact',
      projectId: '',
      typeId: 'preview-government',
      name: '华约',
      summary:
          '华沙条约组织由苏联主导，成立于冷战初期。'
          '它既是对北约军事扩张的直接回应，也是维系东欧政治秩序的重要支柱。',
      values: {
        'ideology': '马克思列宁主义、社会主义阵营、国际主义。',
        'members': ['苏联', '波兰', '民主德国', '捷克斯洛伐克', '匈牙利'],
      },
      tags: {'军事联盟', '东欧'},
      seat: AgentSeat(
        mode: ControllerMode.aiAssist,
        goals: ['维护成员国主权与国家安全', '抵御北约的军事威胁与政治渗透', '保障社会主义制度与社会稳定'],
      ),
    ),
    WorldEntity(
      id: 'nato',
      projectId: '',
      typeId: 'preview-government',
      name: '北约',
      summary: '由美国主导的跨大西洋军事联盟。',
      values: {'ideology': '自由主义、集体防御、大西洋主义。'},
      tags: {'军事联盟', '西方'},
      seat: AgentSeat(mode: ControllerMode.aiAssist),
    ),
    WorldEntity(
      id: 'eastern-bloc',
      projectId: '',
      typeId: 'preview-government',
      name: '东欧国家',
      summary: '在安全、经济与意识形态上与苏联紧密相连的国家群体。',
      values: {},
      tags: {'地区'},
      seat: AgentSeat(mode: ControllerMode.aiAssist),
    ),
    WorldEntity(
      id: 'khrushchev',
      projectId: '',
      typeId: 'preview-character',
      name: '赫鲁晓夫',
      summary: '苏联领导人，主导华约政策方向。',
      values: {},
      tags: {'领导人'},
      seat: AgentSeat(mode: ControllerMode.human),
    ),
  ];
  for (final entity in entities) {
    await database.saveEntity(
      WorldEntity(
        id: entity.id,
        projectId: projectId,
        typeId: entity.typeId,
        name: entity.name,
        summary: entity.summary,
        values: entity.values,
        tags: entity.tags,
        seat: entity.seat,
      ),
    );
  }
  for (final relation in [
    const RelationEdge(
      id: 'pact-opposes-nato',
      projectId: '',
      sourceId: 'warsaw-pact',
      targetId: 'nato',
      type: '对立',
    ),
    const RelationEdge(
      id: 'khrushchev-leads-pact',
      projectId: '',
      sourceId: 'warsaw-pact',
      targetId: 'khrushchev',
      type: '领导',
    ),
    const RelationEdge(
      id: 'pact-allies-east',
      projectId: '',
      sourceId: 'warsaw-pact',
      targetId: 'eastern-bloc',
      type: '盟友',
    ),
  ]) {
    await database.commitRelation(
      RelationEdge(
        id: relation.id,
        projectId: projectId,
        sourceId: relation.sourceId,
        targetId: relation.targetId,
        type: relation.type,
      ),
    );
  }
  return projectId;
}
