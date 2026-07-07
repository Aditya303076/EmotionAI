/// Purpose: Holds home screen state and commands using the MVVM pattern.
library;

import 'package:flutter/foundation.dart';

import '../core/services/logger_service.dart';
import '../models/emotion_prediction.dart';
import '../repositories/emotion_repository.dart';

/// View model for live recognition controls and displayed metrics.
class HomeViewModel extends ChangeNotifier {
  /// Creates the home view model.
  HomeViewModel({required this.repository, required this.logger});

  /// Prediction repository used to load history previews.
  final EmotionRepository repository;

  /// Logger used for user command diagnostics.
  final LoggerService logger;

  bool _isRunning = false;
  double _fps = 0;
  EmotionPrediction? _latestPrediction;

  /// Whether recognition is actively running.
  bool get isRunning => _isRunning;

  /// Current measured frames per second.
  double get fps => _fps;

  /// Most recent prediction, if inference has produced one.
  EmotionPrediction? get latestPrediction => _latestPrediction;

  /// Starts the recognition pipeline.
  void start() {
    if (_isRunning) {
      return;
    }
    _isRunning = true;
    logger.info('Recognition started');
    notifyListeners();
  }

  /// Stops the recognition pipeline.
  void stop() {
    if (!_isRunning) {
      return;
    }
    _isRunning = false;
    _fps = 0;
    logger.info('Recognition stopped');
    notifyListeners();
  }

  /// Updates UI metrics after an inference frame completes.
  void updateMetrics({required double fps, EmotionPrediction? prediction}) {
    _fps = fps;
    _latestPrediction = prediction ?? _latestPrediction;
    notifyListeners();
  }
}
