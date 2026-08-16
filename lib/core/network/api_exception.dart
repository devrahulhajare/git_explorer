import 'package:dio/dio.dart';

enum ApiErrorType { timeout, network, notFound, unexpected }

class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  final ApiErrorType type;
  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          type: ApiErrorType.timeout,
          message: 'Connection timed out. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiErrorType.network,
          message: 'No internet connection.',
        );
      case DioExceptionType.badResponse:
        return ApiException(
          type: statusCode == 404
              ? ApiErrorType.notFound
              : ApiErrorType.unexpected,
          message: _messageForStatusCode(statusCode),
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          type: ApiErrorType.unexpected,
          message: 'Request was cancelled.',
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(
          type: ApiErrorType.unexpected,
          message: error.message ?? 'An unexpected error occurred.',
          statusCode: statusCode,
        );
    }
  }

  static String _messageForStatusCode(int? statusCode) {
    return switch (statusCode) {
      400 => 'Bad request.',
      401 => 'Unauthorized request.',
      403 => 'Access denied. GitHub rate limit may have been reached.',
      404 => 'Resource not found.',
      422 => 'Unable to process the request.',
      500 => 'GitHub is currently unavailable.',
      502 || 503 || 504 => 'GitHub is currently unavailable.',
      _ => 'Request failed. Please try again.',
    };
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
