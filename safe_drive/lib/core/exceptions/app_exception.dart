/// Base class for errors that should be shown to a Safe Drive user.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Validation fails before a request ever reaches the API.
class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause});
}

/// A feature is deliberately unavailable in the current build.
class FeatureUnavailableException extends AppException {
  const FeatureUnavailableException(super.message, {super.cause});
}

/// An unexpected local failure.
class UnexpectedAppException extends AppException {
  const UnexpectedAppException(
    super.message, {
    super.cause,
  });
}
