import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/network/api_error_parser.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:equatable/equatable.dart';

class ScanReportSummaryEntity extends Equatable {
  const ScanReportSummaryEntity({
    required this.id,
    required this.type,
    this.location,
    this.performedBy,
    this.scannedAt,
    this.durationSeconds,
    this.expectedCount,
    this.foundCount,
    this.missingCount,
    this.unexpectedCount,
    this.unavailableCount,
    this.totalDetected,
    this.createdAt,
  });

  final int id;
  final String type; // SINGLE | BULK
  final String? location;
  final String? performedBy;
  final DateTime? scannedAt;
  final int? durationSeconds;
  final int? expectedCount;
  final int? foundCount;
  final int? missingCount;
  final int? unexpectedCount;
  final int? unavailableCount;
  final int? totalDetected;
  final DateTime? createdAt;

  factory ScanReportSummaryEntity.fromJson(Map<String, dynamic> json) {
    return ScanReportSummaryEntity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: (json['type'] as String?) ?? 'SINGLE',
      location: json['location'] as String?,
      performedBy: json['performedBy'] as String?,
      scannedAt: LocalDateTimeUtils.tryParse(json['scannedAt'] as String?),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      expectedCount: (json['expectedCount'] as num?)?.toInt(),
      foundCount: (json['foundCount'] as num?)?.toInt(),
      missingCount: (json['missingCount'] as num?)?.toInt(),
      unexpectedCount: (json['unexpectedCount'] as num?)?.toInt(),
      unavailableCount: (json['unavailableCount'] as num?)?.toInt(),
      totalDetected: (json['totalDetected'] as num?)?.toInt(),
      createdAt: LocalDateTimeUtils.tryParse(json['createdAt'] as String?),
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        location,
        performedBy,
        scannedAt,
        durationSeconds,
        expectedCount,
        foundCount,
        missingCount,
        unexpectedCount,
        unavailableCount,
        totalDetected,
        createdAt,
      ];
}

class ScanReportItemEntity extends Equatable {
  const ScanReportItemEntity({
    required this.id,
    required this.epc,
    required this.category,
    this.productName,
    this.itemLocation,
    this.previousStatus,
  });

  final int id;
  final String epc;
  final String category;
  final String? productName;
  final String? itemLocation;
  final String? previousStatus;

  bool get isUnknown => category.toUpperCase() == 'UNKNOWN';

  factory ScanReportItemEntity.fromJson(Map<String, dynamic> json) {
    return ScanReportItemEntity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      epc: (json['epc'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'FOUND',
      productName: json['productName'] as String?,
      itemLocation: json['itemLocation'] as String?,
      previousStatus: json['previousStatus'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        epc,
        category,
        productName,
        itemLocation,
        previousStatus,
      ];
}

class ScanReportDetailEntity extends Equatable {
  const ScanReportDetailEntity({
    required this.report,
    required this.items,
  });

  final ScanReportSummaryEntity report;
  final List<ScanReportItemEntity> items;

  factory ScanReportDetailEntity.fromJson(Map<String, dynamic> json) {
    final rawReport = json['report'];
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(ScanReportItemEntity.fromJson)
            .where((item) => !item.isUnknown) // ignore UNKNOWN tags completely
            .toList()
        : const <ScanReportItemEntity>[];

    return ScanReportDetailEntity(
      report: rawReport is Map<String, dynamic>
          ? ScanReportSummaryEntity.fromJson(rawReport)
          : const ScanReportSummaryEntity(id: 0, type: 'SINGLE'),
      items: items,
    );
  }

  @override
  List<Object?> get props => [report, items];
}

class ReportsRepository {
  ReportsRepository(this._dioClient);

  final DioClient _dioClient;

  Future<List<ScanReportSummaryEntity>> getSingleReports({
    String? location,
    String? performedBy,
    DateTime? from,
    DateTime? to,
    int limit = 50,
  }) {
    return _fetchReports(
      ApiConstants.reportsSingle,
      location: location,
      performedBy: performedBy,
      from: from,
      to: to,
      limit: limit,
    );
  }

  Future<List<ScanReportSummaryEntity>> getBulkReports({
    String? location,
    String? performedBy,
    DateTime? from,
    DateTime? to,
    int limit = 50,
  }) {
    return _fetchReports(
      ApiConstants.reportsBulk,
      location: location,
      performedBy: performedBy,
      from: from,
      to: to,
      limit: limit,
    );
  }

  Future<List<ScanReportSummaryEntity>> _fetchReports(
    String path, {
    String? location,
    String? performedBy,
    DateTime? from,
    DateTime? to,
    int limit = 50,
  }) async {
    try {
      final params = <String, dynamic>{'limit': limit};
      if (location != null && location.trim().isNotEmpty) {
        params['location'] = location.trim();
      }
      if (performedBy != null && performedBy.trim().isNotEmpty) {
        params['performedBy'] = performedBy.trim();
      }
      if (from != null) {
        params['from'] = LocalDateTimeUtils.toApiString(from);
      }
      if (to != null) {
        params['to'] = LocalDateTimeUtils.toApiString(to);
      }
      final response = await _dioClient.dio.get<List<dynamic>>(
        path,
        queryParameters: params,
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(ScanReportSummaryEntity.fromJson)
          .toList();
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<ScanReportDetailEntity> getReportDetail({
    required String type,
    required int id,
  }) async {
    try {
      final path = type.toUpperCase() == 'BULK'
          ? ApiConstants.reportBulkDetail(id)
          : ApiConstants.reportSingleDetail(id);
      final response = await _dioClient.dio.get<Map<String, dynamic>>(path);
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty report detail response');
      }
      return ScanReportDetailEntity.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }
}
