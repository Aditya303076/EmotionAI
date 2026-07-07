/// Purpose: Holds configurable settings for recognition and display behavior.
library;

import 'package:flutter/foundation.dart';

import '../core/config/app_config.dart';

/// View model for settings screen controls.
class SettingsViewModel extends ChangeNotifier {
  /// Creates settings with defaults from app configuration.
  SettingsViewModel({required this.config})
    : _confidenceThreshold = config.defaultConfidenceThreshold;

  /// App configuration used for setting bounds and metadata.
  final AppConfig config;

  double _confidenceThreshold;
  bool _showFps = true;

  /// Selected confidence threshold for accepted predictions.
  double get confidenceThreshold => _confidenceThreshold;

  /// Whether FPS should be displayed on the recognition screen.
  bool get showFps => _showFps;

  /// Updates the confidence threshold within configured bounds.
  void setConfidenceThreshold(double value) {
    _confidenceThreshold = value.clamp(
      config.minConfidenceThreshold,
      config.maxConfidenceThreshold,
    );
    notifyListeners();
  }

  /// Enables or disables FPS display.
  void setShowFps(bool value) {
    _showFps = value;
    notifyListeners();
  }
}
