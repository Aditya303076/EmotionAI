/// Purpose: Abstract contract for TFLite service.
library;

import 'dart:typed_data';

/// Prediction result from TFLite inference.
class TflitePrediction {
  /// Creates a prediction result.
  const TflitePrediction({required this.label, required this.confidence});

  /// The predicted emotion label.
  final String label;

  /// The prediction confidence (0.0 to 1.0).
  final double confidence;
}

/// Contract for TensorFlow Lite model inference.
abstract interface class TfliteService {
  /// Whether the interpreter is loaded and ready.
  bool get isReady;

  /// Loads the TFLite model and labels.
  Future<void> initialize({
    required String modelAssetPath,
    required String labelsAssetPath,
  });

  /// Runs inference on a 48x48 normalized grayscale face image.
  Future<TflitePrediction> predict(Float32List normalizedFace);

  /// Releases resources.
  Future<void> dispose();
}
