import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/network/api_error_parser.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/features/dashboard/data/dashboard_repository.dart';

class AlertsRepository {
  AlertsRepository(this._dioClient);

  final DioClient _dioClient;

  Future<List<ActivityLogEntity>> getMissingAlerts({
    String? sinceIsoLocal,
    int limit = 50,
  }) async {
    try {
      final params = <String, dynamic>{
        'action': 'MISSING_DETECTED',
        'limit': limit,
      };
      if (sinceIsoLocal != null && sinceIsoLocal.trim().isNotEmpty) {
        params['since'] = sinceIsoLocal.trim();
      }
      final response = await _dioClient.dio.get<List<dynamic>>(
        ApiConstants.activityLogs,
        queryParameters: params,
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(ActivityLogEntity.fromJson)
          .toList();
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }
}
