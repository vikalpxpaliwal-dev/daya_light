import 'package:daya_light/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._remoteDataSource);

  final InventoryRemoteDataSource _remoteDataSource;

  @override
  Future<List<LocationEntity>> getLocations() async {
    final models = await _remoteDataSource.getLocations();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<InventoryItemEntity?> getByEpc(String epc) async {
    final model = await _remoteDataSource.getByEpc(epc);
    return model?.toEntity();
  }

  @override
  Future<List<InventoryItemEntity>> searchInventory({
    String? query,
    String? status,
    String? location,
    String? rackId,
    String? modelNo,
    String? category,
  }) async {
    final models = await _remoteDataSource.searchInventory(
      query: query,
      status: status,
      location: location,
      rackId: rackId,
      modelNo: modelNo,
      category: category,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ScanLogResultEntity> logSingleScan({
    required String epc,
    String? location,
    String? scannedAt,
  }) async {
    final model = await _remoteDataSource.logSingleScan(
      rawEpc: epc,
      location: location,
      scannedAt: scannedAt,
    );
    return model.toEntity();
  }

  @override
  Future<ScanVerifyResultEntity> verifyLocation({
    required String location,
    required List<String> scannedEpcs,
    String? scannedAt,
    int? durationSeconds,
  }) async {
    final model = await _remoteDataSource.verifyLocation(
      location: location,
      scannedEpcs: scannedEpcs,
      scannedAt: scannedAt,
      durationSeconds: durationSeconds,
    );
    return model.toEntity();
  }

  @override
  Future<SyncBatchResultEntity> syncEvents(
    List<SyncEventPayload> events,
  ) async {
    final model = await _remoteDataSource.syncEvents(events);
    return model.toEntity();
  }
}
