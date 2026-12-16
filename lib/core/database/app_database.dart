import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class OfflineSyncEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get epc => text()();
  TextColumn get status => text()(); // IN, OUT, MISSING
  TextColumn get location => text().nullable()();
  TextColumn get scannedAt => text()(); // ISO-8601 local time, no timezone
  TextColumn get notes => text().nullable()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  // pending | syncing | failed
  TextColumn get errorMessage => text().nullable()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [OfflineSyncEvents])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'virtualsphere_inventory.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }

  Future<int> insertSyncEvent(OfflineSyncEventsCompanion entry) {
    return into(offlineSyncEvents).insert(entry);
  }

  Future<List<OfflineSyncEvent>> getPendingEvents() {
    return (select(offlineSyncEvents)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Stream<int> watchPendingCount() {
    final countExp = offlineSyncEvents.id.count();
    final query = selectOnly(offlineSyncEvents)..addColumns([countExp]);
    return query.map((row) => row.read(countExp) ?? 0).watchSingle();
  }

  Future<int> getPendingCount() async {
    final countExp = offlineSyncEvents.id.count();
    final query = selectOnly(offlineSyncEvents)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<void> markSyncing(List<int> ids) {
    return (update(offlineSyncEvents)..where((t) => t.id.isIn(ids))).write(
      const OfflineSyncEventsCompanion(
        syncState: Value('syncing'),
        errorMessage: Value(null),
      ),
    );
  }

  Future<void> markFailed({
    required int id,
    required String message,
    required int nextRetryCount,
  }) {
    return (update(offlineSyncEvents)..where((t) => t.id.equals(id))).write(
      OfflineSyncEventsCompanion(
        syncState: const Value('failed'),
        errorMessage: Value(message),
        retryCount: Value(nextRetryCount),
      ),
    );
  }

  Future<void> markAllPending(List<int> ids) {
    return (update(offlineSyncEvents)..where((t) => t.id.isIn(ids))).write(
      const OfflineSyncEventsCompanion(syncState: Value('pending')),
    );
  }

  Future<int> deleteByIds(List<int> ids) {
    return (delete(offlineSyncEvents)..where((t) => t.id.isIn(ids))).go();
  }

  Future<int> clearAll() {
    return delete(offlineSyncEvents).go();
  }
}
