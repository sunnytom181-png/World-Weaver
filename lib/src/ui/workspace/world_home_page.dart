import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import 'workspace_destination.dart';
import 'world_content.dart';
import 'world_home_projection.dart';
import 'world_home_scenes.dart';

class WorldHomePage extends ConsumerWidget {
  const WorldHomePage({
    super.key,
    required this.projectId,
    required this.onNavigate,
    required this.onOpenCreateTab,
    required this.onUseAdvancedMode,
  });

  final String projectId;
  final ValueChanged<WorkspaceDestinationId> onNavigate;
  final ValueChanged<int> onOpenCreateTab;
  final VoidCallback onUseAdvancedMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final documents =
        ref.watch(canonDocumentsProvider(projectId)).value ?? const [];
    final entities = ref.watch(entitiesProvider(projectId)).value ?? const [];
    final relations = ref.watch(relationsProvider(projectId)).value ?? const [];
    final rules = ref.watch(rulesProvider(projectId)).value ?? const [];
    final attachments =
        ref.watch(attachmentsProvider(projectId)).value ?? const [];
    final visualBindings =
        ref
            .watch(
              visualAssetBindingsProvider((
                projectId: projectId,
                ownerId: null,
              )),
            )
            .value ??
        const [];
    final maps = ref.watch(worldMapsProvider(projectId)).value ?? const [];
    final manuscripts =
        ref.watch(manuscriptsProvider(projectId)).value ?? const [];
    final runs = ref.watch(simulationRunsProvider(projectId)).value ?? const [];
    final branches = ref.watch(branchesProvider(projectId)).value ?? const [];
    final branchId = project?.currentBranchId ?? '';
    final events = branchId.isEmpty
        ? const <WorldEventRecord>[]
        : ref.watch(branchEventsProvider(branchId)).value ?? const [];
    final interactions = branchId.isEmpty
        ? const <InteractionRecord>[]
        : ref
                  .watch(
                    interactionsProvider((
                      projectId: projectId,
                      branchId: branchId,
                    )),
                  )
                  .value ??
              const [];
    final activeRunCount = runs
        .where(
          (run) =>
              run.branchId == branchId &&
              !{
                SimulationRunStatus.completed.name,
                SimulationRunStatus.cancelled.name,
              }.contains(run.status),
        )
        .length;
    final waitingInteractionCount = interactions
        .where((item) => item.status == InteractionStatus.awaitingResponse.name)
        .length;
    final contents = buildWorldContentItems(
      documents: documents,
      entities: entities,
      relations: relations,
      rules: rules,
      events: events,
      attachments: attachments,
      maps: maps,
      manuscripts: manuscripts,
      currentBranchId: branchId,
    );
    final projection = WorldHomeProjection.build(
      project: project,
      branches: branches,
      entities: entities,
      relationRecords: relations,
      events: events,
      maps: maps,
      attachments: attachments,
      visualBindings: visualBindings,
      contents: contents,
      activeRunCount: activeRunCount,
      waitingInteractionCount: waitingInteractionCount,
      documentCount: documents.length,
    );

    return WorldHomeScene(
      projection: projection,
      actions: WorldHomeSceneActions(
        onPrimary: () => onNavigate(
          projection.worldReady
              ? WorkspaceDestinationId.simulate
              : WorkspaceDestinationId.create,
        ),
        onOpenMap: () => onOpenCreateTab(3),
        onOpenRelations: () => onOpenCreateTab(5),
        onOpenCommunication: () =>
            onNavigate(WorkspaceDestinationId.communication),
        onOpenEntity: () => onOpenCreateTab(1),
        onUploadVisual: () {
          onUseAdvancedMode();
          onNavigate(WorkspaceDestinationId.more);
        },
      ),
    );
  }
}
