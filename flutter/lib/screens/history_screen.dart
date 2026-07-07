/// Purpose: Displays locally stored emotion prediction history.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../models/emotion_prediction.dart';
import '../repositories/emotion_repository.dart';

/// Screen for browsing emotion prediction history.
class HistoryScreen extends StatelessWidget {
  /// Creates the history screen.
  const HistoryScreen({super.key});

  /// Named route for history navigation.
  static const String routeName = '/history';

  @override
  Widget build(BuildContext context) {
    final EmotionRepository repository = context.read<EmotionRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.historyTitle)),
      body: FutureBuilder<List<EmotionPrediction>>(
        future: repository.fetchPredictions(),
        builder:
            (
              BuildContext context,
              AsyncSnapshot<List<EmotionPrediction>> snapshot,
            ) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final List<EmotionPrediction> predictions =
                  snapshot.data ?? <EmotionPrediction>[];
              if (predictions.isEmpty) {
                return const Center(child: Text(AppStrings.emptyHistory));
              }
              return ListView.separated(
                itemCount: predictions.length,
                separatorBuilder: (BuildContext context, int index) {
                  return const Divider(height: 1);
                },
                itemBuilder: (BuildContext context, int index) {
                  final EmotionPrediction prediction = predictions[index];
                  return ListTile(
                    title: Text(prediction.emotion),
                    subtitle: Text(
                      DateFormat.yMMMd().add_jm().format(prediction.timestamp),
                    ),
                    trailing: Text(
                      '${(prediction.confidence * 100).toStringAsFixed(1)}%',
                    ),
                  );
                },
              );
            },
      ),
    );
  }
}
