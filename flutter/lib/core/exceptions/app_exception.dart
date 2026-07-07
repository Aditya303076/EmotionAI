/// Purpose: Defines typed application exceptions with safe user-facing messages.
library;

/// Base exception for recoverable EmotionAI application failures.
class AppException implements Exception {
  /// Creates an application exception.
  const AppException({required this.message, this.cause});

  /// User-safe error message.
  final String message;

  /// Original failure object, if available.
  final Object? cause;

  @override
  String toString() {
    return cause == null ? message : '$message Cause: $cause';
  }
}
