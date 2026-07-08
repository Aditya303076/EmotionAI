/// Purpose: Provides a baseline integration test for app startup.
library;

import 'package:emotion_ai_mobile/core/config/app_config.dart';
import 'package:emotion_ai_mobile/core/services/logger_service.dart';
import 'package:emotion_ai_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verifies that the app starts and shows the live recognition screen.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('starts the EmotionAI app', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    final AppConfig config = AppConfig.production();
    await tester.pumpWidget(
      EmotionAiApp(
        config: config,
        logger: LoggerService(config: config),
        sharedPreferences: sharedPrefs,
      ),
    );

    expect(find.text('Live Recognition'), findsOneWidget);
  });
}
