import 'package:daya_light/core/storage/secure_token_storage.dart';
import 'package:daya_light/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:daya_light/features/authentication/domain/entities/user_entity.dart';
import 'package:daya_light/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._tokenStorage,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final SecureTokenStorage _tokenStorage;

  @override
  Future<UserEntity> login({
    required String username,
    required String password,
  }) async {
    final loginResponse = await _remoteDataSource.login(
      username: username,
      password: password,
    );
    await _tokenStorage.saveToken(loginResponse.token);
    await _tokenStorage.saveUsername(loginResponse.username);
    try {
      final profile = await _remoteDataSource.fetchMe();
      return profile.toEntity();
    } catch (_) {
      await _tokenStorage.clear();
      rethrow;
    }
  }

  @override
  Future<UserEntity> fetchCurrentUser() async {
    final profile = await _remoteDataSource.fetchMe();
    return profile.toEntity();
  }

  @override
  Future<String?> getStoredToken() => _tokenStorage.readToken();

  @override
  Future<void> logout() => _tokenStorage.clear();

  @override
  Future<bool> checkHealth({String? overrideBaseUrl}) {
    return _remoteDataSource.checkHealth(overrideBaseUrl: overrideBaseUrl);
  }
}
