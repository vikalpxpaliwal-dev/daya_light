import 'package:equatable/equatable.dart';

class Failure extends Equatable {
  const Failure({
    required this.message,
    this.code,
    this.isNetworkError = false,
    this.isUnauthorized = false,
    this.isForbidden = false,
  });

  final String message;
  final int? code;
  final bool isNetworkError;
  final bool isUnauthorized;
  final bool isForbidden;

  @override
  List<Object?> get props => [
        message,
        code,
        isNetworkError,
        isUnauthorized,
        isForbidden,
      ];
}
