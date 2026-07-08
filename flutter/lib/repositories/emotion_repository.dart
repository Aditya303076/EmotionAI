import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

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

/// Persistent prediction repository using SharedPreferences.
class SharedPreferencesEmotionRepository implements EmotionRepository {
  /// Creates a persistent prediction repository.
  SharedPreferencesEmotionRepository({
    required this.sharedPreferences,
    required this.logger,
  });

  /// SharedPreferences instance.
  final SharedPreferences sharedPreferences;

  /// Logger used for repository diagnostics.
  final LoggerService logger;

  static const String _storageKey = 'emotion_predictions_history';

  @override
  Future<List<EmotionPrediction>> fetchPredictions() async {
    try {
      final List<String>? encoded = sharedPreferences.getStringList(_storageKey);
      if (encoded == null) {
        return <EmotionPrediction>[];
      }
      return encoded
          .map((String item) => EmotionPrediction.fromJson(
                jsonDecode(item) as Map<String, dynamic>,
              ))
          .toList();
    } catch (error, stackTrace) {
      logger.error('Failed to fetch predictions from storage', error, stackTrace);
      return <EmotionPrediction>[];
    }
  }

  @override
  Future<void> savePrediction(EmotionPrediction prediction) async {
    try {
      final List<EmotionPrediction> current = await fetchPredictions();
      final List<EmotionPrediction> updated = List<EmotionPrediction>.from(current)
        ..add(prediction);
      
      final List<String> encoded = updated
          .map((EmotionPrediction item) => jsonEncode(item.toJson()))
          .toList();
      
      await sharedPreferences.setStringList(_storageKey, encoded);
      logger.info('Successfully persisted prediction: ${prediction.emotion}');
    } catch (error, stackTrace) {
      logger.error('Failed to save prediction to storage', error, stackTrace);
    }
  }

  @override
  Future<void> clearPredictions() async {
    try {
      await sharedPreferences.remove(_storageKey);
      logger.info('Successfully cleared prediction storage');
    } catch (error, stackTrace) {
      logger.error('Failed to clear predictions from storage', error, stackTrace);
    }
  }
}
