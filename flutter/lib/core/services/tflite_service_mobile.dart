/// Purpose: Performs offline TensorFlow Lite emotion inference on mobile platforms.
library;

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../exceptions/app_exception.dart';
import 'logger_service.dart';
import 'tflite_service_stub.dart';

/// Production implementation using tflite_flutter.
class DeviceTfliteService implements TfliteService {
  /// Creates a device TFLite service.
  DeviceTfliteService({required this.logger});

  /// Logger service.
  final LoggerService logger;

  Interpreter? _interpreter;
  List<String> _labels = <String>[];

  @override
  bool get isReady => _interpreter != null && _labels.isNotEmpty;

  @override
  Future<void> initialize({
    required String modelAssetPath,
    required String labelsAssetPath,
  }) async {
    try {
      logger.info('Initializing TFLite interpreter from $modelAssetPath');
      
      // Load interpreter
      final InterpreterOptions options = InterpreterOptions();
      _interpreter = await Interpreter.fromAsset(modelAssetPath, options: options);
      
      // Load labels
      final String labelsContent = await rootBundle.loadString(labelsAssetPath);
      _labels = const LineSplitter()
          .convert(labelsContent)
          .where((String line) => line.trim().isNotEmpty)
          .toList();
      
      logger.info('TFLite interpreter loaded successfully. Labels count: ${_labels.length}');
    } catch (error, stackTrace) {
      logger.error('Failed to initialize TFLite interpreter', error, stackTrace);
      throw AppException(
        message: 'Unable to initialize the recognition model.',
        cause: error,
      );
    }
  }

  @override
  Future<TflitePrediction> predict(Float32List normalizedFace) async {
    final Interpreter? activeInterpreter = _interpreter;
    if (activeInterpreter == null || _labels.isEmpty) {
      throw const AppException(message: 'TFLite model is not initialized.');
    }

    try {
      // Input shape: [1, 48, 48, 1]
      final List<dynamic> input = normalizedFace.reshape(<int>[1, 48, 48, 1]);
      
      // Output shape: [1, 7]
      final List<dynamic> output = List<double>.filled(_labels.length, 0.0)
          .reshape(<int>[1, _labels.length]);

      activeInterpreter.run(input, output);

      final List<dynamic> probabilities = output[0] as List<dynamic>;
      int maxIndex = 0;
      double maxProbability = 0.0;

      for (int i = 0; i < probabilities.length; i++) {
        final double prob = (probabilities[i] as num).toDouble();
        if (prob > maxProbability) {
          maxProbability = prob;
          maxIndex = i;
        }
      }

      final String label = maxIndex < _labels.length ? _labels[maxIndex] : 'Unknown';
      return TflitePrediction(label: label, confidence: maxProbability);
    } catch (error, stackTrace) {
      logger.error('TFLite inference failed', error, stackTrace);
      throw AppException(
        message: 'Unable to run emotion recognition inference.',
        cause: error,
      );
    }
  }

  @override
  Future<void> dispose() async {
    _interpreter?.close();
    _interpreter = null;
    _labels.clear();
    logger.info('TFLite interpreter disposed');
  }
}
