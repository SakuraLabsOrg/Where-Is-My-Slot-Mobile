import 'package:dio/dio.dart';
import '../config/env_config.dart';
import '../storage/secure_storage_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'interceptors/error_interceptor.dart';

class DioClient {
  final SecureStorageService _secureStorage;

  DioClient(this._secureStorage);

  Dio build() {
    final env = EnvConfig.instance;

    final baseOptions = BaseOptions(
      baseUrl: env.baseUrl,
      connectTimeout: env.connectionTimeout,
      receiveTimeout: env.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    final dio = Dio(baseOptions);

    dio.interceptors.addAll([
      AuthInterceptor(_secureStorage),
      RetryInterceptor(dio: dio),
      LoggingInterceptor(),
      ErrorInterceptor(),
    ]);

    return dio;
  }
}
