// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProjectRecordsTable extends ProjectRecords
    with TableInfo<$ProjectRecordsTable, ProjectRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _currentBranchIdMeta = const VerificationMeta(
    'currentBranchId',
  );
  @override
  late final GeneratedColumn<String> currentBranchId = GeneratedColumn<String>(
    'current_branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    currentBranchId,
    settingsJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('current_branch_id')) {
      context.handle(
        _currentBranchIdMeta,
        currentBranchId.isAcceptableOrUnknown(
          data['current_branch_id']!,
          _currentBranchIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentBranchIdMeta);
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      currentBranchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_branch_id'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProjectRecordsTable createAlias(String alias) {
    return $ProjectRecordsTable(attachedDatabase, alias);
  }
}

class ProjectRecord extends DataClass implements Insertable<ProjectRecord> {
  final String id;
  final String name;
  final String description;
  final String currentBranchId;
  final String settingsJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ProjectRecord({
    required this.id,
    required this.name,
    required this.description,
    required this.currentBranchId,
    required this.settingsJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['current_branch_id'] = Variable<String>(currentBranchId);
    map['settings_json'] = Variable<String>(settingsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProjectRecordsCompanion toCompanion(bool nullToAbsent) {
    return ProjectRecordsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      currentBranchId: Value(currentBranchId),
      settingsJson: Value(settingsJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProjectRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      currentBranchId: serializer.fromJson<String>(json['currentBranchId']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'currentBranchId': serializer.toJson<String>(currentBranchId),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProjectRecord copyWith({
    String? id,
    String? name,
    String? description,
    String? currentBranchId,
    String? settingsJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ProjectRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    currentBranchId: currentBranchId ?? this.currentBranchId,
    settingsJson: settingsJson ?? this.settingsJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProjectRecord copyWithCompanion(ProjectRecordsCompanion data) {
    return ProjectRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      currentBranchId: data.currentBranchId.present
          ? data.currentBranchId.value
          : this.currentBranchId,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('currentBranchId: $currentBranchId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    currentBranchId,
    settingsJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.currentBranchId == this.currentBranchId &&
          other.settingsJson == this.settingsJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProjectRecordsCompanion extends UpdateCompanion<ProjectRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> currentBranchId;
  final Value<String> settingsJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProjectRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.currentBranchId = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectRecordsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    required String currentBranchId,
    required String settingsJson,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       currentBranchId = Value(currentBranchId),
       settingsJson = Value(settingsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProjectRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? currentBranchId,
    Expression<String>? settingsJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (currentBranchId != null) 'current_branch_id': currentBranchId,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? currentBranchId,
    Value<String>? settingsJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProjectRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      currentBranchId: currentBranchId ?? this.currentBranchId,
      settingsJson: settingsJson ?? this.settingsJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (currentBranchId.present) {
      map['current_branch_id'] = Variable<String>(currentBranchId.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('currentBranchId: $currentBranchId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BranchRecordsTable extends BranchRecords
    with TableInfo<$BranchRecordsTable, BranchRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BranchRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentBranchIdMeta = const VerificationMeta(
    'parentBranchId',
  );
  @override
  late final GeneratedColumn<String> parentBranchId = GeneratedColumn<String>(
    'parent_branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forkEventIdMeta = const VerificationMeta(
    'forkEventId',
  );
  @override
  late final GeneratedColumn<String> forkEventId = GeneratedColumn<String>(
    'fork_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forkSequenceMeta = const VerificationMeta(
    'forkSequence',
  );
  @override
  late final GeneratedColumn<int> forkSequence = GeneratedColumn<int>(
    'fork_sequence',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    name,
    parentBranchId,
    forkEventId,
    forkSequence,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'branch_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<BranchRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parent_branch_id')) {
      context.handle(
        _parentBranchIdMeta,
        parentBranchId.isAcceptableOrUnknown(
          data['parent_branch_id']!,
          _parentBranchIdMeta,
        ),
      );
    }
    if (data.containsKey('fork_event_id')) {
      context.handle(
        _forkEventIdMeta,
        forkEventId.isAcceptableOrUnknown(
          data['fork_event_id']!,
          _forkEventIdMeta,
        ),
      );
    }
    if (data.containsKey('fork_sequence')) {
      context.handle(
        _forkSequenceMeta,
        forkSequence.isAcceptableOrUnknown(
          data['fork_sequence']!,
          _forkSequenceMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BranchRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BranchRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      parentBranchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_branch_id'],
      ),
      forkEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fork_event_id'],
      ),
      forkSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fork_sequence'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BranchRecordsTable createAlias(String alias) {
    return $BranchRecordsTable(attachedDatabase, alias);
  }
}

class BranchRecord extends DataClass implements Insertable<BranchRecord> {
  final String id;
  final String projectId;
  final String name;
  final String? parentBranchId;
  final String? forkEventId;
  final int? forkSequence;
  final DateTime createdAt;
  const BranchRecord({
    required this.id,
    required this.projectId,
    required this.name,
    this.parentBranchId,
    this.forkEventId,
    this.forkSequence,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentBranchId != null) {
      map['parent_branch_id'] = Variable<String>(parentBranchId);
    }
    if (!nullToAbsent || forkEventId != null) {
      map['fork_event_id'] = Variable<String>(forkEventId);
    }
    if (!nullToAbsent || forkSequence != null) {
      map['fork_sequence'] = Variable<int>(forkSequence);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BranchRecordsCompanion toCompanion(bool nullToAbsent) {
    return BranchRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      name: Value(name),
      parentBranchId: parentBranchId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentBranchId),
      forkEventId: forkEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(forkEventId),
      forkSequence: forkSequence == null && nullToAbsent
          ? const Value.absent()
          : Value(forkSequence),
      createdAt: Value(createdAt),
    );
  }

  factory BranchRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BranchRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      parentBranchId: serializer.fromJson<String?>(json['parentBranchId']),
      forkEventId: serializer.fromJson<String?>(json['forkEventId']),
      forkSequence: serializer.fromJson<int?>(json['forkSequence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'parentBranchId': serializer.toJson<String?>(parentBranchId),
      'forkEventId': serializer.toJson<String?>(forkEventId),
      'forkSequence': serializer.toJson<int?>(forkSequence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BranchRecord copyWith({
    String? id,
    String? projectId,
    String? name,
    Value<String?> parentBranchId = const Value.absent(),
    Value<String?> forkEventId = const Value.absent(),
    Value<int?> forkSequence = const Value.absent(),
    DateTime? createdAt,
  }) => BranchRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    parentBranchId: parentBranchId.present
        ? parentBranchId.value
        : this.parentBranchId,
    forkEventId: forkEventId.present ? forkEventId.value : this.forkEventId,
    forkSequence: forkSequence.present ? forkSequence.value : this.forkSequence,
    createdAt: createdAt ?? this.createdAt,
  );
  BranchRecord copyWithCompanion(BranchRecordsCompanion data) {
    return BranchRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      parentBranchId: data.parentBranchId.present
          ? data.parentBranchId.value
          : this.parentBranchId,
      forkEventId: data.forkEventId.present
          ? data.forkEventId.value
          : this.forkEventId,
      forkSequence: data.forkSequence.present
          ? data.forkSequence.value
          : this.forkSequence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BranchRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('parentBranchId: $parentBranchId, ')
          ..write('forkEventId: $forkEventId, ')
          ..write('forkSequence: $forkSequence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    name,
    parentBranchId,
    forkEventId,
    forkSequence,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BranchRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.parentBranchId == this.parentBranchId &&
          other.forkEventId == this.forkEventId &&
          other.forkSequence == this.forkSequence &&
          other.createdAt == this.createdAt);
}

class BranchRecordsCompanion extends UpdateCompanion<BranchRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> name;
  final Value<String?> parentBranchId;
  final Value<String?> forkEventId;
  final Value<int?> forkSequence;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BranchRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.parentBranchId = const Value.absent(),
    this.forkEventId = const Value.absent(),
    this.forkSequence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BranchRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String name,
    this.parentBranchId = const Value.absent(),
    this.forkEventId = const Value.absent(),
    this.forkSequence = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<BranchRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<String>? parentBranchId,
    Expression<String>? forkEventId,
    Expression<int>? forkSequence,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (parentBranchId != null) 'parent_branch_id': parentBranchId,
      if (forkEventId != null) 'fork_event_id': forkEventId,
      if (forkSequence != null) 'fork_sequence': forkSequence,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BranchRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? name,
    Value<String?>? parentBranchId,
    Value<String?>? forkEventId,
    Value<int?>? forkSequence,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BranchRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      parentBranchId: parentBranchId ?? this.parentBranchId,
      forkEventId: forkEventId ?? this.forkEventId,
      forkSequence: forkSequence ?? this.forkSequence,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentBranchId.present) {
      map['parent_branch_id'] = Variable<String>(parentBranchId.value);
    }
    if (forkEventId.present) {
      map['fork_event_id'] = Variable<String>(forkEventId.value);
    }
    if (forkSequence.present) {
      map['fork_sequence'] = Variable<int>(forkSequence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BranchRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('parentBranchId: $parentBranchId, ')
          ..write('forkEventId: $forkEventId, ')
          ..write('forkSequence: $forkSequence, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CanonDocumentRecordsTable extends CanonDocumentRecords
    with TableInfo<$CanonDocumentRecordsTable, CanonDocumentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CanonDocumentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _disclosureJsonMeta = const VerificationMeta(
    'disclosureJson',
  );
  @override
  late final GeneratedColumn<String> disclosureJson = GeneratedColumn<String>(
    'disclosure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{"tier":"public","audienceIds":[]}'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    title,
    body,
    status,
    disclosureJson,
    sortOrder,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'canon_document_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CanonDocumentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('disclosure_json')) {
      context.handle(
        _disclosureJsonMeta,
        disclosureJson.isAcceptableOrUnknown(
          data['disclosure_json']!,
          _disclosureJsonMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CanonDocumentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CanonDocumentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      disclosureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disclosure_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CanonDocumentRecordsTable createAlias(String alias) {
    return $CanonDocumentRecordsTable(attachedDatabase, alias);
  }
}

class CanonDocumentRecord extends DataClass
    implements Insertable<CanonDocumentRecord> {
  final String id;
  final String projectId;
  final String title;
  final String body;
  final String status;
  final String disclosureJson;
  final int sortOrder;
  final DateTime updatedAt;
  const CanonDocumentRecord({
    required this.id,
    required this.projectId,
    required this.title,
    required this.body,
    required this.status,
    required this.disclosureJson,
    required this.sortOrder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['status'] = Variable<String>(status);
    map['disclosure_json'] = Variable<String>(disclosureJson);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CanonDocumentRecordsCompanion toCompanion(bool nullToAbsent) {
    return CanonDocumentRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      title: Value(title),
      body: Value(body),
      status: Value(status),
      disclosureJson: Value(disclosureJson),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
    );
  }

  factory CanonDocumentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CanonDocumentRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      status: serializer.fromJson<String>(json['status']),
      disclosureJson: serializer.fromJson<String>(json['disclosureJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'status': serializer.toJson<String>(status),
      'disclosureJson': serializer.toJson<String>(disclosureJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CanonDocumentRecord copyWith({
    String? id,
    String? projectId,
    String? title,
    String? body,
    String? status,
    String? disclosureJson,
    int? sortOrder,
    DateTime? updatedAt,
  }) => CanonDocumentRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    title: title ?? this.title,
    body: body ?? this.body,
    status: status ?? this.status,
    disclosureJson: disclosureJson ?? this.disclosureJson,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CanonDocumentRecord copyWithCompanion(CanonDocumentRecordsCompanion data) {
    return CanonDocumentRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      status: data.status.present ? data.status.value : this.status,
      disclosureJson: data.disclosureJson.present
          ? data.disclosureJson.value
          : this.disclosureJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CanonDocumentRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    title,
    body,
    status,
    disclosureJson,
    sortOrder,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CanonDocumentRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.title == this.title &&
          other.body == this.body &&
          other.status == this.status &&
          other.disclosureJson == this.disclosureJson &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt);
}

class CanonDocumentRecordsCompanion
    extends UpdateCompanion<CanonDocumentRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> status;
  final Value<String> disclosureJson;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CanonDocumentRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.status = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CanonDocumentRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String title,
    this.body = const Value.absent(),
    required String status,
    this.disclosureJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       title = Value(title),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<CanonDocumentRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? status,
    Expression<String>? disclosureJson,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (status != null) 'status': status,
      if (disclosureJson != null) 'disclosure_json': disclosureJson,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CanonDocumentRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? title,
    Value<String>? body,
    Value<String>? status,
    Value<String>? disclosureJson,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CanonDocumentRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      body: body ?? this.body,
      status: status ?? this.status,
      disclosureJson: disclosureJson ?? this.disclosureJson,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (disclosureJson.present) {
      map['disclosure_json'] = Variable<String>(disclosureJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CanonDocumentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntityTypeRecordsTable extends EntityTypeRecords
    with TableInfo<$EntityTypeRecordsTable, EntityTypeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityTypeRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('category'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fieldsJsonMeta = const VerificationMeta(
    'fieldsJson',
  );
  @override
  late final GeneratedColumn<String> fieldsJson = GeneratedColumn<String>(
    'fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    name,
    icon,
    description,
    fieldsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_type_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityTypeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('fields_json')) {
      context.handle(
        _fieldsJsonMeta,
        fieldsJson.isAcceptableOrUnknown(data['fields_json']!, _fieldsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntityTypeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityTypeRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      fieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields_json'],
      )!,
    );
  }

  @override
  $EntityTypeRecordsTable createAlias(String alias) {
    return $EntityTypeRecordsTable(attachedDatabase, alias);
  }
}

class EntityTypeRecord extends DataClass
    implements Insertable<EntityTypeRecord> {
  final String id;
  final String projectId;
  final String name;
  final String icon;
  final String description;
  final String fieldsJson;
  const EntityTypeRecord({
    required this.id,
    required this.projectId,
    required this.name,
    required this.icon,
    required this.description,
    required this.fieldsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['description'] = Variable<String>(description);
    map['fields_json'] = Variable<String>(fieldsJson);
    return map;
  }

  EntityTypeRecordsCompanion toCompanion(bool nullToAbsent) {
    return EntityTypeRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      name: Value(name),
      icon: Value(icon),
      description: Value(description),
      fieldsJson: Value(fieldsJson),
    );
  }

  factory EntityTypeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityTypeRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      description: serializer.fromJson<String>(json['description']),
      fieldsJson: serializer.fromJson<String>(json['fieldsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'description': serializer.toJson<String>(description),
      'fieldsJson': serializer.toJson<String>(fieldsJson),
    };
  }

  EntityTypeRecord copyWith({
    String? id,
    String? projectId,
    String? name,
    String? icon,
    String? description,
    String? fieldsJson,
  }) => EntityTypeRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    description: description ?? this.description,
    fieldsJson: fieldsJson ?? this.fieldsJson,
  );
  EntityTypeRecord copyWithCompanion(EntityTypeRecordsCompanion data) {
    return EntityTypeRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      description: data.description.present
          ? data.description.value
          : this.description,
      fieldsJson: data.fieldsJson.present
          ? data.fieldsJson.value
          : this.fieldsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityTypeRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('description: $description, ')
          ..write('fieldsJson: $fieldsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, projectId, name, icon, description, fieldsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityTypeRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.description == this.description &&
          other.fieldsJson == this.fieldsJson);
}

class EntityTypeRecordsCompanion extends UpdateCompanion<EntityTypeRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> description;
  final Value<String> fieldsJson;
  final Value<int> rowid;
  const EntityTypeRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.description = const Value.absent(),
    this.fieldsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityTypeRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String name,
    this.icon = const Value.absent(),
    this.description = const Value.absent(),
    required String fieldsJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       name = Value(name),
       fieldsJson = Value(fieldsJson);
  static Insertable<EntityTypeRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? description,
    Expression<String>? fieldsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (description != null) 'description': description,
      if (fieldsJson != null) 'fields_json': fieldsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityTypeRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? description,
    Value<String>? fieldsJson,
    Value<int>? rowid,
  }) {
    return EntityTypeRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      fieldsJson: fieldsJson ?? this.fieldsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (fieldsJson.present) {
      map['fields_json'] = Variable<String>(fieldsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityTypeRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('description: $description, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorldEntityRecordsTable extends WorldEntityRecords
    with TableInfo<$WorldEntityRecordsTable, WorldEntityRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldEntityRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<String> typeId = GeneratedColumn<String>(
    'type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _valuesJsonMeta = const VerificationMeta(
    'valuesJson',
  );
  @override
  late final GeneratedColumn<String> valuesJson = GeneratedColumn<String>(
    'values_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seatJsonMeta = const VerificationMeta(
    'seatJson',
  );
  @override
  late final GeneratedColumn<String> seatJson = GeneratedColumn<String>(
    'seat_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playPolicyJsonMeta = const VerificationMeta(
    'playPolicyJson',
  );
  @override
  late final GeneratedColumn<String> playPolicyJson = GeneratedColumn<String>(
    'play_policy_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _disclosureJsonMeta = const VerificationMeta(
    'disclosureJson',
  );
  @override
  late final GeneratedColumn<String> disclosureJson = GeneratedColumn<String>(
    'disclosure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    typeId,
    name,
    summary,
    valuesJson,
    tagsJson,
    seatJson,
    playPolicyJson,
    disclosureJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_entity_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldEntityRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_typeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('values_json')) {
      context.handle(
        _valuesJsonMeta,
        valuesJson.isAcceptableOrUnknown(data['values_json']!, _valuesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valuesJsonMeta);
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tagsJsonMeta);
    }
    if (data.containsKey('seat_json')) {
      context.handle(
        _seatJsonMeta,
        seatJson.isAcceptableOrUnknown(data['seat_json']!, _seatJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_seatJsonMeta);
    }
    if (data.containsKey('play_policy_json')) {
      context.handle(
        _playPolicyJsonMeta,
        playPolicyJson.isAcceptableOrUnknown(
          data['play_policy_json']!,
          _playPolicyJsonMeta,
        ),
      );
    }
    if (data.containsKey('disclosure_json')) {
      context.handle(
        _disclosureJsonMeta,
        disclosureJson.isAcceptableOrUnknown(
          data['disclosure_json']!,
          _disclosureJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorldEntityRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldEntityRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      valuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}values_json'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      seatJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seat_json'],
      )!,
      playPolicyJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}play_policy_json'],
      )!,
      disclosureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disclosure_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorldEntityRecordsTable createAlias(String alias) {
    return $WorldEntityRecordsTable(attachedDatabase, alias);
  }
}

class WorldEntityRecord extends DataClass
    implements Insertable<WorldEntityRecord> {
  final String id;
  final String projectId;
  final String typeId;
  final String name;
  final String summary;
  final String valuesJson;
  final String tagsJson;
  final String seatJson;
  final String playPolicyJson;
  final String disclosureJson;
  final DateTime updatedAt;
  const WorldEntityRecord({
    required this.id,
    required this.projectId,
    required this.typeId,
    required this.name,
    required this.summary,
    required this.valuesJson,
    required this.tagsJson,
    required this.seatJson,
    required this.playPolicyJson,
    required this.disclosureJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['type_id'] = Variable<String>(typeId);
    map['name'] = Variable<String>(name);
    map['summary'] = Variable<String>(summary);
    map['values_json'] = Variable<String>(valuesJson);
    map['tags_json'] = Variable<String>(tagsJson);
    map['seat_json'] = Variable<String>(seatJson);
    map['play_policy_json'] = Variable<String>(playPolicyJson);
    map['disclosure_json'] = Variable<String>(disclosureJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorldEntityRecordsCompanion toCompanion(bool nullToAbsent) {
    return WorldEntityRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      typeId: Value(typeId),
      name: Value(name),
      summary: Value(summary),
      valuesJson: Value(valuesJson),
      tagsJson: Value(tagsJson),
      seatJson: Value(seatJson),
      playPolicyJson: Value(playPolicyJson),
      disclosureJson: Value(disclosureJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorldEntityRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldEntityRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      typeId: serializer.fromJson<String>(json['typeId']),
      name: serializer.fromJson<String>(json['name']),
      summary: serializer.fromJson<String>(json['summary']),
      valuesJson: serializer.fromJson<String>(json['valuesJson']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      seatJson: serializer.fromJson<String>(json['seatJson']),
      playPolicyJson: serializer.fromJson<String>(json['playPolicyJson']),
      disclosureJson: serializer.fromJson<String>(json['disclosureJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'typeId': serializer.toJson<String>(typeId),
      'name': serializer.toJson<String>(name),
      'summary': serializer.toJson<String>(summary),
      'valuesJson': serializer.toJson<String>(valuesJson),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'seatJson': serializer.toJson<String>(seatJson),
      'playPolicyJson': serializer.toJson<String>(playPolicyJson),
      'disclosureJson': serializer.toJson<String>(disclosureJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorldEntityRecord copyWith({
    String? id,
    String? projectId,
    String? typeId,
    String? name,
    String? summary,
    String? valuesJson,
    String? tagsJson,
    String? seatJson,
    String? playPolicyJson,
    String? disclosureJson,
    DateTime? updatedAt,
  }) => WorldEntityRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    typeId: typeId ?? this.typeId,
    name: name ?? this.name,
    summary: summary ?? this.summary,
    valuesJson: valuesJson ?? this.valuesJson,
    tagsJson: tagsJson ?? this.tagsJson,
    seatJson: seatJson ?? this.seatJson,
    playPolicyJson: playPolicyJson ?? this.playPolicyJson,
    disclosureJson: disclosureJson ?? this.disclosureJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WorldEntityRecord copyWithCompanion(WorldEntityRecordsCompanion data) {
    return WorldEntityRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      name: data.name.present ? data.name.value : this.name,
      summary: data.summary.present ? data.summary.value : this.summary,
      valuesJson: data.valuesJson.present
          ? data.valuesJson.value
          : this.valuesJson,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      seatJson: data.seatJson.present ? data.seatJson.value : this.seatJson,
      playPolicyJson: data.playPolicyJson.present
          ? data.playPolicyJson.value
          : this.playPolicyJson,
      disclosureJson: data.disclosureJson.present
          ? data.disclosureJson.value
          : this.disclosureJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldEntityRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('typeId: $typeId, ')
          ..write('name: $name, ')
          ..write('summary: $summary, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('seatJson: $seatJson, ')
          ..write('playPolicyJson: $playPolicyJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    typeId,
    name,
    summary,
    valuesJson,
    tagsJson,
    seatJson,
    playPolicyJson,
    disclosureJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldEntityRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.typeId == this.typeId &&
          other.name == this.name &&
          other.summary == this.summary &&
          other.valuesJson == this.valuesJson &&
          other.tagsJson == this.tagsJson &&
          other.seatJson == this.seatJson &&
          other.playPolicyJson == this.playPolicyJson &&
          other.disclosureJson == this.disclosureJson &&
          other.updatedAt == this.updatedAt);
}

class WorldEntityRecordsCompanion extends UpdateCompanion<WorldEntityRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> typeId;
  final Value<String> name;
  final Value<String> summary;
  final Value<String> valuesJson;
  final Value<String> tagsJson;
  final Value<String> seatJson;
  final Value<String> playPolicyJson;
  final Value<String> disclosureJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorldEntityRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.name = const Value.absent(),
    this.summary = const Value.absent(),
    this.valuesJson = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.seatJson = const Value.absent(),
    this.playPolicyJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorldEntityRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String typeId,
    required String name,
    this.summary = const Value.absent(),
    required String valuesJson,
    required String tagsJson,
    required String seatJson,
    this.playPolicyJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       typeId = Value(typeId),
       name = Value(name),
       valuesJson = Value(valuesJson),
       tagsJson = Value(tagsJson),
       seatJson = Value(seatJson),
       updatedAt = Value(updatedAt);
  static Insertable<WorldEntityRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? typeId,
    Expression<String>? name,
    Expression<String>? summary,
    Expression<String>? valuesJson,
    Expression<String>? tagsJson,
    Expression<String>? seatJson,
    Expression<String>? playPolicyJson,
    Expression<String>? disclosureJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (typeId != null) 'type_id': typeId,
      if (name != null) 'name': name,
      if (summary != null) 'summary': summary,
      if (valuesJson != null) 'values_json': valuesJson,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (seatJson != null) 'seat_json': seatJson,
      if (playPolicyJson != null) 'play_policy_json': playPolicyJson,
      if (disclosureJson != null) 'disclosure_json': disclosureJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorldEntityRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? typeId,
    Value<String>? name,
    Value<String>? summary,
    Value<String>? valuesJson,
    Value<String>? tagsJson,
    Value<String>? seatJson,
    Value<String>? playPolicyJson,
    Value<String>? disclosureJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WorldEntityRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      typeId: typeId ?? this.typeId,
      name: name ?? this.name,
      summary: summary ?? this.summary,
      valuesJson: valuesJson ?? this.valuesJson,
      tagsJson: tagsJson ?? this.tagsJson,
      seatJson: seatJson ?? this.seatJson,
      playPolicyJson: playPolicyJson ?? this.playPolicyJson,
      disclosureJson: disclosureJson ?? this.disclosureJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<String>(typeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (valuesJson.present) {
      map['values_json'] = Variable<String>(valuesJson.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (seatJson.present) {
      map['seat_json'] = Variable<String>(seatJson.value);
    }
    if (playPolicyJson.present) {
      map['play_policy_json'] = Variable<String>(playPolicyJson.value);
    }
    if (disclosureJson.present) {
      map['disclosure_json'] = Variable<String>(disclosureJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldEntityRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('typeId: $typeId, ')
          ..write('name: $name, ')
          ..write('summary: $summary, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('seatJson: $seatJson, ')
          ..write('playPolicyJson: $playPolicyJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationRecordsTable extends RelationRecords
    with TableInfo<$RelationRecordsTable, RelationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valuesJsonMeta = const VerificationMeta(
    'valuesJson',
  );
  @override
  late final GeneratedColumn<String> valuesJson = GeneratedColumn<String>(
    'values_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    sourceId,
    targetId,
    type,
    valuesJson,
    visibility,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relation_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('values_json')) {
      context.handle(
        _valuesJsonMeta,
        valuesJson.isAcceptableOrUnknown(data['values_json']!, _valuesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valuesJsonMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RelationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      valuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}values_json'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
    );
  }

  @override
  $RelationRecordsTable createAlias(String alias) {
    return $RelationRecordsTable(attachedDatabase, alias);
  }
}

class RelationRecord extends DataClass implements Insertable<RelationRecord> {
  final String id;
  final String projectId;
  final String sourceId;
  final String targetId;
  final String type;
  final String valuesJson;
  final String visibility;
  const RelationRecord({
    required this.id,
    required this.projectId,
    required this.sourceId,
    required this.targetId,
    required this.type,
    required this.valuesJson,
    required this.visibility,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['source_id'] = Variable<String>(sourceId);
    map['target_id'] = Variable<String>(targetId);
    map['type'] = Variable<String>(type);
    map['values_json'] = Variable<String>(valuesJson);
    map['visibility'] = Variable<String>(visibility);
    return map;
  }

  RelationRecordsCompanion toCompanion(bool nullToAbsent) {
    return RelationRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      sourceId: Value(sourceId),
      targetId: Value(targetId),
      type: Value(type),
      valuesJson: Value(valuesJson),
      visibility: Value(visibility),
    );
  }

  factory RelationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      targetId: serializer.fromJson<String>(json['targetId']),
      type: serializer.fromJson<String>(json['type']),
      valuesJson: serializer.fromJson<String>(json['valuesJson']),
      visibility: serializer.fromJson<String>(json['visibility']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'sourceId': serializer.toJson<String>(sourceId),
      'targetId': serializer.toJson<String>(targetId),
      'type': serializer.toJson<String>(type),
      'valuesJson': serializer.toJson<String>(valuesJson),
      'visibility': serializer.toJson<String>(visibility),
    };
  }

  RelationRecord copyWith({
    String? id,
    String? projectId,
    String? sourceId,
    String? targetId,
    String? type,
    String? valuesJson,
    String? visibility,
  }) => RelationRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    sourceId: sourceId ?? this.sourceId,
    targetId: targetId ?? this.targetId,
    type: type ?? this.type,
    valuesJson: valuesJson ?? this.valuesJson,
    visibility: visibility ?? this.visibility,
  );
  RelationRecord copyWithCompanion(RelationRecordsCompanion data) {
    return RelationRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      type: data.type.present ? data.type.value : this.type,
      valuesJson: data.valuesJson.present
          ? data.valuesJson.value
          : this.valuesJson,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetId: $targetId, ')
          ..write('type: $type, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    sourceId,
    targetId,
    type,
    valuesJson,
    visibility,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.sourceId == this.sourceId &&
          other.targetId == this.targetId &&
          other.type == this.type &&
          other.valuesJson == this.valuesJson &&
          other.visibility == this.visibility);
}

class RelationRecordsCompanion extends UpdateCompanion<RelationRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> sourceId;
  final Value<String> targetId;
  final Value<String> type;
  final Value<String> valuesJson;
  final Value<String> visibility;
  final Value<int> rowid;
  const RelationRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.targetId = const Value.absent(),
    this.type = const Value.absent(),
    this.valuesJson = const Value.absent(),
    this.visibility = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RelationRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String sourceId,
    required String targetId,
    required String type,
    required String valuesJson,
    required String visibility,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       sourceId = Value(sourceId),
       targetId = Value(targetId),
       type = Value(type),
       valuesJson = Value(valuesJson),
       visibility = Value(visibility);
  static Insertable<RelationRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? sourceId,
    Expression<String>? targetId,
    Expression<String>? type,
    Expression<String>? valuesJson,
    Expression<String>? visibility,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (sourceId != null) 'source_id': sourceId,
      if (targetId != null) 'target_id': targetId,
      if (type != null) 'type': type,
      if (valuesJson != null) 'values_json': valuesJson,
      if (visibility != null) 'visibility': visibility,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RelationRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? sourceId,
    Value<String>? targetId,
    Value<String>? type,
    Value<String>? valuesJson,
    Value<String>? visibility,
    Value<int>? rowid,
  }) {
    return RelationRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      sourceId: sourceId ?? this.sourceId,
      targetId: targetId ?? this.targetId,
      type: type ?? this.type,
      valuesJson: valuesJson ?? this.valuesJson,
      visibility: visibility ?? this.visibility,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (valuesJson.present) {
      map['values_json'] = Variable<String>(valuesJson.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetId: $targetId, ')
          ..write('type: $type, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('visibility: $visibility, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RuleRecordsTable extends RuleRecords
    with TableInfo<$RuleRecordsTable, RuleRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionJsonMeta = const VerificationMeta(
    'definitionJson',
  );
  @override
  late final GeneratedColumn<String> definitionJson = GeneratedColumn<String>(
    'definition_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    name,
    definitionJson,
    enabled,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('definition_json')) {
      context.handle(
        _definitionJsonMeta,
        definitionJson.isAcceptableOrUnknown(
          data['definition_json']!,
          _definitionJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionJsonMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RuleRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      definitionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_json'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RuleRecordsTable createAlias(String alias) {
    return $RuleRecordsTable(attachedDatabase, alias);
  }
}

class RuleRecord extends DataClass implements Insertable<RuleRecord> {
  final String id;
  final String projectId;
  final String name;
  final String definitionJson;
  final bool enabled;
  final DateTime updatedAt;
  const RuleRecord({
    required this.id,
    required this.projectId,
    required this.name,
    required this.definitionJson,
    required this.enabled,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    map['definition_json'] = Variable<String>(definitionJson);
    map['enabled'] = Variable<bool>(enabled);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RuleRecordsCompanion toCompanion(bool nullToAbsent) {
    return RuleRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      name: Value(name),
      definitionJson: Value(definitionJson),
      enabled: Value(enabled),
      updatedAt: Value(updatedAt),
    );
  }

  factory RuleRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      definitionJson: serializer.fromJson<String>(json['definitionJson']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'definitionJson': serializer.toJson<String>(definitionJson),
      'enabled': serializer.toJson<bool>(enabled),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RuleRecord copyWith({
    String? id,
    String? projectId,
    String? name,
    String? definitionJson,
    bool? enabled,
    DateTime? updatedAt,
  }) => RuleRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    definitionJson: definitionJson ?? this.definitionJson,
    enabled: enabled ?? this.enabled,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RuleRecord copyWithCompanion(RuleRecordsCompanion data) {
    return RuleRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      definitionJson: data.definitionJson.present
          ? data.definitionJson.value
          : this.definitionJson,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, projectId, name, definitionJson, enabled, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.definitionJson == this.definitionJson &&
          other.enabled == this.enabled &&
          other.updatedAt == this.updatedAt);
}

class RuleRecordsCompanion extends UpdateCompanion<RuleRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> name;
  final Value<String> definitionJson;
  final Value<bool> enabled;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RuleRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.definitionJson = const Value.absent(),
    this.enabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RuleRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String name,
    required String definitionJson,
    this.enabled = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       name = Value(name),
       definitionJson = Value(definitionJson),
       updatedAt = Value(updatedAt);
  static Insertable<RuleRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<String>? definitionJson,
    Expression<bool>? enabled,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (definitionJson != null) 'definition_json': definitionJson,
      if (enabled != null) 'enabled': enabled,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RuleRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? name,
    Value<String>? definitionJson,
    Value<bool>? enabled,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RuleRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      definitionJson: definitionJson ?? this.definitionJson,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (definitionJson.present) {
      map['definition_json'] = Variable<String>(definitionJson.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SimulationRunRecordsTable extends SimulationRunRecords
    with TableInfo<$SimulationRunRecordsTable, SimulationRunRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SimulationRunRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<String> scale = GeneratedColumn<String>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _participantIdsJsonMeta =
      const VerificationMeta('participantIdsJson');
  @override
  late final GeneratedColumn<String> participantIdsJson =
      GeneratedColumn<String>(
        'participant_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedEventIdMeta = const VerificationMeta(
    'linkedEventId',
  );
  @override
  late final GeneratedColumn<String> linkedEventId = GeneratedColumn<String>(
    'linked_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeUnitMeta = const VerificationMeta(
    'timeUnit',
  );
  @override
  late final GeneratedColumn<String> timeUnit = GeneratedColumn<String>(
    'time_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorTimeStepMeta = const VerificationMeta(
    'anchorTimeStep',
  );
  @override
  late final GeneratedColumn<int> anchorTimeStep = GeneratedColumn<int>(
    'anchor_time_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stepLimitMeta = const VerificationMeta(
    'stepLimit',
  );
  @override
  late final GeneratedColumn<int> stepLimit = GeneratedColumn<int>(
    'step_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentStepMeta = const VerificationMeta(
    'currentStep',
  );
  @override
  late final GeneratedColumn<int> currentStep = GeneratedColumn<int>(
    'current_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    scale,
    title,
    status,
    participantIdsJson,
    locationId,
    linkedEventId,
    timeUnit,
    anchorTimeStep,
    stepLimit,
    currentStep,
    createdAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'simulation_run_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SimulationRunRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    } else if (isInserting) {
      context.missing(_scaleMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('participant_ids_json')) {
      context.handle(
        _participantIdsJsonMeta,
        participantIdsJson.isAcceptableOrUnknown(
          data['participant_ids_json']!,
          _participantIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_participantIdsJsonMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('linked_event_id')) {
      context.handle(
        _linkedEventIdMeta,
        linkedEventId.isAcceptableOrUnknown(
          data['linked_event_id']!,
          _linkedEventIdMeta,
        ),
      );
    }
    if (data.containsKey('time_unit')) {
      context.handle(
        _timeUnitMeta,
        timeUnit.isAcceptableOrUnknown(data['time_unit']!, _timeUnitMeta),
      );
    }
    if (data.containsKey('anchor_time_step')) {
      context.handle(
        _anchorTimeStepMeta,
        anchorTimeStep.isAcceptableOrUnknown(
          data['anchor_time_step']!,
          _anchorTimeStepMeta,
        ),
      );
    }
    if (data.containsKey('step_limit')) {
      context.handle(
        _stepLimitMeta,
        stepLimit.isAcceptableOrUnknown(data['step_limit']!, _stepLimitMeta),
      );
    } else if (isInserting) {
      context.missing(_stepLimitMeta);
    }
    if (data.containsKey('current_step')) {
      context.handle(
        _currentStepMeta,
        currentStep.isAcceptableOrUnknown(
          data['current_step']!,
          _currentStepMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SimulationRunRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SimulationRunRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scale'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      participantIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}participant_ids_json'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      ),
      linkedEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_event_id'],
      ),
      timeUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_unit'],
      ),
      anchorTimeStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anchor_time_step'],
      )!,
      stepLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_limit'],
      )!,
      currentStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_step'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $SimulationRunRecordsTable createAlias(String alias) {
    return $SimulationRunRecordsTable(attachedDatabase, alias);
  }
}

class SimulationRunRecord extends DataClass
    implements Insertable<SimulationRunRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String scale;
  final String title;
  final String status;
  final String participantIdsJson;
  final String? locationId;
  final String? linkedEventId;
  final String? timeUnit;
  final int anchorTimeStep;
  final int stepLimit;
  final int currentStep;
  final DateTime createdAt;
  final DateTime? completedAt;
  const SimulationRunRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.scale,
    required this.title,
    required this.status,
    required this.participantIdsJson,
    this.locationId,
    this.linkedEventId,
    this.timeUnit,
    required this.anchorTimeStep,
    required this.stepLimit,
    required this.currentStep,
    required this.createdAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    map['scale'] = Variable<String>(scale);
    map['title'] = Variable<String>(title);
    map['status'] = Variable<String>(status);
    map['participant_ids_json'] = Variable<String>(participantIdsJson);
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<String>(locationId);
    }
    if (!nullToAbsent || linkedEventId != null) {
      map['linked_event_id'] = Variable<String>(linkedEventId);
    }
    if (!nullToAbsent || timeUnit != null) {
      map['time_unit'] = Variable<String>(timeUnit);
    }
    map['anchor_time_step'] = Variable<int>(anchorTimeStep);
    map['step_limit'] = Variable<int>(stepLimit);
    map['current_step'] = Variable<int>(currentStep);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  SimulationRunRecordsCompanion toCompanion(bool nullToAbsent) {
    return SimulationRunRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      scale: Value(scale),
      title: Value(title),
      status: Value(status),
      participantIdsJson: Value(participantIdsJson),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      linkedEventId: linkedEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedEventId),
      timeUnit: timeUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(timeUnit),
      anchorTimeStep: Value(anchorTimeStep),
      stepLimit: Value(stepLimit),
      currentStep: Value(currentStep),
      createdAt: Value(createdAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory SimulationRunRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SimulationRunRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      scale: serializer.fromJson<String>(json['scale']),
      title: serializer.fromJson<String>(json['title']),
      status: serializer.fromJson<String>(json['status']),
      participantIdsJson: serializer.fromJson<String>(
        json['participantIdsJson'],
      ),
      locationId: serializer.fromJson<String?>(json['locationId']),
      linkedEventId: serializer.fromJson<String?>(json['linkedEventId']),
      timeUnit: serializer.fromJson<String?>(json['timeUnit']),
      anchorTimeStep: serializer.fromJson<int>(json['anchorTimeStep']),
      stepLimit: serializer.fromJson<int>(json['stepLimit']),
      currentStep: serializer.fromJson<int>(json['currentStep']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'scale': serializer.toJson<String>(scale),
      'title': serializer.toJson<String>(title),
      'status': serializer.toJson<String>(status),
      'participantIdsJson': serializer.toJson<String>(participantIdsJson),
      'locationId': serializer.toJson<String?>(locationId),
      'linkedEventId': serializer.toJson<String?>(linkedEventId),
      'timeUnit': serializer.toJson<String?>(timeUnit),
      'anchorTimeStep': serializer.toJson<int>(anchorTimeStep),
      'stepLimit': serializer.toJson<int>(stepLimit),
      'currentStep': serializer.toJson<int>(currentStep),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  SimulationRunRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    String? scale,
    String? title,
    String? status,
    String? participantIdsJson,
    Value<String?> locationId = const Value.absent(),
    Value<String?> linkedEventId = const Value.absent(),
    Value<String?> timeUnit = const Value.absent(),
    int? anchorTimeStep,
    int? stepLimit,
    int? currentStep,
    DateTime? createdAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => SimulationRunRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    scale: scale ?? this.scale,
    title: title ?? this.title,
    status: status ?? this.status,
    participantIdsJson: participantIdsJson ?? this.participantIdsJson,
    locationId: locationId.present ? locationId.value : this.locationId,
    linkedEventId: linkedEventId.present
        ? linkedEventId.value
        : this.linkedEventId,
    timeUnit: timeUnit.present ? timeUnit.value : this.timeUnit,
    anchorTimeStep: anchorTimeStep ?? this.anchorTimeStep,
    stepLimit: stepLimit ?? this.stepLimit,
    currentStep: currentStep ?? this.currentStep,
    createdAt: createdAt ?? this.createdAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  SimulationRunRecord copyWithCompanion(SimulationRunRecordsCompanion data) {
    return SimulationRunRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      scale: data.scale.present ? data.scale.value : this.scale,
      title: data.title.present ? data.title.value : this.title,
      status: data.status.present ? data.status.value : this.status,
      participantIdsJson: data.participantIdsJson.present
          ? data.participantIdsJson.value
          : this.participantIdsJson,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      linkedEventId: data.linkedEventId.present
          ? data.linkedEventId.value
          : this.linkedEventId,
      timeUnit: data.timeUnit.present ? data.timeUnit.value : this.timeUnit,
      anchorTimeStep: data.anchorTimeStep.present
          ? data.anchorTimeStep.value
          : this.anchorTimeStep,
      stepLimit: data.stepLimit.present ? data.stepLimit.value : this.stepLimit,
      currentStep: data.currentStep.present
          ? data.currentStep.value
          : this.currentStep,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SimulationRunRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('scale: $scale, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('participantIdsJson: $participantIdsJson, ')
          ..write('locationId: $locationId, ')
          ..write('linkedEventId: $linkedEventId, ')
          ..write('timeUnit: $timeUnit, ')
          ..write('anchorTimeStep: $anchorTimeStep, ')
          ..write('stepLimit: $stepLimit, ')
          ..write('currentStep: $currentStep, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    scale,
    title,
    status,
    participantIdsJson,
    locationId,
    linkedEventId,
    timeUnit,
    anchorTimeStep,
    stepLimit,
    currentStep,
    createdAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SimulationRunRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.scale == this.scale &&
          other.title == this.title &&
          other.status == this.status &&
          other.participantIdsJson == this.participantIdsJson &&
          other.locationId == this.locationId &&
          other.linkedEventId == this.linkedEventId &&
          other.timeUnit == this.timeUnit &&
          other.anchorTimeStep == this.anchorTimeStep &&
          other.stepLimit == this.stepLimit &&
          other.currentStep == this.currentStep &&
          other.createdAt == this.createdAt &&
          other.completedAt == this.completedAt);
}

class SimulationRunRecordsCompanion
    extends UpdateCompanion<SimulationRunRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String> scale;
  final Value<String> title;
  final Value<String> status;
  final Value<String> participantIdsJson;
  final Value<String?> locationId;
  final Value<String?> linkedEventId;
  final Value<String?> timeUnit;
  final Value<int> anchorTimeStep;
  final Value<int> stepLimit;
  final Value<int> currentStep;
  final Value<DateTime> createdAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const SimulationRunRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.scale = const Value.absent(),
    this.title = const Value.absent(),
    this.status = const Value.absent(),
    this.participantIdsJson = const Value.absent(),
    this.locationId = const Value.absent(),
    this.linkedEventId = const Value.absent(),
    this.timeUnit = const Value.absent(),
    this.anchorTimeStep = const Value.absent(),
    this.stepLimit = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SimulationRunRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    required String scale,
    required String title,
    required String status,
    required String participantIdsJson,
    this.locationId = const Value.absent(),
    this.linkedEventId = const Value.absent(),
    this.timeUnit = const Value.absent(),
    this.anchorTimeStep = const Value.absent(),
    required int stepLimit,
    this.currentStep = const Value.absent(),
    required DateTime createdAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       scale = Value(scale),
       title = Value(title),
       status = Value(status),
       participantIdsJson = Value(participantIdsJson),
       stepLimit = Value(stepLimit),
       createdAt = Value(createdAt);
  static Insertable<SimulationRunRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? scale,
    Expression<String>? title,
    Expression<String>? status,
    Expression<String>? participantIdsJson,
    Expression<String>? locationId,
    Expression<String>? linkedEventId,
    Expression<String>? timeUnit,
    Expression<int>? anchorTimeStep,
    Expression<int>? stepLimit,
    Expression<int>? currentStep,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (scale != null) 'scale': scale,
      if (title != null) 'title': title,
      if (status != null) 'status': status,
      if (participantIdsJson != null)
        'participant_ids_json': participantIdsJson,
      if (locationId != null) 'location_id': locationId,
      if (linkedEventId != null) 'linked_event_id': linkedEventId,
      if (timeUnit != null) 'time_unit': timeUnit,
      if (anchorTimeStep != null) 'anchor_time_step': anchorTimeStep,
      if (stepLimit != null) 'step_limit': stepLimit,
      if (currentStep != null) 'current_step': currentStep,
      if (createdAt != null) 'created_at': createdAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SimulationRunRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String>? scale,
    Value<String>? title,
    Value<String>? status,
    Value<String>? participantIdsJson,
    Value<String?>? locationId,
    Value<String?>? linkedEventId,
    Value<String?>? timeUnit,
    Value<int>? anchorTimeStep,
    Value<int>? stepLimit,
    Value<int>? currentStep,
    Value<DateTime>? createdAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return SimulationRunRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      scale: scale ?? this.scale,
      title: title ?? this.title,
      status: status ?? this.status,
      participantIdsJson: participantIdsJson ?? this.participantIdsJson,
      locationId: locationId ?? this.locationId,
      linkedEventId: linkedEventId ?? this.linkedEventId,
      timeUnit: timeUnit ?? this.timeUnit,
      anchorTimeStep: anchorTimeStep ?? this.anchorTimeStep,
      stepLimit: stepLimit ?? this.stepLimit,
      currentStep: currentStep ?? this.currentStep,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (scale.present) {
      map['scale'] = Variable<String>(scale.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (participantIdsJson.present) {
      map['participant_ids_json'] = Variable<String>(participantIdsJson.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (linkedEventId.present) {
      map['linked_event_id'] = Variable<String>(linkedEventId.value);
    }
    if (timeUnit.present) {
      map['time_unit'] = Variable<String>(timeUnit.value);
    }
    if (anchorTimeStep.present) {
      map['anchor_time_step'] = Variable<int>(anchorTimeStep.value);
    }
    if (stepLimit.present) {
      map['step_limit'] = Variable<int>(stepLimit.value);
    }
    if (currentStep.present) {
      map['current_step'] = Variable<int>(currentStep.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SimulationRunRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('scale: $scale, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('participantIdsJson: $participantIdsJson, ')
          ..write('locationId: $locationId, ')
          ..write('linkedEventId: $linkedEventId, ')
          ..write('timeUnit: $timeUnit, ')
          ..write('anchorTimeStep: $anchorTimeStep, ')
          ..write('stepLimit: $stepLimit, ')
          ..write('currentStep: $currentStep, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemorySummaryRecordsTable extends MemorySummaryRecords
    with TableInfo<$MemorySummaryRecordsTable, MemorySummaryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemorySummaryRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startSequenceMeta = const VerificationMeta(
    'startSequence',
  );
  @override
  late final GeneratedColumn<int> startSequence = GeneratedColumn<int>(
    'start_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endSequenceMeta = const VerificationMeta(
    'endSequence',
  );
  @override
  late final GeneratedColumn<int> endSequence = GeneratedColumn<int>(
    'end_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceEventIdsJsonMeta =
      const VerificationMeta('sourceEventIdsJson');
  @override
  late final GeneratedColumn<String> sourceEventIdsJson =
      GeneratedColumn<String>(
        'source_event_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observerIdMeta = const VerificationMeta(
    'observerId',
  );
  @override
  late final GeneratedColumn<String> observerId = GeneratedColumn<String>(
    'observer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    kind,
    title,
    content,
    startSequence,
    endSequence,
    sourceEventIdsJson,
    visibility,
    observerId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_summary_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemorySummaryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('start_sequence')) {
      context.handle(
        _startSequenceMeta,
        startSequence.isAcceptableOrUnknown(
          data['start_sequence']!,
          _startSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startSequenceMeta);
    }
    if (data.containsKey('end_sequence')) {
      context.handle(
        _endSequenceMeta,
        endSequence.isAcceptableOrUnknown(
          data['end_sequence']!,
          _endSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endSequenceMeta);
    }
    if (data.containsKey('source_event_ids_json')) {
      context.handle(
        _sourceEventIdsJsonMeta,
        sourceEventIdsJson.isAcceptableOrUnknown(
          data['source_event_ids_json']!,
          _sourceEventIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEventIdsJsonMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    if (data.containsKey('observer_id')) {
      context.handle(
        _observerIdMeta,
        observerId.isAcceptableOrUnknown(data['observer_id']!, _observerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemorySummaryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemorySummaryRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      startSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sequence'],
      )!,
      endSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_sequence'],
      )!,
      sourceEventIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_event_ids_json'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      observerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observer_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MemorySummaryRecordsTable createAlias(String alias) {
    return $MemorySummaryRecordsTable(attachedDatabase, alias);
  }
}

class MemorySummaryRecord extends DataClass
    implements Insertable<MemorySummaryRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String kind;
  final String title;
  final String content;
  final int startSequence;
  final int endSequence;
  final String sourceEventIdsJson;
  final String visibility;
  final String? observerId;
  final DateTime createdAt;
  const MemorySummaryRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.kind,
    required this.title,
    required this.content,
    required this.startSequence,
    required this.endSequence,
    required this.sourceEventIdsJson,
    required this.visibility,
    this.observerId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['start_sequence'] = Variable<int>(startSequence);
    map['end_sequence'] = Variable<int>(endSequence);
    map['source_event_ids_json'] = Variable<String>(sourceEventIdsJson);
    map['visibility'] = Variable<String>(visibility);
    if (!nullToAbsent || observerId != null) {
      map['observer_id'] = Variable<String>(observerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MemorySummaryRecordsCompanion toCompanion(bool nullToAbsent) {
    return MemorySummaryRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      kind: Value(kind),
      title: Value(title),
      content: Value(content),
      startSequence: Value(startSequence),
      endSequence: Value(endSequence),
      sourceEventIdsJson: Value(sourceEventIdsJson),
      visibility: Value(visibility),
      observerId: observerId == null && nullToAbsent
          ? const Value.absent()
          : Value(observerId),
      createdAt: Value(createdAt),
    );
  }

  factory MemorySummaryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemorySummaryRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      startSequence: serializer.fromJson<int>(json['startSequence']),
      endSequence: serializer.fromJson<int>(json['endSequence']),
      sourceEventIdsJson: serializer.fromJson<String>(
        json['sourceEventIdsJson'],
      ),
      visibility: serializer.fromJson<String>(json['visibility']),
      observerId: serializer.fromJson<String?>(json['observerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'startSequence': serializer.toJson<int>(startSequence),
      'endSequence': serializer.toJson<int>(endSequence),
      'sourceEventIdsJson': serializer.toJson<String>(sourceEventIdsJson),
      'visibility': serializer.toJson<String>(visibility),
      'observerId': serializer.toJson<String?>(observerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MemorySummaryRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    String? kind,
    String? title,
    String? content,
    int? startSequence,
    int? endSequence,
    String? sourceEventIdsJson,
    String? visibility,
    Value<String?> observerId = const Value.absent(),
    DateTime? createdAt,
  }) => MemorySummaryRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    content: content ?? this.content,
    startSequence: startSequence ?? this.startSequence,
    endSequence: endSequence ?? this.endSequence,
    sourceEventIdsJson: sourceEventIdsJson ?? this.sourceEventIdsJson,
    visibility: visibility ?? this.visibility,
    observerId: observerId.present ? observerId.value : this.observerId,
    createdAt: createdAt ?? this.createdAt,
  );
  MemorySummaryRecord copyWithCompanion(MemorySummaryRecordsCompanion data) {
    return MemorySummaryRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      startSequence: data.startSequence.present
          ? data.startSequence.value
          : this.startSequence,
      endSequence: data.endSequence.present
          ? data.endSequence.value
          : this.endSequence,
      sourceEventIdsJson: data.sourceEventIdsJson.present
          ? data.sourceEventIdsJson.value
          : this.sourceEventIdsJson,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      observerId: data.observerId.present
          ? data.observerId.value
          : this.observerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemorySummaryRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('startSequence: $startSequence, ')
          ..write('endSequence: $endSequence, ')
          ..write('sourceEventIdsJson: $sourceEventIdsJson, ')
          ..write('visibility: $visibility, ')
          ..write('observerId: $observerId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    kind,
    title,
    content,
    startSequence,
    endSequence,
    sourceEventIdsJson,
    visibility,
    observerId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemorySummaryRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.content == this.content &&
          other.startSequence == this.startSequence &&
          other.endSequence == this.endSequence &&
          other.sourceEventIdsJson == this.sourceEventIdsJson &&
          other.visibility == this.visibility &&
          other.observerId == this.observerId &&
          other.createdAt == this.createdAt);
}

class MemorySummaryRecordsCompanion
    extends UpdateCompanion<MemorySummaryRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> content;
  final Value<int> startSequence;
  final Value<int> endSequence;
  final Value<String> sourceEventIdsJson;
  final Value<String> visibility;
  final Value<String?> observerId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MemorySummaryRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.startSequence = const Value.absent(),
    this.endSequence = const Value.absent(),
    this.sourceEventIdsJson = const Value.absent(),
    this.visibility = const Value.absent(),
    this.observerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemorySummaryRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    required String kind,
    required String title,
    required String content,
    required int startSequence,
    required int endSequence,
    required String sourceEventIdsJson,
    required String visibility,
    this.observerId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       kind = Value(kind),
       title = Value(title),
       content = Value(content),
       startSequence = Value(startSequence),
       endSequence = Value(endSequence),
       sourceEventIdsJson = Value(sourceEventIdsJson),
       visibility = Value(visibility),
       createdAt = Value(createdAt);
  static Insertable<MemorySummaryRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? content,
    Expression<int>? startSequence,
    Expression<int>? endSequence,
    Expression<String>? sourceEventIdsJson,
    Expression<String>? visibility,
    Expression<String>? observerId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (startSequence != null) 'start_sequence': startSequence,
      if (endSequence != null) 'end_sequence': endSequence,
      if (sourceEventIdsJson != null)
        'source_event_ids_json': sourceEventIdsJson,
      if (visibility != null) 'visibility': visibility,
      if (observerId != null) 'observer_id': observerId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemorySummaryRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? content,
    Value<int>? startSequence,
    Value<int>? endSequence,
    Value<String>? sourceEventIdsJson,
    Value<String>? visibility,
    Value<String?>? observerId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MemorySummaryRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      content: content ?? this.content,
      startSequence: startSequence ?? this.startSequence,
      endSequence: endSequence ?? this.endSequence,
      sourceEventIdsJson: sourceEventIdsJson ?? this.sourceEventIdsJson,
      visibility: visibility ?? this.visibility,
      observerId: observerId ?? this.observerId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (startSequence.present) {
      map['start_sequence'] = Variable<int>(startSequence.value);
    }
    if (endSequence.present) {
      map['end_sequence'] = Variable<int>(endSequence.value);
    }
    if (sourceEventIdsJson.present) {
      map['source_event_ids_json'] = Variable<String>(sourceEventIdsJson.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (observerId.present) {
      map['observer_id'] = Variable<String>(observerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemorySummaryRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('startSequence: $startSequence, ')
          ..write('endSequence: $endSequence, ')
          ..write('sourceEventIdsJson: $sourceEventIdsJson, ')
          ..write('visibility: $visibility, ')
          ..write('observerId: $observerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActionProposalRecordsTable extends ActionProposalRecords
    with TableInfo<$ActionProposalRecordsTable, ActionProposalRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionProposalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _simulationRunIdMeta = const VerificationMeta(
    'simulationRunId',
  );
  @override
  late final GeneratedColumn<String> simulationRunId = GeneratedColumn<String>(
    'simulation_run_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionTypeMeta = const VerificationMeta(
    'actionType',
  );
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
    'action_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proposalJsonMeta = const VerificationMeta(
    'proposalJson',
  );
  @override
  late final GeneratedColumn<String> proposalJson = GeneratedColumn<String>(
    'proposal_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    simulationRunId,
    actorId,
    actionType,
    status,
    proposalJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_proposal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionProposalRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('simulation_run_id')) {
      context.handle(
        _simulationRunIdMeta,
        simulationRunId.isAcceptableOrUnknown(
          data['simulation_run_id']!,
          _simulationRunIdMeta,
        ),
      );
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actorIdMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
        _actionTypeMeta,
        actionType.isAcceptableOrUnknown(data['action_type']!, _actionTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('proposal_json')) {
      context.handle(
        _proposalJsonMeta,
        proposalJson.isAcceptableOrUnknown(
          data['proposal_json']!,
          _proposalJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proposalJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActionProposalRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionProposalRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      simulationRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}simulation_run_id'],
      ),
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      )!,
      actionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      proposalJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposal_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ActionProposalRecordsTable createAlias(String alias) {
    return $ActionProposalRecordsTable(attachedDatabase, alias);
  }
}

class ActionProposalRecord extends DataClass
    implements Insertable<ActionProposalRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String? simulationRunId;
  final String actorId;
  final String actionType;
  final String status;
  final String proposalJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ActionProposalRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    this.simulationRunId,
    required this.actorId,
    required this.actionType,
    required this.status,
    required this.proposalJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    if (!nullToAbsent || simulationRunId != null) {
      map['simulation_run_id'] = Variable<String>(simulationRunId);
    }
    map['actor_id'] = Variable<String>(actorId);
    map['action_type'] = Variable<String>(actionType);
    map['status'] = Variable<String>(status);
    map['proposal_json'] = Variable<String>(proposalJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ActionProposalRecordsCompanion toCompanion(bool nullToAbsent) {
    return ActionProposalRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      simulationRunId: simulationRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(simulationRunId),
      actorId: Value(actorId),
      actionType: Value(actionType),
      status: Value(status),
      proposalJson: Value(proposalJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ActionProposalRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionProposalRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      simulationRunId: serializer.fromJson<String?>(json['simulationRunId']),
      actorId: serializer.fromJson<String>(json['actorId']),
      actionType: serializer.fromJson<String>(json['actionType']),
      status: serializer.fromJson<String>(json['status']),
      proposalJson: serializer.fromJson<String>(json['proposalJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'simulationRunId': serializer.toJson<String?>(simulationRunId),
      'actorId': serializer.toJson<String>(actorId),
      'actionType': serializer.toJson<String>(actionType),
      'status': serializer.toJson<String>(status),
      'proposalJson': serializer.toJson<String>(proposalJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ActionProposalRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    Value<String?> simulationRunId = const Value.absent(),
    String? actorId,
    String? actionType,
    String? status,
    String? proposalJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ActionProposalRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    simulationRunId: simulationRunId.present
        ? simulationRunId.value
        : this.simulationRunId,
    actorId: actorId ?? this.actorId,
    actionType: actionType ?? this.actionType,
    status: status ?? this.status,
    proposalJson: proposalJson ?? this.proposalJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ActionProposalRecord copyWithCompanion(ActionProposalRecordsCompanion data) {
    return ActionProposalRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      simulationRunId: data.simulationRunId.present
          ? data.simulationRunId.value
          : this.simulationRunId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      actionType: data.actionType.present
          ? data.actionType.value
          : this.actionType,
      status: data.status.present ? data.status.value : this.status,
      proposalJson: data.proposalJson.present
          ? data.proposalJson.value
          : this.proposalJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionProposalRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('actorId: $actorId, ')
          ..write('actionType: $actionType, ')
          ..write('status: $status, ')
          ..write('proposalJson: $proposalJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    simulationRunId,
    actorId,
    actionType,
    status,
    proposalJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionProposalRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.simulationRunId == this.simulationRunId &&
          other.actorId == this.actorId &&
          other.actionType == this.actionType &&
          other.status == this.status &&
          other.proposalJson == this.proposalJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ActionProposalRecordsCompanion
    extends UpdateCompanion<ActionProposalRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String?> simulationRunId;
  final Value<String> actorId;
  final Value<String> actionType;
  final Value<String> status;
  final Value<String> proposalJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ActionProposalRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.simulationRunId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.actionType = const Value.absent(),
    this.status = const Value.absent(),
    this.proposalJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActionProposalRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    this.simulationRunId = const Value.absent(),
    required String actorId,
    required String actionType,
    required String status,
    required String proposalJson,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       actorId = Value(actorId),
       actionType = Value(actionType),
       status = Value(status),
       proposalJson = Value(proposalJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ActionProposalRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? simulationRunId,
    Expression<String>? actorId,
    Expression<String>? actionType,
    Expression<String>? status,
    Expression<String>? proposalJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (simulationRunId != null) 'simulation_run_id': simulationRunId,
      if (actorId != null) 'actor_id': actorId,
      if (actionType != null) 'action_type': actionType,
      if (status != null) 'status': status,
      if (proposalJson != null) 'proposal_json': proposalJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActionProposalRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String?>? simulationRunId,
    Value<String>? actorId,
    Value<String>? actionType,
    Value<String>? status,
    Value<String>? proposalJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ActionProposalRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      simulationRunId: simulationRunId ?? this.simulationRunId,
      actorId: actorId ?? this.actorId,
      actionType: actionType ?? this.actionType,
      status: status ?? this.status,
      proposalJson: proposalJson ?? this.proposalJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (simulationRunId.present) {
      map['simulation_run_id'] = Variable<String>(simulationRunId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (proposalJson.present) {
      map['proposal_json'] = Variable<String>(proposalJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionProposalRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('actorId: $actorId, ')
          ..write('actionType: $actionType, ')
          ..write('status: $status, ')
          ..write('proposalJson: $proposalJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorldEventRecordsTable extends WorldEventRecords
    with TableInfo<$WorldEventRecordsTable, WorldEventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldEventRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceActionIdMeta = const VerificationMeta(
    'sourceActionId',
  );
  @override
  late final GeneratedColumn<String> sourceActionId = GeneratedColumn<String>(
    'source_action_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _truePayloadJsonMeta = const VerificationMeta(
    'truePayloadJson',
  );
  @override
  late final GeneratedColumn<String> truePayloadJson = GeneratedColumn<String>(
    'true_payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicNarrativeMeta = const VerificationMeta(
    'publicNarrative',
  );
  @override
  late final GeneratedColumn<String> publicNarrative = GeneratedColumn<String>(
    'public_narrative',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _perceptionDeltasJsonMeta =
      const VerificationMeta('perceptionDeltasJson');
  @override
  late final GeneratedColumn<String> perceptionDeltasJson =
      GeneratedColumn<String>(
        'perception_deltas_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _randomSeedMeta = const VerificationMeta(
    'randomSeed',
  );
  @override
  late final GeneratedColumn<int> randomSeed = GeneratedColumn<int>(
    'random_seed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    sequence,
    eventType,
    actorId,
    sourceActionId,
    truePayloadJson,
    publicNarrative,
    perceptionDeltasJson,
    randomSeed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_event_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldEventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    }
    if (data.containsKey('source_action_id')) {
      context.handle(
        _sourceActionIdMeta,
        sourceActionId.isAcceptableOrUnknown(
          data['source_action_id']!,
          _sourceActionIdMeta,
        ),
      );
    }
    if (data.containsKey('true_payload_json')) {
      context.handle(
        _truePayloadJsonMeta,
        truePayloadJson.isAcceptableOrUnknown(
          data['true_payload_json']!,
          _truePayloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_truePayloadJsonMeta);
    }
    if (data.containsKey('public_narrative')) {
      context.handle(
        _publicNarrativeMeta,
        publicNarrative.isAcceptableOrUnknown(
          data['public_narrative']!,
          _publicNarrativeMeta,
        ),
      );
    }
    if (data.containsKey('perception_deltas_json')) {
      context.handle(
        _perceptionDeltasJsonMeta,
        perceptionDeltasJson.isAcceptableOrUnknown(
          data['perception_deltas_json']!,
          _perceptionDeltasJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perceptionDeltasJsonMeta);
    }
    if (data.containsKey('random_seed')) {
      context.handle(
        _randomSeedMeta,
        randomSeed.isAcceptableOrUnknown(data['random_seed']!, _randomSeedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {branchId, sequence},
  ];
  @override
  WorldEventRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldEventRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      ),
      sourceActionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_action_id'],
      ),
      truePayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}true_payload_json'],
      )!,
      publicNarrative: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_narrative'],
      )!,
      perceptionDeltasJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perception_deltas_json'],
      )!,
      randomSeed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}random_seed'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WorldEventRecordsTable createAlias(String alias) {
    return $WorldEventRecordsTable(attachedDatabase, alias);
  }
}

class WorldEventRecord extends DataClass
    implements Insertable<WorldEventRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final int sequence;
  final String eventType;
  final String? actorId;
  final String? sourceActionId;
  final String truePayloadJson;
  final String publicNarrative;
  final String perceptionDeltasJson;
  final int? randomSeed;
  final DateTime createdAt;
  const WorldEventRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.sequence,
    required this.eventType,
    this.actorId,
    this.sourceActionId,
    required this.truePayloadJson,
    required this.publicNarrative,
    required this.perceptionDeltasJson,
    this.randomSeed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    map['sequence'] = Variable<int>(sequence);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || actorId != null) {
      map['actor_id'] = Variable<String>(actorId);
    }
    if (!nullToAbsent || sourceActionId != null) {
      map['source_action_id'] = Variable<String>(sourceActionId);
    }
    map['true_payload_json'] = Variable<String>(truePayloadJson);
    map['public_narrative'] = Variable<String>(publicNarrative);
    map['perception_deltas_json'] = Variable<String>(perceptionDeltasJson);
    if (!nullToAbsent || randomSeed != null) {
      map['random_seed'] = Variable<int>(randomSeed);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WorldEventRecordsCompanion toCompanion(bool nullToAbsent) {
    return WorldEventRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      sequence: Value(sequence),
      eventType: Value(eventType),
      actorId: actorId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorId),
      sourceActionId: sourceActionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceActionId),
      truePayloadJson: Value(truePayloadJson),
      publicNarrative: Value(publicNarrative),
      perceptionDeltasJson: Value(perceptionDeltasJson),
      randomSeed: randomSeed == null && nullToAbsent
          ? const Value.absent()
          : Value(randomSeed),
      createdAt: Value(createdAt),
    );
  }

  factory WorldEventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldEventRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      eventType: serializer.fromJson<String>(json['eventType']),
      actorId: serializer.fromJson<String?>(json['actorId']),
      sourceActionId: serializer.fromJson<String?>(json['sourceActionId']),
      truePayloadJson: serializer.fromJson<String>(json['truePayloadJson']),
      publicNarrative: serializer.fromJson<String>(json['publicNarrative']),
      perceptionDeltasJson: serializer.fromJson<String>(
        json['perceptionDeltasJson'],
      ),
      randomSeed: serializer.fromJson<int?>(json['randomSeed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'sequence': serializer.toJson<int>(sequence),
      'eventType': serializer.toJson<String>(eventType),
      'actorId': serializer.toJson<String?>(actorId),
      'sourceActionId': serializer.toJson<String?>(sourceActionId),
      'truePayloadJson': serializer.toJson<String>(truePayloadJson),
      'publicNarrative': serializer.toJson<String>(publicNarrative),
      'perceptionDeltasJson': serializer.toJson<String>(perceptionDeltasJson),
      'randomSeed': serializer.toJson<int?>(randomSeed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WorldEventRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    int? sequence,
    String? eventType,
    Value<String?> actorId = const Value.absent(),
    Value<String?> sourceActionId = const Value.absent(),
    String? truePayloadJson,
    String? publicNarrative,
    String? perceptionDeltasJson,
    Value<int?> randomSeed = const Value.absent(),
    DateTime? createdAt,
  }) => WorldEventRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    sequence: sequence ?? this.sequence,
    eventType: eventType ?? this.eventType,
    actorId: actorId.present ? actorId.value : this.actorId,
    sourceActionId: sourceActionId.present
        ? sourceActionId.value
        : this.sourceActionId,
    truePayloadJson: truePayloadJson ?? this.truePayloadJson,
    publicNarrative: publicNarrative ?? this.publicNarrative,
    perceptionDeltasJson: perceptionDeltasJson ?? this.perceptionDeltasJson,
    randomSeed: randomSeed.present ? randomSeed.value : this.randomSeed,
    createdAt: createdAt ?? this.createdAt,
  );
  WorldEventRecord copyWithCompanion(WorldEventRecordsCompanion data) {
    return WorldEventRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      sourceActionId: data.sourceActionId.present
          ? data.sourceActionId.value
          : this.sourceActionId,
      truePayloadJson: data.truePayloadJson.present
          ? data.truePayloadJson.value
          : this.truePayloadJson,
      publicNarrative: data.publicNarrative.present
          ? data.publicNarrative.value
          : this.publicNarrative,
      perceptionDeltasJson: data.perceptionDeltasJson.present
          ? data.perceptionDeltasJson.value
          : this.perceptionDeltasJson,
      randomSeed: data.randomSeed.present
          ? data.randomSeed.value
          : this.randomSeed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldEventRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('sequence: $sequence, ')
          ..write('eventType: $eventType, ')
          ..write('actorId: $actorId, ')
          ..write('sourceActionId: $sourceActionId, ')
          ..write('truePayloadJson: $truePayloadJson, ')
          ..write('publicNarrative: $publicNarrative, ')
          ..write('perceptionDeltasJson: $perceptionDeltasJson, ')
          ..write('randomSeed: $randomSeed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    sequence,
    eventType,
    actorId,
    sourceActionId,
    truePayloadJson,
    publicNarrative,
    perceptionDeltasJson,
    randomSeed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldEventRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.sequence == this.sequence &&
          other.eventType == this.eventType &&
          other.actorId == this.actorId &&
          other.sourceActionId == this.sourceActionId &&
          other.truePayloadJson == this.truePayloadJson &&
          other.publicNarrative == this.publicNarrative &&
          other.perceptionDeltasJson == this.perceptionDeltasJson &&
          other.randomSeed == this.randomSeed &&
          other.createdAt == this.createdAt);
}

class WorldEventRecordsCompanion extends UpdateCompanion<WorldEventRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<int> sequence;
  final Value<String> eventType;
  final Value<String?> actorId;
  final Value<String?> sourceActionId;
  final Value<String> truePayloadJson;
  final Value<String> publicNarrative;
  final Value<String> perceptionDeltasJson;
  final Value<int?> randomSeed;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WorldEventRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.eventType = const Value.absent(),
    this.actorId = const Value.absent(),
    this.sourceActionId = const Value.absent(),
    this.truePayloadJson = const Value.absent(),
    this.publicNarrative = const Value.absent(),
    this.perceptionDeltasJson = const Value.absent(),
    this.randomSeed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorldEventRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    required int sequence,
    required String eventType,
    this.actorId = const Value.absent(),
    this.sourceActionId = const Value.absent(),
    required String truePayloadJson,
    this.publicNarrative = const Value.absent(),
    required String perceptionDeltasJson,
    this.randomSeed = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       sequence = Value(sequence),
       eventType = Value(eventType),
       truePayloadJson = Value(truePayloadJson),
       perceptionDeltasJson = Value(perceptionDeltasJson),
       createdAt = Value(createdAt);
  static Insertable<WorldEventRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<int>? sequence,
    Expression<String>? eventType,
    Expression<String>? actorId,
    Expression<String>? sourceActionId,
    Expression<String>? truePayloadJson,
    Expression<String>? publicNarrative,
    Expression<String>? perceptionDeltasJson,
    Expression<int>? randomSeed,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (sequence != null) 'sequence': sequence,
      if (eventType != null) 'event_type': eventType,
      if (actorId != null) 'actor_id': actorId,
      if (sourceActionId != null) 'source_action_id': sourceActionId,
      if (truePayloadJson != null) 'true_payload_json': truePayloadJson,
      if (publicNarrative != null) 'public_narrative': publicNarrative,
      if (perceptionDeltasJson != null)
        'perception_deltas_json': perceptionDeltasJson,
      if (randomSeed != null) 'random_seed': randomSeed,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorldEventRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<int>? sequence,
    Value<String>? eventType,
    Value<String?>? actorId,
    Value<String?>? sourceActionId,
    Value<String>? truePayloadJson,
    Value<String>? publicNarrative,
    Value<String>? perceptionDeltasJson,
    Value<int?>? randomSeed,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WorldEventRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      sequence: sequence ?? this.sequence,
      eventType: eventType ?? this.eventType,
      actorId: actorId ?? this.actorId,
      sourceActionId: sourceActionId ?? this.sourceActionId,
      truePayloadJson: truePayloadJson ?? this.truePayloadJson,
      publicNarrative: publicNarrative ?? this.publicNarrative,
      perceptionDeltasJson: perceptionDeltasJson ?? this.perceptionDeltasJson,
      randomSeed: randomSeed ?? this.randomSeed,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (sourceActionId.present) {
      map['source_action_id'] = Variable<String>(sourceActionId.value);
    }
    if (truePayloadJson.present) {
      map['true_payload_json'] = Variable<String>(truePayloadJson.value);
    }
    if (publicNarrative.present) {
      map['public_narrative'] = Variable<String>(publicNarrative.value);
    }
    if (perceptionDeltasJson.present) {
      map['perception_deltas_json'] = Variable<String>(
        perceptionDeltasJson.value,
      );
    }
    if (randomSeed.present) {
      map['random_seed'] = Variable<int>(randomSeed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldEventRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('sequence: $sequence, ')
          ..write('eventType: $eventType, ')
          ..write('actorId: $actorId, ')
          ..write('sourceActionId: $sourceActionId, ')
          ..write('truePayloadJson: $truePayloadJson, ')
          ..write('publicNarrative: $publicNarrative, ')
          ..write('perceptionDeltasJson: $perceptionDeltasJson, ')
          ..write('randomSeed: $randomSeed, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KnowledgeRecordsTable extends KnowledgeRecords
    with TableInfo<$KnowledgeRecordsTable, KnowledgeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnowledgeRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observerIdMeta = const VerificationMeta(
    'observerId',
  );
  @override
  late final GeneratedColumn<String> observerId = GeneratedColumn<String>(
    'observer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _factKeyMeta = const VerificationMeta(
    'factKey',
  );
  @override
  late final GeneratedColumn<String> factKey = GeneratedColumn<String>(
    'fact_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceEventIdMeta = const VerificationMeta(
    'sourceEventId',
  );
  @override
  late final GeneratedColumn<String> sourceEventId = GeneratedColumn<String>(
    'source_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discoveredAtMeta = const VerificationMeta(
    'discoveredAt',
  );
  @override
  late final GeneratedColumn<DateTime> discoveredAt = GeneratedColumn<DateTime>(
    'discovered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    observerId,
    factKey,
    content,
    confidence,
    visibility,
    sourceEventId,
    discoveredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'knowledge_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<KnowledgeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('observer_id')) {
      context.handle(
        _observerIdMeta,
        observerId.isAcceptableOrUnknown(data['observer_id']!, _observerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_observerIdMeta);
    }
    if (data.containsKey('fact_key')) {
      context.handle(
        _factKeyMeta,
        factKey.isAcceptableOrUnknown(data['fact_key']!, _factKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_factKeyMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    if (data.containsKey('source_event_id')) {
      context.handle(
        _sourceEventIdMeta,
        sourceEventId.isAcceptableOrUnknown(
          data['source_event_id']!,
          _sourceEventIdMeta,
        ),
      );
    }
    if (data.containsKey('discovered_at')) {
      context.handle(
        _discoveredAtMeta,
        discoveredAt.isAcceptableOrUnknown(
          data['discovered_at']!,
          _discoveredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discoveredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {projectId, observerId, factKey},
  ];
  @override
  KnowledgeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnowledgeRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      observerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observer_id'],
      )!,
      factKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fact_key'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      sourceEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_event_id'],
      ),
      discoveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}discovered_at'],
      )!,
    );
  }

  @override
  $KnowledgeRecordsTable createAlias(String alias) {
    return $KnowledgeRecordsTable(attachedDatabase, alias);
  }
}

class KnowledgeRecord extends DataClass implements Insertable<KnowledgeRecord> {
  final String id;
  final String projectId;
  final String observerId;
  final String factKey;
  final String content;
  final double confidence;
  final String visibility;
  final String? sourceEventId;
  final DateTime discoveredAt;
  const KnowledgeRecord({
    required this.id,
    required this.projectId,
    required this.observerId,
    required this.factKey,
    required this.content,
    required this.confidence,
    required this.visibility,
    this.sourceEventId,
    required this.discoveredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['observer_id'] = Variable<String>(observerId);
    map['fact_key'] = Variable<String>(factKey);
    map['content'] = Variable<String>(content);
    map['confidence'] = Variable<double>(confidence);
    map['visibility'] = Variable<String>(visibility);
    if (!nullToAbsent || sourceEventId != null) {
      map['source_event_id'] = Variable<String>(sourceEventId);
    }
    map['discovered_at'] = Variable<DateTime>(discoveredAt);
    return map;
  }

  KnowledgeRecordsCompanion toCompanion(bool nullToAbsent) {
    return KnowledgeRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      observerId: Value(observerId),
      factKey: Value(factKey),
      content: Value(content),
      confidence: Value(confidence),
      visibility: Value(visibility),
      sourceEventId: sourceEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEventId),
      discoveredAt: Value(discoveredAt),
    );
  }

  factory KnowledgeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnowledgeRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      observerId: serializer.fromJson<String>(json['observerId']),
      factKey: serializer.fromJson<String>(json['factKey']),
      content: serializer.fromJson<String>(json['content']),
      confidence: serializer.fromJson<double>(json['confidence']),
      visibility: serializer.fromJson<String>(json['visibility']),
      sourceEventId: serializer.fromJson<String?>(json['sourceEventId']),
      discoveredAt: serializer.fromJson<DateTime>(json['discoveredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'observerId': serializer.toJson<String>(observerId),
      'factKey': serializer.toJson<String>(factKey),
      'content': serializer.toJson<String>(content),
      'confidence': serializer.toJson<double>(confidence),
      'visibility': serializer.toJson<String>(visibility),
      'sourceEventId': serializer.toJson<String?>(sourceEventId),
      'discoveredAt': serializer.toJson<DateTime>(discoveredAt),
    };
  }

  KnowledgeRecord copyWith({
    String? id,
    String? projectId,
    String? observerId,
    String? factKey,
    String? content,
    double? confidence,
    String? visibility,
    Value<String?> sourceEventId = const Value.absent(),
    DateTime? discoveredAt,
  }) => KnowledgeRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    observerId: observerId ?? this.observerId,
    factKey: factKey ?? this.factKey,
    content: content ?? this.content,
    confidence: confidence ?? this.confidence,
    visibility: visibility ?? this.visibility,
    sourceEventId: sourceEventId.present
        ? sourceEventId.value
        : this.sourceEventId,
    discoveredAt: discoveredAt ?? this.discoveredAt,
  );
  KnowledgeRecord copyWithCompanion(KnowledgeRecordsCompanion data) {
    return KnowledgeRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      observerId: data.observerId.present
          ? data.observerId.value
          : this.observerId,
      factKey: data.factKey.present ? data.factKey.value : this.factKey,
      content: data.content.present ? data.content.value : this.content,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      sourceEventId: data.sourceEventId.present
          ? data.sourceEventId.value
          : this.sourceEventId,
      discoveredAt: data.discoveredAt.present
          ? data.discoveredAt.value
          : this.discoveredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgeRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('observerId: $observerId, ')
          ..write('factKey: $factKey, ')
          ..write('content: $content, ')
          ..write('confidence: $confidence, ')
          ..write('visibility: $visibility, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('discoveredAt: $discoveredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    observerId,
    factKey,
    content,
    confidence,
    visibility,
    sourceEventId,
    discoveredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnowledgeRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.observerId == this.observerId &&
          other.factKey == this.factKey &&
          other.content == this.content &&
          other.confidence == this.confidence &&
          other.visibility == this.visibility &&
          other.sourceEventId == this.sourceEventId &&
          other.discoveredAt == this.discoveredAt);
}

class KnowledgeRecordsCompanion extends UpdateCompanion<KnowledgeRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> observerId;
  final Value<String> factKey;
  final Value<String> content;
  final Value<double> confidence;
  final Value<String> visibility;
  final Value<String?> sourceEventId;
  final Value<DateTime> discoveredAt;
  final Value<int> rowid;
  const KnowledgeRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.observerId = const Value.absent(),
    this.factKey = const Value.absent(),
    this.content = const Value.absent(),
    this.confidence = const Value.absent(),
    this.visibility = const Value.absent(),
    this.sourceEventId = const Value.absent(),
    this.discoveredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnowledgeRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String observerId,
    required String factKey,
    required String content,
    this.confidence = const Value.absent(),
    required String visibility,
    this.sourceEventId = const Value.absent(),
    required DateTime discoveredAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       observerId = Value(observerId),
       factKey = Value(factKey),
       content = Value(content),
       visibility = Value(visibility),
       discoveredAt = Value(discoveredAt);
  static Insertable<KnowledgeRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? observerId,
    Expression<String>? factKey,
    Expression<String>? content,
    Expression<double>? confidence,
    Expression<String>? visibility,
    Expression<String>? sourceEventId,
    Expression<DateTime>? discoveredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (observerId != null) 'observer_id': observerId,
      if (factKey != null) 'fact_key': factKey,
      if (content != null) 'content': content,
      if (confidence != null) 'confidence': confidence,
      if (visibility != null) 'visibility': visibility,
      if (sourceEventId != null) 'source_event_id': sourceEventId,
      if (discoveredAt != null) 'discovered_at': discoveredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnowledgeRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? observerId,
    Value<String>? factKey,
    Value<String>? content,
    Value<double>? confidence,
    Value<String>? visibility,
    Value<String?>? sourceEventId,
    Value<DateTime>? discoveredAt,
    Value<int>? rowid,
  }) {
    return KnowledgeRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      observerId: observerId ?? this.observerId,
      factKey: factKey ?? this.factKey,
      content: content ?? this.content,
      confidence: confidence ?? this.confidence,
      visibility: visibility ?? this.visibility,
      sourceEventId: sourceEventId ?? this.sourceEventId,
      discoveredAt: discoveredAt ?? this.discoveredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (observerId.present) {
      map['observer_id'] = Variable<String>(observerId.value);
    }
    if (factKey.present) {
      map['fact_key'] = Variable<String>(factKey.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (sourceEventId.present) {
      map['source_event_id'] = Variable<String>(sourceEventId.value);
    }
    if (discoveredAt.present) {
      map['discovered_at'] = Variable<DateTime>(discoveredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgeRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('observerId: $observerId, ')
          ..write('factKey: $factKey, ')
          ..write('content: $content, ')
          ..write('confidence: $confidence, ')
          ..write('visibility: $visibility, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('discoveredAt: $discoveredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentRecordsTable extends AttachmentRecords
    with TableInfo<$AttachmentRecordsTable, AttachmentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerKindMeta = const VerificationMeta(
    'ownerKind',
  );
  @override
  late final GeneratedColumn<String> ownerKind = GeneratedColumn<String>(
    'owner_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteLengthMeta = const VerificationMeta(
    'byteLength',
  );
  @override
  late final GeneratedColumn<int> byteLength = GeneratedColumn<int>(
    'byte_length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<Uint8List> content = GeneratedColumn<Uint8List>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    ownerKind,
    ownerId,
    fileName,
    mediaType,
    byteLength,
    sha256,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachment_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('owner_kind')) {
      context.handle(
        _ownerKindMeta,
        ownerKind.isAcceptableOrUnknown(data['owner_kind']!, _ownerKindMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerKindMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('byte_length')) {
      context.handle(
        _byteLengthMeta,
        byteLength.isAcceptableOrUnknown(data['byte_length']!, _byteLengthMeta),
      );
    } else if (isInserting) {
      context.missing(_byteLengthMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttachmentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      ownerKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_kind'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      byteLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_length'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttachmentRecordsTable createAlias(String alias) {
    return $AttachmentRecordsTable(attachedDatabase, alias);
  }
}

class AttachmentRecord extends DataClass
    implements Insertable<AttachmentRecord> {
  final String id;
  final String projectId;
  final String ownerKind;
  final String? ownerId;
  final String fileName;
  final String mediaType;
  final int byteLength;
  final String sha256;
  final Uint8List content;
  final DateTime createdAt;
  const AttachmentRecord({
    required this.id,
    required this.projectId,
    required this.ownerKind,
    this.ownerId,
    required this.fileName,
    required this.mediaType,
    required this.byteLength,
    required this.sha256,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['owner_kind'] = Variable<String>(ownerKind);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['file_name'] = Variable<String>(fileName);
    map['media_type'] = Variable<String>(mediaType);
    map['byte_length'] = Variable<int>(byteLength);
    map['sha256'] = Variable<String>(sha256);
    map['content'] = Variable<Uint8List>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttachmentRecordsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      ownerKind: Value(ownerKind),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      fileName: Value(fileName),
      mediaType: Value(mediaType),
      byteLength: Value(byteLength),
      sha256: Value(sha256),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory AttachmentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      ownerKind: serializer.fromJson<String>(json['ownerKind']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      byteLength: serializer.fromJson<int>(json['byteLength']),
      sha256: serializer.fromJson<String>(json['sha256']),
      content: serializer.fromJson<Uint8List>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'ownerKind': serializer.toJson<String>(ownerKind),
      'ownerId': serializer.toJson<String?>(ownerId),
      'fileName': serializer.toJson<String>(fileName),
      'mediaType': serializer.toJson<String>(mediaType),
      'byteLength': serializer.toJson<int>(byteLength),
      'sha256': serializer.toJson<String>(sha256),
      'content': serializer.toJson<Uint8List>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttachmentRecord copyWith({
    String? id,
    String? projectId,
    String? ownerKind,
    Value<String?> ownerId = const Value.absent(),
    String? fileName,
    String? mediaType,
    int? byteLength,
    String? sha256,
    Uint8List? content,
    DateTime? createdAt,
  }) => AttachmentRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    ownerKind: ownerKind ?? this.ownerKind,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    fileName: fileName ?? this.fileName,
    mediaType: mediaType ?? this.mediaType,
    byteLength: byteLength ?? this.byteLength,
    sha256: sha256 ?? this.sha256,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  AttachmentRecord copyWithCompanion(AttachmentRecordsCompanion data) {
    return AttachmentRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      ownerKind: data.ownerKind.present ? data.ownerKind.value : this.ownerKind,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      byteLength: data.byteLength.present
          ? data.byteLength.value
          : this.byteLength,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('ownerKind: $ownerKind, ')
          ..write('ownerId: $ownerId, ')
          ..write('fileName: $fileName, ')
          ..write('mediaType: $mediaType, ')
          ..write('byteLength: $byteLength, ')
          ..write('sha256: $sha256, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    ownerKind,
    ownerId,
    fileName,
    mediaType,
    byteLength,
    sha256,
    $driftBlobEquality.hash(content),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.ownerKind == this.ownerKind &&
          other.ownerId == this.ownerId &&
          other.fileName == this.fileName &&
          other.mediaType == this.mediaType &&
          other.byteLength == this.byteLength &&
          other.sha256 == this.sha256 &&
          $driftBlobEquality.equals(other.content, this.content) &&
          other.createdAt == this.createdAt);
}

class AttachmentRecordsCompanion extends UpdateCompanion<AttachmentRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> ownerKind;
  final Value<String?> ownerId;
  final Value<String> fileName;
  final Value<String> mediaType;
  final Value<int> byteLength;
  final Value<String> sha256;
  final Value<Uint8List> content;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttachmentRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.ownerKind = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.byteLength = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String ownerKind,
    this.ownerId = const Value.absent(),
    required String fileName,
    required String mediaType,
    required int byteLength,
    required String sha256,
    required Uint8List content,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       ownerKind = Value(ownerKind),
       fileName = Value(fileName),
       mediaType = Value(mediaType),
       byteLength = Value(byteLength),
       sha256 = Value(sha256),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<AttachmentRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? ownerKind,
    Expression<String>? ownerId,
    Expression<String>? fileName,
    Expression<String>? mediaType,
    Expression<int>? byteLength,
    Expression<String>? sha256,
    Expression<Uint8List>? content,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (ownerKind != null) 'owner_kind': ownerKind,
      if (ownerId != null) 'owner_id': ownerId,
      if (fileName != null) 'file_name': fileName,
      if (mediaType != null) 'media_type': mediaType,
      if (byteLength != null) 'byte_length': byteLength,
      if (sha256 != null) 'sha256': sha256,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? ownerKind,
    Value<String?>? ownerId,
    Value<String>? fileName,
    Value<String>? mediaType,
    Value<int>? byteLength,
    Value<String>? sha256,
    Value<Uint8List>? content,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttachmentRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      ownerKind: ownerKind ?? this.ownerKind,
      ownerId: ownerId ?? this.ownerId,
      fileName: fileName ?? this.fileName,
      mediaType: mediaType ?? this.mediaType,
      byteLength: byteLength ?? this.byteLength,
      sha256: sha256 ?? this.sha256,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (ownerKind.present) {
      map['owner_kind'] = Variable<String>(ownerKind.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (byteLength.present) {
      map['byte_length'] = Variable<int>(byteLength.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (content.present) {
      map['content'] = Variable<Uint8List>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('ownerKind: $ownerKind, ')
          ..write('ownerId: $ownerId, ')
          ..write('fileName: $fileName, ')
          ..write('mediaType: $mediaType, ')
          ..write('byteLength: $byteLength, ')
          ..write('sha256: $sha256, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProviderProfileRecordsTable extends ProviderProfileRecords
    with TableInfo<$ProviderProfileRecordsTable, ProviderProfileRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProviderProfileRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerKindMeta = const VerificationMeta(
    'providerKind',
  );
  @override
  late final GeneratedColumn<String> providerKind = GeneratedColumn<String>(
    'provider_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultModelMeta = const VerificationMeta(
    'defaultModel',
  );
  @override
  late final GeneratedColumn<String> defaultModel = GeneratedColumn<String>(
    'default_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _credentialAliasMeta = const VerificationMeta(
    'credentialAlias',
  );
  @override
  late final GeneratedColumn<String> credentialAlias = GeneratedColumn<String>(
    'credential_alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    providerKind,
    baseUrl,
    defaultModel,
    credentialAlias,
    settingsJson,
    enabled,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'provider_profile_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProviderProfileRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('provider_kind')) {
      context.handle(
        _providerKindMeta,
        providerKind.isAcceptableOrUnknown(
          data['provider_kind']!,
          _providerKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerKindMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    if (data.containsKey('default_model')) {
      context.handle(
        _defaultModelMeta,
        defaultModel.isAcceptableOrUnknown(
          data['default_model']!,
          _defaultModelMeta,
        ),
      );
    }
    if (data.containsKey('credential_alias')) {
      context.handle(
        _credentialAliasMeta,
        credentialAlias.isAcceptableOrUnknown(
          data['credential_alias']!,
          _credentialAliasMeta,
        ),
      );
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsJsonMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProviderProfileRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProviderProfileRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      providerKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_kind'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      defaultModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_model'],
      )!,
      credentialAlias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credential_alias'],
      ),
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProviderProfileRecordsTable createAlias(String alias) {
    return $ProviderProfileRecordsTable(attachedDatabase, alias);
  }
}

class ProviderProfileRecord extends DataClass
    implements Insertable<ProviderProfileRecord> {
  final String id;
  final String name;
  final String providerKind;
  final String baseUrl;
  final String defaultModel;
  final String? credentialAlias;
  final String settingsJson;
  final bool enabled;
  final DateTime updatedAt;
  const ProviderProfileRecord({
    required this.id,
    required this.name,
    required this.providerKind,
    required this.baseUrl,
    required this.defaultModel,
    this.credentialAlias,
    required this.settingsJson,
    required this.enabled,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['provider_kind'] = Variable<String>(providerKind);
    map['base_url'] = Variable<String>(baseUrl);
    map['default_model'] = Variable<String>(defaultModel);
    if (!nullToAbsent || credentialAlias != null) {
      map['credential_alias'] = Variable<String>(credentialAlias);
    }
    map['settings_json'] = Variable<String>(settingsJson);
    map['enabled'] = Variable<bool>(enabled);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProviderProfileRecordsCompanion toCompanion(bool nullToAbsent) {
    return ProviderProfileRecordsCompanion(
      id: Value(id),
      name: Value(name),
      providerKind: Value(providerKind),
      baseUrl: Value(baseUrl),
      defaultModel: Value(defaultModel),
      credentialAlias: credentialAlias == null && nullToAbsent
          ? const Value.absent()
          : Value(credentialAlias),
      settingsJson: Value(settingsJson),
      enabled: Value(enabled),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProviderProfileRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProviderProfileRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      providerKind: serializer.fromJson<String>(json['providerKind']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      defaultModel: serializer.fromJson<String>(json['defaultModel']),
      credentialAlias: serializer.fromJson<String?>(json['credentialAlias']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'providerKind': serializer.toJson<String>(providerKind),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'defaultModel': serializer.toJson<String>(defaultModel),
      'credentialAlias': serializer.toJson<String?>(credentialAlias),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'enabled': serializer.toJson<bool>(enabled),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProviderProfileRecord copyWith({
    String? id,
    String? name,
    String? providerKind,
    String? baseUrl,
    String? defaultModel,
    Value<String?> credentialAlias = const Value.absent(),
    String? settingsJson,
    bool? enabled,
    DateTime? updatedAt,
  }) => ProviderProfileRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    providerKind: providerKind ?? this.providerKind,
    baseUrl: baseUrl ?? this.baseUrl,
    defaultModel: defaultModel ?? this.defaultModel,
    credentialAlias: credentialAlias.present
        ? credentialAlias.value
        : this.credentialAlias,
    settingsJson: settingsJson ?? this.settingsJson,
    enabled: enabled ?? this.enabled,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProviderProfileRecord copyWithCompanion(
    ProviderProfileRecordsCompanion data,
  ) {
    return ProviderProfileRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      providerKind: data.providerKind.present
          ? data.providerKind.value
          : this.providerKind,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      defaultModel: data.defaultModel.present
          ? data.defaultModel.value
          : this.defaultModel,
      credentialAlias: data.credentialAlias.present
          ? data.credentialAlias.value
          : this.credentialAlias,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProviderProfileRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('providerKind: $providerKind, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('defaultModel: $defaultModel, ')
          ..write('credentialAlias: $credentialAlias, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    providerKind,
    baseUrl,
    defaultModel,
    credentialAlias,
    settingsJson,
    enabled,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProviderProfileRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.providerKind == this.providerKind &&
          other.baseUrl == this.baseUrl &&
          other.defaultModel == this.defaultModel &&
          other.credentialAlias == this.credentialAlias &&
          other.settingsJson == this.settingsJson &&
          other.enabled == this.enabled &&
          other.updatedAt == this.updatedAt);
}

class ProviderProfileRecordsCompanion
    extends UpdateCompanion<ProviderProfileRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> providerKind;
  final Value<String> baseUrl;
  final Value<String> defaultModel;
  final Value<String?> credentialAlias;
  final Value<String> settingsJson;
  final Value<bool> enabled;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProviderProfileRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.providerKind = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.defaultModel = const Value.absent(),
    this.credentialAlias = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.enabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProviderProfileRecordsCompanion.insert({
    required String id,
    required String name,
    required String providerKind,
    required String baseUrl,
    this.defaultModel = const Value.absent(),
    this.credentialAlias = const Value.absent(),
    required String settingsJson,
    this.enabled = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       providerKind = Value(providerKind),
       baseUrl = Value(baseUrl),
       settingsJson = Value(settingsJson),
       updatedAt = Value(updatedAt);
  static Insertable<ProviderProfileRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? providerKind,
    Expression<String>? baseUrl,
    Expression<String>? defaultModel,
    Expression<String>? credentialAlias,
    Expression<String>? settingsJson,
    Expression<bool>? enabled,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (providerKind != null) 'provider_kind': providerKind,
      if (baseUrl != null) 'base_url': baseUrl,
      if (defaultModel != null) 'default_model': defaultModel,
      if (credentialAlias != null) 'credential_alias': credentialAlias,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (enabled != null) 'enabled': enabled,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProviderProfileRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? providerKind,
    Value<String>? baseUrl,
    Value<String>? defaultModel,
    Value<String?>? credentialAlias,
    Value<String>? settingsJson,
    Value<bool>? enabled,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProviderProfileRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      providerKind: providerKind ?? this.providerKind,
      baseUrl: baseUrl ?? this.baseUrl,
      defaultModel: defaultModel ?? this.defaultModel,
      credentialAlias: credentialAlias ?? this.credentialAlias,
      settingsJson: settingsJson ?? this.settingsJson,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (providerKind.present) {
      map['provider_kind'] = Variable<String>(providerKind.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (defaultModel.present) {
      map['default_model'] = Variable<String>(defaultModel.value);
    }
    if (credentialAlias.present) {
      map['credential_alias'] = Variable<String>(credentialAlias.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProviderProfileRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('providerKind: $providerKind, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('defaultModel: $defaultModel, ')
          ..write('credentialAlias: $credentialAlias, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckpointRecordsTable extends CheckpointRecords
    with TableInfo<$CheckpointRecordsTable, CheckpointRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckpointRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotDataMeta = const VerificationMeta(
    'snapshotData',
  );
  @override
  late final GeneratedColumn<Uint8List> snapshotData =
      GeneratedColumn<Uint8List>(
        'snapshot_data',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    eventId,
    sequence,
    snapshotData,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checkpoint_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckpointRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('snapshot_data')) {
      context.handle(
        _snapshotDataMeta,
        snapshotData.isAcceptableOrUnknown(
          data['snapshot_data']!,
          _snapshotDataMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotDataMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {branchId, sequence},
  ];
  @override
  CheckpointRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckpointRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      snapshotData: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}snapshot_data'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CheckpointRecordsTable createAlias(String alias) {
    return $CheckpointRecordsTable(attachedDatabase, alias);
  }
}

class CheckpointRecord extends DataClass
    implements Insertable<CheckpointRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String? eventId;
  final int sequence;
  final Uint8List snapshotData;
  final DateTime createdAt;
  const CheckpointRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    this.eventId,
    required this.sequence,
    required this.snapshotData,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    map['sequence'] = Variable<int>(sequence);
    map['snapshot_data'] = Variable<Uint8List>(snapshotData);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CheckpointRecordsCompanion toCompanion(bool nullToAbsent) {
    return CheckpointRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      sequence: Value(sequence),
      snapshotData: Value(snapshotData),
      createdAt: Value(createdAt),
    );
  }

  factory CheckpointRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckpointRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      snapshotData: serializer.fromJson<Uint8List>(json['snapshotData']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'eventId': serializer.toJson<String?>(eventId),
      'sequence': serializer.toJson<int>(sequence),
      'snapshotData': serializer.toJson<Uint8List>(snapshotData),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CheckpointRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    Value<String?> eventId = const Value.absent(),
    int? sequence,
    Uint8List? snapshotData,
    DateTime? createdAt,
  }) => CheckpointRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    eventId: eventId.present ? eventId.value : this.eventId,
    sequence: sequence ?? this.sequence,
    snapshotData: snapshotData ?? this.snapshotData,
    createdAt: createdAt ?? this.createdAt,
  );
  CheckpointRecord copyWithCompanion(CheckpointRecordsCompanion data) {
    return CheckpointRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      snapshotData: data.snapshotData.present
          ? data.snapshotData.value
          : this.snapshotData,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckpointRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('eventId: $eventId, ')
          ..write('sequence: $sequence, ')
          ..write('snapshotData: $snapshotData, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    eventId,
    sequence,
    $driftBlobEquality.hash(snapshotData),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckpointRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.eventId == this.eventId &&
          other.sequence == this.sequence &&
          $driftBlobEquality.equals(other.snapshotData, this.snapshotData) &&
          other.createdAt == this.createdAt);
}

class CheckpointRecordsCompanion extends UpdateCompanion<CheckpointRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String?> eventId;
  final Value<int> sequence;
  final Value<Uint8List> snapshotData;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CheckpointRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.snapshotData = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckpointRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    this.eventId = const Value.absent(),
    required int sequence,
    required Uint8List snapshotData,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       sequence = Value(sequence),
       snapshotData = Value(snapshotData),
       createdAt = Value(createdAt);
  static Insertable<CheckpointRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? eventId,
    Expression<int>? sequence,
    Expression<Uint8List>? snapshotData,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (eventId != null) 'event_id': eventId,
      if (sequence != null) 'sequence': sequence,
      if (snapshotData != null) 'snapshot_data': snapshotData,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckpointRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String?>? eventId,
    Value<int>? sequence,
    Value<Uint8List>? snapshotData,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CheckpointRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      eventId: eventId ?? this.eventId,
      sequence: sequence ?? this.sequence,
      snapshotData: snapshotData ?? this.snapshotData,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (snapshotData.present) {
      map['snapshot_data'] = Variable<Uint8List>(snapshotData.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckpointRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('eventId: $eventId, ')
          ..write('sequence: $sequence, ')
          ..write('snapshotData: $snapshotData, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModelPriceRecordsTable extends ModelPriceRecords
    with TableInfo<$ModelPriceRecordsTable, ModelPriceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelPriceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerProfileIdMeta = const VerificationMeta(
    'providerProfileId',
  );
  @override
  late final GeneratedColumn<String> providerProfileId =
      GeneratedColumn<String>(
        'provider_profile_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputUsdPerMillionMeta =
      const VerificationMeta('inputUsdPerMillion');
  @override
  late final GeneratedColumn<double> inputUsdPerMillion =
      GeneratedColumn<double>(
        'input_usd_per_million',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _outputUsdPerMillionMeta =
      const VerificationMeta('outputUsdPerMillion');
  @override
  late final GeneratedColumn<double> outputUsdPerMillion =
      GeneratedColumn<double>(
        'output_usd_per_million',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceLabelMeta = const VerificationMeta(
    'sourceLabel',
  );
  @override
  late final GeneratedColumn<String> sourceLabel = GeneratedColumn<String>(
    'source_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    providerProfileId,
    model,
    inputUsdPerMillion,
    outputUsdPerMillion,
    sourceLabel,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_price_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelPriceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('provider_profile_id')) {
      context.handle(
        _providerProfileIdMeta,
        providerProfileId.isAcceptableOrUnknown(
          data['provider_profile_id']!,
          _providerProfileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerProfileIdMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('input_usd_per_million')) {
      context.handle(
        _inputUsdPerMillionMeta,
        inputUsdPerMillion.isAcceptableOrUnknown(
          data['input_usd_per_million']!,
          _inputUsdPerMillionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputUsdPerMillionMeta);
    }
    if (data.containsKey('output_usd_per_million')) {
      context.handle(
        _outputUsdPerMillionMeta,
        outputUsdPerMillion.isAcceptableOrUnknown(
          data['output_usd_per_million']!,
          _outputUsdPerMillionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outputUsdPerMillionMeta);
    }
    if (data.containsKey('source_label')) {
      context.handle(
        _sourceLabelMeta,
        sourceLabel.isAcceptableOrUnknown(
          data['source_label']!,
          _sourceLabelMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {providerProfileId, model},
  ];
  @override
  ModelPriceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelPriceRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      providerProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_profile_id'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      inputUsdPerMillion: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}input_usd_per_million'],
      )!,
      outputUsdPerMillion: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}output_usd_per_million'],
      )!,
      sourceLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_label'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ModelPriceRecordsTable createAlias(String alias) {
    return $ModelPriceRecordsTable(attachedDatabase, alias);
  }
}

class ModelPriceRecord extends DataClass
    implements Insertable<ModelPriceRecord> {
  final String id;
  final String providerProfileId;
  final String model;
  final double inputUsdPerMillion;
  final double outputUsdPerMillion;
  final String sourceLabel;
  final DateTime updatedAt;
  const ModelPriceRecord({
    required this.id,
    required this.providerProfileId,
    required this.model,
    required this.inputUsdPerMillion,
    required this.outputUsdPerMillion,
    required this.sourceLabel,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['provider_profile_id'] = Variable<String>(providerProfileId);
    map['model'] = Variable<String>(model);
    map['input_usd_per_million'] = Variable<double>(inputUsdPerMillion);
    map['output_usd_per_million'] = Variable<double>(outputUsdPerMillion);
    map['source_label'] = Variable<String>(sourceLabel);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ModelPriceRecordsCompanion toCompanion(bool nullToAbsent) {
    return ModelPriceRecordsCompanion(
      id: Value(id),
      providerProfileId: Value(providerProfileId),
      model: Value(model),
      inputUsdPerMillion: Value(inputUsdPerMillion),
      outputUsdPerMillion: Value(outputUsdPerMillion),
      sourceLabel: Value(sourceLabel),
      updatedAt: Value(updatedAt),
    );
  }

  factory ModelPriceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelPriceRecord(
      id: serializer.fromJson<String>(json['id']),
      providerProfileId: serializer.fromJson<String>(json['providerProfileId']),
      model: serializer.fromJson<String>(json['model']),
      inputUsdPerMillion: serializer.fromJson<double>(
        json['inputUsdPerMillion'],
      ),
      outputUsdPerMillion: serializer.fromJson<double>(
        json['outputUsdPerMillion'],
      ),
      sourceLabel: serializer.fromJson<String>(json['sourceLabel']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'providerProfileId': serializer.toJson<String>(providerProfileId),
      'model': serializer.toJson<String>(model),
      'inputUsdPerMillion': serializer.toJson<double>(inputUsdPerMillion),
      'outputUsdPerMillion': serializer.toJson<double>(outputUsdPerMillion),
      'sourceLabel': serializer.toJson<String>(sourceLabel),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ModelPriceRecord copyWith({
    String? id,
    String? providerProfileId,
    String? model,
    double? inputUsdPerMillion,
    double? outputUsdPerMillion,
    String? sourceLabel,
    DateTime? updatedAt,
  }) => ModelPriceRecord(
    id: id ?? this.id,
    providerProfileId: providerProfileId ?? this.providerProfileId,
    model: model ?? this.model,
    inputUsdPerMillion: inputUsdPerMillion ?? this.inputUsdPerMillion,
    outputUsdPerMillion: outputUsdPerMillion ?? this.outputUsdPerMillion,
    sourceLabel: sourceLabel ?? this.sourceLabel,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ModelPriceRecord copyWithCompanion(ModelPriceRecordsCompanion data) {
    return ModelPriceRecord(
      id: data.id.present ? data.id.value : this.id,
      providerProfileId: data.providerProfileId.present
          ? data.providerProfileId.value
          : this.providerProfileId,
      model: data.model.present ? data.model.value : this.model,
      inputUsdPerMillion: data.inputUsdPerMillion.present
          ? data.inputUsdPerMillion.value
          : this.inputUsdPerMillion,
      outputUsdPerMillion: data.outputUsdPerMillion.present
          ? data.outputUsdPerMillion.value
          : this.outputUsdPerMillion,
      sourceLabel: data.sourceLabel.present
          ? data.sourceLabel.value
          : this.sourceLabel,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelPriceRecord(')
          ..write('id: $id, ')
          ..write('providerProfileId: $providerProfileId, ')
          ..write('model: $model, ')
          ..write('inputUsdPerMillion: $inputUsdPerMillion, ')
          ..write('outputUsdPerMillion: $outputUsdPerMillion, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    providerProfileId,
    model,
    inputUsdPerMillion,
    outputUsdPerMillion,
    sourceLabel,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelPriceRecord &&
          other.id == this.id &&
          other.providerProfileId == this.providerProfileId &&
          other.model == this.model &&
          other.inputUsdPerMillion == this.inputUsdPerMillion &&
          other.outputUsdPerMillion == this.outputUsdPerMillion &&
          other.sourceLabel == this.sourceLabel &&
          other.updatedAt == this.updatedAt);
}

class ModelPriceRecordsCompanion extends UpdateCompanion<ModelPriceRecord> {
  final Value<String> id;
  final Value<String> providerProfileId;
  final Value<String> model;
  final Value<double> inputUsdPerMillion;
  final Value<double> outputUsdPerMillion;
  final Value<String> sourceLabel;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ModelPriceRecordsCompanion({
    this.id = const Value.absent(),
    this.providerProfileId = const Value.absent(),
    this.model = const Value.absent(),
    this.inputUsdPerMillion = const Value.absent(),
    this.outputUsdPerMillion = const Value.absent(),
    this.sourceLabel = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelPriceRecordsCompanion.insert({
    required String id,
    required String providerProfileId,
    required String model,
    required double inputUsdPerMillion,
    required double outputUsdPerMillion,
    this.sourceLabel = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       providerProfileId = Value(providerProfileId),
       model = Value(model),
       inputUsdPerMillion = Value(inputUsdPerMillion),
       outputUsdPerMillion = Value(outputUsdPerMillion),
       updatedAt = Value(updatedAt);
  static Insertable<ModelPriceRecord> custom({
    Expression<String>? id,
    Expression<String>? providerProfileId,
    Expression<String>? model,
    Expression<double>? inputUsdPerMillion,
    Expression<double>? outputUsdPerMillion,
    Expression<String>? sourceLabel,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (providerProfileId != null) 'provider_profile_id': providerProfileId,
      if (model != null) 'model': model,
      if (inputUsdPerMillion != null)
        'input_usd_per_million': inputUsdPerMillion,
      if (outputUsdPerMillion != null)
        'output_usd_per_million': outputUsdPerMillion,
      if (sourceLabel != null) 'source_label': sourceLabel,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelPriceRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? providerProfileId,
    Value<String>? model,
    Value<double>? inputUsdPerMillion,
    Value<double>? outputUsdPerMillion,
    Value<String>? sourceLabel,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ModelPriceRecordsCompanion(
      id: id ?? this.id,
      providerProfileId: providerProfileId ?? this.providerProfileId,
      model: model ?? this.model,
      inputUsdPerMillion: inputUsdPerMillion ?? this.inputUsdPerMillion,
      outputUsdPerMillion: outputUsdPerMillion ?? this.outputUsdPerMillion,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (providerProfileId.present) {
      map['provider_profile_id'] = Variable<String>(providerProfileId.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (inputUsdPerMillion.present) {
      map['input_usd_per_million'] = Variable<double>(inputUsdPerMillion.value);
    }
    if (outputUsdPerMillion.present) {
      map['output_usd_per_million'] = Variable<double>(
        outputUsdPerMillion.value,
      );
    }
    if (sourceLabel.present) {
      map['source_label'] = Variable<String>(sourceLabel.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelPriceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('providerProfileId: $providerProfileId, ')
          ..write('model: $model, ')
          ..write('inputUsdPerMillion: $inputUsdPerMillion, ')
          ..write('outputUsdPerMillion: $outputUsdPerMillion, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AutoRunRecordsTable extends AutoRunRecords
    with TableInfo<$AutoRunRecordsTable, AutoRunRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutoRunRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _simulationRunIdMeta = const VerificationMeta(
    'simulationRunId',
  );
  @override
  late final GeneratedColumn<String> simulationRunId = GeneratedColumn<String>(
    'simulation_run_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<String> scale = GeneratedColumn<String>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopReasonMeta = const VerificationMeta(
    'stopReason',
  );
  @override
  late final GeneratedColumn<String> stopReason = GeneratedColumn<String>(
    'stop_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _maxStepsMeta = const VerificationMeta(
    'maxSteps',
  );
  @override
  late final GeneratedColumn<int> maxSteps = GeneratedColumn<int>(
    'max_steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxTokensMeta = const VerificationMeta(
    'maxTokens',
  );
  @override
  late final GeneratedColumn<int> maxTokens = GeneratedColumn<int>(
    'max_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxCostMicrousdMeta = const VerificationMeta(
    'maxCostMicrousd',
  );
  @override
  late final GeneratedColumn<int> maxCostMicrousd = GeneratedColumn<int>(
    'max_cost_microusd',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxConcurrentMeta = const VerificationMeta(
    'maxConcurrent',
  );
  @override
  late final GeneratedColumn<int> maxConcurrent = GeneratedColumn<int>(
    'max_concurrent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedStepsMeta = const VerificationMeta(
    'completedSteps',
  );
  @override
  late final GeneratedColumn<int> completedSteps = GeneratedColumn<int>(
    'completed_steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _inputTokensMeta = const VerificationMeta(
    'inputTokens',
  );
  @override
  late final GeneratedColumn<int> inputTokens = GeneratedColumn<int>(
    'input_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _outputTokensMeta = const VerificationMeta(
    'outputTokens',
  );
  @override
  late final GeneratedColumn<int> outputTokens = GeneratedColumn<int>(
    'output_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalTokensMeta = const VerificationMeta(
    'totalTokens',
  );
  @override
  late final GeneratedColumn<int> totalTokens = GeneratedColumn<int>(
    'total_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _costMicrousdMeta = const VerificationMeta(
    'costMicrousd',
  );
  @override
  late final GeneratedColumn<int> costMicrousd = GeneratedColumn<int>(
    'cost_microusd',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unknownCostCountMeta = const VerificationMeta(
    'unknownCostCount',
  );
  @override
  late final GeneratedColumn<int> unknownCostCount = GeneratedColumn<int>(
    'unknown_cost_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    simulationRunId,
    scale,
    status,
    stopReason,
    detail,
    maxSteps,
    maxTokens,
    maxCostMicrousd,
    maxConcurrent,
    completedSteps,
    inputTokens,
    outputTokens,
    totalTokens,
    costMicrousd,
    unknownCostCount,
    createdAt,
    updatedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auto_run_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutoRunRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('simulation_run_id')) {
      context.handle(
        _simulationRunIdMeta,
        simulationRunId.isAcceptableOrUnknown(
          data['simulation_run_id']!,
          _simulationRunIdMeta,
        ),
      );
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    } else if (isInserting) {
      context.missing(_scaleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('stop_reason')) {
      context.handle(
        _stopReasonMeta,
        stopReason.isAcceptableOrUnknown(data['stop_reason']!, _stopReasonMeta),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('max_steps')) {
      context.handle(
        _maxStepsMeta,
        maxSteps.isAcceptableOrUnknown(data['max_steps']!, _maxStepsMeta),
      );
    } else if (isInserting) {
      context.missing(_maxStepsMeta);
    }
    if (data.containsKey('max_tokens')) {
      context.handle(
        _maxTokensMeta,
        maxTokens.isAcceptableOrUnknown(data['max_tokens']!, _maxTokensMeta),
      );
    } else if (isInserting) {
      context.missing(_maxTokensMeta);
    }
    if (data.containsKey('max_cost_microusd')) {
      context.handle(
        _maxCostMicrousdMeta,
        maxCostMicrousd.isAcceptableOrUnknown(
          data['max_cost_microusd']!,
          _maxCostMicrousdMeta,
        ),
      );
    }
    if (data.containsKey('max_concurrent')) {
      context.handle(
        _maxConcurrentMeta,
        maxConcurrent.isAcceptableOrUnknown(
          data['max_concurrent']!,
          _maxConcurrentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maxConcurrentMeta);
    }
    if (data.containsKey('completed_steps')) {
      context.handle(
        _completedStepsMeta,
        completedSteps.isAcceptableOrUnknown(
          data['completed_steps']!,
          _completedStepsMeta,
        ),
      );
    }
    if (data.containsKey('input_tokens')) {
      context.handle(
        _inputTokensMeta,
        inputTokens.isAcceptableOrUnknown(
          data['input_tokens']!,
          _inputTokensMeta,
        ),
      );
    }
    if (data.containsKey('output_tokens')) {
      context.handle(
        _outputTokensMeta,
        outputTokens.isAcceptableOrUnknown(
          data['output_tokens']!,
          _outputTokensMeta,
        ),
      );
    }
    if (data.containsKey('total_tokens')) {
      context.handle(
        _totalTokensMeta,
        totalTokens.isAcceptableOrUnknown(
          data['total_tokens']!,
          _totalTokensMeta,
        ),
      );
    }
    if (data.containsKey('cost_microusd')) {
      context.handle(
        _costMicrousdMeta,
        costMicrousd.isAcceptableOrUnknown(
          data['cost_microusd']!,
          _costMicrousdMeta,
        ),
      );
    }
    if (data.containsKey('unknown_cost_count')) {
      context.handle(
        _unknownCostCountMeta,
        unknownCostCount.isAcceptableOrUnknown(
          data['unknown_cost_count']!,
          _unknownCostCountMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AutoRunRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutoRunRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      simulationRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}simulation_run_id'],
      ),
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scale'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      stopReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_reason'],
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      maxSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_steps'],
      )!,
      maxTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_tokens'],
      )!,
      maxCostMicrousd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_cost_microusd'],
      ),
      maxConcurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_concurrent'],
      )!,
      completedSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_steps'],
      )!,
      inputTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}input_tokens'],
      )!,
      outputTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}output_tokens'],
      )!,
      totalTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_tokens'],
      )!,
      costMicrousd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_microusd'],
      )!,
      unknownCostCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unknown_cost_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $AutoRunRecordsTable createAlias(String alias) {
    return $AutoRunRecordsTable(attachedDatabase, alias);
  }
}

class AutoRunRecord extends DataClass implements Insertable<AutoRunRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String? simulationRunId;
  final String scale;
  final String status;
  final String? stopReason;
  final String detail;
  final int maxSteps;
  final int maxTokens;
  final int? maxCostMicrousd;
  final int maxConcurrent;
  final int completedSteps;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;
  final int costMicrousd;
  final int unknownCostCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  const AutoRunRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    this.simulationRunId,
    required this.scale,
    required this.status,
    this.stopReason,
    required this.detail,
    required this.maxSteps,
    required this.maxTokens,
    this.maxCostMicrousd,
    required this.maxConcurrent,
    required this.completedSteps,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
    required this.costMicrousd,
    required this.unknownCostCount,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    if (!nullToAbsent || simulationRunId != null) {
      map['simulation_run_id'] = Variable<String>(simulationRunId);
    }
    map['scale'] = Variable<String>(scale);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || stopReason != null) {
      map['stop_reason'] = Variable<String>(stopReason);
    }
    map['detail'] = Variable<String>(detail);
    map['max_steps'] = Variable<int>(maxSteps);
    map['max_tokens'] = Variable<int>(maxTokens);
    if (!nullToAbsent || maxCostMicrousd != null) {
      map['max_cost_microusd'] = Variable<int>(maxCostMicrousd);
    }
    map['max_concurrent'] = Variable<int>(maxConcurrent);
    map['completed_steps'] = Variable<int>(completedSteps);
    map['input_tokens'] = Variable<int>(inputTokens);
    map['output_tokens'] = Variable<int>(outputTokens);
    map['total_tokens'] = Variable<int>(totalTokens);
    map['cost_microusd'] = Variable<int>(costMicrousd);
    map['unknown_cost_count'] = Variable<int>(unknownCostCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  AutoRunRecordsCompanion toCompanion(bool nullToAbsent) {
    return AutoRunRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      simulationRunId: simulationRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(simulationRunId),
      scale: Value(scale),
      status: Value(status),
      stopReason: stopReason == null && nullToAbsent
          ? const Value.absent()
          : Value(stopReason),
      detail: Value(detail),
      maxSteps: Value(maxSteps),
      maxTokens: Value(maxTokens),
      maxCostMicrousd: maxCostMicrousd == null && nullToAbsent
          ? const Value.absent()
          : Value(maxCostMicrousd),
      maxConcurrent: Value(maxConcurrent),
      completedSteps: Value(completedSteps),
      inputTokens: Value(inputTokens),
      outputTokens: Value(outputTokens),
      totalTokens: Value(totalTokens),
      costMicrousd: Value(costMicrousd),
      unknownCostCount: Value(unknownCostCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory AutoRunRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutoRunRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      simulationRunId: serializer.fromJson<String?>(json['simulationRunId']),
      scale: serializer.fromJson<String>(json['scale']),
      status: serializer.fromJson<String>(json['status']),
      stopReason: serializer.fromJson<String?>(json['stopReason']),
      detail: serializer.fromJson<String>(json['detail']),
      maxSteps: serializer.fromJson<int>(json['maxSteps']),
      maxTokens: serializer.fromJson<int>(json['maxTokens']),
      maxCostMicrousd: serializer.fromJson<int?>(json['maxCostMicrousd']),
      maxConcurrent: serializer.fromJson<int>(json['maxConcurrent']),
      completedSteps: serializer.fromJson<int>(json['completedSteps']),
      inputTokens: serializer.fromJson<int>(json['inputTokens']),
      outputTokens: serializer.fromJson<int>(json['outputTokens']),
      totalTokens: serializer.fromJson<int>(json['totalTokens']),
      costMicrousd: serializer.fromJson<int>(json['costMicrousd']),
      unknownCostCount: serializer.fromJson<int>(json['unknownCostCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'simulationRunId': serializer.toJson<String?>(simulationRunId),
      'scale': serializer.toJson<String>(scale),
      'status': serializer.toJson<String>(status),
      'stopReason': serializer.toJson<String?>(stopReason),
      'detail': serializer.toJson<String>(detail),
      'maxSteps': serializer.toJson<int>(maxSteps),
      'maxTokens': serializer.toJson<int>(maxTokens),
      'maxCostMicrousd': serializer.toJson<int?>(maxCostMicrousd),
      'maxConcurrent': serializer.toJson<int>(maxConcurrent),
      'completedSteps': serializer.toJson<int>(completedSteps),
      'inputTokens': serializer.toJson<int>(inputTokens),
      'outputTokens': serializer.toJson<int>(outputTokens),
      'totalTokens': serializer.toJson<int>(totalTokens),
      'costMicrousd': serializer.toJson<int>(costMicrousd),
      'unknownCostCount': serializer.toJson<int>(unknownCostCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  AutoRunRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    Value<String?> simulationRunId = const Value.absent(),
    String? scale,
    String? status,
    Value<String?> stopReason = const Value.absent(),
    String? detail,
    int? maxSteps,
    int? maxTokens,
    Value<int?> maxCostMicrousd = const Value.absent(),
    int? maxConcurrent,
    int? completedSteps,
    int? inputTokens,
    int? outputTokens,
    int? totalTokens,
    int? costMicrousd,
    int? unknownCostCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => AutoRunRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    simulationRunId: simulationRunId.present
        ? simulationRunId.value
        : this.simulationRunId,
    scale: scale ?? this.scale,
    status: status ?? this.status,
    stopReason: stopReason.present ? stopReason.value : this.stopReason,
    detail: detail ?? this.detail,
    maxSteps: maxSteps ?? this.maxSteps,
    maxTokens: maxTokens ?? this.maxTokens,
    maxCostMicrousd: maxCostMicrousd.present
        ? maxCostMicrousd.value
        : this.maxCostMicrousd,
    maxConcurrent: maxConcurrent ?? this.maxConcurrent,
    completedSteps: completedSteps ?? this.completedSteps,
    inputTokens: inputTokens ?? this.inputTokens,
    outputTokens: outputTokens ?? this.outputTokens,
    totalTokens: totalTokens ?? this.totalTokens,
    costMicrousd: costMicrousd ?? this.costMicrousd,
    unknownCostCount: unknownCostCount ?? this.unknownCostCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  AutoRunRecord copyWithCompanion(AutoRunRecordsCompanion data) {
    return AutoRunRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      simulationRunId: data.simulationRunId.present
          ? data.simulationRunId.value
          : this.simulationRunId,
      scale: data.scale.present ? data.scale.value : this.scale,
      status: data.status.present ? data.status.value : this.status,
      stopReason: data.stopReason.present
          ? data.stopReason.value
          : this.stopReason,
      detail: data.detail.present ? data.detail.value : this.detail,
      maxSteps: data.maxSteps.present ? data.maxSteps.value : this.maxSteps,
      maxTokens: data.maxTokens.present ? data.maxTokens.value : this.maxTokens,
      maxCostMicrousd: data.maxCostMicrousd.present
          ? data.maxCostMicrousd.value
          : this.maxCostMicrousd,
      maxConcurrent: data.maxConcurrent.present
          ? data.maxConcurrent.value
          : this.maxConcurrent,
      completedSteps: data.completedSteps.present
          ? data.completedSteps.value
          : this.completedSteps,
      inputTokens: data.inputTokens.present
          ? data.inputTokens.value
          : this.inputTokens,
      outputTokens: data.outputTokens.present
          ? data.outputTokens.value
          : this.outputTokens,
      totalTokens: data.totalTokens.present
          ? data.totalTokens.value
          : this.totalTokens,
      costMicrousd: data.costMicrousd.present
          ? data.costMicrousd.value
          : this.costMicrousd,
      unknownCostCount: data.unknownCostCount.present
          ? data.unknownCostCount.value
          : this.unknownCostCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutoRunRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('scale: $scale, ')
          ..write('status: $status, ')
          ..write('stopReason: $stopReason, ')
          ..write('detail: $detail, ')
          ..write('maxSteps: $maxSteps, ')
          ..write('maxTokens: $maxTokens, ')
          ..write('maxCostMicrousd: $maxCostMicrousd, ')
          ..write('maxConcurrent: $maxConcurrent, ')
          ..write('completedSteps: $completedSteps, ')
          ..write('inputTokens: $inputTokens, ')
          ..write('outputTokens: $outputTokens, ')
          ..write('totalTokens: $totalTokens, ')
          ..write('costMicrousd: $costMicrousd, ')
          ..write('unknownCostCount: $unknownCostCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    projectId,
    branchId,
    simulationRunId,
    scale,
    status,
    stopReason,
    detail,
    maxSteps,
    maxTokens,
    maxCostMicrousd,
    maxConcurrent,
    completedSteps,
    inputTokens,
    outputTokens,
    totalTokens,
    costMicrousd,
    unknownCostCount,
    createdAt,
    updatedAt,
    completedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutoRunRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.simulationRunId == this.simulationRunId &&
          other.scale == this.scale &&
          other.status == this.status &&
          other.stopReason == this.stopReason &&
          other.detail == this.detail &&
          other.maxSteps == this.maxSteps &&
          other.maxTokens == this.maxTokens &&
          other.maxCostMicrousd == this.maxCostMicrousd &&
          other.maxConcurrent == this.maxConcurrent &&
          other.completedSteps == this.completedSteps &&
          other.inputTokens == this.inputTokens &&
          other.outputTokens == this.outputTokens &&
          other.totalTokens == this.totalTokens &&
          other.costMicrousd == this.costMicrousd &&
          other.unknownCostCount == this.unknownCostCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt);
}

class AutoRunRecordsCompanion extends UpdateCompanion<AutoRunRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String?> simulationRunId;
  final Value<String> scale;
  final Value<String> status;
  final Value<String?> stopReason;
  final Value<String> detail;
  final Value<int> maxSteps;
  final Value<int> maxTokens;
  final Value<int?> maxCostMicrousd;
  final Value<int> maxConcurrent;
  final Value<int> completedSteps;
  final Value<int> inputTokens;
  final Value<int> outputTokens;
  final Value<int> totalTokens;
  final Value<int> costMicrousd;
  final Value<int> unknownCostCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const AutoRunRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.simulationRunId = const Value.absent(),
    this.scale = const Value.absent(),
    this.status = const Value.absent(),
    this.stopReason = const Value.absent(),
    this.detail = const Value.absent(),
    this.maxSteps = const Value.absent(),
    this.maxTokens = const Value.absent(),
    this.maxCostMicrousd = const Value.absent(),
    this.maxConcurrent = const Value.absent(),
    this.completedSteps = const Value.absent(),
    this.inputTokens = const Value.absent(),
    this.outputTokens = const Value.absent(),
    this.totalTokens = const Value.absent(),
    this.costMicrousd = const Value.absent(),
    this.unknownCostCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AutoRunRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    this.simulationRunId = const Value.absent(),
    required String scale,
    required String status,
    this.stopReason = const Value.absent(),
    this.detail = const Value.absent(),
    required int maxSteps,
    required int maxTokens,
    this.maxCostMicrousd = const Value.absent(),
    required int maxConcurrent,
    this.completedSteps = const Value.absent(),
    this.inputTokens = const Value.absent(),
    this.outputTokens = const Value.absent(),
    this.totalTokens = const Value.absent(),
    this.costMicrousd = const Value.absent(),
    this.unknownCostCount = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       scale = Value(scale),
       status = Value(status),
       maxSteps = Value(maxSteps),
       maxTokens = Value(maxTokens),
       maxConcurrent = Value(maxConcurrent),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AutoRunRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? simulationRunId,
    Expression<String>? scale,
    Expression<String>? status,
    Expression<String>? stopReason,
    Expression<String>? detail,
    Expression<int>? maxSteps,
    Expression<int>? maxTokens,
    Expression<int>? maxCostMicrousd,
    Expression<int>? maxConcurrent,
    Expression<int>? completedSteps,
    Expression<int>? inputTokens,
    Expression<int>? outputTokens,
    Expression<int>? totalTokens,
    Expression<int>? costMicrousd,
    Expression<int>? unknownCostCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (simulationRunId != null) 'simulation_run_id': simulationRunId,
      if (scale != null) 'scale': scale,
      if (status != null) 'status': status,
      if (stopReason != null) 'stop_reason': stopReason,
      if (detail != null) 'detail': detail,
      if (maxSteps != null) 'max_steps': maxSteps,
      if (maxTokens != null) 'max_tokens': maxTokens,
      if (maxCostMicrousd != null) 'max_cost_microusd': maxCostMicrousd,
      if (maxConcurrent != null) 'max_concurrent': maxConcurrent,
      if (completedSteps != null) 'completed_steps': completedSteps,
      if (inputTokens != null) 'input_tokens': inputTokens,
      if (outputTokens != null) 'output_tokens': outputTokens,
      if (totalTokens != null) 'total_tokens': totalTokens,
      if (costMicrousd != null) 'cost_microusd': costMicrousd,
      if (unknownCostCount != null) 'unknown_cost_count': unknownCostCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AutoRunRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String?>? simulationRunId,
    Value<String>? scale,
    Value<String>? status,
    Value<String?>? stopReason,
    Value<String>? detail,
    Value<int>? maxSteps,
    Value<int>? maxTokens,
    Value<int?>? maxCostMicrousd,
    Value<int>? maxConcurrent,
    Value<int>? completedSteps,
    Value<int>? inputTokens,
    Value<int>? outputTokens,
    Value<int>? totalTokens,
    Value<int>? costMicrousd,
    Value<int>? unknownCostCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return AutoRunRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      simulationRunId: simulationRunId ?? this.simulationRunId,
      scale: scale ?? this.scale,
      status: status ?? this.status,
      stopReason: stopReason ?? this.stopReason,
      detail: detail ?? this.detail,
      maxSteps: maxSteps ?? this.maxSteps,
      maxTokens: maxTokens ?? this.maxTokens,
      maxCostMicrousd: maxCostMicrousd ?? this.maxCostMicrousd,
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
      completedSteps: completedSteps ?? this.completedSteps,
      inputTokens: inputTokens ?? this.inputTokens,
      outputTokens: outputTokens ?? this.outputTokens,
      totalTokens: totalTokens ?? this.totalTokens,
      costMicrousd: costMicrousd ?? this.costMicrousd,
      unknownCostCount: unknownCostCount ?? this.unknownCostCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (simulationRunId.present) {
      map['simulation_run_id'] = Variable<String>(simulationRunId.value);
    }
    if (scale.present) {
      map['scale'] = Variable<String>(scale.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (stopReason.present) {
      map['stop_reason'] = Variable<String>(stopReason.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (maxSteps.present) {
      map['max_steps'] = Variable<int>(maxSteps.value);
    }
    if (maxTokens.present) {
      map['max_tokens'] = Variable<int>(maxTokens.value);
    }
    if (maxCostMicrousd.present) {
      map['max_cost_microusd'] = Variable<int>(maxCostMicrousd.value);
    }
    if (maxConcurrent.present) {
      map['max_concurrent'] = Variable<int>(maxConcurrent.value);
    }
    if (completedSteps.present) {
      map['completed_steps'] = Variable<int>(completedSteps.value);
    }
    if (inputTokens.present) {
      map['input_tokens'] = Variable<int>(inputTokens.value);
    }
    if (outputTokens.present) {
      map['output_tokens'] = Variable<int>(outputTokens.value);
    }
    if (totalTokens.present) {
      map['total_tokens'] = Variable<int>(totalTokens.value);
    }
    if (costMicrousd.present) {
      map['cost_microusd'] = Variable<int>(costMicrousd.value);
    }
    if (unknownCostCount.present) {
      map['unknown_cost_count'] = Variable<int>(unknownCostCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutoRunRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('scale: $scale, ')
          ..write('status: $status, ')
          ..write('stopReason: $stopReason, ')
          ..write('detail: $detail, ')
          ..write('maxSteps: $maxSteps, ')
          ..write('maxTokens: $maxTokens, ')
          ..write('maxCostMicrousd: $maxCostMicrousd, ')
          ..write('maxConcurrent: $maxConcurrent, ')
          ..write('completedSteps: $completedSteps, ')
          ..write('inputTokens: $inputTokens, ')
          ..write('outputTokens: $outputTokens, ')
          ..write('totalTokens: $totalTokens, ')
          ..write('costMicrousd: $costMicrousd, ')
          ..write('unknownCostCount: $unknownCostCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModelUsageRecordsTable extends ModelUsageRecords
    with TableInfo<$ModelUsageRecordsTable, ModelUsageRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelUsageRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autoRunIdMeta = const VerificationMeta(
    'autoRunId',
  );
  @override
  late final GeneratedColumn<String> autoRunId = GeneratedColumn<String>(
    'auto_run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _simulationRunIdMeta = const VerificationMeta(
    'simulationRunId',
  );
  @override
  late final GeneratedColumn<String> simulationRunId = GeneratedColumn<String>(
    'simulation_run_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerProfileIdMeta = const VerificationMeta(
    'providerProfileId',
  );
  @override
  late final GeneratedColumn<String> providerProfileId =
      GeneratedColumn<String>(
        'provider_profile_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _providerKindMeta = const VerificationMeta(
    'providerKind',
  );
  @override
  late final GeneratedColumn<String> providerKind = GeneratedColumn<String>(
    'provider_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta(
    'requestId',
  );
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputTokensMeta = const VerificationMeta(
    'inputTokens',
  );
  @override
  late final GeneratedColumn<int> inputTokens = GeneratedColumn<int>(
    'input_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputTokensMeta = const VerificationMeta(
    'outputTokens',
  );
  @override
  late final GeneratedColumn<int> outputTokens = GeneratedColumn<int>(
    'output_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalTokensMeta = const VerificationMeta(
    'totalTokens',
  );
  @override
  late final GeneratedColumn<int> totalTokens = GeneratedColumn<int>(
    'total_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMicrousdMeta = const VerificationMeta(
    'costMicrousd',
  );
  @override
  late final GeneratedColumn<int> costMicrousd = GeneratedColumn<int>(
    'cost_microusd',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedMeta = const VerificationMeta(
    'estimated',
  );
  @override
  late final GeneratedColumn<bool> estimated = GeneratedColumn<bool>(
    'estimated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("estimated" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fallbackMeta = const VerificationMeta(
    'fallback',
  );
  @override
  late final GeneratedColumn<bool> fallback = GeneratedColumn<bool>(
    'fallback',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fallback" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _succeededMeta = const VerificationMeta(
    'succeeded',
  );
  @override
  late final GeneratedColumn<bool> succeeded = GeneratedColumn<bool>(
    'succeeded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("succeeded" IN (0, 1))',
    ),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    autoRunId,
    projectId,
    branchId,
    simulationRunId,
    providerProfileId,
    providerKind,
    model,
    requestId,
    inputTokens,
    outputTokens,
    totalTokens,
    costMicrousd,
    estimated,
    fallback,
    succeeded,
    outcome,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_usage_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelUsageRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('auto_run_id')) {
      context.handle(
        _autoRunIdMeta,
        autoRunId.isAcceptableOrUnknown(data['auto_run_id']!, _autoRunIdMeta),
      );
    } else if (isInserting) {
      context.missing(_autoRunIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('simulation_run_id')) {
      context.handle(
        _simulationRunIdMeta,
        simulationRunId.isAcceptableOrUnknown(
          data['simulation_run_id']!,
          _simulationRunIdMeta,
        ),
      );
    }
    if (data.containsKey('provider_profile_id')) {
      context.handle(
        _providerProfileIdMeta,
        providerProfileId.isAcceptableOrUnknown(
          data['provider_profile_id']!,
          _providerProfileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerProfileIdMeta);
    }
    if (data.containsKey('provider_kind')) {
      context.handle(
        _providerKindMeta,
        providerKind.isAcceptableOrUnknown(
          data['provider_kind']!,
          _providerKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerKindMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(
        _requestIdMeta,
        requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta),
      );
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('input_tokens')) {
      context.handle(
        _inputTokensMeta,
        inputTokens.isAcceptableOrUnknown(
          data['input_tokens']!,
          _inputTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputTokensMeta);
    }
    if (data.containsKey('output_tokens')) {
      context.handle(
        _outputTokensMeta,
        outputTokens.isAcceptableOrUnknown(
          data['output_tokens']!,
          _outputTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outputTokensMeta);
    }
    if (data.containsKey('total_tokens')) {
      context.handle(
        _totalTokensMeta,
        totalTokens.isAcceptableOrUnknown(
          data['total_tokens']!,
          _totalTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalTokensMeta);
    }
    if (data.containsKey('cost_microusd')) {
      context.handle(
        _costMicrousdMeta,
        costMicrousd.isAcceptableOrUnknown(
          data['cost_microusd']!,
          _costMicrousdMeta,
        ),
      );
    }
    if (data.containsKey('estimated')) {
      context.handle(
        _estimatedMeta,
        estimated.isAcceptableOrUnknown(data['estimated']!, _estimatedMeta),
      );
    } else if (isInserting) {
      context.missing(_estimatedMeta);
    }
    if (data.containsKey('fallback')) {
      context.handle(
        _fallbackMeta,
        fallback.isAcceptableOrUnknown(data['fallback']!, _fallbackMeta),
      );
    }
    if (data.containsKey('succeeded')) {
      context.handle(
        _succeededMeta,
        succeeded.isAcceptableOrUnknown(data['succeeded']!, _succeededMeta),
      );
    } else if (isInserting) {
      context.missing(_succeededMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelUsageRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelUsageRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      autoRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_run_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      simulationRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}simulation_run_id'],
      ),
      providerProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_profile_id'],
      )!,
      providerKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_kind'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      requestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_id'],
      )!,
      inputTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}input_tokens'],
      )!,
      outputTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}output_tokens'],
      )!,
      totalTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_tokens'],
      )!,
      costMicrousd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_microusd'],
      ),
      estimated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}estimated'],
      )!,
      fallback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fallback'],
      )!,
      succeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}succeeded'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ModelUsageRecordsTable createAlias(String alias) {
    return $ModelUsageRecordsTable(attachedDatabase, alias);
  }
}

class ModelUsageRecord extends DataClass
    implements Insertable<ModelUsageRecord> {
  final String id;
  final String autoRunId;
  final String projectId;
  final String branchId;
  final String? simulationRunId;
  final String providerProfileId;
  final String providerKind;
  final String model;
  final String requestId;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;
  final int? costMicrousd;
  final bool estimated;
  final bool fallback;
  final bool succeeded;
  final String outcome;
  final DateTime createdAt;
  const ModelUsageRecord({
    required this.id,
    required this.autoRunId,
    required this.projectId,
    required this.branchId,
    this.simulationRunId,
    required this.providerProfileId,
    required this.providerKind,
    required this.model,
    required this.requestId,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
    this.costMicrousd,
    required this.estimated,
    required this.fallback,
    required this.succeeded,
    required this.outcome,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['auto_run_id'] = Variable<String>(autoRunId);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    if (!nullToAbsent || simulationRunId != null) {
      map['simulation_run_id'] = Variable<String>(simulationRunId);
    }
    map['provider_profile_id'] = Variable<String>(providerProfileId);
    map['provider_kind'] = Variable<String>(providerKind);
    map['model'] = Variable<String>(model);
    map['request_id'] = Variable<String>(requestId);
    map['input_tokens'] = Variable<int>(inputTokens);
    map['output_tokens'] = Variable<int>(outputTokens);
    map['total_tokens'] = Variable<int>(totalTokens);
    if (!nullToAbsent || costMicrousd != null) {
      map['cost_microusd'] = Variable<int>(costMicrousd);
    }
    map['estimated'] = Variable<bool>(estimated);
    map['fallback'] = Variable<bool>(fallback);
    map['succeeded'] = Variable<bool>(succeeded);
    map['outcome'] = Variable<String>(outcome);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ModelUsageRecordsCompanion toCompanion(bool nullToAbsent) {
    return ModelUsageRecordsCompanion(
      id: Value(id),
      autoRunId: Value(autoRunId),
      projectId: Value(projectId),
      branchId: Value(branchId),
      simulationRunId: simulationRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(simulationRunId),
      providerProfileId: Value(providerProfileId),
      providerKind: Value(providerKind),
      model: Value(model),
      requestId: Value(requestId),
      inputTokens: Value(inputTokens),
      outputTokens: Value(outputTokens),
      totalTokens: Value(totalTokens),
      costMicrousd: costMicrousd == null && nullToAbsent
          ? const Value.absent()
          : Value(costMicrousd),
      estimated: Value(estimated),
      fallback: Value(fallback),
      succeeded: Value(succeeded),
      outcome: Value(outcome),
      createdAt: Value(createdAt),
    );
  }

  factory ModelUsageRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelUsageRecord(
      id: serializer.fromJson<String>(json['id']),
      autoRunId: serializer.fromJson<String>(json['autoRunId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      simulationRunId: serializer.fromJson<String?>(json['simulationRunId']),
      providerProfileId: serializer.fromJson<String>(json['providerProfileId']),
      providerKind: serializer.fromJson<String>(json['providerKind']),
      model: serializer.fromJson<String>(json['model']),
      requestId: serializer.fromJson<String>(json['requestId']),
      inputTokens: serializer.fromJson<int>(json['inputTokens']),
      outputTokens: serializer.fromJson<int>(json['outputTokens']),
      totalTokens: serializer.fromJson<int>(json['totalTokens']),
      costMicrousd: serializer.fromJson<int?>(json['costMicrousd']),
      estimated: serializer.fromJson<bool>(json['estimated']),
      fallback: serializer.fromJson<bool>(json['fallback']),
      succeeded: serializer.fromJson<bool>(json['succeeded']),
      outcome: serializer.fromJson<String>(json['outcome']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'autoRunId': serializer.toJson<String>(autoRunId),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'simulationRunId': serializer.toJson<String?>(simulationRunId),
      'providerProfileId': serializer.toJson<String>(providerProfileId),
      'providerKind': serializer.toJson<String>(providerKind),
      'model': serializer.toJson<String>(model),
      'requestId': serializer.toJson<String>(requestId),
      'inputTokens': serializer.toJson<int>(inputTokens),
      'outputTokens': serializer.toJson<int>(outputTokens),
      'totalTokens': serializer.toJson<int>(totalTokens),
      'costMicrousd': serializer.toJson<int?>(costMicrousd),
      'estimated': serializer.toJson<bool>(estimated),
      'fallback': serializer.toJson<bool>(fallback),
      'succeeded': serializer.toJson<bool>(succeeded),
      'outcome': serializer.toJson<String>(outcome),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ModelUsageRecord copyWith({
    String? id,
    String? autoRunId,
    String? projectId,
    String? branchId,
    Value<String?> simulationRunId = const Value.absent(),
    String? providerProfileId,
    String? providerKind,
    String? model,
    String? requestId,
    int? inputTokens,
    int? outputTokens,
    int? totalTokens,
    Value<int?> costMicrousd = const Value.absent(),
    bool? estimated,
    bool? fallback,
    bool? succeeded,
    String? outcome,
    DateTime? createdAt,
  }) => ModelUsageRecord(
    id: id ?? this.id,
    autoRunId: autoRunId ?? this.autoRunId,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    simulationRunId: simulationRunId.present
        ? simulationRunId.value
        : this.simulationRunId,
    providerProfileId: providerProfileId ?? this.providerProfileId,
    providerKind: providerKind ?? this.providerKind,
    model: model ?? this.model,
    requestId: requestId ?? this.requestId,
    inputTokens: inputTokens ?? this.inputTokens,
    outputTokens: outputTokens ?? this.outputTokens,
    totalTokens: totalTokens ?? this.totalTokens,
    costMicrousd: costMicrousd.present ? costMicrousd.value : this.costMicrousd,
    estimated: estimated ?? this.estimated,
    fallback: fallback ?? this.fallback,
    succeeded: succeeded ?? this.succeeded,
    outcome: outcome ?? this.outcome,
    createdAt: createdAt ?? this.createdAt,
  );
  ModelUsageRecord copyWithCompanion(ModelUsageRecordsCompanion data) {
    return ModelUsageRecord(
      id: data.id.present ? data.id.value : this.id,
      autoRunId: data.autoRunId.present ? data.autoRunId.value : this.autoRunId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      simulationRunId: data.simulationRunId.present
          ? data.simulationRunId.value
          : this.simulationRunId,
      providerProfileId: data.providerProfileId.present
          ? data.providerProfileId.value
          : this.providerProfileId,
      providerKind: data.providerKind.present
          ? data.providerKind.value
          : this.providerKind,
      model: data.model.present ? data.model.value : this.model,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      inputTokens: data.inputTokens.present
          ? data.inputTokens.value
          : this.inputTokens,
      outputTokens: data.outputTokens.present
          ? data.outputTokens.value
          : this.outputTokens,
      totalTokens: data.totalTokens.present
          ? data.totalTokens.value
          : this.totalTokens,
      costMicrousd: data.costMicrousd.present
          ? data.costMicrousd.value
          : this.costMicrousd,
      estimated: data.estimated.present ? data.estimated.value : this.estimated,
      fallback: data.fallback.present ? data.fallback.value : this.fallback,
      succeeded: data.succeeded.present ? data.succeeded.value : this.succeeded,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelUsageRecord(')
          ..write('id: $id, ')
          ..write('autoRunId: $autoRunId, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('providerProfileId: $providerProfileId, ')
          ..write('providerKind: $providerKind, ')
          ..write('model: $model, ')
          ..write('requestId: $requestId, ')
          ..write('inputTokens: $inputTokens, ')
          ..write('outputTokens: $outputTokens, ')
          ..write('totalTokens: $totalTokens, ')
          ..write('costMicrousd: $costMicrousd, ')
          ..write('estimated: $estimated, ')
          ..write('fallback: $fallback, ')
          ..write('succeeded: $succeeded, ')
          ..write('outcome: $outcome, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    autoRunId,
    projectId,
    branchId,
    simulationRunId,
    providerProfileId,
    providerKind,
    model,
    requestId,
    inputTokens,
    outputTokens,
    totalTokens,
    costMicrousd,
    estimated,
    fallback,
    succeeded,
    outcome,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelUsageRecord &&
          other.id == this.id &&
          other.autoRunId == this.autoRunId &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.simulationRunId == this.simulationRunId &&
          other.providerProfileId == this.providerProfileId &&
          other.providerKind == this.providerKind &&
          other.model == this.model &&
          other.requestId == this.requestId &&
          other.inputTokens == this.inputTokens &&
          other.outputTokens == this.outputTokens &&
          other.totalTokens == this.totalTokens &&
          other.costMicrousd == this.costMicrousd &&
          other.estimated == this.estimated &&
          other.fallback == this.fallback &&
          other.succeeded == this.succeeded &&
          other.outcome == this.outcome &&
          other.createdAt == this.createdAt);
}

class ModelUsageRecordsCompanion extends UpdateCompanion<ModelUsageRecord> {
  final Value<String> id;
  final Value<String> autoRunId;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String?> simulationRunId;
  final Value<String> providerProfileId;
  final Value<String> providerKind;
  final Value<String> model;
  final Value<String> requestId;
  final Value<int> inputTokens;
  final Value<int> outputTokens;
  final Value<int> totalTokens;
  final Value<int?> costMicrousd;
  final Value<bool> estimated;
  final Value<bool> fallback;
  final Value<bool> succeeded;
  final Value<String> outcome;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ModelUsageRecordsCompanion({
    this.id = const Value.absent(),
    this.autoRunId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.simulationRunId = const Value.absent(),
    this.providerProfileId = const Value.absent(),
    this.providerKind = const Value.absent(),
    this.model = const Value.absent(),
    this.requestId = const Value.absent(),
    this.inputTokens = const Value.absent(),
    this.outputTokens = const Value.absent(),
    this.totalTokens = const Value.absent(),
    this.costMicrousd = const Value.absent(),
    this.estimated = const Value.absent(),
    this.fallback = const Value.absent(),
    this.succeeded = const Value.absent(),
    this.outcome = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelUsageRecordsCompanion.insert({
    required String id,
    required String autoRunId,
    required String projectId,
    required String branchId,
    this.simulationRunId = const Value.absent(),
    required String providerProfileId,
    required String providerKind,
    required String model,
    required String requestId,
    required int inputTokens,
    required int outputTokens,
    required int totalTokens,
    this.costMicrousd = const Value.absent(),
    required bool estimated,
    this.fallback = const Value.absent(),
    required bool succeeded,
    required String outcome,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       autoRunId = Value(autoRunId),
       projectId = Value(projectId),
       branchId = Value(branchId),
       providerProfileId = Value(providerProfileId),
       providerKind = Value(providerKind),
       model = Value(model),
       requestId = Value(requestId),
       inputTokens = Value(inputTokens),
       outputTokens = Value(outputTokens),
       totalTokens = Value(totalTokens),
       estimated = Value(estimated),
       succeeded = Value(succeeded),
       outcome = Value(outcome),
       createdAt = Value(createdAt);
  static Insertable<ModelUsageRecord> custom({
    Expression<String>? id,
    Expression<String>? autoRunId,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? simulationRunId,
    Expression<String>? providerProfileId,
    Expression<String>? providerKind,
    Expression<String>? model,
    Expression<String>? requestId,
    Expression<int>? inputTokens,
    Expression<int>? outputTokens,
    Expression<int>? totalTokens,
    Expression<int>? costMicrousd,
    Expression<bool>? estimated,
    Expression<bool>? fallback,
    Expression<bool>? succeeded,
    Expression<String>? outcome,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (autoRunId != null) 'auto_run_id': autoRunId,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (simulationRunId != null) 'simulation_run_id': simulationRunId,
      if (providerProfileId != null) 'provider_profile_id': providerProfileId,
      if (providerKind != null) 'provider_kind': providerKind,
      if (model != null) 'model': model,
      if (requestId != null) 'request_id': requestId,
      if (inputTokens != null) 'input_tokens': inputTokens,
      if (outputTokens != null) 'output_tokens': outputTokens,
      if (totalTokens != null) 'total_tokens': totalTokens,
      if (costMicrousd != null) 'cost_microusd': costMicrousd,
      if (estimated != null) 'estimated': estimated,
      if (fallback != null) 'fallback': fallback,
      if (succeeded != null) 'succeeded': succeeded,
      if (outcome != null) 'outcome': outcome,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelUsageRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? autoRunId,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String?>? simulationRunId,
    Value<String>? providerProfileId,
    Value<String>? providerKind,
    Value<String>? model,
    Value<String>? requestId,
    Value<int>? inputTokens,
    Value<int>? outputTokens,
    Value<int>? totalTokens,
    Value<int?>? costMicrousd,
    Value<bool>? estimated,
    Value<bool>? fallback,
    Value<bool>? succeeded,
    Value<String>? outcome,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ModelUsageRecordsCompanion(
      id: id ?? this.id,
      autoRunId: autoRunId ?? this.autoRunId,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      simulationRunId: simulationRunId ?? this.simulationRunId,
      providerProfileId: providerProfileId ?? this.providerProfileId,
      providerKind: providerKind ?? this.providerKind,
      model: model ?? this.model,
      requestId: requestId ?? this.requestId,
      inputTokens: inputTokens ?? this.inputTokens,
      outputTokens: outputTokens ?? this.outputTokens,
      totalTokens: totalTokens ?? this.totalTokens,
      costMicrousd: costMicrousd ?? this.costMicrousd,
      estimated: estimated ?? this.estimated,
      fallback: fallback ?? this.fallback,
      succeeded: succeeded ?? this.succeeded,
      outcome: outcome ?? this.outcome,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (autoRunId.present) {
      map['auto_run_id'] = Variable<String>(autoRunId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (simulationRunId.present) {
      map['simulation_run_id'] = Variable<String>(simulationRunId.value);
    }
    if (providerProfileId.present) {
      map['provider_profile_id'] = Variable<String>(providerProfileId.value);
    }
    if (providerKind.present) {
      map['provider_kind'] = Variable<String>(providerKind.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (inputTokens.present) {
      map['input_tokens'] = Variable<int>(inputTokens.value);
    }
    if (outputTokens.present) {
      map['output_tokens'] = Variable<int>(outputTokens.value);
    }
    if (totalTokens.present) {
      map['total_tokens'] = Variable<int>(totalTokens.value);
    }
    if (costMicrousd.present) {
      map['cost_microusd'] = Variable<int>(costMicrousd.value);
    }
    if (estimated.present) {
      map['estimated'] = Variable<bool>(estimated.value);
    }
    if (fallback.present) {
      map['fallback'] = Variable<bool>(fallback.value);
    }
    if (succeeded.present) {
      map['succeeded'] = Variable<bool>(succeeded.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelUsageRecordsCompanion(')
          ..write('id: $id, ')
          ..write('autoRunId: $autoRunId, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('providerProfileId: $providerProfileId, ')
          ..write('providerKind: $providerKind, ')
          ..write('model: $model, ')
          ..write('requestId: $requestId, ')
          ..write('inputTokens: $inputTokens, ')
          ..write('outputTokens: $outputTokens, ')
          ..write('totalTokens: $totalTokens, ')
          ..write('costMicrousd: $costMicrousd, ')
          ..write('estimated: $estimated, ')
          ..write('fallback: $fallback, ')
          ..write('succeeded: $succeeded, ')
          ..write('outcome: $outcome, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArchiveImportRecordsTable extends ArchiveImportRecords
    with TableInfo<$ArchiveImportRecordsTable, ArchiveImportRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArchiveImportRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _archiveIdMeta = const VerificationMeta(
    'archiveId',
  );
  @override
  late final GeneratedColumn<String> archiveId = GeneratedColumn<String>(
    'archive_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [archiveId, projectId, importedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'archive_import_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArchiveImportRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('archive_id')) {
      context.handle(
        _archiveIdMeta,
        archiveId.isAcceptableOrUnknown(data['archive_id']!, _archiveIdMeta),
      );
    } else if (isInserting) {
      context.missing(_archiveIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {archiveId};
  @override
  ArchiveImportRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArchiveImportRecord(
      archiveId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archive_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
    );
  }

  @override
  $ArchiveImportRecordsTable createAlias(String alias) {
    return $ArchiveImportRecordsTable(attachedDatabase, alias);
  }
}

class ArchiveImportRecord extends DataClass
    implements Insertable<ArchiveImportRecord> {
  final String archiveId;
  final String projectId;
  final DateTime importedAt;
  const ArchiveImportRecord({
    required this.archiveId,
    required this.projectId,
    required this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['archive_id'] = Variable<String>(archiveId);
    map['project_id'] = Variable<String>(projectId);
    map['imported_at'] = Variable<DateTime>(importedAt);
    return map;
  }

  ArchiveImportRecordsCompanion toCompanion(bool nullToAbsent) {
    return ArchiveImportRecordsCompanion(
      archiveId: Value(archiveId),
      projectId: Value(projectId),
      importedAt: Value(importedAt),
    );
  }

  factory ArchiveImportRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArchiveImportRecord(
      archiveId: serializer.fromJson<String>(json['archiveId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'archiveId': serializer.toJson<String>(archiveId),
      'projectId': serializer.toJson<String>(projectId),
      'importedAt': serializer.toJson<DateTime>(importedAt),
    };
  }

  ArchiveImportRecord copyWith({
    String? archiveId,
    String? projectId,
    DateTime? importedAt,
  }) => ArchiveImportRecord(
    archiveId: archiveId ?? this.archiveId,
    projectId: projectId ?? this.projectId,
    importedAt: importedAt ?? this.importedAt,
  );
  ArchiveImportRecord copyWithCompanion(ArchiveImportRecordsCompanion data) {
    return ArchiveImportRecord(
      archiveId: data.archiveId.present ? data.archiveId.value : this.archiveId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArchiveImportRecord(')
          ..write('archiveId: $archiveId, ')
          ..write('projectId: $projectId, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(archiveId, projectId, importedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArchiveImportRecord &&
          other.archiveId == this.archiveId &&
          other.projectId == this.projectId &&
          other.importedAt == this.importedAt);
}

class ArchiveImportRecordsCompanion
    extends UpdateCompanion<ArchiveImportRecord> {
  final Value<String> archiveId;
  final Value<String> projectId;
  final Value<DateTime> importedAt;
  final Value<int> rowid;
  const ArchiveImportRecordsCompanion({
    this.archiveId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArchiveImportRecordsCompanion.insert({
    required String archiveId,
    required String projectId,
    required DateTime importedAt,
    this.rowid = const Value.absent(),
  }) : archiveId = Value(archiveId),
       projectId = Value(projectId),
       importedAt = Value(importedAt);
  static Insertable<ArchiveImportRecord> custom({
    Expression<String>? archiveId,
    Expression<String>? projectId,
    Expression<DateTime>? importedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (archiveId != null) 'archive_id': archiveId,
      if (projectId != null) 'project_id': projectId,
      if (importedAt != null) 'imported_at': importedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArchiveImportRecordsCompanion copyWith({
    Value<String>? archiveId,
    Value<String>? projectId,
    Value<DateTime>? importedAt,
    Value<int>? rowid,
  }) {
    return ArchiveImportRecordsCompanion(
      archiveId: archiveId ?? this.archiveId,
      projectId: projectId ?? this.projectId,
      importedAt: importedAt ?? this.importedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (archiveId.present) {
      map['archive_id'] = Variable<String>(archiveId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArchiveImportRecordsCompanion(')
          ..write('archiveId: $archiveId, ')
          ..write('projectId: $projectId, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SchemaMigrationRecordsTable extends SchemaMigrationRecords
    with TableInfo<$SchemaMigrationRecordsTable, SchemaMigrationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchemaMigrationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedAtMeta = const VerificationMeta(
    'appliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> appliedAt = GeneratedColumn<DateTime>(
    'applied_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [version, name, appliedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schema_migration_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchemaMigrationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('applied_at')) {
      context.handle(
        _appliedAtMeta,
        appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_appliedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version};
  @override
  SchemaMigrationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchemaMigrationRecord(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      appliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}applied_at'],
      )!,
    );
  }

  @override
  $SchemaMigrationRecordsTable createAlias(String alias) {
    return $SchemaMigrationRecordsTable(attachedDatabase, alias);
  }
}

class SchemaMigrationRecord extends DataClass
    implements Insertable<SchemaMigrationRecord> {
  final int version;
  final String name;
  final DateTime appliedAt;
  const SchemaMigrationRecord({
    required this.version,
    required this.name,
    required this.appliedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['name'] = Variable<String>(name);
    map['applied_at'] = Variable<DateTime>(appliedAt);
    return map;
  }

  SchemaMigrationRecordsCompanion toCompanion(bool nullToAbsent) {
    return SchemaMigrationRecordsCompanion(
      version: Value(version),
      name: Value(name),
      appliedAt: Value(appliedAt),
    );
  }

  factory SchemaMigrationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchemaMigrationRecord(
      version: serializer.fromJson<int>(json['version']),
      name: serializer.fromJson<String>(json['name']),
      appliedAt: serializer.fromJson<DateTime>(json['appliedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'name': serializer.toJson<String>(name),
      'appliedAt': serializer.toJson<DateTime>(appliedAt),
    };
  }

  SchemaMigrationRecord copyWith({
    int? version,
    String? name,
    DateTime? appliedAt,
  }) => SchemaMigrationRecord(
    version: version ?? this.version,
    name: name ?? this.name,
    appliedAt: appliedAt ?? this.appliedAt,
  );
  SchemaMigrationRecord copyWithCompanion(
    SchemaMigrationRecordsCompanion data,
  ) {
    return SchemaMigrationRecord(
      version: data.version.present ? data.version.value : this.version,
      name: data.name.present ? data.name.value : this.name,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchemaMigrationRecord(')
          ..write('version: $version, ')
          ..write('name: $name, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, name, appliedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchemaMigrationRecord &&
          other.version == this.version &&
          other.name == this.name &&
          other.appliedAt == this.appliedAt);
}

class SchemaMigrationRecordsCompanion
    extends UpdateCompanion<SchemaMigrationRecord> {
  final Value<int> version;
  final Value<String> name;
  final Value<DateTime> appliedAt;
  const SchemaMigrationRecordsCompanion({
    this.version = const Value.absent(),
    this.name = const Value.absent(),
    this.appliedAt = const Value.absent(),
  });
  SchemaMigrationRecordsCompanion.insert({
    this.version = const Value.absent(),
    required String name,
    required DateTime appliedAt,
  }) : name = Value(name),
       appliedAt = Value(appliedAt);
  static Insertable<SchemaMigrationRecord> custom({
    Expression<int>? version,
    Expression<String>? name,
    Expression<DateTime>? appliedAt,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (name != null) 'name': name,
      if (appliedAt != null) 'applied_at': appliedAt,
    });
  }

  SchemaMigrationRecordsCompanion copyWith({
    Value<int>? version,
    Value<String>? name,
    Value<DateTime>? appliedAt,
  }) {
    return SchemaMigrationRecordsCompanion(
      version: version ?? this.version,
      name: name ?? this.name,
      appliedAt: appliedAt ?? this.appliedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<DateTime>(appliedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchemaMigrationRecordsCompanion(')
          ..write('version: $version, ')
          ..write('name: $name, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }
}

class $AppPreferenceRecordsTable extends AppPreferenceRecords
    with TableInfo<$AppPreferenceRecordsTable, AppPreferenceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferenceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preference_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferenceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreferenceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferenceRecord(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppPreferenceRecordsTable createAlias(String alias) {
    return $AppPreferenceRecordsTable(attachedDatabase, alias);
  }
}

class AppPreferenceRecord extends DataClass
    implements Insertable<AppPreferenceRecord> {
  final String key;
  final String valueJson;
  final DateTime updatedAt;
  const AppPreferenceRecord({
    required this.key,
    required this.valueJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppPreferenceRecordsCompanion toCompanion(bool nullToAbsent) {
    return AppPreferenceRecordsCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppPreferenceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferenceRecord(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppPreferenceRecord copyWith({
    String? key,
    String? valueJson,
    DateTime? updatedAt,
  }) => AppPreferenceRecord(
    key: key ?? this.key,
    valueJson: valueJson ?? this.valueJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppPreferenceRecord copyWithCompanion(AppPreferenceRecordsCompanion data) {
    return AppPreferenceRecord(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceRecord(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreferenceRecord &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class AppPreferenceRecordsCompanion
    extends UpdateCompanion<AppPreferenceRecord> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppPreferenceRecordsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferenceRecordsCompanion.insert({
    required String key,
    required String valueJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson),
       updatedAt = Value(updatedAt);
  static Insertable<AppPreferenceRecord> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferenceRecordsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppPreferenceRecordsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceRecordsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectPresentationRecordsTable extends ProjectPresentationRecords
    with
        TableInfo<$ProjectPresentationRecordsTable, ProjectPresentationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectPresentationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _followsGlobalMeta = const VerificationMeta(
    'followsGlobal',
  );
  @override
  late final GeneratedColumn<bool> followsGlobal = GeneratedColumn<bool>(
    'follows_global',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("follows_global" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _profileJsonMeta = const VerificationMeta(
    'profileJson',
  );
  @override
  late final GeneratedColumn<String> profileJson = GeneratedColumn<String>(
    'profile_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    projectId,
    followsGlobal,
    profileJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_presentation_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectPresentationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('follows_global')) {
      context.handle(
        _followsGlobalMeta,
        followsGlobal.isAcceptableOrUnknown(
          data['follows_global']!,
          _followsGlobalMeta,
        ),
      );
    }
    if (data.containsKey('profile_json')) {
      context.handle(
        _profileJsonMeta,
        profileJson.isAcceptableOrUnknown(
          data['profile_json']!,
          _profileJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {projectId};
  @override
  ProjectPresentationRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectPresentationRecord(
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      followsGlobal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}follows_global'],
      )!,
      profileJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProjectPresentationRecordsTable createAlias(String alias) {
    return $ProjectPresentationRecordsTable(attachedDatabase, alias);
  }
}

class ProjectPresentationRecord extends DataClass
    implements Insertable<ProjectPresentationRecord> {
  final String projectId;
  final bool followsGlobal;
  final String profileJson;
  final DateTime updatedAt;
  const ProjectPresentationRecord({
    required this.projectId,
    required this.followsGlobal,
    required this.profileJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project_id'] = Variable<String>(projectId);
    map['follows_global'] = Variable<bool>(followsGlobal);
    map['profile_json'] = Variable<String>(profileJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProjectPresentationRecordsCompanion toCompanion(bool nullToAbsent) {
    return ProjectPresentationRecordsCompanion(
      projectId: Value(projectId),
      followsGlobal: Value(followsGlobal),
      profileJson: Value(profileJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProjectPresentationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectPresentationRecord(
      projectId: serializer.fromJson<String>(json['projectId']),
      followsGlobal: serializer.fromJson<bool>(json['followsGlobal']),
      profileJson: serializer.fromJson<String>(json['profileJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'projectId': serializer.toJson<String>(projectId),
      'followsGlobal': serializer.toJson<bool>(followsGlobal),
      'profileJson': serializer.toJson<String>(profileJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProjectPresentationRecord copyWith({
    String? projectId,
    bool? followsGlobal,
    String? profileJson,
    DateTime? updatedAt,
  }) => ProjectPresentationRecord(
    projectId: projectId ?? this.projectId,
    followsGlobal: followsGlobal ?? this.followsGlobal,
    profileJson: profileJson ?? this.profileJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProjectPresentationRecord copyWithCompanion(
    ProjectPresentationRecordsCompanion data,
  ) {
    return ProjectPresentationRecord(
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      followsGlobal: data.followsGlobal.present
          ? data.followsGlobal.value
          : this.followsGlobal,
      profileJson: data.profileJson.present
          ? data.profileJson.value
          : this.profileJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectPresentationRecord(')
          ..write('projectId: $projectId, ')
          ..write('followsGlobal: $followsGlobal, ')
          ..write('profileJson: $profileJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(projectId, followsGlobal, profileJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectPresentationRecord &&
          other.projectId == this.projectId &&
          other.followsGlobal == this.followsGlobal &&
          other.profileJson == this.profileJson &&
          other.updatedAt == this.updatedAt);
}

class ProjectPresentationRecordsCompanion
    extends UpdateCompanion<ProjectPresentationRecord> {
  final Value<String> projectId;
  final Value<bool> followsGlobal;
  final Value<String> profileJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProjectPresentationRecordsCompanion({
    this.projectId = const Value.absent(),
    this.followsGlobal = const Value.absent(),
    this.profileJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectPresentationRecordsCompanion.insert({
    required String projectId,
    this.followsGlobal = const Value.absent(),
    this.profileJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : projectId = Value(projectId),
       updatedAt = Value(updatedAt);
  static Insertable<ProjectPresentationRecord> custom({
    Expression<String>? projectId,
    Expression<bool>? followsGlobal,
    Expression<String>? profileJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (projectId != null) 'project_id': projectId,
      if (followsGlobal != null) 'follows_global': followsGlobal,
      if (profileJson != null) 'profile_json': profileJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectPresentationRecordsCompanion copyWith({
    Value<String>? projectId,
    Value<bool>? followsGlobal,
    Value<String>? profileJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProjectPresentationRecordsCompanion(
      projectId: projectId ?? this.projectId,
      followsGlobal: followsGlobal ?? this.followsGlobal,
      profileJson: profileJson ?? this.profileJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (followsGlobal.present) {
      map['follows_global'] = Variable<bool>(followsGlobal.value);
    }
    if (profileJson.present) {
      map['profile_json'] = Variable<String>(profileJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectPresentationRecordsCompanion(')
          ..write('projectId: $projectId, ')
          ..write('followsGlobal: $followsGlobal, ')
          ..write('profileJson: $profileJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisualAssetBindingRecordsTable extends VisualAssetBindingRecords
    with TableInfo<$VisualAssetBindingRecordsTable, VisualAssetBindingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisualAssetBindingRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerKindMeta = const VerificationMeta(
    'ownerKind',
  );
  @override
  late final GeneratedColumn<String> ownerKind = GeneratedColumn<String>(
    'owner_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceAttachmentIdMeta =
      const VerificationMeta('sourceAttachmentId');
  @override
  late final GeneratedColumn<String> sourceAttachmentId =
      GeneratedColumn<String>(
        'source_attachment_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _derivedAttachmentIdMeta =
      const VerificationMeta('derivedAttachmentId');
  @override
  late final GeneratedColumn<String> derivedAttachmentId =
      GeneratedColumn<String>(
        'derived_attachment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _cropJsonMeta = const VerificationMeta(
    'cropJson',
  );
  @override
  late final GeneratedColumn<String> cropJson = GeneratedColumn<String>(
    'crop_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _treatmentJsonMeta = const VerificationMeta(
    'treatmentJson',
  );
  @override
  late final GeneratedColumn<String> treatmentJson = GeneratedColumn<String>(
    'treatment_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _disclosureJsonMeta = const VerificationMeta(
    'disclosureJson',
  );
  @override
  late final GeneratedColumn<String> disclosureJson = GeneratedColumn<String>(
    'disclosure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{"tier":"public","audienceIds":[]}'),
  );
  static const VerificationMeta _themeOverridesJsonMeta =
      const VerificationMeta('themeOverridesJson');
  @override
  late final GeneratedColumn<String> themeOverridesJson =
      GeneratedColumn<String>(
        'theme_overrides_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    ownerKind,
    ownerId,
    slot,
    sourceAttachmentId,
    derivedAttachmentId,
    cropJson,
    treatmentJson,
    disclosureJson,
    themeOverridesJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visual_asset_binding_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisualAssetBindingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('owner_kind')) {
      context.handle(
        _ownerKindMeta,
        ownerKind.isAcceptableOrUnknown(data['owner_kind']!, _ownerKindMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerKindMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('source_attachment_id')) {
      context.handle(
        _sourceAttachmentIdMeta,
        sourceAttachmentId.isAcceptableOrUnknown(
          data['source_attachment_id']!,
          _sourceAttachmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceAttachmentIdMeta);
    }
    if (data.containsKey('derived_attachment_id')) {
      context.handle(
        _derivedAttachmentIdMeta,
        derivedAttachmentId.isAcceptableOrUnknown(
          data['derived_attachment_id']!,
          _derivedAttachmentIdMeta,
        ),
      );
    }
    if (data.containsKey('crop_json')) {
      context.handle(
        _cropJsonMeta,
        cropJson.isAcceptableOrUnknown(data['crop_json']!, _cropJsonMeta),
      );
    }
    if (data.containsKey('treatment_json')) {
      context.handle(
        _treatmentJsonMeta,
        treatmentJson.isAcceptableOrUnknown(
          data['treatment_json']!,
          _treatmentJsonMeta,
        ),
      );
    }
    if (data.containsKey('disclosure_json')) {
      context.handle(
        _disclosureJsonMeta,
        disclosureJson.isAcceptableOrUnknown(
          data['disclosure_json']!,
          _disclosureJsonMeta,
        ),
      );
    }
    if (data.containsKey('theme_overrides_json')) {
      context.handle(
        _themeOverridesJsonMeta,
        themeOverridesJson.isAcceptableOrUnknown(
          data['theme_overrides_json']!,
          _themeOverridesJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {projectId, ownerKind, ownerId, slot},
  ];
  @override
  VisualAssetBindingRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisualAssetBindingRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      ownerKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_kind'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      sourceAttachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_attachment_id'],
      )!,
      derivedAttachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}derived_attachment_id'],
      ),
      cropJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}crop_json'],
      )!,
      treatmentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}treatment_json'],
      )!,
      disclosureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disclosure_json'],
      )!,
      themeOverridesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_overrides_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VisualAssetBindingRecordsTable createAlias(String alias) {
    return $VisualAssetBindingRecordsTable(attachedDatabase, alias);
  }
}

class VisualAssetBindingRecord extends DataClass
    implements Insertable<VisualAssetBindingRecord> {
  final String id;
  final String projectId;
  final String ownerKind;
  final String? ownerId;
  final String slot;
  final String sourceAttachmentId;
  final String? derivedAttachmentId;
  final String cropJson;
  final String treatmentJson;
  final String disclosureJson;
  final String themeOverridesJson;
  final DateTime updatedAt;
  const VisualAssetBindingRecord({
    required this.id,
    required this.projectId,
    required this.ownerKind,
    this.ownerId,
    required this.slot,
    required this.sourceAttachmentId,
    this.derivedAttachmentId,
    required this.cropJson,
    required this.treatmentJson,
    required this.disclosureJson,
    required this.themeOverridesJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['owner_kind'] = Variable<String>(ownerKind);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['slot'] = Variable<String>(slot);
    map['source_attachment_id'] = Variable<String>(sourceAttachmentId);
    if (!nullToAbsent || derivedAttachmentId != null) {
      map['derived_attachment_id'] = Variable<String>(derivedAttachmentId);
    }
    map['crop_json'] = Variable<String>(cropJson);
    map['treatment_json'] = Variable<String>(treatmentJson);
    map['disclosure_json'] = Variable<String>(disclosureJson);
    map['theme_overrides_json'] = Variable<String>(themeOverridesJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VisualAssetBindingRecordsCompanion toCompanion(bool nullToAbsent) {
    return VisualAssetBindingRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      ownerKind: Value(ownerKind),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      slot: Value(slot),
      sourceAttachmentId: Value(sourceAttachmentId),
      derivedAttachmentId: derivedAttachmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(derivedAttachmentId),
      cropJson: Value(cropJson),
      treatmentJson: Value(treatmentJson),
      disclosureJson: Value(disclosureJson),
      themeOverridesJson: Value(themeOverridesJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory VisualAssetBindingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisualAssetBindingRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      ownerKind: serializer.fromJson<String>(json['ownerKind']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      slot: serializer.fromJson<String>(json['slot']),
      sourceAttachmentId: serializer.fromJson<String>(
        json['sourceAttachmentId'],
      ),
      derivedAttachmentId: serializer.fromJson<String?>(
        json['derivedAttachmentId'],
      ),
      cropJson: serializer.fromJson<String>(json['cropJson']),
      treatmentJson: serializer.fromJson<String>(json['treatmentJson']),
      disclosureJson: serializer.fromJson<String>(json['disclosureJson']),
      themeOverridesJson: serializer.fromJson<String>(
        json['themeOverridesJson'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'ownerKind': serializer.toJson<String>(ownerKind),
      'ownerId': serializer.toJson<String?>(ownerId),
      'slot': serializer.toJson<String>(slot),
      'sourceAttachmentId': serializer.toJson<String>(sourceAttachmentId),
      'derivedAttachmentId': serializer.toJson<String?>(derivedAttachmentId),
      'cropJson': serializer.toJson<String>(cropJson),
      'treatmentJson': serializer.toJson<String>(treatmentJson),
      'disclosureJson': serializer.toJson<String>(disclosureJson),
      'themeOverridesJson': serializer.toJson<String>(themeOverridesJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VisualAssetBindingRecord copyWith({
    String? id,
    String? projectId,
    String? ownerKind,
    Value<String?> ownerId = const Value.absent(),
    String? slot,
    String? sourceAttachmentId,
    Value<String?> derivedAttachmentId = const Value.absent(),
    String? cropJson,
    String? treatmentJson,
    String? disclosureJson,
    String? themeOverridesJson,
    DateTime? updatedAt,
  }) => VisualAssetBindingRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    ownerKind: ownerKind ?? this.ownerKind,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    slot: slot ?? this.slot,
    sourceAttachmentId: sourceAttachmentId ?? this.sourceAttachmentId,
    derivedAttachmentId: derivedAttachmentId.present
        ? derivedAttachmentId.value
        : this.derivedAttachmentId,
    cropJson: cropJson ?? this.cropJson,
    treatmentJson: treatmentJson ?? this.treatmentJson,
    disclosureJson: disclosureJson ?? this.disclosureJson,
    themeOverridesJson: themeOverridesJson ?? this.themeOverridesJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VisualAssetBindingRecord copyWithCompanion(
    VisualAssetBindingRecordsCompanion data,
  ) {
    return VisualAssetBindingRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      ownerKind: data.ownerKind.present ? data.ownerKind.value : this.ownerKind,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      slot: data.slot.present ? data.slot.value : this.slot,
      sourceAttachmentId: data.sourceAttachmentId.present
          ? data.sourceAttachmentId.value
          : this.sourceAttachmentId,
      derivedAttachmentId: data.derivedAttachmentId.present
          ? data.derivedAttachmentId.value
          : this.derivedAttachmentId,
      cropJson: data.cropJson.present ? data.cropJson.value : this.cropJson,
      treatmentJson: data.treatmentJson.present
          ? data.treatmentJson.value
          : this.treatmentJson,
      disclosureJson: data.disclosureJson.present
          ? data.disclosureJson.value
          : this.disclosureJson,
      themeOverridesJson: data.themeOverridesJson.present
          ? data.themeOverridesJson.value
          : this.themeOverridesJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisualAssetBindingRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('ownerKind: $ownerKind, ')
          ..write('ownerId: $ownerId, ')
          ..write('slot: $slot, ')
          ..write('sourceAttachmentId: $sourceAttachmentId, ')
          ..write('derivedAttachmentId: $derivedAttachmentId, ')
          ..write('cropJson: $cropJson, ')
          ..write('treatmentJson: $treatmentJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('themeOverridesJson: $themeOverridesJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    ownerKind,
    ownerId,
    slot,
    sourceAttachmentId,
    derivedAttachmentId,
    cropJson,
    treatmentJson,
    disclosureJson,
    themeOverridesJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisualAssetBindingRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.ownerKind == this.ownerKind &&
          other.ownerId == this.ownerId &&
          other.slot == this.slot &&
          other.sourceAttachmentId == this.sourceAttachmentId &&
          other.derivedAttachmentId == this.derivedAttachmentId &&
          other.cropJson == this.cropJson &&
          other.treatmentJson == this.treatmentJson &&
          other.disclosureJson == this.disclosureJson &&
          other.themeOverridesJson == this.themeOverridesJson &&
          other.updatedAt == this.updatedAt);
}

class VisualAssetBindingRecordsCompanion
    extends UpdateCompanion<VisualAssetBindingRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> ownerKind;
  final Value<String?> ownerId;
  final Value<String> slot;
  final Value<String> sourceAttachmentId;
  final Value<String?> derivedAttachmentId;
  final Value<String> cropJson;
  final Value<String> treatmentJson;
  final Value<String> disclosureJson;
  final Value<String> themeOverridesJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const VisualAssetBindingRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.ownerKind = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.slot = const Value.absent(),
    this.sourceAttachmentId = const Value.absent(),
    this.derivedAttachmentId = const Value.absent(),
    this.cropJson = const Value.absent(),
    this.treatmentJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.themeOverridesJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisualAssetBindingRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String ownerKind,
    this.ownerId = const Value.absent(),
    required String slot,
    required String sourceAttachmentId,
    this.derivedAttachmentId = const Value.absent(),
    this.cropJson = const Value.absent(),
    this.treatmentJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.themeOverridesJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       ownerKind = Value(ownerKind),
       slot = Value(slot),
       sourceAttachmentId = Value(sourceAttachmentId),
       updatedAt = Value(updatedAt);
  static Insertable<VisualAssetBindingRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? ownerKind,
    Expression<String>? ownerId,
    Expression<String>? slot,
    Expression<String>? sourceAttachmentId,
    Expression<String>? derivedAttachmentId,
    Expression<String>? cropJson,
    Expression<String>? treatmentJson,
    Expression<String>? disclosureJson,
    Expression<String>? themeOverridesJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (ownerKind != null) 'owner_kind': ownerKind,
      if (ownerId != null) 'owner_id': ownerId,
      if (slot != null) 'slot': slot,
      if (sourceAttachmentId != null)
        'source_attachment_id': sourceAttachmentId,
      if (derivedAttachmentId != null)
        'derived_attachment_id': derivedAttachmentId,
      if (cropJson != null) 'crop_json': cropJson,
      if (treatmentJson != null) 'treatment_json': treatmentJson,
      if (disclosureJson != null) 'disclosure_json': disclosureJson,
      if (themeOverridesJson != null)
        'theme_overrides_json': themeOverridesJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisualAssetBindingRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? ownerKind,
    Value<String?>? ownerId,
    Value<String>? slot,
    Value<String>? sourceAttachmentId,
    Value<String?>? derivedAttachmentId,
    Value<String>? cropJson,
    Value<String>? treatmentJson,
    Value<String>? disclosureJson,
    Value<String>? themeOverridesJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return VisualAssetBindingRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      ownerKind: ownerKind ?? this.ownerKind,
      ownerId: ownerId ?? this.ownerId,
      slot: slot ?? this.slot,
      sourceAttachmentId: sourceAttachmentId ?? this.sourceAttachmentId,
      derivedAttachmentId: derivedAttachmentId ?? this.derivedAttachmentId,
      cropJson: cropJson ?? this.cropJson,
      treatmentJson: treatmentJson ?? this.treatmentJson,
      disclosureJson: disclosureJson ?? this.disclosureJson,
      themeOverridesJson: themeOverridesJson ?? this.themeOverridesJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (ownerKind.present) {
      map['owner_kind'] = Variable<String>(ownerKind.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (sourceAttachmentId.present) {
      map['source_attachment_id'] = Variable<String>(sourceAttachmentId.value);
    }
    if (derivedAttachmentId.present) {
      map['derived_attachment_id'] = Variable<String>(
        derivedAttachmentId.value,
      );
    }
    if (cropJson.present) {
      map['crop_json'] = Variable<String>(cropJson.value);
    }
    if (treatmentJson.present) {
      map['treatment_json'] = Variable<String>(treatmentJson.value);
    }
    if (disclosureJson.present) {
      map['disclosure_json'] = Variable<String>(disclosureJson.value);
    }
    if (themeOverridesJson.present) {
      map['theme_overrides_json'] = Variable<String>(themeOverridesJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisualAssetBindingRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('ownerKind: $ownerKind, ')
          ..write('ownerId: $ownerId, ')
          ..write('slot: $slot, ')
          ..write('sourceAttachmentId: $sourceAttachmentId, ')
          ..write('derivedAttachmentId: $derivedAttachmentId, ')
          ..write('cropJson: $cropJson, ')
          ..write('treatmentJson: $treatmentJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('themeOverridesJson: $themeOverridesJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkspaceDraftRecordsTable extends WorkspaceDraftRecords
    with TableInfo<$WorkspaceDraftRecordsTable, WorkspaceDraftRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkspaceDraftRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _surfaceMeta = const VerificationMeta(
    'surface',
  );
  @override
  late final GeneratedColumn<String> surface = GeneratedColumn<String>(
    'surface',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contextKeyMeta = const VerificationMeta(
    'contextKey',
  );
  @override
  late final GeneratedColumn<String> contextKey = GeneratedColumn<String>(
    'context_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('editing'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    surface,
    contextKey,
    payloadJson,
    status,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workspace_draft_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkspaceDraftRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('surface')) {
      context.handle(
        _surfaceMeta,
        surface.isAcceptableOrUnknown(data['surface']!, _surfaceMeta),
      );
    } else if (isInserting) {
      context.missing(_surfaceMeta);
    }
    if (data.containsKey('context_key')) {
      context.handle(
        _contextKeyMeta,
        contextKey.isAcceptableOrUnknown(data['context_key']!, _contextKeyMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {projectId, branchId, surface, contextKey},
  ];
  @override
  WorkspaceDraftRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkspaceDraftRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      surface: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surface'],
      )!,
      contextKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorkspaceDraftRecordsTable createAlias(String alias) {
    return $WorkspaceDraftRecordsTable(attachedDatabase, alias);
  }
}

class WorkspaceDraftRecord extends DataClass
    implements Insertable<WorkspaceDraftRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String surface;
  final String contextKey;
  final String payloadJson;
  final String status;
  final DateTime updatedAt;
  const WorkspaceDraftRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.surface,
    required this.contextKey,
    required this.payloadJson,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    map['surface'] = Variable<String>(surface);
    map['context_key'] = Variable<String>(contextKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorkspaceDraftRecordsCompanion toCompanion(bool nullToAbsent) {
    return WorkspaceDraftRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      surface: Value(surface),
      contextKey: Value(contextKey),
      payloadJson: Value(payloadJson),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorkspaceDraftRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkspaceDraftRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      surface: serializer.fromJson<String>(json['surface']),
      contextKey: serializer.fromJson<String>(json['contextKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'surface': serializer.toJson<String>(surface),
      'contextKey': serializer.toJson<String>(contextKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorkspaceDraftRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    String? surface,
    String? contextKey,
    String? payloadJson,
    String? status,
    DateTime? updatedAt,
  }) => WorkspaceDraftRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    surface: surface ?? this.surface,
    contextKey: contextKey ?? this.contextKey,
    payloadJson: payloadJson ?? this.payloadJson,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WorkspaceDraftRecord copyWithCompanion(WorkspaceDraftRecordsCompanion data) {
    return WorkspaceDraftRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      surface: data.surface.present ? data.surface.value : this.surface,
      contextKey: data.contextKey.present
          ? data.contextKey.value
          : this.contextKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkspaceDraftRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('surface: $surface, ')
          ..write('contextKey: $contextKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    surface,
    contextKey,
    payloadJson,
    status,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkspaceDraftRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.surface == this.surface &&
          other.contextKey == this.contextKey &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class WorkspaceDraftRecordsCompanion
    extends UpdateCompanion<WorkspaceDraftRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String> surface;
  final Value<String> contextKey;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorkspaceDraftRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.surface = const Value.absent(),
    this.contextKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkspaceDraftRecordsCompanion.insert({
    required String id,
    required String projectId,
    this.branchId = const Value.absent(),
    required String surface,
    this.contextKey = const Value.absent(),
    required String payloadJson,
    this.status = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       surface = Value(surface),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<WorkspaceDraftRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? surface,
    Expression<String>? contextKey,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (surface != null) 'surface': surface,
      if (contextKey != null) 'context_key': contextKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkspaceDraftRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String>? surface,
    Value<String>? contextKey,
    Value<String>? payloadJson,
    Value<String>? status,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WorkspaceDraftRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      surface: surface ?? this.surface,
      contextKey: contextKey ?? this.contextKey,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (surface.present) {
      map['surface'] = Variable<String>(surface.value);
    }
    if (contextKey.present) {
      map['context_key'] = Variable<String>(contextKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkspaceDraftRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('surface: $surface, ')
          ..write('contextKey: $contextKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatChannelRecordsTable extends ChatChannelRecords
    with TableInfo<$ChatChannelRecordsTable, ChatChannelRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatChannelRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdsJsonMeta = const VerificationMeta(
    'memberIdsJson',
  );
  @override
  late final GeneratedColumn<String> memberIdsJson = GeneratedColumn<String>(
    'member_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedInteractionIdMeta =
      const VerificationMeta('linkedInteractionId');
  @override
  late final GeneratedColumn<String> linkedInteractionId =
      GeneratedColumn<String>(
        'linked_interaction_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdByIdMeta = const VerificationMeta(
    'createdById',
  );
  @override
  late final GeneratedColumn<String> createdById = GeneratedColumn<String>(
    'created_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    kind,
    title,
    memberIdsJson,
    linkedInteractionId,
    createdById,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_channel_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatChannelRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('member_ids_json')) {
      context.handle(
        _memberIdsJsonMeta,
        memberIdsJson.isAcceptableOrUnknown(
          data['member_ids_json']!,
          _memberIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_memberIdsJsonMeta);
    }
    if (data.containsKey('linked_interaction_id')) {
      context.handle(
        _linkedInteractionIdMeta,
        linkedInteractionId.isAcceptableOrUnknown(
          data['linked_interaction_id']!,
          _linkedInteractionIdMeta,
        ),
      );
    }
    if (data.containsKey('created_by_id')) {
      context.handle(
        _createdByIdMeta,
        createdById.isAcceptableOrUnknown(
          data['created_by_id']!,
          _createdByIdMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatChannelRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatChannelRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      memberIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_ids_json'],
      )!,
      linkedInteractionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_interaction_id'],
      ),
      createdById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_id'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChatChannelRecordsTable createAlias(String alias) {
    return $ChatChannelRecordsTable(attachedDatabase, alias);
  }
}

class ChatChannelRecord extends DataClass
    implements Insertable<ChatChannelRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String kind;
  final String title;
  final String memberIdsJson;
  final String? linkedInteractionId;
  final String? createdById;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ChatChannelRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.kind,
    required this.title,
    required this.memberIdsJson,
    this.linkedInteractionId,
    this.createdById,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['member_ids_json'] = Variable<String>(memberIdsJson);
    if (!nullToAbsent || linkedInteractionId != null) {
      map['linked_interaction_id'] = Variable<String>(linkedInteractionId);
    }
    if (!nullToAbsent || createdById != null) {
      map['created_by_id'] = Variable<String>(createdById);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChatChannelRecordsCompanion toCompanion(bool nullToAbsent) {
    return ChatChannelRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      kind: Value(kind),
      title: Value(title),
      memberIdsJson: Value(memberIdsJson),
      linkedInteractionId: linkedInteractionId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedInteractionId),
      createdById: createdById == null && nullToAbsent
          ? const Value.absent()
          : Value(createdById),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChatChannelRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatChannelRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      memberIdsJson: serializer.fromJson<String>(json['memberIdsJson']),
      linkedInteractionId: serializer.fromJson<String?>(
        json['linkedInteractionId'],
      ),
      createdById: serializer.fromJson<String?>(json['createdById']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'memberIdsJson': serializer.toJson<String>(memberIdsJson),
      'linkedInteractionId': serializer.toJson<String?>(linkedInteractionId),
      'createdById': serializer.toJson<String?>(createdById),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChatChannelRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    String? kind,
    String? title,
    String? memberIdsJson,
    Value<String?> linkedInteractionId = const Value.absent(),
    Value<String?> createdById = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ChatChannelRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    memberIdsJson: memberIdsJson ?? this.memberIdsJson,
    linkedInteractionId: linkedInteractionId.present
        ? linkedInteractionId.value
        : this.linkedInteractionId,
    createdById: createdById.present ? createdById.value : this.createdById,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChatChannelRecord copyWithCompanion(ChatChannelRecordsCompanion data) {
    return ChatChannelRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      memberIdsJson: data.memberIdsJson.present
          ? data.memberIdsJson.value
          : this.memberIdsJson,
      linkedInteractionId: data.linkedInteractionId.present
          ? data.linkedInteractionId.value
          : this.linkedInteractionId,
      createdById: data.createdById.present
          ? data.createdById.value
          : this.createdById,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatChannelRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('memberIdsJson: $memberIdsJson, ')
          ..write('linkedInteractionId: $linkedInteractionId, ')
          ..write('createdById: $createdById, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    kind,
    title,
    memberIdsJson,
    linkedInteractionId,
    createdById,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatChannelRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.memberIdsJson == this.memberIdsJson &&
          other.linkedInteractionId == this.linkedInteractionId &&
          other.createdById == this.createdById &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ChatChannelRecordsCompanion extends UpdateCompanion<ChatChannelRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> memberIdsJson;
  final Value<String?> linkedInteractionId;
  final Value<String?> createdById;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ChatChannelRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.memberIdsJson = const Value.absent(),
    this.linkedInteractionId = const Value.absent(),
    this.createdById = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatChannelRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    required String kind,
    required String title,
    required String memberIdsJson,
    this.linkedInteractionId = const Value.absent(),
    this.createdById = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       kind = Value(kind),
       title = Value(title),
       memberIdsJson = Value(memberIdsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChatChannelRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? memberIdsJson,
    Expression<String>? linkedInteractionId,
    Expression<String>? createdById,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (memberIdsJson != null) 'member_ids_json': memberIdsJson,
      if (linkedInteractionId != null)
        'linked_interaction_id': linkedInteractionId,
      if (createdById != null) 'created_by_id': createdById,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatChannelRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? memberIdsJson,
    Value<String?>? linkedInteractionId,
    Value<String?>? createdById,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ChatChannelRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      memberIdsJson: memberIdsJson ?? this.memberIdsJson,
      linkedInteractionId: linkedInteractionId ?? this.linkedInteractionId,
      createdById: createdById ?? this.createdById,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (memberIdsJson.present) {
      map['member_ids_json'] = Variable<String>(memberIdsJson.value);
    }
    if (linkedInteractionId.present) {
      map['linked_interaction_id'] = Variable<String>(
        linkedInteractionId.value,
      );
    }
    if (createdById.present) {
      map['created_by_id'] = Variable<String>(createdById.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatChannelRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('memberIdsJson: $memberIdsJson, ')
          ..write('linkedInteractionId: $linkedInteractionId, ')
          ..write('createdById: $createdById, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMessageRecordsTable extends ChatMessageRecords
    with TableInfo<$ChatMessageRecordsTable, ChatMessageRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessageRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<String> channelId = GeneratedColumn<String>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceEventIdMeta = const VerificationMeta(
    'sourceEventId',
  );
  @override
  late final GeneratedColumn<String> sourceEventId = GeneratedColumn<String>(
    'source_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliverAtMeta = const VerificationMeta(
    'deliverAt',
  );
  @override
  late final GeneratedColumn<DateTime> deliverAt = GeneratedColumn<DateTime>(
    'deliver_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    channelId,
    senderId,
    body,
    visibility,
    sourceEventId,
    deliverAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_message_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessageRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    if (data.containsKey('source_event_id')) {
      context.handle(
        _sourceEventIdMeta,
        sourceEventId.isAcceptableOrUnknown(
          data['source_event_id']!,
          _sourceEventIdMeta,
        ),
      );
    }
    if (data.containsKey('deliver_at')) {
      context.handle(
        _deliverAtMeta,
        deliverAt.isAcceptableOrUnknown(data['deliver_at']!, _deliverAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deliverAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessageRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessageRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_id'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      sourceEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_event_id'],
      ),
      deliverAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deliver_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatMessageRecordsTable createAlias(String alias) {
    return $ChatMessageRecordsTable(attachedDatabase, alias);
  }
}

class ChatMessageRecord extends DataClass
    implements Insertable<ChatMessageRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String channelId;
  final String? senderId;
  final String body;
  final String visibility;
  final String? sourceEventId;
  final DateTime deliverAt;
  final DateTime createdAt;
  const ChatMessageRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    required this.channelId,
    this.senderId,
    required this.body,
    required this.visibility,
    this.sourceEventId,
    required this.deliverAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    map['channel_id'] = Variable<String>(channelId);
    if (!nullToAbsent || senderId != null) {
      map['sender_id'] = Variable<String>(senderId);
    }
    map['body'] = Variable<String>(body);
    map['visibility'] = Variable<String>(visibility);
    if (!nullToAbsent || sourceEventId != null) {
      map['source_event_id'] = Variable<String>(sourceEventId);
    }
    map['deliver_at'] = Variable<DateTime>(deliverAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatMessageRecordsCompanion toCompanion(bool nullToAbsent) {
    return ChatMessageRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      channelId: Value(channelId),
      senderId: senderId == null && nullToAbsent
          ? const Value.absent()
          : Value(senderId),
      body: Value(body),
      visibility: Value(visibility),
      sourceEventId: sourceEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEventId),
      deliverAt: Value(deliverAt),
      createdAt: Value(createdAt),
    );
  }

  factory ChatMessageRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessageRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      channelId: serializer.fromJson<String>(json['channelId']),
      senderId: serializer.fromJson<String?>(json['senderId']),
      body: serializer.fromJson<String>(json['body']),
      visibility: serializer.fromJson<String>(json['visibility']),
      sourceEventId: serializer.fromJson<String?>(json['sourceEventId']),
      deliverAt: serializer.fromJson<DateTime>(json['deliverAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'channelId': serializer.toJson<String>(channelId),
      'senderId': serializer.toJson<String?>(senderId),
      'body': serializer.toJson<String>(body),
      'visibility': serializer.toJson<String>(visibility),
      'sourceEventId': serializer.toJson<String?>(sourceEventId),
      'deliverAt': serializer.toJson<DateTime>(deliverAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatMessageRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    String? channelId,
    Value<String?> senderId = const Value.absent(),
    String? body,
    String? visibility,
    Value<String?> sourceEventId = const Value.absent(),
    DateTime? deliverAt,
    DateTime? createdAt,
  }) => ChatMessageRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    channelId: channelId ?? this.channelId,
    senderId: senderId.present ? senderId.value : this.senderId,
    body: body ?? this.body,
    visibility: visibility ?? this.visibility,
    sourceEventId: sourceEventId.present
        ? sourceEventId.value
        : this.sourceEventId,
    deliverAt: deliverAt ?? this.deliverAt,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatMessageRecord copyWithCompanion(ChatMessageRecordsCompanion data) {
    return ChatMessageRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      body: data.body.present ? data.body.value : this.body,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      sourceEventId: data.sourceEventId.present
          ? data.sourceEventId.value
          : this.sourceEventId,
      deliverAt: data.deliverAt.present ? data.deliverAt.value : this.deliverAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessageRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('channelId: $channelId, ')
          ..write('senderId: $senderId, ')
          ..write('body: $body, ')
          ..write('visibility: $visibility, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('deliverAt: $deliverAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    channelId,
    senderId,
    body,
    visibility,
    sourceEventId,
    deliverAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessageRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.channelId == this.channelId &&
          other.senderId == this.senderId &&
          other.body == this.body &&
          other.visibility == this.visibility &&
          other.sourceEventId == this.sourceEventId &&
          other.deliverAt == this.deliverAt &&
          other.createdAt == this.createdAt);
}

class ChatMessageRecordsCompanion extends UpdateCompanion<ChatMessageRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String> channelId;
  final Value<String?> senderId;
  final Value<String> body;
  final Value<String> visibility;
  final Value<String?> sourceEventId;
  final Value<DateTime> deliverAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ChatMessageRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.channelId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.body = const Value.absent(),
    this.visibility = const Value.absent(),
    this.sourceEventId = const Value.absent(),
    this.deliverAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatMessageRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    required String channelId,
    this.senderId = const Value.absent(),
    required String body,
    required String visibility,
    this.sourceEventId = const Value.absent(),
    required DateTime deliverAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       channelId = Value(channelId),
       body = Value(body),
       visibility = Value(visibility),
       deliverAt = Value(deliverAt),
       createdAt = Value(createdAt);
  static Insertable<ChatMessageRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? channelId,
    Expression<String>? senderId,
    Expression<String>? body,
    Expression<String>? visibility,
    Expression<String>? sourceEventId,
    Expression<DateTime>? deliverAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (channelId != null) 'channel_id': channelId,
      if (senderId != null) 'sender_id': senderId,
      if (body != null) 'body': body,
      if (visibility != null) 'visibility': visibility,
      if (sourceEventId != null) 'source_event_id': sourceEventId,
      if (deliverAt != null) 'deliver_at': deliverAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatMessageRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String>? channelId,
    Value<String?>? senderId,
    Value<String>? body,
    Value<String>? visibility,
    Value<String?>? sourceEventId,
    Value<DateTime>? deliverAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ChatMessageRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      channelId: channelId ?? this.channelId,
      senderId: senderId ?? this.senderId,
      body: body ?? this.body,
      visibility: visibility ?? this.visibility,
      sourceEventId: sourceEventId ?? this.sourceEventId,
      deliverAt: deliverAt ?? this.deliverAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<String>(channelId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (sourceEventId.present) {
      map['source_event_id'] = Variable<String>(sourceEventId.value);
    }
    if (deliverAt.present) {
      map['deliver_at'] = Variable<DateTime>(deliverAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessageRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('channelId: $channelId, ')
          ..write('senderId: $senderId, ')
          ..write('body: $body, ')
          ..write('visibility: $visibility, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('deliverAt: $deliverAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InteractionRecordsTable extends InteractionRecords
    with TableInfo<$InteractionRecordsTable, InteractionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InteractionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _simulationRunIdMeta = const VerificationMeta(
    'simulationRunId',
  );
  @override
  late final GeneratedColumn<String> simulationRunId = GeneratedColumn<String>(
    'simulation_run_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceActionIdMeta = const VerificationMeta(
    'sourceActionId',
  );
  @override
  late final GeneratedColumn<String> sourceActionId = GeneratedColumn<String>(
    'source_action_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _initiatorIdMeta = const VerificationMeta(
    'initiatorId',
  );
  @override
  late final GeneratedColumn<String> initiatorId = GeneratedColumn<String>(
    'initiator_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdsJsonMeta = const VerificationMeta(
    'targetIdsJson',
  );
  @override
  late final GeneratedColumn<String> targetIdsJson = GeneratedColumn<String>(
    'target_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestJsonMeta = const VerificationMeta(
    'requestJson',
  );
  @override
  late final GeneratedColumn<String> requestJson = GeneratedColumn<String>(
    'request_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseJsonMeta = const VerificationMeta(
    'responseJson',
  );
  @override
  late final GeneratedColumn<String> responseJson = GeneratedColumn<String>(
    'response_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    branchId,
    simulationRunId,
    sourceActionId,
    initiatorId,
    targetIdsJson,
    kind,
    status,
    requestJson,
    responseJson,
    visibility,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interaction_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<InteractionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('simulation_run_id')) {
      context.handle(
        _simulationRunIdMeta,
        simulationRunId.isAcceptableOrUnknown(
          data['simulation_run_id']!,
          _simulationRunIdMeta,
        ),
      );
    }
    if (data.containsKey('source_action_id')) {
      context.handle(
        _sourceActionIdMeta,
        sourceActionId.isAcceptableOrUnknown(
          data['source_action_id']!,
          _sourceActionIdMeta,
        ),
      );
    }
    if (data.containsKey('initiator_id')) {
      context.handle(
        _initiatorIdMeta,
        initiatorId.isAcceptableOrUnknown(
          data['initiator_id']!,
          _initiatorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initiatorIdMeta);
    }
    if (data.containsKey('target_ids_json')) {
      context.handle(
        _targetIdsJsonMeta,
        targetIdsJson.isAcceptableOrUnknown(
          data['target_ids_json']!,
          _targetIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetIdsJsonMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('request_json')) {
      context.handle(
        _requestJsonMeta,
        requestJson.isAcceptableOrUnknown(
          data['request_json']!,
          _requestJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestJsonMeta);
    }
    if (data.containsKey('response_json')) {
      context.handle(
        _responseJsonMeta,
        responseJson.isAcceptableOrUnknown(
          data['response_json']!,
          _responseJsonMeta,
        ),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InteractionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InteractionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      simulationRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}simulation_run_id'],
      ),
      sourceActionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_action_id'],
      ),
      initiatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initiator_id'],
      )!,
      targetIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_ids_json'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      requestJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_json'],
      )!,
      responseJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_json'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InteractionRecordsTable createAlias(String alias) {
    return $InteractionRecordsTable(attachedDatabase, alias);
  }
}

class InteractionRecord extends DataClass
    implements Insertable<InteractionRecord> {
  final String id;
  final String projectId;
  final String branchId;
  final String? simulationRunId;
  final String? sourceActionId;
  final String initiatorId;
  final String targetIdsJson;
  final String kind;
  final String status;
  final String requestJson;
  final String responseJson;
  final String visibility;
  final DateTime createdAt;
  final DateTime updatedAt;
  const InteractionRecord({
    required this.id,
    required this.projectId,
    required this.branchId,
    this.simulationRunId,
    this.sourceActionId,
    required this.initiatorId,
    required this.targetIdsJson,
    required this.kind,
    required this.status,
    required this.requestJson,
    required this.responseJson,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['branch_id'] = Variable<String>(branchId);
    if (!nullToAbsent || simulationRunId != null) {
      map['simulation_run_id'] = Variable<String>(simulationRunId);
    }
    if (!nullToAbsent || sourceActionId != null) {
      map['source_action_id'] = Variable<String>(sourceActionId);
    }
    map['initiator_id'] = Variable<String>(initiatorId);
    map['target_ids_json'] = Variable<String>(targetIdsJson);
    map['kind'] = Variable<String>(kind);
    map['status'] = Variable<String>(status);
    map['request_json'] = Variable<String>(requestJson);
    map['response_json'] = Variable<String>(responseJson);
    map['visibility'] = Variable<String>(visibility);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InteractionRecordsCompanion toCompanion(bool nullToAbsent) {
    return InteractionRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      branchId: Value(branchId),
      simulationRunId: simulationRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(simulationRunId),
      sourceActionId: sourceActionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceActionId),
      initiatorId: Value(initiatorId),
      targetIdsJson: Value(targetIdsJson),
      kind: Value(kind),
      status: Value(status),
      requestJson: Value(requestJson),
      responseJson: Value(responseJson),
      visibility: Value(visibility),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InteractionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InteractionRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      simulationRunId: serializer.fromJson<String?>(json['simulationRunId']),
      sourceActionId: serializer.fromJson<String?>(json['sourceActionId']),
      initiatorId: serializer.fromJson<String>(json['initiatorId']),
      targetIdsJson: serializer.fromJson<String>(json['targetIdsJson']),
      kind: serializer.fromJson<String>(json['kind']),
      status: serializer.fromJson<String>(json['status']),
      requestJson: serializer.fromJson<String>(json['requestJson']),
      responseJson: serializer.fromJson<String>(json['responseJson']),
      visibility: serializer.fromJson<String>(json['visibility']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'branchId': serializer.toJson<String>(branchId),
      'simulationRunId': serializer.toJson<String?>(simulationRunId),
      'sourceActionId': serializer.toJson<String?>(sourceActionId),
      'initiatorId': serializer.toJson<String>(initiatorId),
      'targetIdsJson': serializer.toJson<String>(targetIdsJson),
      'kind': serializer.toJson<String>(kind),
      'status': serializer.toJson<String>(status),
      'requestJson': serializer.toJson<String>(requestJson),
      'responseJson': serializer.toJson<String>(responseJson),
      'visibility': serializer.toJson<String>(visibility),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InteractionRecord copyWith({
    String? id,
    String? projectId,
    String? branchId,
    Value<String?> simulationRunId = const Value.absent(),
    Value<String?> sourceActionId = const Value.absent(),
    String? initiatorId,
    String? targetIdsJson,
    String? kind,
    String? status,
    String? requestJson,
    String? responseJson,
    String? visibility,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => InteractionRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    branchId: branchId ?? this.branchId,
    simulationRunId: simulationRunId.present
        ? simulationRunId.value
        : this.simulationRunId,
    sourceActionId: sourceActionId.present
        ? sourceActionId.value
        : this.sourceActionId,
    initiatorId: initiatorId ?? this.initiatorId,
    targetIdsJson: targetIdsJson ?? this.targetIdsJson,
    kind: kind ?? this.kind,
    status: status ?? this.status,
    requestJson: requestJson ?? this.requestJson,
    responseJson: responseJson ?? this.responseJson,
    visibility: visibility ?? this.visibility,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InteractionRecord copyWithCompanion(InteractionRecordsCompanion data) {
    return InteractionRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      simulationRunId: data.simulationRunId.present
          ? data.simulationRunId.value
          : this.simulationRunId,
      sourceActionId: data.sourceActionId.present
          ? data.sourceActionId.value
          : this.sourceActionId,
      initiatorId: data.initiatorId.present
          ? data.initiatorId.value
          : this.initiatorId,
      targetIdsJson: data.targetIdsJson.present
          ? data.targetIdsJson.value
          : this.targetIdsJson,
      kind: data.kind.present ? data.kind.value : this.kind,
      status: data.status.present ? data.status.value : this.status,
      requestJson: data.requestJson.present
          ? data.requestJson.value
          : this.requestJson,
      responseJson: data.responseJson.present
          ? data.responseJson.value
          : this.responseJson,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InteractionRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('sourceActionId: $sourceActionId, ')
          ..write('initiatorId: $initiatorId, ')
          ..write('targetIdsJson: $targetIdsJson, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('requestJson: $requestJson, ')
          ..write('responseJson: $responseJson, ')
          ..write('visibility: $visibility, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    branchId,
    simulationRunId,
    sourceActionId,
    initiatorId,
    targetIdsJson,
    kind,
    status,
    requestJson,
    responseJson,
    visibility,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InteractionRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.branchId == this.branchId &&
          other.simulationRunId == this.simulationRunId &&
          other.sourceActionId == this.sourceActionId &&
          other.initiatorId == this.initiatorId &&
          other.targetIdsJson == this.targetIdsJson &&
          other.kind == this.kind &&
          other.status == this.status &&
          other.requestJson == this.requestJson &&
          other.responseJson == this.responseJson &&
          other.visibility == this.visibility &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InteractionRecordsCompanion extends UpdateCompanion<InteractionRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> branchId;
  final Value<String?> simulationRunId;
  final Value<String?> sourceActionId;
  final Value<String> initiatorId;
  final Value<String> targetIdsJson;
  final Value<String> kind;
  final Value<String> status;
  final Value<String> requestJson;
  final Value<String> responseJson;
  final Value<String> visibility;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InteractionRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.simulationRunId = const Value.absent(),
    this.sourceActionId = const Value.absent(),
    this.initiatorId = const Value.absent(),
    this.targetIdsJson = const Value.absent(),
    this.kind = const Value.absent(),
    this.status = const Value.absent(),
    this.requestJson = const Value.absent(),
    this.responseJson = const Value.absent(),
    this.visibility = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InteractionRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String branchId,
    this.simulationRunId = const Value.absent(),
    this.sourceActionId = const Value.absent(),
    required String initiatorId,
    required String targetIdsJson,
    required String kind,
    required String status,
    required String requestJson,
    this.responseJson = const Value.absent(),
    required String visibility,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       branchId = Value(branchId),
       initiatorId = Value(initiatorId),
       targetIdsJson = Value(targetIdsJson),
       kind = Value(kind),
       status = Value(status),
       requestJson = Value(requestJson),
       visibility = Value(visibility),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InteractionRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? branchId,
    Expression<String>? simulationRunId,
    Expression<String>? sourceActionId,
    Expression<String>? initiatorId,
    Expression<String>? targetIdsJson,
    Expression<String>? kind,
    Expression<String>? status,
    Expression<String>? requestJson,
    Expression<String>? responseJson,
    Expression<String>? visibility,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (branchId != null) 'branch_id': branchId,
      if (simulationRunId != null) 'simulation_run_id': simulationRunId,
      if (sourceActionId != null) 'source_action_id': sourceActionId,
      if (initiatorId != null) 'initiator_id': initiatorId,
      if (targetIdsJson != null) 'target_ids_json': targetIdsJson,
      if (kind != null) 'kind': kind,
      if (status != null) 'status': status,
      if (requestJson != null) 'request_json': requestJson,
      if (responseJson != null) 'response_json': responseJson,
      if (visibility != null) 'visibility': visibility,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InteractionRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? branchId,
    Value<String?>? simulationRunId,
    Value<String?>? sourceActionId,
    Value<String>? initiatorId,
    Value<String>? targetIdsJson,
    Value<String>? kind,
    Value<String>? status,
    Value<String>? requestJson,
    Value<String>? responseJson,
    Value<String>? visibility,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InteractionRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      simulationRunId: simulationRunId ?? this.simulationRunId,
      sourceActionId: sourceActionId ?? this.sourceActionId,
      initiatorId: initiatorId ?? this.initiatorId,
      targetIdsJson: targetIdsJson ?? this.targetIdsJson,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      requestJson: requestJson ?? this.requestJson,
      responseJson: responseJson ?? this.responseJson,
      visibility: visibility ?? this.visibility,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (simulationRunId.present) {
      map['simulation_run_id'] = Variable<String>(simulationRunId.value);
    }
    if (sourceActionId.present) {
      map['source_action_id'] = Variable<String>(sourceActionId.value);
    }
    if (initiatorId.present) {
      map['initiator_id'] = Variable<String>(initiatorId.value);
    }
    if (targetIdsJson.present) {
      map['target_ids_json'] = Variable<String>(targetIdsJson.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (requestJson.present) {
      map['request_json'] = Variable<String>(requestJson.value);
    }
    if (responseJson.present) {
      map['response_json'] = Variable<String>(responseJson.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InteractionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('branchId: $branchId, ')
          ..write('simulationRunId: $simulationRunId, ')
          ..write('sourceActionId: $sourceActionId, ')
          ..write('initiatorId: $initiatorId, ')
          ..write('targetIdsJson: $targetIdsJson, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('requestJson: $requestJson, ')
          ..write('responseJson: $responseJson, ')
          ..write('visibility: $visibility, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorldMapRecordsTable extends WorldMapRecords
    with TableInfo<$WorldMapRecordsTable, WorldMapRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldMapRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseAttachmentIdMeta = const VerificationMeta(
    'baseAttachmentId',
  );
  @override
  late final GeneratedColumn<String> baseAttachmentId = GeneratedColumn<String>(
    'base_attachment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1600),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(900),
  );
  static const VerificationMeta _viewportJsonMeta = const VerificationMeta(
    'viewportJson',
  );
  @override
  late final GeneratedColumn<String> viewportJson = GeneratedColumn<String>(
    'viewport_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{"scale":1.0,"offsetX":0.0,"offsetY":0.0}'),
  );
  static const VerificationMeta _disclosureJsonMeta = const VerificationMeta(
    'disclosureJson',
  );
  @override
  late final GeneratedColumn<String> disclosureJson = GeneratedColumn<String>(
    'disclosure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{"tier":"public","audienceIds":[]}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    name,
    baseAttachmentId,
    width,
    height,
    viewportJson,
    disclosureJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_map_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldMapRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_attachment_id')) {
      context.handle(
        _baseAttachmentIdMeta,
        baseAttachmentId.isAcceptableOrUnknown(
          data['base_attachment_id']!,
          _baseAttachmentIdMeta,
        ),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('viewport_json')) {
      context.handle(
        _viewportJsonMeta,
        viewportJson.isAcceptableOrUnknown(
          data['viewport_json']!,
          _viewportJsonMeta,
        ),
      );
    }
    if (data.containsKey('disclosure_json')) {
      context.handle(
        _disclosureJsonMeta,
        disclosureJson.isAcceptableOrUnknown(
          data['disclosure_json']!,
          _disclosureJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorldMapRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldMapRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseAttachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_attachment_id'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      viewportJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}viewport_json'],
      )!,
      disclosureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disclosure_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorldMapRecordsTable createAlias(String alias) {
    return $WorldMapRecordsTable(attachedDatabase, alias);
  }
}

class WorldMapRecord extends DataClass implements Insertable<WorldMapRecord> {
  final String id;
  final String projectId;
  final String name;
  final String? baseAttachmentId;
  final int width;
  final int height;
  final String viewportJson;
  final String disclosureJson;
  final DateTime updatedAt;
  const WorldMapRecord({
    required this.id,
    required this.projectId,
    required this.name,
    this.baseAttachmentId,
    required this.width,
    required this.height,
    required this.viewportJson,
    required this.disclosureJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || baseAttachmentId != null) {
      map['base_attachment_id'] = Variable<String>(baseAttachmentId);
    }
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['viewport_json'] = Variable<String>(viewportJson);
    map['disclosure_json'] = Variable<String>(disclosureJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorldMapRecordsCompanion toCompanion(bool nullToAbsent) {
    return WorldMapRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      name: Value(name),
      baseAttachmentId: baseAttachmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(baseAttachmentId),
      width: Value(width),
      height: Value(height),
      viewportJson: Value(viewportJson),
      disclosureJson: Value(disclosureJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorldMapRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldMapRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      baseAttachmentId: serializer.fromJson<String?>(json['baseAttachmentId']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      viewportJson: serializer.fromJson<String>(json['viewportJson']),
      disclosureJson: serializer.fromJson<String>(json['disclosureJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'baseAttachmentId': serializer.toJson<String?>(baseAttachmentId),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'viewportJson': serializer.toJson<String>(viewportJson),
      'disclosureJson': serializer.toJson<String>(disclosureJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorldMapRecord copyWith({
    String? id,
    String? projectId,
    String? name,
    Value<String?> baseAttachmentId = const Value.absent(),
    int? width,
    int? height,
    String? viewportJson,
    String? disclosureJson,
    DateTime? updatedAt,
  }) => WorldMapRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    baseAttachmentId: baseAttachmentId.present
        ? baseAttachmentId.value
        : this.baseAttachmentId,
    width: width ?? this.width,
    height: height ?? this.height,
    viewportJson: viewportJson ?? this.viewportJson,
    disclosureJson: disclosureJson ?? this.disclosureJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WorldMapRecord copyWithCompanion(WorldMapRecordsCompanion data) {
    return WorldMapRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      baseAttachmentId: data.baseAttachmentId.present
          ? data.baseAttachmentId.value
          : this.baseAttachmentId,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      viewportJson: data.viewportJson.present
          ? data.viewportJson.value
          : this.viewportJson,
      disclosureJson: data.disclosureJson.present
          ? data.disclosureJson.value
          : this.disclosureJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldMapRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('baseAttachmentId: $baseAttachmentId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('viewportJson: $viewportJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    name,
    baseAttachmentId,
    width,
    height,
    viewportJson,
    disclosureJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldMapRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.baseAttachmentId == this.baseAttachmentId &&
          other.width == this.width &&
          other.height == this.height &&
          other.viewportJson == this.viewportJson &&
          other.disclosureJson == this.disclosureJson &&
          other.updatedAt == this.updatedAt);
}

class WorldMapRecordsCompanion extends UpdateCompanion<WorldMapRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> name;
  final Value<String?> baseAttachmentId;
  final Value<int> width;
  final Value<int> height;
  final Value<String> viewportJson;
  final Value<String> disclosureJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorldMapRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.baseAttachmentId = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.viewportJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorldMapRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String name,
    this.baseAttachmentId = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.viewportJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<WorldMapRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<String>? baseAttachmentId,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? viewportJson,
    Expression<String>? disclosureJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (baseAttachmentId != null) 'base_attachment_id': baseAttachmentId,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (viewportJson != null) 'viewport_json': viewportJson,
      if (disclosureJson != null) 'disclosure_json': disclosureJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorldMapRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? name,
    Value<String?>? baseAttachmentId,
    Value<int>? width,
    Value<int>? height,
    Value<String>? viewportJson,
    Value<String>? disclosureJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WorldMapRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      baseAttachmentId: baseAttachmentId ?? this.baseAttachmentId,
      width: width ?? this.width,
      height: height ?? this.height,
      viewportJson: viewportJson ?? this.viewportJson,
      disclosureJson: disclosureJson ?? this.disclosureJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseAttachmentId.present) {
      map['base_attachment_id'] = Variable<String>(baseAttachmentId.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (viewportJson.present) {
      map['viewport_json'] = Variable<String>(viewportJson.value);
    }
    if (disclosureJson.present) {
      map['disclosure_json'] = Variable<String>(disclosureJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldMapRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('baseAttachmentId: $baseAttachmentId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('viewportJson: $viewportJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MapLayerRecordsTable extends MapLayerRecords
    with TableInfo<$MapLayerRecordsTable, MapLayerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MapLayerRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mapIdMeta = const VerificationMeta('mapId');
  @override
  late final GeneratedColumn<String> mapId = GeneratedColumn<String>(
    'map_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('places'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _visibleMeta = const VerificationMeta(
    'visible',
  );
  @override
  late final GeneratedColumn<bool> visible = GeneratedColumn<bool>(
    'visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    mapId,
    name,
    kind,
    sortOrder,
    visible,
    locked,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'map_layer_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MapLayerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('map_id')) {
      context.handle(
        _mapIdMeta,
        mapId.isAcceptableOrUnknown(data['map_id']!, _mapIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mapIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('visible')) {
      context.handle(
        _visibleMeta,
        visible.isAcceptableOrUnknown(data['visible']!, _visibleMeta),
      );
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MapLayerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MapLayerRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      mapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}map_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      visible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}visible'],
      )!,
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MapLayerRecordsTable createAlias(String alias) {
    return $MapLayerRecordsTable(attachedDatabase, alias);
  }
}

class MapLayerRecord extends DataClass implements Insertable<MapLayerRecord> {
  final String id;
  final String projectId;
  final String mapId;
  final String name;
  final String kind;
  final int sortOrder;
  final bool visible;
  final bool locked;
  final DateTime updatedAt;
  const MapLayerRecord({
    required this.id,
    required this.projectId,
    required this.mapId,
    required this.name,
    required this.kind,
    required this.sortOrder,
    required this.visible,
    required this.locked,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['map_id'] = Variable<String>(mapId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['sort_order'] = Variable<int>(sortOrder);
    map['visible'] = Variable<bool>(visible);
    map['locked'] = Variable<bool>(locked);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MapLayerRecordsCompanion toCompanion(bool nullToAbsent) {
    return MapLayerRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      mapId: Value(mapId),
      name: Value(name),
      kind: Value(kind),
      sortOrder: Value(sortOrder),
      visible: Value(visible),
      locked: Value(locked),
      updatedAt: Value(updatedAt),
    );
  }

  factory MapLayerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MapLayerRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      mapId: serializer.fromJson<String>(json['mapId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      visible: serializer.fromJson<bool>(json['visible']),
      locked: serializer.fromJson<bool>(json['locked']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'mapId': serializer.toJson<String>(mapId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'visible': serializer.toJson<bool>(visible),
      'locked': serializer.toJson<bool>(locked),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MapLayerRecord copyWith({
    String? id,
    String? projectId,
    String? mapId,
    String? name,
    String? kind,
    int? sortOrder,
    bool? visible,
    bool? locked,
    DateTime? updatedAt,
  }) => MapLayerRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    mapId: mapId ?? this.mapId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    sortOrder: sortOrder ?? this.sortOrder,
    visible: visible ?? this.visible,
    locked: locked ?? this.locked,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MapLayerRecord copyWithCompanion(MapLayerRecordsCompanion data) {
    return MapLayerRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      mapId: data.mapId.present ? data.mapId.value : this.mapId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      visible: data.visible.present ? data.visible.value : this.visible,
      locked: data.locked.present ? data.locked.value : this.locked,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MapLayerRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('mapId: $mapId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('visible: $visible, ')
          ..write('locked: $locked, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    mapId,
    name,
    kind,
    sortOrder,
    visible,
    locked,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MapLayerRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.mapId == this.mapId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.sortOrder == this.sortOrder &&
          other.visible == this.visible &&
          other.locked == this.locked &&
          other.updatedAt == this.updatedAt);
}

class MapLayerRecordsCompanion extends UpdateCompanion<MapLayerRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> mapId;
  final Value<String> name;
  final Value<String> kind;
  final Value<int> sortOrder;
  final Value<bool> visible;
  final Value<bool> locked;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MapLayerRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.mapId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.visible = const Value.absent(),
    this.locked = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MapLayerRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String mapId,
    required String name,
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.visible = const Value.absent(),
    this.locked = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       mapId = Value(mapId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<MapLayerRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? mapId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? sortOrder,
    Expression<bool>? visible,
    Expression<bool>? locked,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (mapId != null) 'map_id': mapId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (visible != null) 'visible': visible,
      if (locked != null) 'locked': locked,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MapLayerRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? mapId,
    Value<String>? name,
    Value<String>? kind,
    Value<int>? sortOrder,
    Value<bool>? visible,
    Value<bool>? locked,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MapLayerRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      mapId: mapId ?? this.mapId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (mapId.present) {
      map['map_id'] = Variable<String>(mapId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (visible.present) {
      map['visible'] = Variable<bool>(visible.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MapLayerRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('mapId: $mapId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('visible: $visible, ')
          ..write('locked: $locked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MapFeatureRecordsTable extends MapFeatureRecords
    with TableInfo<$MapFeatureRecordsTable, MapFeatureRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MapFeatureRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mapIdMeta = const VerificationMeta('mapId');
  @override
  late final GeneratedColumn<String> mapId = GeneratedColumn<String>(
    'map_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _layerIdMeta = const VerificationMeta(
    'layerId',
  );
  @override
  late final GeneratedColumn<String> layerId = GeneratedColumn<String>(
    'layer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geometryJsonMeta = const VerificationMeta(
    'geometryJson',
  );
  @override
  late final GeneratedColumn<String> geometryJson = GeneratedColumn<String>(
    'geometry_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleJsonMeta = const VerificationMeta(
    'styleJson',
  );
  @override
  late final GeneratedColumn<String> styleJson = GeneratedColumn<String>(
    'style_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _linkedRefsJsonMeta = const VerificationMeta(
    'linkedRefsJson',
  );
  @override
  late final GeneratedColumn<String> linkedRefsJson = GeneratedColumn<String>(
    'linked_refs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _disclosureJsonMeta = const VerificationMeta(
    'disclosureJson',
  );
  @override
  late final GeneratedColumn<String> disclosureJson = GeneratedColumn<String>(
    'disclosure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{"tier":"public","audienceIds":[]}'),
  );
  static const VerificationMeta _sourceEventIdMeta = const VerificationMeta(
    'sourceEventId',
  );
  @override
  late final GeneratedColumn<String> sourceEventId = GeneratedColumn<String>(
    'source_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    mapId,
    layerId,
    kind,
    label,
    geometryJson,
    styleJson,
    linkedRefsJson,
    disclosureJson,
    sourceEventId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'map_feature_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MapFeatureRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('map_id')) {
      context.handle(
        _mapIdMeta,
        mapId.isAcceptableOrUnknown(data['map_id']!, _mapIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mapIdMeta);
    }
    if (data.containsKey('layer_id')) {
      context.handle(
        _layerIdMeta,
        layerId.isAcceptableOrUnknown(data['layer_id']!, _layerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_layerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('geometry_json')) {
      context.handle(
        _geometryJsonMeta,
        geometryJson.isAcceptableOrUnknown(
          data['geometry_json']!,
          _geometryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_geometryJsonMeta);
    }
    if (data.containsKey('style_json')) {
      context.handle(
        _styleJsonMeta,
        styleJson.isAcceptableOrUnknown(data['style_json']!, _styleJsonMeta),
      );
    }
    if (data.containsKey('linked_refs_json')) {
      context.handle(
        _linkedRefsJsonMeta,
        linkedRefsJson.isAcceptableOrUnknown(
          data['linked_refs_json']!,
          _linkedRefsJsonMeta,
        ),
      );
    }
    if (data.containsKey('disclosure_json')) {
      context.handle(
        _disclosureJsonMeta,
        disclosureJson.isAcceptableOrUnknown(
          data['disclosure_json']!,
          _disclosureJsonMeta,
        ),
      );
    }
    if (data.containsKey('source_event_id')) {
      context.handle(
        _sourceEventIdMeta,
        sourceEventId.isAcceptableOrUnknown(
          data['source_event_id']!,
          _sourceEventIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MapFeatureRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MapFeatureRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      mapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}map_id'],
      )!,
      layerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layer_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      geometryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry_json'],
      )!,
      styleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style_json'],
      )!,
      linkedRefsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_refs_json'],
      )!,
      disclosureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disclosure_json'],
      )!,
      sourceEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_event_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MapFeatureRecordsTable createAlias(String alias) {
    return $MapFeatureRecordsTable(attachedDatabase, alias);
  }
}

class MapFeatureRecord extends DataClass
    implements Insertable<MapFeatureRecord> {
  final String id;
  final String projectId;
  final String mapId;
  final String layerId;
  final String kind;
  final String label;
  final String geometryJson;
  final String styleJson;
  final String linkedRefsJson;
  final String disclosureJson;
  final String? sourceEventId;
  final DateTime updatedAt;
  const MapFeatureRecord({
    required this.id,
    required this.projectId,
    required this.mapId,
    required this.layerId,
    required this.kind,
    required this.label,
    required this.geometryJson,
    required this.styleJson,
    required this.linkedRefsJson,
    required this.disclosureJson,
    this.sourceEventId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['map_id'] = Variable<String>(mapId);
    map['layer_id'] = Variable<String>(layerId);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['geometry_json'] = Variable<String>(geometryJson);
    map['style_json'] = Variable<String>(styleJson);
    map['linked_refs_json'] = Variable<String>(linkedRefsJson);
    map['disclosure_json'] = Variable<String>(disclosureJson);
    if (!nullToAbsent || sourceEventId != null) {
      map['source_event_id'] = Variable<String>(sourceEventId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MapFeatureRecordsCompanion toCompanion(bool nullToAbsent) {
    return MapFeatureRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      mapId: Value(mapId),
      layerId: Value(layerId),
      kind: Value(kind),
      label: Value(label),
      geometryJson: Value(geometryJson),
      styleJson: Value(styleJson),
      linkedRefsJson: Value(linkedRefsJson),
      disclosureJson: Value(disclosureJson),
      sourceEventId: sourceEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEventId),
      updatedAt: Value(updatedAt),
    );
  }

  factory MapFeatureRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MapFeatureRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      mapId: serializer.fromJson<String>(json['mapId']),
      layerId: serializer.fromJson<String>(json['layerId']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      geometryJson: serializer.fromJson<String>(json['geometryJson']),
      styleJson: serializer.fromJson<String>(json['styleJson']),
      linkedRefsJson: serializer.fromJson<String>(json['linkedRefsJson']),
      disclosureJson: serializer.fromJson<String>(json['disclosureJson']),
      sourceEventId: serializer.fromJson<String?>(json['sourceEventId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'mapId': serializer.toJson<String>(mapId),
      'layerId': serializer.toJson<String>(layerId),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'geometryJson': serializer.toJson<String>(geometryJson),
      'styleJson': serializer.toJson<String>(styleJson),
      'linkedRefsJson': serializer.toJson<String>(linkedRefsJson),
      'disclosureJson': serializer.toJson<String>(disclosureJson),
      'sourceEventId': serializer.toJson<String?>(sourceEventId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MapFeatureRecord copyWith({
    String? id,
    String? projectId,
    String? mapId,
    String? layerId,
    String? kind,
    String? label,
    String? geometryJson,
    String? styleJson,
    String? linkedRefsJson,
    String? disclosureJson,
    Value<String?> sourceEventId = const Value.absent(),
    DateTime? updatedAt,
  }) => MapFeatureRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    mapId: mapId ?? this.mapId,
    layerId: layerId ?? this.layerId,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    geometryJson: geometryJson ?? this.geometryJson,
    styleJson: styleJson ?? this.styleJson,
    linkedRefsJson: linkedRefsJson ?? this.linkedRefsJson,
    disclosureJson: disclosureJson ?? this.disclosureJson,
    sourceEventId: sourceEventId.present
        ? sourceEventId.value
        : this.sourceEventId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MapFeatureRecord copyWithCompanion(MapFeatureRecordsCompanion data) {
    return MapFeatureRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      mapId: data.mapId.present ? data.mapId.value : this.mapId,
      layerId: data.layerId.present ? data.layerId.value : this.layerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      geometryJson: data.geometryJson.present
          ? data.geometryJson.value
          : this.geometryJson,
      styleJson: data.styleJson.present ? data.styleJson.value : this.styleJson,
      linkedRefsJson: data.linkedRefsJson.present
          ? data.linkedRefsJson.value
          : this.linkedRefsJson,
      disclosureJson: data.disclosureJson.present
          ? data.disclosureJson.value
          : this.disclosureJson,
      sourceEventId: data.sourceEventId.present
          ? data.sourceEventId.value
          : this.sourceEventId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MapFeatureRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('mapId: $mapId, ')
          ..write('layerId: $layerId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('geometryJson: $geometryJson, ')
          ..write('styleJson: $styleJson, ')
          ..write('linkedRefsJson: $linkedRefsJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    mapId,
    layerId,
    kind,
    label,
    geometryJson,
    styleJson,
    linkedRefsJson,
    disclosureJson,
    sourceEventId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MapFeatureRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.mapId == this.mapId &&
          other.layerId == this.layerId &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.geometryJson == this.geometryJson &&
          other.styleJson == this.styleJson &&
          other.linkedRefsJson == this.linkedRefsJson &&
          other.disclosureJson == this.disclosureJson &&
          other.sourceEventId == this.sourceEventId &&
          other.updatedAt == this.updatedAt);
}

class MapFeatureRecordsCompanion extends UpdateCompanion<MapFeatureRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> mapId;
  final Value<String> layerId;
  final Value<String> kind;
  final Value<String> label;
  final Value<String> geometryJson;
  final Value<String> styleJson;
  final Value<String> linkedRefsJson;
  final Value<String> disclosureJson;
  final Value<String?> sourceEventId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MapFeatureRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.mapId = const Value.absent(),
    this.layerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.geometryJson = const Value.absent(),
    this.styleJson = const Value.absent(),
    this.linkedRefsJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.sourceEventId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MapFeatureRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String mapId,
    required String layerId,
    required String kind,
    required String label,
    required String geometryJson,
    this.styleJson = const Value.absent(),
    this.linkedRefsJson = const Value.absent(),
    this.disclosureJson = const Value.absent(),
    this.sourceEventId = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       mapId = Value(mapId),
       layerId = Value(layerId),
       kind = Value(kind),
       label = Value(label),
       geometryJson = Value(geometryJson),
       updatedAt = Value(updatedAt);
  static Insertable<MapFeatureRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? mapId,
    Expression<String>? layerId,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? geometryJson,
    Expression<String>? styleJson,
    Expression<String>? linkedRefsJson,
    Expression<String>? disclosureJson,
    Expression<String>? sourceEventId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (mapId != null) 'map_id': mapId,
      if (layerId != null) 'layer_id': layerId,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (geometryJson != null) 'geometry_json': geometryJson,
      if (styleJson != null) 'style_json': styleJson,
      if (linkedRefsJson != null) 'linked_refs_json': linkedRefsJson,
      if (disclosureJson != null) 'disclosure_json': disclosureJson,
      if (sourceEventId != null) 'source_event_id': sourceEventId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MapFeatureRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? mapId,
    Value<String>? layerId,
    Value<String>? kind,
    Value<String>? label,
    Value<String>? geometryJson,
    Value<String>? styleJson,
    Value<String>? linkedRefsJson,
    Value<String>? disclosureJson,
    Value<String?>? sourceEventId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MapFeatureRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      mapId: mapId ?? this.mapId,
      layerId: layerId ?? this.layerId,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      geometryJson: geometryJson ?? this.geometryJson,
      styleJson: styleJson ?? this.styleJson,
      linkedRefsJson: linkedRefsJson ?? this.linkedRefsJson,
      disclosureJson: disclosureJson ?? this.disclosureJson,
      sourceEventId: sourceEventId ?? this.sourceEventId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (mapId.present) {
      map['map_id'] = Variable<String>(mapId.value);
    }
    if (layerId.present) {
      map['layer_id'] = Variable<String>(layerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (geometryJson.present) {
      map['geometry_json'] = Variable<String>(geometryJson.value);
    }
    if (styleJson.present) {
      map['style_json'] = Variable<String>(styleJson.value);
    }
    if (linkedRefsJson.present) {
      map['linked_refs_json'] = Variable<String>(linkedRefsJson.value);
    }
    if (disclosureJson.present) {
      map['disclosure_json'] = Variable<String>(disclosureJson.value);
    }
    if (sourceEventId.present) {
      map['source_event_id'] = Variable<String>(sourceEventId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MapFeatureRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('mapId: $mapId, ')
          ..write('layerId: $layerId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('geometryJson: $geometryJson, ')
          ..write('styleJson: $styleJson, ')
          ..write('linkedRefsJson: $linkedRefsJson, ')
          ..write('disclosureJson: $disclosureJson, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ManuscriptRecordsTable extends ManuscriptRecords
    with TableInfo<$ManuscriptRecordsTable, ManuscriptRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManuscriptRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _synopsisMeta = const VerificationMeta(
    'synopsis',
  );
  @override
  late final GeneratedColumn<String> synopsis = GeneratedColumn<String>(
    'synopsis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _sourceBranchIdMeta = const VerificationMeta(
    'sourceBranchId',
  );
  @override
  late final GeneratedColumn<String> sourceBranchId = GeneratedColumn<String>(
    'source_branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    title,
    synopsis,
    status,
    sourceBranchId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manuscript_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ManuscriptRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('synopsis')) {
      context.handle(
        _synopsisMeta,
        synopsis.isAcceptableOrUnknown(data['synopsis']!, _synopsisMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('source_branch_id')) {
      context.handle(
        _sourceBranchIdMeta,
        sourceBranchId.isAcceptableOrUnknown(
          data['source_branch_id']!,
          _sourceBranchIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ManuscriptRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ManuscriptRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      synopsis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synopsis'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sourceBranchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_branch_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ManuscriptRecordsTable createAlias(String alias) {
    return $ManuscriptRecordsTable(attachedDatabase, alias);
  }
}

class ManuscriptRecord extends DataClass
    implements Insertable<ManuscriptRecord> {
  final String id;
  final String projectId;
  final String title;
  final String synopsis;
  final String status;
  final String? sourceBranchId;
  final DateTime updatedAt;
  const ManuscriptRecord({
    required this.id,
    required this.projectId,
    required this.title,
    required this.synopsis,
    required this.status,
    this.sourceBranchId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['title'] = Variable<String>(title);
    map['synopsis'] = Variable<String>(synopsis);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sourceBranchId != null) {
      map['source_branch_id'] = Variable<String>(sourceBranchId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ManuscriptRecordsCompanion toCompanion(bool nullToAbsent) {
    return ManuscriptRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      title: Value(title),
      synopsis: Value(synopsis),
      status: Value(status),
      sourceBranchId: sourceBranchId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceBranchId),
      updatedAt: Value(updatedAt),
    );
  }

  factory ManuscriptRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ManuscriptRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      title: serializer.fromJson<String>(json['title']),
      synopsis: serializer.fromJson<String>(json['synopsis']),
      status: serializer.fromJson<String>(json['status']),
      sourceBranchId: serializer.fromJson<String?>(json['sourceBranchId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'title': serializer.toJson<String>(title),
      'synopsis': serializer.toJson<String>(synopsis),
      'status': serializer.toJson<String>(status),
      'sourceBranchId': serializer.toJson<String?>(sourceBranchId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ManuscriptRecord copyWith({
    String? id,
    String? projectId,
    String? title,
    String? synopsis,
    String? status,
    Value<String?> sourceBranchId = const Value.absent(),
    DateTime? updatedAt,
  }) => ManuscriptRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    title: title ?? this.title,
    synopsis: synopsis ?? this.synopsis,
    status: status ?? this.status,
    sourceBranchId: sourceBranchId.present
        ? sourceBranchId.value
        : this.sourceBranchId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ManuscriptRecord copyWithCompanion(ManuscriptRecordsCompanion data) {
    return ManuscriptRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      title: data.title.present ? data.title.value : this.title,
      synopsis: data.synopsis.present ? data.synopsis.value : this.synopsis,
      status: data.status.present ? data.status.value : this.status,
      sourceBranchId: data.sourceBranchId.present
          ? data.sourceBranchId.value
          : this.sourceBranchId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ManuscriptRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('synopsis: $synopsis, ')
          ..write('status: $status, ')
          ..write('sourceBranchId: $sourceBranchId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    title,
    synopsis,
    status,
    sourceBranchId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ManuscriptRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.title == this.title &&
          other.synopsis == this.synopsis &&
          other.status == this.status &&
          other.sourceBranchId == this.sourceBranchId &&
          other.updatedAt == this.updatedAt);
}

class ManuscriptRecordsCompanion extends UpdateCompanion<ManuscriptRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> title;
  final Value<String> synopsis;
  final Value<String> status;
  final Value<String?> sourceBranchId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ManuscriptRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.title = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.status = const Value.absent(),
    this.sourceBranchId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ManuscriptRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String title,
    this.synopsis = const Value.absent(),
    this.status = const Value.absent(),
    this.sourceBranchId = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<ManuscriptRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? title,
    Expression<String>? synopsis,
    Expression<String>? status,
    Expression<String>? sourceBranchId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (title != null) 'title': title,
      if (synopsis != null) 'synopsis': synopsis,
      if (status != null) 'status': status,
      if (sourceBranchId != null) 'source_branch_id': sourceBranchId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ManuscriptRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? title,
    Value<String>? synopsis,
    Value<String>? status,
    Value<String?>? sourceBranchId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ManuscriptRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      synopsis: synopsis ?? this.synopsis,
      status: status ?? this.status,
      sourceBranchId: sourceBranchId ?? this.sourceBranchId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (synopsis.present) {
      map['synopsis'] = Variable<String>(synopsis.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sourceBranchId.present) {
      map['source_branch_id'] = Variable<String>(sourceBranchId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManuscriptRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('synopsis: $synopsis, ')
          ..write('status: $status, ')
          ..write('sourceBranchId: $sourceBranchId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ManuscriptSectionRecordsTable extends ManuscriptSectionRecords
    with TableInfo<$ManuscriptSectionRecordsTable, ManuscriptSectionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManuscriptSectionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _manuscriptIdMeta = const VerificationMeta(
    'manuscriptId',
  );
  @override
  late final GeneratedColumn<String> manuscriptId = GeneratedColumn<String>(
    'manuscript_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentSectionIdMeta = const VerificationMeta(
    'parentSectionId',
  );
  @override
  late final GeneratedColumn<String> parentSectionId = GeneratedColumn<String>(
    'parent_section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMarkdownMeta = const VerificationMeta(
    'bodyMarkdown',
  );
  @override
  late final GeneratedColumn<String> bodyMarkdown = GeneratedColumn<String>(
    'body_markdown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _linkedRefsJsonMeta = const VerificationMeta(
    'linkedRefsJson',
  );
  @override
  late final GeneratedColumn<String> linkedRefsJson = GeneratedColumn<String>(
    'linked_refs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sourceBranchIdMeta = const VerificationMeta(
    'sourceBranchId',
  );
  @override
  late final GeneratedColumn<String> sourceBranchId = GeneratedColumn<String>(
    'source_branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    manuscriptId,
    parentSectionId,
    sortOrder,
    title,
    bodyMarkdown,
    notes,
    status,
    linkedRefsJson,
    sourceBranchId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manuscript_section_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ManuscriptSectionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('manuscript_id')) {
      context.handle(
        _manuscriptIdMeta,
        manuscriptId.isAcceptableOrUnknown(
          data['manuscript_id']!,
          _manuscriptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manuscriptIdMeta);
    }
    if (data.containsKey('parent_section_id')) {
      context.handle(
        _parentSectionIdMeta,
        parentSectionId.isAcceptableOrUnknown(
          data['parent_section_id']!,
          _parentSectionIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body_markdown')) {
      context.handle(
        _bodyMarkdownMeta,
        bodyMarkdown.isAcceptableOrUnknown(
          data['body_markdown']!,
          _bodyMarkdownMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('linked_refs_json')) {
      context.handle(
        _linkedRefsJsonMeta,
        linkedRefsJson.isAcceptableOrUnknown(
          data['linked_refs_json']!,
          _linkedRefsJsonMeta,
        ),
      );
    }
    if (data.containsKey('source_branch_id')) {
      context.handle(
        _sourceBranchIdMeta,
        sourceBranchId.isAcceptableOrUnknown(
          data['source_branch_id']!,
          _sourceBranchIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ManuscriptSectionRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ManuscriptSectionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      manuscriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manuscript_id'],
      )!,
      parentSectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_section_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      bodyMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_markdown'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      linkedRefsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_refs_json'],
      )!,
      sourceBranchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_branch_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ManuscriptSectionRecordsTable createAlias(String alias) {
    return $ManuscriptSectionRecordsTable(attachedDatabase, alias);
  }
}

class ManuscriptSectionRecord extends DataClass
    implements Insertable<ManuscriptSectionRecord> {
  final String id;
  final String projectId;
  final String manuscriptId;
  final String? parentSectionId;
  final int sortOrder;
  final String title;
  final String bodyMarkdown;
  final String notes;
  final String status;
  final String linkedRefsJson;
  final String? sourceBranchId;
  final DateTime updatedAt;
  const ManuscriptSectionRecord({
    required this.id,
    required this.projectId,
    required this.manuscriptId,
    this.parentSectionId,
    required this.sortOrder,
    required this.title,
    required this.bodyMarkdown,
    required this.notes,
    required this.status,
    required this.linkedRefsJson,
    this.sourceBranchId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['manuscript_id'] = Variable<String>(manuscriptId);
    if (!nullToAbsent || parentSectionId != null) {
      map['parent_section_id'] = Variable<String>(parentSectionId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['title'] = Variable<String>(title);
    map['body_markdown'] = Variable<String>(bodyMarkdown);
    map['notes'] = Variable<String>(notes);
    map['status'] = Variable<String>(status);
    map['linked_refs_json'] = Variable<String>(linkedRefsJson);
    if (!nullToAbsent || sourceBranchId != null) {
      map['source_branch_id'] = Variable<String>(sourceBranchId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ManuscriptSectionRecordsCompanion toCompanion(bool nullToAbsent) {
    return ManuscriptSectionRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      manuscriptId: Value(manuscriptId),
      parentSectionId: parentSectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentSectionId),
      sortOrder: Value(sortOrder),
      title: Value(title),
      bodyMarkdown: Value(bodyMarkdown),
      notes: Value(notes),
      status: Value(status),
      linkedRefsJson: Value(linkedRefsJson),
      sourceBranchId: sourceBranchId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceBranchId),
      updatedAt: Value(updatedAt),
    );
  }

  factory ManuscriptSectionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ManuscriptSectionRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      manuscriptId: serializer.fromJson<String>(json['manuscriptId']),
      parentSectionId: serializer.fromJson<String?>(json['parentSectionId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      title: serializer.fromJson<String>(json['title']),
      bodyMarkdown: serializer.fromJson<String>(json['bodyMarkdown']),
      notes: serializer.fromJson<String>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      linkedRefsJson: serializer.fromJson<String>(json['linkedRefsJson']),
      sourceBranchId: serializer.fromJson<String?>(json['sourceBranchId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'manuscriptId': serializer.toJson<String>(manuscriptId),
      'parentSectionId': serializer.toJson<String?>(parentSectionId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'title': serializer.toJson<String>(title),
      'bodyMarkdown': serializer.toJson<String>(bodyMarkdown),
      'notes': serializer.toJson<String>(notes),
      'status': serializer.toJson<String>(status),
      'linkedRefsJson': serializer.toJson<String>(linkedRefsJson),
      'sourceBranchId': serializer.toJson<String?>(sourceBranchId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ManuscriptSectionRecord copyWith({
    String? id,
    String? projectId,
    String? manuscriptId,
    Value<String?> parentSectionId = const Value.absent(),
    int? sortOrder,
    String? title,
    String? bodyMarkdown,
    String? notes,
    String? status,
    String? linkedRefsJson,
    Value<String?> sourceBranchId = const Value.absent(),
    DateTime? updatedAt,
  }) => ManuscriptSectionRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    manuscriptId: manuscriptId ?? this.manuscriptId,
    parentSectionId: parentSectionId.present
        ? parentSectionId.value
        : this.parentSectionId,
    sortOrder: sortOrder ?? this.sortOrder,
    title: title ?? this.title,
    bodyMarkdown: bodyMarkdown ?? this.bodyMarkdown,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    linkedRefsJson: linkedRefsJson ?? this.linkedRefsJson,
    sourceBranchId: sourceBranchId.present
        ? sourceBranchId.value
        : this.sourceBranchId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ManuscriptSectionRecord copyWithCompanion(
    ManuscriptSectionRecordsCompanion data,
  ) {
    return ManuscriptSectionRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      manuscriptId: data.manuscriptId.present
          ? data.manuscriptId.value
          : this.manuscriptId,
      parentSectionId: data.parentSectionId.present
          ? data.parentSectionId.value
          : this.parentSectionId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      title: data.title.present ? data.title.value : this.title,
      bodyMarkdown: data.bodyMarkdown.present
          ? data.bodyMarkdown.value
          : this.bodyMarkdown,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      linkedRefsJson: data.linkedRefsJson.present
          ? data.linkedRefsJson.value
          : this.linkedRefsJson,
      sourceBranchId: data.sourceBranchId.present
          ? data.sourceBranchId.value
          : this.sourceBranchId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ManuscriptSectionRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('manuscriptId: $manuscriptId, ')
          ..write('parentSectionId: $parentSectionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('title: $title, ')
          ..write('bodyMarkdown: $bodyMarkdown, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('linkedRefsJson: $linkedRefsJson, ')
          ..write('sourceBranchId: $sourceBranchId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    manuscriptId,
    parentSectionId,
    sortOrder,
    title,
    bodyMarkdown,
    notes,
    status,
    linkedRefsJson,
    sourceBranchId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ManuscriptSectionRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.manuscriptId == this.manuscriptId &&
          other.parentSectionId == this.parentSectionId &&
          other.sortOrder == this.sortOrder &&
          other.title == this.title &&
          other.bodyMarkdown == this.bodyMarkdown &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.linkedRefsJson == this.linkedRefsJson &&
          other.sourceBranchId == this.sourceBranchId &&
          other.updatedAt == this.updatedAt);
}

class ManuscriptSectionRecordsCompanion
    extends UpdateCompanion<ManuscriptSectionRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> manuscriptId;
  final Value<String?> parentSectionId;
  final Value<int> sortOrder;
  final Value<String> title;
  final Value<String> bodyMarkdown;
  final Value<String> notes;
  final Value<String> status;
  final Value<String> linkedRefsJson;
  final Value<String?> sourceBranchId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ManuscriptSectionRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.manuscriptId = const Value.absent(),
    this.parentSectionId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.title = const Value.absent(),
    this.bodyMarkdown = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.linkedRefsJson = const Value.absent(),
    this.sourceBranchId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ManuscriptSectionRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String manuscriptId,
    this.parentSectionId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required String title,
    this.bodyMarkdown = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.linkedRefsJson = const Value.absent(),
    this.sourceBranchId = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       manuscriptId = Value(manuscriptId),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<ManuscriptSectionRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? manuscriptId,
    Expression<String>? parentSectionId,
    Expression<int>? sortOrder,
    Expression<String>? title,
    Expression<String>? bodyMarkdown,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<String>? linkedRefsJson,
    Expression<String>? sourceBranchId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (manuscriptId != null) 'manuscript_id': manuscriptId,
      if (parentSectionId != null) 'parent_section_id': parentSectionId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (title != null) 'title': title,
      if (bodyMarkdown != null) 'body_markdown': bodyMarkdown,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (linkedRefsJson != null) 'linked_refs_json': linkedRefsJson,
      if (sourceBranchId != null) 'source_branch_id': sourceBranchId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ManuscriptSectionRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? manuscriptId,
    Value<String?>? parentSectionId,
    Value<int>? sortOrder,
    Value<String>? title,
    Value<String>? bodyMarkdown,
    Value<String>? notes,
    Value<String>? status,
    Value<String>? linkedRefsJson,
    Value<String?>? sourceBranchId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ManuscriptSectionRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      manuscriptId: manuscriptId ?? this.manuscriptId,
      parentSectionId: parentSectionId ?? this.parentSectionId,
      sortOrder: sortOrder ?? this.sortOrder,
      title: title ?? this.title,
      bodyMarkdown: bodyMarkdown ?? this.bodyMarkdown,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      linkedRefsJson: linkedRefsJson ?? this.linkedRefsJson,
      sourceBranchId: sourceBranchId ?? this.sourceBranchId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (manuscriptId.present) {
      map['manuscript_id'] = Variable<String>(manuscriptId.value);
    }
    if (parentSectionId.present) {
      map['parent_section_id'] = Variable<String>(parentSectionId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (bodyMarkdown.present) {
      map['body_markdown'] = Variable<String>(bodyMarkdown.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (linkedRefsJson.present) {
      map['linked_refs_json'] = Variable<String>(linkedRefsJson.value);
    }
    if (sourceBranchId.present) {
      map['source_branch_id'] = Variable<String>(sourceBranchId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManuscriptSectionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('manuscriptId: $manuscriptId, ')
          ..write('parentSectionId: $parentSectionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('title: $title, ')
          ..write('bodyMarkdown: $bodyMarkdown, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('linkedRefsJson: $linkedRefsJson, ')
          ..write('sourceBranchId: $sourceBranchId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProjectRecordsTable projectRecords = $ProjectRecordsTable(this);
  late final $BranchRecordsTable branchRecords = $BranchRecordsTable(this);
  late final $CanonDocumentRecordsTable canonDocumentRecords =
      $CanonDocumentRecordsTable(this);
  late final $EntityTypeRecordsTable entityTypeRecords =
      $EntityTypeRecordsTable(this);
  late final $WorldEntityRecordsTable worldEntityRecords =
      $WorldEntityRecordsTable(this);
  late final $RelationRecordsTable relationRecords = $RelationRecordsTable(
    this,
  );
  late final $RuleRecordsTable ruleRecords = $RuleRecordsTable(this);
  late final $SimulationRunRecordsTable simulationRunRecords =
      $SimulationRunRecordsTable(this);
  late final $MemorySummaryRecordsTable memorySummaryRecords =
      $MemorySummaryRecordsTable(this);
  late final $ActionProposalRecordsTable actionProposalRecords =
      $ActionProposalRecordsTable(this);
  late final $WorldEventRecordsTable worldEventRecords =
      $WorldEventRecordsTable(this);
  late final $KnowledgeRecordsTable knowledgeRecords = $KnowledgeRecordsTable(
    this,
  );
  late final $AttachmentRecordsTable attachmentRecords =
      $AttachmentRecordsTable(this);
  late final $ProviderProfileRecordsTable providerProfileRecords =
      $ProviderProfileRecordsTable(this);
  late final $CheckpointRecordsTable checkpointRecords =
      $CheckpointRecordsTable(this);
  late final $ModelPriceRecordsTable modelPriceRecords =
      $ModelPriceRecordsTable(this);
  late final $AutoRunRecordsTable autoRunRecords = $AutoRunRecordsTable(this);
  late final $ModelUsageRecordsTable modelUsageRecords =
      $ModelUsageRecordsTable(this);
  late final $ArchiveImportRecordsTable archiveImportRecords =
      $ArchiveImportRecordsTable(this);
  late final $SchemaMigrationRecordsTable schemaMigrationRecords =
      $SchemaMigrationRecordsTable(this);
  late final $AppPreferenceRecordsTable appPreferenceRecords =
      $AppPreferenceRecordsTable(this);
  late final $ProjectPresentationRecordsTable projectPresentationRecords =
      $ProjectPresentationRecordsTable(this);
  late final $VisualAssetBindingRecordsTable visualAssetBindingRecords =
      $VisualAssetBindingRecordsTable(this);
  late final $WorkspaceDraftRecordsTable workspaceDraftRecords =
      $WorkspaceDraftRecordsTable(this);
  late final $ChatChannelRecordsTable chatChannelRecords =
      $ChatChannelRecordsTable(this);
  late final $ChatMessageRecordsTable chatMessageRecords =
      $ChatMessageRecordsTable(this);
  late final $InteractionRecordsTable interactionRecords =
      $InteractionRecordsTable(this);
  late final $WorldMapRecordsTable worldMapRecords = $WorldMapRecordsTable(
    this,
  );
  late final $MapLayerRecordsTable mapLayerRecords = $MapLayerRecordsTable(
    this,
  );
  late final $MapFeatureRecordsTable mapFeatureRecords =
      $MapFeatureRecordsTable(this);
  late final $ManuscriptRecordsTable manuscriptRecords =
      $ManuscriptRecordsTable(this);
  late final $ManuscriptSectionRecordsTable manuscriptSectionRecords =
      $ManuscriptSectionRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    projectRecords,
    branchRecords,
    canonDocumentRecords,
    entityTypeRecords,
    worldEntityRecords,
    relationRecords,
    ruleRecords,
    simulationRunRecords,
    memorySummaryRecords,
    actionProposalRecords,
    worldEventRecords,
    knowledgeRecords,
    attachmentRecords,
    providerProfileRecords,
    checkpointRecords,
    modelPriceRecords,
    autoRunRecords,
    modelUsageRecords,
    archiveImportRecords,
    schemaMigrationRecords,
    appPreferenceRecords,
    projectPresentationRecords,
    visualAssetBindingRecords,
    workspaceDraftRecords,
    chatChannelRecords,
    chatMessageRecords,
    interactionRecords,
    worldMapRecords,
    mapLayerRecords,
    mapFeatureRecords,
    manuscriptRecords,
    manuscriptSectionRecords,
  ];
}

typedef $$ProjectRecordsTableCreateCompanionBuilder =
    ProjectRecordsCompanion Function({
      required String id,
      required String name,
      Value<String> description,
      required String currentBranchId,
      required String settingsJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProjectRecordsTableUpdateCompanionBuilder =
    ProjectRecordsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> currentBranchId,
      Value<String> settingsJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProjectRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectRecordsTable> {
  $$ProjectRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentBranchId => $composableBuilder(
    column: $table.currentBranchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectRecordsTable> {
  $$ProjectRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentBranchId => $composableBuilder(
    column: $table.currentBranchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectRecordsTable> {
  $$ProjectRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentBranchId => $composableBuilder(
    column: $table.currentBranchId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProjectRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectRecordsTable,
          ProjectRecord,
          $$ProjectRecordsTableFilterComposer,
          $$ProjectRecordsTableOrderingComposer,
          $$ProjectRecordsTableAnnotationComposer,
          $$ProjectRecordsTableCreateCompanionBuilder,
          $$ProjectRecordsTableUpdateCompanionBuilder,
          (
            ProjectRecord,
            BaseReferences<_$AppDatabase, $ProjectRecordsTable, ProjectRecord>,
          ),
          ProjectRecord,
          PrefetchHooks Function()
        > {
  $$ProjectRecordsTableTableManager(
    _$AppDatabase db,
    $ProjectRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> currentBranchId = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectRecordsCompanion(
                id: id,
                name: name,
                description: description,
                currentBranchId: currentBranchId,
                settingsJson: settingsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> description = const Value.absent(),
                required String currentBranchId,
                required String settingsJson,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProjectRecordsCompanion.insert(
                id: id,
                name: name,
                description: description,
                currentBranchId: currentBranchId,
                settingsJson: settingsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectRecordsTable,
      ProjectRecord,
      $$ProjectRecordsTableFilterComposer,
      $$ProjectRecordsTableOrderingComposer,
      $$ProjectRecordsTableAnnotationComposer,
      $$ProjectRecordsTableCreateCompanionBuilder,
      $$ProjectRecordsTableUpdateCompanionBuilder,
      (
        ProjectRecord,
        BaseReferences<_$AppDatabase, $ProjectRecordsTable, ProjectRecord>,
      ),
      ProjectRecord,
      PrefetchHooks Function()
    >;
typedef $$BranchRecordsTableCreateCompanionBuilder =
    BranchRecordsCompanion Function({
      required String id,
      required String projectId,
      required String name,
      Value<String?> parentBranchId,
      Value<String?> forkEventId,
      Value<int?> forkSequence,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$BranchRecordsTableUpdateCompanionBuilder =
    BranchRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> name,
      Value<String?> parentBranchId,
      Value<String?> forkEventId,
      Value<int?> forkSequence,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$BranchRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $BranchRecordsTable> {
  $$BranchRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentBranchId => $composableBuilder(
    column: $table.parentBranchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forkEventId => $composableBuilder(
    column: $table.forkEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get forkSequence => $composableBuilder(
    column: $table.forkSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BranchRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $BranchRecordsTable> {
  $$BranchRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentBranchId => $composableBuilder(
    column: $table.parentBranchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forkEventId => $composableBuilder(
    column: $table.forkEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get forkSequence => $composableBuilder(
    column: $table.forkSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BranchRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BranchRecordsTable> {
  $$BranchRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get parentBranchId => $composableBuilder(
    column: $table.parentBranchId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get forkEventId => $composableBuilder(
    column: $table.forkEventId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get forkSequence => $composableBuilder(
    column: $table.forkSequence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BranchRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BranchRecordsTable,
          BranchRecord,
          $$BranchRecordsTableFilterComposer,
          $$BranchRecordsTableOrderingComposer,
          $$BranchRecordsTableAnnotationComposer,
          $$BranchRecordsTableCreateCompanionBuilder,
          $$BranchRecordsTableUpdateCompanionBuilder,
          (
            BranchRecord,
            BaseReferences<_$AppDatabase, $BranchRecordsTable, BranchRecord>,
          ),
          BranchRecord,
          PrefetchHooks Function()
        > {
  $$BranchRecordsTableTableManager(_$AppDatabase db, $BranchRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BranchRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BranchRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BranchRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> parentBranchId = const Value.absent(),
                Value<String?> forkEventId = const Value.absent(),
                Value<int?> forkSequence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BranchRecordsCompanion(
                id: id,
                projectId: projectId,
                name: name,
                parentBranchId: parentBranchId,
                forkEventId: forkEventId,
                forkSequence: forkSequence,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String name,
                Value<String?> parentBranchId = const Value.absent(),
                Value<String?> forkEventId = const Value.absent(),
                Value<int?> forkSequence = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BranchRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                name: name,
                parentBranchId: parentBranchId,
                forkEventId: forkEventId,
                forkSequence: forkSequence,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BranchRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BranchRecordsTable,
      BranchRecord,
      $$BranchRecordsTableFilterComposer,
      $$BranchRecordsTableOrderingComposer,
      $$BranchRecordsTableAnnotationComposer,
      $$BranchRecordsTableCreateCompanionBuilder,
      $$BranchRecordsTableUpdateCompanionBuilder,
      (
        BranchRecord,
        BaseReferences<_$AppDatabase, $BranchRecordsTable, BranchRecord>,
      ),
      BranchRecord,
      PrefetchHooks Function()
    >;
typedef $$CanonDocumentRecordsTableCreateCompanionBuilder =
    CanonDocumentRecordsCompanion Function({
      required String id,
      required String projectId,
      required String title,
      Value<String> body,
      required String status,
      Value<String> disclosureJson,
      Value<int> sortOrder,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CanonDocumentRecordsTableUpdateCompanionBuilder =
    CanonDocumentRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> title,
      Value<String> body,
      Value<String> status,
      Value<String> disclosureJson,
      Value<int> sortOrder,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CanonDocumentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CanonDocumentRecordsTable> {
  $$CanonDocumentRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CanonDocumentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CanonDocumentRecordsTable> {
  $$CanonDocumentRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CanonDocumentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CanonDocumentRecordsTable> {
  $$CanonDocumentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CanonDocumentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CanonDocumentRecordsTable,
          CanonDocumentRecord,
          $$CanonDocumentRecordsTableFilterComposer,
          $$CanonDocumentRecordsTableOrderingComposer,
          $$CanonDocumentRecordsTableAnnotationComposer,
          $$CanonDocumentRecordsTableCreateCompanionBuilder,
          $$CanonDocumentRecordsTableUpdateCompanionBuilder,
          (
            CanonDocumentRecord,
            BaseReferences<
              _$AppDatabase,
              $CanonDocumentRecordsTable,
              CanonDocumentRecord
            >,
          ),
          CanonDocumentRecord,
          PrefetchHooks Function()
        > {
  $$CanonDocumentRecordsTableTableManager(
    _$AppDatabase db,
    $CanonDocumentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CanonDocumentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CanonDocumentRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CanonDocumentRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CanonDocumentRecordsCompanion(
                id: id,
                projectId: projectId,
                title: title,
                body: body,
                status: status,
                disclosureJson: disclosureJson,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String title,
                Value<String> body = const Value.absent(),
                required String status,
                Value<String> disclosureJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CanonDocumentRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                title: title,
                body: body,
                status: status,
                disclosureJson: disclosureJson,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CanonDocumentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CanonDocumentRecordsTable,
      CanonDocumentRecord,
      $$CanonDocumentRecordsTableFilterComposer,
      $$CanonDocumentRecordsTableOrderingComposer,
      $$CanonDocumentRecordsTableAnnotationComposer,
      $$CanonDocumentRecordsTableCreateCompanionBuilder,
      $$CanonDocumentRecordsTableUpdateCompanionBuilder,
      (
        CanonDocumentRecord,
        BaseReferences<
          _$AppDatabase,
          $CanonDocumentRecordsTable,
          CanonDocumentRecord
        >,
      ),
      CanonDocumentRecord,
      PrefetchHooks Function()
    >;
typedef $$EntityTypeRecordsTableCreateCompanionBuilder =
    EntityTypeRecordsCompanion Function({
      required String id,
      required String projectId,
      required String name,
      Value<String> icon,
      Value<String> description,
      required String fieldsJson,
      Value<int> rowid,
    });
typedef $$EntityTypeRecordsTableUpdateCompanionBuilder =
    EntityTypeRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> name,
      Value<String> icon,
      Value<String> description,
      Value<String> fieldsJson,
      Value<int> rowid,
    });

class $$EntityTypeRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $EntityTypeRecordsTable> {
  $$EntityTypeRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntityTypeRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityTypeRecordsTable> {
  $$EntityTypeRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntityTypeRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityTypeRecordsTable> {
  $$EntityTypeRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => column,
  );
}

class $$EntityTypeRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityTypeRecordsTable,
          EntityTypeRecord,
          $$EntityTypeRecordsTableFilterComposer,
          $$EntityTypeRecordsTableOrderingComposer,
          $$EntityTypeRecordsTableAnnotationComposer,
          $$EntityTypeRecordsTableCreateCompanionBuilder,
          $$EntityTypeRecordsTableUpdateCompanionBuilder,
          (
            EntityTypeRecord,
            BaseReferences<
              _$AppDatabase,
              $EntityTypeRecordsTable,
              EntityTypeRecord
            >,
          ),
          EntityTypeRecord,
          PrefetchHooks Function()
        > {
  $$EntityTypeRecordsTableTableManager(
    _$AppDatabase db,
    $EntityTypeRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityTypeRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityTypeRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityTypeRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> fieldsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityTypeRecordsCompanion(
                id: id,
                projectId: projectId,
                name: name,
                icon: icon,
                description: description,
                fieldsJson: fieldsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String name,
                Value<String> icon = const Value.absent(),
                Value<String> description = const Value.absent(),
                required String fieldsJson,
                Value<int> rowid = const Value.absent(),
              }) => EntityTypeRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                name: name,
                icon: icon,
                description: description,
                fieldsJson: fieldsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntityTypeRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityTypeRecordsTable,
      EntityTypeRecord,
      $$EntityTypeRecordsTableFilterComposer,
      $$EntityTypeRecordsTableOrderingComposer,
      $$EntityTypeRecordsTableAnnotationComposer,
      $$EntityTypeRecordsTableCreateCompanionBuilder,
      $$EntityTypeRecordsTableUpdateCompanionBuilder,
      (
        EntityTypeRecord,
        BaseReferences<
          _$AppDatabase,
          $EntityTypeRecordsTable,
          EntityTypeRecord
        >,
      ),
      EntityTypeRecord,
      PrefetchHooks Function()
    >;
typedef $$WorldEntityRecordsTableCreateCompanionBuilder =
    WorldEntityRecordsCompanion Function({
      required String id,
      required String projectId,
      required String typeId,
      required String name,
      Value<String> summary,
      required String valuesJson,
      required String tagsJson,
      required String seatJson,
      Value<String> playPolicyJson,
      Value<String> disclosureJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WorldEntityRecordsTableUpdateCompanionBuilder =
    WorldEntityRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> typeId,
      Value<String> name,
      Value<String> summary,
      Value<String> valuesJson,
      Value<String> tagsJson,
      Value<String> seatJson,
      Value<String> playPolicyJson,
      Value<String> disclosureJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WorldEntityRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WorldEntityRecordsTable> {
  $$WorldEntityRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seatJson => $composableBuilder(
    column: $table.seatJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playPolicyJson => $composableBuilder(
    column: $table.playPolicyJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorldEntityRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldEntityRecordsTable> {
  $$WorldEntityRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seatJson => $composableBuilder(
    column: $table.seatJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playPolicyJson => $composableBuilder(
    column: $table.playPolicyJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorldEntityRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldEntityRecordsTable> {
  $$WorldEntityRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get typeId =>
      $composableBuilder(column: $table.typeId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get seatJson =>
      $composableBuilder(column: $table.seatJson, builder: (column) => column);

  GeneratedColumn<String> get playPolicyJson => $composableBuilder(
    column: $table.playPolicyJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorldEntityRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldEntityRecordsTable,
          WorldEntityRecord,
          $$WorldEntityRecordsTableFilterComposer,
          $$WorldEntityRecordsTableOrderingComposer,
          $$WorldEntityRecordsTableAnnotationComposer,
          $$WorldEntityRecordsTableCreateCompanionBuilder,
          $$WorldEntityRecordsTableUpdateCompanionBuilder,
          (
            WorldEntityRecord,
            BaseReferences<
              _$AppDatabase,
              $WorldEntityRecordsTable,
              WorldEntityRecord
            >,
          ),
          WorldEntityRecord,
          PrefetchHooks Function()
        > {
  $$WorldEntityRecordsTableTableManager(
    _$AppDatabase db,
    $WorldEntityRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldEntityRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldEntityRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldEntityRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> typeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> valuesJson = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> seatJson = const Value.absent(),
                Value<String> playPolicyJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldEntityRecordsCompanion(
                id: id,
                projectId: projectId,
                typeId: typeId,
                name: name,
                summary: summary,
                valuesJson: valuesJson,
                tagsJson: tagsJson,
                seatJson: seatJson,
                playPolicyJson: playPolicyJson,
                disclosureJson: disclosureJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String typeId,
                required String name,
                Value<String> summary = const Value.absent(),
                required String valuesJson,
                required String tagsJson,
                required String seatJson,
                Value<String> playPolicyJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WorldEntityRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                typeId: typeId,
                name: name,
                summary: summary,
                valuesJson: valuesJson,
                tagsJson: tagsJson,
                seatJson: seatJson,
                playPolicyJson: playPolicyJson,
                disclosureJson: disclosureJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorldEntityRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldEntityRecordsTable,
      WorldEntityRecord,
      $$WorldEntityRecordsTableFilterComposer,
      $$WorldEntityRecordsTableOrderingComposer,
      $$WorldEntityRecordsTableAnnotationComposer,
      $$WorldEntityRecordsTableCreateCompanionBuilder,
      $$WorldEntityRecordsTableUpdateCompanionBuilder,
      (
        WorldEntityRecord,
        BaseReferences<
          _$AppDatabase,
          $WorldEntityRecordsTable,
          WorldEntityRecord
        >,
      ),
      WorldEntityRecord,
      PrefetchHooks Function()
    >;
typedef $$RelationRecordsTableCreateCompanionBuilder =
    RelationRecordsCompanion Function({
      required String id,
      required String projectId,
      required String sourceId,
      required String targetId,
      required String type,
      required String valuesJson,
      required String visibility,
      Value<int> rowid,
    });
typedef $$RelationRecordsTableUpdateCompanionBuilder =
    RelationRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> sourceId,
      Value<String> targetId,
      Value<String> type,
      Value<String> valuesJson,
      Value<String> visibility,
      Value<int> rowid,
    });

class $$RelationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $RelationRecordsTable> {
  $$RelationRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationRecordsTable> {
  $$RelationRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationRecordsTable> {
  $$RelationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );
}

class $$RelationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationRecordsTable,
          RelationRecord,
          $$RelationRecordsTableFilterComposer,
          $$RelationRecordsTableOrderingComposer,
          $$RelationRecordsTableAnnotationComposer,
          $$RelationRecordsTableCreateCompanionBuilder,
          $$RelationRecordsTableUpdateCompanionBuilder,
          (
            RelationRecord,
            BaseReferences<
              _$AppDatabase,
              $RelationRecordsTable,
              RelationRecord
            >,
          ),
          RelationRecord,
          PrefetchHooks Function()
        > {
  $$RelationRecordsTableTableManager(
    _$AppDatabase db,
    $RelationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> valuesJson = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RelationRecordsCompanion(
                id: id,
                projectId: projectId,
                sourceId: sourceId,
                targetId: targetId,
                type: type,
                valuesJson: valuesJson,
                visibility: visibility,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String sourceId,
                required String targetId,
                required String type,
                required String valuesJson,
                required String visibility,
                Value<int> rowid = const Value.absent(),
              }) => RelationRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                sourceId: sourceId,
                targetId: targetId,
                type: type,
                valuesJson: valuesJson,
                visibility: visibility,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationRecordsTable,
      RelationRecord,
      $$RelationRecordsTableFilterComposer,
      $$RelationRecordsTableOrderingComposer,
      $$RelationRecordsTableAnnotationComposer,
      $$RelationRecordsTableCreateCompanionBuilder,
      $$RelationRecordsTableUpdateCompanionBuilder,
      (
        RelationRecord,
        BaseReferences<_$AppDatabase, $RelationRecordsTable, RelationRecord>,
      ),
      RelationRecord,
      PrefetchHooks Function()
    >;
typedef $$RuleRecordsTableCreateCompanionBuilder =
    RuleRecordsCompanion Function({
      required String id,
      required String projectId,
      required String name,
      required String definitionJson,
      Value<bool> enabled,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$RuleRecordsTableUpdateCompanionBuilder =
    RuleRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> name,
      Value<String> definitionJson,
      Value<bool> enabled,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$RuleRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $RuleRecordsTable> {
  $$RuleRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RuleRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleRecordsTable> {
  $$RuleRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RuleRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleRecordsTable> {
  $$RuleRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RuleRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleRecordsTable,
          RuleRecord,
          $$RuleRecordsTableFilterComposer,
          $$RuleRecordsTableOrderingComposer,
          $$RuleRecordsTableAnnotationComposer,
          $$RuleRecordsTableCreateCompanionBuilder,
          $$RuleRecordsTableUpdateCompanionBuilder,
          (
            RuleRecord,
            BaseReferences<_$AppDatabase, $RuleRecordsTable, RuleRecord>,
          ),
          RuleRecord,
          PrefetchHooks Function()
        > {
  $$RuleRecordsTableTableManager(_$AppDatabase db, $RuleRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RuleRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RuleRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RuleRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> definitionJson = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleRecordsCompanion(
                id: id,
                projectId: projectId,
                name: name,
                definitionJson: definitionJson,
                enabled: enabled,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String name,
                required String definitionJson,
                Value<bool> enabled = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RuleRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                name: name,
                definitionJson: definitionJson,
                enabled: enabled,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RuleRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleRecordsTable,
      RuleRecord,
      $$RuleRecordsTableFilterComposer,
      $$RuleRecordsTableOrderingComposer,
      $$RuleRecordsTableAnnotationComposer,
      $$RuleRecordsTableCreateCompanionBuilder,
      $$RuleRecordsTableUpdateCompanionBuilder,
      (
        RuleRecord,
        BaseReferences<_$AppDatabase, $RuleRecordsTable, RuleRecord>,
      ),
      RuleRecord,
      PrefetchHooks Function()
    >;
typedef $$SimulationRunRecordsTableCreateCompanionBuilder =
    SimulationRunRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      required String scale,
      required String title,
      required String status,
      required String participantIdsJson,
      Value<String?> locationId,
      Value<String?> linkedEventId,
      Value<String?> timeUnit,
      Value<int> anchorTimeStep,
      required int stepLimit,
      Value<int> currentStep,
      required DateTime createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$SimulationRunRecordsTableUpdateCompanionBuilder =
    SimulationRunRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String> scale,
      Value<String> title,
      Value<String> status,
      Value<String> participantIdsJson,
      Value<String?> locationId,
      Value<String?> linkedEventId,
      Value<String?> timeUnit,
      Value<int> anchorTimeStep,
      Value<int> stepLimit,
      Value<int> currentStep,
      Value<DateTime> createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$SimulationRunRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SimulationRunRecordsTable> {
  $$SimulationRunRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get participantIdsJson => $composableBuilder(
    column: $table.participantIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedEventId => $composableBuilder(
    column: $table.linkedEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeUnit => $composableBuilder(
    column: $table.timeUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anchorTimeStep => $composableBuilder(
    column: $table.anchorTimeStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepLimit => $composableBuilder(
    column: $table.stepLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SimulationRunRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SimulationRunRecordsTable> {
  $$SimulationRunRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participantIdsJson => $composableBuilder(
    column: $table.participantIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedEventId => $composableBuilder(
    column: $table.linkedEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeUnit => $composableBuilder(
    column: $table.timeUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anchorTimeStep => $composableBuilder(
    column: $table.anchorTimeStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepLimit => $composableBuilder(
    column: $table.stepLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SimulationRunRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SimulationRunRecordsTable> {
  $$SimulationRunRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get scale =>
      $composableBuilder(column: $table.scale, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get participantIdsJson => $composableBuilder(
    column: $table.participantIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedEventId => $composableBuilder(
    column: $table.linkedEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeUnit =>
      $composableBuilder(column: $table.timeUnit, builder: (column) => column);

  GeneratedColumn<int> get anchorTimeStep => $composableBuilder(
    column: $table.anchorTimeStep,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepLimit =>
      $composableBuilder(column: $table.stepLimit, builder: (column) => column);

  GeneratedColumn<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$SimulationRunRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SimulationRunRecordsTable,
          SimulationRunRecord,
          $$SimulationRunRecordsTableFilterComposer,
          $$SimulationRunRecordsTableOrderingComposer,
          $$SimulationRunRecordsTableAnnotationComposer,
          $$SimulationRunRecordsTableCreateCompanionBuilder,
          $$SimulationRunRecordsTableUpdateCompanionBuilder,
          (
            SimulationRunRecord,
            BaseReferences<
              _$AppDatabase,
              $SimulationRunRecordsTable,
              SimulationRunRecord
            >,
          ),
          SimulationRunRecord,
          PrefetchHooks Function()
        > {
  $$SimulationRunRecordsTableTableManager(
    _$AppDatabase db,
    $SimulationRunRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SimulationRunRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SimulationRunRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SimulationRunRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String> scale = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> participantIdsJson = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                Value<String?> linkedEventId = const Value.absent(),
                Value<String?> timeUnit = const Value.absent(),
                Value<int> anchorTimeStep = const Value.absent(),
                Value<int> stepLimit = const Value.absent(),
                Value<int> currentStep = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SimulationRunRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                scale: scale,
                title: title,
                status: status,
                participantIdsJson: participantIdsJson,
                locationId: locationId,
                linkedEventId: linkedEventId,
                timeUnit: timeUnit,
                anchorTimeStep: anchorTimeStep,
                stepLimit: stepLimit,
                currentStep: currentStep,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                required String scale,
                required String title,
                required String status,
                required String participantIdsJson,
                Value<String?> locationId = const Value.absent(),
                Value<String?> linkedEventId = const Value.absent(),
                Value<String?> timeUnit = const Value.absent(),
                Value<int> anchorTimeStep = const Value.absent(),
                required int stepLimit,
                Value<int> currentStep = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SimulationRunRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                scale: scale,
                title: title,
                status: status,
                participantIdsJson: participantIdsJson,
                locationId: locationId,
                linkedEventId: linkedEventId,
                timeUnit: timeUnit,
                anchorTimeStep: anchorTimeStep,
                stepLimit: stepLimit,
                currentStep: currentStep,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SimulationRunRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SimulationRunRecordsTable,
      SimulationRunRecord,
      $$SimulationRunRecordsTableFilterComposer,
      $$SimulationRunRecordsTableOrderingComposer,
      $$SimulationRunRecordsTableAnnotationComposer,
      $$SimulationRunRecordsTableCreateCompanionBuilder,
      $$SimulationRunRecordsTableUpdateCompanionBuilder,
      (
        SimulationRunRecord,
        BaseReferences<
          _$AppDatabase,
          $SimulationRunRecordsTable,
          SimulationRunRecord
        >,
      ),
      SimulationRunRecord,
      PrefetchHooks Function()
    >;
typedef $$MemorySummaryRecordsTableCreateCompanionBuilder =
    MemorySummaryRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      required String kind,
      required String title,
      required String content,
      required int startSequence,
      required int endSequence,
      required String sourceEventIdsJson,
      required String visibility,
      Value<String?> observerId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MemorySummaryRecordsTableUpdateCompanionBuilder =
    MemorySummaryRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String> kind,
      Value<String> title,
      Value<String> content,
      Value<int> startSequence,
      Value<int> endSequence,
      Value<String> sourceEventIdsJson,
      Value<String> visibility,
      Value<String?> observerId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MemorySummaryRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MemorySummaryRecordsTable> {
  $$MemorySummaryRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSequence => $composableBuilder(
    column: $table.startSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSequence => $composableBuilder(
    column: $table.endSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEventIdsJson => $composableBuilder(
    column: $table.sourceEventIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observerId => $composableBuilder(
    column: $table.observerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemorySummaryRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemorySummaryRecordsTable> {
  $$MemorySummaryRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSequence => $composableBuilder(
    column: $table.startSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSequence => $composableBuilder(
    column: $table.endSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEventIdsJson => $composableBuilder(
    column: $table.sourceEventIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observerId => $composableBuilder(
    column: $table.observerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemorySummaryRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemorySummaryRecordsTable> {
  $$MemorySummaryRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get startSequence => $composableBuilder(
    column: $table.startSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSequence => $composableBuilder(
    column: $table.endSequence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceEventIdsJson => $composableBuilder(
    column: $table.sourceEventIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observerId => $composableBuilder(
    column: $table.observerId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MemorySummaryRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemorySummaryRecordsTable,
          MemorySummaryRecord,
          $$MemorySummaryRecordsTableFilterComposer,
          $$MemorySummaryRecordsTableOrderingComposer,
          $$MemorySummaryRecordsTableAnnotationComposer,
          $$MemorySummaryRecordsTableCreateCompanionBuilder,
          $$MemorySummaryRecordsTableUpdateCompanionBuilder,
          (
            MemorySummaryRecord,
            BaseReferences<
              _$AppDatabase,
              $MemorySummaryRecordsTable,
              MemorySummaryRecord
            >,
          ),
          MemorySummaryRecord,
          PrefetchHooks Function()
        > {
  $$MemorySummaryRecordsTableTableManager(
    _$AppDatabase db,
    $MemorySummaryRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemorySummaryRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemorySummaryRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MemorySummaryRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> startSequence = const Value.absent(),
                Value<int> endSequence = const Value.absent(),
                Value<String> sourceEventIdsJson = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<String?> observerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemorySummaryRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                kind: kind,
                title: title,
                content: content,
                startSequence: startSequence,
                endSequence: endSequence,
                sourceEventIdsJson: sourceEventIdsJson,
                visibility: visibility,
                observerId: observerId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                required String kind,
                required String title,
                required String content,
                required int startSequence,
                required int endSequence,
                required String sourceEventIdsJson,
                required String visibility,
                Value<String?> observerId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MemorySummaryRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                kind: kind,
                title: title,
                content: content,
                startSequence: startSequence,
                endSequence: endSequence,
                sourceEventIdsJson: sourceEventIdsJson,
                visibility: visibility,
                observerId: observerId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorySummaryRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemorySummaryRecordsTable,
      MemorySummaryRecord,
      $$MemorySummaryRecordsTableFilterComposer,
      $$MemorySummaryRecordsTableOrderingComposer,
      $$MemorySummaryRecordsTableAnnotationComposer,
      $$MemorySummaryRecordsTableCreateCompanionBuilder,
      $$MemorySummaryRecordsTableUpdateCompanionBuilder,
      (
        MemorySummaryRecord,
        BaseReferences<
          _$AppDatabase,
          $MemorySummaryRecordsTable,
          MemorySummaryRecord
        >,
      ),
      MemorySummaryRecord,
      PrefetchHooks Function()
    >;
typedef $$ActionProposalRecordsTableCreateCompanionBuilder =
    ActionProposalRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      Value<String?> simulationRunId,
      required String actorId,
      required String actionType,
      required String status,
      required String proposalJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ActionProposalRecordsTableUpdateCompanionBuilder =
    ActionProposalRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String?> simulationRunId,
      Value<String> actorId,
      Value<String> actionType,
      Value<String> status,
      Value<String> proposalJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ActionProposalRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ActionProposalRecordsTable> {
  $$ActionProposalRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proposalJson => $composableBuilder(
    column: $table.proposalJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActionProposalRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActionProposalRecordsTable> {
  $$ActionProposalRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proposalJson => $composableBuilder(
    column: $table.proposalJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActionProposalRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActionProposalRecordsTable> {
  $$ActionProposalRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorId =>
      $composableBuilder(column: $table.actorId, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get proposalJson => $composableBuilder(
    column: $table.proposalJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ActionProposalRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActionProposalRecordsTable,
          ActionProposalRecord,
          $$ActionProposalRecordsTableFilterComposer,
          $$ActionProposalRecordsTableOrderingComposer,
          $$ActionProposalRecordsTableAnnotationComposer,
          $$ActionProposalRecordsTableCreateCompanionBuilder,
          $$ActionProposalRecordsTableUpdateCompanionBuilder,
          (
            ActionProposalRecord,
            BaseReferences<
              _$AppDatabase,
              $ActionProposalRecordsTable,
              ActionProposalRecord
            >,
          ),
          ActionProposalRecord,
          PrefetchHooks Function()
        > {
  $$ActionProposalRecordsTableTableManager(
    _$AppDatabase db,
    $ActionProposalRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionProposalRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ActionProposalRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ActionProposalRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String?> simulationRunId = const Value.absent(),
                Value<String> actorId = const Value.absent(),
                Value<String> actionType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> proposalJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActionProposalRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                actorId: actorId,
                actionType: actionType,
                status: status,
                proposalJson: proposalJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                Value<String?> simulationRunId = const Value.absent(),
                required String actorId,
                required String actionType,
                required String status,
                required String proposalJson,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ActionProposalRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                actorId: actorId,
                actionType: actionType,
                status: status,
                proposalJson: proposalJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActionProposalRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActionProposalRecordsTable,
      ActionProposalRecord,
      $$ActionProposalRecordsTableFilterComposer,
      $$ActionProposalRecordsTableOrderingComposer,
      $$ActionProposalRecordsTableAnnotationComposer,
      $$ActionProposalRecordsTableCreateCompanionBuilder,
      $$ActionProposalRecordsTableUpdateCompanionBuilder,
      (
        ActionProposalRecord,
        BaseReferences<
          _$AppDatabase,
          $ActionProposalRecordsTable,
          ActionProposalRecord
        >,
      ),
      ActionProposalRecord,
      PrefetchHooks Function()
    >;
typedef $$WorldEventRecordsTableCreateCompanionBuilder =
    WorldEventRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      required int sequence,
      required String eventType,
      Value<String?> actorId,
      Value<String?> sourceActionId,
      required String truePayloadJson,
      Value<String> publicNarrative,
      required String perceptionDeltasJson,
      Value<int?> randomSeed,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$WorldEventRecordsTableUpdateCompanionBuilder =
    WorldEventRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<int> sequence,
      Value<String> eventType,
      Value<String?> actorId,
      Value<String?> sourceActionId,
      Value<String> truePayloadJson,
      Value<String> publicNarrative,
      Value<String> perceptionDeltasJson,
      Value<int?> randomSeed,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$WorldEventRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WorldEventRecordsTable> {
  $$WorldEventRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceActionId => $composableBuilder(
    column: $table.sourceActionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get truePayloadJson => $composableBuilder(
    column: $table.truePayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicNarrative => $composableBuilder(
    column: $table.publicNarrative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get perceptionDeltasJson => $composableBuilder(
    column: $table.perceptionDeltasJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get randomSeed => $composableBuilder(
    column: $table.randomSeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorldEventRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldEventRecordsTable> {
  $$WorldEventRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceActionId => $composableBuilder(
    column: $table.sourceActionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get truePayloadJson => $composableBuilder(
    column: $table.truePayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicNarrative => $composableBuilder(
    column: $table.publicNarrative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get perceptionDeltasJson => $composableBuilder(
    column: $table.perceptionDeltasJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get randomSeed => $composableBuilder(
    column: $table.randomSeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorldEventRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldEventRecordsTable> {
  $$WorldEventRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get actorId =>
      $composableBuilder(column: $table.actorId, builder: (column) => column);

  GeneratedColumn<String> get sourceActionId => $composableBuilder(
    column: $table.sourceActionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get truePayloadJson => $composableBuilder(
    column: $table.truePayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publicNarrative => $composableBuilder(
    column: $table.publicNarrative,
    builder: (column) => column,
  );

  GeneratedColumn<String> get perceptionDeltasJson => $composableBuilder(
    column: $table.perceptionDeltasJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get randomSeed => $composableBuilder(
    column: $table.randomSeed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WorldEventRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldEventRecordsTable,
          WorldEventRecord,
          $$WorldEventRecordsTableFilterComposer,
          $$WorldEventRecordsTableOrderingComposer,
          $$WorldEventRecordsTableAnnotationComposer,
          $$WorldEventRecordsTableCreateCompanionBuilder,
          $$WorldEventRecordsTableUpdateCompanionBuilder,
          (
            WorldEventRecord,
            BaseReferences<
              _$AppDatabase,
              $WorldEventRecordsTable,
              WorldEventRecord
            >,
          ),
          WorldEventRecord,
          PrefetchHooks Function()
        > {
  $$WorldEventRecordsTableTableManager(
    _$AppDatabase db,
    $WorldEventRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldEventRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldEventRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldEventRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> actorId = const Value.absent(),
                Value<String?> sourceActionId = const Value.absent(),
                Value<String> truePayloadJson = const Value.absent(),
                Value<String> publicNarrative = const Value.absent(),
                Value<String> perceptionDeltasJson = const Value.absent(),
                Value<int?> randomSeed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldEventRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                sequence: sequence,
                eventType: eventType,
                actorId: actorId,
                sourceActionId: sourceActionId,
                truePayloadJson: truePayloadJson,
                publicNarrative: publicNarrative,
                perceptionDeltasJson: perceptionDeltasJson,
                randomSeed: randomSeed,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                required int sequence,
                required String eventType,
                Value<String?> actorId = const Value.absent(),
                Value<String?> sourceActionId = const Value.absent(),
                required String truePayloadJson,
                Value<String> publicNarrative = const Value.absent(),
                required String perceptionDeltasJson,
                Value<int?> randomSeed = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WorldEventRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                sequence: sequence,
                eventType: eventType,
                actorId: actorId,
                sourceActionId: sourceActionId,
                truePayloadJson: truePayloadJson,
                publicNarrative: publicNarrative,
                perceptionDeltasJson: perceptionDeltasJson,
                randomSeed: randomSeed,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorldEventRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldEventRecordsTable,
      WorldEventRecord,
      $$WorldEventRecordsTableFilterComposer,
      $$WorldEventRecordsTableOrderingComposer,
      $$WorldEventRecordsTableAnnotationComposer,
      $$WorldEventRecordsTableCreateCompanionBuilder,
      $$WorldEventRecordsTableUpdateCompanionBuilder,
      (
        WorldEventRecord,
        BaseReferences<
          _$AppDatabase,
          $WorldEventRecordsTable,
          WorldEventRecord
        >,
      ),
      WorldEventRecord,
      PrefetchHooks Function()
    >;
typedef $$KnowledgeRecordsTableCreateCompanionBuilder =
    KnowledgeRecordsCompanion Function({
      required String id,
      required String projectId,
      required String observerId,
      required String factKey,
      required String content,
      Value<double> confidence,
      required String visibility,
      Value<String?> sourceEventId,
      required DateTime discoveredAt,
      Value<int> rowid,
    });
typedef $$KnowledgeRecordsTableUpdateCompanionBuilder =
    KnowledgeRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> observerId,
      Value<String> factKey,
      Value<String> content,
      Value<double> confidence,
      Value<String> visibility,
      Value<String?> sourceEventId,
      Value<DateTime> discoveredAt,
      Value<int> rowid,
    });

class $$KnowledgeRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $KnowledgeRecordsTable> {
  $$KnowledgeRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observerId => $composableBuilder(
    column: $table.observerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get factKey => $composableBuilder(
    column: $table.factKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get discoveredAt => $composableBuilder(
    column: $table.discoveredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnowledgeRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $KnowledgeRecordsTable> {
  $$KnowledgeRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observerId => $composableBuilder(
    column: $table.observerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get factKey => $composableBuilder(
    column: $table.factKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get discoveredAt => $composableBuilder(
    column: $table.discoveredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnowledgeRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnowledgeRecordsTable> {
  $$KnowledgeRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get observerId => $composableBuilder(
    column: $table.observerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get factKey =>
      $composableBuilder(column: $table.factKey, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get discoveredAt => $composableBuilder(
    column: $table.discoveredAt,
    builder: (column) => column,
  );
}

class $$KnowledgeRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnowledgeRecordsTable,
          KnowledgeRecord,
          $$KnowledgeRecordsTableFilterComposer,
          $$KnowledgeRecordsTableOrderingComposer,
          $$KnowledgeRecordsTableAnnotationComposer,
          $$KnowledgeRecordsTableCreateCompanionBuilder,
          $$KnowledgeRecordsTableUpdateCompanionBuilder,
          (
            KnowledgeRecord,
            BaseReferences<
              _$AppDatabase,
              $KnowledgeRecordsTable,
              KnowledgeRecord
            >,
          ),
          KnowledgeRecord,
          PrefetchHooks Function()
        > {
  $$KnowledgeRecordsTableTableManager(
    _$AppDatabase db,
    $KnowledgeRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnowledgeRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnowledgeRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnowledgeRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> observerId = const Value.absent(),
                Value<String> factKey = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<String?> sourceEventId = const Value.absent(),
                Value<DateTime> discoveredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnowledgeRecordsCompanion(
                id: id,
                projectId: projectId,
                observerId: observerId,
                factKey: factKey,
                content: content,
                confidence: confidence,
                visibility: visibility,
                sourceEventId: sourceEventId,
                discoveredAt: discoveredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String observerId,
                required String factKey,
                required String content,
                Value<double> confidence = const Value.absent(),
                required String visibility,
                Value<String?> sourceEventId = const Value.absent(),
                required DateTime discoveredAt,
                Value<int> rowid = const Value.absent(),
              }) => KnowledgeRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                observerId: observerId,
                factKey: factKey,
                content: content,
                confidence: confidence,
                visibility: visibility,
                sourceEventId: sourceEventId,
                discoveredAt: discoveredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnowledgeRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnowledgeRecordsTable,
      KnowledgeRecord,
      $$KnowledgeRecordsTableFilterComposer,
      $$KnowledgeRecordsTableOrderingComposer,
      $$KnowledgeRecordsTableAnnotationComposer,
      $$KnowledgeRecordsTableCreateCompanionBuilder,
      $$KnowledgeRecordsTableUpdateCompanionBuilder,
      (
        KnowledgeRecord,
        BaseReferences<_$AppDatabase, $KnowledgeRecordsTable, KnowledgeRecord>,
      ),
      KnowledgeRecord,
      PrefetchHooks Function()
    >;
typedef $$AttachmentRecordsTableCreateCompanionBuilder =
    AttachmentRecordsCompanion Function({
      required String id,
      required String projectId,
      required String ownerKind,
      Value<String?> ownerId,
      required String fileName,
      required String mediaType,
      required int byteLength,
      required String sha256,
      required Uint8List content,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AttachmentRecordsTableUpdateCompanionBuilder =
    AttachmentRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> ownerKind,
      Value<String?> ownerId,
      Value<String> fileName,
      Value<String> mediaType,
      Value<int> byteLength,
      Value<String> sha256,
      Value<Uint8List> content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AttachmentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentRecordsTable> {
  $$AttachmentRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerKind => $composableBuilder(
    column: $table.ownerKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentRecordsTable> {
  $$AttachmentRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerKind => $composableBuilder(
    column: $table.ownerKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentRecordsTable> {
  $$AttachmentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get ownerKind =>
      $composableBuilder(column: $table.ownerKind, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<Uint8List> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AttachmentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentRecordsTable,
          AttachmentRecord,
          $$AttachmentRecordsTableFilterComposer,
          $$AttachmentRecordsTableOrderingComposer,
          $$AttachmentRecordsTableAnnotationComposer,
          $$AttachmentRecordsTableCreateCompanionBuilder,
          $$AttachmentRecordsTableUpdateCompanionBuilder,
          (
            AttachmentRecord,
            BaseReferences<
              _$AppDatabase,
              $AttachmentRecordsTable,
              AttachmentRecord
            >,
          ),
          AttachmentRecord,
          PrefetchHooks Function()
        > {
  $$AttachmentRecordsTableTableManager(
    _$AppDatabase db,
    $AttachmentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> ownerKind = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<int> byteLength = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<Uint8List> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentRecordsCompanion(
                id: id,
                projectId: projectId,
                ownerKind: ownerKind,
                ownerId: ownerId,
                fileName: fileName,
                mediaType: mediaType,
                byteLength: byteLength,
                sha256: sha256,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String ownerKind,
                Value<String?> ownerId = const Value.absent(),
                required String fileName,
                required String mediaType,
                required int byteLength,
                required String sha256,
                required Uint8List content,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                ownerKind: ownerKind,
                ownerId: ownerId,
                fileName: fileName,
                mediaType: mediaType,
                byteLength: byteLength,
                sha256: sha256,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentRecordsTable,
      AttachmentRecord,
      $$AttachmentRecordsTableFilterComposer,
      $$AttachmentRecordsTableOrderingComposer,
      $$AttachmentRecordsTableAnnotationComposer,
      $$AttachmentRecordsTableCreateCompanionBuilder,
      $$AttachmentRecordsTableUpdateCompanionBuilder,
      (
        AttachmentRecord,
        BaseReferences<
          _$AppDatabase,
          $AttachmentRecordsTable,
          AttachmentRecord
        >,
      ),
      AttachmentRecord,
      PrefetchHooks Function()
    >;
typedef $$ProviderProfileRecordsTableCreateCompanionBuilder =
    ProviderProfileRecordsCompanion Function({
      required String id,
      required String name,
      required String providerKind,
      required String baseUrl,
      Value<String> defaultModel,
      Value<String?> credentialAlias,
      required String settingsJson,
      Value<bool> enabled,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProviderProfileRecordsTableUpdateCompanionBuilder =
    ProviderProfileRecordsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> providerKind,
      Value<String> baseUrl,
      Value<String> defaultModel,
      Value<String?> credentialAlias,
      Value<String> settingsJson,
      Value<bool> enabled,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProviderProfileRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ProviderProfileRecordsTable> {
  $$ProviderProfileRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerKind => $composableBuilder(
    column: $table.providerKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultModel => $composableBuilder(
    column: $table.defaultModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get credentialAlias => $composableBuilder(
    column: $table.credentialAlias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProviderProfileRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProviderProfileRecordsTable> {
  $$ProviderProfileRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerKind => $composableBuilder(
    column: $table.providerKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultModel => $composableBuilder(
    column: $table.defaultModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get credentialAlias => $composableBuilder(
    column: $table.credentialAlias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProviderProfileRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProviderProfileRecordsTable> {
  $$ProviderProfileRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get providerKind => $composableBuilder(
    column: $table.providerKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get defaultModel => $composableBuilder(
    column: $table.defaultModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get credentialAlias => $composableBuilder(
    column: $table.credentialAlias,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProviderProfileRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProviderProfileRecordsTable,
          ProviderProfileRecord,
          $$ProviderProfileRecordsTableFilterComposer,
          $$ProviderProfileRecordsTableOrderingComposer,
          $$ProviderProfileRecordsTableAnnotationComposer,
          $$ProviderProfileRecordsTableCreateCompanionBuilder,
          $$ProviderProfileRecordsTableUpdateCompanionBuilder,
          (
            ProviderProfileRecord,
            BaseReferences<
              _$AppDatabase,
              $ProviderProfileRecordsTable,
              ProviderProfileRecord
            >,
          ),
          ProviderProfileRecord,
          PrefetchHooks Function()
        > {
  $$ProviderProfileRecordsTableTableManager(
    _$AppDatabase db,
    $ProviderProfileRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProviderProfileRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProviderProfileRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProviderProfileRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> providerKind = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String> defaultModel = const Value.absent(),
                Value<String?> credentialAlias = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProviderProfileRecordsCompanion(
                id: id,
                name: name,
                providerKind: providerKind,
                baseUrl: baseUrl,
                defaultModel: defaultModel,
                credentialAlias: credentialAlias,
                settingsJson: settingsJson,
                enabled: enabled,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String providerKind,
                required String baseUrl,
                Value<String> defaultModel = const Value.absent(),
                Value<String?> credentialAlias = const Value.absent(),
                required String settingsJson,
                Value<bool> enabled = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProviderProfileRecordsCompanion.insert(
                id: id,
                name: name,
                providerKind: providerKind,
                baseUrl: baseUrl,
                defaultModel: defaultModel,
                credentialAlias: credentialAlias,
                settingsJson: settingsJson,
                enabled: enabled,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProviderProfileRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProviderProfileRecordsTable,
      ProviderProfileRecord,
      $$ProviderProfileRecordsTableFilterComposer,
      $$ProviderProfileRecordsTableOrderingComposer,
      $$ProviderProfileRecordsTableAnnotationComposer,
      $$ProviderProfileRecordsTableCreateCompanionBuilder,
      $$ProviderProfileRecordsTableUpdateCompanionBuilder,
      (
        ProviderProfileRecord,
        BaseReferences<
          _$AppDatabase,
          $ProviderProfileRecordsTable,
          ProviderProfileRecord
        >,
      ),
      ProviderProfileRecord,
      PrefetchHooks Function()
    >;
typedef $$CheckpointRecordsTableCreateCompanionBuilder =
    CheckpointRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      Value<String?> eventId,
      required int sequence,
      required Uint8List snapshotData,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CheckpointRecordsTableUpdateCompanionBuilder =
    CheckpointRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String?> eventId,
      Value<int> sequence,
      Value<Uint8List> snapshotData,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CheckpointRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CheckpointRecordsTable> {
  $$CheckpointRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get snapshotData => $composableBuilder(
    column: $table.snapshotData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CheckpointRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckpointRecordsTable> {
  $$CheckpointRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get snapshotData => $composableBuilder(
    column: $table.snapshotData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckpointRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckpointRecordsTable> {
  $$CheckpointRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<Uint8List> get snapshotData => $composableBuilder(
    column: $table.snapshotData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CheckpointRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckpointRecordsTable,
          CheckpointRecord,
          $$CheckpointRecordsTableFilterComposer,
          $$CheckpointRecordsTableOrderingComposer,
          $$CheckpointRecordsTableAnnotationComposer,
          $$CheckpointRecordsTableCreateCompanionBuilder,
          $$CheckpointRecordsTableUpdateCompanionBuilder,
          (
            CheckpointRecord,
            BaseReferences<
              _$AppDatabase,
              $CheckpointRecordsTable,
              CheckpointRecord
            >,
          ),
          CheckpointRecord,
          PrefetchHooks Function()
        > {
  $$CheckpointRecordsTableTableManager(
    _$AppDatabase db,
    $CheckpointRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckpointRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckpointRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckpointRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<Uint8List> snapshotData = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckpointRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                eventId: eventId,
                sequence: sequence,
                snapshotData: snapshotData,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                Value<String?> eventId = const Value.absent(),
                required int sequence,
                required Uint8List snapshotData,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CheckpointRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                eventId: eventId,
                sequence: sequence,
                snapshotData: snapshotData,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CheckpointRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckpointRecordsTable,
      CheckpointRecord,
      $$CheckpointRecordsTableFilterComposer,
      $$CheckpointRecordsTableOrderingComposer,
      $$CheckpointRecordsTableAnnotationComposer,
      $$CheckpointRecordsTableCreateCompanionBuilder,
      $$CheckpointRecordsTableUpdateCompanionBuilder,
      (
        CheckpointRecord,
        BaseReferences<
          _$AppDatabase,
          $CheckpointRecordsTable,
          CheckpointRecord
        >,
      ),
      CheckpointRecord,
      PrefetchHooks Function()
    >;
typedef $$ModelPriceRecordsTableCreateCompanionBuilder =
    ModelPriceRecordsCompanion Function({
      required String id,
      required String providerProfileId,
      required String model,
      required double inputUsdPerMillion,
      required double outputUsdPerMillion,
      Value<String> sourceLabel,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ModelPriceRecordsTableUpdateCompanionBuilder =
    ModelPriceRecordsCompanion Function({
      Value<String> id,
      Value<String> providerProfileId,
      Value<String> model,
      Value<double> inputUsdPerMillion,
      Value<double> outputUsdPerMillion,
      Value<String> sourceLabel,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ModelPriceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelPriceRecordsTable> {
  $$ModelPriceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerProfileId => $composableBuilder(
    column: $table.providerProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get inputUsdPerMillion => $composableBuilder(
    column: $table.inputUsdPerMillion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get outputUsdPerMillion => $composableBuilder(
    column: $table.outputUsdPerMillion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelPriceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelPriceRecordsTable> {
  $$ModelPriceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerProfileId => $composableBuilder(
    column: $table.providerProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get inputUsdPerMillion => $composableBuilder(
    column: $table.inputUsdPerMillion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get outputUsdPerMillion => $composableBuilder(
    column: $table.outputUsdPerMillion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelPriceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelPriceRecordsTable> {
  $$ModelPriceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get providerProfileId => $composableBuilder(
    column: $table.providerProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<double> get inputUsdPerMillion => $composableBuilder(
    column: $table.inputUsdPerMillion,
    builder: (column) => column,
  );

  GeneratedColumn<double> get outputUsdPerMillion => $composableBuilder(
    column: $table.outputUsdPerMillion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ModelPriceRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelPriceRecordsTable,
          ModelPriceRecord,
          $$ModelPriceRecordsTableFilterComposer,
          $$ModelPriceRecordsTableOrderingComposer,
          $$ModelPriceRecordsTableAnnotationComposer,
          $$ModelPriceRecordsTableCreateCompanionBuilder,
          $$ModelPriceRecordsTableUpdateCompanionBuilder,
          (
            ModelPriceRecord,
            BaseReferences<
              _$AppDatabase,
              $ModelPriceRecordsTable,
              ModelPriceRecord
            >,
          ),
          ModelPriceRecord,
          PrefetchHooks Function()
        > {
  $$ModelPriceRecordsTableTableManager(
    _$AppDatabase db,
    $ModelPriceRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelPriceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelPriceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelPriceRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> providerProfileId = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<double> inputUsdPerMillion = const Value.absent(),
                Value<double> outputUsdPerMillion = const Value.absent(),
                Value<String> sourceLabel = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelPriceRecordsCompanion(
                id: id,
                providerProfileId: providerProfileId,
                model: model,
                inputUsdPerMillion: inputUsdPerMillion,
                outputUsdPerMillion: outputUsdPerMillion,
                sourceLabel: sourceLabel,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String providerProfileId,
                required String model,
                required double inputUsdPerMillion,
                required double outputUsdPerMillion,
                Value<String> sourceLabel = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ModelPriceRecordsCompanion.insert(
                id: id,
                providerProfileId: providerProfileId,
                model: model,
                inputUsdPerMillion: inputUsdPerMillion,
                outputUsdPerMillion: outputUsdPerMillion,
                sourceLabel: sourceLabel,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModelPriceRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelPriceRecordsTable,
      ModelPriceRecord,
      $$ModelPriceRecordsTableFilterComposer,
      $$ModelPriceRecordsTableOrderingComposer,
      $$ModelPriceRecordsTableAnnotationComposer,
      $$ModelPriceRecordsTableCreateCompanionBuilder,
      $$ModelPriceRecordsTableUpdateCompanionBuilder,
      (
        ModelPriceRecord,
        BaseReferences<
          _$AppDatabase,
          $ModelPriceRecordsTable,
          ModelPriceRecord
        >,
      ),
      ModelPriceRecord,
      PrefetchHooks Function()
    >;
typedef $$AutoRunRecordsTableCreateCompanionBuilder =
    AutoRunRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      Value<String?> simulationRunId,
      required String scale,
      required String status,
      Value<String?> stopReason,
      Value<String> detail,
      required int maxSteps,
      required int maxTokens,
      Value<int?> maxCostMicrousd,
      required int maxConcurrent,
      Value<int> completedSteps,
      Value<int> inputTokens,
      Value<int> outputTokens,
      Value<int> totalTokens,
      Value<int> costMicrousd,
      Value<int> unknownCostCount,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$AutoRunRecordsTableUpdateCompanionBuilder =
    AutoRunRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String?> simulationRunId,
      Value<String> scale,
      Value<String> status,
      Value<String?> stopReason,
      Value<String> detail,
      Value<int> maxSteps,
      Value<int> maxTokens,
      Value<int?> maxCostMicrousd,
      Value<int> maxConcurrent,
      Value<int> completedSteps,
      Value<int> inputTokens,
      Value<int> outputTokens,
      Value<int> totalTokens,
      Value<int> costMicrousd,
      Value<int> unknownCostCount,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$AutoRunRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AutoRunRecordsTable> {
  $$AutoRunRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxSteps => $composableBuilder(
    column: $table.maxSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxTokens => $composableBuilder(
    column: $table.maxTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxCostMicrousd => $composableBuilder(
    column: $table.maxCostMicrousd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxConcurrent => $composableBuilder(
    column: $table.maxConcurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedSteps => $composableBuilder(
    column: $table.completedSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costMicrousd => $composableBuilder(
    column: $table.costMicrousd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unknownCostCount => $composableBuilder(
    column: $table.unknownCostCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AutoRunRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AutoRunRecordsTable> {
  $$AutoRunRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxSteps => $composableBuilder(
    column: $table.maxSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxTokens => $composableBuilder(
    column: $table.maxTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxCostMicrousd => $composableBuilder(
    column: $table.maxCostMicrousd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxConcurrent => $composableBuilder(
    column: $table.maxConcurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedSteps => $composableBuilder(
    column: $table.completedSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costMicrousd => $composableBuilder(
    column: $table.costMicrousd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unknownCostCount => $composableBuilder(
    column: $table.unknownCostCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AutoRunRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AutoRunRecordsTable> {
  $$AutoRunRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scale =>
      $composableBuilder(column: $table.scale, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<int> get maxSteps =>
      $composableBuilder(column: $table.maxSteps, builder: (column) => column);

  GeneratedColumn<int> get maxTokens =>
      $composableBuilder(column: $table.maxTokens, builder: (column) => column);

  GeneratedColumn<int> get maxCostMicrousd => $composableBuilder(
    column: $table.maxCostMicrousd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxConcurrent => $composableBuilder(
    column: $table.maxConcurrent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedSteps => $composableBuilder(
    column: $table.completedSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costMicrousd => $composableBuilder(
    column: $table.costMicrousd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unknownCostCount => $composableBuilder(
    column: $table.unknownCostCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$AutoRunRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AutoRunRecordsTable,
          AutoRunRecord,
          $$AutoRunRecordsTableFilterComposer,
          $$AutoRunRecordsTableOrderingComposer,
          $$AutoRunRecordsTableAnnotationComposer,
          $$AutoRunRecordsTableCreateCompanionBuilder,
          $$AutoRunRecordsTableUpdateCompanionBuilder,
          (
            AutoRunRecord,
            BaseReferences<_$AppDatabase, $AutoRunRecordsTable, AutoRunRecord>,
          ),
          AutoRunRecord,
          PrefetchHooks Function()
        > {
  $$AutoRunRecordsTableTableManager(
    _$AppDatabase db,
    $AutoRunRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AutoRunRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AutoRunRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AutoRunRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String?> simulationRunId = const Value.absent(),
                Value<String> scale = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> stopReason = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<int> maxSteps = const Value.absent(),
                Value<int> maxTokens = const Value.absent(),
                Value<int?> maxCostMicrousd = const Value.absent(),
                Value<int> maxConcurrent = const Value.absent(),
                Value<int> completedSteps = const Value.absent(),
                Value<int> inputTokens = const Value.absent(),
                Value<int> outputTokens = const Value.absent(),
                Value<int> totalTokens = const Value.absent(),
                Value<int> costMicrousd = const Value.absent(),
                Value<int> unknownCostCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutoRunRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                scale: scale,
                status: status,
                stopReason: stopReason,
                detail: detail,
                maxSteps: maxSteps,
                maxTokens: maxTokens,
                maxCostMicrousd: maxCostMicrousd,
                maxConcurrent: maxConcurrent,
                completedSteps: completedSteps,
                inputTokens: inputTokens,
                outputTokens: outputTokens,
                totalTokens: totalTokens,
                costMicrousd: costMicrousd,
                unknownCostCount: unknownCostCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                Value<String?> simulationRunId = const Value.absent(),
                required String scale,
                required String status,
                Value<String?> stopReason = const Value.absent(),
                Value<String> detail = const Value.absent(),
                required int maxSteps,
                required int maxTokens,
                Value<int?> maxCostMicrousd = const Value.absent(),
                required int maxConcurrent,
                Value<int> completedSteps = const Value.absent(),
                Value<int> inputTokens = const Value.absent(),
                Value<int> outputTokens = const Value.absent(),
                Value<int> totalTokens = const Value.absent(),
                Value<int> costMicrousd = const Value.absent(),
                Value<int> unknownCostCount = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutoRunRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                scale: scale,
                status: status,
                stopReason: stopReason,
                detail: detail,
                maxSteps: maxSteps,
                maxTokens: maxTokens,
                maxCostMicrousd: maxCostMicrousd,
                maxConcurrent: maxConcurrent,
                completedSteps: completedSteps,
                inputTokens: inputTokens,
                outputTokens: outputTokens,
                totalTokens: totalTokens,
                costMicrousd: costMicrousd,
                unknownCostCount: unknownCostCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AutoRunRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AutoRunRecordsTable,
      AutoRunRecord,
      $$AutoRunRecordsTableFilterComposer,
      $$AutoRunRecordsTableOrderingComposer,
      $$AutoRunRecordsTableAnnotationComposer,
      $$AutoRunRecordsTableCreateCompanionBuilder,
      $$AutoRunRecordsTableUpdateCompanionBuilder,
      (
        AutoRunRecord,
        BaseReferences<_$AppDatabase, $AutoRunRecordsTable, AutoRunRecord>,
      ),
      AutoRunRecord,
      PrefetchHooks Function()
    >;
typedef $$ModelUsageRecordsTableCreateCompanionBuilder =
    ModelUsageRecordsCompanion Function({
      required String id,
      required String autoRunId,
      required String projectId,
      required String branchId,
      Value<String?> simulationRunId,
      required String providerProfileId,
      required String providerKind,
      required String model,
      required String requestId,
      required int inputTokens,
      required int outputTokens,
      required int totalTokens,
      Value<int?> costMicrousd,
      required bool estimated,
      Value<bool> fallback,
      required bool succeeded,
      required String outcome,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ModelUsageRecordsTableUpdateCompanionBuilder =
    ModelUsageRecordsCompanion Function({
      Value<String> id,
      Value<String> autoRunId,
      Value<String> projectId,
      Value<String> branchId,
      Value<String?> simulationRunId,
      Value<String> providerProfileId,
      Value<String> providerKind,
      Value<String> model,
      Value<String> requestId,
      Value<int> inputTokens,
      Value<int> outputTokens,
      Value<int> totalTokens,
      Value<int?> costMicrousd,
      Value<bool> estimated,
      Value<bool> fallback,
      Value<bool> succeeded,
      Value<String> outcome,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ModelUsageRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelUsageRecordsTable> {
  $$ModelUsageRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoRunId => $composableBuilder(
    column: $table.autoRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerProfileId => $composableBuilder(
    column: $table.providerProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerKind => $composableBuilder(
    column: $table.providerKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestId => $composableBuilder(
    column: $table.requestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costMicrousd => $composableBuilder(
    column: $table.costMicrousd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get estimated => $composableBuilder(
    column: $table.estimated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fallback => $composableBuilder(
    column: $table.fallback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get succeeded => $composableBuilder(
    column: $table.succeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelUsageRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelUsageRecordsTable> {
  $$ModelUsageRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoRunId => $composableBuilder(
    column: $table.autoRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerProfileId => $composableBuilder(
    column: $table.providerProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerKind => $composableBuilder(
    column: $table.providerKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestId => $composableBuilder(
    column: $table.requestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costMicrousd => $composableBuilder(
    column: $table.costMicrousd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get estimated => $composableBuilder(
    column: $table.estimated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fallback => $composableBuilder(
    column: $table.fallback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get succeeded => $composableBuilder(
    column: $table.succeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelUsageRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelUsageRecordsTable> {
  $$ModelUsageRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get autoRunId =>
      $composableBuilder(column: $table.autoRunId, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerProfileId => $composableBuilder(
    column: $table.providerProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerKind => $composableBuilder(
    column: $table.providerKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costMicrousd => $composableBuilder(
    column: $table.costMicrousd,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get estimated =>
      $composableBuilder(column: $table.estimated, builder: (column) => column);

  GeneratedColumn<bool> get fallback =>
      $composableBuilder(column: $table.fallback, builder: (column) => column);

  GeneratedColumn<bool> get succeeded =>
      $composableBuilder(column: $table.succeeded, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ModelUsageRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelUsageRecordsTable,
          ModelUsageRecord,
          $$ModelUsageRecordsTableFilterComposer,
          $$ModelUsageRecordsTableOrderingComposer,
          $$ModelUsageRecordsTableAnnotationComposer,
          $$ModelUsageRecordsTableCreateCompanionBuilder,
          $$ModelUsageRecordsTableUpdateCompanionBuilder,
          (
            ModelUsageRecord,
            BaseReferences<
              _$AppDatabase,
              $ModelUsageRecordsTable,
              ModelUsageRecord
            >,
          ),
          ModelUsageRecord,
          PrefetchHooks Function()
        > {
  $$ModelUsageRecordsTableTableManager(
    _$AppDatabase db,
    $ModelUsageRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelUsageRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelUsageRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelUsageRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> autoRunId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String?> simulationRunId = const Value.absent(),
                Value<String> providerProfileId = const Value.absent(),
                Value<String> providerKind = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String> requestId = const Value.absent(),
                Value<int> inputTokens = const Value.absent(),
                Value<int> outputTokens = const Value.absent(),
                Value<int> totalTokens = const Value.absent(),
                Value<int?> costMicrousd = const Value.absent(),
                Value<bool> estimated = const Value.absent(),
                Value<bool> fallback = const Value.absent(),
                Value<bool> succeeded = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelUsageRecordsCompanion(
                id: id,
                autoRunId: autoRunId,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                providerProfileId: providerProfileId,
                providerKind: providerKind,
                model: model,
                requestId: requestId,
                inputTokens: inputTokens,
                outputTokens: outputTokens,
                totalTokens: totalTokens,
                costMicrousd: costMicrousd,
                estimated: estimated,
                fallback: fallback,
                succeeded: succeeded,
                outcome: outcome,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String autoRunId,
                required String projectId,
                required String branchId,
                Value<String?> simulationRunId = const Value.absent(),
                required String providerProfileId,
                required String providerKind,
                required String model,
                required String requestId,
                required int inputTokens,
                required int outputTokens,
                required int totalTokens,
                Value<int?> costMicrousd = const Value.absent(),
                required bool estimated,
                Value<bool> fallback = const Value.absent(),
                required bool succeeded,
                required String outcome,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ModelUsageRecordsCompanion.insert(
                id: id,
                autoRunId: autoRunId,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                providerProfileId: providerProfileId,
                providerKind: providerKind,
                model: model,
                requestId: requestId,
                inputTokens: inputTokens,
                outputTokens: outputTokens,
                totalTokens: totalTokens,
                costMicrousd: costMicrousd,
                estimated: estimated,
                fallback: fallback,
                succeeded: succeeded,
                outcome: outcome,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModelUsageRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelUsageRecordsTable,
      ModelUsageRecord,
      $$ModelUsageRecordsTableFilterComposer,
      $$ModelUsageRecordsTableOrderingComposer,
      $$ModelUsageRecordsTableAnnotationComposer,
      $$ModelUsageRecordsTableCreateCompanionBuilder,
      $$ModelUsageRecordsTableUpdateCompanionBuilder,
      (
        ModelUsageRecord,
        BaseReferences<
          _$AppDatabase,
          $ModelUsageRecordsTable,
          ModelUsageRecord
        >,
      ),
      ModelUsageRecord,
      PrefetchHooks Function()
    >;
typedef $$ArchiveImportRecordsTableCreateCompanionBuilder =
    ArchiveImportRecordsCompanion Function({
      required String archiveId,
      required String projectId,
      required DateTime importedAt,
      Value<int> rowid,
    });
typedef $$ArchiveImportRecordsTableUpdateCompanionBuilder =
    ArchiveImportRecordsCompanion Function({
      Value<String> archiveId,
      Value<String> projectId,
      Value<DateTime> importedAt,
      Value<int> rowid,
    });

class $$ArchiveImportRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ArchiveImportRecordsTable> {
  $$ArchiveImportRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get archiveId => $composableBuilder(
    column: $table.archiveId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArchiveImportRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ArchiveImportRecordsTable> {
  $$ArchiveImportRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get archiveId => $composableBuilder(
    column: $table.archiveId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArchiveImportRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArchiveImportRecordsTable> {
  $$ArchiveImportRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get archiveId =>
      $composableBuilder(column: $table.archiveId, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );
}

class $$ArchiveImportRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArchiveImportRecordsTable,
          ArchiveImportRecord,
          $$ArchiveImportRecordsTableFilterComposer,
          $$ArchiveImportRecordsTableOrderingComposer,
          $$ArchiveImportRecordsTableAnnotationComposer,
          $$ArchiveImportRecordsTableCreateCompanionBuilder,
          $$ArchiveImportRecordsTableUpdateCompanionBuilder,
          (
            ArchiveImportRecord,
            BaseReferences<
              _$AppDatabase,
              $ArchiveImportRecordsTable,
              ArchiveImportRecord
            >,
          ),
          ArchiveImportRecord,
          PrefetchHooks Function()
        > {
  $$ArchiveImportRecordsTableTableManager(
    _$AppDatabase db,
    $ArchiveImportRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArchiveImportRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArchiveImportRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ArchiveImportRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> archiveId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArchiveImportRecordsCompanion(
                archiveId: archiveId,
                projectId: projectId,
                importedAt: importedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String archiveId,
                required String projectId,
                required DateTime importedAt,
                Value<int> rowid = const Value.absent(),
              }) => ArchiveImportRecordsCompanion.insert(
                archiveId: archiveId,
                projectId: projectId,
                importedAt: importedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArchiveImportRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArchiveImportRecordsTable,
      ArchiveImportRecord,
      $$ArchiveImportRecordsTableFilterComposer,
      $$ArchiveImportRecordsTableOrderingComposer,
      $$ArchiveImportRecordsTableAnnotationComposer,
      $$ArchiveImportRecordsTableCreateCompanionBuilder,
      $$ArchiveImportRecordsTableUpdateCompanionBuilder,
      (
        ArchiveImportRecord,
        BaseReferences<
          _$AppDatabase,
          $ArchiveImportRecordsTable,
          ArchiveImportRecord
        >,
      ),
      ArchiveImportRecord,
      PrefetchHooks Function()
    >;
typedef $$SchemaMigrationRecordsTableCreateCompanionBuilder =
    SchemaMigrationRecordsCompanion Function({
      Value<int> version,
      required String name,
      required DateTime appliedAt,
    });
typedef $$SchemaMigrationRecordsTableUpdateCompanionBuilder =
    SchemaMigrationRecordsCompanion Function({
      Value<int> version,
      Value<String> name,
      Value<DateTime> appliedAt,
    });

class $$SchemaMigrationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SchemaMigrationRecordsTable> {
  $$SchemaMigrationRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SchemaMigrationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SchemaMigrationRecordsTable> {
  $$SchemaMigrationRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchemaMigrationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchemaMigrationRecordsTable> {
  $$SchemaMigrationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get appliedAt =>
      $composableBuilder(column: $table.appliedAt, builder: (column) => column);
}

class $$SchemaMigrationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchemaMigrationRecordsTable,
          SchemaMigrationRecord,
          $$SchemaMigrationRecordsTableFilterComposer,
          $$SchemaMigrationRecordsTableOrderingComposer,
          $$SchemaMigrationRecordsTableAnnotationComposer,
          $$SchemaMigrationRecordsTableCreateCompanionBuilder,
          $$SchemaMigrationRecordsTableUpdateCompanionBuilder,
          (
            SchemaMigrationRecord,
            BaseReferences<
              _$AppDatabase,
              $SchemaMigrationRecordsTable,
              SchemaMigrationRecord
            >,
          ),
          SchemaMigrationRecord,
          PrefetchHooks Function()
        > {
  $$SchemaMigrationRecordsTableTableManager(
    _$AppDatabase db,
    $SchemaMigrationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchemaMigrationRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SchemaMigrationRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SchemaMigrationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> appliedAt = const Value.absent(),
              }) => SchemaMigrationRecordsCompanion(
                version: version,
                name: name,
                appliedAt: appliedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                required String name,
                required DateTime appliedAt,
              }) => SchemaMigrationRecordsCompanion.insert(
                version: version,
                name: name,
                appliedAt: appliedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SchemaMigrationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchemaMigrationRecordsTable,
      SchemaMigrationRecord,
      $$SchemaMigrationRecordsTableFilterComposer,
      $$SchemaMigrationRecordsTableOrderingComposer,
      $$SchemaMigrationRecordsTableAnnotationComposer,
      $$SchemaMigrationRecordsTableCreateCompanionBuilder,
      $$SchemaMigrationRecordsTableUpdateCompanionBuilder,
      (
        SchemaMigrationRecord,
        BaseReferences<
          _$AppDatabase,
          $SchemaMigrationRecordsTable,
          SchemaMigrationRecord
        >,
      ),
      SchemaMigrationRecord,
      PrefetchHooks Function()
    >;
typedef $$AppPreferenceRecordsTableCreateCompanionBuilder =
    AppPreferenceRecordsCompanion Function({
      required String key,
      required String valueJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppPreferenceRecordsTableUpdateCompanionBuilder =
    AppPreferenceRecordsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppPreferenceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferenceRecordsTable> {
  $$AppPreferenceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferenceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferenceRecordsTable> {
  $$AppPreferenceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferenceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferenceRecordsTable> {
  $$AppPreferenceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppPreferenceRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferenceRecordsTable,
          AppPreferenceRecord,
          $$AppPreferenceRecordsTableFilterComposer,
          $$AppPreferenceRecordsTableOrderingComposer,
          $$AppPreferenceRecordsTableAnnotationComposer,
          $$AppPreferenceRecordsTableCreateCompanionBuilder,
          $$AppPreferenceRecordsTableUpdateCompanionBuilder,
          (
            AppPreferenceRecord,
            BaseReferences<
              _$AppDatabase,
              $AppPreferenceRecordsTable,
              AppPreferenceRecord
            >,
          ),
          AppPreferenceRecord,
          PrefetchHooks Function()
        > {
  $$AppPreferenceRecordsTableTableManager(
    _$AppDatabase db,
    $AppPreferenceRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferenceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferenceRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AppPreferenceRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppPreferenceRecordsCompanion(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferenceRecordsCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferenceRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferenceRecordsTable,
      AppPreferenceRecord,
      $$AppPreferenceRecordsTableFilterComposer,
      $$AppPreferenceRecordsTableOrderingComposer,
      $$AppPreferenceRecordsTableAnnotationComposer,
      $$AppPreferenceRecordsTableCreateCompanionBuilder,
      $$AppPreferenceRecordsTableUpdateCompanionBuilder,
      (
        AppPreferenceRecord,
        BaseReferences<
          _$AppDatabase,
          $AppPreferenceRecordsTable,
          AppPreferenceRecord
        >,
      ),
      AppPreferenceRecord,
      PrefetchHooks Function()
    >;
typedef $$ProjectPresentationRecordsTableCreateCompanionBuilder =
    ProjectPresentationRecordsCompanion Function({
      required String projectId,
      Value<bool> followsGlobal,
      Value<String> profileJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProjectPresentationRecordsTableUpdateCompanionBuilder =
    ProjectPresentationRecordsCompanion Function({
      Value<String> projectId,
      Value<bool> followsGlobal,
      Value<String> profileJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProjectPresentationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectPresentationRecordsTable> {
  $$ProjectPresentationRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get followsGlobal => $composableBuilder(
    column: $table.followsGlobal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectPresentationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectPresentationRecordsTable> {
  $$ProjectPresentationRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get followsGlobal => $composableBuilder(
    column: $table.followsGlobal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectPresentationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectPresentationRecordsTable> {
  $$ProjectPresentationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<bool> get followsGlobal => $composableBuilder(
    column: $table.followsGlobal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProjectPresentationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectPresentationRecordsTable,
          ProjectPresentationRecord,
          $$ProjectPresentationRecordsTableFilterComposer,
          $$ProjectPresentationRecordsTableOrderingComposer,
          $$ProjectPresentationRecordsTableAnnotationComposer,
          $$ProjectPresentationRecordsTableCreateCompanionBuilder,
          $$ProjectPresentationRecordsTableUpdateCompanionBuilder,
          (
            ProjectPresentationRecord,
            BaseReferences<
              _$AppDatabase,
              $ProjectPresentationRecordsTable,
              ProjectPresentationRecord
            >,
          ),
          ProjectPresentationRecord,
          PrefetchHooks Function()
        > {
  $$ProjectPresentationRecordsTableTableManager(
    _$AppDatabase db,
    $ProjectPresentationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectPresentationRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProjectPresentationRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProjectPresentationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> projectId = const Value.absent(),
                Value<bool> followsGlobal = const Value.absent(),
                Value<String> profileJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectPresentationRecordsCompanion(
                projectId: projectId,
                followsGlobal: followsGlobal,
                profileJson: profileJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String projectId,
                Value<bool> followsGlobal = const Value.absent(),
                Value<String> profileJson = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProjectPresentationRecordsCompanion.insert(
                projectId: projectId,
                followsGlobal: followsGlobal,
                profileJson: profileJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectPresentationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectPresentationRecordsTable,
      ProjectPresentationRecord,
      $$ProjectPresentationRecordsTableFilterComposer,
      $$ProjectPresentationRecordsTableOrderingComposer,
      $$ProjectPresentationRecordsTableAnnotationComposer,
      $$ProjectPresentationRecordsTableCreateCompanionBuilder,
      $$ProjectPresentationRecordsTableUpdateCompanionBuilder,
      (
        ProjectPresentationRecord,
        BaseReferences<
          _$AppDatabase,
          $ProjectPresentationRecordsTable,
          ProjectPresentationRecord
        >,
      ),
      ProjectPresentationRecord,
      PrefetchHooks Function()
    >;
typedef $$VisualAssetBindingRecordsTableCreateCompanionBuilder =
    VisualAssetBindingRecordsCompanion Function({
      required String id,
      required String projectId,
      required String ownerKind,
      Value<String?> ownerId,
      required String slot,
      required String sourceAttachmentId,
      Value<String?> derivedAttachmentId,
      Value<String> cropJson,
      Value<String> treatmentJson,
      Value<String> disclosureJson,
      Value<String> themeOverridesJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$VisualAssetBindingRecordsTableUpdateCompanionBuilder =
    VisualAssetBindingRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> ownerKind,
      Value<String?> ownerId,
      Value<String> slot,
      Value<String> sourceAttachmentId,
      Value<String?> derivedAttachmentId,
      Value<String> cropJson,
      Value<String> treatmentJson,
      Value<String> disclosureJson,
      Value<String> themeOverridesJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$VisualAssetBindingRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $VisualAssetBindingRecordsTable> {
  $$VisualAssetBindingRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerKind => $composableBuilder(
    column: $table.ownerKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceAttachmentId => $composableBuilder(
    column: $table.sourceAttachmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get derivedAttachmentId => $composableBuilder(
    column: $table.derivedAttachmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cropJson => $composableBuilder(
    column: $table.cropJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get treatmentJson => $composableBuilder(
    column: $table.treatmentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeOverridesJson => $composableBuilder(
    column: $table.themeOverridesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisualAssetBindingRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $VisualAssetBindingRecordsTable> {
  $$VisualAssetBindingRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerKind => $composableBuilder(
    column: $table.ownerKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceAttachmentId => $composableBuilder(
    column: $table.sourceAttachmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get derivedAttachmentId => $composableBuilder(
    column: $table.derivedAttachmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cropJson => $composableBuilder(
    column: $table.cropJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get treatmentJson => $composableBuilder(
    column: $table.treatmentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeOverridesJson => $composableBuilder(
    column: $table.themeOverridesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisualAssetBindingRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisualAssetBindingRecordsTable> {
  $$VisualAssetBindingRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get ownerKind =>
      $composableBuilder(column: $table.ownerKind, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get sourceAttachmentId => $composableBuilder(
    column: $table.sourceAttachmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get derivedAttachmentId => $composableBuilder(
    column: $table.derivedAttachmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cropJson =>
      $composableBuilder(column: $table.cropJson, builder: (column) => column);

  GeneratedColumn<String> get treatmentJson => $composableBuilder(
    column: $table.treatmentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeOverridesJson => $composableBuilder(
    column: $table.themeOverridesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VisualAssetBindingRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisualAssetBindingRecordsTable,
          VisualAssetBindingRecord,
          $$VisualAssetBindingRecordsTableFilterComposer,
          $$VisualAssetBindingRecordsTableOrderingComposer,
          $$VisualAssetBindingRecordsTableAnnotationComposer,
          $$VisualAssetBindingRecordsTableCreateCompanionBuilder,
          $$VisualAssetBindingRecordsTableUpdateCompanionBuilder,
          (
            VisualAssetBindingRecord,
            BaseReferences<
              _$AppDatabase,
              $VisualAssetBindingRecordsTable,
              VisualAssetBindingRecord
            >,
          ),
          VisualAssetBindingRecord,
          PrefetchHooks Function()
        > {
  $$VisualAssetBindingRecordsTableTableManager(
    _$AppDatabase db,
    $VisualAssetBindingRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisualAssetBindingRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$VisualAssetBindingRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VisualAssetBindingRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> ownerKind = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> slot = const Value.absent(),
                Value<String> sourceAttachmentId = const Value.absent(),
                Value<String?> derivedAttachmentId = const Value.absent(),
                Value<String> cropJson = const Value.absent(),
                Value<String> treatmentJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<String> themeOverridesJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisualAssetBindingRecordsCompanion(
                id: id,
                projectId: projectId,
                ownerKind: ownerKind,
                ownerId: ownerId,
                slot: slot,
                sourceAttachmentId: sourceAttachmentId,
                derivedAttachmentId: derivedAttachmentId,
                cropJson: cropJson,
                treatmentJson: treatmentJson,
                disclosureJson: disclosureJson,
                themeOverridesJson: themeOverridesJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String ownerKind,
                Value<String?> ownerId = const Value.absent(),
                required String slot,
                required String sourceAttachmentId,
                Value<String?> derivedAttachmentId = const Value.absent(),
                Value<String> cropJson = const Value.absent(),
                Value<String> treatmentJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<String> themeOverridesJson = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => VisualAssetBindingRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                ownerKind: ownerKind,
                ownerId: ownerId,
                slot: slot,
                sourceAttachmentId: sourceAttachmentId,
                derivedAttachmentId: derivedAttachmentId,
                cropJson: cropJson,
                treatmentJson: treatmentJson,
                disclosureJson: disclosureJson,
                themeOverridesJson: themeOverridesJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisualAssetBindingRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisualAssetBindingRecordsTable,
      VisualAssetBindingRecord,
      $$VisualAssetBindingRecordsTableFilterComposer,
      $$VisualAssetBindingRecordsTableOrderingComposer,
      $$VisualAssetBindingRecordsTableAnnotationComposer,
      $$VisualAssetBindingRecordsTableCreateCompanionBuilder,
      $$VisualAssetBindingRecordsTableUpdateCompanionBuilder,
      (
        VisualAssetBindingRecord,
        BaseReferences<
          _$AppDatabase,
          $VisualAssetBindingRecordsTable,
          VisualAssetBindingRecord
        >,
      ),
      VisualAssetBindingRecord,
      PrefetchHooks Function()
    >;
typedef $$WorkspaceDraftRecordsTableCreateCompanionBuilder =
    WorkspaceDraftRecordsCompanion Function({
      required String id,
      required String projectId,
      Value<String> branchId,
      required String surface,
      Value<String> contextKey,
      required String payloadJson,
      Value<String> status,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WorkspaceDraftRecordsTableUpdateCompanionBuilder =
    WorkspaceDraftRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String> surface,
      Value<String> contextKey,
      Value<String> payloadJson,
      Value<String> status,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WorkspaceDraftRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkspaceDraftRecordsTable> {
  $$WorkspaceDraftRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextKey => $composableBuilder(
    column: $table.contextKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkspaceDraftRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkspaceDraftRecordsTable> {
  $$WorkspaceDraftRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextKey => $composableBuilder(
    column: $table.contextKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkspaceDraftRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkspaceDraftRecordsTable> {
  $$WorkspaceDraftRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get surface =>
      $composableBuilder(column: $table.surface, builder: (column) => column);

  GeneratedColumn<String> get contextKey => $composableBuilder(
    column: $table.contextKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorkspaceDraftRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkspaceDraftRecordsTable,
          WorkspaceDraftRecord,
          $$WorkspaceDraftRecordsTableFilterComposer,
          $$WorkspaceDraftRecordsTableOrderingComposer,
          $$WorkspaceDraftRecordsTableAnnotationComposer,
          $$WorkspaceDraftRecordsTableCreateCompanionBuilder,
          $$WorkspaceDraftRecordsTableUpdateCompanionBuilder,
          (
            WorkspaceDraftRecord,
            BaseReferences<
              _$AppDatabase,
              $WorkspaceDraftRecordsTable,
              WorkspaceDraftRecord
            >,
          ),
          WorkspaceDraftRecord,
          PrefetchHooks Function()
        > {
  $$WorkspaceDraftRecordsTableTableManager(
    _$AppDatabase db,
    $WorkspaceDraftRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkspaceDraftRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WorkspaceDraftRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkspaceDraftRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String> surface = const Value.absent(),
                Value<String> contextKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkspaceDraftRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                surface: surface,
                contextKey: contextKey,
                payloadJson: payloadJson,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                Value<String> branchId = const Value.absent(),
                required String surface,
                Value<String> contextKey = const Value.absent(),
                required String payloadJson,
                Value<String> status = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WorkspaceDraftRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                surface: surface,
                contextKey: contextKey,
                payloadJson: payloadJson,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkspaceDraftRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkspaceDraftRecordsTable,
      WorkspaceDraftRecord,
      $$WorkspaceDraftRecordsTableFilterComposer,
      $$WorkspaceDraftRecordsTableOrderingComposer,
      $$WorkspaceDraftRecordsTableAnnotationComposer,
      $$WorkspaceDraftRecordsTableCreateCompanionBuilder,
      $$WorkspaceDraftRecordsTableUpdateCompanionBuilder,
      (
        WorkspaceDraftRecord,
        BaseReferences<
          _$AppDatabase,
          $WorkspaceDraftRecordsTable,
          WorkspaceDraftRecord
        >,
      ),
      WorkspaceDraftRecord,
      PrefetchHooks Function()
    >;
typedef $$ChatChannelRecordsTableCreateCompanionBuilder =
    ChatChannelRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      required String kind,
      required String title,
      required String memberIdsJson,
      Value<String?> linkedInteractionId,
      Value<String?> createdById,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ChatChannelRecordsTableUpdateCompanionBuilder =
    ChatChannelRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String> kind,
      Value<String> title,
      Value<String> memberIdsJson,
      Value<String?> linkedInteractionId,
      Value<String?> createdById,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ChatChannelRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatChannelRecordsTable> {
  $$ChatChannelRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberIdsJson => $composableBuilder(
    column: $table.memberIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedInteractionId => $composableBuilder(
    column: $table.linkedInteractionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdById => $composableBuilder(
    column: $table.createdById,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatChannelRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatChannelRecordsTable> {
  $$ChatChannelRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberIdsJson => $composableBuilder(
    column: $table.memberIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedInteractionId => $composableBuilder(
    column: $table.linkedInteractionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdById => $composableBuilder(
    column: $table.createdById,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatChannelRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatChannelRecordsTable> {
  $$ChatChannelRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get memberIdsJson => $composableBuilder(
    column: $table.memberIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedInteractionId => $composableBuilder(
    column: $table.linkedInteractionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdById => $composableBuilder(
    column: $table.createdById,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ChatChannelRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatChannelRecordsTable,
          ChatChannelRecord,
          $$ChatChannelRecordsTableFilterComposer,
          $$ChatChannelRecordsTableOrderingComposer,
          $$ChatChannelRecordsTableAnnotationComposer,
          $$ChatChannelRecordsTableCreateCompanionBuilder,
          $$ChatChannelRecordsTableUpdateCompanionBuilder,
          (
            ChatChannelRecord,
            BaseReferences<
              _$AppDatabase,
              $ChatChannelRecordsTable,
              ChatChannelRecord
            >,
          ),
          ChatChannelRecord,
          PrefetchHooks Function()
        > {
  $$ChatChannelRecordsTableTableManager(
    _$AppDatabase db,
    $ChatChannelRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatChannelRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatChannelRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatChannelRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> memberIdsJson = const Value.absent(),
                Value<String?> linkedInteractionId = const Value.absent(),
                Value<String?> createdById = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatChannelRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                kind: kind,
                title: title,
                memberIdsJson: memberIdsJson,
                linkedInteractionId: linkedInteractionId,
                createdById: createdById,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                required String kind,
                required String title,
                required String memberIdsJson,
                Value<String?> linkedInteractionId = const Value.absent(),
                Value<String?> createdById = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ChatChannelRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                kind: kind,
                title: title,
                memberIdsJson: memberIdsJson,
                linkedInteractionId: linkedInteractionId,
                createdById: createdById,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatChannelRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatChannelRecordsTable,
      ChatChannelRecord,
      $$ChatChannelRecordsTableFilterComposer,
      $$ChatChannelRecordsTableOrderingComposer,
      $$ChatChannelRecordsTableAnnotationComposer,
      $$ChatChannelRecordsTableCreateCompanionBuilder,
      $$ChatChannelRecordsTableUpdateCompanionBuilder,
      (
        ChatChannelRecord,
        BaseReferences<
          _$AppDatabase,
          $ChatChannelRecordsTable,
          ChatChannelRecord
        >,
      ),
      ChatChannelRecord,
      PrefetchHooks Function()
    >;
typedef $$ChatMessageRecordsTableCreateCompanionBuilder =
    ChatMessageRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      required String channelId,
      Value<String?> senderId,
      required String body,
      required String visibility,
      Value<String?> sourceEventId,
      required DateTime deliverAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ChatMessageRecordsTableUpdateCompanionBuilder =
    ChatMessageRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String> channelId,
      Value<String?> senderId,
      Value<String> body,
      Value<String> visibility,
      Value<String?> sourceEventId,
      Value<DateTime> deliverAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ChatMessageRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessageRecordsTable> {
  $$ChatMessageRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deliverAt => $composableBuilder(
    column: $table.deliverAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatMessageRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessageRecordsTable> {
  $$ChatMessageRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deliverAt => $composableBuilder(
    column: $table.deliverAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatMessageRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessageRecordsTable> {
  $$ChatMessageRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deliverAt =>
      $composableBuilder(column: $table.deliverAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChatMessageRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessageRecordsTable,
          ChatMessageRecord,
          $$ChatMessageRecordsTableFilterComposer,
          $$ChatMessageRecordsTableOrderingComposer,
          $$ChatMessageRecordsTableAnnotationComposer,
          $$ChatMessageRecordsTableCreateCompanionBuilder,
          $$ChatMessageRecordsTableUpdateCompanionBuilder,
          (
            ChatMessageRecord,
            BaseReferences<
              _$AppDatabase,
              $ChatMessageRecordsTable,
              ChatMessageRecord
            >,
          ),
          ChatMessageRecord,
          PrefetchHooks Function()
        > {
  $$ChatMessageRecordsTableTableManager(
    _$AppDatabase db,
    $ChatMessageRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessageRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessageRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessageRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String> channelId = const Value.absent(),
                Value<String?> senderId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<String?> sourceEventId = const Value.absent(),
                Value<DateTime> deliverAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessageRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                channelId: channelId,
                senderId: senderId,
                body: body,
                visibility: visibility,
                sourceEventId: sourceEventId,
                deliverAt: deliverAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                required String channelId,
                Value<String?> senderId = const Value.absent(),
                required String body,
                required String visibility,
                Value<String?> sourceEventId = const Value.absent(),
                required DateTime deliverAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ChatMessageRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                channelId: channelId,
                senderId: senderId,
                body: body,
                visibility: visibility,
                sourceEventId: sourceEventId,
                deliverAt: deliverAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatMessageRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessageRecordsTable,
      ChatMessageRecord,
      $$ChatMessageRecordsTableFilterComposer,
      $$ChatMessageRecordsTableOrderingComposer,
      $$ChatMessageRecordsTableAnnotationComposer,
      $$ChatMessageRecordsTableCreateCompanionBuilder,
      $$ChatMessageRecordsTableUpdateCompanionBuilder,
      (
        ChatMessageRecord,
        BaseReferences<
          _$AppDatabase,
          $ChatMessageRecordsTable,
          ChatMessageRecord
        >,
      ),
      ChatMessageRecord,
      PrefetchHooks Function()
    >;
typedef $$InteractionRecordsTableCreateCompanionBuilder =
    InteractionRecordsCompanion Function({
      required String id,
      required String projectId,
      required String branchId,
      Value<String?> simulationRunId,
      Value<String?> sourceActionId,
      required String initiatorId,
      required String targetIdsJson,
      required String kind,
      required String status,
      required String requestJson,
      Value<String> responseJson,
      required String visibility,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$InteractionRecordsTableUpdateCompanionBuilder =
    InteractionRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> branchId,
      Value<String?> simulationRunId,
      Value<String?> sourceActionId,
      Value<String> initiatorId,
      Value<String> targetIdsJson,
      Value<String> kind,
      Value<String> status,
      Value<String> requestJson,
      Value<String> responseJson,
      Value<String> visibility,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$InteractionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $InteractionRecordsTable> {
  $$InteractionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceActionId => $composableBuilder(
    column: $table.sourceActionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get initiatorId => $composableBuilder(
    column: $table.initiatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetIdsJson => $composableBuilder(
    column: $table.targetIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responseJson => $composableBuilder(
    column: $table.responseJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InteractionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $InteractionRecordsTable> {
  $$InteractionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceActionId => $composableBuilder(
    column: $table.sourceActionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get initiatorId => $composableBuilder(
    column: $table.initiatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetIdsJson => $composableBuilder(
    column: $table.targetIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responseJson => $composableBuilder(
    column: $table.responseJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InteractionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InteractionRecordsTable> {
  $$InteractionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get simulationRunId => $composableBuilder(
    column: $table.simulationRunId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceActionId => $composableBuilder(
    column: $table.sourceActionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get initiatorId => $composableBuilder(
    column: $table.initiatorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetIdsJson => $composableBuilder(
    column: $table.targetIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get responseJson => $composableBuilder(
    column: $table.responseJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InteractionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InteractionRecordsTable,
          InteractionRecord,
          $$InteractionRecordsTableFilterComposer,
          $$InteractionRecordsTableOrderingComposer,
          $$InteractionRecordsTableAnnotationComposer,
          $$InteractionRecordsTableCreateCompanionBuilder,
          $$InteractionRecordsTableUpdateCompanionBuilder,
          (
            InteractionRecord,
            BaseReferences<
              _$AppDatabase,
              $InteractionRecordsTable,
              InteractionRecord
            >,
          ),
          InteractionRecord,
          PrefetchHooks Function()
        > {
  $$InteractionRecordsTableTableManager(
    _$AppDatabase db,
    $InteractionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InteractionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InteractionRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InteractionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<String?> simulationRunId = const Value.absent(),
                Value<String?> sourceActionId = const Value.absent(),
                Value<String> initiatorId = const Value.absent(),
                Value<String> targetIdsJson = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> requestJson = const Value.absent(),
                Value<String> responseJson = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InteractionRecordsCompanion(
                id: id,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                sourceActionId: sourceActionId,
                initiatorId: initiatorId,
                targetIdsJson: targetIdsJson,
                kind: kind,
                status: status,
                requestJson: requestJson,
                responseJson: responseJson,
                visibility: visibility,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String branchId,
                Value<String?> simulationRunId = const Value.absent(),
                Value<String?> sourceActionId = const Value.absent(),
                required String initiatorId,
                required String targetIdsJson,
                required String kind,
                required String status,
                required String requestJson,
                Value<String> responseJson = const Value.absent(),
                required String visibility,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InteractionRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                branchId: branchId,
                simulationRunId: simulationRunId,
                sourceActionId: sourceActionId,
                initiatorId: initiatorId,
                targetIdsJson: targetIdsJson,
                kind: kind,
                status: status,
                requestJson: requestJson,
                responseJson: responseJson,
                visibility: visibility,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InteractionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InteractionRecordsTable,
      InteractionRecord,
      $$InteractionRecordsTableFilterComposer,
      $$InteractionRecordsTableOrderingComposer,
      $$InteractionRecordsTableAnnotationComposer,
      $$InteractionRecordsTableCreateCompanionBuilder,
      $$InteractionRecordsTableUpdateCompanionBuilder,
      (
        InteractionRecord,
        BaseReferences<
          _$AppDatabase,
          $InteractionRecordsTable,
          InteractionRecord
        >,
      ),
      InteractionRecord,
      PrefetchHooks Function()
    >;
typedef $$WorldMapRecordsTableCreateCompanionBuilder =
    WorldMapRecordsCompanion Function({
      required String id,
      required String projectId,
      required String name,
      Value<String?> baseAttachmentId,
      Value<int> width,
      Value<int> height,
      Value<String> viewportJson,
      Value<String> disclosureJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WorldMapRecordsTableUpdateCompanionBuilder =
    WorldMapRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> name,
      Value<String?> baseAttachmentId,
      Value<int> width,
      Value<int> height,
      Value<String> viewportJson,
      Value<String> disclosureJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WorldMapRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WorldMapRecordsTable> {
  $$WorldMapRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseAttachmentId => $composableBuilder(
    column: $table.baseAttachmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get viewportJson => $composableBuilder(
    column: $table.viewportJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorldMapRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldMapRecordsTable> {
  $$WorldMapRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseAttachmentId => $composableBuilder(
    column: $table.baseAttachmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get viewportJson => $composableBuilder(
    column: $table.viewportJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorldMapRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldMapRecordsTable> {
  $$WorldMapRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseAttachmentId => $composableBuilder(
    column: $table.baseAttachmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get viewportJson => $composableBuilder(
    column: $table.viewportJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorldMapRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldMapRecordsTable,
          WorldMapRecord,
          $$WorldMapRecordsTableFilterComposer,
          $$WorldMapRecordsTableOrderingComposer,
          $$WorldMapRecordsTableAnnotationComposer,
          $$WorldMapRecordsTableCreateCompanionBuilder,
          $$WorldMapRecordsTableUpdateCompanionBuilder,
          (
            WorldMapRecord,
            BaseReferences<
              _$AppDatabase,
              $WorldMapRecordsTable,
              WorldMapRecord
            >,
          ),
          WorldMapRecord,
          PrefetchHooks Function()
        > {
  $$WorldMapRecordsTableTableManager(
    _$AppDatabase db,
    $WorldMapRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldMapRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldMapRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldMapRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> baseAttachmentId = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<String> viewportJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldMapRecordsCompanion(
                id: id,
                projectId: projectId,
                name: name,
                baseAttachmentId: baseAttachmentId,
                width: width,
                height: height,
                viewportJson: viewportJson,
                disclosureJson: disclosureJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String name,
                Value<String?> baseAttachmentId = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<String> viewportJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WorldMapRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                name: name,
                baseAttachmentId: baseAttachmentId,
                width: width,
                height: height,
                viewportJson: viewportJson,
                disclosureJson: disclosureJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorldMapRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldMapRecordsTable,
      WorldMapRecord,
      $$WorldMapRecordsTableFilterComposer,
      $$WorldMapRecordsTableOrderingComposer,
      $$WorldMapRecordsTableAnnotationComposer,
      $$WorldMapRecordsTableCreateCompanionBuilder,
      $$WorldMapRecordsTableUpdateCompanionBuilder,
      (
        WorldMapRecord,
        BaseReferences<_$AppDatabase, $WorldMapRecordsTable, WorldMapRecord>,
      ),
      WorldMapRecord,
      PrefetchHooks Function()
    >;
typedef $$MapLayerRecordsTableCreateCompanionBuilder =
    MapLayerRecordsCompanion Function({
      required String id,
      required String projectId,
      required String mapId,
      required String name,
      Value<String> kind,
      Value<int> sortOrder,
      Value<bool> visible,
      Value<bool> locked,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MapLayerRecordsTableUpdateCompanionBuilder =
    MapLayerRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> mapId,
      Value<String> name,
      Value<String> kind,
      Value<int> sortOrder,
      Value<bool> visible,
      Value<bool> locked,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MapLayerRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MapLayerRecordsTable> {
  $$MapLayerRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mapId => $composableBuilder(
    column: $table.mapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MapLayerRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MapLayerRecordsTable> {
  $$MapLayerRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapId => $composableBuilder(
    column: $table.mapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MapLayerRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MapLayerRecordsTable> {
  $$MapLayerRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get mapId =>
      $composableBuilder(column: $table.mapId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get visible =>
      $composableBuilder(column: $table.visible, builder: (column) => column);

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MapLayerRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MapLayerRecordsTable,
          MapLayerRecord,
          $$MapLayerRecordsTableFilterComposer,
          $$MapLayerRecordsTableOrderingComposer,
          $$MapLayerRecordsTableAnnotationComposer,
          $$MapLayerRecordsTableCreateCompanionBuilder,
          $$MapLayerRecordsTableUpdateCompanionBuilder,
          (
            MapLayerRecord,
            BaseReferences<
              _$AppDatabase,
              $MapLayerRecordsTable,
              MapLayerRecord
            >,
          ),
          MapLayerRecord,
          PrefetchHooks Function()
        > {
  $$MapLayerRecordsTableTableManager(
    _$AppDatabase db,
    $MapLayerRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MapLayerRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MapLayerRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MapLayerRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> mapId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> visible = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MapLayerRecordsCompanion(
                id: id,
                projectId: projectId,
                mapId: mapId,
                name: name,
                kind: kind,
                sortOrder: sortOrder,
                visible: visible,
                locked: locked,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String mapId,
                required String name,
                Value<String> kind = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> visible = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MapLayerRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                mapId: mapId,
                name: name,
                kind: kind,
                sortOrder: sortOrder,
                visible: visible,
                locked: locked,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MapLayerRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MapLayerRecordsTable,
      MapLayerRecord,
      $$MapLayerRecordsTableFilterComposer,
      $$MapLayerRecordsTableOrderingComposer,
      $$MapLayerRecordsTableAnnotationComposer,
      $$MapLayerRecordsTableCreateCompanionBuilder,
      $$MapLayerRecordsTableUpdateCompanionBuilder,
      (
        MapLayerRecord,
        BaseReferences<_$AppDatabase, $MapLayerRecordsTable, MapLayerRecord>,
      ),
      MapLayerRecord,
      PrefetchHooks Function()
    >;
typedef $$MapFeatureRecordsTableCreateCompanionBuilder =
    MapFeatureRecordsCompanion Function({
      required String id,
      required String projectId,
      required String mapId,
      required String layerId,
      required String kind,
      required String label,
      required String geometryJson,
      Value<String> styleJson,
      Value<String> linkedRefsJson,
      Value<String> disclosureJson,
      Value<String?> sourceEventId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MapFeatureRecordsTableUpdateCompanionBuilder =
    MapFeatureRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> mapId,
      Value<String> layerId,
      Value<String> kind,
      Value<String> label,
      Value<String> geometryJson,
      Value<String> styleJson,
      Value<String> linkedRefsJson,
      Value<String> disclosureJson,
      Value<String?> sourceEventId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MapFeatureRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MapFeatureRecordsTable> {
  $$MapFeatureRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mapId => $composableBuilder(
    column: $table.mapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layerId => $composableBuilder(
    column: $table.layerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get styleJson => $composableBuilder(
    column: $table.styleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedRefsJson => $composableBuilder(
    column: $table.linkedRefsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MapFeatureRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MapFeatureRecordsTable> {
  $$MapFeatureRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapId => $composableBuilder(
    column: $table.mapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layerId => $composableBuilder(
    column: $table.layerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get styleJson => $composableBuilder(
    column: $table.styleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedRefsJson => $composableBuilder(
    column: $table.linkedRefsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MapFeatureRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MapFeatureRecordsTable> {
  $$MapFeatureRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get mapId =>
      $composableBuilder(column: $table.mapId, builder: (column) => column);

  GeneratedColumn<String> get layerId =>
      $composableBuilder(column: $table.layerId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get styleJson =>
      $composableBuilder(column: $table.styleJson, builder: (column) => column);

  GeneratedColumn<String> get linkedRefsJson => $composableBuilder(
    column: $table.linkedRefsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disclosureJson => $composableBuilder(
    column: $table.disclosureJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MapFeatureRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MapFeatureRecordsTable,
          MapFeatureRecord,
          $$MapFeatureRecordsTableFilterComposer,
          $$MapFeatureRecordsTableOrderingComposer,
          $$MapFeatureRecordsTableAnnotationComposer,
          $$MapFeatureRecordsTableCreateCompanionBuilder,
          $$MapFeatureRecordsTableUpdateCompanionBuilder,
          (
            MapFeatureRecord,
            BaseReferences<
              _$AppDatabase,
              $MapFeatureRecordsTable,
              MapFeatureRecord
            >,
          ),
          MapFeatureRecord,
          PrefetchHooks Function()
        > {
  $$MapFeatureRecordsTableTableManager(
    _$AppDatabase db,
    $MapFeatureRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MapFeatureRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MapFeatureRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MapFeatureRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> mapId = const Value.absent(),
                Value<String> layerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> geometryJson = const Value.absent(),
                Value<String> styleJson = const Value.absent(),
                Value<String> linkedRefsJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<String?> sourceEventId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MapFeatureRecordsCompanion(
                id: id,
                projectId: projectId,
                mapId: mapId,
                layerId: layerId,
                kind: kind,
                label: label,
                geometryJson: geometryJson,
                styleJson: styleJson,
                linkedRefsJson: linkedRefsJson,
                disclosureJson: disclosureJson,
                sourceEventId: sourceEventId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String mapId,
                required String layerId,
                required String kind,
                required String label,
                required String geometryJson,
                Value<String> styleJson = const Value.absent(),
                Value<String> linkedRefsJson = const Value.absent(),
                Value<String> disclosureJson = const Value.absent(),
                Value<String?> sourceEventId = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MapFeatureRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                mapId: mapId,
                layerId: layerId,
                kind: kind,
                label: label,
                geometryJson: geometryJson,
                styleJson: styleJson,
                linkedRefsJson: linkedRefsJson,
                disclosureJson: disclosureJson,
                sourceEventId: sourceEventId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MapFeatureRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MapFeatureRecordsTable,
      MapFeatureRecord,
      $$MapFeatureRecordsTableFilterComposer,
      $$MapFeatureRecordsTableOrderingComposer,
      $$MapFeatureRecordsTableAnnotationComposer,
      $$MapFeatureRecordsTableCreateCompanionBuilder,
      $$MapFeatureRecordsTableUpdateCompanionBuilder,
      (
        MapFeatureRecord,
        BaseReferences<
          _$AppDatabase,
          $MapFeatureRecordsTable,
          MapFeatureRecord
        >,
      ),
      MapFeatureRecord,
      PrefetchHooks Function()
    >;
typedef $$ManuscriptRecordsTableCreateCompanionBuilder =
    ManuscriptRecordsCompanion Function({
      required String id,
      required String projectId,
      required String title,
      Value<String> synopsis,
      Value<String> status,
      Value<String?> sourceBranchId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ManuscriptRecordsTableUpdateCompanionBuilder =
    ManuscriptRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> title,
      Value<String> synopsis,
      Value<String> status,
      Value<String?> sourceBranchId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ManuscriptRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ManuscriptRecordsTable> {
  $$ManuscriptRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceBranchId => $composableBuilder(
    column: $table.sourceBranchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ManuscriptRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ManuscriptRecordsTable> {
  $$ManuscriptRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceBranchId => $composableBuilder(
    column: $table.sourceBranchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ManuscriptRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ManuscriptRecordsTable> {
  $$ManuscriptRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get synopsis =>
      $composableBuilder(column: $table.synopsis, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get sourceBranchId => $composableBuilder(
    column: $table.sourceBranchId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ManuscriptRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ManuscriptRecordsTable,
          ManuscriptRecord,
          $$ManuscriptRecordsTableFilterComposer,
          $$ManuscriptRecordsTableOrderingComposer,
          $$ManuscriptRecordsTableAnnotationComposer,
          $$ManuscriptRecordsTableCreateCompanionBuilder,
          $$ManuscriptRecordsTableUpdateCompanionBuilder,
          (
            ManuscriptRecord,
            BaseReferences<
              _$AppDatabase,
              $ManuscriptRecordsTable,
              ManuscriptRecord
            >,
          ),
          ManuscriptRecord,
          PrefetchHooks Function()
        > {
  $$ManuscriptRecordsTableTableManager(
    _$AppDatabase db,
    $ManuscriptRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManuscriptRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ManuscriptRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ManuscriptRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> synopsis = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> sourceBranchId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManuscriptRecordsCompanion(
                id: id,
                projectId: projectId,
                title: title,
                synopsis: synopsis,
                status: status,
                sourceBranchId: sourceBranchId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String title,
                Value<String> synopsis = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> sourceBranchId = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ManuscriptRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                title: title,
                synopsis: synopsis,
                status: status,
                sourceBranchId: sourceBranchId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ManuscriptRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ManuscriptRecordsTable,
      ManuscriptRecord,
      $$ManuscriptRecordsTableFilterComposer,
      $$ManuscriptRecordsTableOrderingComposer,
      $$ManuscriptRecordsTableAnnotationComposer,
      $$ManuscriptRecordsTableCreateCompanionBuilder,
      $$ManuscriptRecordsTableUpdateCompanionBuilder,
      (
        ManuscriptRecord,
        BaseReferences<
          _$AppDatabase,
          $ManuscriptRecordsTable,
          ManuscriptRecord
        >,
      ),
      ManuscriptRecord,
      PrefetchHooks Function()
    >;
typedef $$ManuscriptSectionRecordsTableCreateCompanionBuilder =
    ManuscriptSectionRecordsCompanion Function({
      required String id,
      required String projectId,
      required String manuscriptId,
      Value<String?> parentSectionId,
      Value<int> sortOrder,
      required String title,
      Value<String> bodyMarkdown,
      Value<String> notes,
      Value<String> status,
      Value<String> linkedRefsJson,
      Value<String?> sourceBranchId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ManuscriptSectionRecordsTableUpdateCompanionBuilder =
    ManuscriptSectionRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> manuscriptId,
      Value<String?> parentSectionId,
      Value<int> sortOrder,
      Value<String> title,
      Value<String> bodyMarkdown,
      Value<String> notes,
      Value<String> status,
      Value<String> linkedRefsJson,
      Value<String?> sourceBranchId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ManuscriptSectionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ManuscriptSectionRecordsTable> {
  $$ManuscriptSectionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manuscriptId => $composableBuilder(
    column: $table.manuscriptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentSectionId => $composableBuilder(
    column: $table.parentSectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyMarkdown => $composableBuilder(
    column: $table.bodyMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedRefsJson => $composableBuilder(
    column: $table.linkedRefsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceBranchId => $composableBuilder(
    column: $table.sourceBranchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ManuscriptSectionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ManuscriptSectionRecordsTable> {
  $$ManuscriptSectionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manuscriptId => $composableBuilder(
    column: $table.manuscriptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentSectionId => $composableBuilder(
    column: $table.parentSectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyMarkdown => $composableBuilder(
    column: $table.bodyMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedRefsJson => $composableBuilder(
    column: $table.linkedRefsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceBranchId => $composableBuilder(
    column: $table.sourceBranchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ManuscriptSectionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ManuscriptSectionRecordsTable> {
  $$ManuscriptSectionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get manuscriptId => $composableBuilder(
    column: $table.manuscriptId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentSectionId => $composableBuilder(
    column: $table.parentSectionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get bodyMarkdown => $composableBuilder(
    column: $table.bodyMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get linkedRefsJson => $composableBuilder(
    column: $table.linkedRefsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceBranchId => $composableBuilder(
    column: $table.sourceBranchId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ManuscriptSectionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ManuscriptSectionRecordsTable,
          ManuscriptSectionRecord,
          $$ManuscriptSectionRecordsTableFilterComposer,
          $$ManuscriptSectionRecordsTableOrderingComposer,
          $$ManuscriptSectionRecordsTableAnnotationComposer,
          $$ManuscriptSectionRecordsTableCreateCompanionBuilder,
          $$ManuscriptSectionRecordsTableUpdateCompanionBuilder,
          (
            ManuscriptSectionRecord,
            BaseReferences<
              _$AppDatabase,
              $ManuscriptSectionRecordsTable,
              ManuscriptSectionRecord
            >,
          ),
          ManuscriptSectionRecord,
          PrefetchHooks Function()
        > {
  $$ManuscriptSectionRecordsTableTableManager(
    _$AppDatabase db,
    $ManuscriptSectionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManuscriptSectionRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ManuscriptSectionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ManuscriptSectionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> manuscriptId = const Value.absent(),
                Value<String?> parentSectionId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> bodyMarkdown = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> linkedRefsJson = const Value.absent(),
                Value<String?> sourceBranchId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManuscriptSectionRecordsCompanion(
                id: id,
                projectId: projectId,
                manuscriptId: manuscriptId,
                parentSectionId: parentSectionId,
                sortOrder: sortOrder,
                title: title,
                bodyMarkdown: bodyMarkdown,
                notes: notes,
                status: status,
                linkedRefsJson: linkedRefsJson,
                sourceBranchId: sourceBranchId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String manuscriptId,
                Value<String?> parentSectionId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required String title,
                Value<String> bodyMarkdown = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> linkedRefsJson = const Value.absent(),
                Value<String?> sourceBranchId = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ManuscriptSectionRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                manuscriptId: manuscriptId,
                parentSectionId: parentSectionId,
                sortOrder: sortOrder,
                title: title,
                bodyMarkdown: bodyMarkdown,
                notes: notes,
                status: status,
                linkedRefsJson: linkedRefsJson,
                sourceBranchId: sourceBranchId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ManuscriptSectionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ManuscriptSectionRecordsTable,
      ManuscriptSectionRecord,
      $$ManuscriptSectionRecordsTableFilterComposer,
      $$ManuscriptSectionRecordsTableOrderingComposer,
      $$ManuscriptSectionRecordsTableAnnotationComposer,
      $$ManuscriptSectionRecordsTableCreateCompanionBuilder,
      $$ManuscriptSectionRecordsTableUpdateCompanionBuilder,
      (
        ManuscriptSectionRecord,
        BaseReferences<
          _$AppDatabase,
          $ManuscriptSectionRecordsTable,
          ManuscriptSectionRecord
        >,
      ),
      ManuscriptSectionRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProjectRecordsTableTableManager get projectRecords =>
      $$ProjectRecordsTableTableManager(_db, _db.projectRecords);
  $$BranchRecordsTableTableManager get branchRecords =>
      $$BranchRecordsTableTableManager(_db, _db.branchRecords);
  $$CanonDocumentRecordsTableTableManager get canonDocumentRecords =>
      $$CanonDocumentRecordsTableTableManager(_db, _db.canonDocumentRecords);
  $$EntityTypeRecordsTableTableManager get entityTypeRecords =>
      $$EntityTypeRecordsTableTableManager(_db, _db.entityTypeRecords);
  $$WorldEntityRecordsTableTableManager get worldEntityRecords =>
      $$WorldEntityRecordsTableTableManager(_db, _db.worldEntityRecords);
  $$RelationRecordsTableTableManager get relationRecords =>
      $$RelationRecordsTableTableManager(_db, _db.relationRecords);
  $$RuleRecordsTableTableManager get ruleRecords =>
      $$RuleRecordsTableTableManager(_db, _db.ruleRecords);
  $$SimulationRunRecordsTableTableManager get simulationRunRecords =>
      $$SimulationRunRecordsTableTableManager(_db, _db.simulationRunRecords);
  $$MemorySummaryRecordsTableTableManager get memorySummaryRecords =>
      $$MemorySummaryRecordsTableTableManager(_db, _db.memorySummaryRecords);
  $$ActionProposalRecordsTableTableManager get actionProposalRecords =>
      $$ActionProposalRecordsTableTableManager(_db, _db.actionProposalRecords);
  $$WorldEventRecordsTableTableManager get worldEventRecords =>
      $$WorldEventRecordsTableTableManager(_db, _db.worldEventRecords);
  $$KnowledgeRecordsTableTableManager get knowledgeRecords =>
      $$KnowledgeRecordsTableTableManager(_db, _db.knowledgeRecords);
  $$AttachmentRecordsTableTableManager get attachmentRecords =>
      $$AttachmentRecordsTableTableManager(_db, _db.attachmentRecords);
  $$ProviderProfileRecordsTableTableManager get providerProfileRecords =>
      $$ProviderProfileRecordsTableTableManager(
        _db,
        _db.providerProfileRecords,
      );
  $$CheckpointRecordsTableTableManager get checkpointRecords =>
      $$CheckpointRecordsTableTableManager(_db, _db.checkpointRecords);
  $$ModelPriceRecordsTableTableManager get modelPriceRecords =>
      $$ModelPriceRecordsTableTableManager(_db, _db.modelPriceRecords);
  $$AutoRunRecordsTableTableManager get autoRunRecords =>
      $$AutoRunRecordsTableTableManager(_db, _db.autoRunRecords);
  $$ModelUsageRecordsTableTableManager get modelUsageRecords =>
      $$ModelUsageRecordsTableTableManager(_db, _db.modelUsageRecords);
  $$ArchiveImportRecordsTableTableManager get archiveImportRecords =>
      $$ArchiveImportRecordsTableTableManager(_db, _db.archiveImportRecords);
  $$SchemaMigrationRecordsTableTableManager get schemaMigrationRecords =>
      $$SchemaMigrationRecordsTableTableManager(
        _db,
        _db.schemaMigrationRecords,
      );
  $$AppPreferenceRecordsTableTableManager get appPreferenceRecords =>
      $$AppPreferenceRecordsTableTableManager(_db, _db.appPreferenceRecords);
  $$ProjectPresentationRecordsTableTableManager
  get projectPresentationRecords =>
      $$ProjectPresentationRecordsTableTableManager(
        _db,
        _db.projectPresentationRecords,
      );
  $$VisualAssetBindingRecordsTableTableManager get visualAssetBindingRecords =>
      $$VisualAssetBindingRecordsTableTableManager(
        _db,
        _db.visualAssetBindingRecords,
      );
  $$WorkspaceDraftRecordsTableTableManager get workspaceDraftRecords =>
      $$WorkspaceDraftRecordsTableTableManager(_db, _db.workspaceDraftRecords);
  $$ChatChannelRecordsTableTableManager get chatChannelRecords =>
      $$ChatChannelRecordsTableTableManager(_db, _db.chatChannelRecords);
  $$ChatMessageRecordsTableTableManager get chatMessageRecords =>
      $$ChatMessageRecordsTableTableManager(_db, _db.chatMessageRecords);
  $$InteractionRecordsTableTableManager get interactionRecords =>
      $$InteractionRecordsTableTableManager(_db, _db.interactionRecords);
  $$WorldMapRecordsTableTableManager get worldMapRecords =>
      $$WorldMapRecordsTableTableManager(_db, _db.worldMapRecords);
  $$MapLayerRecordsTableTableManager get mapLayerRecords =>
      $$MapLayerRecordsTableTableManager(_db, _db.mapLayerRecords);
  $$MapFeatureRecordsTableTableManager get mapFeatureRecords =>
      $$MapFeatureRecordsTableTableManager(_db, _db.mapFeatureRecords);
  $$ManuscriptRecordsTableTableManager get manuscriptRecords =>
      $$ManuscriptRecordsTableTableManager(_db, _db.manuscriptRecords);
  $$ManuscriptSectionRecordsTableTableManager get manuscriptSectionRecords =>
      $$ManuscriptSectionRecordsTableTableManager(
        _db,
        _db.manuscriptSectionRecords,
      );
}
