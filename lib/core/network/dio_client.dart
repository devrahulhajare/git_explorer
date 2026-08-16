import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import 'api_exception.dart';

/// Shared HTTP client for GitHub REST API requests.
///
/// Feature repositories should call [get] instead of using Dio from
/// widgets or BLoCs.
class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: <String, String>{
          'Accept': ApiConstants.acceptHeader,
          'User-Agent': ApiConstants.userAgent,
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (!_shouldRetry(error) || error.requestOptions.extra['retried'] == true) {
            return handler.next(error);
          }

          final options = error.requestOptions;
          options.extra['retried'] = true;

          try {
            final response = await dio.fetch<Object?>(options);
            return handler.resolve(response);
          } on DioException catch (retryError) {
            return handler.next(retryError);
          }
        },
      ),
    );

    return dio;
  }

  static bool _shouldRetry(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        true,
      _ => false,
    };
  }

  Future<Response<Object?>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
