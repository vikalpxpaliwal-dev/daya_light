import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';

class InventoryItemModel {
  const InventoryItemModel({
    required this.id,
    required this.epc,
    required this.status,
    this.productName,
    this.modelNo,
    this.price,
    this.category,
    this.location,
    this.rackId,
    this.lastScannedAt,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String epc;
  final String? productName;
  final String? modelNo;
  final double? price;
  final String? category;
  final String? location;
  final String? rackId;
  final String status;
  final DateTime? lastScannedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      epc: (json['epc'] as String?) ?? '',
      productName: json['productName'] as String?,
      modelNo: json['modelNo'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      category: json['category'] as String?,
      location: json['location'] as String?,
      rackId: json['rackId'] as String?,
      status: (json['status'] as String?) ?? 'IN',
      lastScannedAt:
          LocalDateTimeUtils.tryParse(json['lastScannedAt'] as String?),
      createdAt: LocalDateTimeUtils.tryParse(json['createdAt'] as String?),
      updatedAt: LocalDateTimeUtils.tryParse(json['updatedAt'] as String?),
    );
  }

  InventoryItemEntity toEntity() => InventoryItemEntity(
        id: id,
        epc: epc,
        productName: productName,
        modelNo: modelNo,
        price: price,
        category: category,
        location: location,
        rackId: rackId,
        status: status,
        lastScannedAt: lastScannedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

class LocationModel {
  const LocationModel({
    required this.id,
    required this.name,
    this.address,
  });

  final int id;
  final String name;
  final String? address;

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      address: json['address'] as String?,
    );
  }

  LocationEntity toEntity() => LocationEntity(
        id: id,
        name: name,
        address: address,
      );
}

class ScanLogResponseModel {
  const ScanLogResponseModel({
    required this.epc,
    required this.category,
    this.reportId,
    this.item,
  });

  final int? reportId;
  final String epc;
  final String category;
  final InventoryItemModel? item;

  factory ScanLogResponseModel.fromJson(Map<String, dynamic> json) {
    final rawItem = json['item'];
    return ScanLogResponseModel(
      reportId: (json['reportId'] as num?)?.toInt(),
      epc: (json['epc'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'UNKNOWN',
      item: rawItem is Map<String, dynamic>
          ? InventoryItemModel.fromJson(rawItem)
          : null,
    );
  }

  ScanLogResultEntity toEntity() => ScanLogResultEntity(
        reportId: reportId,
        epc: epc,
        category: category,
        item: item?.toEntity(),
      );
}

class ScanVerifyResponseModel {
  const ScanVerifyResponseModel({
    required this.reportId,
    required this.totalExpected,
    required this.totalScanned,
    required this.totalFound,
    required this.totalMissing,
    required this.totalUnexpected,
    required this.totalUnavailable,
    required this.foundItems,
    required this.missingItems,
    required this.unexpectedItems,
    required this.unavailableItems,
  });

  final int? reportId;
  final int totalExpected;
  final int totalScanned;
  final int totalFound;
  final int totalMissing;
  final int totalUnexpected;
  final int totalUnavailable;
  final List<InventoryItemModel> foundItems;
  final List<InventoryItemModel> missingItems;
  final List<InventoryItemModel> unexpectedItems;
  final List<InventoryItemModel> unavailableItems;

  static List<InventoryItemModel> _parseItems(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(InventoryItemModel.fromJson)
        .toList();
  }

  /// Note: `unknownEpcs` and `totalUnknown` are intentionally NOT mapped
  /// because the backend contract requires completely ignoring unknown tags.
  factory ScanVerifyResponseModel.fromJson(Map<String, dynamic> json) {
    final found = _parseItems(json['foundItems']);
    final missing = _parseItems(json['missingItems']);
    final unexpected = _parseItems(json['unexpectedItems']);
    final unavailable = _parseItems(json['unavailableItems']);
    return ScanVerifyResponseModel(
      reportId: (json['reportId'] as num?)?.toInt(),
      totalExpected: (json['totalExpected'] as num?)?.toInt() ?? 0,
      totalScanned: (json['totalScanned'] as num?)?.toInt() ?? 0,
      totalFound: (json['totalFound'] as num?)?.toInt() ?? found.length,
      totalMissing: (json['totalMissing'] as num?)?.toInt() ?? missing.length,
      totalUnexpected:
          (json['totalUnexpected'] as num?)?.toInt() ?? unexpected.length,
      totalUnavailable:
          (json['totalUnavailable'] as num?)?.toInt() ?? unavailable.length,
      foundItems: found,
      missingItems: missing,
      unexpectedItems: unexpected,
      unavailableItems: unavailable,
    );
  }

  ScanVerifyResultEntity toEntity() => ScanVerifyResultEntity(
        reportId: reportId,
        totalExpected: totalExpected,
        totalScanned: totalScanned,
        totalFound: totalFound,
        totalMissing: totalMissing,
        totalUnexpected: totalUnexpected,
        totalUnavailable: totalUnavailable,
        foundItems: foundItems.map((e) => e.toEntity()).toList(),
        missingItems: missingItems.map((e) => e.toEntity()).toList(),
        unexpectedItems: unexpectedItems.map((e) => e.toEntity()).toList(),
        unavailableItems: unavailableItems.map((e) => e.toEntity()).toList(),
      );
}

class SyncBatchResponseModel {
  const SyncBatchResponseModel({
    required this.totalEvents,
    required this.succeeded,
    required this.failed,
    required this.results,
  });

  final int totalEvents;
  final int succeeded;
  final int failed;
  final List<SyncEventResultEntity> results;

  factory SyncBatchResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final results = <SyncEventResultEntity>[];
    if (rawResults is List) {
      for (final entry in rawResults) {
        if (entry is Map<String, dynamic>) {
          final rawItem = entry['item'];
          results.add(
            SyncEventResultEntity(
              epc: (entry['epc'] as String?) ?? '',
              success: (entry['success'] as bool?) ?? false,
              message: entry['message'] as String?,
              item: rawItem is Map<String, dynamic>
                  ? InventoryItemModel.fromJson(rawItem).toEntity()
                  : null,
            ),
          );
        }
      }
    }
    return SyncBatchResponseModel(
      totalEvents: (json['totalEvents'] as num?)?.toInt() ?? results.length,
      succeeded: (json['succeeded'] as num?)?.toInt() ?? 0,
      failed: (json['failed'] as num?)?.toInt() ?? 0,
      results: results,
    );
  }

  SyncBatchResultEntity toEntity() => SyncBatchResultEntity(
        totalEvents: totalEvents,
        succeeded: succeeded,
        failed: failed,
        results: results,
      );
}
