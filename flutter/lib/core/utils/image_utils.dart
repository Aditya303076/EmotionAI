/// Purpose: Provides high-performance image cropping and resizing helpers.
library;

import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';

/// Helper utilities for extracting, cropping, and preprocessing camera frames.
class ImageUtils {
  /// Extracts a grayscale face region from a CameraImage based on a normalized bounding box,
  /// resizes it to 48x48, and returns a normalized Float32List.
  static Float32List preprocessFace({
    required CameraImage image,
    required Rect normalizedBoundingBox,
  }) {
    final int width = image.width;
    final int height = image.height;

    int left = (normalizedBoundingBox.left * width).round();
    int top = (normalizedBoundingBox.top * height).round();
    int right = (normalizedBoundingBox.right * width).round();
    int bottom = (normalizedBoundingBox.bottom * height).round();

    // Clamp coordinates to image boundaries
    left = left.clamp(0, width - 1);
    top = top.clamp(0, height - 1);
    right = right.clamp(0, width - 1);
    bottom = bottom.clamp(0, height - 1);

    final int cropWidth = right - left;
    final int cropHeight = bottom - top;

    if (cropWidth <= 0 || cropHeight <= 0) {
      return Float32List(48 * 48); // Return black face if invalid
    }

    final Uint8List grayscaleCrop = Uint8List(cropWidth * cropHeight);

    if (image.format.group == ImageFormatGroup.yuv420) {
      // Android YUV420 - Plane 0 is the Y (luminance) channel
      final Plane yPlane = image.planes[0];
      final Uint8List yBytes = yPlane.bytes;
      final int bytesPerRow = yPlane.bytesPerRow;
      final int bytesPerPixel = yPlane.bytesPerPixel ?? 1;

      for (int y = 0; y < cropHeight; y++) {
        final int srcY = top + y;
        final int rowOffset = srcY * bytesPerRow;
        for (int x = 0; x < cropWidth; x++) {
          final int srcX = left + x;
          final int srcIndex = rowOffset + srcX * bytesPerPixel;
          if (srcIndex < yBytes.length) {
            grayscaleCrop[y * cropWidth + x] = yBytes[srcIndex];
          }
        }
      }
    } else if (image.format.group == ImageFormatGroup.bgra8888) {
      // iOS BGRA8888
      final Plane plane = image.planes[0];
      final Uint8List bgraBytes = plane.bytes;
      final int bytesPerRow = plane.bytesPerRow;

      for (int y = 0; y < cropHeight; y++) {
        final int srcY = top + y;
        final int rowOffset = srcY * bytesPerRow;
        for (int x = 0; x < cropWidth; x++) {
          final int srcX = left + x;
          final int srcIndex = rowOffset + srcX * 4;
          if (srcIndex + 2 < bgraBytes.length) {
            final int b = bgraBytes[srcIndex];
            final int g = bgraBytes[srcIndex + 1];
            final int r = bgraBytes[srcIndex + 2];
            // Compute luminance: Y = 0.299R + 0.587G + 0.114B
            final int gray = (0.299 * r + 0.587 * g + 0.114 * b).round().clamp(0, 255);
            grayscaleCrop[y * cropWidth + x] = gray;
          }
        }
      }
    } else {
      // Fallback for other formats
      final Plane plane = image.planes[0];
      final Uint8List bytes = plane.bytes;
      final int bytesPerRow = plane.bytesPerRow;
      final int bytesPerPixel = plane.bytesPerPixel ?? 1;

      for (int y = 0; y < cropHeight; y++) {
        final int srcY = top + y;
        final int rowOffset = srcY * bytesPerRow;
        for (int x = 0; x < cropWidth; x++) {
          final int srcX = left + x;
          final int srcIndex = rowOffset + srcX * bytesPerPixel;
          if (srcIndex < bytes.length) {
            grayscaleCrop[y * cropWidth + x] = bytes[srcIndex];
          }
        }
      }
    }

    final Uint8List resized = _resizeGrayscale(grayscaleCrop, cropWidth, cropHeight, 48, 48);

    final Float32List normalized = Float32List(48 * 48);
    for (int i = 0; i < resized.length; i++) {
      normalized[i] = resized[i] / 255.0;
    }

    return normalized;
  }

  /// Resizes a grayscale image using bilinear interpolation.
  static Uint8List _resizeGrayscale(
    Uint8List src,
    int srcW,
    int srcH,
    int dstW,
    int dstH,
  ) {
    final Uint8List dst = Uint8List(dstW * dstH);
    final double scaleX = srcW / dstW;
    final double scaleY = srcH / dstH;

    for (int y = 0; y < dstH; y++) {
      for (int x = 0; x < dstW; x++) {
        final double srcX = x * scaleX;
        final double srcY = y * scaleY;

        final int x1 = srcX.floor().clamp(0, srcW - 1);
        final int y1 = srcY.floor().clamp(0, srcH - 1);
        final int x2 = (x1 + 1).clamp(0, srcW - 1);
        final int y2 = (y1 + 1).clamp(0, srcH - 1);

        final double dx = srcX - x1;
        final double dy = srcY - y1;

        final double val1 = src[y1 * srcW + x1].toDouble();
        final double val2 = src[y1 * srcW + x2].toDouble();
        final double val3 = src[y2 * srcW + x1].toDouble();
        final double val4 = src[y2 * srcW + x2].toDouble();

        final double val = val1 * (1 - dx) * (1 - dy) +
            val2 * dx * (1 - dy) +
            val3 * (1 - dx) * dy +
            val4 * dx * dy;

        dst[y * dstW + x] = val.round().clamp(0, 255);
      }
    }
    return dst;
  }
}
