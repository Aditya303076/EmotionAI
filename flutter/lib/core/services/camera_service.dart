/// Purpose: Owns camera permissions, controller lifecycle, and image streaming.
library;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../exceptions/app_exception.dart';
import 'logger_service.dart';

/// Callback invoked for each camera frame.
typedef CameraFrameCallback = Future<void> Function(CameraImage image);

/// Contract for camera access used by view models.
abstract interface class CameraService {
  /// Current camera controller, if initialized.
  CameraController? get controller;

  /// Whether the active controller is ready for preview or streaming.
  bool get isInitialized;

  /// Description of the currently selected camera.
  CameraDescription? get activeCamera;

  /// Initializes permissions and opens the selected camera.
  Future<void> initialize();

  /// Starts the camera image stream.
  Future<void> startImageStream(CameraFrameCallback onFrame);

  /// Stops the camera image stream if it is active.
  Future<void> stopImageStream();

  /// Switches between available cameras.
  Future<void> switchCamera();

  /// Releases all native camera resources.
  Future<void> dispose();
}

/// Production camera service backed by the Flutter camera plugin.
class DeviceCameraService implements CameraService {
  /// Creates a device camera service.
  DeviceCameraService({required this.logger});

  /// Logger used for diagnostics.
  final LoggerService logger;

  List<CameraDescription> _cameras = <CameraDescription>[];
  CameraController? _controller;
  int _activeCameraIndex = 0;
  bool _isStreaming = false;

  @override
  CameraController? get controller => _controller;

  @override
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  @override
  CameraDescription? get activeCamera {
    if (_cameras.isEmpty) {
      return null;
    }
    return _cameras[_activeCameraIndex];
  }

  @override
  Future<void> initialize() async {
    try {
      await _ensureCameraPermission();
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw const AppException(
          message: 'No camera was found on this device.',
        );
      }
      _activeCameraIndex = _selectDefaultCameraIndex(_cameras);
      await _openActiveCamera();
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      logger.error('Camera initialization failed', error, stackTrace);
      throw AppException(
        message: 'Unable to initialize the camera.',
        cause: error,
      );
    }
  }

  @override
  Future<void> startImageStream(CameraFrameCallback onFrame) async {
    final CameraController? activeController = _controller;
    if (activeController == null || !activeController.value.isInitialized) {
      throw const AppException(message: 'Camera is not initialized.');
    }
    if (_isStreaming) {
      return;
    }

    await activeController.startImageStream((CameraImage image) {
      onFrame(image);
    });
    _isStreaming = true;
  }

  @override
  Future<void> stopImageStream() async {
    final CameraController? activeController = _controller;
    if (activeController == null || !_isStreaming) {
      return;
    }
    await activeController.stopImageStream();
    _isStreaming = false;
  }

  @override
  Future<void> switchCamera() async {
    if (_cameras.length < 2) {
      return;
    }
    await stopImageStream();
    _activeCameraIndex = (_activeCameraIndex + 1) % _cameras.length;
    await _openActiveCamera();
  }

  @override
  Future<void> dispose() async {
    await stopImageStream();
    await _controller?.dispose();
    _controller = null;
  }

  /// Requests and validates camera permission.
  Future<void> _ensureCameraPermission() async {
    final PermissionStatus status = await Permission.camera.request();
    if (!status.isGranted) {
      throw const AppException(message: 'Camera permission was not granted.');
    }
  }

  /// Opens the currently selected camera with low-latency settings.
  Future<void> _openActiveCamera() async {
    await _controller?.dispose();
    final CameraController nextController = CameraController(
      _cameras[_activeCameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );
    await nextController.initialize();
    _controller = nextController;
    logger.info('Opened camera: ${activeCamera?.name ?? 'unknown'}');
  }

  /// Chooses the rear camera first for production recognition.
  int _selectDefaultCameraIndex(List<CameraDescription> cameras) {
    final int rearIndex = cameras.indexWhere(
      (CameraDescription camera) =>
          camera.lensDirection == CameraLensDirection.back,
    );
    return rearIndex >= 0 ? rearIndex : 0;
  }
}
