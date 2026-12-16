import 'package:daya_light/features/authentication/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({
    required String username,
    required String password,
  });

  Future<UserEntity> fetchCurrentUser();

  Future<String?> getStoredToken();

  Future<void> logout();

  Future<bool> checkHealth({String? overrideBaseUrl});
}
