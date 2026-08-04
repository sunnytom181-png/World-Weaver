import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/attachment_service.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import 'workspace_feature_scene.dart';

enum MapReaderLens { omniscient, public, actor }

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  String? _selectedMapId;
  String? _selectedLayerId;
  String _tool = 'marker';
  MapReaderLens _lens = MapReaderLens.omniscient;
  String? _actorId;
  final List<Offset> _draftPoints = [];
  final TransformationController _viewportController =
      TransformationController();

  @override
  void dispose() {
    _viewportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maps = ref.watch(worldMapsProvider(widget.projectId));
    return WWWorkspaceFeatureScene(
      kind: WorkspaceFeatureKind.map,
      title: '互动地图',
      subtitle: '在全知、公开与角色视角之间切换，让地点、路线和区域随世界一起演化。',
      child: maps.when(
        data: (items) {
          final selected =
              items.where((item) => item.id == _selectedMapId).firstOrNull ??
              items.firstOrNull;
          if (selected == null) return _EmptyMapPage(onCreate: _createMap);
          if (_selectedMapId != selected.id) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _selectedMapId = selected.id);
            });
          }
          final compact = MediaQuery.sizeOf(context).width < 760;
          final mapList = _MapList(
            maps: items,
            selectedId: selected.id,
            onSelected: (id) => setState(() {
              _selectedMapId = id;
              _selectedLayerId = null;
              _draftPoints.clear();
              _viewportController.value = Matrix4.identity();
            }),
            onCreate: _createMap,
          );
          final studio = _MapStudio(
            projectId: widget.projectId,
            map: selected,
            selectedLayerId: _selectedLayerId,
            tool: _tool,
            lens: _lens,
            actorId: _actorId,
            draftPoints: _draftPoints,
            viewportController: _viewportController,
            onLayerSelected: (id) => setState(() => _selectedLayerId = id),
            onToolChanged: (value) => setState(() {
              _tool = value;
              _draftPoints.clear();
            }),
            onLensChanged: (lens, actorId) => setState(() {
              _lens = lens;
              _actorId = actorId;
            }),
            onDraftPoint: (point) => setState(() => _draftPoints.add(point)),
            onDraftCleared: () => setState(_draftPoints.clear),
            onImportBackground: () => _importBackground(selected),
          );
          if (compact) {
            return Column(
              children: [
                SizedBox(height: 74, child: mapList),
                Expanded(child: studio),
              ],
            );
          }
          return Row(
            children: [
              SizedBox(width: 238, child: mapList),
              VerticalDivider(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              Expanded(child: studio),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: AppText(error.toString())),
      ),
    );
  }

  Future<void> _createMap() async {
    final controller = TextEditingController(text: '新地图');
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('创建互动地图'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '地图名称',
            hintText: '例如：北境政治地图',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('创建'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    final id = await ref
        .read(databaseProvider)
        .createWorldMap(projectId: widget.projectId, name: controller.text);
    if (mounted) setState(() => _selectedMapId = id);
  }

  Future<void> _importBackground(WorldMapRecord map) async {
    const typeGroup = XTypeGroup(
      label: '地图图片',
      extensions: ['png', 'jpg', 'jpeg', 'webp'],
    );
    final file = await openFile(acceptedTypeGroups: const [typeGroup]);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final lowerName = file.name.toLowerCase();
    final mediaType = lowerName.endsWith('.png')
        ? 'image/png'
        : lowerName.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    final database = ref.read(databaseProvider);
    final attachmentId = await AttachmentService(database).add(
      projectId: widget.projectId,
      fileName: file.name,
      mediaType: mediaType,
      bytes: bytes,
      ownerKind: AttachmentOwnerKind.worldMap,
      ownerId: map.id,
    );
    await database.updateWorldMap(
      mapId: map.id,
      projectId: widget.projectId,
      name: map.name,
      baseAttachmentId: attachmentId,
      width: map.width,
      height: map.height,
      viewport: decodeJsonMap(map.viewportJson),
      disclosure: decodeJsonMap(map.disclosureJson),
    );
  }
}

class _EmptyMapPage extends StatelessWidget {
  const _EmptyMapPage({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: const Icon(Icons.map_outlined, size: 28),
                ),
                const SizedBox(height: 18),
                AppText(
                  '让世界拥有可以探索的地理',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                AppText(
                  '导入一张底图，放置地点、区域和路线。之后可以用公开、全知或指定角色的视角查看。',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add),
                  label: const AppText('创建第一张地图'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapList extends StatelessWidget {
  const _MapList({
    required this.maps,
    required this.selectedId,
    required this.onSelected,
    required this.onCreate,
  });
  final List<WorldMapRecord> maps;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    if (compact) {
      return ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        children: [
          for (final map in maps)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: map.id == selectedId,
                label: AppText(map.name),
                onSelected: (_) => onSelected(map.id),
              ),
            ),
          IconButton.filledTonal(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
          ),
        ],
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  '地图册',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton.filledTonal(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: maps.length,
            itemBuilder: (context, index) {
              final map = maps[index];
              return ListTile(
                selected: map.id == selectedId,
                leading: const Icon(Icons.map_outlined),
                title: AppText(map.name),
                subtitle: AppText('${map.width} × ${map.height}'),
                onTap: () => onSelected(map.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MapStudio extends ConsumerWidget {
  const _MapStudio({
    required this.projectId,
    required this.map,
    required this.selectedLayerId,
    required this.tool,
    required this.lens,
    required this.actorId,
    required this.draftPoints,
    required this.viewportController,
    required this.onLayerSelected,
    required this.onToolChanged,
    required this.onLensChanged,
    required this.onDraftPoint,
    required this.onDraftCleared,
    required this.onImportBackground,
  });

  final String projectId;
  final WorldMapRecord map;
  final String? selectedLayerId;
  final String tool;
  final MapReaderLens lens;
  final String? actorId;
  final List<Offset> draftPoints;
  final TransformationController viewportController;
  final ValueChanged<String> onLayerSelected;
  final ValueChanged<String> onToolChanged;
  final void Function(MapReaderLens lens, String? actorId) onLensChanged;
  final ValueChanged<Offset> onDraftPoint;
  final VoidCallback onDraftCleared;
  final VoidCallback onImportBackground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layers = ref.watch(mapLayersProvider(map.id)).value ?? const [];
    final features = ref.watch(mapFeaturesProvider(map.id)).value ?? const [];
    final entities = ref.watch(entitiesProvider(projectId)).value ?? const [];
    final attachments =
        ref.watch(attachmentsProvider(projectId)).value ?? const [];
    final knowledge = lens == MapReaderLens.actor && actorId != null
        ? ref
                  .watch(
                    entityKnowledgeProvider((
                      projectId: projectId,
                      observerId: actorId!,
                    )),
                  )
                  .value ??
              const <KnowledgeFact>[]
        : const <KnowledgeFact>[];
    final activeLayer =
        layers.where((item) => item.id == selectedLayerId).firstOrNull ??
        layers.firstOrNull;
    if (activeLayer != null && selectedLayerId != activeLayer.id) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => onLayerSelected(activeLayer.id),
      );
    }
    final visibleLayerIds = layers
        .where((item) => item.visible)
        .map((item) => item.id)
        .toSet();
    final visibleFeatures = features
        .where((feature) => visibleLayerIds.contains(feature.layerId))
        .where((feature) => _featureVisible(feature, lens, actorId, knowledge))
        .toList(growable: false);
    final background = attachments
        .where((item) => item.id == map.baseAttachmentId)
        .firstOrNull;

    return Column(
      children: [
        _MapToolbar(
          map: map,
          layers: layers,
          activeLayer: activeLayer,
          entities: entities,
          tool: tool,
          lens: lens,
          actorId: actorId,
          draftPointCount: draftPoints.length,
          onLayerSelected: onLayerSelected,
          onToolChanged: onToolChanged,
          onLensChanged: onLensChanged,
          onAddLayer: () => _addLayer(context, ref),
          onToggleLayerVisibility: activeLayer == null
              ? null
              : () => _updateLayer(
                  ref,
                  activeLayer,
                  visible: !activeLayer.visible,
                ),
          onToggleLayerLock: activeLayer == null
              ? null
              : () =>
                    _updateLayer(ref, activeLayer, locked: !activeLayer.locked),
          onImportBackground: onImportBackground,
          onFinishShape: activeLayer == null
              ? null
              : () => _finishShape(context, ref, activeLayer),
          onCancelShape: onDraftCleared,
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: _InteractiveMapCanvas(
              map: map,
              background: background?.content,
              features: visibleFeatures,
              activeLayer: activeLayer,
              tool: tool,
              draftPoints: draftPoints,
              viewportController: viewportController,
              onDraftPoint: onDraftPoint,
              onCreateMarker: activeLayer == null
                  ? null
                  : (offset) =>
                        _createMarker(context, ref, activeLayer, offset),
              onMoveMarker: (feature, offset) =>
                  _moveMarker(ref, feature, offset),
              onDeleteFeature: (feature) => ref
                  .read(databaseProvider)
                  .deleteMapFeature(
                    projectId: projectId,
                    featureId: feature.id,
                  ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addLayer(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: '新图层');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('添加地图图层'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('添加'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final id = await ref
        .read(databaseProvider)
        .saveMapLayer(
          projectId: projectId,
          mapId: map.id,
          name: controller.text,
          sortOrder: 999,
        );
    onLayerSelected(id);
  }

  Future<void> _updateLayer(
    WidgetRef ref,
    MapLayerRecord layer, {
    bool? visible,
    bool? locked,
  }) {
    return ref
        .read(databaseProvider)
        .saveMapLayer(
          id: layer.id,
          projectId: projectId,
          mapId: layer.mapId,
          name: layer.name,
          kind: layer.kind,
          sortOrder: layer.sortOrder,
          visible: visible ?? layer.visible,
          locked: locked ?? layer.locked,
        );
  }

  Future<void> _createMarker(
    BuildContext context,
    WidgetRef ref,
    MapLayerRecord layer,
    Offset offset,
  ) async {
    final controller = TextEditingController(text: '新地点');
    var tier = 'public';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('放置地点'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(labelText: '名称'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: tier,
                decoration: const InputDecoration(labelText: '可见范围'),
                items: const [
                  DropdownMenuItem(value: 'public', child: AppText('公开')),
                  DropdownMenuItem(value: 'familiar', child: AppText('熟悉者可见')),
                  DropdownMenuItem(value: 'secret', child: AppText('秘密')),
                  DropdownMenuItem(
                    value: 'creatorOnly',
                    child: AppText('仅创作者'),
                  ),
                ],
                onChanged: (value) =>
                    setDialogState(() => tier = value ?? tier),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const AppText('放置'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    await ref
        .read(databaseProvider)
        .saveMapFeature(
          projectId: projectId,
          mapId: map.id,
          layerId: layer.id,
          kind: 'marker',
          label: controller.text,
          geometry: {'x': offset.dx, 'y': offset.dy},
          disclosure: {'tier': tier, 'audienceIds': const <String>[]},
        );
  }

  Future<void> _moveMarker(
    WidgetRef ref,
    MapFeatureRecord feature,
    Offset offset,
  ) {
    return ref
        .read(databaseProvider)
        .saveMapFeature(
          id: feature.id,
          projectId: projectId,
          mapId: feature.mapId,
          layerId: feature.layerId,
          kind: feature.kind,
          label: feature.label,
          geometry: {'x': offset.dx, 'y': offset.dy},
          style: decodeJsonMap(feature.styleJson),
          linkedRefs: _jsonObjectList(feature.linkedRefsJson),
          disclosure: decodeJsonMap(feature.disclosureJson),
          sourceEventId: feature.sourceEventId,
        );
  }

  Future<void> _finishShape(
    BuildContext context,
    WidgetRef ref,
    MapLayerRecord layer,
  ) async {
    if (draftPoints.length < 2) return;
    final controller = TextEditingController(
      text: tool == 'region' ? '新区域' : '新路线',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(tool == 'region' ? '创建区域' : '创建路线'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('完成'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    await ref
        .read(databaseProvider)
        .saveMapFeature(
          projectId: projectId,
          mapId: map.id,
          layerId: layer.id,
          kind: tool,
          label: controller.text,
          geometry: {
            'points': [
              for (final point in draftPoints) {'x': point.dx, 'y': point.dy},
            ],
          },
          style: {'color': '#24502E'},
        );
    onDraftCleared();
  }
}

class _MapToolbar extends StatelessWidget {
  const _MapToolbar({
    required this.map,
    required this.layers,
    required this.activeLayer,
    required this.entities,
    required this.tool,
    required this.lens,
    required this.actorId,
    required this.draftPointCount,
    required this.onLayerSelected,
    required this.onToolChanged,
    required this.onLensChanged,
    required this.onAddLayer,
    required this.onToggleLayerVisibility,
    required this.onToggleLayerLock,
    required this.onImportBackground,
    required this.onFinishShape,
    required this.onCancelShape,
  });
  final WorldMapRecord map;
  final List<MapLayerRecord> layers;
  final MapLayerRecord? activeLayer;
  final List<WorldEntityRecord> entities;
  final String tool;
  final MapReaderLens lens;
  final String? actorId;
  final int draftPointCount;
  final ValueChanged<String> onLayerSelected;
  final ValueChanged<String> onToolChanged;
  final void Function(MapReaderLens, String?) onLensChanged;
  final VoidCallback onAddLayer;
  final VoidCallback? onToggleLayerVisibility;
  final VoidCallback? onToggleLayerLock;
  final VoidCallback onImportBackground;
  final VoidCallback? onFinishShape;
  final VoidCallback onCancelShape;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'marker',
                icon: Icon(Icons.place_outlined),
                label: AppText('地点'),
              ),
              ButtonSegment(
                value: 'region',
                icon: Icon(Icons.pentagon_outlined),
                label: AppText('区域'),
              ),
              ButtonSegment(
                value: 'route',
                icon: Icon(Icons.route_outlined),
                label: AppText('路线'),
              ),
            ],
            selected: {tool},
            onSelectionChanged: (value) => onToolChanged(value.first),
          ),
          DropdownButton<String>(
            value: activeLayer?.id,
            hint: const AppText('选择图层'),
            items: [
              for (final layer in layers)
                DropdownMenuItem(value: layer.id, child: AppText(layer.name)),
            ],
            onChanged: (value) {
              if (value != null) onLayerSelected(value);
            },
          ),
          IconButton.filledTonal(
            tooltip: '添加图层',
            onPressed: onAddLayer,
            icon: const Icon(Icons.layers_outlined),
          ),
          IconButton(
            tooltip: activeLayer?.visible == true ? '隐藏当前图层' : '显示当前图层',
            onPressed: onToggleLayerVisibility,
            icon: Icon(
              activeLayer?.visible == true
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          IconButton(
            tooltip: activeLayer?.locked == true ? '解锁当前图层' : '锁定当前图层',
            onPressed: onToggleLayerLock,
            icon: Icon(
              activeLayer?.locked == true
                  ? Icons.lock_outline
                  : Icons.lock_open_outlined,
            ),
          ),
          OutlinedButton.icon(
            onPressed: onImportBackground,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: AppText(map.baseAttachmentId == null ? '导入底图' : '更换底图'),
          ),
          DropdownButton<MapReaderLens>(
            value: lens,
            items: const [
              DropdownMenuItem(
                value: MapReaderLens.omniscient,
                child: AppText('全知视角'),
              ),
              DropdownMenuItem(
                value: MapReaderLens.public,
                child: AppText('公开视角'),
              ),
              DropdownMenuItem(
                value: MapReaderLens.actor,
                child: AppText('角色视角'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;
              onLensChanged(
                value,
                value == MapReaderLens.actor
                    ? actorId ?? entities.firstOrNull?.id
                    : null,
              );
            },
          ),
          if (lens == MapReaderLens.actor)
            DropdownButton<String>(
              value: entities.any((item) => item.id == actorId)
                  ? actorId
                  : null,
              hint: const AppText('选择角色'),
              items: [
                for (final entity in entities)
                  DropdownMenuItem(
                    value: entity.id,
                    child: AppText(entity.name),
                  ),
              ],
              onChanged: (value) => onLensChanged(lens, value),
            ),
          if (tool != 'marker' && draftPointCount > 0) ...[
            FilledButton.tonalIcon(
              onPressed: draftPointCount >= 2 ? onFinishShape : null,
              icon: const Icon(Icons.check),
              label: AppText('完成（$draftPointCount 点）'),
            ),
            IconButton(onPressed: onCancelShape, icon: const Icon(Icons.close)),
          ],
        ],
      ),
    );
  }
}

class _InteractiveMapCanvas extends StatelessWidget {
  const _InteractiveMapCanvas({
    required this.map,
    required this.background,
    required this.features,
    required this.activeLayer,
    required this.tool,
    required this.draftPoints,
    required this.viewportController,
    required this.onDraftPoint,
    required this.onCreateMarker,
    required this.onMoveMarker,
    required this.onDeleteFeature,
  });
  final WorldMapRecord map;
  final Uint8List? background;
  final List<MapFeatureRecord> features;
  final MapLayerRecord? activeLayer;
  final String tool;
  final List<Offset> draftPoints;
  final TransformationController viewportController;
  final ValueChanged<Offset> onDraftPoint;
  final ValueChanged<Offset>? onCreateMarker;
  final void Function(MapFeatureRecord, Offset) onMoveMarker;
  final ValueChanged<MapFeatureRecord> onDeleteFeature;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, viewport) {
        final canvasSize = Size(map.width.toDouble(), map.height.toDouble());
        return InteractiveViewer(
          transformationController: viewportController,
          minScale: 0.2,
          maxScale: 8,
          constrained: false,
          boundaryMargin: const EdgeInsets.all(320),
          child: GestureDetector(
            onLongPressStart: activeLayer?.locked == true
                ? null
                : (details) {
                    final normalized = Offset(
                      (details.localPosition.dx / canvasSize.width).clamp(0, 1),
                      (details.localPosition.dy / canvasSize.height).clamp(
                        0,
                        1,
                      ),
                    );
                    if (tool == 'marker') {
                      onCreateMarker?.call(normalized);
                    } else {
                      onDraftPoint(normalized);
                    }
                  },
            child: SizedBox(
              width: canvasSize.width,
              height: canvasSize.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (background != null)
                    Image.memory(
                      background!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLowest,
                      ),
                      child: Center(
                        child: AppText(
                          '导入底图，或长按空白处放置地点',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ),
                  CustomPaint(
                    painter: _MapFeaturePainter(
                      features: features,
                      draftPoints: draftPoints,
                    ),
                  ),
                  for (final feature in features.where(
                    (item) => item.kind == 'marker',
                  ))
                    _MarkerWidget(
                      feature: feature,
                      canvasSize: canvasSize,
                      locked:
                          activeLayer?.locked == true ||
                          feature.layerId != activeLayer?.id,
                      onMoved: (offset) => onMoveMarker(feature, offset),
                      onDelete: () => onDeleteFeature(feature),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MarkerWidget extends StatefulWidget {
  const _MarkerWidget({
    required this.feature,
    required this.canvasSize,
    required this.locked,
    required this.onMoved,
    required this.onDelete,
  });
  final MapFeatureRecord feature;
  final Size canvasSize;
  final bool locked;
  final ValueChanged<Offset> onMoved;
  final VoidCallback onDelete;

  @override
  State<_MarkerWidget> createState() => _MarkerWidgetState();
}

class _MarkerWidgetState extends State<_MarkerWidget> {
  Offset? _dragPosition;

  @override
  Widget build(BuildContext context) {
    final geometry = decodeJsonMap(widget.feature.geometryJson);
    final saved = Offset(
      ((geometry['x'] as num?)?.toDouble() ?? 0.5) * widget.canvasSize.width,
      ((geometry['y'] as num?)?.toDouble() ?? 0.5) * widget.canvasSize.height,
    );
    final position = _dragPosition ?? saved;
    return Positioned(
      left: position.dx - 18,
      top: position.dy - 36,
      child: GestureDetector(
        onPanUpdate: widget.locked
            ? null
            : (details) => setState(() {
                _dragPosition = Offset(
                  (position.dx + details.delta.dx).clamp(
                    0,
                    widget.canvasSize.width,
                  ),
                  (position.dy + details.delta.dy).clamp(
                    0,
                    widget.canvasSize.height,
                  ),
                );
              }),
        onPanEnd: widget.locked
            ? null
            : (_) {
                final value = _dragPosition;
                if (value == null) return;
                widget.onMoved(
                  Offset(
                    value.dx / widget.canvasSize.width,
                    value.dy / widget.canvasSize.height,
                  ),
                );
                setState(() => _dragPosition = null);
              },
        onLongPress: widget.locked ? null : widget.onDelete,
        child: Column(
          children: [
            Material(
              color: Theme.of(context).colorScheme.primary,
              elevation: 3,
              shape: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(9),
                child: Icon(Icons.place, color: Colors.white, size: 20),
              ),
            ),
            Container(
              constraints: const BoxConstraints(maxWidth: 150),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(7),
              ),
              child: AppText(
                widget.feature.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapFeaturePainter extends CustomPainter {
  const _MapFeaturePainter({required this.features, required this.draftPoints});
  final List<MapFeatureRecord> features;
  final List<Offset> draftPoints;

  @override
  void paint(Canvas canvas, Size size) {
    for (final feature in features.where((item) => item.kind != 'marker')) {
      final geometry = decodeJsonMap(feature.geometryJson);
      final rawPoints = geometry['points'];
      if (rawPoints is! List<Object?>) continue;
      final points = rawPoints
          .whereType<Map<Object?, Object?>>()
          .map(
            (point) => Offset(
              ((point['x'] as num?)?.toDouble() ?? 0) * size.width,
              ((point['y'] as num?)?.toDouble() ?? 0) * size.height,
            ),
          )
          .toList(growable: false);
      if (points.length < 2) continue;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      if (feature.kind == 'region') path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(
            0xFF24502E,
          ).withValues(alpha: feature.kind == 'region' ? 0.24 : 0.85)
          ..style = feature.kind == 'region'
              ? PaintingStyle.fill
              : PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      if (feature.kind == 'region') {
        canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFF24502E)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
    if (draftPoints.isEmpty) return;
    final points = draftPoints
        .map((point) => Offset(point.dx * size.width, point.dy * size.height))
        .toList(growable: false);
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFA45732)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    for (final point in points) {
      canvas.drawCircle(point, 7, Paint()..color = const Color(0xFFA45732));
    }
  }

  @override
  bool shouldRepaint(covariant _MapFeaturePainter oldDelegate) =>
      oldDelegate.features != features ||
      oldDelegate.draftPoints != draftPoints;
}

bool _featureVisible(
  MapFeatureRecord feature,
  MapReaderLens lens,
  String? actorId,
  List<KnowledgeFact> knowledge,
) {
  if (lens == MapReaderLens.omniscient) return true;
  final disclosure = decodeJsonMap(feature.disclosureJson);
  final tier = disclosure['tier'] as String? ?? 'public';
  if (tier == 'public') return true;
  if (lens == MapReaderLens.public || actorId == null) return false;
  final audience = disclosure['audienceIds'];
  if (audience is List<Object?> && audience.contains(actorId)) return true;
  return knowledge.any(
    (fact) => fact.factKey == feature.id || fact.factKey == 'map:${feature.id}',
  );
}

List<Map<String, Object?>> _jsonObjectList(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List<Object?>) return const [];
  return decoded
      .whereType<Map<Object?, Object?>>()
      .map((item) => item.map((key, value) => MapEntry(key.toString(), value)))
      .toList(growable: false);
}
