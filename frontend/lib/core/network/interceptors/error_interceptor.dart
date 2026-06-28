import 'package:dio/dio.dart';
import '../api_exception.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    ApiException apiException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        apiException = TimeoutException(
          message: 'Connection timeout. Please check your internet connection.',
          statusCode: err.response?.statusCode,
        );
        break;

      case DioExceptionType.badResponse:
        final response = err.response;
        final statusCode = response?.statusCode;
        final data = response?.data;

        String message = 'Something went wrong';
        Map<String, dynamic> errors = {};

        if (data is Map<String, dynamic>) {
          message = data['message']?.toString() ?? message;
          if (data['errors'] is Map<String, dynamic>) {
            errors = Map<String, dynamic>.from(data['errors']);
          } else if (data['message'] is List) {
            // NestJS class-validator errors are often returned as a list of messages
            final messages = data['message'] as List;
            message = messages.join('\n');
            errors = {'validation': messages};
          }
        }

        if (statusCode == 401) {
          apiException = UnauthorizedException(
            message: message.isNotEmpty ? message : 'Unauthorized access. Please login again.',
          );
        } else if (statusCode == 400 && errors.isNotEmpty) {
          apiException = ValidationException(
            message: message,
            errors: errors,
          );
        } else {
          apiException = ApiException(
            message: message,
            statusCode: statusCode,
            details: data is Map<String, dynamic> ? data : null,
          );
        }
        break;

      case DioExceptionType.cancel:
        apiException = ApiException(message: 'Request cancelled.');
        break;

      case DioExceptionType.connectionError:
        apiException = NetworkException(
          message: 'No internet connection. Please verify your connection and try again.',
        );
        break;

      default:
        apiException = UnknownException(
          message: 'An unexpected error occurred. Please try again.',
          statusCode: err.response?.statusCode,
        );
    }

    // Pass the ApiException as the error object of DioException
    final newException = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: apiException,
      message: apiException.message,
    );

    super.onError(newException, handler);
  }
}
