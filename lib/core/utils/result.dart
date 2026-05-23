import '../network/error_interceptor.dart';

/// A simple functional [Result] type.
/// Repositories return `Result<T>` so the application layer
/// never needs to catch raw exceptions.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.exception);
  final ApiException exception;
}

extension ResultExtension<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get data => switch (this) {
    Success(:final data) => data,
    Failure() => null,
  };

  ApiException? get error => switch (this) {
    Success() => null,
    Failure(:final exception) => exception,
  };

  /// Execute [onSuccess] or [onFailure] based on result type.
  R when<R>({
    required R Function(T data) onSuccess,
    required R Function(ApiException error) onFailure,
  }) => switch (this) {
    Success(:final data) => onSuccess(data),
    Failure(:final exception) => onFailure(exception),
  };
}
