import 'package:flutter/foundation.dart';

import '../domain/appearance.dart';

enum WorldHomeComposition {
  atlasSplit,
  midnightCinematic,
  kineticCollage,
  codexSpread,
}

enum WorkspaceFeatureComposition {
  atlasDossierRail,
  midnightHud,
  kineticManifest,
  codexLeaf,
}

@immutable
class ThemeCompositionSpec {
  const ThemeCompositionSpec({
    required this.themeId,
    required this.worldHome,
    required this.workspaceFeature,
    required this.desktopBreakpoint,
    required this.desktopSceneHeight,
    required this.primaryVisualFraction,
    required this.contentInset,
    required this.stageDelay,
  });

  final WorldWeaverThemeId themeId;
  final WorldHomeComposition worldHome;
  final WorkspaceFeatureComposition workspaceFeature;
  final double desktopBreakpoint;
  final double desktopSceneHeight;
  final double primaryVisualFraction;
  final double contentInset;
  final Duration stageDelay;

  bool usesDesktopComposition(double width) => width >= desktopBreakpoint;

  static ThemeCompositionSpec forTheme(WorldWeaverThemeId themeId) =>
      switch (themeId) {
        WorldWeaverThemeId.atlasParchment => const ThemeCompositionSpec(
          themeId: WorldWeaverThemeId.atlasParchment,
          worldHome: WorldHomeComposition.atlasSplit,
          workspaceFeature: WorkspaceFeatureComposition.atlasDossierRail,
          desktopBreakpoint: 920,
          desktopSceneHeight: 760,
          primaryVisualFraction: 0.46,
          contentInset: 20,
          stageDelay: Duration(milliseconds: 55),
        ),
        WorldWeaverThemeId.midnightChronicle => const ThemeCompositionSpec(
          themeId: WorldWeaverThemeId.midnightChronicle,
          worldHome: WorldHomeComposition.midnightCinematic,
          workspaceFeature: WorkspaceFeatureComposition.midnightHud,
          desktopBreakpoint: 980,
          desktopSceneHeight: 770,
          primaryVisualFraction: 0.58,
          contentInset: 18,
          stageDelay: Duration(milliseconds: 45),
        ),
        WorldWeaverThemeId.kineticEditorial => const ThemeCompositionSpec(
          themeId: WorldWeaverThemeId.kineticEditorial,
          worldHome: WorldHomeComposition.kineticCollage,
          workspaceFeature: WorkspaceFeatureComposition.kineticManifest,
          desktopBreakpoint: 940,
          desktopSceneHeight: 780,
          primaryVisualFraction: 0.64,
          contentInset: 16,
          stageDelay: Duration(milliseconds: 38),
        ),
        WorldWeaverThemeId.illuminatedCodex => const ThemeCompositionSpec(
          themeId: WorldWeaverThemeId.illuminatedCodex,
          worldHome: WorldHomeComposition.codexSpread,
          workspaceFeature: WorkspaceFeatureComposition.codexLeaf,
          desktopBreakpoint: 1000,
          desktopSceneHeight: 780,
          primaryVisualFraction: 0.5,
          contentInset: 28,
          stageDelay: Duration(milliseconds: 62),
        ),
      };
}
