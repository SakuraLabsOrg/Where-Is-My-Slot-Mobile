import 'dart:async';
import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;

  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 2),
  });

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final requestOptions = err.requestOptions;

    // Retry only for transient failures, timeouts or socket exceptions
    final isTransientError = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError;

    // Check if retry options are valid
    final currentRetry = requestOptions.extra['retry_count'] as int? ?? 0;

    if (isTransientError && currentRetry < maxRetries) {
      final newRetryCount = currentRetry + 1;
      requestOptions.extra['retry_count'] = newRetryCount;

      await Future.delayed(retryDelay);

      try {
        final response = await dio.fetch(requestOptions);
        return handler.resolve(response);
      } on DioException catch (e) {
        return super.onError(e, handler);
      }
    }

    super.onError(err, handler);
  }
}
