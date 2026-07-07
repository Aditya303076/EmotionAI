# Milestone 5: Flutter Camera Integration

<!-- Purpose: Documents camera permissions, preview lifecycle, switching, and verification. -->

## Objective

Open the device camera, request permissions correctly, show a live preview, support camera switching, pause and resume resources from app lifecycle changes, and keep the implementation testable through MVVM.

## Architecture

- `core/services/camera_service.dart` owns permission requests, camera selection, controller lifecycle, and image streaming.
- `viewmodels/home_view_model.dart` coordinates camera initialization, start/stop, switching, lifecycle events, errors, and FPS state.
- `screens/home_screen.dart` renders camera preview, loading, and error states.
- Platform manifests declare camera permission and portrait orientation.
- Widget tests inject a fake `CameraService` so tests never open hardware.

## Files Created

- `flutter/lib/core/services/camera_service.dart`
- `docs/milestone_5.md`

## Files Updated

- `flutter/lib/main.dart`
- `flutter/lib/screens/home_screen.dart`
- `flutter/lib/viewmodels/home_view_model.dart`
- `flutter/test/widget_test.dart`
- `flutter/android/app/src/main/AndroidManifest.xml`
- `flutter/ios/Runner/Info.plist`

## Commands

```powershell
cd D:\EmotionAI\flutter
flutter pub get
flutter analyze
flutter test
flutter run
```

## Expected Output

- The app requests camera permission on launch.
- The home screen displays a live camera preview after permission is granted.
- Start begins the image stream.
- Stop ends the image stream.
- Camera switch changes to the next available camera.
- Leaving the app releases camera resources.

## Testing Procedure

```powershell
cd D:\EmotionAI\flutter
flutter analyze
flutter test
```

## Common Errors and Fixes

- `Camera permission was not granted`: allow camera access in system settings.
- `No camera was found`: run on a physical device or emulator with camera support.
- Black preview on emulator: check emulator camera passthrough settings.
- Camera stays busy after backgrounding: restart the app; lifecycle handling now disposes camera resources.

