import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';

abstract class InventoryRepository {
  Future<List<LocationEntity>> getLocations();

  /// Returns `null` when backend returns 404 (unregistered tag).
  Future<InventoryItemEntity?> getByEpc(String epc);

  Future<List<InventoryItemEntity>> searchInventory({
    String? query,
    String? status,
    String? location,
    String? rackId,
    String? modelNo,
    String? category,
  });

  Future<ScanLogResultEntity> logSingleScan({
    required String epc,
    String? location,
    String? scannedAt,
  });

  Future<ScanVerifyResultEntity> verifyLocation({
    required String location,
    required List<String> scannedEpcs,
    String? scannedAt,
    int? durationSeconds,
  });

  Future<SyncBatchResultEntity> syncEvents(List<SyncEventPayload> events);
}
