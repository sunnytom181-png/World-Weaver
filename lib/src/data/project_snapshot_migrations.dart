import 'dart:convert';

class ProjectSnapshotMigration {
  const ProjectSnapshotMigration({
    required this.fromVersion,
    required this.toVersion,
    required this.name,
  });

  final int fromVersion;
  final int toVersion;
  final String name;
}

abstract final class ProjectSnapshotMigrations {
  static const oldestSupportedVersion = 1;
  static const currentVersion = 8;

  static const steps = <ProjectSnapshotMigration>[
    ProjectSnapshotMigration(
      fromVersion: 1,
      toVersion: 2,
      name: 'simulation-runs',
    ),
    ProjectSnapshotMigration(
      fromVersion: 2,
      toVersion: 3,
      name: 'long-term-memory',
    ),
    ProjectSnapshotMigration(
      fromVersion: 3,
      toVersion: 4,
      name: 'resource-attachments',
    ),
    ProjectSnapshotMigration(
      fromVersion: 4,
      toVersion: 5,
      name: 'drafts-social-and-interactions',
    ),
    ProjectSnapshotMigration(
      fromVersion: 5,
      toVersion: 6,
      name: 'living-world-maps',
    ),
    ProjectSnapshotMigration(
      fromVersion: 6,
      toVersion: 7,
      name: 'manuscripts-and-reader-projections',
    ),
    ProjectSnapshotMigration(
      fromVersion: 7,
      toVersion: 8,
      name: 'appearance-profiles-and-visual-assets',
    ),
  ];

  static Map<String, Object?> migrate(Map<String, Object?> source) {
    final copied = _jsonMap(jsonDecode(jsonEncode(source)), '项目快照');
    final sourceVersion = (copied['snapshotVersion'] as num?)?.toInt();
    if (sourceVersion == null ||
        sourceVersion < oldestSupportedVersion ||
        sourceVersion > currentVersion) {
      throw const FormatException('不支持的项目快照版本');
    }
    var version = sourceVersion;
    while (version < currentVersion) {
      if (version == 1) {
        copied.putIfAbsent('simulationRuns', () => <Object?>[]);
        version = 2;
      } else if (version == 2) {
        copied.putIfAbsent('memorySummaries', () => <Object?>[]);
        version = 3;
      } else if (version == 3) {
        copied.putIfAbsent('attachments', () => <Object?>[]);
        version = 4;
      } else if (version == 4) {
        copied.putIfAbsent('workspaceDrafts', () => <Object?>[]);
        copied.putIfAbsent('chatChannels', () => <Object?>[]);
        copied.putIfAbsent('chatMessages', () => <Object?>[]);
        copied.putIfAbsent('interactions', () => <Object?>[]);
        version = 5;
      } else if (version == 5) {
        copied.putIfAbsent('worldMaps', () => <Object?>[]);
        copied.putIfAbsent('mapLayers', () => <Object?>[]);
        copied.putIfAbsent('mapFeatures', () => <Object?>[]);
        version = 6;
      } else if (version == 6) {
        copied.putIfAbsent('manuscripts', () => <Object?>[]);
        copied.putIfAbsent('manuscriptSections', () => <Object?>[]);
        version = 7;
      } else if (version == 7) {
        copied.putIfAbsent('projectPresentation', () => <String, Object?>{});
        copied.putIfAbsent('visualAssetBindings', () => <Object?>[]);
        version = 8;
      } else {
        throw const FormatException('项目快照缺少迁移路径');
      }
      copied['snapshotVersion'] = version;
    }
    return copied;
  }
}

Map<String, Object?> _jsonMap(Object? value, String label) {
  if (value is! Map<Object?, Object?>) {
    throw FormatException('$label 不是 JSON 对象');
  }
  return value.map((key, item) => MapEntry(key.toString(), item));
}
