import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../domain/appearance.dart';
import 'world_weaver_theme.dart';

abstract final class AppTheme {
  static const ink = Color(0xFF182019);
  static const alabaster = Color(0xFFF7F5EF);
  static const paper = Color(0xFFFDFBF6);
  static const pine = Color(0xFF24502E);
  static const mineralBlue = Color(0xFF536F7E);
  static const copper = Color(0xFFA45732);

  static ThemeData light() =>
      build(AppearanceProfile.defaults, Brightness.light);

  static ThemeData dark() => build(AppearanceProfile.defaults, Brightness.dark);

  static ThemeData build(AppearanceProfile profile, Brightness brightness) {
    final tokens = WorldWeaverThemeFactory.tokens(profile, brightness);
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: _contrast(tokens.primary),
      primaryContainer: Color.alphaBlend(
        tokens.primary.withValues(alpha: dark ? 0.32 : 0.14),
        tokens.panel,
      ),
      onPrimaryContainer: tokens.ink,
      secondary: tokens.mapMarker,
      onSecondary: _contrast(tokens.mapMarker),
      secondaryContainer: Color.alphaBlend(
        tokens.mapMarker.withValues(alpha: dark ? 0.28 : 0.13),
        tokens.panel,
      ),
      onSecondaryContainer: tokens.ink,
      tertiary: tokens.accent,
      onTertiary: _contrast(tokens.accent),
      tertiaryContainer: Color.alphaBlend(
        tokens.accent.withValues(alpha: dark ? 0.3 : 0.16),
        tokens.panel,
      ),
      onTertiaryContainer: tokens.ink,
      error: tokens.danger,
      onError: _contrast(tokens.danger),
      errorContainer: Color.alphaBlend(
        tokens.danger.withValues(alpha: dark ? 0.28 : 0.13),
        tokens.panel,
      ),
      onErrorContainer: tokens.ink,
      surface: tokens.canvas,
      onSurface: tokens.ink,
      surfaceContainerLowest: tokens.panel,
      surfaceContainerLow: Color.lerp(tokens.panel, tokens.panelStrong, 0.2)!,
      surfaceContainer: Color.lerp(tokens.panel, tokens.panelStrong, 0.42)!,
      surfaceContainerHigh: Color.lerp(tokens.panel, tokens.panelStrong, 0.65)!,
      surfaceContainerHighest: tokens.panelStrong,
      onSurfaceVariant: tokens.mutedInk,
      outline: tokens.border,
      outlineVariant: tokens.border.withValues(alpha: 0.58),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: tokens.ink,
      onInverseSurface: tokens.canvas,
      inversePrimary: tokens.glow,
      surfaceTint: Colors.transparent,
    );
    return _base(scheme, tokens, profile);
  }

  static Color _contrast(Color color) =>
      color.computeLuminance() > 0.45 ? const Color(0xFF101210) : Colors.white;

  static ThemeData _base(
    ColorScheme scheme,
    WorldWeaverThemeTokens tokens,
    AppearanceProfile profile,
  ) {
    final isDark = scheme.brightness == Brightness.dark;
    const sansFallback = <String>[
      'Microsoft YaHei UI',
      'PingFang SC',
      'Noto Sans CJK SC',
      'Noto Sans SC',
      'sans-serif',
    ];
    const serifFallback = <String>[
      'STZhongsong',
      'Source Han Serif SC',
      'Noto Serif CJK SC',
      'SimSun',
      'serif',
    ];

    final baseTextTheme =
        const TextTheme(
          displaySmall: TextStyle(
            fontSize: 38,
            height: 1.12,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.9,
          ),
          headlineLarge: TextStyle(
            fontSize: 30,
            height: 1.18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.45,
          ),
          headlineMedium: TextStyle(
            fontSize: 23,
            height: 1.22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
          ),
          headlineSmall: TextStyle(
            fontSize: 19,
            height: 1.28,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            height: 1.35,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            fontSize: 15,
            height: 1.4,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            fontSize: 13,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(fontSize: 16, height: 1.75),
          bodyMedium: TextStyle(fontSize: 14, height: 1.58),
          bodySmall: TextStyle(fontSize: 12, height: 1.5),
          labelLarge: TextStyle(
            fontSize: 14,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: TextStyle(
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            height: 1.25,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.15,
          ),
        ).apply(
          fontFamily: switch (profile.typographyPreset) {
            TypographyPreset.manuscript => 'KaiTi',
            TypographyPreset.atlasSerif => 'SimSun',
            TypographyPreset.themeDefault ||
            TypographyPreset.editorialSans => 'Microsoft YaHei UI',
          },
          fontFamilyFallback: sansFallback,
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );
    final serifDisplay = {
      WorldWeaverThemeId.atlasParchment,
      WorldWeaverThemeId.illuminatedCodex,
    }.contains(profile.themeId);
    final displayFamily = switch (profile.typographyPreset) {
      TypographyPreset.themeDefault =>
        serifDisplay ? 'SimSun' : 'Microsoft YaHei UI',
      TypographyPreset.editorialSans => 'Microsoft YaHei UI',
      TypographyPreset.atlasSerif => 'SimSun',
      TypographyPreset.manuscript => 'KaiTi',
    };
    final displayFallback = switch (profile.typographyPreset) {
      TypographyPreset.atlasSerif ||
      TypographyPreset.manuscript => serifFallback,
      TypographyPreset.themeDefault =>
        serifDisplay ? serifFallback : sansFallback,
      TypographyPreset.editorialSans => sansFallback,
    };
    final displayWeight = _offsetWeight(
      profile.themeId == WorldWeaverThemeId.kineticEditorial
          ? FontWeight.w900
          : FontWeight.w700,
      profile.fontWeightOffset,
    );
    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 38 * profile.titleScale,
        fontWeight: displayWeight,
        letterSpacing: profile.themeId == WorldWeaverThemeId.kineticEditorial
            ? -1.5
            : -0.9,
      ),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 30 * profile.titleScale,
        fontWeight: displayWeight,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 23 * profile.titleScale,
      ),
    );

    const easeOut = Cubic(0.23, 1, 0.32, 1);
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      extensions: [tokens],
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      textTheme: textTheme,
      visualDensity: switch (profile.informationDensity) {
        InformationDensity.compact => VisualDensity.compact,
        InformationDensity.standard => VisualDensity.standard,
        InformationDensity.spacious => VisualDensity.comfortable,
      },
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      focusColor: scheme.primary.withValues(alpha: 0.12),
      hoverColor: scheme.primary.withValues(alpha: 0.055),
      highlightColor: scheme.primary.withValues(alpha: 0.08),
      dividerColor: scheme.outlineVariant,
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.panelRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
        ),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 42)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          animationDuration: const Duration(milliseconds: 140),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 42)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          animationDuration: const Duration(milliseconds: 140),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          animationDuration: const Duration(milliseconds: 140),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
          iconSize: const WidgetStatePropertyAll(20),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
          ),
          animationDuration: const Duration(milliseconds: 140),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        labelStyle: textTheme.labelMedium,
      ),
      listTileTheme: ListTileThemeData(
        dense: true,
        minTileHeight: 48,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        iconColor: scheme.onSurfaceVariant,
        selectedColor: scheme.onPrimaryContainer,
        selectedTileColor: scheme.primaryContainer,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: scheme.outlineVariant,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: scheme.onSurface,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
        overlayColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: 0.055),
        ),
        tabAlignment: TabAlignment.start,
      ),
      dialogTheme: DialogThemeData(
        elevation: isDark ? 8 : 18,
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: isDark ? 8 : 18,
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        backgroundColor: isDark
            ? scheme.surfaceContainerHighest
            : scheme.onSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? scheme.onSurface : scheme.surface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        showDuration: const Duration(seconds: 4),
        decoration: BoxDecoration(
          color: scheme.onSurface,
          borderRadius: BorderRadius.circular(7),
        ),
        textStyle: textTheme.labelMedium?.copyWith(color: scheme.surface),
      ),
      navigationRailTheme: NavigationRailThemeData(
        minWidth: 64,
        minExtendedWidth: 220,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 22),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 21,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        labelType: NavigationRailLabelType.none,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 10,
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.panelRadius),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(
            backgroundColor: Colors.transparent,
          ),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(
            backgroundColor: Colors.transparent,
          ),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(
            backgroundColor: Colors.transparent,
          ),
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(
            backgroundColor: Colors.transparent,
          ),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const RoundedRectangleBorder(),
        collapsedShape: const RoundedRectangleBorder(),
        iconColor: scheme.onSurfaceVariant,
        collapsedIconColor: scheme.onSurfaceVariant,
        expansionAnimationStyle: const AnimationStyle(
          duration: Duration(milliseconds: 200),
          reverseDuration: Duration(milliseconds: 140),
          curve: easeOut,
          reverseCurve: easeOut,
        ),
      ),
    );
  }
}

FontWeight _offsetWeight(FontWeight base, int offset) {
  final target = (base.value + offset).clamp(100, 900);
  return FontWeight.values.reduce(
    (closest, candidate) =>
        (candidate.value - target).abs() < (closest.value - target).abs()
        ? candidate
        : closest,
  );
}
