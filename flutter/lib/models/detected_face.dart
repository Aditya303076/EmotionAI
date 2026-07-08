/// Purpose: Represents a detected face in normalized preview coordinates.
library;

import 'dart:ui';

/// Immutable face detection result used by overlays and later inference.
class DetectedFace {
  /// Creates a detected face result.
  const DetectedFace({required this.normalizedBoundingBox, this.trackingId});

  /// Bounding box normalized to zero-to-one preview coordinates.
  final Rect normalizedBoundingBox;

  /// Optional tracker ID supplied by the detector.
  final int? trackingId;
}
