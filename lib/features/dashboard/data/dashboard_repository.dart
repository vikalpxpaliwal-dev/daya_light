import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/network/api_error_parser.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/inventory/data/models/inventory_models.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:equatable/equatable.dart';

class ActivityLogEntity extends Equatable {
  const ActivityLogEntity({
    required this.id,
    required this.action,
    this.epc,
    this.performedBy,
    this.location,
    this.notes,
    this.createdAt,
  });

  final int id;
  final String? epc;
  final String action;
  final String? performedBy;
  final String? location;
  final String? notes;
  final DateTime? createdAt;

  factory ActivityLogEntity.fromJson(Map<String, dynamic> json) {
    return ActivityLogEntity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      epc: json['epc'] as String?,
      action: (json['action'] as String?) ?? '',
      performedBy: json['performedBy'] as String?,
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      createdAt: LocalDateTimeUtils.tryParse(json['createdAt'] as String?),
    );
  }

  @override
  List<Object?> get props => [
        id,
        epc,
        action,
        performedBy,
        location,
        notes,
        createdAt,
      ];
}

class DashboardSummaryEntity extends Equatable {
  const DashboardSummaryEntity({
    required this.totalAssets,
    required this.inCount,
    required this.outCount,
    required this.missingCount,
    required this.alerts,
    required this.recentActivity,
  });

  final int totalAssets;
  final int inCount;
  final int outCount;
  final int missingCount;
  final List<InventoryItemEntity> alerts;
  final List<ActivityLogEntity> recentActivity;

  factory DashboardSummaryEntity.fromJson(Map<String, dynamic> json) {
    final rawAlerts = json['alerts'];
    final rawActivity = json['recentActivity'];
    return DashboardSummaryEntity(
      totalAssets: (json['totalAssets'] as num?)?.toInt() ?? 0,
      inCount: (json['inCount'] as num?)?.toInt() ?? 0,
      outCount: (json['outCount'] as num?)?.toInt() ?? 0,
      missingCount: (json['missingCount'] as num?)?.toInt() ?? 0,
      alerts: rawAlerts is List
          ? rawAlerts
              .whereType<Map<String, dynamic>>()
              .map((e) => InventoryItemModel.fromJson(e).toEntity())
              .toList()
          : const [],
      recentActivity: rawActivity is List
          ? rawActivity
              .whereType<Map<String, dynamic>>()
              .map(ActivityLogEntity.fromJson)
              .toList()
          : const [],
    );
  }

  @override
  List<Object?> get props => [
        totalAssets,
        inCount,
        outCount,
        missingCount,
        alerts,
        recentActivity,
      ];
}

class DashboardRepository {
  DashboardRepository(this._dioClient);

  final DioClient _dioClient;

  Future<DashboardSummaryEntity> getSummary() async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.dashboardSummary,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty dashboard summary response');
      }
      return DashboardSummaryEntity.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }
}
