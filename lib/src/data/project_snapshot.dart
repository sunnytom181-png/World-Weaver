import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import 'app_database.dart';
import 'project_snapshot_migrations.dart';

extension ProjectSnapshotStore on AppDatabase {
  Future<Map<String, Object?>> exportProjectSnapshot(String projectId) async {
    final project = await findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    final branches = await (select(
      branchRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final documents = await (select(
      canonDocumentRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final types = await (select(
      entityTypeRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final entities = await (select(
      worldEntityRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final relations = await (select(
      relationRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final rules = await (select(
      ruleRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final simulationRuns = await (select(
      simulationRunRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final actions = await (select(
      actionProposalRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final events = await (select(
      worldEventRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final knowledge = await (select(
      knowledgeRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final summaries = await (select(
      memorySummaryRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final attachments = await loadAttachments(projectId);
    final workspaceDrafts = await (select(
      workspaceDraftRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final chatChannels = await (select(
      chatChannelRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final chatMessages = await (select(
      chatMessageRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final interactions = await (select(
      interactionRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final worldMaps = await (select(
      worldMapRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final mapLayers = await (select(
      mapLayerRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final mapFeatures = await (select(
      mapFeatureRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final manuscripts = await (select(
      manuscriptRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final manuscriptSections = await (select(
      manuscriptSectionRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final projectPresentation = await loadProjectPresentation(projectId);
    final visualAssetBindings = await loadVisualAssetBindings(projectId);

    return {
      'snapshotVersion': ProjectSnapshotMigrations.currentVersion,
      'project': {
        'id': project.id,
        'name': project.name,
        'description': project.description,
        'currentBranchId': project.currentBranchId,
        'settings': jsonDecode(project.settingsJson),
        'createdAt': project.createdAt.toIso8601String(),
        'updatedAt': project.updatedAt.toIso8601String(),
      },
      'projectPresentation': projectPresentation == null
          ? <String, Object?>{}
          : {
              'followsGlobal': projectPresentation.followsGlobal,
              'profile': jsonDecode(projectPresentation.profileJson),
              'updatedAt': projectPresentation.updatedAt.toIso8601String(),
            },
      'branches': [
        for (final row in branches)
          {
            'id': row.id,
            'projectId': row.projectId,
            'name': row.name,
            'parentBranchId': row.parentBranchId,
            'forkEventId': row.forkEventId,
            'forkSequence': row.forkSequence,
            'createdAt': row.createdAt.toIso8601String(),
          },
      ],
      'canonDocuments': [
        for (final row in documents)
          {
            'id': row.id,
            'projectId': row.projectId,
            'title': row.title,
            'body': row.body,
            'status': row.status,
            'disclosure': jsonDecode(row.disclosureJson),
            'sortOrder': row.sortOrder,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'entityTypes': [
        for (final row in types)
          {
            'id': row.id,
            'projectId': row.projectId,
            'name': row.name,
            'icon': row.icon,
            'description': row.description,
            'fields': jsonDecode(row.fieldsJson),
          },
      ],
      'entities': [
        for (final row in entities)
          {
            'id': row.id,
            'projectId': row.projectId,
            'typeId': row.typeId,
            'name': row.name,
            'summary': row.summary,
            'values': jsonDecode(row.valuesJson),
            'tags': jsonDecode(row.tagsJson),
            'seat': _sanitizedSeat(jsonDecode(row.seatJson)),
            'playPolicy': jsonDecode(row.playPolicyJson),
            'disclosure': jsonDecode(row.disclosureJson),
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'relations': [
        for (final row in relations)
          {
            'id': row.id,
            'projectId': row.projectId,
            'sourceId': row.sourceId,
            'targetId': row.targetId,
            'type': row.type,
            'values': jsonDecode(row.valuesJson),
            'visibility': row.visibility,
          },
      ],
      'rules': [
        for (final row in rules)
          {
            'id': row.id,
            'projectId': row.projectId,
            'name': row.name,
            'definition': jsonDecode(row.definitionJson),
            'enabled': row.enabled,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'simulationRuns': [
        for (final row in simulationRuns)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'scale': row.scale,
            'title': row.title,
            'status': row.status,
            'participantIds': jsonDecode(row.participantIdsJson),
            'locationId': row.locationId,
            'linkedEventId': row.linkedEventId,
            'timeUnit': row.timeUnit,
            'anchorTimeStep': row.anchorTimeStep,
            'stepLimit': row.stepLimit,
            'currentStep': row.currentStep,
            'createdAt': row.createdAt.toIso8601String(),
            'completedAt': row.completedAt?.toIso8601String(),
          },
      ],
      'actions': [
        for (final row in actions)
          if (row.status != ActionStatus.draft.name)
            {
              'id': row.id,
              'projectId': row.projectId,
              'branchId': row.branchId,
              'simulationRunId': row.simulationRunId,
              'actorId': row.actorId,
              'actionType': row.actionType,
              'status': row.status,
              'proposal': jsonDecode(row.proposalJson),
              'createdAt': row.createdAt.toIso8601String(),
              'updatedAt': row.updatedAt.toIso8601String(),
            },
      ],
      'events': [
        for (final row in events)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'sequence': row.sequence,
            'eventType': row.eventType,
            'actorId': row.actorId,
            'sourceActionId': row.sourceActionId,
            'truePayload': _sanitizedEventPayload(
              jsonDecode(row.truePayloadJson),
            ),
            'publicNarrative': row.publicNarrative,
            'perceptionDeltas': jsonDecode(row.perceptionDeltasJson),
            'randomSeed': row.randomSeed,
            'createdAt': row.createdAt.toIso8601String(),
          },
      ],
      'knowledge': [
        for (final row in knowledge)
          {
            'id': row.id,
            'projectId': row.projectId,
            'observerId': row.observerId,
            'factKey': row.factKey,
            'content': row.content,
            'confidence': row.confidence,
            'visibility': row.visibility,
            'sourceEventId': row.sourceEventId,
            'discoveredAt': row.discoveredAt.toIso8601String(),
          },
      ],
      'memorySummaries': [
        for (final row in summaries)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'kind': row.kind,
            'title': row.title,
            'content': row.content,
            'startSequence': row.startSequence,
            'endSequence': row.endSequence,
            'sourceEventIds': jsonDecode(row.sourceEventIdsJson),
            'visibility': row.visibility,
            'observerId': row.observerId,
            'createdAt': row.createdAt.toIso8601String(),
          },
      ],
      'attachments': [
        for (final row in attachments)
          {
            'id': row.id,
            'projectId': row.projectId,
            'ownerKind': row.ownerKind,
            'ownerId': row.ownerId,
            'fileName': row.fileName,
            'mediaType': row.mediaType,
            'byteLength': row.byteLength,
            'sha256': row.sha256,
            'content': base64Encode(row.content),
            'createdAt': row.createdAt.toIso8601String(),
          },
      ],
      'workspaceDrafts': [
        for (final row in workspaceDrafts)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'surface': row.surface,
            'contextKey': row.contextKey,
            'payload': jsonDecode(row.payloadJson),
            'status': row.status,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'chatChannels': [
        for (final row in chatChannels)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'kind': row.kind,
            'title': row.title,
            'memberIds': jsonDecode(row.memberIdsJson),
            'linkedInteractionId': row.linkedInteractionId,
            'createdById': row.createdById,
            'isActive': row.isActive,
            'createdAt': row.createdAt.toIso8601String(),
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'chatMessages': [
        for (final row in chatMessages)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'channelId': row.channelId,
            'senderId': row.senderId,
            'body': row.body,
            'visibility': row.visibility,
            'sourceEventId': row.sourceEventId,
            'deliverAt': row.deliverAt.toIso8601String(),
            'createdAt': row.createdAt.toIso8601String(),
          },
      ],
      'interactions': [
        for (final row in interactions)
          {
            'id': row.id,
            'projectId': row.projectId,
            'branchId': row.branchId,
            'simulationRunId': row.simulationRunId,
            'sourceActionId': row.sourceActionId,
            'initiatorId': row.initiatorId,
            'targetIds': jsonDecode(row.targetIdsJson),
            'kind': row.kind,
            'status': row.status,
            'request': jsonDecode(row.requestJson),
            'response': jsonDecode(row.responseJson),
            'visibility': row.visibility,
            'createdAt': row.createdAt.toIso8601String(),
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'worldMaps': [
        for (final row in worldMaps)
          {
            'id': row.id,
            'projectId': row.projectId,
            'name': row.name,
            'baseAttachmentId': row.baseAttachmentId,
            'width': row.width,
            'height': row.height,
            'viewport': jsonDecode(row.viewportJson),
            'disclosure': jsonDecode(row.disclosureJson),
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'mapLayers': [
        for (final row in mapLayers)
          {
            'id': row.id,
            'projectId': row.projectId,
            'mapId': row.mapId,
            'name': row.name,
            'kind': row.kind,
            'sortOrder': row.sortOrder,
            'visible': row.visible,
            'locked': row.locked,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'mapFeatures': [
        for (final row in mapFeatures)
          {
            'id': row.id,
            'projectId': row.projectId,
            'mapId': row.mapId,
            'layerId': row.layerId,
            'kind': row.kind,
            'label': row.label,
            'geometry': jsonDecode(row.geometryJson),
            'style': jsonDecode(row.styleJson),
            'linkedRefs': jsonDecode(row.linkedRefsJson),
            'disclosure': jsonDecode(row.disclosureJson),
            'sourceEventId': row.sourceEventId,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'manuscripts': [
        for (final row in manuscripts)
          {
            'id': row.id,
            'projectId': row.projectId,
            'title': row.title,
            'synopsis': row.synopsis,
            'status': row.status,
            'sourceBranchId': row.sourceBranchId,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'manuscriptSections': [
        for (final row in manuscriptSections)
          {
            'id': row.id,
            'projectId': row.projectId,
            'manuscriptId': row.manuscriptId,
            'parentSectionId': row.parentSectionId,
            'sortOrder': row.sortOrder,
            'title': row.title,
            'bodyMarkdown': row.bodyMarkdown,
            'notes': row.notes,
            'status': row.status,
            'linkedRefs': jsonDecode(row.linkedRefsJson),
            'sourceBranchId': row.sourceBranchId,
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
      'visualAssetBindings': [
        for (final row in visualAssetBindings)
          {
            'id': row.id,
            'projectId': row.projectId,
            'ownerKind': row.ownerKind,
            'ownerId': row.ownerId,
            'slot': row.slot,
            'sourceAttachmentId': row.sourceAttachmentId,
            'derivedAttachmentId': row.derivedAttachmentId,
            'crop': jsonDecode(row.cropJson),
            'treatment': jsonDecode(row.treatmentJson),
            'disclosure': jsonDecode(row.disclosureJson),
            'themeOverrides': jsonDecode(row.themeOverridesJson),
            'updatedAt': row.updatedAt.toIso8601String(),
          },
      ],
    };
  }

  Future<String> importProjectSnapshot(
    Map<String, Object?> sourceSnapshot,
  ) async {
    final snapshot = ProjectSnapshotMigrations.migrate(sourceSnapshot);
    final sourceProject = _map(snapshot['project'], 'project');
    final sourcePresentation = _map(
      snapshot['projectPresentation'] ?? const <String, Object?>{},
      'projectPresentation',
    );
    final sourceProjectId = _string(sourceProject['id'], 'project.id');
    final sections = <String>[
      'branches',
      'canonDocuments',
      'entityTypes',
      'entities',
      'relations',
      'rules',
      'simulationRuns',
      'actions',
      'events',
      'knowledge',
      'memorySummaries',
      'attachments',
      'workspaceDrafts',
      'chatChannels',
      'chatMessages',
      'interactions',
      'worldMaps',
      'mapLayers',
      'mapFeatures',
      'manuscripts',
      'manuscriptSections',
      'visualAssetBindings',
    ];
    final records = <String, List<Map<String, Object?>>>{
      for (final section in sections)
        section: _mapList(snapshot[section], section),
    };
    final uuid = const Uuid();
    final idMap = <String, String>{sourceProjectId: uuid.v4()};
    final sourceIdsBySection = <String, Set<String>>{};
    for (final section in sections) {
      final sectionIds = <String>{};
      for (final record in records[section]!) {
        final id = _string(record['id'], '$section.id');
        if (!sectionIds.add(id) || idMap.containsKey(id)) {
          throw FormatException('项目快照包含重复 ID：$id');
        }
        idMap[id] = uuid.v4();
      }
      sourceIdsBySection[section] = sectionIds;
    }
    for (final event in records['events']!) {
      final payload = event['truePayload'];
      if (payload is! Map<Object?, Object?>) continue;
      for (final diffKey in const [
        'stateDiff',
        'canonDocumentDiff',
        'entityTypeDiff',
        'relationDiff',
        'ruleDiff',
        'memorySummaryDiff',
        'worldMapDiff',
        'mapLayerDiff',
        'mapFeatureDiff',
      ]) {
        final recordDiff = payload[diffKey];
        if (recordDiff is! Map<Object?, Object?>) continue;
        for (final recordId in recordDiff.keys.whereType<String>()) {
          if (recordId.isNotEmpty) {
            idMap.putIfAbsent(recordId, uuid.v4);
          }
        }
      }
    }
    String mappedId(Object? value, String label) {
      final source = _string(value, label);
      final mapped = idMap[source];
      if (mapped == null) throw FormatException('$label 引用了不存在的 ID');
      return mapped;
    }

    final projectId = idMap[sourceProjectId]!;
    final currentBranchId = mappedId(
      sourceProject['currentBranchId'],
      'project.currentBranchId',
    );
    final now = DateTime.now().toUtc();
    await transaction(() async {
      final importedSettings = _map(
        _remapIds(sourceProject['settings'], idMap),
        'project.settings',
      );
      importedSettings.putIfAbsent(
        'worldClock',
        () => const WorldClockState().toJson(),
      );
      await into(projectRecords).insert(
        ProjectRecordsCompanion.insert(
          id: projectId,
          name: _string(sourceProject['name'], 'project.name'),
          description: Value(sourceProject['description'] as String? ?? ''),
          currentBranchId: currentBranchId,
          settingsJson: encodeJson(importedSettings),
          createdAt: _date(sourceProject['createdAt'], 'project.createdAt'),
          updatedAt: now,
        ),
      );
      if (sourcePresentation.isNotEmpty) {
        await into(projectPresentationRecords).insert(
          ProjectPresentationRecordsCompanion.insert(
            projectId: projectId,
            followsGlobal: Value(
              sourcePresentation['followsGlobal'] as bool? ?? true,
            ),
            profileJson: Value(
              encodeJson(sourcePresentation['profile'] ?? const {}),
            ),
            updatedAt: sourcePresentation['updatedAt'] == null
                ? now
                : _date(
                    sourcePresentation['updatedAt'],
                    'projectPresentation.updatedAt',
                  ),
          ),
        );
      }

      for (final row in records['branches']!) {
        await into(branchRecords).insert(
          BranchRecordsCompanion.insert(
            id: mappedId(row['id'], 'branches.id'),
            projectId: projectId,
            name: _string(row['name'], 'branches.name'),
            parentBranchId: Value(
              row['parentBranchId'] == null
                  ? null
                  : mappedId(row['parentBranchId'], 'branches.parentBranchId'),
            ),
            forkEventId: Value(
              row['forkEventId'] == null
                  ? null
                  : mappedId(row['forkEventId'], 'branches.forkEventId'),
            ),
            forkSequence: Value((row['forkSequence'] as num?)?.toInt()),
            createdAt: _date(row['createdAt'], 'branches.createdAt'),
          ),
        );
      }

      for (final row in records['canonDocuments']!) {
        await into(canonDocumentRecords).insert(
          CanonDocumentRecordsCompanion.insert(
            id: mappedId(row['id'], 'canonDocuments.id'),
            projectId: projectId,
            title: _string(row['title'], 'canonDocuments.title'),
            body: Value(row['body'] as String? ?? ''),
            status: _string(row['status'], 'canonDocuments.status'),
            disclosureJson: Value(
              encodeJson(
                _remapIds(
                  row['disclosure'] ??
                      const {'tier': 'public', 'audienceIds': <String>[]},
                  idMap,
                ),
              ),
            ),
            sortOrder: Value((row['sortOrder'] as num?)?.toInt() ?? 0),
            updatedAt: _date(row['updatedAt'], 'canonDocuments.updatedAt'),
          ),
        );
      }

      for (final row in records['entityTypes']!) {
        await into(entityTypeRecords).insert(
          EntityTypeRecordsCompanion.insert(
            id: mappedId(row['id'], 'entityTypes.id'),
            projectId: projectId,
            name: _string(row['name'], 'entityTypes.name'),
            icon: Value(row['icon'] as String? ?? 'category'),
            description: Value(row['description'] as String? ?? ''),
            fieldsJson: encodeJson(_remapIds(row['fields'], idMap)),
          ),
        );
      }

      for (final row in records['entities']!) {
        final seat = _map(_remapIds(row['seat'], idMap), 'entities.seat');
        seat['providerProfileId'] = null;
        seat['fallbackProviderProfileId'] = null;
        seat['fallbackEnabled'] = false;
        await into(worldEntityRecords).insert(
          WorldEntityRecordsCompanion.insert(
            id: mappedId(row['id'], 'entities.id'),
            projectId: projectId,
            typeId: mappedId(row['typeId'], 'entities.typeId'),
            name: _string(row['name'], 'entities.name'),
            summary: Value(row['summary'] as String? ?? ''),
            valuesJson: encodeJson(_remapIds(row['values'], idMap)),
            tagsJson: encodeJson(row['tags'] ?? const []),
            seatJson: encodeJson(seat),
            playPolicyJson: Value(
              encodeJson(_remapIds(row['playPolicy'] ?? const {}, idMap)),
            ),
            disclosureJson: Value(
              encodeJson(_remapIds(row['disclosure'] ?? const {}, idMap)),
            ),
            updatedAt: _date(row['updatedAt'], 'entities.updatedAt'),
          ),
        );
      }

      for (final row in records['relations']!) {
        await into(relationRecords).insert(
          RelationRecordsCompanion.insert(
            id: mappedId(row['id'], 'relations.id'),
            projectId: projectId,
            sourceId: mappedId(row['sourceId'], 'relations.sourceId'),
            targetId: mappedId(row['targetId'], 'relations.targetId'),
            type: _string(row['type'], 'relations.type'),
            valuesJson: encodeJson(_remapIds(row['values'], idMap)),
            visibility: _string(row['visibility'], 'relations.visibility'),
          ),
        );
      }

      for (final row in records['rules']!) {
        await into(ruleRecords).insert(
          RuleRecordsCompanion.insert(
            id: mappedId(row['id'], 'rules.id'),
            projectId: projectId,
            name: _string(row['name'], 'rules.name'),
            definitionJson: encodeJson(_remapIds(row['definition'], idMap)),
            enabled: Value(row['enabled'] as bool? ?? true),
            updatedAt: _date(row['updatedAt'], 'rules.updatedAt'),
          ),
        );
      }

      for (final row in records['simulationRuns']!) {
        await into(simulationRunRecords).insert(
          SimulationRunRecordsCompanion.insert(
            id: mappedId(row['id'], 'simulationRuns.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'simulationRuns.branchId'),
            scale: _string(row['scale'], 'simulationRuns.scale'),
            title: _string(row['title'], 'simulationRuns.title'),
            status: _string(row['status'], 'simulationRuns.status'),
            participantIdsJson: encodeJson(
              _remapIds(row['participantIds'], idMap),
            ),
            locationId: Value(
              row['locationId'] == null
                  ? null
                  : idMap[_string(
                          row['locationId'],
                          'simulationRuns.locationId',
                        )] ??
                        row['locationId'] as String,
            ),
            linkedEventId: Value(
              row['linkedEventId'] == null
                  ? null
                  : mappedId(
                      row['linkedEventId'],
                      'simulationRuns.linkedEventId',
                    ),
            ),
            timeUnit: Value(row['timeUnit'] as String?),
            anchorTimeStep: Value(
              (row['anchorTimeStep'] as num?)?.toInt() ?? 0,
            ),
            stepLimit:
                (row['stepLimit'] as num?)?.toInt() ??
                (throw const FormatException('simulationRuns.stepLimit 无效')),
            currentStep: Value((row['currentStep'] as num?)?.toInt() ?? 0),
            createdAt: _date(row['createdAt'], 'simulationRuns.createdAt'),
            completedAt: Value(
              row['completedAt'] == null
                  ? null
                  : _date(row['completedAt'], 'simulationRuns.completedAt'),
            ),
          ),
        );
      }

      for (final row in records['actions']!) {
        await into(actionProposalRecords).insert(
          ActionProposalRecordsCompanion.insert(
            id: mappedId(row['id'], 'actions.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'actions.branchId'),
            simulationRunId: Value(
              row['simulationRunId'] == null
                  ? null
                  : mappedId(row['simulationRunId'], 'actions.simulationRunId'),
            ),
            actorId: mappedId(row['actorId'], 'actions.actorId'),
            actionType: _string(row['actionType'], 'actions.actionType'),
            status: _string(row['status'], 'actions.status'),
            proposalJson: encodeJson(_remapIds(row['proposal'], idMap)),
            createdAt: _date(row['createdAt'], 'actions.createdAt'),
            updatedAt: _date(row['updatedAt'], 'actions.updatedAt'),
          ),
        );
      }

      for (final row in records['events']!) {
        await into(worldEventRecords).insert(
          WorldEventRecordsCompanion.insert(
            id: mappedId(row['id'], 'events.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'events.branchId'),
            sequence:
                (row['sequence'] as num?)?.toInt() ??
                (throw const FormatException('events.sequence 无效')),
            eventType: _string(row['eventType'], 'events.eventType'),
            actorId: Value(
              row['actorId'] == null
                  ? null
                  : mappedId(row['actorId'], 'events.actorId'),
            ),
            sourceActionId: Value(
              row['sourceActionId'] == null
                  ? null
                  : mappedId(row['sourceActionId'], 'events.sourceActionId'),
            ),
            truePayloadJson: encodeJson(_remapIds(row['truePayload'], idMap)),
            publicNarrative: Value(row['publicNarrative'] as String? ?? ''),
            perceptionDeltasJson: encodeJson(
              _remapIds(row['perceptionDeltas'], idMap),
            ),
            randomSeed: Value((row['randomSeed'] as num?)?.toInt()),
            createdAt: _date(row['createdAt'], 'events.createdAt'),
          ),
        );
      }

      for (final row in records['knowledge']!) {
        await into(knowledgeRecords).insert(
          KnowledgeRecordsCompanion.insert(
            id: mappedId(row['id'], 'knowledge.id'),
            projectId: projectId,
            observerId: mappedId(row['observerId'], 'knowledge.observerId'),
            factKey: _string(row['factKey'], 'knowledge.factKey'),
            content: _string(row['content'], 'knowledge.content'),
            confidence: Value((row['confidence'] as num?)?.toDouble() ?? 1),
            visibility: _string(row['visibility'], 'knowledge.visibility'),
            sourceEventId: Value(
              row['sourceEventId'] == null
                  ? null
                  : mappedId(row['sourceEventId'], 'knowledge.sourceEventId'),
            ),
            discoveredAt: _date(row['discoveredAt'], 'knowledge.discoveredAt'),
          ),
        );
      }
      for (final row in records['memorySummaries']!) {
        await into(memorySummaryRecords).insert(
          MemorySummaryRecordsCompanion.insert(
            id: mappedId(row['id'], 'memorySummaries.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'memorySummaries.branchId'),
            kind: _string(row['kind'], 'memorySummaries.kind'),
            title: _string(row['title'], 'memorySummaries.title'),
            content: _string(row['content'], 'memorySummaries.content'),
            startSequence:
                (row['startSequence'] as num?)?.toInt() ??
                (throw const FormatException(
                  'memorySummaries.startSequence 无效',
                )),
            endSequence:
                (row['endSequence'] as num?)?.toInt() ??
                (throw const FormatException('memorySummaries.endSequence 无效')),
            sourceEventIdsJson: encodeJson(
              _remapIds(row['sourceEventIds'], idMap),
            ),
            visibility: _string(
              row['visibility'],
              'memorySummaries.visibility',
            ),
            observerId: Value(
              row['observerId'] == null
                  ? null
                  : mappedId(row['observerId'], 'memorySummaries.observerId'),
            ),
            createdAt: _date(row['createdAt'], 'memorySummaries.createdAt'),
          ),
        );
      }
      for (final row in records['worldMaps']!) {
        await into(worldMapRecords).insert(
          WorldMapRecordsCompanion.insert(
            id: mappedId(row['id'], 'worldMaps.id'),
            projectId: projectId,
            name: _string(row['name'], 'worldMaps.name'),
            baseAttachmentId: Value(
              row['baseAttachmentId'] == null
                  ? null
                  : mappedId(
                      row['baseAttachmentId'],
                      'worldMaps.baseAttachmentId',
                    ),
            ),
            width: Value((row['width'] as num?)?.toInt() ?? 1600),
            height: Value((row['height'] as num?)?.toInt() ?? 900),
            viewportJson: Value(
              encodeJson(_remapIds(row['viewport'] ?? const {}, idMap)),
            ),
            disclosureJson: Value(
              encodeJson(_remapIds(row['disclosure'] ?? const {}, idMap)),
            ),
            updatedAt: _date(row['updatedAt'], 'worldMaps.updatedAt'),
          ),
        );
      }
      for (final row in records['mapLayers']!) {
        await into(mapLayerRecords).insert(
          MapLayerRecordsCompanion.insert(
            id: mappedId(row['id'], 'mapLayers.id'),
            projectId: projectId,
            mapId: mappedId(row['mapId'], 'mapLayers.mapId'),
            name: _string(row['name'], 'mapLayers.name'),
            kind: Value(row['kind'] as String? ?? 'places'),
            sortOrder: Value((row['sortOrder'] as num?)?.toInt() ?? 0),
            visible: Value(row['visible'] as bool? ?? true),
            locked: Value(row['locked'] as bool? ?? false),
            updatedAt: _date(row['updatedAt'], 'mapLayers.updatedAt'),
          ),
        );
      }
      for (final row in records['mapFeatures']!) {
        await into(mapFeatureRecords).insert(
          MapFeatureRecordsCompanion.insert(
            id: mappedId(row['id'], 'mapFeatures.id'),
            projectId: projectId,
            mapId: mappedId(row['mapId'], 'mapFeatures.mapId'),
            layerId: mappedId(row['layerId'], 'mapFeatures.layerId'),
            kind: _string(row['kind'], 'mapFeatures.kind'),
            label: _string(row['label'], 'mapFeatures.label'),
            geometryJson: encodeJson(
              _remapIds(row['geometry'] ?? const {}, idMap),
            ),
            styleJson: Value(
              encodeJson(_remapIds(row['style'] ?? const {}, idMap)),
            ),
            linkedRefsJson: Value(
              encodeJson(_remapIds(row['linkedRefs'] ?? const [], idMap)),
            ),
            disclosureJson: Value(
              encodeJson(_remapIds(row['disclosure'] ?? const {}, idMap)),
            ),
            sourceEventId: Value(
              row['sourceEventId'] == null
                  ? null
                  : mappedId(row['sourceEventId'], 'mapFeatures.sourceEventId'),
            ),
            updatedAt: _date(row['updatedAt'], 'mapFeatures.updatedAt'),
          ),
        );
      }
      for (final row in records['manuscripts']!) {
        await into(manuscriptRecords).insert(
          ManuscriptRecordsCompanion.insert(
            id: mappedId(row['id'], 'manuscripts.id'),
            projectId: projectId,
            title: _string(row['title'], 'manuscripts.title'),
            synopsis: Value(row['synopsis'] as String? ?? ''),
            status: Value(row['status'] as String? ?? 'draft'),
            sourceBranchId: Value(
              row['sourceBranchId'] == null
                  ? null
                  : mappedId(
                      row['sourceBranchId'],
                      'manuscripts.sourceBranchId',
                    ),
            ),
            updatedAt: _date(row['updatedAt'], 'manuscripts.updatedAt'),
          ),
        );
      }
      for (final row in records['manuscriptSections']!) {
        await into(manuscriptSectionRecords).insert(
          ManuscriptSectionRecordsCompanion.insert(
            id: mappedId(row['id'], 'manuscriptSections.id'),
            projectId: projectId,
            manuscriptId: mappedId(
              row['manuscriptId'],
              'manuscriptSections.manuscriptId',
            ),
            parentSectionId: Value(
              row['parentSectionId'] == null
                  ? null
                  : mappedId(
                      row['parentSectionId'],
                      'manuscriptSections.parentSectionId',
                    ),
            ),
            sortOrder: Value((row['sortOrder'] as num?)?.toInt() ?? 0),
            title: _string(row['title'], 'manuscriptSections.title'),
            bodyMarkdown: Value(row['bodyMarkdown'] as String? ?? ''),
            notes: Value(row['notes'] as String? ?? ''),
            status: Value(row['status'] as String? ?? 'draft'),
            linkedRefsJson: Value(
              encodeJson(_remapIds(row['linkedRefs'] ?? const [], idMap)),
            ),
            sourceBranchId: Value(
              row['sourceBranchId'] == null
                  ? null
                  : mappedId(
                      row['sourceBranchId'],
                      'manuscriptSections.sourceBranchId',
                    ),
            ),
            updatedAt: _date(row['updatedAt'], 'manuscriptSections.updatedAt'),
          ),
        );
      }
      var attachmentBytes = 0;
      for (final row in records['attachments']!) {
        final content = _attachmentContent(row['content']);
        final byteLength =
            (row['byteLength'] as num?)?.toInt() ??
            (throw const FormatException('attachments.byteLength 无效'));
        attachmentBytes += byteLength;
        if (content.isEmpty ||
            content.length != byteLength ||
            content.length > 32 * 1024 * 1024 ||
            attachmentBytes > 256 * 1024 * 1024) {
          throw const FormatException('附件大小无效或超过限制');
        }
        final expectedSha = _string(row['sha256'], 'attachments.sha256');
        final actualSha = _hex((await Sha256().hash(content)).bytes);
        if (expectedSha.length != 64 || expectedSha != actualSha) {
          throw const FormatException('附件 SHA-256 校验失败');
        }
        final rawOwnerKind = row['ownerKind'];
        if (rawOwnerKind is! String) {
          throw const FormatException('attachments.ownerKind 无效');
        }
        AttachmentOwnerKind? ownerKind;
        for (final candidate in AttachmentOwnerKind.values) {
          if (candidate.name == rawOwnerKind) {
            ownerKind = candidate;
            break;
          }
        }
        if (ownerKind == null) {
          throw const FormatException('attachments.ownerKind 无效');
        }
        final rawOwnerId = row['ownerId'];
        if (rawOwnerId != null &&
            (rawOwnerId is! String || rawOwnerId.isEmpty)) {
          throw const FormatException('attachments.ownerId 无效');
        }
        final sourceOwnerId = rawOwnerId as String?;
        if (ownerKind == AttachmentOwnerKind.project) {
          if (sourceOwnerId != null) {
            throw const FormatException('项目级附件所有者无效');
          }
        } else {
          final ownerSection = switch (ownerKind) {
            AttachmentOwnerKind.project => null,
            AttachmentOwnerKind.canonDocument => 'canonDocuments',
            AttachmentOwnerKind.entity => 'entities',
            AttachmentOwnerKind.event => 'events',
            AttachmentOwnerKind.worldMap => 'worldMaps',
          };
          if (sourceOwnerId == null ||
              !sourceIdsBySection[ownerSection]!.contains(sourceOwnerId)) {
            throw const FormatException('附件所有者不存在或类型不匹配');
          }
        }
        await into(attachmentRecords).insert(
          AttachmentRecordsCompanion.insert(
            id: mappedId(row['id'], 'attachments.id'),
            projectId: projectId,
            ownerKind: ownerKind.name,
            ownerId: Value(
              sourceOwnerId == null
                  ? null
                  : mappedId(sourceOwnerId, 'attachments.ownerId'),
            ),
            fileName: _attachmentFileName(row['fileName']),
            mediaType: _attachmentMediaType(row['mediaType']),
            byteLength: byteLength,
            sha256: expectedSha,
            content: content,
            createdAt: _date(row['createdAt'], 'attachments.createdAt'),
          ),
        );
      }
      for (final row in records['visualAssetBindings']!) {
        final sourceOwnerId = row['ownerId'] as String?;
        await into(visualAssetBindingRecords).insert(
          VisualAssetBindingRecordsCompanion.insert(
            id: mappedId(row['id'], 'visualAssetBindings.id'),
            projectId: projectId,
            ownerKind: _string(
              row['ownerKind'],
              'visualAssetBindings.ownerKind',
            ),
            ownerId: Value(
              sourceOwnerId == null
                  ? null
                  : mappedId(sourceOwnerId, 'visualAssetBindings.ownerId'),
            ),
            slot: _string(row['slot'], 'visualAssetBindings.slot'),
            sourceAttachmentId: mappedId(
              row['sourceAttachmentId'],
              'visualAssetBindings.sourceAttachmentId',
            ),
            derivedAttachmentId: Value(
              row['derivedAttachmentId'] == null
                  ? null
                  : mappedId(
                      row['derivedAttachmentId'],
                      'visualAssetBindings.derivedAttachmentId',
                    ),
            ),
            cropJson: Value(
              encodeJson(row['crop'] ?? const <String, Object?>{}),
            ),
            treatmentJson: Value(
              encodeJson(row['treatment'] ?? const <String, Object?>{}),
            ),
            disclosureJson: Value(
              encodeJson(_remapIds(row['disclosure'] ?? const {}, idMap)),
            ),
            themeOverridesJson: Value(
              encodeJson(row['themeOverrides'] ?? const {}),
            ),
            updatedAt: _date(row['updatedAt'], 'visualAssetBindings.updatedAt'),
          ),
        );
      }
      for (final row in records['workspaceDrafts']!) {
        final sourceBranchId = row['branchId'] as String? ?? '';
        await into(workspaceDraftRecords).insert(
          WorkspaceDraftRecordsCompanion.insert(
            id: mappedId(row['id'], 'workspaceDrafts.id'),
            projectId: projectId,
            branchId: Value(
              sourceBranchId.isEmpty
                  ? ''
                  : mappedId(sourceBranchId, 'workspaceDrafts.branchId'),
            ),
            surface: _string(row['surface'], 'workspaceDrafts.surface'),
            contextKey: Value(
              _remapIds(row['contextKey'] as String? ?? '', idMap) as String,
            ),
            payloadJson: encodeJson(_remapIds(row['payload'], idMap)),
            status: Value(row['status'] as String? ?? 'editing'),
            updatedAt: _date(row['updatedAt'], 'workspaceDrafts.updatedAt'),
          ),
        );
      }
      for (final row in records['interactions']!) {
        await into(interactionRecords).insert(
          InteractionRecordsCompanion.insert(
            id: mappedId(row['id'], 'interactions.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'interactions.branchId'),
            simulationRunId: Value(
              row['simulationRunId'] == null
                  ? null
                  : mappedId(
                      row['simulationRunId'],
                      'interactions.simulationRunId',
                    ),
            ),
            sourceActionId: Value(
              row['sourceActionId'] == null
                  ? null
                  : mappedId(
                      row['sourceActionId'],
                      'interactions.sourceActionId',
                    ),
            ),
            initiatorId: mappedId(
              row['initiatorId'],
              'interactions.initiatorId',
            ),
            targetIdsJson: encodeJson(_remapIds(row['targetIds'], idMap)),
            kind: _string(row['kind'], 'interactions.kind'),
            status: _string(row['status'], 'interactions.status'),
            requestJson: encodeJson(_remapIds(row['request'], idMap)),
            responseJson: Value(
              encodeJson(_remapIds(row['response'] ?? const {}, idMap)),
            ),
            visibility: _string(row['visibility'], 'interactions.visibility'),
            createdAt: _date(row['createdAt'], 'interactions.createdAt'),
            updatedAt: _date(row['updatedAt'], 'interactions.updatedAt'),
          ),
        );
      }
      for (final row in records['chatChannels']!) {
        await into(chatChannelRecords).insert(
          ChatChannelRecordsCompanion.insert(
            id: mappedId(row['id'], 'chatChannels.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'chatChannels.branchId'),
            kind: _string(row['kind'], 'chatChannels.kind'),
            title: _string(row['title'], 'chatChannels.title'),
            memberIdsJson: encodeJson(_remapIds(row['memberIds'], idMap)),
            linkedInteractionId: Value(
              row['linkedInteractionId'] == null
                  ? null
                  : mappedId(
                      row['linkedInteractionId'],
                      'chatChannels.linkedInteractionId',
                    ),
            ),
            createdById: Value(
              row['createdById'] == null
                  ? null
                  : mappedId(row['createdById'], 'chatChannels.createdById'),
            ),
            isActive: Value(row['isActive'] as bool? ?? true),
            createdAt: _date(row['createdAt'], 'chatChannels.createdAt'),
            updatedAt: _date(row['updatedAt'], 'chatChannels.updatedAt'),
          ),
        );
      }
      for (final row in records['chatMessages']!) {
        await into(chatMessageRecords).insert(
          ChatMessageRecordsCompanion.insert(
            id: mappedId(row['id'], 'chatMessages.id'),
            projectId: projectId,
            branchId: mappedId(row['branchId'], 'chatMessages.branchId'),
            channelId: mappedId(row['channelId'], 'chatMessages.channelId'),
            senderId: Value(
              row['senderId'] == null
                  ? null
                  : mappedId(row['senderId'], 'chatMessages.senderId'),
            ),
            body: _string(row['body'], 'chatMessages.body'),
            visibility: _string(row['visibility'], 'chatMessages.visibility'),
            sourceEventId: Value(
              row['sourceEventId'] == null
                  ? null
                  : mappedId(
                      row['sourceEventId'],
                      'chatMessages.sourceEventId',
                    ),
            ),
            deliverAt: _date(row['deliverAt'], 'chatMessages.deliverAt'),
            createdAt: _date(row['createdAt'], 'chatMessages.createdAt'),
          ),
        );
      }
    });
    await rebuildSearchIndex(projectId);
    return projectId;
  }
}

Uint8List _attachmentContent(Object? value) {
  if (value is! String) {
    throw const FormatException('attachments.content 缺失');
  }
  try {
    return base64Decode(value);
  } on FormatException {
    throw const FormatException('attachments.content 不是有效 Base64');
  }
}

String _hex(List<int> bytes) =>
    bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();

String _attachmentFileName(Object? value) {
  final name = _string(value, 'attachments.fileName').trim();
  if (name.length > 255 ||
      name.contains('/') ||
      name.contains('\\') ||
      name.contains('\x00') ||
      name == '.' ||
      name == '..') {
    throw const FormatException('attachments.fileName 无效');
  }
  return name;
}

String _attachmentMediaType(Object? value) {
  final mediaType = _string(
    value,
    'attachments.mediaType',
  ).trim().toLowerCase();
  if (mediaType.length > 255 ||
      !RegExp(
        r'^[a-z0-9][a-z0-9!#$&^_.+-]*/[a-z0-9][a-z0-9!#$&^_.+-]*$',
      ).hasMatch(mediaType)) {
    throw const FormatException('attachments.mediaType 无效');
  }
  return mediaType;
}

Map<String, Object?> _sanitizedSeat(Object? rawSeat) {
  final seat = _map(rawSeat, 'seat');
  seat['providerProfileId'] = null;
  seat['fallbackProviderProfileId'] = null;
  seat['fallbackEnabled'] = false;
  return seat;
}

Object? _sanitizedEventPayload(Object? rawPayload) {
  if (rawPayload is! Map<Object?, Object?>) return rawPayload;
  final payload = rawPayload.map(
    (key, value) => MapEntry(key.toString(), value),
  );
  final rawStateDiff = payload['stateDiff'];
  if (rawStateDiff is! Map<Object?, Object?>) return payload;

  payload['stateDiff'] = rawStateDiff.map((entityId, rawEntityDiff) {
    if (rawEntityDiff is! Map<Object?, Object?>) {
      return MapEntry(entityId.toString(), rawEntityDiff);
    }
    final entityDiff = rawEntityDiff.map(
      (key, value) => MapEntry(key.toString(), value),
    );
    for (final snapshotKey in const ['before', 'after']) {
      final rawSnapshot = entityDiff[snapshotKey];
      if (rawSnapshot is! Map<Object?, Object?>) continue;
      final snapshot = rawSnapshot.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      if (snapshot['seat'] is Map<Object?, Object?>) {
        snapshot['seat'] = _sanitizedSeat(snapshot['seat']);
      }
      entityDiff[snapshotKey] = snapshot;
    }
    return MapEntry(entityId.toString(), entityDiff);
  });
  return payload;
}

Map<String, Object?> _map(Object? value, String label) {
  if (value is! Map<Object?, Object?>) {
    throw FormatException('$label 必须是对象');
  }
  return value.map((key, item) => MapEntry(key.toString(), item));
}

List<Map<String, Object?>> _mapList(Object? value, String label) {
  if (value is! List<Object?>) throw FormatException('$label 必须是数组');
  return value.map((item) => _map(item, label)).toList(growable: false);
}

String _string(Object? value, String label) {
  if (value is! String || value.isEmpty) {
    throw FormatException('$label 必须是非空字符串');
  }
  return value;
}

DateTime _date(Object? value, String label) {
  if (value is! String) throw FormatException('$label 不是有效时间');
  final parsed = DateTime.tryParse(value);
  if (parsed == null) throw FormatException('$label 不是有效时间');
  return parsed.toUtc();
}

Object? _remapIds(Object? value, Map<String, String> idMap) {
  if (value is String) return idMap[value] ?? value;
  if (value is List<Object?>) {
    return value.map((item) => _remapIds(item, idMap)).toList(growable: false);
  }
  if (value is Map<Object?, Object?>) {
    return value.map(
      (key, item) => MapEntry(
        key is String ? idMap[key] ?? key : key.toString(),
        _remapIds(item, idMap),
      ),
    );
  }
  return value;
}
