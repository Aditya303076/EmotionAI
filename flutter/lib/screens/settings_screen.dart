/// Purpose: Displays app settings for recognition thresholds and model metadata.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config/app_config.dart';
import '../core/constants/app_strings.dart';
import '../viewmodels/settings_view_model.dart';

/// Screen for user-adjustable app settings.
class SettingsScreen extends StatelessWidget {
  /// Creates the settings screen.
  const SettingsScreen({super.key});

  /// Named route for settings navigation.
  static const String routeName = '/settings';

  @override
  Widget build(BuildContext context) {
    final SettingsViewModel viewModel = context.watch<SettingsViewModel>();
    final AppConfig config = context.read<AppConfig>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SwitchListTile(
            title: const Text(AppStrings.showFps),
            value: viewModel.showFps,
            onChanged: viewModel.setShowFps,
          ),
          ListTile(
            title: const Text(AppStrings.confidenceThreshold),
            subtitle: Slider(
              value: viewModel.confidenceThreshold,
              min: config.minConfidenceThreshold,
              max: config.maxConfidenceThreshold,
              divisions: 89,
              label: '${(viewModel.confidenceThreshold * 100).round()}%',
              onChanged: viewModel.setConfidenceThreshold,
            ),
            trailing: Text('${(viewModel.confidenceThreshold * 100).round()}%'),
          ),
          const ListTile(
            leading: Icon(Icons.palette_outlined),
            title: Text(AppStrings.theme),
            subtitle: Text('System theme'),
          ),
          const ListTile(
            leading: Icon(Icons.photo_camera_outlined),
            title: Text(AppStrings.cameraSelection),
            subtitle: Text('Rear camera first'),
          ),
          ListTile(
            leading: const Icon(Icons.memory_outlined),
            title: const Text(AppStrings.modelInformation),
            subtitle: Text(config.modelAssetPath),
          ),
        ],
      ),
    );
  }
}
