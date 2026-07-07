/// Purpose: Stores user-facing strings in one place to avoid scattered literals.
library;

/// Shared application strings.
abstract final class AppStrings {
  /// Home route title.
  static const String homeTitle = 'Live Recognition';

  /// History route title.
  static const String historyTitle = 'History';

  /// Settings route title.
  static const String settingsTitle = 'Settings';

  /// Start command label.
  static const String start = 'Start';

  /// Stop command label.
  static const String stop = 'Stop';

  /// Camera switch command label.
  static const String switchCamera = 'Switch';

  /// History command label.
  static const String history = 'History';

  /// Settings command label.
  static const String settings = 'Settings';

  /// Idle status text.
  static const String idleStatus = 'Ready';

  /// Running status text.
  static const String runningStatus = 'Running';

  /// No history text.
  static const String emptyHistory = 'No emotion history yet.';

  /// Confidence threshold setting label.
  static const String confidenceThreshold = 'Confidence threshold';

  /// FPS setting label.
  static const String showFps = 'Show FPS';

  /// Theme setting label.
  static const String theme = 'Theme';

  /// Camera selection setting label.
  static const String cameraSelection = 'Camera selection';

  /// Model information setting label.
  static const String modelInformation = 'Model information';
}
