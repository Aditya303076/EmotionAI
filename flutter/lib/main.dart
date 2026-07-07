/// Purpose: Boots the EmotionAI Flutter application with dependency injection.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/config/app_config.dart';
import 'core/services/camera_service.dart';
import 'core/services/logger_service.dart';
import 'repositories/emotion_repository.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/settings_view_model.dart';

/// Starts the EmotionAI mobile application.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  final AppConfig config = AppConfig.production();
  final LoggerService logger = LoggerService(config: config);
  runApp(EmotionAiApp(config: config, logger: logger));
}

/// Root widget that wires repositories, view models, routes, and theme.
class EmotionAiApp extends StatelessWidget {
  /// Creates the root EmotionAI application widget.
  const EmotionAiApp({
    required this.config,
    required this.logger,
    this.cameraService,
    super.key,
  });

  /// Immutable runtime configuration shared across the app.
  final AppConfig config;

  /// Application logger used by repositories and view models.
  final LoggerService logger;

  /// Optional camera service override for tests.
  final CameraService? cameraService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<AppConfig>.value(value: config),
        Provider<LoggerService>.value(value: logger),
        if (cameraService == null)
          Provider<CameraService>(
            create: (_) => DeviceCameraService(logger: logger),
            dispose: (_, CameraService service) => service.dispose(),
          )
        else
          Provider<CameraService>.value(value: cameraService!),
        Provider<EmotionRepository>(
          create: (_) => InMemoryEmotionRepository(logger: logger),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (BuildContext context) => HomeViewModel(
            repository: context.read<EmotionRepository>(),
            cameraService: context.read<CameraService>(),
            logger: logger,
          ),
        ),
        ChangeNotifierProvider<SettingsViewModel>(
          create: (_) => SettingsViewModel(config: config),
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
