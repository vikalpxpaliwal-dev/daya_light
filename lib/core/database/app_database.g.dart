// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OfflineSyncEventsTable extends OfflineSyncEvents
    with TableInfo<$OfflineSyncEventsTable, OfflineSyncEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineSyncEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _epcMeta = const VerificationMeta('epc');
  @override
  late final GeneratedColumn<String> epc = GeneratedColumn<String>(
    'epc',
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
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scannedAtMeta = const VerificationMeta(
    'scannedAt',
  );
  @override
  late final GeneratedColumn<String> scannedAt = GeneratedColumn<String>(
    'scanned_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    epc,
    status,
    location,
    scannedAt,
    notes,
    syncState,
    errorMessage,
    retryCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_sync_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineSyncEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('epc')) {
      context.handle(
        _epcMeta,
        epc.isAcceptableOrUnknown(data['epc']!, _epcMeta),
      );
    } else if (isInserting) {
      context.missing(_epcMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('scanned_at')) {
      context.handle(
        _scannedAtMeta,
        scannedAt.isAcceptableOrUnknown(data['scanned_at']!, _scannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scannedAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineSyncEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineSyncEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      epc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}epc'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      scannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scanned_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OfflineSyncEventsTable createAlias(String alias) {
    return $OfflineSyncEventsTable(attachedDatabase, alias);
  }
}

class OfflineSyncEvent extends DataClass
    implements Insertable<OfflineSyncEvent> {
  final int id;
  final String epc;
  final String status;
  final String? location;
  final String scannedAt;
  final String? notes;
  final String syncState;
  final String? errorMessage;
  final int retryCount;
  final DateTime createdAt;
  const OfflineSyncEvent({
    required this.id,
    required this.epc,
    required this.status,
    this.location,
    required this.scannedAt,
    this.notes,
    required this.syncState,
    this.errorMessage,
    required this.retryCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['epc'] = Variable<String>(epc);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    map['scanned_at'] = Variable<String>(scannedAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OfflineSyncEventsCompanion toCompanion(bool nullToAbsent) {
    return OfflineSyncEventsCompanion(
      id: Value(id),
      epc: Value(epc),
      status: Value(status),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      scannedAt: Value(scannedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      syncState: Value(syncState),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
    );
  }

  factory OfflineSyncEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineSyncEvent(
      id: serializer.fromJson<int>(json['id']),
      epc: serializer.fromJson<String>(json['epc']),
      status: serializer.fromJson<String>(json['status']),
      location: serializer.fromJson<String?>(json['location']),
      scannedAt: serializer.fromJson<String>(json['scannedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      syncState: serializer.fromJson<String>(json['syncState']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'epc': serializer.toJson<String>(epc),
      'status': serializer.toJson<String>(status),
      'location': serializer.toJson<String?>(location),
      'scannedAt': serializer.toJson<String>(scannedAt),
      'notes': serializer.toJson<String?>(notes),
      'syncState': serializer.toJson<String>(syncState),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OfflineSyncEvent copyWith({
    int? id,
    String? epc,
    String? status,
    Value<String?> location = const Value.absent(),
    String? scannedAt,
    Value<String?> notes = const Value.absent(),
    String? syncState,
    Value<String?> errorMessage = const Value.absent(),
    int? retryCount,
    DateTime? createdAt,
  }) => OfflineSyncEvent(
    id: id ?? this.id,
    epc: epc ?? this.epc,
    status: status ?? this.status,
    location: location.present ? location.value : this.location,
    scannedAt: scannedAt ?? this.scannedAt,
    notes: notes.present ? notes.value : this.notes,
    syncState: syncState ?? this.syncState,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    retryCount: retryCount ?? this.retryCount,
    createdAt: createdAt ?? this.createdAt,
  );
  OfflineSyncEvent copyWithCompanion(OfflineSyncEventsCompanion data) {
    return OfflineSyncEvent(
      id: data.id.present ? data.id.value : this.id,
      epc: data.epc.present ? data.epc.value : this.epc,
      status: data.status.present ? data.status.value : this.status,
      location: data.location.present ? data.location.value : this.location,
      scannedAt: data.scannedAt.present ? data.scannedAt.value : this.scannedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineSyncEvent(')
          ..write('id: $id, ')
          ..write('epc: $epc, ')
          ..write('status: $status, ')
          ..write('location: $location, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('notes: $notes, ')
          ..write('syncState: $syncState, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    epc,
    status,
    location,
    scannedAt,
    notes,
    syncState,
    errorMessage,
    retryCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineSyncEvent &&
          other.id == this.id &&
          other.epc == this.epc &&
          other.status == this.status &&
          other.location == this.location &&
          other.scannedAt == this.scannedAt &&
          other.notes == this.notes &&
          other.syncState == this.syncState &&
          other.errorMessage == this.errorMessage &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt);
}

class OfflineSyncEventsCompanion extends UpdateCompanion<OfflineSyncEvent> {
  final Value<int> id;
  final Value<String> epc;
  final Value<String> status;
  final Value<String?> location;
  final Value<String> scannedAt;
  final Value<String?> notes;
  final Value<String> syncState;
  final Value<String?> errorMessage;
  final Value<int> retryCount;
  final Value<DateTime> createdAt;
  const OfflineSyncEventsCompanion({
    this.id = const Value.absent(),
    this.epc = const Value.absent(),
    this.status = const Value.absent(),
    this.location = const Value.absent(),
    this.scannedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.syncState = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OfflineSyncEventsCompanion.insert({
    this.id = const Value.absent(),
    required String epc,
    required String status,
    this.location = const Value.absent(),
    required String scannedAt,
    this.notes = const Value.absent(),
    this.syncState = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : epc = Value(epc),
       status = Value(status),
       scannedAt = Value(scannedAt);
  static Insertable<OfflineSyncEvent> custom({
    Expression<int>? id,
    Expression<String>? epc,
    Expression<String>? status,
    Expression<String>? location,
    Expression<String>? scannedAt,
    Expression<String>? notes,
    Expression<String>? syncState,
    Expression<String>? errorMessage,
    Expression<int>? retryCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (epc != null) 'epc': epc,
      if (status != null) 'status': status,
      if (location != null) 'location': location,
      if (scannedAt != null) 'scanned_at': scannedAt,
      if (notes != null) 'notes': notes,
      if (syncState != null) 'sync_state': syncState,
      if (errorMessage != null) 'error_message': errorMessage,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OfflineSyncEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? epc,
    Value<String>? status,
    Value<String?>? location,
    Value<String>? scannedAt,
    Value<String?>? notes,
    Value<String>? syncState,
    Value<String?>? errorMessage,
    Value<int>? retryCount,
    Value<DateTime>? createdAt,
  }) {
    return OfflineSyncEventsCompanion(
      id: id ?? this.id,
      epc: epc ?? this.epc,
      status: status ?? this.status,
      location: location ?? this.location,
      scannedAt: scannedAt ?? this.scannedAt,
      notes: notes ?? this.notes,
      syncState: syncState ?? this.syncState,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (epc.present) {
      map['epc'] = Variable<String>(epc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<String>(scannedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineSyncEventsCompanion(')
          ..write('id: $id, ')
          ..write('epc: $epc, ')
          ..write('status: $status, ')
          ..write('location: $location, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('notes: $notes, ')
          ..write('syncState: $syncState, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OfflineSyncEventsTable offlineSyncEvents =
      $OfflineSyncEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [offlineSyncEvents];
}

typedef $$OfflineSyncEventsTableCreateCompanionBuilder =
    OfflineSyncEventsCompanion Function({
      Value<int> id,
      required String epc,
      required String status,
      Value<String?> location,
      required String scannedAt,
      Value<String?> notes,
      Value<String> syncState,
      Value<String?> errorMessage,
      Value<int> retryCount,
      Value<DateTime> createdAt,
    });
typedef $$OfflineSyncEventsTableUpdateCompanionBuilder =
    OfflineSyncEventsCompanion Function({
      Value<int> id,
      Value<String> epc,
      Value<String> status,
      Value<String?> location,
      Value<String> scannedAt,
      Value<String?> notes,
      Value<String> syncState,
      Value<String?> errorMessage,
      Value<int> retryCount,
      Value<DateTime> createdAt,
    });

class $$OfflineSyncEventsTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineSyncEventsTable> {
  $$OfflineSyncEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get epc => $composableBuilder(
    column: $table.epc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineSyncEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineSyncEventsTable> {
  $$OfflineSyncEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epc => $composableBuilder(
    column: $table.epc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineSyncEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineSyncEventsTable> {
  $$OfflineSyncEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get epc =>
      $composableBuilder(column: $table.epc, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OfflineSyncEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineSyncEventsTable,
          OfflineSyncEvent,
          $$OfflineSyncEventsTableFilterComposer,
          $$OfflineSyncEventsTableOrderingComposer,
          $$OfflineSyncEventsTableAnnotationComposer,
          $$OfflineSyncEventsTableCreateCompanionBuilder,
          $$OfflineSyncEventsTableUpdateCompanionBuilder,
          (
            OfflineSyncEvent,
            BaseReferences<
              _$AppDatabase,
              $OfflineSyncEventsTable,
              OfflineSyncEvent
            >,
          ),
          OfflineSyncEvent,
          PrefetchHooks Function()
        > {
  $$OfflineSyncEventsTableTableManager(
    _$AppDatabase db,
    $OfflineSyncEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineSyncEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineSyncEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineSyncEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> epc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String> scannedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OfflineSyncEventsCompanion(
                id: id,
                epc: epc,
                status: status,
                location: location,
                scannedAt: scannedAt,
                notes: notes,
                syncState: syncState,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String epc,
                required String status,
                Value<String?> location = const Value.absent(),
                required String scannedAt,
                Value<String?> notes = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OfflineSyncEventsCompanion.insert(
                id: id,
                epc: epc,
                status: status,
                location: location,
                scannedAt: scannedAt,
                notes: notes,
                syncState: syncState,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineSyncEventsTable, OfflineSyncEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflineSyncEventsTable,
                    OfflineSyncEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineSyncEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineSyncEventsTable,
      OfflineSyncEvent,
      $$OfflineSyncEventsTableFilterComposer,
      $$OfflineSyncEventsTableOrderingComposer,
      $$OfflineSyncEventsTableAnnotationComposer,
      $$OfflineSyncEventsTableCreateCompanionBuilder,
      $$OfflineSyncEventsTableUpdateCompanionBuilder,
      (
        OfflineSyncEvent,
        BaseReferences<
          _$AppDatabase,
          $OfflineSyncEventsTable,
          OfflineSyncEvent
        >,
      ),
      OfflineSyncEvent,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OfflineSyncEventsTableTableManager get offlineSyncEvents =>
      $$OfflineSyncEventsTableTableManager(_db, _db.offlineSyncEvents);
}
