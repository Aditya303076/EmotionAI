/// Purpose: Verifies the EmotionAI app shell renders and responds to controls.
library;

import 'package:emotion_ai_mobile/core/config/app_config.dart';
import 'package:emotion_ai_mobile/core/services/camera_service.dart';
import 'package:emotion_ai_mobile/core/services/face_detection_service.dart';
import 'package:emotion_ai_mobile/core/services/logger_service.dart';
import 'package:emotion_ai_mobile/core/services/tflite_service.dart';
import 'package:emotion_ai_mobile/main.dart';
import 'package:emotion_ai_mobile/models/detected_face.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exercises the baseline home screen from Milestone 1.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders home shell and toggles recognition state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    final AppConfig config = AppConfig.production();

    await tester.pumpWidget(
      EmotionAiApp(
        config: config,
        logger: LoggerService(config: config),
        sharedPreferences: sharedPrefs,
        cameraService: FakeCameraService(),
        faceDetectionService: FakeFaceDetectionService(),
        tfliteService: FakeTfliteService(),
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

/// Fake face detector used to avoid native ML Kit calls in widget tests.
class FakeFaceDetectionService implements FaceDetectionService {
  @override
  Future<void> dispose() async {}

  @override
  Future<List<DetectedFace>> detectFaces({
    required CameraImage image,
    required CameraDescription camera,
  }) async {
    return <DetectedFace>[];
  }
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

/// Fake TFLite service for widget tests.
class FakeTfliteService implements TfliteService {
  @override
  bool get isReady => true;

  @override
  Future<void> initialize({
    required String modelAssetPath,
    required String labelsAssetPath,
  }) async {}

  @override
  Future<TflitePrediction> predict(Float32List normalizedFace) async {
    return const TflitePrediction(label: 'Happy', confidence: 0.9);
  }

  @override
  Future<void> dispose() async {}
}
