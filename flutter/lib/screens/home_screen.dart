/// Purpose: Displays the live recognition surface and primary controls.
library;

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../viewmodels/home_view_model.dart';
import '../widgets/face_overlay.dart';
import '../widgets/status_metric.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Home screen for live camera recognition.
class HomeScreen extends StatefulWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  /// Named route for the home screen.
  static const String routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// State object that connects the screen to app lifecycle events.
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().initializeCamera();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    context.read<HomeViewModel>().handleLifecycleState(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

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
              child: ColoredBox(
                color: colors.surfaceContainerHighest,
                child: _CameraSurface(viewModel: viewModel),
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
                        onPressed: viewModel.isCameraReady
                            ? viewModel.switchCamera
                            : null,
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

/// Renders the camera preview, loading, or error state.
class _CameraSurface extends StatelessWidget {
  /// Creates a camera surface widget.
  const _CameraSurface({required this.viewModel});

  /// View model containing camera state.
  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final CameraController? controller = viewModel.cameraController;
    if (viewModel.isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(viewModel.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return Center(
        child: Icon(
          Icons.camera_alt_outlined,
          size: 96,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: CameraPreview(controller),
            ),
          ),
          FaceOverlay(faces: viewModel.faces),
        ],
      ),
    );
  }
}
