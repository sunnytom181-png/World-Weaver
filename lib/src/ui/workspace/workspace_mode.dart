import '../../data/app_database.dart';
import '../../domain/models.dart';

enum WorkspaceMode {
  simple,
  advanced;

  static WorkspaceMode fromProject(ProjectRecord? project) {
    if (project == null) return advanced;
    return fromSettings(decodeJsonMap(project.settingsJson));
  }

  static WorkspaceMode fromSettings(Map<String, Object?> settings) {
    return settings['workspaceMode'] == simple.name ? simple : advanced;
  }
}
