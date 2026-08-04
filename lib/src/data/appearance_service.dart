import 'dart:convert';

import '../domain/appearance.dart';
import 'app_database.dart';

class AppearanceService {
  const AppearanceService(this.database);

  static const globalPreferenceKey = 'appearance.global.v1';
  static const customPresetsPreferenceKey = 'appearance.presets.v1';

  final AppDatabase database;

  Stream<AppearanceProfile> watchGlobalProfile() {
    return database.watchAppPreference(globalPreferenceKey).map(_decodeProfile);
  }

  Future<AppearanceProfile> loadGlobalProfile() async =>
      _decodeProfile(await database.loadAppPreference(globalPreferenceKey));

  Future<void> saveGlobalProfile(AppearanceProfile profile) {
    return database.saveAppPreference(
      key: globalPreferenceKey,
      valueJson: jsonEncode(profile.toJson()),
    );
  }

  Stream<ProjectAppearanceSelection> watchProjectSelection(String projectId) {
    return database.watchProjectPresentation(projectId).map((record) {
      if (record == null) {
        return const ProjectAppearanceSelection.followGlobal();
      }
      return ProjectAppearanceSelection(
        followsGlobal: record.followsGlobal,
        profile: _decodeProfile(record.profileJson),
      );
    });
  }

  Future<ProjectAppearanceSelection> loadProjectSelection(
    String projectId,
  ) async {
    final record = await database.loadProjectPresentation(projectId);
    if (record == null) {
      return const ProjectAppearanceSelection.followGlobal();
    }
    return ProjectAppearanceSelection(
      followsGlobal: record.followsGlobal,
      profile: _decodeProfile(record.profileJson),
    );
  }

  Future<void> saveProjectProfile({
    required String projectId,
    required AppearanceProfile profile,
  }) {
    return database.saveProjectPresentation(
      projectId: projectId,
      followsGlobal: false,
      profileJson: jsonEncode(profile.toJson()),
    );
  }

  Future<void> followGlobal(String projectId) {
    return database.saveProjectPresentation(
      projectId: projectId,
      followsGlobal: true,
      profileJson: jsonEncode(AppearanceProfile.defaults.toJson()),
    );
  }

  Stream<List<AppearanceProfile>> watchCustomPresets() {
    return database
        .watchAppPreference(customPresetsPreferenceKey)
        .map(_decodePresets);
  }

  Future<List<AppearanceProfile>> loadCustomPresets() async => _decodePresets(
    await database.loadAppPreference(customPresetsPreferenceKey),
  );

  Future<void> saveCustomPreset(AppearanceProfile profile) async {
    final name = profile.name?.trim() ?? '';
    if (name.isEmpty) throw ArgumentError('自定义主题预设需要名称');
    final presets = await loadCustomPresets();
    final normalized = profile.copyWith(name: name);
    final index = presets.indexWhere((item) => item.name == name);
    if (index < 0) {
      presets.add(normalized);
    } else {
      presets[index] = normalized;
    }
    await database.saveAppPreference(
      key: customPresetsPreferenceKey,
      valueJson: jsonEncode([for (final preset in presets) preset.toJson()]),
    );
  }

  Future<void> deleteCustomPreset(String name) async {
    final presets = await loadCustomPresets()
      ..removeWhere((item) => item.name == name);
    await database.saveAppPreference(
      key: customPresetsPreferenceKey,
      valueJson: jsonEncode([for (final preset in presets) preset.toJson()]),
    );
  }

  static AppearanceProfile _decodeProfile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppearanceProfile.defaults;
    }
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<Object?, Object?>) {
        return AppearanceProfile.fromJson(
          decoded.map((key, item) => MapEntry(key.toString(), item)),
        );
      }
    } on FormatException {
      // Corrupt appearance preferences must not stop the app from opening.
    }
    return AppearanceProfile.defaults;
  }

  static List<AppearanceProfile> _decodePresets(String? value) {
    if (value == null || value.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(value);
      if (decoded is List<Object?>) {
        return decoded
            .whereType<Map<Object?, Object?>>()
            .map(
              (item) => AppearanceProfile.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ),
            )
            .where((profile) => profile.name?.trim().isNotEmpty ?? false)
            .toList();
      }
    } on FormatException {
      // Corrupt optional presets do not affect the selected built-in theme.
    }
    return [];
  }
}

class ProjectAppearanceSelection {
  const ProjectAppearanceSelection({
    required this.followsGlobal,
    required this.profile,
  });

  const ProjectAppearanceSelection.followGlobal()
    : followsGlobal = true,
      profile = AppearanceProfile.defaults;

  final bool followsGlobal;
  final AppearanceProfile profile;
}
