/// Purpose: Defines the prediction history repository contract and baseline implementation.
library;

import '../core/services/logger_service.dart';
import '../models/emotion_prediction.dart';

/// Repository abstraction for storing and reading prediction history.
abstract interface class EmotionRepository {
  /// Returns all saved emotion predictions.
  Future<List<EmotionPrediction>> fetchPredictions();

  /// Saves one emotion prediction.
  Future<void> savePrediction(EmotionPrediction prediction);

  /// Deletes all saved emotion predictions.
  Future<void> clearPredictions();
}

/// In-memory repository used until local persistence is added in Milestone 9.
class InMemoryEmotionRepository implements EmotionRepository {
  /// Creates an in-memory prediction repository.
  InMemoryEmotionRepository({required this.logger});

  /// Logger used for repository diagnostics.
  final LoggerService logger;

  final List<EmotionPrediction> _predictions = <EmotionPrediction>[];

  @override
  Future<List<EmotionPrediction>> fetchPredictions() async {
    return List<EmotionPrediction>.unmodifiable(_predictions);
  }

  @override
  Future<void> savePrediction(EmotionPrediction prediction) async {
    _predictions.add(prediction);
    logger.info('Saved prediction: ${prediction.emotion}');
  }

  @override
  Future<void> clearPredictions() async {
    _predictions.clear();
    logger.info('Cleared prediction history');
  }
}
