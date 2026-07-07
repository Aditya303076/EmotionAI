/// Purpose: Displays the live recognition surface and primary controls.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../viewmodels/home_view_model.dart';
import '../widgets/status_metric.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Home screen for live camera recognition.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  /// Named route for the home screen.
  static const String routeName = '/';

  @override
  Widget build(BuildContext context) {
    final HomeViewModel viewModel = context.watch<HomeViewModel>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.homeTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.history,
            onPressed: () =>
                Navigator.of(context).pushNamed(HistoryScreen.routeName),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: AppStrings.settings,
            onPressed: () =>
                Navigator.of(context).pushNamed(SettingsScreen.routeName),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                ),
                child: Center(
                  child: Icon(
                    Icons.camera_alt_outlined,
                    size: 96,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StatusMetric(
                          label: 'Status',
                          value: viewModel.isRunning
                              ? AppStrings.runningStatus
                              : AppStrings.idleStatus,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatusMetric(
                          label: 'FPS',
                          value: viewModel.fps.toStringAsFixed(1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: viewModel.isRunning
                              ? null
                              : viewModel.start,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text(AppStrings.start),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: viewModel.isRunning
                              ? viewModel.stop
                              : null,
                          icon: const Icon(Icons.stop),
                          label: const Text(AppStrings.stop),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filledTonal(
                        tooltip: AppStrings.switchCamera,
                        onPressed: () {},
                        icon: const Icon(Icons.cameraswitch),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
