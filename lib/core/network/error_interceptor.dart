import 'package:dio/dio.dart';

/// Maps raw DioExceptions to friendly [ApiException] domain errors.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final apiException = ApiException.fromDioException(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: apiException,
        message: apiException.message,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Domain exception model
// ─────────────────────────────────────────────────────────────────────────────

/// A structured error that the application layer can handle.
class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Connection timed out. Please check your internet.',
          statusCode: 408,
        );

      case DioExceptionType.badResponse:
        return ApiException.fromResponse(e.response);

      case DioExceptionType.cancel:
        return const ApiException(message: 'Request was cancelled.');

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No internet connection. Please try again.',
        );

      default:
        return ApiException(
          message: e.message ?? 'An unexpected error occurred.',
        );
    }
  }

  factory ApiException.fromResponse(Response? response) {
    if (response == null) {
      return const ApiException(message: 'No response from server.');
    }

    final data = response.data;
    final serverMessage = data is Map ? data['message'] as String? : null;
    final errors = data is Map ? data['errors'] as Map<String, dynamic>? : null;

    return ApiException(
      statusCode: response.statusCode,
      message: serverMessage ?? _defaultMessage(response.statusCode),
      errors: errors,
    );
  }

  static String _defaultMessage(int? code) => switch (code) {
    400 => 'Bad request. Please check your input.',
    401 => 'Authentication required. Please log in again.',
    403 => 'You do not have permission to perform this action.',
    404 => 'The requested resource was not found.',
    409 => 'Conflict — this resource already exists.',
    422 => 'Validation failed. Please check your input.',
    500 => 'Server error. Please try again later.',
    503 => 'Service unavailable. Please try again later.',
    _ => 'An unexpected error occurred (code: $code).',
  };

  @override
  String toString() => 'ApiException($statusCode): $message';
}
