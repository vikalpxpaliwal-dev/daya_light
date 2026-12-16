import 'package:equatable/equatable.dart';

class InventoryItemEntity extends Equatable {
  const InventoryItemEntity({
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
  final String status; // IN | OUT | MISSING
  final DateTime? lastScannedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get displayName =>
      (productName != null && productName!.trim().isNotEmpty)
          ? productName!
          : 'Unnamed Product';

  @override
  List<Object?> get props => [
        id,
        epc,
        productName,
        modelNo,
        price,
        category,
        location,
        rackId,
        status,
        lastScannedAt,
        createdAt,
        updatedAt,
      ];
}

class LocationEntity extends Equatable {
  const LocationEntity({
    required this.id,
    required this.name,
    this.address,
  });

  final int id;
  final String name;
  final String? address;

  @override
  List<Object?> get props => [id, name, address];
}

class ScanLogResultEntity extends Equatable {
  const ScanLogResultEntity({
    required this.epc,
    required this.category,
    this.reportId,
    this.item,
  });

  final int? reportId;
  final String epc;
  final String category; // FOUND | MISSING | UNEXPECTED | UNKNOWN | UNAVAILABLE
  final InventoryItemEntity? item;

  bool get isUnknown => category.toUpperCase() == 'UNKNOWN' || item == null;

  @override
  List<Object?> get props => [reportId, epc, category, item];
}

class ScanVerifyResultEntity extends Equatable {
  const ScanVerifyResultEntity({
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
  final List<InventoryItemEntity> foundItems;
  final List<InventoryItemEntity> missingItems;
  final List<InventoryItemEntity> unexpectedItems;
  final List<InventoryItemEntity> unavailableItems;

  @override
  List<Object?> get props => [
        reportId,
        totalExpected,
        totalScanned,
        totalFound,
        totalMissing,
        totalUnexpected,
        totalUnavailable,
        foundItems,
        missingItems,
        unexpectedItems,
        unavailableItems,
      ];
}

class SyncEventPayload extends Equatable {
  const SyncEventPayload({
    required this.epc,
    required this.status,
    required this.scannedAt,
    this.location,
    this.notes,
  });

  final String epc;
  final String status; // IN | OUT | MISSING
  final String? location;
  final String scannedAt; // ISO-8601 local time, no timezone
  final String? notes;

  @override
  List<Object?> get props => [epc, status, location, scannedAt, notes];
}

class SyncEventResultEntity extends Equatable {
  const SyncEventResultEntity({
    required this.epc,
    required this.success,
    this.message,
    this.item,
  });

  final String epc;
  final bool success;
  final String? message;
  final InventoryItemEntity? item;

  @override
  List<Object?> get props => [epc, success, message, item];
}

class SyncBatchResultEntity extends Equatable {
  const SyncBatchResultEntity({
    required this.totalEvents,
    required this.succeeded,
    required this.failed,
    required this.results,
  });

  final int totalEvents;
  final int succeeded;
  final int failed;
  final List<SyncEventResultEntity> results;

  @override
  List<Object?> get props => [totalEvents, succeeded, failed, results];
}
