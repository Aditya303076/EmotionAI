/// Purpose: Mock TFLite emotion inference for Web platforms.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart';

import 'logger_service.dart';
import 'tflite_service_stub.dart';

/// Web implementation returning mock predictions.
class DeviceTfliteService implements TfliteService {
  /// Creates a mock TFLite service for Web.
  DeviceTfliteService({required this.logger});

  /// Logger service.
  final LoggerService logger;

  bool _isReady = false;
  List<String> _labels = <String>[];
  final Random _random = Random();

  @override
  bool get isReady => _isReady;

  @override
  Future<void> initialize({
    required String modelAssetPath,
    required String labelsAssetPath,
  }) async {
    logger.info('Initializing Mock TFLite interpreter for Web from $modelAssetPath');
    try {
      final String labelsContent = await rootBundle.loadString(labelsAssetPath);
      _labels = const LineSplitter()
          .convert(labelsContent)
          .where((String line) => line.trim().isNotEmpty)
          .toList();
      _isReady = true;
      logger.info('Mock TFLite loaded on Web. Labels count: ${_labels.length}');
    } catch (error) {
      // If asset loading fails in web test, use default labels
      _labels = <String>['Angry', 'Disgust', 'Fear', 'Happy', 'Sad', 'Surprise', 'Neutral'];
      _isReady = true;
      logger.info('Using fallback labels on Web');
    }
  }

  @override
  Future<TflitePrediction> predict(Float32List normalizedFace) async {
    if (!_isReady) {
      return const TflitePrediction(label: 'Neutral', confidence: 1.0);
    }
    // Simulate a random prediction
    final int index = _random.nextInt(_labels.length);
    final double confidence = 0.5 + _random.nextDouble() * 0.45;
    return TflitePrediction(
      label: _labels[index],
      confidence: confidence,
    );
  }

  @override
  Future<void> dispose() async {
    _isReady = false;
    logger.info('Mock TFLite interpreter disposed');
  }
}
