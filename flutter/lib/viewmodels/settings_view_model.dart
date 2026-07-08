/// Purpose: Holds configurable settings for recognition and display behavior.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';

/// View model for settings screen controls.
class SettingsViewModel extends ChangeNotifier {
  /// Creates settings with persisted values or defaults.
  SettingsViewModel({
    required this.config,
    required this.sharedPreferences,
  })  : _confidenceThreshold = sharedPreferences.getDouble(_confidenceKey) ??
            config.defaultConfidenceThreshold,
        _showFps = sharedPreferences.getBool(_showFpsKey) ?? true;

  /// App configuration used for setting bounds and metadata.
  final AppConfig config;

  /// SharedPreferences instance.
  final SharedPreferences sharedPreferences;

  static const String _confidenceKey = 'settings_confidence_threshold';
  static const String _showFpsKey = 'settings_show_fps';

  double _confidenceThreshold;
  bool _showFps;

  /// Selected confidence threshold for accepted predictions.
  double get confidenceThreshold => _confidenceThreshold;

  /// Whether FPS should be displayed on the recognition screen.
  bool get showFps => _showFps;

  /// Updates the confidence threshold within configured bounds.
  Future<void> setConfidenceThreshold(double value) async {
    _confidenceThreshold = value.clamp(
      config.minConfidenceThreshold,
      config.maxConfidenceThreshold,
    );
    await sharedPreferences.setDouble(_confidenceKey, _confidenceThreshold);
    notifyListeners();
  }

  /// Enables or disables FPS display.
  Future<void> setShowFps(bool value) async {
    _showFps = value;
    await sharedPreferences.setBool(_showFpsKey, _showFps);
    notifyListeners();
  }
}
