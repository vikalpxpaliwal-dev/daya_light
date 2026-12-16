class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String singleScan = '/single-scan';
  static const String bulkVerification = '/bulk-verification';
  static const String stockManagement = '/stock-management';
  static const String inventory = '/inventory';
  static const String reports = '/reports';
  static const String alerts = '/alerts';
  static const String settings = '/settings';

  static String reportDetail(String type, int id) => '/reports/$type/$id';
}
