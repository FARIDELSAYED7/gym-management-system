class AppException implements Exception {
  final String message;
  final String? code;
  final Object? cause;
  const AppException(this.message, {this.code, this.cause});

  @override
  String toString() => message;
}

class AuthExceptionApp extends AppException {
  const AuthExceptionApp(super.message, {super.code, super.cause});
}

class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code, super.cause});
}

class ForbiddenException extends AppException {
  const ForbiddenException(super.message, {super.code, super.cause});
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.code, super.cause});
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.cause});
}
