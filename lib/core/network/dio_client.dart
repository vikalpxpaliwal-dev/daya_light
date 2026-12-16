import 'package:daya_light/core/config/server_config_service.dart';
import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/network/auth_interceptor.dart';
import 'package:daya_light/core/network/safe_logger_interceptor.dart';
import 'package:daya_light/core/storage/secure_token_storage.dart';
import 'package:dio/dio.dart';

class DioClient {
  DioClient({
    required this._serverConfigService,
    required SecureTokenStorage tokenStorage,
    required OnUnauthorizedCallback onUnauthorized,
    required bool isDebug,
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: _serverConfigService.getBaseUrl(),
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        contentType: 'application/json',
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.addAll([
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
      ),
      AuthInterceptor(
        tokenStorage: tokenStorage,
        onUnauthorized: onUnauthorized,
      ),
      SafeLoggerInterceptor(enabled: isDebug),
    ]);
  }

  final ServerConfigService _serverConfigService;
  late final Dio dio;

  void updateBaseUrl(String baseUrl) {
    dio.options.baseUrl = baseUrl;
  }

  String get currentBaseUrl => dio.options.baseUrl;

  static Dio createProbeDio(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: const Duration(seconds: 10),
        headers: const {'Accept': 'application/json'},
      ),
    );
  }
}
