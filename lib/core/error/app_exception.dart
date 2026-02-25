import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final Object? cause;

  const AppException(this.message, {this.cause});

  factory AppException.fromDio(DioException e) {
    final status = e.response?.statusCode;
    if (status != null) {
      return AppException('Request failed (HTTP $status).', cause: e);
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException('Connection timed out. Please try again.', cause: e);
      case DioExceptionType.connectionError:
        return AppException('No internet connection.', cause: e);
      case DioExceptionType.badCertificate:
        return AppException('Bad certificate.', cause: e);
      case DioExceptionType.cancel:
        return AppException('Request was cancelled.', cause: e);
      case DioExceptionType.badResponse:
        return AppException('Server returned an invalid response.', cause: e);
      case DioExceptionType.unknown:
        return AppException('Something went wrong. Please try again.', cause: e);
    }
  }
}

