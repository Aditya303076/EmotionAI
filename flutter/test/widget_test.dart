/// Purpose: Verifies the EmotionAI app shell renders and responds to controls.
library;

import 'package:emotion_ai_mobile/core/config/app_config.dart';
import 'package:emotion_ai_mobile/core/services/camera_service.dart';
import 'package:emotion_ai_mobile/core/services/logger_service.dart';
import 'package:emotion_ai_mobile/main.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Exercises the baseline home screen from Milestone 1.
void main() {
  testWidgets('renders home shell and toggles recognition state', (
    WidgetTester tester,
  ) async {
    final AppConfig config = AppConfig.production();
    await tester.pumpWidget(
      EmotionAiApp(
        config: config,
        logger: LoggerService(config: config),
        cameraService: FakeCameraService(),
      ),
    );

    expect(find.text('Live Recognition'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();

    expect(find.text('Running'), findsOneWidget);
    expect(find.byIcon(Icons.stop), findsOneWidget);
  });
}

/// Fake camera service used to keep widget tests deterministic.
class FakeCameraService implements CameraService {
  /// Whether the fake service has been initialized.
  bool initialized = false;

  /// Whether the fake image stream is running.
  bool streaming = false;

  @override
  CameraDescription? get activeCamera => null;

  @override
  CameraController? get controller => null;

  @override
  bool get isInitialized => initialized;

  @override
  Future<void> dispose() async {
    initialized = false;
    streaming = false;
  }

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<void> startImageStream(CameraFrameCallback onFrame) async {
    streaming = true;
  }

  @override
  Future<void> stopImageStream() async {
    streaming = false;
  }

  @override
  Future<void> switchCamera() async {}
}
