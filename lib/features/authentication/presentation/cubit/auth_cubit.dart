import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/features/authentication/domain/entities/user_entity.dart';
import 'package:daya_light/features/authentication/domain/repositories/auth_repository.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._authRepository) : super(const AuthInitial());

  final AuthRepository _authRepository;

  UserEntity? get currentUser {
    final s = state;
    return s is AuthAuthenticated ? s.user : null;
  }

  Future<void> checkSession() async {
    emit(const AuthLoading());
    try {
      final token = await _authRepository.getStoredToken();
      if (token == null || token.isEmpty) {
        emit(const AuthUnauthenticated());
        return;
      }
      final user = await _authRepository.fetchCurrentUser();
      emit(AuthAuthenticated(user));
    } on UnauthorizedException catch (e) {
      await _authRepository.logout();
      emit(AuthUnauthenticated(message: e.message));
    } on AppException catch (e) {
      await _authRepository.logout();
      emit(AuthUnauthenticated(message: e.message));
    } catch (_) {
      await _authRepository.logout();
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final user = await _authRepository.login(
        username: username,
        password: password,
      );
      emit(AuthAuthenticated(user));
    } on AppException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure('Unable to sign in. Please try again.'));
    }
  }

  Future<void> handleSessionExpired() async {
    if (state is AuthUnauthenticated) return;
    await _authRepository.logout();
    emit(
      const AuthUnauthenticated(
        message: 'Your session expired. Please sign in again.',
      ),
    );
  }

  Future<void> logout() async {
    await _authRepository.logout();
    emit(const AuthUnauthenticated());
  }
}
