part of 'app_database.dart';

extension WorldStudioStore on AppDatabase {
  Stream<List<ActionProposalRecord>> watchProjectActions(String projectId) {
    return (select(actionProposalRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .watch();
  }

  Stream<List<KnowledgeRecord>> watchProjectKnowledge(String projectId) {
    return (select(knowledgeRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.discoveredAt)]))
        .watch();
  }

  Stream<List<WorldMapRecord>> watchWorldMaps(String projectId) {
    return (select(worldMapRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .watch();
  }

  Future<List<WorldMapRecord>> loadWorldMaps(String projectId) {
    return (select(worldMapRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .get();
  }

  Future<WorldMapRecord?> findWorldMap(String mapId) {
    return (select(
      worldMapRecords,
    )..where((row) => row.id.equals(mapId))).getSingleOrNull();
  }

  Stream<List<MapLayerRecord>> watchMapLayers(String mapId) {
    return (select(mapLayerRecords)
          ..where((row) => row.mapId.equals(mapId))
          ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
        .watch();
  }

  Future<List<MapLayerRecord>> loadMapLayers(String mapId) {
    return (select(mapLayerRecords)
          ..where((row) => row.mapId.equals(mapId))
          ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
        .get();
  }

  Stream<List<MapFeatureRecord>> watchMapFeatures(String mapId) {
    return (select(mapFeatureRecords)
          ..where((row) => row.mapId.equals(mapId))
          ..orderBy([(row) => OrderingTerm.asc(row.updatedAt)]))
        .watch();
  }

  Future<List<MapFeatureRecord>> loadMapFeatures(String mapId) {
    return (select(mapFeatureRecords)
          ..where((row) => row.mapId.equals(mapId))
          ..orderBy([(row) => OrderingTerm.asc(row.updatedAt)]))
        .get();
  }

  Future<String> createWorldMap({
    required String projectId,
    required String name,
    String? baseAttachmentId,
    int width = 1600,
    int height = 900,
  }) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', '地图名称不能为空');
    }
    if (width < 1 || height < 1) {
      throw ArgumentError('地图尺寸必须大于零');
    }
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('地图所属世界不存在');
      if (baseAttachmentId != null) {
        final attachment = await findAttachment(baseAttachmentId);
        if (attachment == null || attachment.projectId != projectId) {
          throw StateError('地图底图附件不存在或不属于当前世界');
        }
      }
      final now = DateTime.now().toUtc();
      final mapId = _uuid.v4();
      final layerId = _uuid.v4();
      final mapSnapshot = {
        'id': mapId,
        'projectId': projectId,
        'name': normalizedName,
        'baseAttachmentId': baseAttachmentId,
        'width': width,
        'height': height,
        'viewport': const {'scale': 1.0, 'offsetX': 0.0, 'offsetY': 0.0},
        'disclosure': const {'tier': 'public', 'audienceIds': <String>[]},
        'updatedAt': now.toIso8601String(),
      };
      final layerSnapshot = {
        'id': layerId,
        'projectId': projectId,
        'mapId': mapId,
        'name': '地点',
        'kind': 'places',
        'sortOrder': 0,
        'visible': true,
        'locked': false,
        'updatedAt': now.toIso8601String(),
      };
      await _writeWorldMapSnapshot(mapId, projectId, mapSnapshot, now);
      await _writeMapLayerSnapshot(layerId, projectId, layerSnapshot, now);
      await _upsertSearchDocument(
        kind: 'map',
        recordId: mapId,
        projectId: projectId,
        title: normalizedName,
        body: 'interactive living world map',
      );
      await _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'map.created',
          truePayload: {
            'recordId': mapId,
            'recordName': normalizedName,
            'worldMapDiff': {
              mapId: {'before': null, 'after': mapSnapshot},
            },
            'mapLayerDiff': {
              layerId: {'before': null, 'after': layerSnapshot},
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
      return mapId;
    });
  }

  Future<int> updateWorldMap({
    required String mapId,
    required String projectId,
    required String name,
    String? baseAttachmentId,
    required int width,
    required int height,
    Map<String, Object?> viewport = const {
      'scale': 1.0,
      'offsetX': 0.0,
      'offsetY': 0.0,
    },
    Map<String, Object?> disclosure = const {
      'tier': 'public',
      'audienceIds': <String>[],
    },
  }) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', '地图名称不能为空');
    }
    return transaction(() async {
      final project = await findProject(projectId);
      final existing = await findWorldMap(mapId);
      if (project == null ||
          existing == null ||
          existing.projectId != projectId) {
        throw StateError('待更新地图不存在');
      }
      final before = _worldMapSnapshot(existing);
      final now = DateTime.now().toUtc();
      final after = {
        'id': mapId,
        'projectId': projectId,
        'name': normalizedName,
        'baseAttachmentId': baseAttachmentId,
        'width': width,
        'height': height,
        'viewport': viewport,
        'disclosure': disclosure,
        'updatedAt': now.toIso8601String(),
      };
      await _writeWorldMapSnapshot(mapId, projectId, after, now);
      await _upsertSearchDocument(
        kind: 'map',
        recordId: mapId,
        projectId: projectId,
        title: normalizedName,
        body: encodeJson(disclosure),
      );
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'map.updated',
          truePayload: {
            'recordId': mapId,
            'recordName': normalizedName,
            'worldMapDiff': {
              mapId: {'before': before, 'after': after},
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
    });
  }

  Future<String> saveMapLayer({
    String? id,
    required String projectId,
    required String mapId,
    required String name,
    String kind = 'places',
    int sortOrder = 0,
    bool visible = true,
    bool locked = false,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      final map = await findWorldMap(mapId);
      if (project == null || map == null || map.projectId != projectId) {
        throw StateError('图层所属地图不存在');
      }
      final layerId = id ?? _uuid.v4();
      final existing = await (select(
        mapLayerRecords,
      )..where((row) => row.id.equals(layerId))).getSingleOrNull();
      if (existing != null && existing.projectId != projectId) {
        throw StateError('图层 ID 已被其他世界使用');
      }
      final now = DateTime.now().toUtc();
      final after = {
        'id': layerId,
        'projectId': projectId,
        'mapId': mapId,
        'name': name.trim().isEmpty ? '未命名图层' : name.trim(),
        'kind': kind,
        'sortOrder': sortOrder,
        'visible': visible,
        'locked': locked,
        'updatedAt': now.toIso8601String(),
      };
      await _writeMapLayerSnapshot(layerId, projectId, after, now);
      await _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: existing == null ? 'map.layer.created' : 'map.layer.updated',
          truePayload: {
            'recordId': layerId,
            'recordName': after['name'],
            'mapLayerDiff': {
              layerId: {
                'before': existing == null ? null : _mapLayerSnapshot(existing),
                'after': after,
              },
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
      return layerId;
    });
  }

  Future<String> saveMapFeature({
    String? id,
    required String projectId,
    required String mapId,
    required String layerId,
    required String kind,
    required String label,
    required Map<String, Object?> geometry,
    Map<String, Object?> style = const {},
    List<Map<String, Object?>> linkedRefs = const [],
    Map<String, Object?> disclosure = const {
      'tier': 'public',
      'audienceIds': <String>[],
    },
    String? sourceEventId,
  }) {
    _validateNormalizedGeometry(kind, geometry);
    return transaction(() async {
      final project = await findProject(projectId);
      final map = await findWorldMap(mapId);
      final layer = await (select(
        mapLayerRecords,
      )..where((row) => row.id.equals(layerId))).getSingleOrNull();
      if (project == null ||
          map == null ||
          map.projectId != projectId ||
          layer == null ||
          layer.projectId != projectId ||
          layer.mapId != mapId) {
        throw StateError('地图要素所属地图或图层不存在');
      }
      if (layer.locked) throw StateError('当前图层已经锁定');
      final featureId = id ?? _uuid.v4();
      final existing = await (select(
        mapFeatureRecords,
      )..where((row) => row.id.equals(featureId))).getSingleOrNull();
      if (existing != null && existing.projectId != projectId) {
        throw StateError('地图要素 ID 已被其他世界使用');
      }
      final now = DateTime.now().toUtc();
      final after = {
        'id': featureId,
        'projectId': projectId,
        'mapId': mapId,
        'layerId': layerId,
        'kind': kind,
        'label': label.trim().isEmpty ? '未命名地点' : label.trim(),
        'geometry': geometry,
        'style': style,
        'linkedRefs': linkedRefs,
        'disclosure': disclosure,
        'sourceEventId': sourceEventId,
        'updatedAt': now.toIso8601String(),
      };
      await _writeMapFeatureSnapshot(featureId, projectId, after, now);
      await _upsertSearchDocument(
        kind: 'mapFeature',
        recordId: featureId,
        projectId: projectId,
        title: after['label']! as String,
        body: '${encodeJson(linkedRefs)} ${encodeJson(disclosure)}',
      );
      await _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: existing == null
              ? 'map.feature.created'
              : 'map.feature.updated',
          truePayload: {
            'recordId': featureId,
            'recordName': after['label'],
            'mapFeatureDiff': {
              featureId: {
                'before': existing == null
                    ? null
                    : _mapFeatureSnapshot(existing),
                'after': after,
              },
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
      return featureId;
    });
  }

  Future<void> deleteMapFeature({
    required String projectId,
    required String featureId,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      final existing = await (select(
        mapFeatureRecords,
      )..where((row) => row.id.equals(featureId))).getSingleOrNull();
      if (project == null ||
          existing == null ||
          existing.projectId != projectId) {
        throw StateError('待删除地图要素不存在');
      }
      await (delete(
        mapFeatureRecords,
      )..where((row) => row.id.equals(featureId))).go();
      await _deleteSearchDocument(
        kind: 'mapFeature',
        recordId: featureId,
        projectId: projectId,
      );
      await _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'map.feature.deleted',
          truePayload: {
            'recordId': featureId,
            'recordName': existing.label,
            'mapFeatureDiff': {
              featureId: {
                'before': _mapFeatureSnapshot(existing),
                'after': null,
              },
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: DateTime.now().toUtc(),
        ),
      );
    });
  }

  Stream<List<ManuscriptRecord>> watchManuscripts(String projectId) {
    return (select(manuscriptRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .watch();
  }

  Stream<List<ManuscriptSectionRecord>> watchManuscriptSections(
    String manuscriptId,
  ) {
    return (select(manuscriptSectionRecords)
          ..where((row) => row.manuscriptId.equals(manuscriptId))
          ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
        .watch();
  }

  Future<List<ManuscriptRecord>> loadManuscripts(String projectId) {
    return (select(manuscriptRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .get();
  }

  Future<List<ManuscriptSectionRecord>> loadManuscriptSections(
    String manuscriptId,
  ) {
    return (select(manuscriptSectionRecords)
          ..where((row) => row.manuscriptId.equals(manuscriptId))
          ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
        .get();
  }

  Future<String> saveManuscript({
    String? id,
    required String projectId,
    required String title,
    String synopsis = '',
    String status = 'draft',
    String? sourceBranchId,
  }) {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', '作品名称不能为空');
    }
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('作品所属世界不存在');
      final manuscriptId = id ?? _uuid.v4();
      final existing = await (select(
        manuscriptRecords,
      )..where((row) => row.id.equals(manuscriptId))).getSingleOrNull();
      if (existing != null && existing.projectId != projectId) {
        throw StateError('作品 ID 已被其他世界使用');
      }
      final now = DateTime.now().toUtc();
      await into(manuscriptRecords).insertOnConflictUpdate(
        ManuscriptRecordsCompanion.insert(
          id: manuscriptId,
          projectId: projectId,
          title: normalizedTitle,
          synopsis: Value(synopsis),
          status: Value(status),
          sourceBranchId: Value(sourceBranchId),
          updatedAt: now,
        ),
      );
      await _upsertSearchDocument(
        kind: 'manuscript',
        recordId: manuscriptId,
        projectId: projectId,
        title: normalizedTitle,
        body: synopsis,
      );
      return manuscriptId;
    });
  }

  Future<String> saveManuscriptSection({
    String? id,
    required String projectId,
    required String manuscriptId,
    String? parentSectionId,
    required int sortOrder,
    required String title,
    required String bodyMarkdown,
    String notes = '',
    String status = 'draft',
    List<Map<String, Object?>> linkedRefs = const [],
    String? sourceBranchId,
  }) {
    return transaction(() async {
      final manuscript = await (select(
        manuscriptRecords,
      )..where((row) => row.id.equals(manuscriptId))).getSingleOrNull();
      if (manuscript == null || manuscript.projectId != projectId) {
        throw StateError('章节所属作品不存在');
      }
      final sectionId = id ?? _uuid.v4();
      final now = DateTime.now().toUtc();
      await into(manuscriptSectionRecords).insertOnConflictUpdate(
        ManuscriptSectionRecordsCompanion.insert(
          id: sectionId,
          projectId: projectId,
          manuscriptId: manuscriptId,
          parentSectionId: Value(parentSectionId),
          sortOrder: Value(sortOrder),
          title: title.trim().isEmpty ? '未命名章节' : title.trim(),
          bodyMarkdown: Value(bodyMarkdown),
          notes: Value(notes),
          status: Value(status),
          linkedRefsJson: Value(encodeJson(linkedRefs)),
          sourceBranchId: Value(sourceBranchId),
          updatedAt: now,
        ),
      );
      await (update(manuscriptRecords)
            ..where((row) => row.id.equals(manuscriptId)))
          .write(ManuscriptRecordsCompanion(updatedAt: Value(now)));
      await _upsertSearchDocument(
        kind: 'manuscriptSection',
        recordId: sectionId,
        projectId: projectId,
        title: title.trim().isEmpty ? '未命名章节' : title.trim(),
        body: '$bodyMarkdown\n$notes\n${encodeJson(linkedRefs)}',
      );
      return sectionId;
    });
  }

  Future<void> deleteManuscriptSection({
    required String projectId,
    required String sectionId,
  }) async {
    final record = await (select(
      manuscriptSectionRecords,
    )..where((row) => row.id.equals(sectionId))).getSingleOrNull();
    if (record == null || record.projectId != projectId) return;
    await transaction(() async {
      await (delete(
        manuscriptSectionRecords,
      )..where((row) => row.id.equals(sectionId))).go();
      await _deleteSearchDocument(
        kind: 'manuscriptSection',
        recordId: sectionId,
        projectId: projectId,
      );
    });
  }
}

extension _WorldStudioSnapshotStore on AppDatabase {
  Future<void> _writeWorldMapSnapshot(
    String id,
    String projectId,
    Map<String, Object?> snapshot,
    DateTime fallbackUpdatedAt,
  ) {
    final viewport = snapshot['viewport'];
    final disclosure = snapshot['disclosure'];
    return into(worldMapRecords).insertOnConflictUpdate(
      WorldMapRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        name: snapshot['name'] as String? ?? '未命名地图',
        baseAttachmentId: Value(snapshot['baseAttachmentId'] as String?),
        width: Value((snapshot['width'] as num?)?.toInt() ?? 1600),
        height: Value((snapshot['height'] as num?)?.toInt() ?? 900),
        viewportJson: Value(
          encodeJson(
            viewport is Map<Object?, Object?>
                ? viewport.map((key, value) => MapEntry(key.toString(), value))
                : const {'scale': 1.0, 'offsetX': 0.0, 'offsetY': 0.0},
          ),
        ),
        disclosureJson: Value(
          encodeJson(
            disclosure is Map<Object?, Object?>
                ? disclosure.map(
                    (key, value) => MapEntry(key.toString(), value),
                  )
                : const {'tier': 'public', 'audienceIds': <String>[]},
          ),
        ),
        updatedAt: _worldStudioDate(snapshot['updatedAt'], fallbackUpdatedAt),
      ),
    );
  }

  Future<void> _writeMapLayerSnapshot(
    String id,
    String projectId,
    Map<String, Object?> snapshot,
    DateTime fallbackUpdatedAt,
  ) {
    return into(mapLayerRecords).insertOnConflictUpdate(
      MapLayerRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        mapId: snapshot['mapId'] as String,
        name: snapshot['name'] as String? ?? '未命名图层',
        kind: Value(snapshot['kind'] as String? ?? 'places'),
        sortOrder: Value((snapshot['sortOrder'] as num?)?.toInt() ?? 0),
        visible: Value(snapshot['visible'] as bool? ?? true),
        locked: Value(snapshot['locked'] as bool? ?? false),
        updatedAt: _worldStudioDate(snapshot['updatedAt'], fallbackUpdatedAt),
      ),
    );
  }

  Future<void> _writeMapFeatureSnapshot(
    String id,
    String projectId,
    Map<String, Object?> snapshot,
    DateTime fallbackUpdatedAt,
  ) {
    return into(mapFeatureRecords).insertOnConflictUpdate(
      MapFeatureRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        mapId: snapshot['mapId'] as String,
        layerId: snapshot['layerId'] as String,
        kind: snapshot['kind'] as String? ?? 'marker',
        label: snapshot['label'] as String? ?? '未命名地点',
        geometryJson: encodeJson(snapshot['geometry'] ?? const {}),
        styleJson: Value(encodeJson(snapshot['style'] ?? const {})),
        linkedRefsJson: Value(encodeJson(snapshot['linkedRefs'] ?? const [])),
        disclosureJson: Value(
          encodeJson(
            snapshot['disclosure'] ??
                const {'tier': 'public', 'audienceIds': <String>[]},
          ),
        ),
        sourceEventId: Value(snapshot['sourceEventId'] as String?),
        updatedAt: _worldStudioDate(snapshot['updatedAt'], fallbackUpdatedAt),
      ),
    );
  }
}

Map<String, Object?> _worldMapSnapshot(WorldMapRecord record) => {
  'id': record.id,
  'projectId': record.projectId,
  'name': record.name,
  'baseAttachmentId': record.baseAttachmentId,
  'width': record.width,
  'height': record.height,
  'viewport': decodeJsonMap(record.viewportJson),
  'disclosure': decodeJsonMap(record.disclosureJson),
  'updatedAt': record.updatedAt.toIso8601String(),
};

Map<String, Object?> _mapLayerSnapshot(MapLayerRecord record) => {
  'id': record.id,
  'projectId': record.projectId,
  'mapId': record.mapId,
  'name': record.name,
  'kind': record.kind,
  'sortOrder': record.sortOrder,
  'visible': record.visible,
  'locked': record.locked,
  'updatedAt': record.updatedAt.toIso8601String(),
};

Map<String, Object?> _mapFeatureSnapshot(MapFeatureRecord record) => {
  'id': record.id,
  'projectId': record.projectId,
  'mapId': record.mapId,
  'layerId': record.layerId,
  'kind': record.kind,
  'label': record.label,
  'geometry': decodeJsonMap(record.geometryJson),
  'style': decodeJsonMap(record.styleJson),
  'linkedRefs': jsonDecode(record.linkedRefsJson),
  'disclosure': decodeJsonMap(record.disclosureJson),
  'sourceEventId': record.sourceEventId,
  'updatedAt': record.updatedAt.toIso8601String(),
};

DateTime _worldStudioDate(Object? raw, DateTime fallback) {
  if (raw is String) return DateTime.tryParse(raw)?.toUtc() ?? fallback;
  return fallback;
}

void _validateNormalizedGeometry(String kind, Map<String, Object?> geometry) {
  bool normalized(Object? value) =>
      value is num && value.toDouble() >= 0 && value.toDouble() <= 1;
  if (kind == 'marker') {
    if (!normalized(geometry['x']) || !normalized(geometry['y'])) {
      throw ArgumentError('地点坐标必须位于 0 到 1 之间');
    }
    return;
  }
  final points = geometry['points'];
  if (points is! List<Object?> || points.length < 2) {
    throw ArgumentError('区域或路线至少需要两个坐标点');
  }
  for (final point in points) {
    if (point is! Map<Object?, Object?> ||
        !normalized(point['x']) ||
        !normalized(point['y'])) {
      throw ArgumentError('地图几何坐标必须位于 0 到 1 之间');
    }
  }
}
