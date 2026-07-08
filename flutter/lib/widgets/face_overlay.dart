/// Purpose: Paints detected face bounding boxes over the camera preview.
library;

import 'package:flutter/material.dart';

import '../models/detected_face.dart';

/// Draws all detected faces over its parent surface.
class FaceOverlay extends StatelessWidget {
  /// Creates a face overlay widget.
  const FaceOverlay({required this.faces, super.key});

  /// Detected faces to paint.
  final List<DetectedFace> faces;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _FaceOverlayPainter(
          faces: faces,
          color: Theme.of(context).colorScheme.primary,
        ),
        size: Size.infinite,
      ),
    );
  }
}

/// Custom painter for normalized face bounding boxes.
class _FaceOverlayPainter extends CustomPainter {
  /// Creates a face overlay painter.
  const _FaceOverlayPainter({required this.faces, required this.color});

  /// Faces to render.
  final List<DetectedFace> faces;

  /// Stroke color.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color;

    for (final DetectedFace face in faces) {
      final Rect normalized = face.normalizedBoundingBox;
      final Rect rect = Rect.fromLTRB(
        normalized.left * size.width,
        normalized.top * size.height,
        normalized.right * size.width,
        normalized.bottom * size.height,
      );
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FaceOverlayPainter oldDelegate) {
    return oldDelegate.faces != faces || oldDelegate.color != color;
  }
}
