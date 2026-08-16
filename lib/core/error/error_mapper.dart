import '../network/api_exception.dart';
import 'app_exception.dart';

AppException mapApiException(ApiException error) {
  return switch (error.type) {
    ApiErrorType.notFound => const AppException(
      type: AppErrorType.userNotFound,
      message: 'User not found.',
    ),
    ApiErrorType.network => AppException(
      type: AppErrorType.network,
      message: error.message,
    ),
    ApiErrorType.timeout => AppException(
      type: AppErrorType.timeout,
      message: error.message,
    ),
    ApiErrorType.unexpected => AppException(
      type: AppErrorType.unexpected,
      message: error.message,
    ),
  };
}
