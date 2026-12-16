import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/storage/secure_token_storage.dart';
import 'package:dio/dio.dart';

typedef OnUnauthorizedCallback = void Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._tokenStorage,
    required this._onUnauthorized,
  });

  final SecureTokenStorage _tokenStorage;
  final OnUnauthorizedCallback _onUnauthorized;

  static const Set<String> _publicPaths = {
    ApiConstants.health,
    ApiConstants.login,
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_publicPaths.contains(options.path)) {
      final token = await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final isLoginRequest = err.requestOptions.path == ApiConstants.login;
    if (err.response?.statusCode == 401 && !isLoginRequest) {
      _onUnauthorized();
    }
    handler.next(err);
  }
}
