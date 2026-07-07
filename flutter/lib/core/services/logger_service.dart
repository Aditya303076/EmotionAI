/// Purpose: Provides centralized application logging with environment awareness.
library;

import 'dart:developer' as developer;

import '../config/app_config.dart';

/// Lightweight logger wrapper used by app layers.
class LoggerService {
  /// Creates a logger bound to the current app configuration.
  const LoggerService({required this.config});

  /// Runtime configuration used for log metadata.
  final AppConfig config;

  /// Writes an informational log entry.
  void info(String message) {
    developer.log(message, name: config.appName);
  }

  /// Writes an error log entry with optional stack trace.
  void error(String message, Object error, StackTrace stackTrace) {
    developer.log(
      message,
      name: config.appName,
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
