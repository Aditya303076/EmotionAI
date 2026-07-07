/// Purpose: Centralizes runtime configuration for the Flutter application.
library;

import 'package:flutter/material.dart';

/// Immutable configuration values used across the mobile app.
class AppConfig {
  /// Creates an app configuration object.
  const AppConfig({
    required this.appName,
    required this.modelAssetPath,
    required this.labelsAssetPath,
    required this.minConfidenceThreshold,
    required this.defaultConfidenceThreshold,
    required this.maxConfidenceThreshold,
    required this.seedColor,
    required this.targetFps,
  });

  /// Builds the default production configuration.
  factory AppConfig.production() {
    return const AppConfig(
      appName: 'EmotionAI',
      modelAssetPath: 'assets/model/emotion.tflite',
      labelsAssetPath: 'assets/model/labels.txt',
      minConfidenceThreshold: 0.1,
      defaultConfidenceThreshold: 0.65,
      maxConfidenceThreshold: 0.99,
      seedColor: Color(0xFF006D77),
      targetFps: 20,
    );
  }

  /// Application name displayed in the UI.
  final String appName;

  /// TensorFlow Lite model asset path.
  final String modelAssetPath;

  /// Emotion labels asset path.
  final String labelsAssetPath;

  /// Minimum selectable prediction confidence threshold.
  final double minConfidenceThreshold;

  /// Default prediction confidence threshold.
  final double defaultConfidenceThreshold;

  /// Maximum selectable prediction confidence threshold.
  final double maxConfidenceThreshold;

  /// Seed color for Material color generation.
  final Color seedColor;

  /// Target frames per second for real-time recognition.
  final int targetFps;
}
