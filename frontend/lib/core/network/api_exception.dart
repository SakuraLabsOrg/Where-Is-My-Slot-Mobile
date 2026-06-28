class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? details;

  ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  NetworkException({required super.message, super.statusCode});
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({required super.message, super.statusCode = 401});
}

class TimeoutException extends ApiException {
  TimeoutException({required super.message, super.statusCode});
}

class ValidationException extends ApiException {
  final Map<String, dynamic> errors;
  ValidationException({
    required super.message,
    required this.errors,
    super.statusCode = 400,
  });
}

class UnknownException extends ApiException {
  UnknownException({required super.message, super.statusCode});
}
