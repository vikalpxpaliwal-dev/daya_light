class ApiConstants {
  ApiConstants._();

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://169.58.105.116:8095',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 15);

  // Health & Auth
  static const String health = '/api/health';
  static const String login = '/api/auth/login';
  static const String me = '/api/auth/me';

  // Locations
  static const String locations = '/api/locations';

  // Inventory
  static const String inventory = '/api/inventory';
  static String inventoryByEpc(String epc) => '/api/inventory/$epc';
  static const String scanLog = '/api/inventory/scan-log';
  static const String scanVerify = '/api/inventory/scan-verify';
  static const String sync = '/api/inventory/sync';

  // Reports
  static const String reportsSingle = '/api/reports/single';
  static String reportSingleDetail(int id) => '/api/reports/single/$id';
  static const String reportsBulk = '/api/reports/bulk';
  static String reportBulkDetail(int id) => '/api/reports/bulk/$id';

  // Alerts & Activity Logs
  static const String activityLogs = '/api/activity-logs';

  // Dashboard (optional)
  static const String dashboardSummary = '/api/dashboard/summary';
}
