import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LoggingInterceptor extends Interceptor {
  LoggingInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final sanitizedHeaders = Map<String, dynamic>.from(options.headers);
      if (sanitizedHeaders.containsKey('Authorization')) {
        sanitizedHeaders['Authorization'] = '[REDACTED_JWT]';
      }

      var body = options.data;
      if (body is Map) {
        body = _sanitizeBody(Map<String, dynamic>.from(body));
      }

      debugPrint('--> HTTP REQUEST: ${options.method} ${options.uri}');
      debugPrint('Headers: $sanitizedHeaders');
      if (body != null) {
        debugPrint('Body: $body');
      }
      debugPrint('--------------------------------------------------');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      var data = response.data;
      if (data is Map) {
        data = _sanitizeBody(Map<String, dynamic>.from(data));
      }

      debugPrint('<-- HTTP RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
      debugPrint('Data: $data');
      debugPrint('--------------------------------------------------');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('<-- HTTP ERROR: ${err.response?.statusCode} ${err.requestOptions.uri}');
      debugPrint('Message: ${err.message}');
      debugPrint('Error: ${err.error}');
      if (err.response?.data != null) {
        var errorData = err.response?.data;
        if (errorData is Map) {
          errorData = _sanitizeBody(Map<String, dynamic>.from(errorData));
        }
        debugPrint('Response Error Data: $errorData');
      }
      debugPrint('--------------------------------------------------');
    }
    super.onError(err, handler);
  }

  Map<String, dynamic> _sanitizeBody(Map<String, dynamic> body) {
    final sensitiveKeys = {
      'password',
      'newPassword',
      'oldPassword',
      'otp',
      'token',
      'accessToken',
      'refreshToken',
      'jwt',
      'phone',
      'mobileNumbers',
      'email',
      'emails',
    };

    final sanitized = <String, dynamic>{};
    body.forEach((key, value) {
      if (sensitiveKeys.contains(key)) {
        sanitized[key] = '[REDACTED]';
      } else if (value is Map<String, dynamic>) {
        sanitized[key] = _sanitizeBody(value);
      } else if (value is List) {
        sanitized[key] = value.map((item) {
          if (item is Map<String, dynamic>) {
            return _sanitizeBody(item);
          }
          return item;
        }).toList();
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }
}
