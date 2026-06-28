import 'api_exception.dart';

abstract class NetworkResult<T> {
  const NetworkResult();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T get dataOrThrow {
    if (this is Success<T>) {
      return (this as Success<T>).data;
    } else {
      throw (this as Failure<T>).exception;
    }
  }

  ApiException? get error {
    if (this is Failure<T>) {
      return (this as Failure<T>).exception;
    }
    return null;
  }
}

class Success<T> extends NetworkResult<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends NetworkResult<T> {
  final ApiException exception;
  const Failure(this.exception);
}
