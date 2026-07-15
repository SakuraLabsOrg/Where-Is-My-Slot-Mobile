import 'dart:io';
import 'package:dio/dio.dart';
import 'api_exception.dart';
import 'network_result.dart';

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  Future<NetworkResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return Success(response.data as T);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } catch (e) {
      return Failure(UnknownException(message: e.toString()));
    }
  }

  Future<NetworkResult<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Success(response.data as T);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } catch (e) {
      return Failure(UnknownException(message: e.toString()));
    }
  }

  Future<NetworkResult<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Success(response.data as T);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } catch (e) {
      return Failure(UnknownException(message: e.toString()));
    }
  }

  Future<NetworkResult<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Success(response.data as T);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } catch (e) {
      return Failure(UnknownException(message: e.toString()));
    }
  }

  Future<NetworkResult<T>> uploadMultipart<T>(
    String path, {
    required File file,
    required String fieldName,
    Map<String, dynamic>? additionalData,
    void Function(int sent, int total)? onSendProgress,
    Options? options,
  }) async {
    try {
      final fileName = file.path.split('/').last;
      final multipartFile = await MultipartFile.fromFile(
        file.path,
        filename: fileName,
      );

      final formDataMap = <String, dynamic>{
        fieldName: multipartFile,
      };

      if (additionalData != null) {
        formDataMap.addAll(additionalData);
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _dio.post<T>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
        options: options,
      );
      return Success(response.data as T);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } catch (e) {
      return Failure(UnknownException(message: e.toString()));
    }
  }

  ApiException _mapDioException(DioException e) {
    if (e.error is ApiException) {
      return e.error as ApiException;
    }
    return UnknownException(message: e.message ?? 'An unexpected error occurred.');
  }
}
