/// Purpose: Detects faces from camera frames using Google ML Kit.
library;

import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../models/detected_face.dart';
import '../exceptions/app_exception.dart';
import 'logger_service.dart';

/// Contract for face detection from camera frames.
abstract interface class FaceDetectionService {
  /// Detects faces from one camera frame.
  Future<List<DetectedFace>> detectFaces({
    required CameraImage image,
    required CameraDescription camera,
  });

  /// Releases native detector resources.
  Future<void> dispose();
}

/// Google ML Kit-backed face detector.
class MlKitFaceDetectionService implements FaceDetectionService {
  /// Creates an ML Kit face detection service.
  MlKitFaceDetectionService({required this.logger})
    : _detector = FaceDetector(
        options: FaceDetectorOptions(
          enableClassification: false,
          enableContours: false,
          enableLandmarks: false,
          enableTracking: true,
          performanceMode: FaceDetectorMode.fast,
        ),
      );

  /// Logger used for diagnostics.
  final LoggerService logger;

  final FaceDetector _detector;

  @override
  Future<List<DetectedFace>> detectFaces({
    required CameraImage image,
    required CameraDescription camera,
  }) async {
    try {
      final InputImage inputImage = _buildInputImage(image, camera);
      final List<Face> faces = await _detector.processImage(inputImage);
      return faces
          .map(
            (Face face) => DetectedFace(
              normalizedBoundingBox: _normalizeRect(
                face.boundingBox,
                image.width.toDouble(),
                image.height.toDouble(),
              ),
              trackingId: face.trackingId,
            ),
          )
          .toList(growable: false);
    } catch (error, stackTrace) {
      logger.error('Face detection failed', error, stackTrace);
      throw AppException(message: 'Unable to detect faces.', cause: error);
    }
  }

  @override
  Future<void> dispose() async {
    await _detector.close();
  }

  /// Converts a camera image to an ML Kit input image.
  InputImage _buildInputImage(CameraImage image, CameraDescription camera) {
    final InputImageRotation rotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
        InputImageRotation.rotation0deg;
    final InputImageFormat format =
        InputImageFormatValue.fromRawValue(image.format.raw) ??
        InputImageFormat.nv21;
    final Uint8List bytes = _concatenatePlanes(image.planes);
    final InputImageMetadata metadata = InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: format,
      bytesPerRow: image.planes.first.bytesPerRow,
    );
    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  /// Joins camera image planes into one byte buffer.
  Uint8List _concatenatePlanes(List<Plane> planes) {
    final WriteBuffer buffer = WriteBuffer();
    for (final Plane plane in planes) {
      buffer.putUint8List(plane.bytes);
    }
    return buffer.done().buffer.asUint8List();
  }

  /// Converts a pixel-space detector rectangle into normalized coordinates.
  Rect _normalizeRect(Rect rect, double imageWidth, double imageHeight) {
    return Rect.fromLTRB(
      (rect.left / imageWidth).clamp(0.0, 1.0),
      (rect.top / imageHeight).clamp(0.0, 1.0),
      (rect.right / imageWidth).clamp(0.0, 1.0),
      (rect.bottom / imageHeight).clamp(0.0, 1.0),
    );
  }
}
