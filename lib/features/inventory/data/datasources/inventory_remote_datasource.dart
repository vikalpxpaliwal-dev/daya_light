import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/network/api_error_parser.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/features/inventory/data/models/inventory_models.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';

class InventoryRemoteDataSource {
  InventoryRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<List<LocationModel>> getLocations() async {
    try {
      final response = await _dioClient.dio.get<List<dynamic>>(
        ApiConstants.locations,
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(LocationModel.fromJson)
          .toList();
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<InventoryItemModel?> getByEpc(String rawEpc) async {
    final epc = EpcUtils.normalize(rawEpc);
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.inventoryByEpc(epc),
      );
      final data = response.data;
      if (data == null) return null;
      return InventoryItemModel.fromJson(data);
    } catch (e) {
      final parsed = ApiErrorParser.parse(e);
      if (parsed is NotFoundException) {
        return null;
      }
      throw parsed;
    }
  }

  Future<List<InventoryItemModel>> searchInventory({
    String? query,
    String? status,
    String? location,
    String? rackId,
    String? modelNo,
    String? category,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (query != null && query.trim().isNotEmpty) {
        params['q'] = query.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        params['status'] = status.trim();
      }
      if (location != null && location.trim().isNotEmpty) {
        params['location'] = location.trim();
      }
      if (rackId != null && rackId.trim().isNotEmpty) {
        params['rackId'] = rackId.trim();
      }
      if (modelNo != null && modelNo.trim().isNotEmpty) {
        params['modelNo'] = modelNo.trim();
      }
      if (category != null && category.trim().isNotEmpty) {
        params['category'] = category.trim();
      }

      final response = await _dioClient.dio.get<List<dynamic>>(
        ApiConstants.inventory,
        queryParameters: params,
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(InventoryItemModel.fromJson)
          .toList();
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  /// IMPORTANT: Never retry automatically — each call creates a new report.
  Future<ScanLogResponseModel> logSingleScan({
    required String rawEpc,
    String? location,
    String? scannedAt,
  }) async {
    final epc = EpcUtils.normalize(rawEpc);
    try {
      final body = <String, dynamic>{'epc': epc};
      if (location != null && location.trim().isNotEmpty) {
        body['location'] = location.trim();
      }
      if (scannedAt != null && scannedAt.trim().isNotEmpty) {
        body['scannedAt'] = scannedAt.trim();
      }
      final response = await _dioClient.dio.post<Map<String, dynamic>>(
        ApiConstants.scanLog,
        data: body,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty scan-log response');
      }
      return ScanLogResponseModel.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  /// IMPORTANT: Never retry automatically — each call creates a new bulk report.
  Future<ScanVerifyResponseModel> verifyLocation({
    required String location,
    required List<String> scannedEpcs,
    String? scannedAt,
    int? durationSeconds,
  }) async {
    try {
      final uniqueEpcs = EpcUtils.deduplicate(scannedEpcs);
      final body = <String, dynamic>{
        'location': location,
        'scannedEpcs': uniqueEpcs,
      };
      if (scannedAt != null && scannedAt.trim().isNotEmpty) {
        body['scannedAt'] = scannedAt.trim();
      }
      if (durationSeconds != null && durationSeconds >= 0) {
        body['durationSeconds'] = durationSeconds;
      }
      final response = await _dioClient.dio.post<Map<String, dynamic>>(
        ApiConstants.scanVerify,
        data: body,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty scan-verify response');
      }
      return ScanVerifyResponseModel.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<SyncBatchResponseModel> syncEvents(
    List<SyncEventPayload> events,
  ) async {
    try {
      final body = {
        'events': events
            .map(
              (e) => {
                'epc': EpcUtils.normalize(e.epc),
                'status': e.status.toUpperCase(),
                if (e.location != null && e.location!.trim().isNotEmpty)
                  'location': e.location!.trim(),
                'scannedAt': e.scannedAt,
                if (e.notes != null && e.notes!.trim().isNotEmpty)
                  'notes': e.notes!.trim(),
              },
            )
            .toList(),
      };
      final response = await _dioClient.dio.post<Map<String, dynamic>>(
        ApiConstants.sync,
        data: body,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty sync response');
      }
      return SyncBatchResponseModel.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }
}
