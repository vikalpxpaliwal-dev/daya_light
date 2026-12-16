import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/constants/app_constants.dart';

class AppConfig {
  const AppConfig({
    required this.baseUrl,
    required this.useMockRfid,
    this.isDebug = false,
  });

  final String baseUrl;
  final bool useMockRfid;
  final bool isDebug;

  factory AppConfig.fromEnvironment({String? overrideBaseUrl}) {
    bool isDebugMode = false;
    assert(() {
      isDebugMode = true;
      return true;
    }());
    return AppConfig(
      baseUrl: normalizeBaseUrl(overrideBaseUrl ?? ApiConstants.defaultBaseUrl),
      useMockRfid: AppConstants.useMockRfid,
      isDebug: isDebugMode,
    );
  }

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
