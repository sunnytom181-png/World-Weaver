import 'package:flutter/material.dart';

import '../domain/appearance.dart';

@immutable
class WorldWeaverThemeTokens extends ThemeExtension<WorldWeaverThemeTokens> {
  const WorldWeaverThemeTokens({
    required this.themeId,
    required this.canvas,
    required this.panel,
    required this.panelStrong,
    required this.ink,
    required this.mutedInk,
    required this.primary,
    required this.accent,
    required this.danger,
    required this.mapMarker,
    required this.border,
    required this.glow,
    required this.radius,
    required this.panelRadius,
    required this.densityScale,
    required this.textureStrength,
    required this.decorationStrength,
    required this.hardEdges,
    required this.nativeBrightness,
    required this.imageTreatment,
  });

  final WorldWeaverThemeId themeId;
  final Color canvas;
  final Color panel;
  final Color panelStrong;
  final Color ink;
  final Color mutedInk;
  final Color primary;
  final Color accent;
  final Color danger;
  final Color mapMarker;
  final Color border;
  final Color glow;
  final double radius;
  final double panelRadius;
  final double densityScale;
  final double textureStrength;
  final double decorationStrength;
  final bool hardEdges;
  final Brightness nativeBrightness;
  final ImageTreatmentPreset imageTreatment;

  @override
  WorldWeaverThemeTokens copyWith({
    WorldWeaverThemeId? themeId,
    Color? canvas,
    Color? panel,
    Color? panelStrong,
    Color? ink,
    Color? mutedInk,
    Color? primary,
    Color? accent,
    Color? danger,
    Color? mapMarker,
    Color? border,
    Color? glow,
    double? radius,
    double? panelRadius,
    double? densityScale,
    double? textureStrength,
    double? decorationStrength,
    bool? hardEdges,
    Brightness? nativeBrightness,
    ImageTreatmentPreset? imageTreatment,
  }) {
    return WorldWeaverThemeTokens(
      themeId: themeId ?? this.themeId,
      canvas: canvas ?? this.canvas,
      panel: panel ?? this.panel,
      panelStrong: panelStrong ?? this.panelStrong,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      danger: danger ?? this.danger,
      mapMarker: mapMarker ?? this.mapMarker,
      border: border ?? this.border,
      glow: glow ?? this.glow,
      radius: radius ?? this.radius,
      panelRadius: panelRadius ?? this.panelRadius,
      densityScale: densityScale ?? this.densityScale,
      textureStrength: textureStrength ?? this.textureStrength,
      decorationStrength: decorationStrength ?? this.decorationStrength,
      hardEdges: hardEdges ?? this.hardEdges,
      nativeBrightness: nativeBrightness ?? this.nativeBrightness,
      imageTreatment: imageTreatment ?? this.imageTreatment,
    );
  }

  @override
  WorldWeaverThemeTokens lerp(
    covariant WorldWeaverThemeTokens? other,
    double t,
  ) {
    if (other == null) return this;
    return WorldWeaverThemeTokens(
      themeId: t < 0.5 ? themeId : other.themeId,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      panelStrong: Color.lerp(panelStrong, other.panelStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      mapMarker: Color.lerp(mapMarker, other.mapMarker, t)!,
      border: Color.lerp(border, other.border, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      radius: radius + (other.radius - radius) * t,
      panelRadius: panelRadius + (other.panelRadius - panelRadius) * t,
      densityScale: densityScale + (other.densityScale - densityScale) * t,
      textureStrength:
          textureStrength + (other.textureStrength - textureStrength) * t,
      decorationStrength:
          decorationStrength +
          (other.decorationStrength - decorationStrength) * t,
      hardEdges: t < 0.5 ? hardEdges : other.hardEdges,
      nativeBrightness: t < 0.5 ? nativeBrightness : other.nativeBrightness,
      imageTreatment: t < 0.5 ? imageTreatment : other.imageTreatment,
    );
  }
}

class WorldWeaverThemeScope extends InheritedWidget {
  const WorldWeaverThemeScope({
    super.key,
    required this.profile,
    required super.child,
  });

  final AppearanceProfile profile;

  static AppearanceProfile profileOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<WorldWeaverThemeScope>()
          ?.profile ??
      AppearanceProfile.defaults;

  static WorldWeaverThemeTokens tokensOf(BuildContext context) =>
      Theme.of(context).extension<WorldWeaverThemeTokens>() ??
      WorldWeaverThemeFactory.tokens(
        AppearanceProfile.defaults,
        Brightness.dark,
      );

  @override
  bool updateShouldNotify(WorldWeaverThemeScope oldWidget) =>
      oldWidget.profile.toJson().toString() != profile.toJson().toString();
}

abstract final class WorldWeaverThemeFactory {
  static const themeNames = <WorldWeaverThemeId, String>{
    WorldWeaverThemeId.atlasParchment: '苍绿图志',
    WorldWeaverThemeId.midnightChronicle: '暗夜编年',
    WorldWeaverThemeId.kineticEditorial: '蓝电宣言',
    WorldWeaverThemeId.illuminatedCodex: '鎏金秘典',
  };

  static const themeDescriptions = <WorldWeaverThemeId, String>{
    WorldWeaverThemeId.atlasParchment: '松绿、铜金与安静的制图档案',
    WorldWeaverThemeId.midnightChronicle: '深夜政治地图与电影式人物肖像',
    WorldWeaverThemeId.kineticEditorial: '高对比剪贴、强排版与因果切片',
    WorldWeaverThemeId.illuminatedCodex: '古籍、版画、纹章与火漆批注',
  };

  static Brightness nativeBrightness(WorldWeaverThemeId themeId) =>
      switch (themeId) {
        WorldWeaverThemeId.atlasParchment => Brightness.light,
        WorldWeaverThemeId.midnightChronicle => Brightness.dark,
        WorldWeaverThemeId.kineticEditorial => Brightness.light,
        WorldWeaverThemeId.illuminatedCodex => Brightness.light,
      };

  static Brightness resolveBrightness(
    AppearanceProfile profile,
    Brightness platformBrightness,
  ) => switch (profile.brightnessMode) {
    AppearanceBrightnessMode.native => nativeBrightness(profile.themeId),
    AppearanceBrightnessMode.system => platformBrightness,
    AppearanceBrightnessMode.light => Brightness.light,
    AppearanceBrightnessMode.dark => Brightness.dark,
  };

  static WorldWeaverThemeTokens tokens(
    AppearanceProfile profile,
    Brightness brightness,
  ) {
    final dark = brightness == Brightness.dark;
    final base = switch (profile.themeId) {
      WorldWeaverThemeId.atlasParchment => WorldWeaverThemeTokens(
        themeId: profile.themeId,
        canvas: dark ? const Color(0xFF151A16) : const Color(0xFFF2EEDF),
        panel: dark ? const Color(0xFF1C231D) : const Color(0xFFFBF8ED),
        panelStrong: dark ? const Color(0xFF283126) : const Color(0xFFE7E0CB),
        ink: dark ? const Color(0xFFEAE5D4) : const Color(0xFF182019),
        mutedInk: dark ? const Color(0xFFAAA895) : const Color(0xFF686859),
        primary: const Color(0xFF285638),
        accent: const Color(0xFFC1844F),
        danger: const Color(0xFFB54B3F),
        mapMarker: const Color(0xFFD29A63),
        border: dark ? const Color(0xFF495245) : const Color(0xFFC9C0A8),
        glow: const Color(0xFFE0B17C),
        radius: 8,
        panelRadius: 14,
        densityScale: _density(profile.informationDensity),
        textureStrength: profile.textureStrength,
        decorationStrength: profile.decorationStrength,
        hardEdges: false,
        nativeBrightness: Brightness.light,
        imageTreatment: profile.imageTreatment,
      ),
      WorldWeaverThemeId.midnightChronicle => WorldWeaverThemeTokens(
        themeId: profile.themeId,
        canvas: dark ? const Color(0xFF07141B) : const Color(0xFFE8EEF0),
        panel: dark ? const Color(0xFF0C1C24) : const Color(0xFFF5F8F8),
        panelStrong: dark ? const Color(0xFF132A32) : const Color(0xFFD8E5E7),
        ink: dark ? const Color(0xFFE8EEF0) : const Color(0xFF10242B),
        mutedInk: dark ? const Color(0xFF91A5A9) : const Color(0xFF52686D),
        primary: const Color(0xFF41B9B3),
        accent: const Color(0xFFD89A3D),
        danger: const Color(0xFFE2573E),
        mapMarker: const Color(0xFF45D1D5),
        border: dark ? const Color(0xFF25414A) : const Color(0xFFB7CACD),
        glow: const Color(0xFF54D7D2),
        radius: 6,
        panelRadius: 10,
        densityScale: _density(profile.informationDensity),
        textureStrength: profile.textureStrength,
        decorationStrength: profile.decorationStrength,
        hardEdges: false,
        nativeBrightness: Brightness.dark,
        imageTreatment: profile.imageTreatment,
      ),
      WorldWeaverThemeId.kineticEditorial => WorldWeaverThemeTokens(
        themeId: profile.themeId,
        canvas: dark ? const Color(0xFF080A09) : const Color(0xFFF1EFE6),
        panel: dark ? const Color(0xFF111311) : const Color(0xFFF9F7EF),
        panelStrong: dark ? const Color(0xFF1D211E) : const Color(0xFFE4E0D3),
        ink: dark ? const Color(0xFFF3F1E8) : const Color(0xFF101210),
        mutedInk: dark ? const Color(0xFFA3A79F) : const Color(0xFF5C5F59),
        primary: const Color(0xFF143CFF),
        accent: const Color(0xFFCAF018),
        danger: const Color(0xFFFF3B1F),
        mapMarker: const Color(0xFFFF4A2D),
        border: dark ? const Color(0xFF444741) : const Color(0xFFBEB9AB),
        glow: const Color(0xFF4161FF),
        radius: 0,
        panelRadius: 2,
        densityScale: _density(profile.informationDensity),
        textureStrength: profile.textureStrength,
        decorationStrength: profile.decorationStrength,
        hardEdges: true,
        nativeBrightness: Brightness.light,
        imageTreatment: profile.imageTreatment,
      ),
      WorldWeaverThemeId.illuminatedCodex => WorldWeaverThemeTokens(
        themeId: profile.themeId,
        canvas: dark ? const Color(0xFF16120D) : const Color(0xFFE7D4AE),
        panel: dark ? const Color(0xFF211A11) : const Color(0xFFF4E5C4),
        panelStrong: dark ? const Color(0xFF332719) : const Color(0xFFD8BD87),
        ink: dark ? const Color(0xFFF0DCB2) : const Color(0xFF2A2116),
        mutedInk: dark ? const Color(0xFFC1A97B) : const Color(0xFF756347),
        primary: const Color(0xFF153D78),
        accent: const Color(0xFFB47A18),
        danger: const Color(0xFF8D251E),
        mapMarker: const Color(0xFF1E5595),
        border: dark ? const Color(0xFF6E5530) : const Color(0xFFB08E54),
        glow: const Color(0xFFD5A83F),
        radius: 2,
        panelRadius: 6,
        densityScale: _density(profile.informationDensity),
        textureStrength: profile.textureStrength,
        decorationStrength: profile.decorationStrength,
        hardEdges: false,
        nativeBrightness: Brightness.light,
        imageTreatment: profile.imageTreatment,
      ),
    };

    Color override(int? value, Color fallback) =>
        value == null ? fallback : Color(value);
    return base.copyWith(
      primary: override(profile.primaryColor, base.primary),
      accent: override(profile.accentColor, base.accent),
      danger: override(profile.dangerColor, base.danger),
      mapMarker: override(profile.mapMarkerColor, base.mapMarker),
    );
  }

  static double _density(InformationDensity density) => switch (density) {
    InformationDensity.compact => 0.88,
    InformationDensity.standard => 1,
    InformationDensity.spacious => 1.14,
  };
}
