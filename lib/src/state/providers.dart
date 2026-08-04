import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/appearance_service.dart';
import '../data/portrait_matting_service.dart';
import '../data/visual_asset_service.dart';
import '../domain/appearance.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import '../simulation/auto_run_controller.dart';
import '../simulation/actor_view_service.dart';
import '../simulation/immersive_host_controller.dart';
import '../simulation/model_request_coordinator.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final appearanceServiceProvider = Provider<AppearanceService>((ref) {
  return AppearanceService(ref.watch(databaseProvider));
});

final visualAssetServiceProvider = Provider<VisualAssetService>((ref) {
  return VisualAssetService(ref.watch(databaseProvider));
});

final portraitMattingServiceProvider = Provider<PortraitMattingService>((ref) {
  final service = PortraitMattingService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final visualAssetBindingsProvider =
    StreamProvider.family<
      List<VisualAssetBindingRecord>,
      ({String projectId, String? ownerId})
    >((ref, target) {
      return ref
          .watch(databaseProvider)
          .watchVisualAssetBindings(
            projectId: target.projectId,
            ownerId: target.ownerId,
          );
    });

final globalAppearanceProvider = StreamProvider<AppearanceProfile>((ref) {
  return ref.watch(appearanceServiceProvider).watchGlobalProfile();
});

final customAppearancePresetsProvider = StreamProvider<List<AppearanceProfile>>(
  (ref) {
    return ref.watch(appearanceServiceProvider).watchCustomPresets();
  },
);

final projectAppearanceSelectionProvider =
    StreamProvider.family<ProjectAppearanceSelection, String>((ref, projectId) {
      return ref
          .watch(appearanceServiceProvider)
          .watchProjectSelection(projectId);
    });

final effectiveProjectAppearanceProvider =
    Provider.family<AppearanceProfile, String>((ref, projectId) {
      final global =
          ref.watch(globalAppearanceProvider).value ??
          AppearanceProfile.defaults;
      final selection = ref
          .watch(projectAppearanceSelectionProvider(projectId))
          .value;
      if (selection == null || selection.followsGlobal) return global;
      return selection.profile;
    });

final credentialStoreProvider = Provider<CredentialStore>((ref) {
  return SecureCredentialStore();
});

final modelRequestCoordinatorProvider = Provider<ModelRequestCoordinator>((
  ref,
) {
  final coordinator = ModelRequestCoordinator();
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

final activeModelOperationsProvider = StreamProvider<List<ModelOperation>>((
  ref,
) {
  return ref.watch(modelRequestCoordinatorProvider).watchOperations();
});

final autoRunControllerProvider = Provider<AutoRunController>((ref) {
  final controller = AutoRunController(
    database: ref.watch(databaseProvider),
    credentials: ref.watch(credentialStoreProvider),
    requestCoordinator: ref.watch(modelRequestCoordinatorProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

final immersiveHostControllerProvider = Provider<ImmersiveHostController>((
  ref,
) {
  return ImmersiveHostController(
    database: ref.watch(databaseProvider),
    credentials: ref.watch(credentialStoreProvider),
    requestCoordinator: ref.watch(modelRequestCoordinatorProvider),
  );
});

final projectsProvider = StreamProvider<List<ProjectRecord>>((ref) {
  return ref.watch(databaseProvider).watchProjects();
});

final projectProvider = StreamProvider.family<ProjectRecord?, String>((
  ref,
  projectId,
) {
  return ref.watch(databaseProvider).watchProject(projectId);
});

final actorViewProvider =
    FutureProvider.family<ActorView, ({String projectId, String actorId})>((
      ref,
      request,
    ) async {
      ref.watch(projectProvider(request.projectId));
      ref.watch(entitiesProvider(request.projectId));
      ref.watch(relationsProvider(request.projectId));
      ref.watch(
        entityKnowledgeProvider((
          projectId: request.projectId,
          observerId: request.actorId,
        )),
      );
      return ActorViewService(
        ref.watch(databaseProvider),
      ).build(projectId: request.projectId, actorId: request.actorId);
    });

final chatChannelsProvider =
    StreamProvider.family<
      List<ChatChannelRecord>,
      ({String projectId, String branchId})
    >((ref, request) {
      return ref
          .watch(databaseProvider)
          .watchChatChannels(
            projectId: request.projectId,
            branchId: request.branchId,
          );
    });

final chatMessagesProvider =
    StreamProvider.family<List<ChatMessageRecord>, String>((ref, channelId) {
      return ref.watch(databaseProvider).watchChatMessages(channelId);
    });

final interactionsProvider =
    StreamProvider.family<
      List<InteractionRecord>,
      ({String projectId, String branchId})
    >((ref, request) {
      return ref
          .watch(databaseProvider)
          .watchInteractions(
            projectId: request.projectId,
            branchId: request.branchId,
          );
    });

final canonDocumentsProvider =
    StreamProvider.family<List<CanonDocumentRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchCanonDocuments(projectId);
    });

final entityTypesProvider =
    StreamProvider.family<List<EntityTypeRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchEntityTypes(projectId);
    });

final entitiesProvider = StreamProvider.family<List<WorldEntityRecord>, String>(
  (ref, projectId) {
    return ref.watch(databaseProvider).watchEntities(projectId);
  },
);

final entityKnowledgeProvider =
    FutureProvider.family<
      List<KnowledgeFact>,
      ({String projectId, String observerId})
    >((ref, target) {
      return ref
          .watch(databaseProvider)
          .loadKnowledge(
            projectId: target.projectId,
            observerId: target.observerId,
          );
    });

final relationsProvider = StreamProvider.family<List<RelationRecord>, String>((
  ref,
  projectId,
) {
  return ref.watch(databaseProvider).watchRelations(projectId);
});

final rulesProvider = StreamProvider.family<List<RuleRecord>, String>((
  ref,
  projectId,
) {
  return ref.watch(databaseProvider).watchRules(projectId);
});

final memorySummariesProvider =
    StreamProvider.family<List<MemorySummaryRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchMemorySummaries(projectId);
    });

final attachmentsProvider =
    StreamProvider.family<List<AttachmentRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchAttachments(projectId);
    });

final projectActionsProvider =
    StreamProvider.family<List<ActionProposalRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchProjectActions(projectId);
    });

final projectKnowledgeProvider =
    StreamProvider.family<List<KnowledgeRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchProjectKnowledge(projectId);
    });

final worldMapsProvider = StreamProvider.family<List<WorldMapRecord>, String>((
  ref,
  projectId,
) {
  return ref.watch(databaseProvider).watchWorldMaps(projectId);
});

final mapLayersProvider = StreamProvider.family<List<MapLayerRecord>, String>((
  ref,
  mapId,
) {
  return ref.watch(databaseProvider).watchMapLayers(mapId);
});

final mapFeaturesProvider =
    StreamProvider.family<List<MapFeatureRecord>, String>((ref, mapId) {
      return ref.watch(databaseProvider).watchMapFeatures(mapId);
    });

final manuscriptsProvider =
    StreamProvider.family<List<ManuscriptRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchManuscripts(projectId);
    });

final manuscriptSectionsProvider =
    StreamProvider.family<List<ManuscriptSectionRecord>, String>((
      ref,
      manuscriptId,
    ) {
      return ref.watch(databaseProvider).watchManuscriptSections(manuscriptId);
    });

final simulationRunsProvider =
    StreamProvider.family<List<SimulationRunRecord>, String>((ref, projectId) {
      return ref.watch(databaseProvider).watchSimulationRuns(projectId);
    });

final pendingActionsProvider =
    StreamProvider.family<List<ActionProposalRecord>, String>((ref, projectId) {
      final branchId = ref.watch(
        projectProvider(
          projectId,
        ).select((project) => project.value?.currentBranchId),
      );
      if (branchId == null) {
        return Stream.value(const <ActionProposalRecord>[]);
      }
      final runs =
          ref.watch(simulationRunsProvider(projectId)).value ?? const [];
      final activeRun = runs
          .where(
            (run) =>
                run.branchId == branchId &&
                !{'completed', 'cancelled'}.contains(run.status),
          )
          .firstOrNull;
      return ref
          .watch(databaseProvider)
          .watchPendingActions(
            projectId,
            branchId: branchId,
            simulationRunId: activeRun?.id,
          );
    });

final branchesProvider = StreamProvider.family<List<BranchRecord>, String>((
  ref,
  projectId,
) {
  return ref.watch(databaseProvider).watchBranches(projectId);
});

final branchEventsProvider =
    StreamProvider.family<List<WorldEventRecord>, String>((ref, branchId) {
      return ref.watch(databaseProvider).watchBranchEvents(branchId);
    });

final providerProfilesProvider = StreamProvider<List<ProviderProfileRecord>>((
  ref,
) {
  return ref.watch(databaseProvider).watchProviderProfiles();
});

final modelPricesProvider = StreamProvider<List<ModelPriceRecord>>((ref) {
  return ref.watch(databaseProvider).watchModelPrices();
});

final autoRunsProvider = StreamProvider.family<List<AutoRunRecord>, String>((
  ref,
  projectId,
) {
  return ref.watch(databaseProvider).watchAutoRuns(projectId);
});
