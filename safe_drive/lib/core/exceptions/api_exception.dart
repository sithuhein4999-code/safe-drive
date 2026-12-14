import 'package:safe_drive/core/exceptions/app_exception.dart';

/// Thrown when the API responds with an unsuccessful status code.
class ApiException extends AppException {
  const ApiException(
    super.message, {
    this.statusCode,
    this.details,
    super.cause,
  });

  final int? statusCode;
  final Object? details;

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
}

/// Thrown when the device cannot reach the API.
class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.cause,
  });
}
