import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/services/camera_service.dart';
import 'core/services/face_detection_service.dart';
import 'core/services/logger_service.dart';
import 'core/services/tflite_service.dart';
import 'repositories/emotion_repository.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/settings_view_model.dart';

/// Starts the EmotionAI mobile application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  final AppConfig config = AppConfig.production();
  final LoggerService logger = LoggerService(config: config);
  final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
  
  runApp(EmotionAiApp(
    config: config,
    logger: logger,
    sharedPreferences: sharedPrefs,
  ));
}

/// Root widget that wires repositories, view models, routes, and theme.
class EmotionAiApp extends StatelessWidget {
  /// Creates the root EmotionAI application widget.
  const EmotionAiApp({
    required this.config,
    required this.logger,
    required this.sharedPreferences,
    this.cameraService,
    this.faceDetectionService,
    this.tfliteService,
    super.key,
  });

  /// Immutable runtime configuration shared across the app.
  final AppConfig config;

  /// Application logger used by repositories and view models.
  final LoggerService logger;

  /// SharedPreferences instance for local persistence.
  final SharedPreferences sharedPreferences;

  /// Optional camera service override for tests.
  final CameraService? cameraService;

  /// Optional face detection service override for tests.
  final FaceDetectionService? faceDetectionService;

  /// Optional TFLite service override for tests.
  final TfliteService? tfliteService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<AppConfig>.value(value: config),
        Provider<LoggerService>.value(value: logger),
        Provider<SharedPreferences>.value(value: sharedPreferences),
        if (cameraService == null)
          Provider<CameraService>(
            create: (_) => DeviceCameraService(logger: logger),
            dispose: (_, CameraService service) => service.dispose(),
          )
        else
          Provider<CameraService>.value(value: cameraService!),
        Provider<EmotionRepository>(
          create: (_) => SharedPreferencesEmotionRepository(
            sharedPreferences: sharedPreferences,
            logger: logger,
          ),
        ),
        if (faceDetectionService == null)
          Provider<FaceDetectionService>(
            create: (_) => MlKitFaceDetectionService(logger: logger),
            dispose: (_, FaceDetectionService service) => service.dispose(),
          )
        else
          Provider<FaceDetectionService>.value(value: faceDetectionService!),
        if (tfliteService == null)
          Provider<TfliteService>(
            create: (_) => DeviceTfliteService(logger: logger),
            dispose: (_, TfliteService service) => service.dispose(),
          )
        else
          Provider<TfliteService>.value(value: tfliteService!),
        ChangeNotifierProvider<HomeViewModel>(
          create: (BuildContext context) => HomeViewModel(
            repository: context.read<EmotionRepository>(),
            cameraService: context.read<CameraService>(),
            faceDetectionService: context.read<FaceDetectionService>(),
            tfliteService: context.read<TfliteService>(),
            sharedPreferences: sharedPreferences,
            config: config,
            logger: logger,
          ),
        ),
        ChangeNotifierProvider<SettingsViewModel>(
          create: (BuildContext context) => SettingsViewModel(
            config: config,
            sharedPreferences: sharedPreferences,
          ),
        ),
      ],
      child: MaterialApp(
        title: config.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: config.seedColor),
          useMaterial3: true,
        ),
        routes: <String, WidgetBuilder>{
          HomeScreen.routeName: (_) => const HomeScreen(),
          HistoryScreen.routeName: (_) => const HistoryScreen(),
          SettingsScreen.routeName: (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
