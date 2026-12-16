import 'package:daya_light/core/config/app_config.dart';
import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServerConfigService {
  ServerConfigService(this._prefs);

  final SharedPreferences _prefs;

  String getBaseUrl() {
    final stored = _prefs.getString(AppConstants.baseUrlPrefsKey);
    if (stored == null || stored.trim().isEmpty) {
      return AppConfig.normalizeBaseUrl(ApiConstants.defaultBaseUrl);
    }
    return AppConfig.normalizeBaseUrl(stored);
  }

  Future<void> setBaseUrl(String url) async {
    final normalized = AppConfig.normalizeBaseUrl(url);
    await _prefs.setString(AppConstants.baseUrlPrefsKey, normalized);
  }

  String? getLastAlertPoll() {
    return _prefs.getString(AppConstants.lastAlertPollPrefsKey);
  }

  Future<void> setLastAlertPoll(String isoLocal) async {
    await _prefs.setString(AppConstants.lastAlertPollPrefsKey, isoLocal);
  }

  static String? validateUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return 'Server address is required';
    }
    final normalized = AppConfig.normalizeBaseUrl(raw);
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Enter a valid http:// or https:// address';
    }
    return null;
  }
}
