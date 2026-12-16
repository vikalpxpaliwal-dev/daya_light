import 'package:daya_light/core/errors/app_exception.dart';
import 'package:dio/dio.dart';

class ApiErrorParser {
  ApiErrorParser._();

  static AppException parse(Object error) {
    if (error is AppException) return error;

    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          return const NetworkException(
            message:
                'The server took too long to respond. Please check your connection and try again.',
            isTimeout: true,
          );
        case DioExceptionType.connectionError:
          return const NetworkException(
            message:
                'Cannot reach the server. Check Wi-Fi/mobile data and server address.',
          );
        case DioExceptionType.cancel:
          return const AppException(message: 'Request was cancelled.');
        case DioExceptionType.badResponse:
          return _parseResponse(error.response);
        case DioExceptionType.badCertificate:
          return const NetworkException(
            message: 'Secure connection to the server failed.',
          );
        case DioExceptionType.unknown:
          return const NetworkException(
            message: 'A network error occurred. Please check your connection.',
          );
      }
    }

    if (error is FormatException) {
      return const AppException(
        message: 'Received an unexpected response format from the server.',
      );
    }

    return const AppException(
      message: 'Something went wrong. Please try again.',
    );
  }

  static AppException _parseResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String? serverMessage;
    final fieldErrors = <String, String>{};

    if (data is Map<String, dynamic>) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        serverMessage = rawMessage.trim();
      }
      final rawFieldErrors = data['fieldErrors'];
      if (rawFieldErrors is Map) {
        rawFieldErrors.forEach((key, value) {
          if (value != null) {
            fieldErrors[key.toString()] = value.toString();
          }
        });
      }
    } else if (data is String && data.trim().isNotEmpty && data.length < 200) {
      serverMessage = data.trim();
    }

    switch (statusCode) {
      case 401:
        return UnauthorizedException(
          message: serverMessage ??
              'Your session has expired. Please sign in again.',
        );
      case 403:
        return ForbiddenException(
          message: serverMessage ??
              'You do not have permission to perform this action.',
        );
      case 404:
        return NotFoundException(
          message: serverMessage ?? 'The requested item was not found.',
        );
      case 409:
        return ConflictException(
          message: serverMessage ?? 'This action conflicts with existing data.',
        );
      case 400:
        final fieldDetail = fieldErrors.isNotEmpty
            ? fieldErrors.entries.map((e) => '${e.key}: ${e.value}').join(', ')
            : null;
        return AppException(
          statusCode: 400,
          message: fieldDetail ??
              serverMessage ??
              'Please check your input and try again.',
          fieldErrors: fieldErrors,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            statusCode: statusCode,
            message:
                'The server ran into a problem. Please try again in a moment.',
          );
        }
        return AppException(
          statusCode: statusCode,
          message: serverMessage ?? 'Request failed. Please try again.',
          fieldErrors: fieldErrors,
        );
    }
  }
}
