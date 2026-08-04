import 'dart:ui';

enum WorldWeaverThemeId {
  atlasParchment,
  midnightChronicle,
  kineticEditorial,
  illuminatedCodex,
}

enum AppearanceBrightnessMode { native, system, light, dark }

enum MotionLevel { off, subtle, standard, showcase }

enum InformationDensity { compact, standard, spacious }

enum TypographyPreset { themeDefault, editorialSans, atlasSerif, manuscript }

enum ImageTreatmentPreset {
  original,
  softBlend,
  hardCutout,
  duotoneHalftone,
  engravedInk,
}

enum VisualAssetSlot {
  portrait,
  fullBody,
  alternatePortrait,
  graphAvatar,
  gallery,
  emblem,
  flag,
  cover,
  rulerPortrait,
  mapTexture,
  worldBackground,
  loadingArtwork,
  illustration,
  thumbnail,
}

class AppearanceProfile {
  const AppearanceProfile({
    this.themeId = WorldWeaverThemeId.kineticEditorial,
    this.brightnessMode = AppearanceBrightnessMode.native,
    this.motionLevel = MotionLevel.standard,
    this.informationDensity = InformationDensity.standard,
    this.typographyPreset = TypographyPreset.themeDefault,
    this.imageTreatment = ImageTreatmentPreset.hardCutout,
    this.primaryColor,
    this.accentColor,
    this.dangerColor,
    this.mapMarkerColor,
    this.textureStrength = 0.55,
    this.decorationStrength = 0.65,
    this.titleScale = 1,
    this.fontWeightOffset = 0,
    this.name,
  });

  static const defaults = AppearanceProfile();

  final WorldWeaverThemeId themeId;
  final AppearanceBrightnessMode brightnessMode;
  final MotionLevel motionLevel;
  final InformationDensity informationDensity;
  final TypographyPreset typographyPreset;
  final ImageTreatmentPreset imageTreatment;
  final int? primaryColor;
  final int? accentColor;
  final int? dangerColor;
  final int? mapMarkerColor;
  final double textureStrength;
  final double decorationStrength;
  final double titleScale;
  final int fontWeightOffset;
  final String? name;

  AppearanceProfile copyWith({
    WorldWeaverThemeId? themeId,
    AppearanceBrightnessMode? brightnessMode,
    MotionLevel? motionLevel,
    InformationDensity? informationDensity,
    TypographyPreset? typographyPreset,
    ImageTreatmentPreset? imageTreatment,
    int? primaryColor,
    bool clearPrimaryColor = false,
    int? accentColor,
    bool clearAccentColor = false,
    int? dangerColor,
    bool clearDangerColor = false,
    int? mapMarkerColor,
    bool clearMapMarkerColor = false,
    double? textureStrength,
    double? decorationStrength,
    double? titleScale,
    int? fontWeightOffset,
    String? name,
    bool clearName = false,
  }) {
    return AppearanceProfile(
      themeId: themeId ?? this.themeId,
      brightnessMode: brightnessMode ?? this.brightnessMode,
      motionLevel: motionLevel ?? this.motionLevel,
      informationDensity: informationDensity ?? this.informationDensity,
      typographyPreset: typographyPreset ?? this.typographyPreset,
      imageTreatment: imageTreatment ?? this.imageTreatment,
      primaryColor: clearPrimaryColor
          ? null
          : primaryColor ?? this.primaryColor,
      accentColor: clearAccentColor ? null : accentColor ?? this.accentColor,
      dangerColor: clearDangerColor ? null : dangerColor ?? this.dangerColor,
      mapMarkerColor: clearMapMarkerColor
          ? null
          : mapMarkerColor ?? this.mapMarkerColor,
      textureStrength: textureStrength ?? this.textureStrength,
      decorationStrength: decorationStrength ?? this.decorationStrength,
      titleScale: titleScale ?? this.titleScale,
      fontWeightOffset: fontWeightOffset ?? this.fontWeightOffset,
      name: clearName ? null : name ?? this.name,
    );
  }

  Map<String, Object?> toJson() => {
    'version': 1,
    'themeId': themeId.name,
    'brightnessMode': brightnessMode.name,
    'motionLevel': motionLevel.name,
    'informationDensity': informationDensity.name,
    'typographyPreset': typographyPreset.name,
    'imageTreatment': imageTreatment.name,
    if (primaryColor != null) 'primaryColor': primaryColor,
    if (accentColor != null) 'accentColor': accentColor,
    if (dangerColor != null) 'dangerColor': dangerColor,
    if (mapMarkerColor != null) 'mapMarkerColor': mapMarkerColor,
    'textureStrength': textureStrength.clamp(0, 1),
    'decorationStrength': decorationStrength.clamp(0, 1),
    'titleScale': titleScale.clamp(0.85, 1.3),
    'fontWeightOffset': fontWeightOffset.clamp(-200, 200),
    if (name != null && name!.trim().isNotEmpty) 'name': name!.trim(),
  };

  factory AppearanceProfile.fromJson(Map<String, Object?> json) {
    T enumValue<T extends Enum>(List<T> values, Object? raw, T fallback) {
      final name = raw?.toString();
      return values.where((value) => value.name == name).firstOrNull ??
          fallback;
    }

    double number(Object? value, double fallback) =>
        value is num ? value.toDouble() : fallback;

    final themeId = enumValue(
      WorldWeaverThemeId.values,
      json['themeId'],
      WorldWeaverThemeId.kineticEditorial,
    );
    return AppearanceProfile(
      themeId: themeId,
      brightnessMode: enumValue(
        AppearanceBrightnessMode.values,
        json['brightnessMode'],
        AppearanceBrightnessMode.native,
      ),
      motionLevel: enumValue(
        MotionLevel.values,
        json['motionLevel'],
        MotionLevel.standard,
      ),
      informationDensity: enumValue(
        InformationDensity.values,
        json['informationDensity'],
        InformationDensity.standard,
      ),
      typographyPreset: enumValue(
        TypographyPreset.values,
        json['typographyPreset'],
        TypographyPreset.themeDefault,
      ),
      imageTreatment: enumValue(
        ImageTreatmentPreset.values,
        json['imageTreatment'],
        _defaultTreatment(themeId),
      ),
      primaryColor: (json['primaryColor'] as num?)?.toInt(),
      accentColor: (json['accentColor'] as num?)?.toInt(),
      dangerColor: (json['dangerColor'] as num?)?.toInt(),
      mapMarkerColor: (json['mapMarkerColor'] as num?)?.toInt(),
      textureStrength: number(json['textureStrength'], 0.55).clamp(0, 1),
      decorationStrength: number(json['decorationStrength'], 0.65).clamp(0, 1),
      titleScale: number(json['titleScale'], 1).clamp(0.85, 1.3),
      fontWeightOffset: ((json['fontWeightOffset'] as num?)?.toInt() ?? 0)
          .clamp(-200, 200),
      name: json['name'] as String?,
    );
  }

  static ImageTreatmentPreset _defaultTreatment(WorldWeaverThemeId theme) =>
      switch (theme) {
        WorldWeaverThemeId.atlasParchment => ImageTreatmentPreset.softBlend,
        WorldWeaverThemeId.midnightChronicle => ImageTreatmentPreset.softBlend,
        WorldWeaverThemeId.kineticEditorial => ImageTreatmentPreset.hardCutout,
        WorldWeaverThemeId.illuminatedCodex => ImageTreatmentPreset.engravedInk,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppearanceProfile &&
          themeId == other.themeId &&
          brightnessMode == other.brightnessMode &&
          motionLevel == other.motionLevel &&
          informationDensity == other.informationDensity &&
          typographyPreset == other.typographyPreset &&
          imageTreatment == other.imageTreatment &&
          primaryColor == other.primaryColor &&
          accentColor == other.accentColor &&
          dangerColor == other.dangerColor &&
          mapMarkerColor == other.mapMarkerColor &&
          textureStrength == other.textureStrength &&
          decorationStrength == other.decorationStrength &&
          titleScale == other.titleScale &&
          fontWeightOffset == other.fontWeightOffset &&
          name == other.name;

  @override
  int get hashCode => Object.hash(
    themeId,
    brightnessMode,
    motionLevel,
    informationDensity,
    typographyPreset,
    imageTreatment,
    primaryColor,
    accentColor,
    dangerColor,
    mapMarkerColor,
    textureStrength,
    decorationStrength,
    titleScale,
    fontWeightOffset,
    name,
  );
}

class VisualAssetPresentation {
  const VisualAssetPresentation({
    this.cropLeft = 0,
    this.cropTop = 0,
    this.cropWidth = 1,
    this.cropHeight = 1,
    this.focalX = 0.5,
    this.focalY = 0.5,
    this.rotationQuarterTurns = 0,
    this.opacity = 1,
    this.alphaThreshold = 0.08,
    this.edgeFeather = 0.08,
    this.treatment = ImageTreatmentPreset.original,
  });

  final double cropLeft;
  final double cropTop;
  final double cropWidth;
  final double cropHeight;
  final double focalX;
  final double focalY;
  final int rotationQuarterTurns;
  final double opacity;
  final double alphaThreshold;
  final double edgeFeather;
  final ImageTreatmentPreset treatment;

  Rect get normalizedCrop => Rect.fromLTWH(
    cropLeft.clamp(0, 1),
    cropTop.clamp(0, 1),
    cropWidth.clamp(0.01, 1),
    cropHeight.clamp(0.01, 1),
  );

  Map<String, Object?> toJson() => {
    'cropLeft': cropLeft.clamp(0, 1),
    'cropTop': cropTop.clamp(0, 1),
    'cropWidth': cropWidth.clamp(0.01, 1),
    'cropHeight': cropHeight.clamp(0.01, 1),
    'focalX': focalX.clamp(0, 1),
    'focalY': focalY.clamp(0, 1),
    'rotationQuarterTurns': rotationQuarterTurns % 4,
    'opacity': opacity.clamp(0, 1),
    'alphaThreshold': alphaThreshold.clamp(0, 0.95),
    'edgeFeather': edgeFeather.clamp(0, 1),
    'treatment': treatment.name,
  };

  factory VisualAssetPresentation.fromJson(Map<String, Object?> json) {
    double number(String key, double fallback) =>
        json[key] is num ? (json[key] as num).toDouble() : fallback;
    final treatment = ImageTreatmentPreset.values
        .where((value) => value.name == json['treatment'])
        .firstOrNull;
    return VisualAssetPresentation(
      cropLeft: number('cropLeft', 0).clamp(0, 1),
      cropTop: number('cropTop', 0).clamp(0, 1),
      cropWidth: number('cropWidth', 1).clamp(0.01, 1),
      cropHeight: number('cropHeight', 1).clamp(0.01, 1),
      focalX: number('focalX', 0.5).clamp(0, 1),
      focalY: number('focalY', 0.5).clamp(0, 1),
      rotationQuarterTurns:
          ((json['rotationQuarterTurns'] as num?)?.toInt() ?? 0) % 4,
      opacity: number('opacity', 1).clamp(0, 1),
      alphaThreshold: number('alphaThreshold', 0.08).clamp(0, 0.95),
      edgeFeather: number('edgeFeather', 0.08).clamp(0, 1),
      treatment: treatment ?? ImageTreatmentPreset.original,
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
