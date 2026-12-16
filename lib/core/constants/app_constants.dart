class AppConstants {
  AppConstants._();

  static const String appName = 'Daya Light';
  static const String appSubtitle = 'Warehouse RFID Operations';

  static const bool useMockRfid = bool.fromEnvironment(
    'USE_MOCK_RFID',
    defaultValue: false,
  );

  // RFID Channels
  static const String rfidMethodChannel =
      'com.virtualsphere.inventory/rfid_methods';
  static const String rfidEventsChannel =
      'com.virtualsphere.inventory/rfid_events';
  static const String rfidStateChannel =
      'com.virtualsphere.inventory/rfid_state';
  static const String rfidTriggerChannel =
      'com.virtualsphere.inventory/rfid_trigger';

  // Alert Polling
  static const Duration alertPollInterval = Duration(minutes: 2);

  // Storage Keys
  static const String baseUrlPrefsKey = 'server_base_url';
  static const String lastAlertPollPrefsKey = 'last_alert_poll_iso';
}
