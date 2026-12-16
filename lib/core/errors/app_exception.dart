class AppException implements Exception {
  const AppException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
    this.isTimeout = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;
  final bool isNetworkError;
  final bool isTimeout;

  @override
  String toString() =>
      'AppException(statusCode: $statusCode, message: $message)';
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'Your session has expired. Please sign in again.',
  }) : super(statusCode: 401);
}

class ForbiddenException extends AppException {
  const ForbiddenException({
    super.message = 'You do not have permission to perform this action.',
  }) : super(statusCode: 403);
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'Requested item was not found.',
  }) : super(statusCode: 404);
}

class ConflictException extends AppException {
  const ConflictException({
    super.message = 'This action conflicts with existing data.',
  }) : super(statusCode: 409);
}

class ServerException extends AppException {
  const ServerException({
    super.message = 'The server encountered an error. Please try again.',
    super.statusCode = 500,
  });
}

class NetworkException extends AppException {
  const NetworkException({
    super.message =
        'Cannot reach the server. Check your network connection and server address.',
    super.isTimeout = false,
  }) : super(isNetworkError: true);
}

class RfidException implements Exception {
  const RfidException({
    required this.message,
    this.code,
  });

  final String message;
  final String? code;

  @override
  String toString() => 'RfidException(code: $code, message: $message)';
}
