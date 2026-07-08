/// Purpose: Holds home screen state and commands using the MVVM pattern.
library;

import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/exceptions/app_exception.dart';
import '../core/services/camera_service.dart';
import '../core/services/face_detection_service.dart';
import '../core/services/logger_service.dart';
import '../core/services/tflite_service.dart';
import '../core/utils/image_utils.dart';
import '../models/detected_face.dart';
import '../models/emotion_prediction.dart';
import '../repositories/emotion_repository.dart';

/// View model for live recognition controls and displayed metrics.
class HomeViewModel extends ChangeNotifier {
  /// Creates the home view model.
  HomeViewModel({
    required this.repository,
    required this.cameraService,
    required this.faceDetectionService,
    required this.tfliteService,
    required this.sharedPreferences,
    required this.config,
    required this.logger,
  });

  /// Prediction repository used to load history previews.
  final EmotionRepository repository;

  /// Camera service used for preview, streaming, and switching lenses.
  final CameraService cameraService;

  /// Face detector used to locate faces in camera frames.
  final FaceDetectionService faceDetectionService;

  /// TFLite service used for running emotion predictions.
  final TfliteService tfliteService;

  /// SharedPreferences instance used to fetch dynamic confidence threshold.
  final SharedPreferences sharedPreferences;

  /// AppConfig configurations.
  final AppConfig config;

  /// Logger used for user command diagnostics.
  final LoggerService logger;

  bool _isRunning = false;
  bool _isInitializing = false;
  double _fps = 0;
  String? _errorMessage;
  EmotionPrediction? _latestPrediction;
  List<DetectedFace> _faces = <DetectedFace>[];
  bool _isProcessingFrame = false;

  /// Whether recognition is actively running.
  bool get isRunning => _isRunning;

  /// Whether the camera is currently initializing.
  bool get isInitializing => _isInitializing;

  /// Whether the camera preview is ready.
  bool get isCameraReady => cameraService.isInitialized;

  /// Active camera controller for preview rendering.
  CameraController? get cameraController => cameraService.controller;

  /// Current recoverable error message, if any.
  String? get errorMessage => _errorMessage;

  /// Current measured frames per second.
  double get fps => _fps;

  /// Most recent prediction, if inference has produced one.
  EmotionPrediction? get latestPrediction => _latestPrediction;

  /// Latest detected faces.
  List<DetectedFace> get faces => List<DetectedFace>.unmodifiable(_faces);

  /// Starts the recognition pipeline.
  Future<void> initializeCamera() async {
    if (_isInitializing || isCameraReady) {
      return;
    }
    _isInitializing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await cameraService.initialize();
      logger.info('Camera initialized');
      
      if (!tfliteService.isReady) {
        await tfliteService.initialize(
          modelAssetPath: config.modelAssetPath,
          labelsAssetPath: config.labelsAssetPath,
        );
      }
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (error, stackTrace) {
      logger.error('Unexpected camera initialization error', error, stackTrace);
      _errorMessage = 'Unexpected camera error.';
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  /// Starts the recognition pipeline.
  Future<void> start() async {
    if (_isRunning) {
      return;
    }
    try {
      if (!isCameraReady) {
        await initializeCamera();
      }
      if (!isCameraReady) {
        return;
      }
      await cameraService.startImageStream(_handleCameraFrame);
      _isRunning = true;
      _errorMessage = null;
      logger.info('Recognition started');
      notifyListeners();
    } on AppException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    } catch (error, stackTrace) {
      logger.error('Recognition start failed', error, stackTrace);
      _errorMessage = 'Unable to start recognition.';
      notifyListeners();
    }
  }

  /// Stops the recognition pipeline.
  Future<void> stop() async {
    if (!_isRunning) {
      return;
    }
    try {
      await cameraService.stopImageStream();
    } finally {
      _isRunning = false;
      _fps = 0;
      _faces = <DetectedFace>[];
      logger.info('Recognition stopped');
      notifyListeners();
    }
  }

  /// Switches to the next available camera.
  Future<void> switchCamera() async {
    try {
      final bool wasRunning = _isRunning;
      if (wasRunning) {
        await stop();
      }
      await cameraService.switchCamera();
      if (wasRunning) {
        await start();
      }
      notifyListeners();
    } on AppException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    } catch (error, stackTrace) {
      logger.error('Camera switch failed', error, stackTrace);
      _errorMessage = 'Unable to switch camera.';
      notifyListeners();
    }
  }

  /// Pauses or resumes camera resources from app lifecycle events.
  Future<void> handleLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      await stop();
      await cameraService.dispose();
      notifyListeners();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      await initializeCamera();
    }
  }

  /// Updates UI metrics after an inference frame completes.
  void updateMetrics({required double fps, EmotionPrediction? prediction}) {
    _fps = fps;
    _latestPrediction = prediction ?? _latestPrediction;
    notifyListeners();
  }

  /// Receives camera frames for later face detection and inference milestones.
  Future<void> _handleCameraFrame(CameraImage image) async {
    if (_isProcessingFrame) {
      return;
    }
    final CameraDescription? activeCamera = cameraService.activeCamera;
    if (activeCamera == null) {
      return;
    }

    _isProcessingFrame = true;
    final Stopwatch stopwatch = Stopwatch()..start();
    try {
      _faces = await faceDetectionService.detectFaces(
        image: image,
        camera: activeCamera,
      );
      
      if (_faces.isNotEmpty) {
        final Float32List processedFace = ImageUtils.preprocessFace(
          image: image,
          normalizedBoundingBox: _faces.first.normalizedBoundingBox,
        );

        final TflitePrediction prediction = await tfliteService.predict(processedFace);
        
        final double threshold = sharedPreferences.getDouble('settings_confidence_threshold') ??
            config.defaultConfidenceThreshold;

        if (prediction.confidence >= threshold) {
          final EmotionPrediction result = EmotionPrediction(
            emotion: prediction.label,
            confidence: prediction.confidence,
            timestamp: DateTime.now(),
          );
          _latestPrediction = result;
          await repository.savePrediction(result);
        }
      }

      final int elapsedMilliseconds = stopwatch.elapsedMilliseconds;
      if (elapsedMilliseconds > 0) {
        _fps = 1000 / elapsedMilliseconds;
      }
      notifyListeners();
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (error, stackTrace) {
      logger.error('Frame processing failed', error, stackTrace);
      _errorMessage = 'Unable to process camera frame.';
    } finally {
      _isProcessingFrame = false;
    }
  }

  @override
  void dispose() {
    cameraService.dispose();
    faceDetectionService.dispose();
    tfliteService.dispose();
    super.dispose();
  }
}
