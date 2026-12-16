import 'package:daya_light/core/constants/permission_constants.dart';
import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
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

  String get displayName =>
      (fullName != null && fullName!.trim().isNotEmpty) ? fullName! : username;

  bool get isAdmin => role.toUpperCase() == RoleConstants.admin;

  bool get canScanRead =>
      isAdmin || permissions.contains(PermissionConstants.scanRead);

  bool get canUpdateStatus =>
      isAdmin || permissions.contains(PermissionConstants.updateStatus);

  @override
  List<Object?> get props => [
        id,
        username,
        fullName,
        role,
        location,
        active,
        permissions,
        createdAt,
      ];
}
