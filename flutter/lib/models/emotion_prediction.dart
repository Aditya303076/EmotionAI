/// Purpose: Represents a single emotion prediction produced by inference.
library;

/// Immutable prediction record used by UI and history layers.
class EmotionPrediction {
  /// Creates an emotion prediction.
  const EmotionPrediction({
    required this.emotion,
    required this.confidence,
    required this.timestamp,
  });

  /// Predicted emotion label.
  final String emotion;

  /// Confidence value between zero and one.
  final double confidence;

  /// Time when the prediction was produced.
  final DateTime timestamp;
}
