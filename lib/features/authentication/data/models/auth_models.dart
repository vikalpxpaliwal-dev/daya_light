import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/authentication/domain/entities/user_entity.dart';

class LoginResponseModel {
  const LoginResponseModel({
    required this.token,
    required this.username,
    required this.role,
    this.fullName,
    this.location,
  });

  final String token;
  final String username;
  final String? fullName;
  final String role;
  final String? location;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('Missing token in login response');
    }
    return LoginResponseModel(
      token: token,
      username: (json['username'] as String?) ?? '',
      fullName: json['fullName'] as String?,
      role: (json['role'] as String?) ?? 'USER',
      location: json['location'] as String?,
    );
  }
}

class UserResponseModel {
  const UserResponseModel({
    required this.id,
    required this.username,
    required this.role,
    required this.active,
    required this.permissions,
    this.fullName,
    this.location,
    this.createdAt,
  });

  final int id;
  final String username;
  final String? fullName;
  final String role;
  final String? location;
  final bool active;
  final Set<String> permissions;
  final DateTime? createdAt;

  factory UserResponseModel.fromJson(Map<String, dynamic> json) {
    final rawPermissions = json['permissions'];
    final permissions = <String>{};
    if (rawPermissions is List) {
      for (final p in rawPermissions) {
        if (p != null) permissions.add(p.toString());
      }
    }
    return UserResponseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: (json['username'] as String?) ?? '',
      fullName: json['fullName'] as String?,
      role: (json['role'] as String?) ?? 'USER',
      location: json['location'] as String?,
      active: (json['active'] as bool?) ?? true,
      permissions: permissions,
      createdAt: LocalDateTimeUtils.tryParse(json['createdAt'] as String?),
    );
  }

  UserEntity toEntity() => UserEntity(
        id: id,
        username: username,
        fullName: fullName,
        role: role,
        location: location,
        active: active,
        permissions: permissions,
        createdAt: createdAt,
      );
}
