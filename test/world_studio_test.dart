import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/data/project_snapshot.dart';
import 'package:world_weaver/src/data/reader_projection.dart';
import 'package:world_weaver/src/domain/models.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  test('map changes are audited and isolated by branch', () async {
    final projectId = await database.createProject(name: 'Living map');
    final project = (await database.findProject(projectId))!;
    final mapId = await database.createWorldMap(
      projectId: projectId,
      name: 'Northern frontier',
    );
    final layer = (await database.loadMapLayers(mapId)).single;
    await database.saveMapFeature(
      projectId: projectId,
      mapId: mapId,
      layerId: layer.id,
      kind: 'marker',
      label: 'Old capital',
      geometry: const {'x': 0.4, 'y': 0.3},
    );
    final history = await database.loadBranchHistory(project.currentBranchId);
    expect(
      history.map((event) => event.eventType),
      containsAll(['map.created', 'map.feature.created']),
    );

    final branchId = await database.forkBranch(
      projectId: projectId,
      fromBranchId: project.currentBranchId,
      atEvent: history.first,
      name: 'Alternative map',
    );
    expect(await database.loadMapFeatures(mapId), isEmpty);

    await database.saveMapFeature(
      projectId: projectId,
      mapId: mapId,
      layerId: layer.id,
      kind: 'marker',
      label: 'New capital',
      geometry: const {'x': 0.7, 'y': 0.6},
    );
    expect((await database.loadMapFeatures(mapId)).single.label, 'New capital');

    await database.switchBranch(
      projectId: projectId,
      branchId: project.currentBranchId,
    );
    expect((await database.loadMapFeatures(mapId)).single.label, 'Old capital');

    await database.switchBranch(projectId: projectId, branchId: branchId);
    expect((await database.loadMapFeatures(mapId)).single.label, 'New capital');
  });

  test('manuscripts persist across branches and archive round trips', () async {
    final projectId = await database.createProject(name: 'Writer world');
    final project = (await database.findProject(projectId))!;
    final mapId = await database.createWorldMap(
      projectId: projectId,
      name: 'Story map',
    );
    final manuscriptId = await database.saveManuscript(
      projectId: projectId,
      title: 'The divided city',
      synopsis: 'A story sourced from a living timeline.',
      sourceBranchId: project.currentBranchId,
    );
    await database.saveManuscriptSection(
      projectId: projectId,
      manuscriptId: manuscriptId,
      sortOrder: 0,
      title: 'Chapter one',
      bodyMarkdown: 'The city wakes.',
      sourceBranchId: project.currentBranchId,
    );
    final history = await database.loadBranchHistory(project.currentBranchId);
    final branchId = await database.forkBranch(
      projectId: projectId,
      fromBranchId: project.currentBranchId,
      atEvent: history.last,
      name: 'Second draft timeline',
    );
    await database.switchBranch(projectId: projectId, branchId: branchId);
    expect((await database.loadManuscripts(projectId)).single.id, manuscriptId);

    final snapshot = await database.exportProjectSnapshot(projectId);
    final importedId = await database.importProjectSnapshot(snapshot);
    expect((await database.loadWorldMaps(importedId)).single.name, 'Story map');
    final importedManuscript = (await database.loadManuscripts(
      importedId,
    )).single;
    expect(importedManuscript.title, 'The divided city');
    expect(
      (await database.loadManuscriptSections(
        importedManuscript.id,
      )).single.bodyMarkdown,
      'The city wakes.',
    );
    expect(mapId, isNotEmpty);
  });

  test(
    'reader projection never exposes creator-only entities publicly',
    () async {
      final projectId = await database.createProject(name: 'Reader world');
      final project = (await database.findProject(projectId))!;
      await database.commitEntityType(
        EntityTypeDefinition(
          id: 'person-type',
          projectId: projectId,
          name: 'Person',
          icon: 'person',
          fields: const [],
        ),
      );
      await database.commitEntityChange(
        WorldEntity(
          id: 'public-person',
          projectId: projectId,
          typeId: 'person-type',
          name: 'Public person',
          summary: 'Known by everyone.',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
        ),
        eventType: 'entity.created',
      );
      await database.commitEntityChange(
        WorldEntity(
          id: 'secret-person',
          projectId: projectId,
          typeId: 'person-type',
          name: 'Secret person',
          summary: 'Creator secret.',
          values: const {},
          tags: const {},
          seat: const AgentSeat(mode: ControllerMode.inactive),
          disclosure: const EntityDisclosurePolicy(
            summary: DisclosureTier.creatorOnly,
          ),
        ),
        eventType: 'entity.created',
      );
      final entities = await database.loadEntities(projectId);
      final documents = await database.loadCanonDocuments(projectId);
      final events = await database.loadBranchHistory(project.currentBranchId);
      final publicProjection = ReaderProjection.build(
        project: (await database.findProject(projectId))!,
        lens: const ReaderLens.public(),
        documents: documents,
        entities: entities,
        relations: const [],
        maps: const [],
        mapFeatures: const [],
        events: events,
        manuscripts: const [],
        manuscriptSections: const {},
      );
      final omniscientProjection = ReaderProjection.build(
        project: (await database.findProject(projectId))!,
        lens: const ReaderLens.omniscient(),
        documents: documents,
        entities: entities,
        relations: const [],
        maps: const [],
        mapFeatures: const [],
        events: events,
        manuscripts: const [],
        manuscriptSections: const {},
      );
      final publicText = publicProjection.sections
          .map((item) => item.markdown)
          .join('\n');
      final omniscientText = omniscientProjection.sections
          .map((item) => item.markdown)
          .join('\n');
      expect(publicText, contains('Public person'));
      expect(publicText, isNot(contains('Secret person')));
      expect(omniscientText, contains('Secret person'));
    },
  );
}
