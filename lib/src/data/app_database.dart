import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import '../generated_content_quality.dart';

part 'app_database.g.dart';
part 'world_studio_store.dart';

class ProviderProfileDeletionImpact {
  const ProviderProfileDeletionImpact({
    required this.primarySeatCount,
    required this.fallbackSeatCount,
    required this.modelPriceCount,
  });

  final int primarySeatCount;
  final int fallbackSeatCount;
  final int modelPriceCount;

  int get affectedSeatCount => primarySeatCount + fallbackSeatCount;
}

class EntityDeletionImpact {
  const EntityDeletionImpact({
    required this.relationCount,
    required this.referencingEntityCount,
    required this.pendingActionCount,
    required this.knowledgeCount,
    required this.memorySummaryCount,
    required this.attachmentCount,
  });

  final int relationCount;
  final int referencingEntityCount;
  final int pendingActionCount;
  final int knowledgeCount;
  final int memorySummaryCount;
  final int attachmentCount;
}

class AttachmentReferenceImpact {
  const AttachmentReferenceImpact({
    required this.visualBindingCount,
    required this.entityFieldCount,
  });

  final int visualBindingCount;
  final int entityFieldCount;

  bool get hasReferences => visualBindingCount > 0 || entityFieldCount > 0;
}

class ProjectRecords extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get currentBranchId => text()();
  TextColumn get settingsJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class BranchRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get name => text()();
  TextColumn get parentBranchId => text().nullable()();
  TextColumn get forkEventId => text().nullable()();
  IntColumn get forkSequence => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CanonDocumentRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get status => text()();
  TextColumn get disclosureJson => text().withDefault(
    const Constant('{"tier":"public","audienceIds":[]}'),
  )();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class EntityTypeRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().withDefault(const Constant('category'))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get fieldsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorldEntityRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get typeId => text()();
  TextColumn get name => text()();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get valuesJson => text()();
  TextColumn get tagsJson => text()();
  TextColumn get seatJson => text()();
  TextColumn get playPolicyJson => text().withDefault(const Constant('{}'))();
  TextColumn get disclosureJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RelationRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get sourceId => text()();
  TextColumn get targetId => text()();
  TextColumn get type => text()();
  TextColumn get valuesJson => text()();
  TextColumn get visibility => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RuleRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get name => text()();
  TextColumn get definitionJson => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ActionProposalRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get simulationRunId => text().nullable()();
  TextColumn get actorId => text()();
  TextColumn get actionType => text()();
  TextColumn get status => text()();
  TextColumn get proposalJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SimulationRunRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get scale => text()();
  TextColumn get title => text()();
  TextColumn get status => text()();
  TextColumn get participantIdsJson => text()();
  TextColumn get locationId => text().nullable()();
  TextColumn get linkedEventId => text().nullable()();
  TextColumn get timeUnit => text().nullable()();
  IntColumn get anchorTimeStep => integer().withDefault(const Constant(0))();
  IntColumn get stepLimit => integer()();
  IntColumn get currentStep => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MemorySummaryRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  IntColumn get startSequence => integer()();
  IntColumn get endSequence => integer()();
  TextColumn get sourceEventIdsJson => text()();
  TextColumn get visibility => text()();
  TextColumn get observerId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorldEventRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  IntColumn get sequence => integer()();
  TextColumn get eventType => text()();
  TextColumn get actorId => text().nullable()();
  TextColumn get sourceActionId => text().nullable()();
  TextColumn get truePayloadJson => text()();
  TextColumn get publicNarrative => text().withDefault(const Constant(''))();
  TextColumn get perceptionDeltasJson => text()();
  IntColumn get randomSeed => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {branchId, sequence},
  ];
}

class KnowledgeRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get observerId => text()();
  TextColumn get factKey => text()();
  TextColumn get content => text()();
  RealColumn get confidence => real().withDefault(const Constant(1))();
  TextColumn get visibility => text()();
  TextColumn get sourceEventId => text().nullable()();
  DateTimeColumn get discoveredAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {projectId, observerId, factKey},
  ];
}

class AttachmentRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get ownerKind => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get fileName => text()();
  TextColumn get mediaType => text()();
  IntColumn get byteLength => integer()();
  TextColumn get sha256 => text()();
  BlobColumn get content => blob()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ProviderProfileRecords extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get providerKind => text()();
  TextColumn get baseUrl => text()();
  TextColumn get defaultModel => text().withDefault(const Constant(''))();
  TextColumn get credentialAlias => text().nullable()();
  TextColumn get settingsJson => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CheckpointRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get eventId => text().nullable()();
  IntColumn get sequence => integer()();
  BlobColumn get snapshotData => blob()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {branchId, sequence},
  ];
}

class ModelPriceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get providerProfileId => text()();
  TextColumn get model => text()();
  RealColumn get inputUsdPerMillion => real()();
  RealColumn get outputUsdPerMillion => real()();
  TextColumn get sourceLabel => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {providerProfileId, model},
  ];
}

class AutoRunRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get simulationRunId => text().nullable()();
  TextColumn get scale => text()();
  TextColumn get status => text()();
  TextColumn get stopReason => text().nullable()();
  TextColumn get detail => text().withDefault(const Constant(''))();
  IntColumn get maxSteps => integer()();
  IntColumn get maxTokens => integer()();
  IntColumn get maxCostMicrousd => integer().nullable()();
  IntColumn get maxConcurrent => integer()();
  IntColumn get completedSteps => integer().withDefault(const Constant(0))();
  IntColumn get inputTokens => integer().withDefault(const Constant(0))();
  IntColumn get outputTokens => integer().withDefault(const Constant(0))();
  IntColumn get totalTokens => integer().withDefault(const Constant(0))();
  IntColumn get costMicrousd => integer().withDefault(const Constant(0))();
  IntColumn get unknownCostCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ModelUsageRecords extends Table {
  TextColumn get id => text()();
  TextColumn get autoRunId => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get simulationRunId => text().nullable()();
  TextColumn get providerProfileId => text()();
  TextColumn get providerKind => text()();
  TextColumn get model => text()();
  TextColumn get requestId => text()();
  IntColumn get inputTokens => integer()();
  IntColumn get outputTokens => integer()();
  IntColumn get totalTokens => integer()();
  IntColumn get costMicrousd => integer().nullable()();
  BoolColumn get estimated => boolean()();
  BoolColumn get fallback => boolean().withDefault(const Constant(false))();
  BoolColumn get succeeded => boolean()();
  TextColumn get outcome => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ArchiveImportRecords extends Table {
  TextColumn get archiveId => text()();
  TextColumn get projectId => text()();
  DateTimeColumn get importedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {archiveId};
}

class SchemaMigrationRecords extends Table {
  IntColumn get version => integer()();
  TextColumn get name => text()();
  DateTimeColumn get appliedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {version};
}

class AppPreferenceRecords extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class ProjectPresentationRecords extends Table {
  TextColumn get projectId => text()();
  BoolColumn get followsGlobal => boolean().withDefault(const Constant(true))();
  TextColumn get profileJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {projectId};
}

class VisualAssetBindingRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get ownerKind => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get slot => text()();
  TextColumn get sourceAttachmentId => text()();
  TextColumn get derivedAttachmentId => text().nullable()();
  TextColumn get cropJson => text().withDefault(const Constant('{}'))();
  TextColumn get treatmentJson => text().withDefault(const Constant('{}'))();
  TextColumn get disclosureJson => text().withDefault(
    const Constant('{"tier":"public","audienceIds":[]}'),
  )();
  TextColumn get themeOverridesJson =>
      text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {projectId, ownerKind, ownerId, slot},
  ];
}

class WorkspaceDraftRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text().withDefault(const Constant(''))();
  TextColumn get surface => text()();
  TextColumn get contextKey => text().withDefault(const Constant(''))();
  TextColumn get payloadJson => text()();
  TextColumn get status => text().withDefault(const Constant('editing'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {projectId, branchId, surface, contextKey},
  ];
}

class ChatChannelRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get memberIdsJson => text()();
  TextColumn get linkedInteractionId => text().nullable()();
  TextColumn get createdById => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ChatMessageRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get channelId => text()();
  TextColumn get senderId => text().nullable()();
  TextColumn get body => text()();
  TextColumn get visibility => text()();
  TextColumn get sourceEventId => text().nullable()();
  DateTimeColumn get deliverAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class InteractionRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get branchId => text()();
  TextColumn get simulationRunId => text().nullable()();
  TextColumn get sourceActionId => text().nullable()();
  TextColumn get initiatorId => text()();
  TextColumn get targetIdsJson => text()();
  TextColumn get kind => text()();
  TextColumn get status => text()();
  TextColumn get requestJson => text()();
  TextColumn get responseJson => text().withDefault(const Constant('{}'))();
  TextColumn get visibility => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorldMapRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get name => text()();
  TextColumn get baseAttachmentId => text().nullable()();
  IntColumn get width => integer().withDefault(const Constant(1600))();
  IntColumn get height => integer().withDefault(const Constant(900))();
  TextColumn get viewportJson => text().withDefault(
    const Constant('{"scale":1.0,"offsetX":0.0,"offsetY":0.0}'),
  )();
  TextColumn get disclosureJson => text().withDefault(
    const Constant('{"tier":"public","audienceIds":[]}'),
  )();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MapLayerRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get mapId => text()();
  TextColumn get name => text()();
  TextColumn get kind => text().withDefault(const Constant('places'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get visible => boolean().withDefault(const Constant(true))();
  BoolColumn get locked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MapFeatureRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get mapId => text()();
  TextColumn get layerId => text()();
  TextColumn get kind => text()();
  TextColumn get label => text()();
  TextColumn get geometryJson => text()();
  TextColumn get styleJson => text().withDefault(const Constant('{}'))();
  TextColumn get linkedRefsJson => text().withDefault(const Constant('[]'))();
  TextColumn get disclosureJson => text().withDefault(
    const Constant('{"tier":"public","audienceIds":[]}'),
  )();
  TextColumn get sourceEventId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ManuscriptRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get title => text()();
  TextColumn get synopsis => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get sourceBranchId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ManuscriptSectionRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get manuscriptId => text()();
  TextColumn get parentSectionId => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get title => text()();
  TextColumn get bodyMarkdown => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get linkedRefsJson => text().withDefault(const Constant('[]'))();
  TextColumn get sourceBranchId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorldSearchResult {
  const WorldSearchResult({
    required this.kind,
    required this.recordId,
    required this.title,
    required this.snippet,
    required this.rank,
  });

  final String kind;
  final String recordId;
  final String title;
  final String snippet;
  final double rank;
}

@DriftDatabase(
  tables: [
    ProjectRecords,
    BranchRecords,
    CanonDocumentRecords,
    EntityTypeRecords,
    WorldEntityRecords,
    RelationRecords,
    RuleRecords,
    SimulationRunRecords,
    MemorySummaryRecords,
    ActionProposalRecords,
    WorldEventRecords,
    KnowledgeRecords,
    AttachmentRecords,
    ProviderProfileRecords,
    CheckpointRecords,
    ModelPriceRecords,
    AutoRunRecords,
    ModelUsageRecords,
    ArchiveImportRecords,
    SchemaMigrationRecords,
    AppPreferenceRecords,
    ProjectPresentationRecords,
    VisualAssetBindingRecords,
    WorkspaceDraftRecords,
    ChatChannelRecords,
    ChatMessageRecords,
    InteractionRecords,
    WorldMapRecords,
    MapLayerRecords,
    MapFeatureRecords,
    ManuscriptRecords,
    ManuscriptSectionRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  final Uuid _uuid = const Uuid();

  static const checkpointInterval = 250;

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createSearchIndex();
      await _recordSchemaHistory();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(simulationRunRecords);
        await migrator.addColumn(
          actionProposalRecords,
          actionProposalRecords.simulationRunId,
        );
      }
      if (from < 3) {
        await migrator.createTable(checkpointRecords);
        await _createSearchIndex();
      }
      if (from < 4) {
        await migrator.createTable(modelPriceRecords);
        await migrator.createTable(autoRunRecords);
        await migrator.createTable(modelUsageRecords);
      }
      if (from < 5) {
        await migrator.addColumn(
          simulationRunRecords,
          simulationRunRecords.anchorTimeStep,
        );
        await migrator.createTable(memorySummaryRecords);
      }
      if (from < 6) {
        await migrator.createTable(attachmentRecords);
        await migrator.createTable(archiveImportRecords);
        await migrator.createTable(schemaMigrationRecords);
        await _recordSchemaHistory();
      }
      if (from < 7) {
        await migrator.addColumn(
          canonDocumentRecords,
          canonDocumentRecords.disclosureJson,
        );
        await migrator.addColumn(
          worldEntityRecords,
          worldEntityRecords.playPolicyJson,
        );
        await migrator.addColumn(
          worldEntityRecords,
          worldEntityRecords.disclosureJson,
        );
        await migrator.createTable(workspaceDraftRecords);
        await migrator.createTable(chatChannelRecords);
        await migrator.createTable(chatMessageRecords);
        await migrator.createTable(interactionRecords);
        await _clearLegacyTestWorlds();
        await _recordSchemaHistory();
      }
      if (from < 8) {
        await _stripAiSuggestionReasons();
        await _recordSchemaHistory();
      }
      if (from < 9) {
        await purgeModelPlaceholderChatMessages();
        await _recordSchemaHistory();
      }
      if (from < 10) {
        await _expireSelfDirectedInteractions();
        await _recordSchemaHistory();
      }
      if (from < 11) {
        await migrator.createTable(worldMapRecords);
        await migrator.createTable(mapLayerRecords);
        await migrator.createTable(mapFeatureRecords);
        await _recordSchemaHistory();
      }
      if (from < 12) {
        await migrator.createTable(manuscriptRecords);
        await migrator.createTable(manuscriptSectionRecords);
        await _recordSchemaHistory();
      }
      if (from < 13) {
        await migrator.createTable(appPreferenceRecords);
        await migrator.createTable(projectPresentationRecords);
        await migrator.createTable(visualAssetBindingRecords);
        await _recordSchemaHistory();
      }
    },
    beforeOpen: (details) async {
      await _createSearchIndex();
      await _recordSchemaHistory();
      await (update(
        autoRunRecords,
      )..where((row) => row.status.equals(AutoRunStatus.running.name))).write(
        AutoRunRecordsCompanion(
          status: Value(AutoRunStatus.paused.name),
          stopReason: Value(AutoRunStopReason.appRestarted.name),
          detail: const Value('应用重新启动，自动运行已安全暂停'),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
      if (details.hadUpgrade) {
        final projects = await select(projectRecords).get();
        for (final project in projects) {
          await rebuildSearchIndex(project.id);
        }
      }
    },
  );

  static const schemaMigrationNames = <int, String>{
    1: 'initial-world-storage',
    2: 'simulation-runs',
    3: 'checkpoints-and-search',
    4: 'model-budgets',
    5: 'long-term-memory-and-world-time',
    6: 'attachments-and-import-receipts',
    7: 'game-types-drafts-information-and-social-play',
    8: 'incremental-ai-drafts-and-clean-copy',
    9: 'remove-model-placeholder-chat-messages',
    10: 'expire-self-directed-interactions',
    11: 'living-world-maps',
    12: 'manuscripts-and-reader-projections',
    13: 'appearance-profiles-and-visual-assets',
  };

  Future<void> _expireSelfDirectedInteractions() async {
    final records = await select(interactionRecords).get();
    for (final record in records) {
      final targets = (jsonDecode(record.targetIdsJson) as List<Object?>)
          .whereType<String>()
          .toSet();
      if (!targets.contains(record.initiatorId)) continue;
      final previousResponse = decodeJsonMap(record.responseJson);
      await (update(
        interactionRecords,
      )..where((row) => row.id.equals(record.id))).write(
        InteractionRecordsCompanion(
          status: Value(InteractionStatus.expired.name),
          responseJson: Value(
            encodeJson({
              'body': '检测到发起者与目标方相同，协商已自动作废。',
              if (previousResponse.isNotEmpty)
                'invalidatedResponse': previousResponse,
            }),
          ),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
    }
  }

  Future<void> _stripAiSuggestionReasons() async {
    final documentRows = await select(canonDocumentRecords).get();
    for (final record in documentRows) {
      final cleaned = record.body
          .replaceAll(RegExp(r'\r?\n\r?\n>\s*AI 建议理由：[^\r\n]*'), '')
          .trimRight();
      if (cleaned != record.body) {
        await (update(canonDocumentRecords)
              ..where((row) => row.id.equals(record.id)))
            .write(CanonDocumentRecordsCompanion(body: Value(cleaned)));
      }
    }
    final entityRows = await select(worldEntityRecords).get();
    for (final record in entityRows) {
      final cleaned = record.summary
          .replaceAll(RegExp(r'\r?\n\r?\nAI 建议理由：[^\r\n]*'), '')
          .trimRight();
      if (cleaned != record.summary) {
        await (update(worldEntityRecords)
              ..where((row) => row.id.equals(record.id)))
            .write(WorldEntityRecordsCompanion(summary: Value(cleaned)));
      }
    }
    final relationRows = await select(relationRecords).get();
    for (final record in relationRows) {
      final values = decodeJsonMap(record.valuesJson);
      if (values.remove('aiReason') != null) {
        await (update(
          relationRecords,
        )..where((row) => row.id.equals(record.id))).write(
          RelationRecordsCompanion(valuesJson: Value(encodeJson(values))),
        );
      }
    }
  }

  Future<void> _clearLegacyTestWorlds() async {
    for (final table in const [
      'visual_asset_binding_records',
      'project_presentation_records',
      'manuscript_section_records',
      'manuscript_records',
      'map_feature_records',
      'map_layer_records',
      'world_map_records',
      'chat_message_records',
      'chat_channel_records',
      'interaction_records',
      'workspace_draft_records',
      'model_usage_records',
      'auto_run_records',
      'action_proposal_records',
      'simulation_run_records',
      'knowledge_records',
      'memory_summary_records',
      'checkpoint_records',
      'attachment_records',
      'world_event_records',
      'rule_records',
      'relation_records',
      'world_entity_records',
      'entity_type_records',
      'canon_document_records',
      'branch_records',
      'archive_import_records',
      'project_records',
    ]) {
      await customStatement('DELETE FROM $table');
    }
    await customStatement('DELETE FROM world_search');
  }

  Future<void> _recordSchemaHistory() async {
    final now = DateTime.now().toUtc().toIso8601String();
    for (final entry in schemaMigrationNames.entries) {
      await customStatement(
        '''
          INSERT OR IGNORE INTO schema_migration_records(
            version,
            name,
            applied_at
          ) VALUES (?, ?, ?)
        ''',
        [entry.key, entry.value, now],
      );
    }
  }

  Future<Map<int, String>> loadSchemaMigrationHistory() async {
    final rows = await customSelect(
      'SELECT version, name FROM schema_migration_records ORDER BY version',
    ).get();
    return {
      for (final row in rows)
        row.read<int>('version'): row.read<String>('name'),
    };
  }

  Future<void> _createSearchIndex() {
    return customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS world_search USING fts5(
        kind UNINDEXED,
        record_id UNINDEXED,
        project_id UNINDEXED,
        branch_id UNINDEXED,
        title,
        body,
        search_terms,
        tokenize = 'unicode61'
      )
    ''');
  }

  Stream<List<ProjectRecord>> watchProjects() {
    return (select(
      projectRecords,
    )..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])).watch();
  }

  Future<ProjectRecord?> findProject(String projectId) {
    return (select(
      projectRecords,
    )..where((row) => row.id.equals(projectId))).getSingleOrNull();
  }

  Stream<ProjectRecord?> watchProject(String projectId) {
    return (select(
      projectRecords,
    )..where((row) => row.id.equals(projectId))).watchSingleOrNull();
  }

  Future<String?> loadAppPreference(String key) async {
    final record = await (select(
      appPreferenceRecords,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    return record?.valueJson;
  }

  Stream<String?> watchAppPreference(String key) {
    return (select(appPreferenceRecords)..where((row) => row.key.equals(key)))
        .watchSingleOrNull()
        .map((record) => record?.valueJson);
  }

  Future<void> saveAppPreference({
    required String key,
    required String valueJson,
  }) {
    return into(appPreferenceRecords).insertOnConflictUpdate(
      AppPreferenceRecordsCompanion.insert(
        key: key,
        valueJson: valueJson,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<ProjectPresentationRecord?> loadProjectPresentation(String projectId) {
    return (select(
      projectPresentationRecords,
    )..where((row) => row.projectId.equals(projectId))).getSingleOrNull();
  }

  Stream<ProjectPresentationRecord?> watchProjectPresentation(
    String projectId,
  ) {
    return (select(
      projectPresentationRecords,
    )..where((row) => row.projectId.equals(projectId))).watchSingleOrNull();
  }

  Future<void> saveProjectPresentation({
    required String projectId,
    required bool followsGlobal,
    required String profileJson,
  }) async {
    if (await findProject(projectId) == null) {
      throw StateError('World does not exist');
    }
    await into(projectPresentationRecords).insertOnConflictUpdate(
      ProjectPresentationRecordsCompanion.insert(
        projectId: projectId,
        followsGlobal: Value(followsGlobal),
        profileJson: Value(profileJson),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Stream<List<VisualAssetBindingRecord>> watchVisualAssetBindings({
    required String projectId,
    String? ownerId,
  }) {
    final query = select(visualAssetBindingRecords)
      ..where((row) => row.projectId.equals(projectId));
    if (ownerId != null) {
      query.where((row) => row.ownerId.equals(ownerId));
    }
    return query.watch();
  }

  Future<List<VisualAssetBindingRecord>> loadVisualAssetBindings(
    String projectId,
  ) {
    return (select(
      visualAssetBindingRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
  }

  Future<VisualAssetBindingRecord?> findVisualAssetBinding({
    required String projectId,
    required String ownerKind,
    String? ownerId,
    required String slot,
  }) {
    final query = select(visualAssetBindingRecords)
      ..where(
        (row) =>
            row.projectId.equals(projectId) &
            row.ownerKind.equals(ownerKind) &
            row.slot.equals(slot),
      );
    query.where(
      (row) =>
          ownerId == null ? row.ownerId.isNull() : row.ownerId.equals(ownerId),
    );
    return query.getSingleOrNull();
  }

  Future<void> saveVisualAssetBinding(
    VisualAssetBindingRecordsCompanion binding,
  ) async {
    await transaction(() async {
      await (delete(visualAssetBindingRecords)..where(
            (row) =>
                row.projectId.equals(binding.projectId.value) &
                row.ownerKind.equals(binding.ownerKind.value) &
                row.slot.equals(binding.slot.value) &
                (binding.ownerId.value == null
                    ? row.ownerId.isNull()
                    : row.ownerId.equals(binding.ownerId.value!)),
          ))
          .go();
      await into(visualAssetBindingRecords).insert(binding);
    });
  }

  Future<int> deleteVisualAssetBinding(String id) {
    return (delete(
      visualAssetBindingRecords,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<void> updateProjectSettings({
    required String projectId,
    required Map<String, Object?> settings,
  }) {
    return (update(
      projectRecords,
    )..where((row) => row.id.equals(projectId))).write(
      ProjectRecordsCompanion(
        settingsJson: Value(encodeJson(settings)),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> clearAllWorlds() => transaction(_clearLegacyTestWorlds);

  String workspaceDraftId({
    required String projectId,
    String branchId = '',
    required String surface,
    String contextKey = '',
  }) => '$projectId::$branchId::$surface::$contextKey';

  Future<WorkspaceDraftRecord?> loadWorkspaceDraft({
    required String projectId,
    String branchId = '',
    required String surface,
    String contextKey = '',
  }) {
    return (select(workspaceDraftRecords)..where(
          (row) =>
              row.projectId.equals(projectId) &
              row.branchId.equals(branchId) &
              row.surface.equals(surface) &
              row.contextKey.equals(contextKey),
        ))
        .getSingleOrNull();
  }

  Stream<WorkspaceDraftRecord?> watchWorkspaceDraft({
    required String projectId,
    String branchId = '',
    required String surface,
    String contextKey = '',
  }) {
    return (select(workspaceDraftRecords)..where(
          (row) =>
              row.projectId.equals(projectId) &
              row.branchId.equals(branchId) &
              row.surface.equals(surface) &
              row.contextKey.equals(contextKey),
        ))
        .watchSingleOrNull();
  }

  Future<void> saveWorkspaceDraft({
    required String projectId,
    String branchId = '',
    required String surface,
    String contextKey = '',
    required Map<String, Object?> payload,
    String status = 'editing',
  }) {
    final id = workspaceDraftId(
      projectId: projectId,
      branchId: branchId,
      surface: surface,
      contextKey: contextKey,
    );
    return into(workspaceDraftRecords).insertOnConflictUpdate(
      WorkspaceDraftRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        branchId: Value(branchId),
        surface: surface,
        contextKey: Value(contextKey),
        payloadJson: encodeJson(payload),
        status: Value(status),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<int> deleteWorkspaceDraft({
    required String projectId,
    String branchId = '',
    required String surface,
    String contextKey = '',
  }) {
    return (delete(workspaceDraftRecords)..where(
          (row) =>
              row.projectId.equals(projectId) &
              row.branchId.equals(branchId) &
              row.surface.equals(surface) &
              row.contextKey.equals(contextKey),
        ))
        .go();
  }

  Stream<List<ChatChannelRecord>> watchChatChannels({
    required String projectId,
    required String branchId,
  }) {
    return (select(chatChannelRecords)
          ..where(
            (row) =>
                row.projectId.equals(projectId) &
                row.branchId.equals(branchId) &
                row.isActive.equals(true),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .watch();
  }

  Future<List<ChatChannelRecord>> loadChatChannels({
    required String projectId,
    required String branchId,
  }) {
    return (select(chatChannelRecords)
          ..where(
            (row) =>
                row.projectId.equals(projectId) &
                row.branchId.equals(branchId) &
                row.isActive.equals(true),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .get();
  }

  Stream<List<ChatMessageRecord>> watchChatMessages(String channelId) {
    return (select(chatMessageRecords)
          ..where((row) => row.channelId.equals(channelId))
          ..orderBy([(row) => OrderingTerm.asc(row.deliverAt)]))
        .watch();
  }

  Future<List<ChatMessageRecord>> loadChatMessages(
    String channelId, {
    int limit = 30,
  }) async {
    final rows =
        await (select(chatMessageRecords)
              ..where((row) => row.channelId.equals(channelId))
              ..orderBy([(row) => OrderingTerm.desc(row.deliverAt)])
              ..limit(limit))
            .get();
    return rows.reversed.toList(growable: false);
  }

  Future<int> purgeModelPlaceholderChatMessages() async {
    final messages = await select(chatMessageRecords).get();
    final placeholderIds = messages
        .where((message) => isModelPlaceholderText(message.body))
        .map((message) => message.id)
        .toList(growable: false);
    if (placeholderIds.isEmpty) return 0;
    return (delete(
      chatMessageRecords,
    )..where((row) => row.id.isIn(placeholderIds))).go();
  }

  Future<String> createChatChannel({
    required String projectId,
    required String branchId,
    required ChatChannelKind kind,
    required String title,
    required List<String> memberIds,
    String? createdById,
    String? linkedInteractionId,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc();
    await into(chatChannelRecords).insert(
      ChatChannelRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        branchId: branchId,
        kind: kind.name,
        title: title,
        memberIdsJson: encodeJson(memberIds.toSet().toList()..sort()),
        linkedInteractionId: Value(linkedInteractionId),
        createdById: Value(createdById),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  Future<String> saveChatMessage({
    required String projectId,
    required String branchId,
    required String channelId,
    required String body,
    required VisibilityLevel visibility,
    String? senderId,
    String? sourceEventId,
    DateTime? deliverAt,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc();
    await into(chatMessageRecords).insert(
      ChatMessageRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        branchId: branchId,
        channelId: channelId,
        senderId: Value(senderId),
        body: body,
        visibility: visibility.name,
        sourceEventId: Value(sourceEventId),
        deliverAt: deliverAt ?? now,
        createdAt: now,
      ),
    );
    await (update(chatChannelRecords)..where((row) => row.id.equals(channelId)))
        .write(ChatChannelRecordsCompanion(updatedAt: Value(now)));
    return id;
  }

  Stream<List<InteractionRecord>> watchInteractions({
    required String projectId,
    required String branchId,
  }) {
    return (select(interactionRecords)
          ..where(
            (row) =>
                row.projectId.equals(projectId) & row.branchId.equals(branchId),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .watch();
  }

  Future<List<InteractionRecord>> loadInteractions({
    required String projectId,
    required String branchId,
  }) {
    return (select(interactionRecords)
          ..where(
            (row) =>
                row.projectId.equals(projectId) & row.branchId.equals(branchId),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
        .get();
  }

  Future<String> createInteraction({
    required String projectId,
    required String branchId,
    required String initiatorId,
    required List<String> targetIds,
    required InteractionKind kind,
    required Map<String, Object?> request,
    required VisibilityLevel visibility,
    String? simulationRunId,
    String? sourceActionId,
  }) async {
    final normalizedTargetIds = targetIds.toSet();
    if (normalizedTargetIds.contains(initiatorId)) {
      throw StateError('协商发起者不能同时作为目标方');
    }
    final id = _uuid.v4();
    final now = DateTime.now().toUtc();
    await into(interactionRecords).insert(
      InteractionRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        branchId: branchId,
        simulationRunId: Value(simulationRunId),
        sourceActionId: Value(sourceActionId),
        initiatorId: initiatorId,
        targetIdsJson: encodeJson(normalizedTargetIds.toList()..sort()),
        kind: kind.name,
        status: InteractionStatus.awaitingResponse.name,
        requestJson: encodeJson(request),
        visibility: visibility.name,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  Future<void> respondToInteraction({
    required String interactionId,
    required InteractionStatus status,
    required Map<String, Object?> response,
    String? responderId,
  }) async {
    if (!{
      InteractionStatus.accepted,
      InteractionStatus.rejected,
      InteractionStatus.countered,
      InteractionStatus.expired,
    }.contains(status)) {
      throw ArgumentError.value(status, 'status', '无效的协商回复状态');
    }
    final interaction = await (select(
      interactionRecords,
    )..where((row) => row.id.equals(interactionId))).getSingleOrNull();
    if (interaction == null) throw StateError('协商已经不存在');
    if (responderId == interaction.initiatorId) {
      throw StateError('协商发起者不能回复自己的提案');
    }
    if (responderId == null) {
      await (update(
        interactionRecords,
      )..where((row) => row.id.equals(interactionId))).write(
        InteractionRecordsCompanion(
          status: Value(status.name),
          responseJson: Value(encodeJson(response)),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
      return;
    }
    final targets = (jsonDecode(interaction.targetIdsJson) as List<Object?>)
        .whereType<String>()
        .toSet();
    if (!targets.contains(responderId)) {
      throw StateError('只有该协商的目标方可以回复');
    }
    final existing = decodeJsonMap(interaction.responseJson);
    final rawResponses =
        existing['responses'] as Map<Object?, Object?>? ?? const {};
    final responses = {
      for (final entry in rawResponses.entries)
        entry.key.toString(): entry.value,
      responderId: {'status': status.name, ...response},
    };
    var aggregate = InteractionStatus.awaitingResponse;
    if (targets.every(responses.containsKey)) {
      final statuses = responses.values
          .whereType<Map<Object?, Object?>>()
          .map((value) => value['status'])
          .whereType<String>()
          .toSet();
      aggregate = statuses.contains(InteractionStatus.rejected.name)
          ? InteractionStatus.rejected
          : statuses.contains(InteractionStatus.countered.name)
          ? InteractionStatus.countered
          : InteractionStatus.accepted;
    }
    await (update(
      interactionRecords,
    )..where((row) => row.id.equals(interactionId))).write(
      InteractionRecordsCompanion(
        status: Value(aggregate.name),
        responseJson: Value(encodeJson({'responses': responses})),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<int> commitHostAuthorityChange({
    required String projectId,
    required HostAuthority authority,
    required HostAuthorityKind kind,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('世界不存在');

      final settings = decodeJsonMap(project.settingsJson);
      final rawCurrent = settings['hostAuthority'];
      final current = HostAuthority.fromJson(
        rawCurrent is Map<Object?, Object?>
            ? rawCurrent.map((key, value) => MapEntry(key.toString(), value))
            : const {},
      );
      final nextSettings = Map<String, Object?>.from(settings)
        ..['hostAuthority'] = authority.toJson();
      final now = DateTime.now().toUtc();

      await (update(
        projectRecords,
      )..where((row) => row.id.equals(projectId))).write(
        ProjectRecordsCompanion(
          settingsJson: Value(encodeJson(nextSettings)),
          updatedAt: Value(now),
        ),
      );
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'control.host_authority.changed',
          truePayload: {
            'authorityKind': kind.name,
            'controller': authority.controllerFor(kind).name,
            'settingsDiff': {
              'hostAuthority': {
                'before': current.toJson(),
                'after': authority.toJson(),
              },
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
    });
  }

  Future<int> commitPerspectiveChange({
    required String projectId,
    required PerspectiveMode perspective,
    String? immersiveEntityId,
    Map<String, Object?>? immersiveHost,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('世界不存在');
      String? selectedEntityId;
      if (perspective == PerspectiveMode.immersive) {
        if (immersiveEntityId == null || immersiveEntityId.trim().isEmpty) {
          throw ArgumentError('沉浸视角必须绑定一个实体');
        }
        final entity = await findEntity(immersiveEntityId);
        if (entity == null || entity.projectId != projectId) {
          throw StateError('沉浸视角实体不存在或不属于当前世界');
        }
        selectedEntityId = entity.id;
      }

      final settings = decodeJsonMap(project.settingsJson);
      final beforePerspective =
          settings['perspective'] ?? PerspectiveMode.creator.name;
      final beforeEntityId = settings['immersiveEntityId'];
      final beforeImmersiveHost = settings['immersiveHost'];
      final beforeHostAuthority = settings['hostAuthority'];
      final nextSettings = Map<String, Object?>.from(settings)
        ..['perspective'] = perspective.name;
      if (selectedEntityId == null) {
        nextSettings.remove('immersiveEntityId');
      } else {
        nextSettings['immersiveEntityId'] = selectedEntityId;
      }
      if (immersiveHost != null) {
        nextSettings['immersiveHost'] = immersiveHost;
        nextSettings['hostAuthority'] = const HostAuthority(
          flow: AuthorityController.ai,
          adjudication: AuthorityController.ai,
          narration: AuthorityController.ai,
          canonManagement: AuthorityController.ai,
        ).toJson();
      } else if (perspective == PerspectiveMode.creator &&
          beforeImmersiveHost is Map<Object?, Object?> &&
          beforeImmersiveHost['enabled'] == true) {
        nextSettings['immersiveHost'] = {
          ...beforeImmersiveHost.map(
            (key, value) => MapEntry(key.toString(), value),
          ),
          'enabled': false,
        };
        nextSettings['hostAuthority'] = const HostAuthority(
          flow: AuthorityController.human,
          adjudication: AuthorityController.human,
          narration: AuthorityController.human,
          canonManagement: AuthorityController.human,
        ).toJson();
      }
      final afterImmersiveHost = nextSettings['immersiveHost'];
      final afterHostAuthority = nextSettings['hostAuthority'];
      final now = DateTime.now().toUtc();
      await (update(
        projectRecords,
      )..where((row) => row.id.equals(projectId))).write(
        ProjectRecordsCompanion(
          settingsJson: Value(encodeJson(nextSettings)),
          updatedAt: Value(now),
        ),
      );
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'control.perspective.changed',
          truePayload: {
            'perspective': perspective.name,
            'immersiveEntityId': ?selectedEntityId,
            'hostProviderProfileId':
                (afterImmersiveHost
                    as Map<Object?, Object?>?)?['providerProfileId'],
            'settingsDiff': {
              'perspective': {
                'before': beforePerspective,
                'after': perspective.name,
              },
              'immersiveEntityId': {
                'before': beforeEntityId,
                'after': selectedEntityId,
              },
              if (beforeImmersiveHost != afterImmersiveHost)
                'immersiveHost': {
                  'before': beforeImmersiveHost,
                  'after': afterImmersiveHost,
                },
              if (beforeHostAuthority != afterHostAuthority)
                'hostAuthority': {
                  'before': beforeHostAuthority,
                  'after': afterHostAuthority,
                },
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
    });
  }

  Future<String> createProject({
    required String name,
    String description = '',
    String workspaceMode = 'advanced',
    String contentLanguage = 'zh',
    GameType gameType = GameType.strategy,
    NarrativeDensity narrativeDensity = NarrativeDensity.concise,
  }) async {
    final now = DateTime.now().toUtc();
    final projectId = _uuid.v4();
    final branchId = _uuid.v4();
    final normalizedDescription = description.trim();
    final settings = {
      'perspective': PerspectiveMode.creator.name,
      'scale': SimulationScale.strategic.name,
      'workspaceMode': workspaceMode,
      'contentLanguage': contentLanguage == 'en' ? 'en' : 'zh',
      'gameType': gameType.name,
      'narrativeDensity': narrativeDensity.name,
      'socialSimulationEnabled': true,
      'ambientChatChance': 0.35,
      'hostAuthority': const HostAuthority().toJson(),
      'worldClock': const WorldClockState().toJson(),
      'autoRun': {
        'maxStrategicTurns': 5,
        'maxSceneSteps': 20,
        'maxTokens': 50000,
        'maxConcurrentRequests': 3,
      },
    };

    await transaction(() async {
      await into(projectRecords).insert(
        ProjectRecordsCompanion.insert(
          id: projectId,
          name: name,
          description: Value(normalizedDescription),
          currentBranchId: branchId,
          settingsJson: encodeJson(settings),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await into(branchRecords).insert(
        BranchRecordsCompanion.insert(
          id: branchId,
          projectId: projectId,
          name: contentLanguage == 'en' ? 'Main timeline' : '主时间线',
          createdAt: now,
        ),
      );
      await into(canonDocumentRecords).insert(
        CanonDocumentRecordsCompanion.insert(
          id: _uuid.v4(),
          projectId: projectId,
          title: contentLanguage == 'en' ? 'World Overview' : '世界概览',
          body: Value(
            normalizedDescription.isEmpty
                ? contentLanguage == 'en'
                      ? '# World Overview\n\nStart defining your world here.'
                      : '# 世界概览\n\n从这里开始定义你的世界。'
                : contentLanguage == 'en'
                ? '# World Overview\n\n$normalizedDescription'
                : '# 世界概览\n\n$normalizedDescription',
          ),
          status: CanonStatus.canon.name,
          updatedAt: now,
        ),
      );
    });
    for (final definition in _builtInEntityTypes(
      projectId: projectId,
      gameType: gameType,
      english: contentLanguage == 'en',
    )) {
      await saveEntityType(definition);
    }
    await createChatChannel(
      projectId: projectId,
      branchId: branchId,
      kind: ChatChannelKind.publicLobby,
      title: contentLanguage == 'en' ? 'World Lobby' : '世界大厅',
      memberIds: const [],
    );
    await rebuildSearchIndex(projectId);
    return projectId;
  }

  List<EntityTypeDefinition> _builtInEntityTypes({
    required String projectId,
    required GameType gameType,
    required bool english,
  }) {
    EntityFieldDefinition field(
      String key,
      String zhLabel,
      String enLabel,
      FieldKind kind, {
      DisclosureTier disclosure = DisclosureTier.creatorOnly,
      String zhDescription = '',
      String enDescription = '',
    }) {
      return EntityFieldDefinition(
        key: key,
        label: english ? enLabel : zhLabel,
        kind: kind,
        description: english ? enDescription : zhDescription,
        defaultDisclosure: disclosure,
      );
    }

    final richGovernment = <EntityFieldDefinition>[
      field(
        'history',
        '历史沿革',
        'History',
        FieldKind.longText,
        zhDescription: '按阶段写建国、扩张、改革、战争、危机与当下遗留问题。',
        enDescription:
            'Founding, expansion, reforms, wars, crises, and unresolved legacies.',
      ),
      field(
        'system',
        '政治制度与决策结构',
        'Political system and decision structure',
        FieldKind.longText,
        disclosure: DisclosureTier.public,
        zhDescription: '写清最高权力、决策流程、否决机制、地方权限、继承或选举方式。',
        enDescription:
            'Supreme authority, decision flow, vetoes, local powers, and succession.',
      ),
      field(
        'leadership',
        '领袖与核心集团',
        'Leadership',
        FieldKind.longText,
        zhDescription: '列出关键职位、掌权者、能力、利益、相互依赖与潜在裂痕。',
        enDescription:
            'Key offices, leaders, capabilities, interests, dependencies, and fractures.',
      ),
      field(
        'territoryPopulation',
        '领土、人口与行政区',
        'Territory, population and administration',
        FieldKind.longText,
        disclosure: DisclosureTier.public,
        zhDescription: '给出面积或相对规模、总人口、族群分布、核心区、边疆和行政层级。',
        enDescription:
            'Scale, population, demographics, core regions, frontiers, and administration.',
      ),
      field(
        'economyFinance',
        '经济与财政',
        'Economy and finance',
        FieldKind.longText,
        zhDescription: '写 GDP 或相对体量、税源、预算结构、债务、通胀、就业和财政瓶颈。',
        enDescription:
            'Economic scale, tax base, budget, debt, inflation, employment, and constraints.',
      ),
      field(
        'tradeCurrency',
        '贸易与货币',
        'Trade and currency',
        FieldKind.longText,
        zhDescription: '写货币制度、汇率或信用、主要进出口、贸易伙伴、航线与制裁风险。',
        enDescription:
            'Currency, exchange or credit, imports, exports, partners, routes, and sanctions.',
      ),
      field(
        'militaryScale',
        '军队规模与兵员',
        'Military scale and manpower',
        FieldKind.longText,
        zhDescription: '给出现役、预备役、准军事力量、征募制度、训练水平与真实可用兵力。',
        enDescription:
            'Active, reserve, paramilitary forces, recruitment, training, and usable strength.',
      ),
      field(
        'militaryStructure',
        '军种、编制与装备',
        'Military structure and equipment',
        FieldKind.longText,
        zhDescription: '按军种写主要编制、指挥链、代表装备、战术传统、质量与短板。',
        enDescription:
            'Services, formations, command, representative equipment, doctrine, and weaknesses.',
      ),
      field(
        'mobilizationLogistics',
        '动员与后勤',
        'Mobilization and logistics',
        FieldKind.longText,
        zhDescription: '写动员速度、运输能力、库存、补给线、军工补充和可持续作战时长。',
        enDescription:
            'Mobilization speed, transport, stocks, supply lines, replacements, and endurance.',
      ),
      field(
        'resources',
        '资源与战略储备',
        'Resources and strategic reserves',
        FieldKind.longText,
        zhDescription: '列出能源、粮食、矿产、外汇、关键材料的产地、年产量、库存与缺口。',
        enDescription:
            'Energy, food, minerals, reserves, critical materials, output, stocks, and gaps.',
      ),
      field('industries', '主要工业', 'Major industries', FieldKind.list),
      field(
        'productOutputs',
        '主流产品及产量',
        'Major products and output',
        FieldKind.longText,
        zhDescription: '按产品写当前产量、最大产能、国内消耗、出口量、主要产区与瓶颈。',
        enDescription:
            'For each product: current and maximum output, consumption, exports, regions, bottlenecks.',
      ),
      field(
        'technologyInfrastructure',
        '科技与基础设施',
        'Technology and infrastructure',
        FieldKind.longText,
        zhDescription: '写关键技术、研发体系、交通、能源、通信、工业设施与地区差异。',
        enDescription:
            'Key technology, R&D, transport, energy, communications, industry, and regional gaps.',
      ),
      field(
        'diplomacy',
        '外交网络',
        'Diplomatic network',
        FieldKind.longText,
        zhDescription: '逐一说明盟友、对手、附庸、中立伙伴、条约义务、争议与可交换筹码。',
        enDescription:
            'Allies, rivals, clients, neutral partners, obligations, disputes, and leverage.',
      ),
      field(
        'internalFactions',
        '内部派系与矛盾',
        'Internal factions and tensions',
        FieldKind.longText,
        zhDescription: '写各派系的社会基础、掌握机构、领袖、目标、联盟与冲突红线。',
        enDescription:
            'Faction bases, institutions, leaders, goals, alliances, and red lines.',
      ),
      field(
        'stability',
        '社会稳定与民意',
        'Stability and public opinion',
        FieldKind.longText,
        zhDescription: '写合法性来源、支持群体、反对力量、地区问题、舆论议题与引爆点。',
        enDescription:
            'Legitimacy, supporters, opposition, regional issues, opinion, and flashpoints.',
      ),
      field(
        'intelligence',
        '情报与反情报能力',
        'Intelligence capabilities',
        FieldKind.longText,
        zhDescription: '写机构、重点方向、海外网络、技术能力、反谍水平、已知优势与盲区。',
        enDescription:
            'Agencies, priorities, foreign networks, technical capacity, counterintelligence, and blind spots.',
      ),
      field('goals', '战略目标', 'Strategic goals', FieldKind.list),
      field('secrets', '机密与伏笔', 'Secrets and hooks', FieldKind.list),
    ];
    final compactGovernment = <EntityFieldDefinition>[
      field(
        'system',
        '制度与定位',
        'System and role',
        FieldKind.longText,
        disclosure: DisclosureTier.public,
      ),
      field('territory', '核心地域', 'Core territory', FieldKind.longText),
      field('resources', '主要资源', 'Key resources', FieldKind.list),
      field('goals', '当前目标', 'Current goals', FieldKind.list),
      field('conflicts', '主要矛盾', 'Key tensions', FieldKind.list),
      field('secrets', '秘密', 'Secrets', FieldKind.list),
    ];
    final richCharacter = <EntityFieldDefinition>[
      field(
        'identity',
        '身份与公开形象',
        'Identity and public image',
        FieldKind.longText,
        disclosure: DisclosureTier.public,
        zhDescription: '写公开身份、社会位置、职责、外界印象，以及不同圈层如何称呼此人。',
        enDescription:
            'Public identity, standing, duties, reputation, and how different circles see them.',
      ),
      field(
        'appearance',
        '外貌与习惯',
        'Appearance and habits',
        FieldKind.longText,
        zhDescription: '写可辨识外貌、衣着、动作、语气、日常习惯和压力下的身体反应。',
        enDescription:
            'Distinctive appearance, dress, movement, voice, habits, and stress tells.',
      ),
      field(
        'upbringing',
        '出生与成长',
        'Origins and upbringing',
        FieldKind.longText,
        zhDescription: '写家庭、阶层、地域、教育、重要照料者，以及这些经历留下的判断习惯。',
        enDescription:
            'Family, class, place, education, caregivers, and lasting habits of judgment.',
      ),
      field(
        'history',
        '关键经历',
        'Defining history',
        FieldKind.longText,
        zhDescription: '按时间写转折、成功、失败、创伤、债务和至今仍影响选择的旧事。',
        enDescription:
            'Turning points, successes, failures, trauma, debts, and unresolved history.',
      ),
      field(
        'personality',
        '性格与行为方式',
        'Personality and behavior',
        FieldKind.longText,
        zhDescription: '分别写平时、冲突、恐惧、得势和失控时的行为，不只列性格词。',
        enDescription:
            'Behavior in ordinary life, conflict, fear, power, and loss of control.',
      ),
      field(
        'values',
        '价值观与底线',
        'Values and boundaries',
        FieldKind.longText,
        zhDescription: '写此人认为什么值得牺牲、绝不接受什么，以及现实利益如何动摇原则。',
        enDescription:
            'What deserves sacrifice, hard boundaries, and how interests test principles.',
      ),
      field(
        'abilities',
        '能力、专长与弱点',
        'Abilities and weaknesses',
        FieldKind.longText,
        zhDescription: '写技能水平、经验来源、可靠优势、条件限制、盲点和会付出的代价。',
        enDescription:
            'Skill level, experience, reliable strengths, constraints, blind spots, and costs.',
      ),
      field(
        'relationships',
        '社会关系',
        'Relationships',
        FieldKind.longText,
        zhDescription: '逐人写关系历史、亲密度、权力差、信任、隐瞒、需求和可能破裂的条件。',
        enDescription:
            'History, closeness, power, trust, concealment, needs, and breaking points.',
      ),
      field(
        'possessions',
        '财产与装备',
        'Possessions and equipment',
        FieldKind.longText,
      ),
      field('health', '健康与精神状态', 'Health and mental state', FieldKind.longText),
      field(
        'reputation',
        '声望与社会身份',
        'Reputation and standing',
        FieldKind.longText,
      ),
      field('publicGoals', '公开目标', 'Public goals', FieldKind.list),
      field(
        'trueMotives',
        '真实动机',
        'True motives',
        FieldKind.longText,
        zhDescription: '区分口头目标、真正需求、自己尚未承认的欲望，以及愿意付出的代价。',
        enDescription:
            'Stated goals, true needs, unacknowledged desires, and acceptable costs.',
      ),
      field(
        'fears',
        '恐惧与禁区',
        'Fears and red lines',
        FieldKind.longText,
        zhDescription: '写具体触发条件、防御反应、最害怕失去什么，以及被逼到极限时会怎样。',
        enDescription:
            'Triggers, defenses, feared losses, and behavior at the limit.',
      ),
      field('secrets', '秘密', 'Secrets', FieldKind.list),
      field(
        'currentSituation',
        '当前处境',
        'Current situation',
        FieldKind.longText,
        zhDescription: '写眼下地点、身份压力、资源、承诺、威胁、正在推进的计划与截止时间。',
        enDescription:
            'Current location, pressures, resources, commitments, threats, plans, and deadlines.',
      ),
      field(
        'decisionLogic',
        '决策逻辑',
        'Decision logic',
        FieldKind.longText,
        zhDescription: '写信息不足时如何判断、优先级、风险偏好、对不同对象的例外与可预测反应。',
        enDescription:
            'Decision-making under uncertainty, priorities, risk appetite, exceptions, and predictable reactions.',
      ),
    ];
    final compactCharacter = <EntityFieldDefinition>[
      field(
        'role',
        '身份与定位',
        'Identity and role',
        FieldKind.longText,
        disclosure: DisclosureTier.public,
      ),
      field('affiliation', '所属与关系', 'Affiliation', FieldKind.longText),
      field('goals', '目标', 'Goals', FieldKind.list),
      field('strengths', '能力与优势', 'Strengths', FieldKind.list),
      field('conflicts', '矛盾与弱点', 'Weaknesses', FieldKind.list),
      field('secrets', '秘密与伏笔', 'Secrets and hooks', FieldKind.list),
    ];
    return [
      EntityTypeDefinition(
        id: _uuid.v4(),
        projectId: projectId,
        name: english ? 'Government' : '政权',
        icon: 'account_balance',
        description: english
            ? 'States, regimes, organizations and political powers'
            : '国家、政权、组织和政治势力',
        fields: gameType == GameType.strategy
            ? richGovernment
            : compactGovernment,
      ),
      EntityTypeDefinition(
        id: _uuid.v4(),
        projectId: projectId,
        name: english ? 'Character' : '角色',
        icon: 'person',
        description: english
            ? 'People, agents and important characters'
            : '人物、代理人和关键角色',
        fields: gameType == GameType.character
            ? richCharacter
            : compactCharacter,
      ),
    ];
  }

  /// Permanently removes one world and every record scoped to it.
  ///
  /// Provider profiles, credentials and model prices are global settings and
  /// are deliberately left untouched.
  Future<bool> deleteProject(String projectId) {
    final normalizedId = projectId.trim();
    if (normalizedId.isEmpty) {
      throw ArgumentError.value(projectId, 'projectId', '世界 ID 不能为空');
    }
    return transaction(() async {
      final project = await findProject(normalizedId);
      if (project == null) return false;

      await customStatement('DELETE FROM world_search WHERE project_id = ?', [
        normalizedId,
      ]);
      await (delete(
        chatMessageRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        chatChannelRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        interactionRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        workspaceDraftRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        visualAssetBindingRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        projectPresentationRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        modelUsageRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        autoRunRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        actionProposalRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        simulationRunRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        knowledgeRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        memorySummaryRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        checkpointRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        worldEventRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        relationRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        manuscriptSectionRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        manuscriptRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        mapFeatureRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        mapLayerRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        worldMapRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        attachmentRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        worldEntityRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        entityTypeRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        ruleRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        canonDocumentRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        branchRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      await (delete(
        archiveImportRecords,
      )..where((row) => row.projectId.equals(normalizedId))).go();
      final deleted = await (delete(
        projectRecords,
      )..where((row) => row.id.equals(normalizedId))).go();
      return deleted == 1;
    });
  }

  Stream<List<CanonDocumentRecord>> watchCanonDocuments(String projectId) {
    return (select(canonDocumentRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
        .watch();
  }

  Future<List<CanonDocumentRecord>> loadCanonDocuments(String projectId) {
    return (select(canonDocumentRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
        .get();
  }

  Future<void> saveCanonDocument({
    required String id,
    required String projectId,
    required String title,
    required String body,
    required CanonStatus status,
    int sortOrder = 0,
  }) async {
    await into(canonDocumentRecords).insertOnConflictUpdate(
      CanonDocumentRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        title: title,
        body: Value(body),
        status: status.name,
        sortOrder: Value(sortOrder),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    await _upsertSearchDocument(
      kind: 'canon',
      recordId: id,
      projectId: projectId,
      title: title,
      body: body,
    );
  }

  Future<int> commitCanonDocument({
    required String id,
    required String projectId,
    required String title,
    required String body,
    required CanonStatus status,
    int sortOrder = 0,
  }) {
    final after = {
      'id': id,
      'projectId': projectId,
      'title': title,
      'body': body,
      'status': status.name,
      'sortOrder': sortOrder,
    };
    return _commitEditorSnapshot(
      projectId: projectId,
      recordId: id,
      recordName: title,
      createdEventType: 'canon.document.created',
      updatedEventType: 'canon.document.updated',
      diffKey: 'canonDocumentDiff',
      loadBefore: () async {
        final existing = await (select(
          canonDocumentRecords,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (existing == null) return null;
        if (existing.projectId != projectId) {
          throw StateError('世界文档 ID 已被其他世界使用');
        }
        return _canonDocumentSnapshot(existing);
      },
      after: after,
      write: () => saveCanonDocument(
        id: id,
        projectId: projectId,
        title: title,
        body: body,
        status: status,
        sortOrder: sortOrder,
      ),
    );
  }

  Stream<List<EntityTypeRecord>> watchEntityTypes(String projectId) {
    return (select(entityTypeRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.name)]))
        .watch();
  }

  Future<List<EntityTypeRecord>> loadEntityTypes(String projectId) {
    return (select(entityTypeRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.name)]))
        .get();
  }

  Future<void> saveEntityType(EntityTypeDefinition definition) async {
    final fieldsJson = encodeJson(
      definition.fields.map((field) => field.toJson()).toList(),
    );
    await into(entityTypeRecords).insertOnConflictUpdate(
      EntityTypeRecordsCompanion.insert(
        id: definition.id,
        projectId: definition.projectId,
        name: definition.name,
        icon: Value(definition.icon),
        description: Value(definition.description),
        fieldsJson: fieldsJson,
      ),
    );
    await _upsertSearchDocument(
      kind: 'entityType',
      recordId: definition.id,
      projectId: definition.projectId,
      title: definition.name,
      body: '${definition.description}\n$fieldsJson',
    );
  }

  Future<int> commitEntityType(EntityTypeDefinition definition) {
    return _commitEditorSnapshot(
      projectId: definition.projectId,
      recordId: definition.id,
      recordName: definition.name,
      createdEventType: 'entity_type.created',
      updatedEventType: 'entity_type.updated',
      diffKey: 'entityTypeDiff',
      loadBefore: () async {
        final existing = await (select(
          entityTypeRecords,
        )..where((row) => row.id.equals(definition.id))).getSingleOrNull();
        if (existing == null) return null;
        if (existing.projectId != definition.projectId) {
          throw StateError('实体类型 ID 已被其他世界使用');
        }
        return _entityTypeSnapshot(existing);
      },
      after: definition.toJson(),
      write: () => saveEntityType(definition),
    );
  }

  Stream<List<WorldEntityRecord>> watchEntities(String projectId) {
    return (select(worldEntityRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.name)]))
        .watch();
  }

  Stream<List<RelationRecord>> watchRelations(String projectId) {
    return (select(
      relationRecords,
    )..where((row) => row.projectId.equals(projectId))).watch();
  }

  Future<List<RelationRecord>> loadRelations(String projectId) {
    return (select(
      relationRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
  }

  Future<void> saveRelation(RelationEdge relation) async {
    final valuesJson = encodeJson(relation.values);
    await into(relationRecords).insertOnConflictUpdate(
      RelationRecordsCompanion.insert(
        id: relation.id,
        projectId: relation.projectId,
        sourceId: relation.sourceId,
        targetId: relation.targetId,
        type: relation.type,
        valuesJson: valuesJson,
        visibility: relation.visibility.name,
      ),
    );
    await _upsertSearchDocument(
      kind: 'relation',
      recordId: relation.id,
      projectId: relation.projectId,
      title: relation.type,
      body:
          '${relation.sourceId} ${relation.targetId} '
          '${relation.visibility.name} $valuesJson',
    );
  }

  Future<int> commitRelation(RelationEdge relation) {
    return _commitEditorSnapshot(
      projectId: relation.projectId,
      recordId: relation.id,
      recordName: relation.type,
      createdEventType: 'relation.created',
      updatedEventType: 'relation.updated',
      diffKey: 'relationDiff',
      loadBefore: () async {
        final existing = await (select(
          relationRecords,
        )..where((row) => row.id.equals(relation.id))).getSingleOrNull();
        if (existing == null) return null;
        if (existing.projectId != relation.projectId) {
          throw StateError('关系 ID 已被其他世界使用');
        }
        return _relationSnapshot(existing);
      },
      after: _relationSnapshotFromDomain(relation),
      write: () async {
        final endpoints =
            await (select(worldEntityRecords)..where(
                  (row) => row.id.isIn([relation.sourceId, relation.targetId]),
                ))
                .get();
        if (endpoints.length != {relation.sourceId, relation.targetId}.length ||
            endpoints.any((row) => row.projectId != relation.projectId)) {
          throw StateError('关系端点不存在或不属于当前世界');
        }
        await saveRelation(relation);
      },
    );
  }

  Future<int> deleteRelation({
    required String projectId,
    required String relationId,
  }) {
    return _commitEditorDeletion(
      projectId: projectId,
      recordId: relationId,
      deletedEventType: 'relation.deleted',
      diffKey: 'relationDiff',
      loadBefore: () async {
        final existing = await (select(
          relationRecords,
        )..where((row) => row.id.equals(relationId))).getSingleOrNull();
        if (existing == null) return null;
        if (existing.projectId != projectId) {
          throw StateError('关系 ID 属于其他世界');
        }
        return _relationSnapshot(existing);
      },
      recordName: (snapshot) => snapshot['type'] as String? ?? relationId,
      deleteRecord: () async {
        await (delete(relationRecords)..where(
              (row) =>
                  row.id.equals(relationId) & row.projectId.equals(projectId),
            ))
            .go();
        await _deleteSearchDocument(
          kind: 'relation',
          recordId: relationId,
          projectId: projectId,
        );
      },
    );
  }

  Future<List<WorldEntityRecord>> loadEntities(String projectId) {
    return (select(
      worldEntityRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
  }

  Future<WorldEntityRecord?> findEntity(String entityId) {
    return (select(
      worldEntityRecords,
    )..where((row) => row.id.equals(entityId))).getSingleOrNull();
  }

  Future<void> saveEntity(WorldEntity entity) async {
    final valuesJson = encodeJson(entity.values);
    final tags = entity.tags.toList(growable: false)..sort();
    await into(worldEntityRecords).insertOnConflictUpdate(
      WorldEntityRecordsCompanion.insert(
        id: entity.id,
        projectId: entity.projectId,
        typeId: entity.typeId,
        name: entity.name,
        summary: Value(entity.summary),
        valuesJson: valuesJson,
        tagsJson: encodeJson(tags),
        seatJson: encodeJson(entity.seat.toJson()),
        playPolicyJson: Value(encodeJson(entity.playPolicy.toJson())),
        disclosureJson: Value(encodeJson(entity.disclosure.toJson())),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    await _upsertSearchDocument(
      kind: 'entity',
      recordId: entity.id,
      projectId: entity.projectId,
      title: entity.name,
      body: '${entity.summary}\n${tags.join(' ')}\n$valuesJson',
    );
  }

  Future<EntityDeletionImpact> inspectEntityDeletion({
    required String projectId,
    required String entityId,
  }) async {
    final entity = await findEntity(entityId);
    if (entity == null || entity.projectId != projectId) {
      throw StateError('待删除的人物或政权不存在');
    }
    final relations =
        await (select(relationRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  (row.sourceId.equals(entityId) |
                      row.targetId.equals(entityId)),
            ))
            .get();
    final otherEntities =
        await (select(worldEntityRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  row.id.equals(entityId).not(),
            ))
            .get();
    final pendingActions = await _pendingActionsReferencingEntity(
      projectId: projectId,
      entityId: entityId,
    );
    final knowledge =
        await (select(knowledgeRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  row.observerId.equals(entityId),
            ))
            .get();
    final summaries =
        await (select(memorySummaryRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  row.observerId.equals(entityId),
            ))
            .get();
    final attachments =
        await (select(attachmentRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  row.ownerKind.equals(AttachmentOwnerKind.entity.name) &
                  row.ownerId.equals(entityId),
            ))
            .get();
    return EntityDeletionImpact(
      relationCount: relations.length,
      referencingEntityCount: otherEntities
          .where((record) => _recordReferencesEntity(record, entityId))
          .length,
      pendingActionCount: pendingActions.length,
      knowledgeCount: knowledge.length,
      memorySummaryCount: summaries.length,
      attachmentCount: attachments.length,
    );
  }

  Future<int> deleteEntity({
    required String projectId,
    required String entityId,
  }) {
    return transaction(() async {
      final entity = await findEntity(entityId);
      if (entity == null || entity.projectId != projectId) {
        throw StateError('待删除的人物或政权不存在');
      }

      final project = await findProject(projectId);
      if (project == null) throw StateError('人物或政权所属世界不存在');
      final settings = decodeJsonMap(project.settingsJson);
      if (settings['immersiveEntityId'] == entityId) {
        await commitPerspectiveChange(
          projectId: projectId,
          perspective: PerspectiveMode.creator,
        );
      }

      final relations =
          await (select(relationRecords)..where(
                (row) =>
                    row.projectId.equals(projectId) &
                    (row.sourceId.equals(entityId) |
                        row.targetId.equals(entityId)),
              ))
              .get();
      for (final relation in relations) {
        await deleteRelation(projectId: projectId, relationId: relation.id);
      }

      final otherEntities =
          await (select(worldEntityRecords)..where(
                (row) =>
                    row.projectId.equals(projectId) &
                    row.id.equals(entityId).not(),
              ))
              .get();
      for (final record in otherEntities) {
        final currentValues = decodeJsonMap(record.valuesJson);
        final nextValues = _removeEntityReferences(currentValues, entityId);
        if (encodeJson(currentValues) == encodeJson(nextValues)) continue;
        await commitEntityChange(
          _worldEntityFromRecord(record).copyWith(values: nextValues),
          eventType: 'entity.reference.cleaned',
        );
      }

      final pendingActions = await _pendingActionsReferencingEntity(
        projectId: projectId,
        entityId: entityId,
      );
      if (pendingActions.isNotEmpty) {
        await (update(actionProposalRecords)..where(
              (row) => row.id.isIn(pendingActions.map((item) => item.id)),
            ))
            .write(
              ActionProposalRecordsCompanion(
                status: Value(ActionStatus.failed.name),
                updatedAt: Value(DateTime.now().toUtc()),
              ),
            );
      }

      final runs = await (select(
        simulationRunRecords,
      )..where((row) => row.projectId.equals(projectId))).get();
      for (final run in runs) {
        final rawParticipants = jsonDecode(run.participantIdsJson);
        final participants = rawParticipants is List<Object?>
            ? rawParticipants.whereType<String>().toList(growable: true)
            : <String>[];
        final participantChanged = participants.remove(entityId);
        final locationChanged = run.locationId == entityId;
        if (!participantChanged && !locationChanged) continue;
        final terminal = {
          SimulationRunStatus.completed.name,
          SimulationRunStatus.cancelled.name,
        }.contains(run.status);
        final cancelEmptyRun = participants.isEmpty && !terminal;
        await (update(
          simulationRunRecords,
        )..where((row) => row.id.equals(run.id))).write(
          SimulationRunRecordsCompanion(
            participantIdsJson: participantChanged
                ? Value(encodeJson(participants))
                : const Value.absent(),
            locationId: locationChanged
                ? const Value(null)
                : const Value.absent(),
            status: cancelEmptyRun
                ? Value(SimulationRunStatus.cancelled.name)
                : const Value.absent(),
            completedAt: cancelEmptyRun
                ? Value(DateTime.now().toUtc())
                : const Value.absent(),
          ),
        );
      }

      await (delete(knowledgeRecords)..where(
            (row) =>
                row.projectId.equals(projectId) &
                row.observerId.equals(entityId),
          ))
          .go();

      final summaries =
          await (select(memorySummaryRecords)..where(
                (row) =>
                    row.projectId.equals(projectId) &
                    row.observerId.equals(entityId),
              ))
              .get();
      for (final summary in summaries) {
        await _deleteMemorySummary(summary);
      }

      final attachments =
          await (select(attachmentRecords)..where(
                (row) =>
                    row.projectId.equals(projectId) &
                    row.ownerKind.equals(AttachmentOwnerKind.entity.name) &
                    row.ownerId.equals(entityId),
              ))
              .get();
      for (final attachment in attachments) {
        await deleteAttachment(attachment.id);
      }

      return _commitEditorDeletion(
        projectId: projectId,
        recordId: entityId,
        deletedEventType: 'entity.deleted',
        diffKey: 'stateDiff',
        loadBefore: () async {
          final existing = await findEntity(entityId);
          return existing == null ? null : _entitySnapshotFromRecord(existing);
        },
        recordName: (snapshot) => snapshot['name'] as String? ?? entity.name,
        deleteRecord: () async {
          await (delete(worldEntityRecords)..where(
                (row) =>
                    row.id.equals(entityId) & row.projectId.equals(projectId),
              ))
              .go();
          await _deleteSearchDocument(
            kind: 'entity',
            recordId: entityId,
            projectId: projectId,
          );
        },
      );
    });
  }

  Future<int> commitEntityChange(
    WorldEntity entity, {
    required String eventType,
    String? actorId,
  }) {
    if (eventType.trim().isEmpty) {
      throw ArgumentError.value(eventType, 'eventType', '事件类型不能为空');
    }
    return transaction(() async {
      final project = await findProject(entity.projectId);
      if (project == null) throw StateError('实体所属世界不存在');

      final existing = await findEntity(entity.id);
      if (existing != null && existing.projectId != entity.projectId) {
        throw StateError('实体 ID 已被其他世界使用');
      }
      final type = await (select(
        entityTypeRecords,
      )..where((row) => row.id.equals(entity.typeId))).getSingleOrNull();
      if (type == null || type.projectId != entity.projectId) {
        throw StateError('实体类型不存在或不属于当前世界');
      }

      final before = existing == null
          ? null
          : _entitySnapshotFromRecord(existing);
      final after = _entitySnapshot(entity);
      final now = DateTime.now().toUtc();
      await saveEntity(entity);
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: entity.projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: eventType,
          actorId: actorId,
          truePayload: {
            'entityId': entity.id,
            'entityName': entity.name,
            'stateDiff': {
              entity.id: {'before': before, 'after': after},
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
    });
  }

  Future<void> saveRule(RuleDefinition rule) async {
    final definitionJson = encodeJson(rule.toJson());
    await into(ruleRecords).insertOnConflictUpdate(
      RuleRecordsCompanion.insert(
        id: rule.id,
        projectId: rule.projectId,
        name: rule.name,
        definitionJson: definitionJson,
        enabled: Value(rule.enabled),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    await _upsertSearchDocument(
      kind: 'rule',
      recordId: rule.id,
      projectId: rule.projectId,
      title: rule.name,
      body: '${rule.description}\n$definitionJson',
    );
  }

  Future<int> commitRule(RuleDefinition rule) {
    return _commitEditorSnapshot(
      projectId: rule.projectId,
      recordId: rule.id,
      recordName: rule.name,
      createdEventType: 'rule.created',
      updatedEventType: 'rule.updated',
      diffKey: 'ruleDiff',
      loadBefore: () async {
        final existing = await (select(
          ruleRecords,
        )..where((row) => row.id.equals(rule.id))).getSingleOrNull();
        if (existing == null) return null;
        if (existing.projectId != rule.projectId) {
          throw StateError('规则 ID 已被其他世界使用');
        }
        return _ruleSnapshot(existing);
      },
      after: rule.toJson(),
      write: () => saveRule(rule),
    );
  }

  Future<int> deleteRule({required String projectId, required String ruleId}) {
    return _commitEditorDeletion(
      projectId: projectId,
      recordId: ruleId,
      deletedEventType: 'rule.deleted',
      diffKey: 'ruleDiff',
      loadBefore: () async {
        final existing = await (select(
          ruleRecords,
        )..where((row) => row.id.equals(ruleId))).getSingleOrNull();
        if (existing == null) return null;
        if (existing.projectId != projectId) {
          throw StateError('规则 ID 属于其他世界');
        }
        return _ruleSnapshot(existing);
      },
      recordName: (snapshot) => snapshot['name'] as String? ?? ruleId,
      deleteRecord: () async {
        await (delete(ruleRecords)..where(
              (row) => row.id.equals(ruleId) & row.projectId.equals(projectId),
            ))
            .go();
        await _deleteSearchDocument(
          kind: 'rule',
          recordId: ruleId,
          projectId: projectId,
        );
      },
    );
  }

  Future<int> _commitEditorSnapshot({
    required String projectId,
    required String recordId,
    required String recordName,
    required String createdEventType,
    required String updatedEventType,
    required String diffKey,
    required Future<Map<String, Object?>?> Function() loadBefore,
    required Map<String, Object?> after,
    required Future<void> Function() write,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('编辑内容所属世界不存在');
      final before = await loadBefore();
      final now = DateTime.now().toUtc();
      await write();
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: before == null ? createdEventType : updatedEventType,
          truePayload: {
            'recordId': recordId,
            'recordName': recordName,
            diffKey: {
              recordId: {'before': before, 'after': after},
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
    });
  }

  Future<int> _commitEditorDeletion({
    required String projectId,
    required String recordId,
    required String deletedEventType,
    required String diffKey,
    required Future<Map<String, Object?>?> Function() loadBefore,
    required String Function(Map<String, Object?> snapshot) recordName,
    required Future<void> Function() deleteRecord,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('编辑内容所属世界不存在');
      final before = await loadBefore();
      if (before == null) throw StateError('待删除的编辑内容不存在');
      final now = DateTime.now().toUtc();
      await deleteRecord();
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: deletedEventType,
          truePayload: {
            'recordId': recordId,
            'recordName': recordName(before),
            diffKey: {
              recordId: {'before': before, 'after': null},
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
        ),
      );
    });
  }

  Stream<List<RuleRecord>> watchRules(String projectId) {
    return (select(ruleRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.name)]))
        .watch();
  }

  Future<List<RuleRecord>> loadEnabledRules(String projectId) {
    return (select(ruleRecords)
          ..where(
            (row) => row.projectId.equals(projectId) & row.enabled.equals(true),
          )
          ..orderBy([
            (row) => OrderingTerm.asc(row.name),
            (row) => OrderingTerm.asc(row.id),
          ]))
        .get();
  }

  Stream<List<MemorySummaryRecord>> watchMemorySummaries(String projectId) {
    return (select(memorySummaryRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([
            (row) => OrderingTerm.desc(row.endSequence),
            (row) => OrderingTerm.desc(row.createdAt),
          ]))
        .watch();
  }

  Future<List<MemorySummaryRecord>> loadMemorySummaries({
    required String projectId,
    String? branchId,
    MemorySummaryKind? kind,
    String? observerId,
    int? limit,
  }) async {
    if (branchId != null) {
      final project = await findProject(projectId);
      if (project == null || project.currentBranchId != branchId) {
        throw StateError('只能读取当前物化分支的长期摘要');
      }
    }
    final query = select(memorySummaryRecords)
      ..where(
        (row) =>
            row.projectId.equals(projectId) &
            (kind == null ? const Constant(true) : row.kind.equals(kind.name)) &
            (observerId == null
                ? row.observerId.isNull()
                : row.observerId.equals(observerId)),
      )
      ..orderBy([
        (row) => OrderingTerm.desc(row.endSequence),
        (row) => OrderingTerm.desc(row.createdAt),
      ]);
    if (limit != null) query.limit(limit);
    return query.get();
  }

  Future<void> saveMemorySummary(MemorySummary summary) async {
    await into(memorySummaryRecords).insertOnConflictUpdate(
      MemorySummaryRecordsCompanion.insert(
        id: summary.id,
        projectId: summary.projectId,
        branchId: summary.branchId,
        kind: summary.kind.name,
        title: summary.title,
        content: summary.content,
        startSequence: summary.startSequence,
        endSequence: summary.endSequence,
        sourceEventIdsJson: encodeJson(summary.sourceEventIds),
        visibility: summary.visibility.name,
        observerId: Value(summary.observerId),
        createdAt: summary.createdAt,
      ),
    );
    await _upsertSearchDocument(
      kind: 'memorySummary',
      recordId: summary.id,
      projectId: summary.projectId,
      branchId: summary.branchId,
      title: summary.title,
      body: summary.content,
    );
  }

  Future<int> commitMemorySummary(MemorySummary summary) {
    if (summary.startSequence < 1 ||
        summary.endSequence < summary.startSequence ||
        summary.content.trim().isEmpty) {
      throw ArgumentError('长期摘要的事件范围或内容无效');
    }
    return transaction(() async {
      final project = await findProject(summary.projectId);
      if (project == null || project.currentBranchId != summary.branchId) {
        throw StateError('长期摘要只能写入当前历史分支');
      }
      final history = await loadBranchHistory(summary.branchId);
      final sourceIds = summary.sourceEventIds.toSet();
      final covered = history
          .where(
            (event) =>
                event.sequence >= summary.startSequence &&
                event.sequence <= summary.endSequence,
          )
          .toList(growable: false);
      if (covered.isEmpty ||
          covered.first.sequence != summary.startSequence ||
          covered.last.sequence != summary.endSequence ||
          !sourceIds.containsAll(covered.map((event) => event.id))) {
        throw StateError('长期摘要引用的事件范围与当前分支不一致');
      }
      final existing = await (select(
        memorySummaryRecords,
      )..where((row) => row.id.equals(summary.id))).getSingleOrNull();
      if (existing != null) throw StateError('长期摘要已经存在');
      await saveMemorySummary(summary);
      return _appendEvent(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: summary.projectId,
          branchId: summary.branchId,
          sequence: 0,
          type: 'memory.summary.created',
          truePayload: {
            'summaryId': summary.id,
            'title': summary.title,
            'memorySummaryDiff': {
              summary.id: {'before': null, 'after': summary.toJson()},
            },
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: summary.createdAt,
        ),
      );
    });
  }

  WorldClockState worldClockFromProject(ProjectRecord project) {
    return WorldClockState.fromJson(
      decodeJsonMap(project.settingsJson)['worldClock'],
    );
  }

  Future<String> createSimulationRun({
    required String projectId,
    required String branchId,
    required SimulationScale scale,
    required String title,
    required List<String> participantIds,
    String? locationId,
    String? linkedEventId,
    String? timeUnit,
    required int stepLimit,
  }) {
    if (stepLimit < 1) {
      throw ArgumentError.value(stepLimit, 'stepLimit', '步骤上限必须大于零');
    }
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null || project.currentBranchId != branchId) {
        throw StateError('只能在当前历史分支创建推演');
      }
      final active =
          await (select(simulationRunRecords)..where(
                (row) =>
                    row.projectId.equals(projectId) &
                    row.branchId.equals(branchId) &
                    row.status.isNotIn({
                      SimulationRunStatus.completed.name,
                      SimulationRunStatus.cancelled.name,
                    }),
              ))
              .getSingleOrNull();
      if (active != null) throw StateError('当前分支已有未完成的推演');
      final id = _uuid.v4();
      final clock = WorldClockState.fromJson(
        decodeJsonMap(project.settingsJson)['worldClock'],
      );
      await into(simulationRunRecords).insert(
        SimulationRunRecordsCompanion.insert(
          id: id,
          projectId: projectId,
          branchId: branchId,
          scale: scale.name,
          title: title,
          status: scale == SimulationScale.scene
              ? SimulationRunStatus.active.name
              : SimulationRunStatus.collecting.name,
          participantIdsJson: encodeJson(participantIds),
          locationId: Value(locationId),
          linkedEventId: Value(linkedEventId),
          timeUnit: Value(timeUnit),
          anchorTimeStep: Value(clock.step),
          stepLimit: stepLimit,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      return id;
    });
  }

  Stream<List<SimulationRunRecord>> watchSimulationRuns(String projectId) {
    return (select(simulationRunRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .watch();
  }

  Future<SimulationRunRecord?> findSimulationRun(String runId) {
    return (select(
      simulationRunRecords,
    )..where((row) => row.id.equals(runId))).getSingleOrNull();
  }

  Future<void> updateSimulationRunStatus({
    required String runId,
    required SimulationRunStatus status,
  }) {
    return (update(
      simulationRunRecords,
    )..where((row) => row.id.equals(runId))).write(
      SimulationRunRecordsCompanion(
        status: Value(status.name),
        completedAt: Value(
          {
                SimulationRunStatus.completed,
                SimulationRunStatus.cancelled,
              }.contains(status)
              ? DateTime.now().toUtc()
              : null,
        ),
      ),
    );
  }

  Future<void> saveActionProposal(ActionProposal proposal) {
    return into(actionProposalRecords).insertOnConflictUpdate(
      ActionProposalRecordsCompanion.insert(
        id: proposal.id,
        projectId: proposal.projectId,
        branchId: proposal.branchId,
        simulationRunId: Value(proposal.simulationRunId),
        actorId: proposal.actorId,
        actionType: proposal.actionType,
        status: proposal.status.name,
        proposalJson: encodeJson({
          'intent': proposal.intent,
          'arguments': proposal.arguments,
          'payload': proposal.payload,
          'targetIds': proposal.targetIds,
          'requestedResources': proposal.requestedResources,
          'initiative': proposal.initiative,
          'visibility': proposal.visibility.name,
        }),
        createdAt: proposal.createdAt,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> saveActionProposals(List<ActionProposal> proposals) {
    return transaction(() async {
      for (final proposal in proposals) {
        await saveActionProposal(proposal);
      }
    });
  }

  Stream<List<ActionProposalRecord>> watchPendingActions(
    String projectId, {
    String? branchId,
    String? simulationRunId,
  }) {
    const terminalStates = {'rejected', 'committed', 'failed'};
    return (select(actionProposalRecords)
          ..where(
            (row) =>
                row.projectId.equals(projectId) &
                (branchId == null
                    ? const Constant(true)
                    : row.branchId.equals(branchId)) &
                (simulationRunId == null
                    ? const Constant(true)
                    : row.simulationRunId.equals(simulationRunId)) &
                row.status.isNotIn(terminalStates),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .watch()
        .map(_sortActionQueue);
  }

  Future<List<ActionProposalRecord>> loadPendingActions({
    required String projectId,
    required String branchId,
    String? simulationRunId,
  }) {
    const terminalStates = {'rejected', 'committed', 'failed'};
    return (select(actionProposalRecords)
          ..where(
            (row) =>
                row.projectId.equals(projectId) &
                row.branchId.equals(branchId) &
                (simulationRunId == null
                    ? const Constant(true)
                    : row.simulationRunId.equals(simulationRunId)) &
                row.status.isNotIn(terminalStates),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .get()
        .then(_sortActionQueue);
  }

  Future<void> updateActionStatus({
    required String actionId,
    required ActionStatus status,
  }) {
    return (update(
      actionProposalRecords,
    )..where((row) => row.id.equals(actionId))).write(
      ActionProposalRecordsCompanion(
        status: Value(status.name),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<int> appendEvent(SimulationEvent event) async {
    return transaction(() => _appendEvent(event));
  }

  Future<List<int>> appendEvents(List<SimulationEvent> events) {
    if (events.isEmpty) return Future.value(const []);
    final projectIds = events.map((event) => event.projectId).toSet();
    final branchIds = events.map((event) => event.branchId).toSet();
    if (projectIds.length != 1 || branchIds.length != 1) {
      throw ArgumentError('批量事件必须属于同一个世界与分支');
    }
    return transaction(() async {
      final sequences = <int>[];
      for (final event in events) {
        sequences.add(await _appendEvent(event));
      }
      return sequences;
    });
  }

  Future<List<int>> commitLifecycleEvents({
    required String projectId,
    required String branchId,
    required List<SimulationEvent> events,
    List<WorldEntity> materializedEntities = const [],
    List<RelationEdge> materializedRelations = const [],
  }) {
    if (events.isEmpty) {
      throw ArgumentError.value(events, 'events', '至少需要一个正式事件');
    }
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null || project.currentBranchId != branchId) {
        throw StateError('生命周期事件只能提交到当前历史分支');
      }
      if (events.any(
        (event) =>
            event.projectId != projectId ||
            event.branchId != branchId ||
            event.sourceActionId != null,
      )) {
        throw StateError('生命周期事件与目标世界或分支不一致');
      }
      await _materializeRuleChanges(
        projectId: projectId,
        entities: materializedEntities,
        relations: materializedRelations,
      );
      final sequences = <int>[];
      for (final event in events) {
        sequences.add(await _appendEvent(event));
      }
      return sequences;
    });
  }

  Future<List<int>> commitAction({
    required String actionId,
    required List<SimulationEvent> events,
    WorldEntity? materializedEntity,
    List<RelationEdge> materializedRelations = const [],
    List<KnowledgeFact> knowledge = const [],
    Map<String, Object?> materializedSettings = const {},
  }) {
    return commitActionBatch(
      actionIds: [actionId],
      events: events,
      materializedEntities: [?materializedEntity],
      materializedRelations: materializedRelations,
      knowledge: knowledge,
      materializedSettings: materializedSettings,
      incrementSceneSteps: 1,
    );
  }

  Future<List<int>> commitActionBatch({
    required List<String> actionIds,
    List<String> rejectedActionIds = const [],
    required List<SimulationEvent> events,
    List<WorldEntity> materializedEntities = const [],
    List<RelationEdge> materializedRelations = const [],
    List<KnowledgeFact> knowledge = const [],
    Map<String, Object?> materializedSettings = const {},
    String? completeRunId,
    int incrementSceneSteps = 0,
  }) {
    if (actionIds.isEmpty && rejectedActionIds.isEmpty) {
      throw ArgumentError('至少需要一个待提交或拒绝的行动');
    }
    if (events.isEmpty) {
      throw ArgumentError.value(events, 'events', '至少需要一个正式事件');
    }
    return transaction(() async {
      final committedIdSet = actionIds.toSet();
      final rejectedIdSet = rejectedActionIds.toSet();
      if (committedIdSet.intersection(rejectedIdSet).isNotEmpty) {
        throw ArgumentError('同一个行动不能同时提交和拒绝');
      }
      final allActionIds = {...committedIdSet, ...rejectedIdSet};
      final actions = await (select(
        actionProposalRecords,
      )..where((row) => row.id.isIn(allActionIds))).get();
      if (actions.length != allActionIds.length) {
        throw StateError('至少一个待提交行动不存在');
      }
      for (final action in actions) {
        if ({
          ActionStatus.rejected.name,
          ActionStatus.committed.name,
          ActionStatus.failed.name,
        }.contains(action.status)) {
          throw StateError('行动已经进入终态，不能重复提交');
        }
      }
      final projectIds = actions.map((action) => action.projectId).toSet();
      final branchIds = actions.map((action) => action.branchId).toSet();
      if (projectIds.length != 1 || branchIds.length != 1) {
        throw StateError('同批行动必须属于同一个世界与历史分支');
      }
      final projectId = projectIds.single;
      final branchId = branchIds.single;
      if (events.any(
        (event) =>
            event.projectId != projectId ||
            event.branchId != branchId ||
            (event.sourceActionId == null
                ? completeRunId == null
                : !committedIdSet.contains(event.sourceActionId)),
      )) {
        throw StateError('正式事件与行动所属世界或分支不一致');
      }

      for (final entity in materializedEntities) {
        if (entity.projectId != projectId) {
          throw StateError('物化实体不属于行动所在世界');
        }
        await saveEntity(entity);
      }
      for (final relation in materializedRelations) {
        if (relation.projectId != projectId) {
          throw StateError('物化关系不属于行动所在世界');
        }
        final existing = await (select(
          relationRecords,
        )..where((row) => row.id.equals(relation.id))).getSingleOrNull();
        if (existing == null || existing.projectId != projectId) {
          throw StateError('物化关系不存在或不属于行动所在世界');
        }
        await saveRelation(relation);
      }
      if (materializedSettings.isNotEmpty) {
        final project = await findProject(projectId);
        if (project == null) throw StateError('行动所在世界不存在');
        final settings = decodeJsonMap(project.settingsJson)
          ..addAll(materializedSettings);
        await (update(
          projectRecords,
        )..where((row) => row.id.equals(projectId))).write(
          ProjectRecordsCompanion(
            settingsJson: Value(encodeJson(settings)),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }
      for (final fact in knowledge) {
        if (fact.projectId != projectId) {
          throw StateError('认知记录不属于行动所在世界');
        }
        await upsertKnowledge(fact);
      }

      final sequences = <int>[];
      for (final event in events) {
        sequences.add(await _appendEvent(event));
      }
      for (final actionId in actionIds) {
        await updateActionStatus(
          actionId: actionId,
          status: ActionStatus.committed,
        );
      }
      for (final actionId in rejectedActionIds) {
        await updateActionStatus(
          actionId: actionId,
          status: ActionStatus.rejected,
        );
      }

      final runIds = actions
          .map((action) => action.simulationRunId)
          .whereType<String>()
          .toSet();
      if (completeRunId != null) {
        if (runIds.length != 1 || runIds.single != completeRunId) {
          throw StateError('宏观行动不属于待完成的同一回合');
        }
        final run = await findSimulationRun(completeRunId);
        if (run == null ||
            run.projectId != projectId ||
            run.branchId != branchId) {
          throw StateError('待完成的推演不存在');
        }
        await (update(
          simulationRunRecords,
        )..where((row) => row.id.equals(completeRunId))).write(
          SimulationRunRecordsCompanion(
            status: Value(SimulationRunStatus.completed.name),
            currentStep: Value(run.currentStep + 1),
            completedAt: Value(DateTime.now().toUtc()),
          ),
        );
      } else if (incrementSceneSteps > 0 && runIds.isNotEmpty) {
        if (runIds.length != 1) throw StateError('场景行动不能跨多个推演');
        final runId = runIds.single;
        final run = await findSimulationRun(runId);
        if (run == null || run.scale != SimulationScale.scene.name) {
          throw StateError('人物场景不存在');
        }
        if (run.currentStep + incrementSceneSteps > run.stepLimit) {
          throw StateError('人物场景已达到步骤上限');
        }
        await (update(
          simulationRunRecords,
        )..where((row) => row.id.equals(runId))).write(
          SimulationRunRecordsCompanion(
            currentStep: Value(run.currentStep + incrementSceneSteps),
          ),
        );
      }
      return sequences;
    });
  }

  Future<int> completeSimulationRun({
    required String runId,
    required SimulationEvent event,
    List<KnowledgeFact> knowledge = const [],
    List<SimulationEvent> generatedEvents = const [],
    List<WorldEntity> materializedEntities = const [],
    List<RelationEdge> materializedRelations = const [],
  }) {
    return transaction(() async {
      final run = await findSimulationRun(runId);
      if (run == null) throw StateError('推演不存在');
      if ({
        SimulationRunStatus.completed.name,
        SimulationRunStatus.cancelled.name,
      }.contains(run.status)) {
        throw StateError('推演已经结束');
      }
      if (event.projectId != run.projectId ||
          event.branchId != run.branchId ||
          event.sourceActionId != null) {
        throw StateError('结束事件与推演不一致');
      }
      if (generatedEvents.any(
        (generated) =>
            generated.projectId != run.projectId ||
            generated.branchId != run.branchId ||
            generated.sourceActionId != null,
      )) {
        throw StateError('规则生成事件与推演不一致');
      }
      final pending =
          await (select(actionProposalRecords)..where(
                (row) =>
                    row.simulationRunId.equals(runId) &
                    row.status.isNotIn({
                      ActionStatus.rejected.name,
                      ActionStatus.committed.name,
                      ActionStatus.failed.name,
                    }),
              ))
              .get();
      if (pending.isNotEmpty) throw StateError('仍有待裁定行动，不能结束推演');
      await _materializeRuleChanges(
        projectId: run.projectId,
        entities: materializedEntities,
        relations: materializedRelations,
      );
      for (final fact in knowledge) {
        if (fact.projectId != run.projectId) {
          throw StateError('认知记录不属于推演所在世界');
        }
        await upsertKnowledge(fact);
      }
      final sequence = await _appendEvent(event);
      for (final generated in generatedEvents) {
        await _appendEvent(generated);
      }
      await (update(
        simulationRunRecords,
      )..where((row) => row.id.equals(runId))).write(
        SimulationRunRecordsCompanion(
          status: Value(SimulationRunStatus.completed.name),
          completedAt: Value(DateTime.now().toUtc()),
        ),
      );
      return sequence;
    });
  }

  Future<void> _materializeRuleChanges({
    required String projectId,
    required List<WorldEntity> entities,
    required List<RelationEdge> relations,
  }) async {
    for (final entity in entities) {
      if (entity.projectId != projectId) {
        throw StateError('规则物化实体不属于目标世界');
      }
      final existing = await findEntity(entity.id);
      if (existing == null || existing.projectId != projectId) {
        throw StateError('规则物化实体不存在或不属于目标世界');
      }
      await saveEntity(entity);
    }
    for (final relation in relations) {
      if (relation.projectId != projectId) {
        throw StateError('规则物化关系不属于目标世界');
      }
      final existing = await (select(
        relationRecords,
      )..where((row) => row.id.equals(relation.id))).getSingleOrNull();
      if (existing == null || existing.projectId != projectId) {
        throw StateError('规则物化关系不存在或不属于目标世界');
      }
      await saveRelation(relation);
    }
  }

  Future<int> _appendEvent(SimulationEvent event) async {
    final branch = await (select(
      branchRecords,
    )..where((row) => row.id.equals(event.branchId))).getSingleOrNull();
    if (branch == null || branch.projectId != event.projectId) {
      throw StateError('事件目标分支不存在或不属于当前世界');
    }
    final maxSequence = worldEventRecords.sequence.max();
    final maxOwnRow =
        await (selectOnly(worldEventRecords)
              ..addColumns([maxSequence])
              ..where(worldEventRecords.branchId.equals(event.branchId)))
            .getSingle();
    final latestOwnSequence = maxOwnRow.read(maxSequence) ?? 0;
    final latestSequence = latestOwnSequence > (branch.forkSequence ?? 0)
        ? latestOwnSequence
        : branch.forkSequence ?? 0;
    final sequence = latestSequence + 1;
    await into(worldEventRecords).insert(
      WorldEventRecordsCompanion.insert(
        id: event.id,
        projectId: event.projectId,
        branchId: event.branchId,
        sequence: sequence,
        eventType: event.type,
        actorId: Value(event.actorId),
        sourceActionId: Value(event.sourceActionId),
        truePayloadJson: encodeJson(event.truePayload),
        publicNarrative: Value(event.publicNarrative),
        perceptionDeltasJson: encodeJson(event.perceptionDeltas),
        randomSeed: Value(event.randomSeed),
        createdAt: event.createdAt,
      ),
    );
    await _upsertSearchDocument(
      kind: 'event',
      recordId: event.id,
      projectId: event.projectId,
      branchId: event.branchId,
      title: event.type,
      body: '${event.publicNarrative}\n${encodeJson(event.truePayload)}',
    );
    await (update(
      projectRecords,
    )..where((row) => row.id.equals(event.projectId))).write(
      ProjectRecordsCompanion(updatedAt: Value(DateTime.now().toUtc())),
    );
    if (sequence % checkpointInterval == 0) {
      final project = await findProject(event.projectId);
      if (project?.currentBranchId == event.branchId) {
        await _writeCheckpoint(
          projectId: event.projectId,
          branchId: event.branchId,
          eventId: event.id,
          sequence: sequence,
          createdAt: event.createdAt,
        );
      }
    }
    return sequence;
  }

  Stream<List<WorldEventRecord>> watchBranchEvents(String branchId) {
    return Stream.fromFuture(
      (select(
        branchRecords,
      )..where((row) => row.id.equals(branchId))).getSingle(),
    ).asyncExpand((branch) {
      return (select(worldEventRecords)
            ..where((row) => row.projectId.equals(branch.projectId)))
          .watch()
          .asyncMap((_) => loadBranchHistory(branchId));
    });
  }

  Stream<List<BranchRecord>> watchBranches(String projectId) {
    return (select(branchRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .watch();
  }

  Future<String> createCheckpoint({
    required String projectId,
    String? branchId,
  }) {
    return transaction(() async {
      final project = await findProject(projectId);
      if (project == null) throw StateError('世界不存在');
      final targetBranchId = branchId ?? project.currentBranchId;
      if (targetBranchId != project.currentBranchId) {
        throw StateError('只能为当前物化分支创建检查点');
      }
      final history = await loadBranchHistory(targetBranchId);
      if (history.isEmpty) throw StateError('当前分支尚无正式事件');
      final latestEvent = history.last;
      return _writeCheckpoint(
        projectId: projectId,
        branchId: targetBranchId,
        eventId: latestEvent.id,
        sequence: latestEvent.sequence,
        createdAt: DateTime.now().toUtc(),
      );
    });
  }

  Future<List<CheckpointRecord>> loadCheckpoints(String projectId) {
    return (select(checkpointRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.sequence)]))
        .get();
  }

  Future<String> _writeCheckpoint({
    required String projectId,
    required String branchId,
    required String eventId,
    required int sequence,
    required DateTime createdAt,
  }) async {
    final existing =
        await (select(checkpointRecords)..where(
              (row) =>
                  row.branchId.equals(branchId) & row.sequence.equals(sequence),
            ))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    final snapshot = await _captureCheckpointSnapshot(projectId);
    final compressed = Uint8List.fromList(
      gzip.encode(utf8.encode(encodeJson(snapshot))),
    );
    final id = _uuid.v4();
    await into(checkpointRecords).insert(
      CheckpointRecordsCompanion.insert(
        id: id,
        projectId: projectId,
        branchId: branchId,
        eventId: Value(eventId),
        sequence: sequence,
        snapshotData: compressed,
        createdAt: createdAt,
      ),
    );
    return id;
  }

  Future<Map<String, Object?>> _captureCheckpointSnapshot(
    String projectId,
  ) async {
    final project = await findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    final settings = decodeJsonMap(project.settingsJson);
    final documents = await loadCanonDocuments(projectId);
    final types = await (select(
      entityTypeRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final entities = await loadEntities(projectId);
    final relations = await loadRelations(projectId);
    final rules = await (select(
      ruleRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final summaries = await (select(
      memorySummaryRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final maps = await loadWorldMaps(projectId);
    final mapLayers = await (select(
      mapLayerRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    final mapFeatures = await (select(
      mapFeatureRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    return {
      'snapshotVersion': 1,
      'projectId': projectId,
      'branchSettings': {
        'perspective': settings['perspective'],
        'immersiveEntityId': settings['immersiveEntityId'],
        'hostAuthority': settings['hostAuthority'],
        'worldClock': settings['worldClock'],
      },
      'canonDocuments': [
        for (final record in documents)
          {
            ..._canonDocumentSnapshot(record),
            'updatedAt': record.updatedAt.toIso8601String(),
          },
      ],
      'entityTypes': [for (final record in types) _entityTypeSnapshot(record)],
      'entities': [
        for (final record in entities)
          {
            ..._entitySnapshotFromRecord(record),
            'id': record.id,
            'updatedAt': record.updatedAt.toIso8601String(),
          },
      ],
      'relations': [for (final record in relations) _relationSnapshot(record)],
      'rules': [
        for (final record in rules)
          {
            ..._ruleSnapshot(record),
            'updatedAt': record.updatedAt.toIso8601String(),
          },
      ],
      'memorySummaries': [
        for (final record in summaries)
          {
            'id': record.id,
            'projectId': record.projectId,
            'branchId': record.branchId,
            'kind': record.kind,
            'title': record.title,
            'content': record.content,
            'startSequence': record.startSequence,
            'endSequence': record.endSequence,
            'sourceEventIds': jsonDecode(record.sourceEventIdsJson),
            'visibility': record.visibility,
            'observerId': record.observerId,
            'createdAt': record.createdAt.toIso8601String(),
          },
      ],
      'worldMaps': [for (final record in maps) _worldMapSnapshot(record)],
      'mapLayers': [for (final record in mapLayers) _mapLayerSnapshot(record)],
      'mapFeatures': [
        for (final record in mapFeatures) _mapFeatureSnapshot(record),
      ],
    };
  }

  Future<void> _restoreCheckpoint(CheckpointRecord checkpoint) async {
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(gzip.decode(checkpoint.snapshotData)));
    } on Object catch (error) {
      throw FormatException('检查点数据损坏：$error');
    }
    final snapshot = _checkpointMap(decoded, 'checkpoint');
    if (snapshot['snapshotVersion'] != 1 ||
        snapshot['projectId'] != checkpoint.projectId) {
      throw const FormatException('检查点版本或世界标识无效');
    }
    final projectId = checkpoint.projectId;
    await (delete(
      mapFeatureRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      mapLayerRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      worldMapRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      relationRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      worldEntityRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      entityTypeRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      canonDocumentRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      ruleRecords,
    )..where((row) => row.projectId.equals(projectId))).go();
    await (delete(
      memorySummaryRecords,
    )..where((row) => row.projectId.equals(projectId))).go();

    for (final row in _checkpointList(snapshot['canonDocuments'])) {
      await into(canonDocumentRecords).insert(
        CanonDocumentRecordsCompanion.insert(
          id: _checkpointString(row['id'], 'canon.id'),
          projectId: projectId,
          title: _checkpointString(row['title'], 'canon.title'),
          body: Value(row['body'] as String? ?? ''),
          status: _checkpointString(row['status'], 'canon.status'),
          sortOrder: Value((row['sortOrder'] as num?)?.toInt() ?? 0),
          updatedAt: _checkpointDate(row['updatedAt']),
        ),
      );
    }
    for (final row in _checkpointList(snapshot['entityTypes'])) {
      await into(entityTypeRecords).insert(
        EntityTypeRecordsCompanion.insert(
          id: _checkpointString(row['id'], 'entityType.id'),
          projectId: projectId,
          name: _checkpointString(row['name'], 'entityType.name'),
          icon: Value(row['icon'] as String? ?? 'category'),
          description: Value(row['description'] as String? ?? ''),
          fieldsJson: encodeJson(row['fields'] ?? const []),
        ),
      );
    }
    for (final row in _checkpointList(snapshot['entities'])) {
      await into(worldEntityRecords).insert(
        WorldEntityRecordsCompanion.insert(
          id: _checkpointString(row['id'], 'entity.id'),
          projectId: projectId,
          typeId: _checkpointString(row['typeId'], 'entity.typeId'),
          name: _checkpointString(row['name'], 'entity.name'),
          summary: Value(row['summary'] as String? ?? ''),
          valuesJson: encodeJson(row['values'] ?? const {}),
          tagsJson: encodeJson(row['tags'] ?? const []),
          seatJson: encodeJson(row['seat'] ?? const {}),
          updatedAt: _checkpointDate(row['updatedAt']),
        ),
      );
    }
    for (final row in _checkpointList(snapshot['relations'])) {
      await into(relationRecords).insert(
        RelationRecordsCompanion.insert(
          id: _checkpointString(row['id'], 'relation.id'),
          projectId: projectId,
          sourceId: _checkpointString(row['sourceId'], 'relation.sourceId'),
          targetId: _checkpointString(row['targetId'], 'relation.targetId'),
          type: _checkpointString(row['type'], 'relation.type'),
          valuesJson: encodeJson(row['values'] ?? const {}),
          visibility: _checkpointString(
            row['visibility'],
            'relation.visibility',
          ),
        ),
      );
    }
    for (final row in _checkpointList(snapshot['rules'])) {
      await into(ruleRecords).insert(
        RuleRecordsCompanion.insert(
          id: _checkpointString(row['id'], 'rule.id'),
          projectId: projectId,
          name: _checkpointString(row['name'], 'rule.name'),
          definitionJson: encodeJson(row),
          enabled: Value(row['enabled'] as bool? ?? true),
          updatedAt: _checkpointDate(row['updatedAt']),
        ),
      );
    }
    for (final row in _checkpointList(
      snapshot['memorySummaries'] ?? const <Object?>[],
    )) {
      await into(memorySummaryRecords).insert(
        MemorySummaryRecordsCompanion.insert(
          id: _checkpointString(row['id'], 'memorySummary.id'),
          projectId: projectId,
          branchId: _checkpointString(
            row['branchId'],
            'memorySummary.branchId',
          ),
          kind: _checkpointString(row['kind'], 'memorySummary.kind'),
          title: _checkpointString(row['title'], 'memorySummary.title'),
          content: _checkpointString(row['content'], 'memorySummary.content'),
          startSequence:
              (row['startSequence'] as num?)?.toInt() ??
              (throw const FormatException('memorySummary.startSequence 无效')),
          endSequence:
              (row['endSequence'] as num?)?.toInt() ??
              (throw const FormatException('memorySummary.endSequence 无效')),
          sourceEventIdsJson: encodeJson(row['sourceEventIds'] ?? const []),
          visibility: _checkpointString(
            row['visibility'],
            'memorySummary.visibility',
          ),
          observerId: Value(row['observerId'] as String?),
          createdAt: _checkpointDate(row['createdAt']),
        ),
      );
    }
    for (final row in _checkpointList(snapshot['worldMaps'] ?? const [])) {
      await _writeWorldMapSnapshot(
        _checkpointString(row['id'], 'worldMap.id'),
        projectId,
        row,
        checkpoint.createdAt,
      );
    }
    for (final row in _checkpointList(snapshot['mapLayers'] ?? const [])) {
      await _writeMapLayerSnapshot(
        _checkpointString(row['id'], 'mapLayer.id'),
        projectId,
        row,
        checkpoint.createdAt,
      );
    }
    for (final row in _checkpointList(snapshot['mapFeatures'] ?? const [])) {
      await _writeMapFeatureSnapshot(
        _checkpointString(row['id'], 'mapFeature.id'),
        projectId,
        row,
        checkpoint.createdAt,
      );
    }

    final project = await findProject(projectId);
    if (project == null) throw StateError('检查点所属世界不存在');
    final currentSettings = decodeJsonMap(project.settingsJson);
    final branchSettings = _checkpointMap(
      snapshot['branchSettings'],
      'branchSettings',
    );
    if (!branchSettings.containsKey('worldClock')) {
      currentSettings['worldClock'] = const WorldClockState().toJson();
    }
    for (final entry in branchSettings.entries) {
      if (entry.value == null) {
        currentSettings.remove(entry.key);
      } else {
        currentSettings[entry.key] = entry.value;
      }
    }
    await (update(
      projectRecords,
    )..where((row) => row.id.equals(projectId))).write(
      ProjectRecordsCompanion(
        settingsJson: Value(encodeJson(currentSettings)),
        updatedAt: Value(checkpoint.createdAt),
      ),
    );
  }

  Future<CheckpointRecord?> _latestCheckpointForHistory({
    required String projectId,
    required List<WorldEventRecord> history,
  }) async {
    if (history.isEmpty) return null;
    final eventIds = history.map((event) => event.id).toSet();
    final checkpoints = await loadCheckpoints(projectId);
    for (final checkpoint in checkpoints) {
      if (checkpoint.eventId != null &&
          eventIds.contains(checkpoint.eventId) &&
          history.any(
            (event) =>
                event.id == checkpoint.eventId &&
                event.sequence == checkpoint.sequence,
          )) {
        return checkpoint;
      }
    }
    return null;
  }

  Future<List<WorldEventRecord>> loadBranchHistory(String branchId) async {
    final branch = await (select(
      branchRecords,
    )..where((row) => row.id.equals(branchId))).getSingle();
    final ownEvents =
        await (select(worldEventRecords)
              ..where((row) => row.branchId.equals(branchId))
              ..orderBy([(row) => OrderingTerm.asc(row.sequence)]))
            .get();
    if (branch.parentBranchId == null) return ownEvents;

    final parentEvents = await loadBranchHistory(branch.parentBranchId!);
    final inherited = parentEvents
        .where((event) => event.sequence <= (branch.forkSequence ?? 0))
        .toList(growable: false);
    return [...inherited, ...ownEvents]
      ..sort((left, right) => left.sequence.compareTo(right.sequence));
  }

  Future<String> forkBranch({
    required String projectId,
    required String fromBranchId,
    required WorldEventRecord atEvent,
    required String name,
  }) async {
    final sourceBranch = await (select(
      branchRecords,
    )..where((row) => row.id.equals(fromBranchId))).getSingleOrNull();
    if (sourceBranch == null || sourceBranch.projectId != projectId) {
      throw StateError('源分支不存在或不属于当前世界');
    }
    final project = await findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    final sourceHistory = await loadBranchHistory(fromBranchId);
    if (!sourceHistory.any((event) => event.id == atEvent.id)) {
      throw StateError('分叉事件不属于源分支的历史');
    }
    final branchId = _uuid.v4();
    final now = DateTime.now().toUtc();
    await transaction(() async {
      await into(branchRecords).insert(
        BranchRecordsCompanion.insert(
          id: branchId,
          projectId: projectId,
          name: name,
          parentBranchId: Value(fromBranchId),
          forkEventId: Value(atEvent.id),
          forkSequence: Value(atEvent.sequence),
          createdAt: now,
        ),
      );
      await _rebuildMaterializedState(
        fromBranchId: project.currentBranchId,
        toBranchId: branchId,
      );
      await (update(
        projectRecords,
      )..where((row) => row.id.equals(projectId))).write(
        ProjectRecordsCompanion(
          currentBranchId: Value(branchId),
          updatedAt: Value(now),
        ),
      );
    });
    return branchId;
  }

  Future<void> switchBranch({
    required String projectId,
    required String branchId,
  }) async {
    final branch = await (select(
      branchRecords,
    )..where((row) => row.id.equals(branchId))).getSingleOrNull();
    if (branch == null || branch.projectId != projectId) {
      throw StateError('目标分支不存在或不属于当前世界');
    }
    final project = await findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    if (project.currentBranchId == branchId) return;
    await transaction(() async {
      await _rebuildMaterializedState(
        fromBranchId: project.currentBranchId,
        toBranchId: branchId,
      );
      await (update(
        projectRecords,
      )..where((row) => row.id.equals(projectId))).write(
        ProjectRecordsCompanion(
          currentBranchId: Value(branchId),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
    });
  }

  Future<void> _rebuildMaterializedState({
    required String fromBranchId,
    required String toBranchId,
  }) async {
    final targetBranch = await (select(
      branchRecords,
    )..where((row) => row.id.equals(toBranchId))).getSingle();
    final targetHistory = await loadBranchHistory(toBranchId);
    final checkpoint = await _latestCheckpointForHistory(
      projectId: targetBranch.projectId,
      history: targetHistory,
    );
    if (checkpoint != null) {
      await _restoreCheckpoint(checkpoint);
      for (final event in targetHistory.where(
        (event) => event.sequence > checkpoint.sequence,
      )) {
        await _applyEventStateSnapshot(event, snapshotKey: 'after');
      }
      await rebuildMaterializedSearchIndex(targetBranch.projectId);
      return;
    }

    final currentHistory = await loadBranchHistory(fromBranchId);
    for (final event in currentHistory.reversed) {
      await _applyEventStateSnapshot(event, snapshotKey: 'before');
    }
    for (final event in targetHistory) {
      await _applyEventStateSnapshot(event, snapshotKey: 'after');
    }
    await rebuildMaterializedSearchIndex(targetBranch.projectId);
  }

  Future<void> _applyEventStateSnapshot(
    WorldEventRecord event, {
    required String snapshotKey,
  }) async {
    final payload = decodeJsonMap(event.truePayloadJson);
    final rawDiff = payload['stateDiff'];
    if (rawDiff is Map<Object?, Object?>) {
      for (final entry in rawDiff.entries) {
        final entityId = entry.key.toString();
        final entityDiff = entry.value;
        if (entityDiff is! Map<Object?, Object?> ||
            !entityDiff.containsKey(snapshotKey)) {
          continue;
        }
        final snapshot = entityDiff[snapshotKey];
        if (snapshot == null) {
          await (delete(worldEntityRecords)..where(
                (row) =>
                    row.id.equals(entityId) &
                    row.projectId.equals(event.projectId),
              ))
              .go();
          continue;
        }
        if (snapshot is! Map<Object?, Object?>) continue;
        await _applyEntitySnapshot(
          event: event,
          entityId: entityId,
          snapshot: snapshot,
        );
      }
    }

    await _applyCanonDocumentDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyEntityTypeDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyRelationDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyRuleDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyMemorySummaryDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyWorldMapDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyMapLayerDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );
    await _applyMapFeatureDiff(
      event: event,
      payload: payload,
      snapshotKey: snapshotKey,
    );

    final rawSettingsDiff = payload['settingsDiff'];
    if (rawSettingsDiff is Map<Object?, Object?>) {
      final project = await findProject(event.projectId);
      if (project == null) return;
      final settings = decodeJsonMap(project.settingsJson);
      var changed = false;
      for (final entry in rawSettingsDiff.entries) {
        final settingDiff = entry.value;
        if (settingDiff is! Map<Object?, Object?> ||
            !settingDiff.containsKey(snapshotKey)) {
          continue;
        }
        final value = settingDiff[snapshotKey];
        if (value == null) {
          settings.remove(entry.key.toString());
        } else {
          settings[entry.key.toString()] = value;
        }
        changed = true;
      }
      if (changed) {
        await (update(
          projectRecords,
        )..where((row) => row.id.equals(event.projectId))).write(
          ProjectRecordsCompanion(
            settingsJson: Value(encodeJson(settings)),
            updatedAt: Value(event.createdAt),
          ),
        );
      }
    }
  }

  Future<void> _applyCanonDocumentDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'canonDocumentDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(canonDocumentRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null ||
            value['title'] is! String ||
            value['body'] is! String ||
            value['status'] is! String) {
          return;
        }
        await into(canonDocumentRecords).insertOnConflictUpdate(
          CanonDocumentRecordsCompanion.insert(
            id: id,
            projectId: event.projectId,
            title: value['title']! as String,
            body: Value(value['body']! as String),
            status: value['status']! as String,
            sortOrder: Value((value['sortOrder'] as num?)?.toInt() ?? 0),
            updatedAt: event.createdAt,
          ),
        );
      },
    );
  }

  Future<void> _applyEntityTypeDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'entityTypeDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(entityTypeRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null || value['name'] is! String) return;
        final fields = value['fields'];
        await into(entityTypeRecords).insertOnConflictUpdate(
          EntityTypeRecordsCompanion.insert(
            id: id,
            projectId: event.projectId,
            name: value['name']! as String,
            icon: Value(value['icon'] as String? ?? 'category'),
            description: Value(value['description'] as String? ?? ''),
            fieldsJson: encodeJson(
              fields is List<Object?> ? fields : const <Object?>[],
            ),
          ),
        );
      },
    );
  }

  Future<void> _applyRelationDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'relationDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(relationRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null ||
            value['sourceId'] is! String ||
            value['targetId'] is! String ||
            value['type'] is! String ||
            value['visibility'] is! String) {
          return;
        }
        final values = value['values'];
        await into(relationRecords).insertOnConflictUpdate(
          RelationRecordsCompanion.insert(
            id: id,
            projectId: event.projectId,
            sourceId: value['sourceId']! as String,
            targetId: value['targetId']! as String,
            type: value['type']! as String,
            valuesJson: encodeJson(
              values is Map<Object?, Object?>
                  ? values.map((key, item) => MapEntry(key.toString(), item))
                  : const <String, Object?>{},
            ),
            visibility: value['visibility']! as String,
          ),
        );
      },
    );
  }

  Future<void> _applyRuleDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'ruleDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(ruleRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null || value['name'] is! String) return;
        await into(ruleRecords).insertOnConflictUpdate(
          RuleRecordsCompanion.insert(
            id: id,
            projectId: event.projectId,
            name: value['name']! as String,
            definitionJson: encodeJson(value),
            enabled: Value(value['enabled'] as bool? ?? true),
            updatedAt: event.createdAt,
          ),
        );
      },
    );
  }

  Future<void> _applyMemorySummaryDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'memorySummaryDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(memorySummaryRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null ||
            value['branchId'] is! String ||
            value['kind'] is! String ||
            value['title'] is! String ||
            value['content'] is! String ||
            value['visibility'] is! String) {
          return;
        }
        final sourceEventIds = value['sourceEventIds'];
        await into(memorySummaryRecords).insertOnConflictUpdate(
          MemorySummaryRecordsCompanion.insert(
            id: id,
            projectId: event.projectId,
            branchId: value['branchId']! as String,
            kind: value['kind']! as String,
            title: value['title']! as String,
            content: value['content']! as String,
            startSequence:
                (value['startSequence'] as num?)?.toInt() ?? event.sequence,
            endSequence:
                (value['endSequence'] as num?)?.toInt() ?? event.sequence,
            sourceEventIdsJson: encodeJson(
              sourceEventIds is List<Object?>
                  ? sourceEventIds
                  : const <Object?>[],
            ),
            visibility: value['visibility']! as String,
            observerId: Value(value['observerId'] as String?),
            createdAt: value['createdAt'] is String
                ? DateTime.parse(value['createdAt']! as String).toUtc()
                : event.createdAt,
          ),
        );
      },
    );
  }

  Future<void> _applyWorldMapDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'worldMapDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(worldMapRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null || value['name'] is! String) return;
        await _writeWorldMapSnapshot(
          id,
          event.projectId,
          value,
          event.createdAt,
        );
      },
    );
  }

  Future<void> _applyMapLayerDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'mapLayerDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(mapLayerRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null || value['mapId'] is! String) return;
        await _writeMapLayerSnapshot(
          id,
          event.projectId,
          value,
          event.createdAt,
        );
      },
    );
  }

  Future<void> _applyMapFeatureDiff({
    required WorldEventRecord event,
    required Map<String, Object?> payload,
    required String snapshotKey,
  }) {
    return _applyRecordDiff(
      payload: payload,
      diffKey: 'mapFeatureDiff',
      snapshotKey: snapshotKey,
      apply: (id, snapshot) async {
        if (snapshot == null) {
          await (delete(mapFeatureRecords)..where(
                (row) =>
                    row.id.equals(id) & row.projectId.equals(event.projectId),
              ))
              .go();
          return;
        }
        final value = _validatedEditorSnapshot(event, snapshot);
        if (value == null ||
            value['mapId'] is! String ||
            value['layerId'] is! String) {
          return;
        }
        await _writeMapFeatureSnapshot(
          id,
          event.projectId,
          value,
          event.createdAt,
        );
      },
    );
  }

  Future<void> _applyRecordDiff({
    required Map<String, Object?> payload,
    required String diffKey,
    required String snapshotKey,
    required Future<void> Function(String id, Object? snapshot) apply,
  }) async {
    final rawDiff = payload[diffKey];
    if (rawDiff is! Map<Object?, Object?>) return;
    for (final entry in rawDiff.entries) {
      final recordDiff = entry.value;
      if (recordDiff is! Map<Object?, Object?> ||
          !recordDiff.containsKey(snapshotKey)) {
        continue;
      }
      await apply(entry.key.toString(), recordDiff[snapshotKey]);
    }
  }

  Map<String, Object?>? _validatedEditorSnapshot(
    WorldEventRecord event,
    Object? rawSnapshot,
  ) {
    if (rawSnapshot is! Map<Object?, Object?>) return null;
    final snapshot = rawSnapshot.map(
      (key, value) => MapEntry(key.toString(), value),
    );
    final snapshotProjectId = snapshot['projectId'];
    if (snapshotProjectId != null &&
        snapshotProjectId.toString() != event.projectId) {
      throw StateError('事件中的编辑器快照属于其他世界');
    }
    return snapshot;
  }

  Future<void> _applyEntitySnapshot({
    required WorldEventRecord event,
    required String entityId,
    required Map<Object?, Object?> snapshot,
  }) async {
    final values = snapshot['values'];
    final tags = snapshot['tags'];
    final seat = snapshot['seat'];
    final hasFullSnapshot =
        snapshot['typeId'] is String &&
        snapshot['name'] is String &&
        snapshot['summary'] is String &&
        seat is Map<Object?, Object?>;

    if (hasFullSnapshot) {
      final snapshotProjectId = snapshot['projectId'];
      if (snapshotProjectId != null &&
          snapshotProjectId.toString() != event.projectId) {
        throw StateError('事件中的实体快照属于其他世界');
      }
      await into(worldEntityRecords).insertOnConflictUpdate(
        WorldEntityRecordsCompanion.insert(
          id: entityId,
          projectId: event.projectId,
          typeId: snapshot['typeId']! as String,
          name: snapshot['name']! as String,
          summary: Value(snapshot['summary']! as String),
          valuesJson: encodeJson(
            values is Map<Object?, Object?>
                ? values.map((key, value) => MapEntry(key.toString(), value))
                : const <String, Object?>{},
          ),
          tagsJson: encodeJson(
            tags is List<Object?>
                ? tags.whereType<String>().toList(growable: false)
                : const <String>[],
          ),
          seatJson: encodeJson(
            seat.map((key, value) => MapEntry(key.toString(), value)),
          ),
          updatedAt: event.createdAt,
        ),
      );
      return;
    }

    final entity = await findEntity(entityId);
    if (entity == null || entity.projectId != event.projectId) return;
    final valuesJson = values is Map<Object?, Object?>
        ? Value(
            encodeJson(
              values.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
        : const Value<String>.absent();
    final tagsJson = tags is List<Object?>
        ? Value(encodeJson(tags.whereType<String>().toList(growable: false)))
        : const Value<String>.absent();
    await (update(
      worldEntityRecords,
    )..where((row) => row.id.equals(entityId))).write(
      WorldEntityRecordsCompanion(
        valuesJson: valuesJson,
        tagsJson: tagsJson,
        updatedAt: Value(event.createdAt),
      ),
    );
  }

  Map<String, Object?> _entitySnapshot(WorldEntity entity) {
    return {
      'projectId': entity.projectId,
      'typeId': entity.typeId,
      'name': entity.name,
      'summary': entity.summary,
      'values': entity.values,
      'tags': entity.tags.toList(growable: false)..sort(),
      'seat': entity.seat.toJson(),
    };
  }

  Map<String, Object?> _entitySnapshotFromRecord(WorldEntityRecord record) {
    final rawTags = jsonDecode(record.tagsJson);
    return {
      'projectId': record.projectId,
      'typeId': record.typeId,
      'name': record.name,
      'summary': record.summary,
      'values': decodeJsonMap(record.valuesJson),
      'tags': rawTags is List<Object?>
          ? (rawTags.whereType<String>().toList(growable: false)..sort())
          : const <String>[],
      'seat': decodeJsonMap(record.seatJson),
      'playPolicy': decodeJsonMap(record.playPolicyJson),
      'disclosure': decodeJsonMap(record.disclosureJson),
    };
  }

  WorldEntity _worldEntityFromRecord(WorldEntityRecord record) {
    final rawTags = jsonDecode(record.tagsJson);
    return WorldEntity(
      id: record.id,
      projectId: record.projectId,
      typeId: record.typeId,
      name: record.name,
      summary: record.summary,
      values: decodeJsonMap(record.valuesJson),
      tags: rawTags is List<Object?>
          ? rawTags.whereType<String>().toSet()
          : const <String>{},
      seat: AgentSeat.fromJson(decodeJsonMap(record.seatJson)),
      playPolicy: ActorPlayPolicy.fromJson(
        decodeJsonMap(record.playPolicyJson),
      ),
      disclosure: EntityDisclosurePolicy.fromJson(
        decodeJsonMap(record.disclosureJson),
      ),
    );
  }

  bool _recordReferencesEntity(WorldEntityRecord record, String entityId) {
    if (!record.valuesJson.contains(entityId)) return false;
    final before = decodeJsonMap(record.valuesJson);
    return encodeJson(before) !=
        encodeJson(_removeEntityReferences(before, entityId));
  }

  Map<String, Object?> _removeEntityReferences(
    Map<String, Object?> values,
    String entityId,
  ) {
    Object? clean(Object? value) {
      if (value is List<Object?>) {
        return [
          for (final item in value)
            if (item != entityId) clean(item),
        ];
      }
      if (value is Map<Object?, Object?>) {
        return {
          for (final entry in value.entries)
            if (entry.value != entityId)
              entry.key.toString(): clean(entry.value),
        };
      }
      return value;
    }

    return clean(values)! as Map<String, Object?>;
  }

  Future<List<ActionProposalRecord>> _pendingActionsReferencingEntity({
    required String projectId,
    required String entityId,
  }) async {
    const terminalStates = {'rejected', 'committed', 'failed'};
    final records =
        await (select(actionProposalRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  row.status.isNotIn(terminalStates),
            ))
            .get();
    return records
        .where((record) {
          if (record.actorId == entityId) return true;
          final proposal = decodeJsonMap(record.proposalJson);
          final targets = proposal['targetIds'];
          return targets is List<Object?> && targets.contains(entityId);
        })
        .toList(growable: false);
  }

  Future<int> _deleteMemorySummary(MemorySummaryRecord summary) {
    return _commitEditorDeletion(
      projectId: summary.projectId,
      recordId: summary.id,
      deletedEventType: 'memory.summary.deleted',
      diffKey: 'memorySummaryDiff',
      loadBefore: () async {
        final existing = await (select(
          memorySummaryRecords,
        )..where((row) => row.id.equals(summary.id))).getSingleOrNull();
        return existing == null
            ? null
            : {
                'id': existing.id,
                'projectId': existing.projectId,
                'branchId': existing.branchId,
                'kind': existing.kind,
                'title': existing.title,
                'content': existing.content,
                'startSequence': existing.startSequence,
                'endSequence': existing.endSequence,
                'sourceEventIds':
                    jsonDecode(existing.sourceEventIdsJson) as Object?,
                'visibility': existing.visibility,
                'observerId': existing.observerId,
                'createdAt': existing.createdAt.toIso8601String(),
              };
      },
      recordName: (snapshot) => snapshot['title'] as String? ?? summary.title,
      deleteRecord: () async {
        await (delete(memorySummaryRecords)..where(
              (row) =>
                  row.id.equals(summary.id) &
                  row.projectId.equals(summary.projectId),
            ))
            .go();
        await _deleteSearchDocument(
          kind: 'memorySummary',
          recordId: summary.id,
          projectId: summary.projectId,
        );
      },
    );
  }

  Map<String, Object?> _canonDocumentSnapshot(CanonDocumentRecord record) {
    return {
      'id': record.id,
      'projectId': record.projectId,
      'title': record.title,
      'body': record.body,
      'status': record.status,
      'sortOrder': record.sortOrder,
    };
  }

  Map<String, Object?> _entityTypeSnapshot(EntityTypeRecord record) {
    final rawFields = jsonDecode(record.fieldsJson);
    return {
      'id': record.id,
      'projectId': record.projectId,
      'name': record.name,
      'icon': record.icon,
      'description': record.description,
      'fields': rawFields is List<Object?> ? rawFields : const <Object?>[],
    };
  }

  Map<String, Object?> _relationSnapshot(RelationRecord record) {
    return {
      'id': record.id,
      'projectId': record.projectId,
      'sourceId': record.sourceId,
      'targetId': record.targetId,
      'type': record.type,
      'values': decodeJsonMap(record.valuesJson),
      'visibility': record.visibility,
    };
  }

  Map<String, Object?> _relationSnapshotFromDomain(RelationEdge relation) {
    return {
      'id': relation.id,
      'projectId': relation.projectId,
      'sourceId': relation.sourceId,
      'targetId': relation.targetId,
      'type': relation.type,
      'values': relation.values,
      'visibility': relation.visibility.name,
    };
  }

  Map<String, Object?> _ruleSnapshot(RuleRecord record) {
    return decodeJsonMap(record.definitionJson);
  }

  Future<void> upsertKnowledge(KnowledgeFact record) {
    return into(knowledgeRecords).insertOnConflictUpdate(
      KnowledgeRecordsCompanion.insert(
        id: record.id,
        projectId: record.projectId,
        observerId: record.observerId,
        factKey: record.factKey,
        content: record.content,
        confidence: Value(record.confidence),
        visibility: record.visibility.name,
        sourceEventId: Value(record.sourceEventId),
        discoveredAt: record.discoveredAt,
      ),
    );
  }

  Future<List<KnowledgeFact>> loadKnowledge({
    required String projectId,
    required String observerId,
  }) async {
    final rows =
        await (select(knowledgeRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  row.observerId.equals(observerId),
            ))
            .get();
    return rows
        .map(
          (row) => KnowledgeFact(
            id: row.id,
            projectId: row.projectId,
            observerId: row.observerId,
            factKey: row.factKey,
            content: row.content,
            confidence: row.confidence,
            visibility: enumByName(
              VisibilityLevel.values,
              row.visibility,
              VisibilityLevel.private,
            ),
            discoveredAt: row.discoveredAt,
            sourceEventId: row.sourceEventId,
          ),
        )
        .toList(growable: false);
  }

  Stream<List<AttachmentRecord>> watchAttachments(String projectId) {
    return (select(attachmentRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .watch();
  }

  Future<List<AttachmentRecord>> loadAttachments(String projectId) {
    return (select(attachmentRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .get();
  }

  Future<AttachmentRecord?> findAttachment(String attachmentId) {
    return (select(
      attachmentRecords,
    )..where((row) => row.id.equals(attachmentId))).getSingleOrNull();
  }

  Future<void> saveAttachment(WorldAttachment attachment) async {
    await into(attachmentRecords).insert(
      AttachmentRecordsCompanion.insert(
        id: attachment.id,
        projectId: attachment.projectId,
        ownerKind: attachment.ownerKind.name,
        ownerId: Value(attachment.ownerId),
        fileName: attachment.fileName,
        mediaType: attachment.mediaType,
        byteLength: attachment.byteLength,
        sha256: attachment.sha256,
        content: attachment.content,
        createdAt: attachment.createdAt,
      ),
    );
    await _upsertSearchDocument(
      kind: 'attachment',
      recordId: attachment.id,
      projectId: attachment.projectId,
      title: attachment.fileName,
      body:
          '${attachment.mediaType} ${attachment.ownerKind.name} '
          '${attachment.sha256}',
    );
  }

  Future<AttachmentReferenceImpact> inspectAttachmentReferences({
    required String projectId,
    required String attachmentId,
  }) async {
    final bindings =
        await (select(visualAssetBindingRecords)..where(
              (row) =>
                  row.projectId.equals(projectId) &
                  (row.sourceAttachmentId.equals(attachmentId) |
                      row.derivedAttachmentId.equals(attachmentId)),
            ))
            .get();
    final entities = await loadEntities(projectId);
    var fieldCount = 0;
    for (final entity in entities) {
      fieldCount += decodeJsonMap(
        entity.valuesJson,
      ).values.where((value) => value == attachmentId).length;
    }
    return AttachmentReferenceImpact(
      visualBindingCount: bindings.length,
      entityFieldCount: fieldCount,
    );
  }

  Future<void> clearAttachmentFieldReferences({
    required String projectId,
    required String attachmentId,
  }) async {
    final entities = await loadEntities(projectId);
    for (final record in entities) {
      final values = decodeJsonMap(record.valuesJson);
      final removedKeys = values.entries
          .where((entry) => entry.value == attachmentId)
          .map((entry) => entry.key)
          .toList(growable: false);
      if (removedKeys.isEmpty) continue;
      for (final key in removedKeys) {
        values.remove(key);
      }
      await commitEntityChange(
        _worldEntityFromRecord(record).copyWith(values: values),
        eventType: 'entity.attachment_reference.cleaned',
      );
    }
  }

  Future<void> deleteAttachment(String attachmentId) async {
    final attachment = await findAttachment(attachmentId);
    if (attachment == null) return;
    await (delete(
      visualAssetBindingRecords,
    )..where((row) => row.sourceAttachmentId.equals(attachmentId))).go();
    await (update(
      visualAssetBindingRecords,
    )..where((row) => row.derivedAttachmentId.equals(attachmentId))).write(
      const VisualAssetBindingRecordsCompanion(
        derivedAttachmentId: Value(null),
      ),
    );
    await (delete(
      attachmentRecords,
    )..where((row) => row.id.equals(attachmentId))).go();
    await _deleteSearchDocument(
      kind: 'attachment',
      recordId: attachmentId,
      projectId: attachment.projectId,
    );
  }

  Future<ArchiveImportRecord?> findArchiveImport(String archiveId) {
    return (select(
      archiveImportRecords,
    )..where((row) => row.archiveId.equals(archiveId))).getSingleOrNull();
  }

  Future<void> recordArchiveImport({
    required String archiveId,
    required String projectId,
  }) {
    return into(archiveImportRecords).insert(
      ArchiveImportRecordsCompanion.insert(
        archiveId: archiveId,
        projectId: projectId,
        importedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<List<WorldSearchResult>> searchWorld({
    required String projectId,
    required String query,
    String? branchId,
    int limit = 50,
  }) async {
    if (limit < 1 || limit > 200) {
      throw ArgumentError.value(limit, 'limit', '搜索结果数量必须在 1–200 之间');
    }
    final matchExpression = _ftsMatchExpression(query);
    if (matchExpression == null) return const [];
    Set<String>? allowedEventIds;
    if (branchId != null) {
      final branch = await (select(
        branchRecords,
      )..where((row) => row.id.equals(branchId))).getSingleOrNull();
      if (branch == null || branch.projectId != projectId) {
        throw StateError('搜索分支不存在或不属于当前世界');
      }
      allowedEventIds = (await loadBranchHistory(
        branchId,
      )).map((event) => event.id).toSet();
    }
    final candidateLimit = (limit * 10).clamp(limit, 1000);
    final rows = await customSelect(
      '''
        SELECT
          kind,
          record_id,
          title,
          snippet(world_search, 5, '[', ']', '…', 18) AS excerpt,
          bm25(world_search) AS rank
        FROM world_search
        WHERE world_search MATCH ? AND project_id = ?
        ORDER BY rank
        LIMIT ?
      ''',
      variables: [
        Variable.withString(matchExpression),
        Variable.withString(projectId),
        Variable.withInt(candidateLimit),
      ],
    ).get();
    final results = <WorldSearchResult>[];
    for (final row in rows) {
      final kind = row.read<String>('kind');
      final recordId = row.read<String>('record_id');
      if (kind == 'event' &&
          allowedEventIds != null &&
          !allowedEventIds.contains(recordId)) {
        continue;
      }
      results.add(
        WorldSearchResult(
          kind: kind,
          recordId: recordId,
          title: row.read<String>('title'),
          snippet: row.read<String>('excerpt'),
          rank: row.read<double>('rank'),
        ),
      );
      if (results.length == limit) break;
    }
    return results;
  }

  Future<void> rebuildSearchIndex(String projectId) async {
    await customStatement('DELETE FROM world_search WHERE project_id = ?', [
      projectId,
    ]);
    await _indexMaterializedRecords(projectId);
    final events = await (select(
      worldEventRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    for (final event in events) {
      await _indexEvent(event);
    }
  }

  Future<void> rebuildMaterializedSearchIndex(String projectId) async {
    await customStatement(
      "DELETE FROM world_search WHERE project_id = ? AND kind <> 'event'",
      [projectId],
    );
    await _indexMaterializedRecords(projectId);
  }

  Future<void> _indexMaterializedRecords(String projectId) async {
    final documents = await loadCanonDocuments(projectId);
    for (final document in documents) {
      await _upsertSearchDocument(
        kind: 'canon',
        recordId: document.id,
        projectId: projectId,
        title: document.title,
        body: document.body,
      );
    }
    final types = await (select(
      entityTypeRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    for (final type in types) {
      await _upsertSearchDocument(
        kind: 'entityType',
        recordId: type.id,
        projectId: projectId,
        title: type.name,
        body: '${type.description}\n${type.fieldsJson}',
      );
    }
    final entities = await loadEntities(projectId);
    for (final entity in entities) {
      final rawTags = jsonDecode(entity.tagsJson);
      final tags = rawTags is List<Object?>
          ? rawTags.whereType<String>().join(' ')
          : '';
      await _upsertSearchDocument(
        kind: 'entity',
        recordId: entity.id,
        projectId: projectId,
        title: entity.name,
        body: '${entity.summary}\n$tags\n${entity.valuesJson}',
      );
    }
    final relations = await loadRelations(projectId);
    for (final relation in relations) {
      await _upsertSearchDocument(
        kind: 'relation',
        recordId: relation.id,
        projectId: projectId,
        title: relation.type,
        body:
            '${relation.sourceId} ${relation.targetId} '
            '${relation.visibility} ${relation.valuesJson}',
      );
    }
    final rules = await (select(
      ruleRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    for (final rule in rules) {
      await _upsertSearchDocument(
        kind: 'rule',
        recordId: rule.id,
        projectId: projectId,
        title: rule.name,
        body: rule.definitionJson,
      );
    }
    final summaries = await (select(
      memorySummaryRecords,
    )..where((row) => row.projectId.equals(projectId))).get();
    for (final summary in summaries) {
      await _upsertSearchDocument(
        kind: 'memorySummary',
        recordId: summary.id,
        projectId: projectId,
        branchId: summary.branchId,
        title: summary.title,
        body: summary.content,
      );
    }
    final attachments = await loadAttachments(projectId);
    for (final attachment in attachments) {
      await _upsertSearchDocument(
        kind: 'attachment',
        recordId: attachment.id,
        projectId: projectId,
        title: attachment.fileName,
        body:
            '${attachment.mediaType} ${attachment.ownerKind} '
            '${attachment.sha256}',
      );
    }
    final maps = await loadWorldMaps(projectId);
    for (final map in maps) {
      await _upsertSearchDocument(
        kind: 'map',
        recordId: map.id,
        projectId: projectId,
        title: map.name,
        body: map.disclosureJson,
      );
      final features = await loadMapFeatures(map.id);
      for (final feature in features) {
        await _upsertSearchDocument(
          kind: 'mapFeature',
          recordId: feature.id,
          projectId: projectId,
          title: feature.label,
          body:
              '${feature.linkedRefsJson} ${feature.disclosureJson} '
              '${feature.sourceEventId ?? ''}',
        );
      }
    }
    final manuscripts = await loadManuscripts(projectId);
    for (final manuscript in manuscripts) {
      await _upsertSearchDocument(
        kind: 'manuscript',
        recordId: manuscript.id,
        projectId: projectId,
        title: manuscript.title,
        body: manuscript.synopsis,
      );
      final sections = await loadManuscriptSections(manuscript.id);
      for (final section in sections) {
        await _upsertSearchDocument(
          kind: 'manuscriptSection',
          recordId: section.id,
          projectId: projectId,
          title: section.title,
          body:
              '${section.bodyMarkdown}\n${section.notes}\n'
              '${section.linkedRefsJson}',
        );
      }
    }
  }

  Future<void> _indexEvent(WorldEventRecord event) {
    return _upsertSearchDocument(
      kind: 'event',
      recordId: event.id,
      projectId: event.projectId,
      branchId: event.branchId,
      title: event.eventType,
      body: '${event.publicNarrative}\n${event.truePayloadJson}',
    );
  }

  Future<void> _upsertSearchDocument({
    required String kind,
    required String recordId,
    required String projectId,
    required String title,
    required String body,
    String branchId = '',
  }) async {
    await customStatement(
      'DELETE FROM world_search WHERE kind = ? AND record_id = ?',
      [kind, recordId],
    );
    await customStatement(
      '''
        INSERT INTO world_search(
          kind,
          record_id,
          project_id,
          branch_id,
          title,
          body,
          search_terms
        ) VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        kind,
        recordId,
        projectId,
        branchId,
        title,
        body,
        _cjkSearchTerms('$title\n$body'),
      ],
    );
  }

  Future<void> _deleteSearchDocument({
    required String kind,
    required String recordId,
    required String projectId,
  }) {
    return customStatement(
      '''
        DELETE FROM world_search
        WHERE kind = ? AND record_id = ? AND project_id = ?
      ''',
      [kind, recordId, projectId],
    );
  }

  Stream<List<ProviderProfileRecord>> watchProviderProfiles() {
    return (select(
      providerProfileRecords,
    )..orderBy([(row) => OrderingTerm.asc(row.name)])).watch();
  }

  Future<ProviderProfileRecord?> findProviderProfile(String profileId) {
    return (select(
      providerProfileRecords,
    )..where((row) => row.id.equals(profileId))).getSingleOrNull();
  }

  Future<void> saveProviderProfile({
    required String id,
    required String name,
    required String providerKind,
    required String baseUrl,
    required String defaultModel,
    required String? credentialAlias,
    required Map<String, Object?> settings,
    bool enabled = true,
  }) {
    return into(providerProfileRecords).insertOnConflictUpdate(
      ProviderProfileRecordsCompanion.insert(
        id: id,
        name: name,
        providerKind: providerKind,
        baseUrl: baseUrl,
        defaultModel: Value(defaultModel),
        credentialAlias: Value(credentialAlias),
        settingsJson: encodeJson(settings),
        enabled: Value(enabled),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<ProviderProfileDeletionImpact> inspectProviderProfileDeletion(
    String profileId,
  ) async {
    final profile = await findProviderProfile(profileId);
    if (profile == null) throw StateError('待删除的模型服务不存在');
    final entities = await select(worldEntityRecords).get();
    var primarySeatCount = 0;
    var fallbackSeatCount = 0;
    for (final entity in entities) {
      final seat = AgentSeat.fromJson(decodeJsonMap(entity.seatJson));
      if (seat.providerProfileId == profileId) primarySeatCount += 1;
      if (seat.fallbackProviderProfileId == profileId) {
        fallbackSeatCount += 1;
      }
    }
    final prices = await (select(
      modelPriceRecords,
    )..where((row) => row.providerProfileId.equals(profileId))).get();
    return ProviderProfileDeletionImpact(
      primarySeatCount: primarySeatCount,
      fallbackSeatCount: fallbackSeatCount,
      modelPriceCount: prices.length,
    );
  }

  Future<ProviderProfileDeletionImpact> deleteProviderProfile(
    String profileId,
  ) {
    return transaction(() async {
      final impact = await inspectProviderProfileDeletion(profileId);
      final entities = await select(worldEntityRecords).get();
      for (final record in entities) {
        final entity = _worldEntityFromRecord(record);
        final seat = entity.seat;
        final usesPrimary = seat.providerProfileId == profileId;
        final usesFallback = seat.fallbackProviderProfileId == profileId;
        if (!usesPrimary && !usesFallback) continue;

        var nextMode = seat.mode;
        String? nextProviderProfileId = seat.providerProfileId;
        String? nextModel = seat.model;
        String? nextFallbackProviderProfileId = seat.fallbackProviderProfileId;
        String? nextFallbackModel = seat.fallbackModel;
        var nextFallbackEnabled = seat.fallbackEnabled;
        if (usesPrimary) {
          nextProviderProfileId = null;
          nextModel = null;
          if (seat.mode != ControllerMode.human) {
            nextMode = ControllerMode.inactive;
          }
        }
        if (usesFallback) {
          nextFallbackProviderProfileId = null;
          nextFallbackModel = null;
          nextFallbackEnabled = false;
        }
        await commitEntityChange(
          entity.copyWith(
            seat: AgentSeat(
              mode: nextMode,
              providerProfileId: nextProviderProfileId,
              model: nextModel,
              systemPrompt: seat.systemPrompt,
              goals: seat.goals,
              maxOutputTokens: seat.maxOutputTokens,
              temperature: seat.temperature,
              fallbackProviderProfileId: nextFallbackProviderProfileId,
              fallbackModel: nextFallbackModel,
              fallbackEnabled: nextFallbackEnabled,
            ),
          ),
          eventType: 'control.provider.removed',
        );
      }
      await (delete(
        modelPriceRecords,
      )..where((row) => row.providerProfileId.equals(profileId))).go();
      await (delete(
        providerProfileRecords,
      )..where((row) => row.id.equals(profileId))).go();
      return impact;
    });
  }

  Stream<List<ModelPriceRecord>> watchModelPrices() {
    return (select(modelPriceRecords)..orderBy([
          (row) => OrderingTerm.asc(row.providerProfileId),
          (row) => OrderingTerm.asc(row.model),
        ]))
        .watch();
  }

  Future<List<ModelPriceRecord>> loadModelPrices() {
    return (select(modelPriceRecords)..orderBy([
          (row) => OrderingTerm.asc(row.providerProfileId),
          (row) => OrderingTerm.asc(row.model),
        ]))
        .get();
  }

  Future<ModelPriceRecord?> findModelPrice({
    required String providerProfileId,
    required String model,
  }) {
    return (select(modelPriceRecords)..where(
          (row) =>
              row.providerProfileId.equals(providerProfileId) &
              row.model.equals(model),
        ))
        .getSingleOrNull();
  }

  Future<void> saveModelPrice({
    String? id,
    required String providerProfileId,
    required String model,
    required double inputUsdPerMillion,
    required double outputUsdPerMillion,
    String sourceLabel = '',
  }) async {
    final normalizedProfileId = providerProfileId.trim();
    final normalizedModel = model.trim();
    if (normalizedProfileId.isEmpty || normalizedModel.isEmpty) {
      throw ArgumentError('模型服务和模型名称不能为空');
    }
    if (!inputUsdPerMillion.isFinite ||
        inputUsdPerMillion < 0 ||
        !outputUsdPerMillion.isFinite ||
        outputUsdPerMillion < 0) {
      throw ArgumentError('模型价格必须是非负有限数值');
    }
    final existing = await findModelPrice(
      providerProfileId: normalizedProfileId,
      model: normalizedModel,
    );
    await into(modelPriceRecords).insertOnConflictUpdate(
      ModelPriceRecordsCompanion.insert(
        id: existing?.id ?? id ?? _uuid.v4(),
        providerProfileId: normalizedProfileId,
        model: normalizedModel,
        inputUsdPerMillion: inputUsdPerMillion,
        outputUsdPerMillion: outputUsdPerMillion,
        sourceLabel: Value(sourceLabel.trim()),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> deleteModelPrice(String id) {
    return (delete(modelPriceRecords)..where((row) => row.id.equals(id))).go();
  }

  Future<String> createAutoRun({
    required String projectId,
    required String branchId,
    required String simulationRunId,
    required SimulationScale scale,
    required int maxSteps,
    required int maxTokens,
    required int? maxCostMicrousd,
    required int maxConcurrent,
  }) {
    if (maxSteps < 1 || maxTokens < 1) {
      throw ArgumentError('自动运行的步骤和 Token 上限必须大于零');
    }
    if (maxConcurrent < 1 || maxConcurrent > 5) {
      throw ArgumentError.value(
        maxConcurrent,
        'maxConcurrent',
        '并发上限必须在 1–5 之间',
      );
    }
    if (maxCostMicrousd != null && maxCostMicrousd < 1) {
      throw ArgumentError.value(
        maxCostMicrousd,
        'maxCostMicrousd',
        '费用上限必须大于零',
      );
    }
    return transaction(() async {
      final project = await findProject(projectId);
      final run = await findSimulationRun(simulationRunId);
      if (project == null ||
          project.currentBranchId != branchId ||
          run == null ||
          run.projectId != projectId ||
          run.branchId != branchId ||
          run.scale != scale.name) {
        throw StateError('自动运行目标已不存在或不在当前历史分支');
      }
      final running =
          await (select(autoRunRecords)..where(
                (row) =>
                    row.projectId.equals(projectId) &
                    row.status.equals(AutoRunStatus.running.name),
              ))
              .getSingleOrNull();
      if (running != null) throw StateError('这个世界已有自动运行任务');
      final id = _uuid.v4();
      final now = DateTime.now().toUtc();
      await into(autoRunRecords).insert(
        AutoRunRecordsCompanion.insert(
          id: id,
          projectId: projectId,
          branchId: branchId,
          simulationRunId: Value(simulationRunId),
          scale: scale.name,
          status: AutoRunStatus.running.name,
          maxSteps: maxSteps,
          maxTokens: maxTokens,
          maxCostMicrousd: Value(maxCostMicrousd),
          maxConcurrent: maxConcurrent,
          createdAt: now,
          updatedAt: now,
        ),
      );
      return id;
    });
  }

  Stream<List<AutoRunRecord>> watchAutoRuns(String projectId) {
    return (select(autoRunRecords)
          ..where((row) => row.projectId.equals(projectId))
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .watch();
  }

  Future<AutoRunRecord?> findAutoRun(String id) {
    return (select(
      autoRunRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
  }

  Future<void> resumeAutoRun({
    required String id,
    required String simulationRunId,
  }) {
    return transaction(() async {
      final session = await findAutoRun(id);
      if (session == null) throw StateError('自动运行记录不存在');
      if (session.status != AutoRunStatus.paused.name) {
        throw StateError('只有已暂停的自动运行可以恢复');
      }
      final running =
          await (select(autoRunRecords)..where(
                (row) =>
                    row.projectId.equals(session.projectId) &
                    row.status.equals(AutoRunStatus.running.name),
              ))
              .getSingleOrNull();
      if (running != null) throw StateError('这个世界已有自动运行任务');
      await (update(autoRunRecords)..where((row) => row.id.equals(id))).write(
        AutoRunRecordsCompanion(
          simulationRunId: Value(simulationRunId),
          status: Value(AutoRunStatus.running.name),
          stopReason: const Value(null),
          detail: const Value(''),
          updatedAt: Value(DateTime.now().toUtc()),
          completedAt: const Value(null),
        ),
      );
    });
  }

  Future<void> updateAutoRunStep({
    required String id,
    required int completedSteps,
    String? simulationRunId,
  }) {
    return (update(autoRunRecords)..where((row) => row.id.equals(id))).write(
      AutoRunRecordsCompanion(
        completedSteps: Value(completedSteps),
        simulationRunId: simulationRunId == null
            ? const Value.absent()
            : Value(simulationRunId),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> finishAutoRun({
    required String id,
    required AutoRunStatus status,
    required AutoRunStopReason reason,
    required String detail,
  }) {
    if (status == AutoRunStatus.running) {
      throw ArgumentError.value(status, 'status', '结束状态不能是 running');
    }
    final now = DateTime.now().toUtc();
    return (update(autoRunRecords)..where((row) => row.id.equals(id))).write(
      AutoRunRecordsCompanion(
        status: Value(status.name),
        stopReason: Value(reason.name),
        detail: Value(detail),
        updatedAt: Value(now),
        completedAt: Value(status == AutoRunStatus.paused ? null : now),
      ),
    );
  }

  Future<void> recordModelUsage({
    required String autoRunId,
    required String projectId,
    required String branchId,
    required String? simulationRunId,
    required String providerProfileId,
    required String providerKind,
    required String model,
    required String requestId,
    required int inputTokens,
    required int outputTokens,
    required int totalTokens,
    required int? costMicrousd,
    required bool estimated,
    required bool fallback,
    required bool succeeded,
    required String outcome,
  }) {
    return transaction(() async {
      final session = await findAutoRun(autoRunId);
      if (session == null ||
          session.projectId != projectId ||
          session.branchId != branchId) {
        throw StateError('模型用量所属自动运行记录不存在');
      }
      await into(modelUsageRecords).insert(
        ModelUsageRecordsCompanion.insert(
          id: _uuid.v4(),
          autoRunId: autoRunId,
          projectId: projectId,
          branchId: branchId,
          simulationRunId: Value(simulationRunId),
          providerProfileId: providerProfileId,
          providerKind: providerKind,
          model: model,
          requestId: requestId,
          inputTokens: inputTokens,
          outputTokens: outputTokens,
          totalTokens: totalTokens,
          costMicrousd: Value(costMicrousd),
          estimated: estimated,
          fallback: Value(fallback),
          succeeded: succeeded,
          outcome: outcome,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      await (update(
        autoRunRecords,
      )..where((row) => row.id.equals(autoRunId))).write(
        AutoRunRecordsCompanion(
          inputTokens: Value(session.inputTokens + inputTokens),
          outputTokens: Value(session.outputTokens + outputTokens),
          totalTokens: Value(session.totalTokens + totalTokens),
          costMicrousd: Value(session.costMicrousd + (costMicrousd ?? 0)),
          unknownCostCount: Value(
            session.unknownCostCount + (costMicrousd == null ? 1 : 0),
          ),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
    });
  }

  Stream<List<ModelUsageRecord>> watchModelUsage(String autoRunId) {
    return (select(modelUsageRecords)
          ..where((row) => row.autoRunId.equals(autoRunId))
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .watch();
  }
}

Map<String, Object?> _checkpointMap(Object? value, String label) {
  if (value is! Map<Object?, Object?>) {
    throw FormatException('$label 不是对象');
  }
  return value.map((key, item) => MapEntry(key.toString(), item));
}

List<Map<String, Object?>> _checkpointList(Object? value) {
  if (value is! List<Object?>) {
    throw const FormatException('检查点记录列表无效');
  }
  return value
      .map((item) => _checkpointMap(item, 'checkpoint record'))
      .toList(growable: false);
}

String _checkpointString(Object? value, String label) {
  if (value is! String || value.isEmpty) {
    throw FormatException('$label 无效');
  }
  return value;
}

DateTime _checkpointDate(Object? value) {
  if (value is! String) throw const FormatException('检查点时间无效');
  final date = DateTime.tryParse(value);
  if (date == null) throw const FormatException('检查点时间无效');
  return date.toUtc();
}

String? _ftsMatchExpression(String query) {
  final tokens = query
      .trim()
      .split(RegExp(r'\s+'))
      .map((token) => token.trim())
      .where((token) => token.isNotEmpty)
      .expand(_ftsTermsForToken)
      .take(24)
      .toList(growable: false);
  if (tokens.isEmpty) return null;
  return tokens
      .map((token) => '"${token.replaceAll('"', '""')}"*')
      .join(' AND ');
}

Iterable<String> _ftsTermsForToken(String token) sync* {
  final runes = token.runes.toList(growable: false);
  if (runes.length <= 3 || !runes.every(_isCjkRune)) {
    yield token;
    return;
  }
  for (var index = 0; index <= runes.length - 3; index++) {
    yield String.fromCharCodes(runes.sublist(index, index + 3));
  }
}

String _cjkSearchTerms(String value) {
  final terms = <String>[];
  final run = <int>[];

  void flush() {
    if (run.isEmpty) return;
    for (var width = 1; width <= 3; width++) {
      if (run.length < width) break;
      for (var index = 0; index <= run.length - width; index++) {
        terms.add(String.fromCharCodes(run.sublist(index, index + width)));
      }
    }
    run.clear();
  }

  for (final rune in value.runes) {
    if (_isCjkRune(rune)) {
      run.add(rune);
    } else {
      flush();
    }
  }
  flush();
  return terms.join(' ');
}

bool _isCjkRune(int rune) {
  return (rune >= 0x3400 && rune <= 0x9fff) ||
      (rune >= 0x3040 && rune <= 0x30ff) ||
      (rune >= 0xac00 && rune <= 0xd7af);
}

List<ActionProposalRecord> _sortActionQueue(
  List<ActionProposalRecord> records,
) {
  final sorted = records.toList(growable: false);
  sorted.sort((left, right) {
    final leftPayload = decodeJsonMap(left.proposalJson);
    final rightPayload = decodeJsonMap(right.proposalJson);
    final leftInitiative = (leftPayload['initiative'] as num?)?.toInt() ?? 0;
    final rightInitiative = (rightPayload['initiative'] as num?)?.toInt() ?? 0;
    final byInitiative = rightInitiative.compareTo(leftInitiative);
    if (byInitiative != 0) return byInitiative;
    final byCreatedAt = left.createdAt.compareTo(right.createdAt);
    if (byCreatedAt != 0) return byCreatedAt;
    return left.id.compareTo(right.id);
  });
  return sorted;
}

QueryExecutor _openConnection() {
  return DatabaseConnection.delayed(
    Future(() async {
      final directory = await getApplicationSupportDirectory();
      final databaseFile = File(p.join(directory.path, 'world_weaver.sqlite'));
      return DatabaseConnection(
        NativeDatabase.createInBackground(databaseFile),
      );
    }),
  );
}
