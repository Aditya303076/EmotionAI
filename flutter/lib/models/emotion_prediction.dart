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

  /// Converts this prediction to a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'emotion': emotion,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Creates an emotion prediction from a JSON map.
  factory EmotionPrediction.fromJson(Map<String, dynamic> json) {
    return EmotionPrediction(
      emotion: json['emotion'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
