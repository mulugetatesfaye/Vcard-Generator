/// Custom exception for vCard operations
class VCardException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  VCardException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'VCardException: $message';
}

/// Exception for storage operations
class StorageException extends VCardException {
  StorageException(super.message, {super.code, super.originalError});
}

/// Exception for validation errors
class ValidationException extends VCardException {
  ValidationException(super.message, {super.code, super.originalError});
}

/// Exception for network errors
class NetworkException extends VCardException {
  NetworkException(super.message, {super.code, super.originalError});
}

/// Exception for export operations
class ExportException extends VCardException {
  ExportException(super.message, {super.code, super.originalError});
}
