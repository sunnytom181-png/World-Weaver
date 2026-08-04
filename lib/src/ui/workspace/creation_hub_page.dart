import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'entities_page.dart';
import 'factions_page.dart';
import 'living_graph_page.dart';
import 'map_page.dart';
import 'world_page.dart';
import 'writing_page.dart';
import 'world_canvas_page.dart';

class CreationHubPage extends StatelessWidget {
  const CreationHubPage({
    super.key,
    required this.projectId,
    required this.selectedIndex,
    required this.onSelected,
    this.worldPageKey,
    this.worldAiTargetKey,
    this.entitiesPageKey,
    this.relationTargetKey,
    this.factionsPageKey,
  });

  final String projectId;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final GlobalKey? worldPageKey;
  final GlobalKey? worldAiTargetKey;
  final GlobalKey? entitiesPageKey;
  final GlobalKey? relationTargetKey;
  final GlobalKey? factionsPageKey;

  static const labels = [
    '世界志',
    '人物与政权',
    '阵营与派系',
    '互动地图',
    '写作',
    '活世界图谱',
    '世界画布',
  ];
  static const icons = [
    Icons.menu_book_outlined,
    Icons.people_alt_outlined,
    Icons.groups_outlined,
    Icons.map_outlined,
    Icons.edit_note_outlined,
    Icons.hub_outlined,
    Icons.dashboard_customize_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final safeIndex = selectedIndex.clamp(0, labels.length - 1);
    return Column(
      children: [
        Container(
          height: 52,
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            itemCount: labels.length,
            separatorBuilder: (context, index) => const SizedBox(width: 6),
            itemBuilder: (context, index) => ChoiceChip(
              selected: index == safeIndex,
              avatar: Icon(icons[index], size: 17),
              label: AppText(labels[index]),
              onSelected: (_) => onSelected(index),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: safeIndex,
            children: [
              KeyedSubtree(
                key: worldPageKey,
                child: WorldPage(
                  projectId: projectId,
                  tutorialAiTargetKey: worldAiTargetKey,
                ),
              ),
              KeyedSubtree(
                key: entitiesPageKey,
                child: EntitiesPage(
                  projectId: projectId,
                  tutorialRelationTargetKey: relationTargetKey,
                ),
              ),
              KeyedSubtree(
                key: factionsPageKey,
                child: FactionsPage(projectId: projectId),
              ),
              MapPage(projectId: projectId),
              WritingPage(projectId: projectId),
              LivingGraphPage(projectId: projectId),
              WorldCanvasPage(projectId: projectId),
            ],
          ),
        ),
      ],
    );
  }
}
