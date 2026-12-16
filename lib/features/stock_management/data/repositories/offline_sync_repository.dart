import 'package:daya_light/core/database/app_database.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:drift/drift.dart';

class OfflineSyncSummary {
  const OfflineSyncSummary({
    required this.totalAttempted,
    required this.succeeded,
    required this.failed,
    this.errorMessage,
  });

  final int totalAttempted;
  final int succeeded;
  final int failed;
  final String? errorMessage;

  bool get isCompleteSuccess => failed == 0 && errorMessage == null;
  bool get isPartialSuccess => succeeded > 0 && failed > 0;
}

class OfflineSyncRepository {
  OfflineSyncRepository({
    required this._database,
    required this._inventoryRepository,
  });

  final AppDatabase _database;
  final InventoryRepository _inventoryRepository;

  Stream<int> watchPendingCount() => _database.watchPendingCount();

  Future<int> getPendingCount() => _database.getPendingCount();

  Future<List<OfflineSyncEvent>> getPendingEvents() =>
      _database.getPendingEvents();

  Future<int> enqueueEvent({
    required String epc,
    required String status,
    String? location,
    String? scannedAt,
    String? notes,
  }) {
    final normalizedEpc = EpcUtils.normalize(epc);
    final timestamp = scannedAt ?? LocalDateTimeUtils.nowApiString();
    return _database.insertSyncEvent(
      OfflineSyncEventsCompanion.insert(
        epc: normalizedEpc,
        status: status.toUpperCase(),
        location: Value(location),
        scannedAt: timestamp,
        notes: Value(notes),
        syncState: const Value('pending'),
      ),
    );
  }

  /// Sends all pending events to `POST /api/inventory/sync`, removes ONLY
  /// events where `results[i].success == true`, and keeps failed events.
  Future<OfflineSyncSummary> syncPendingEvents() async {
    final pending = await _database.getPendingEvents();
    if (pending.isEmpty) {
      return const OfflineSyncSummary(
        totalAttempted: 0,
        succeeded: 0,
        failed: 0,
      );
    }

    final ids = pending.map((e) => e.id).toList();
    await _database.markSyncing(ids);

    try {
      final payloads = pending
          .map(
            (e) => SyncEventPayload(
              epc: e.epc,
              status: e.status,
              location: e.location,
              scannedAt: e.scannedAt,
              notes: e.notes,
            ),
          )
          .toList();

      final response = await _inventoryRepository.syncEvents(payloads);
      final succeededIds = <int>[];
      int failedCount = 0;

      for (var i = 0; i < pending.length; i++) {
        final localEvent = pending[i];
        final result =
            i < response.results.length ? response.results[i] : null;

        if (result != null && result.success) {
          succeededIds.add(localEvent.id);
        } else {
          failedCount++;
          await _database.markFailed(
            id: localEvent.id,
            message: result?.message ?? 'Synchronization failed.',
            nextRetryCount: localEvent.retryCount + 1,
          );
        }
      }

      if (succeededIds.isNotEmpty) {
        await _database.deleteByIds(succeededIds);
      }

      return OfflineSyncSummary(
        totalAttempted: pending.length,
        succeeded: succeededIds.length,
        failed: failedCount,
      );
    } on AppException catch (e) {
      await _database.markAllPending(ids);
      return OfflineSyncSummary(
        totalAttempted: pending.length,
        succeeded: 0,
        failed: pending.length,
        errorMessage: e.message,
      );
    } catch (_) {
      await _database.markAllPending(ids);
      return OfflineSyncSummary(
        totalAttempted: pending.length,
        succeeded: 0,
        failed: pending.length,
        errorMessage: 'Unable to sync pending changes right now.',
      );
    }
  }
}
