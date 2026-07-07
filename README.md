# EmotionAI

<!-- Purpose: Describes the offline emotion recognition project and its milestone workflow. -->

EmotionAI is an offline mobile emotion recognition system with a Python training pipeline and a Flutter mobile application. The project is organized as numbered milestones so every stage can be compiled and verified before moving forward.

## Current Status

Milestone 1 is implemented:

- Repository structure
- Python AI workspace
- Flutter application scaffold
- Centralized configuration
- Baseline Flutter MVVM shell
- GitHub-ready ignore rules

Milestones 2 through 5 add FER2013 preparation, TensorFlow training/evaluation, TensorFlow Lite export, and Flutter camera integration.

## Requirements

- Python 3.11 for the AI pipeline
- Flutter stable with Dart SDK
- Android Studio or Xcode for mobile builds

The currently detected local virtual environment was created with Python 3.13. Recreate it with Python 3.11 before installing TensorFlow dependencies.

## Milestone Workflow

Do not move to the next milestone until the current one is verified and accepted.

1. Project setup
2. FER2013 preparation
3. Model training and evaluation
4. TensorFlow Lite export
5. Flutter camera integration
6. Face detection
7. TensorFlow Lite integration
8. Live emotion recognition
9. History and settings persistence
10. Performance, tests, release APK, and documentation

## Quick Start

```powershell
cd D:\EmotionAI\flutter
flutter pub get
flutter analyze
flutter test
```

For the AI workspace, install Python 3.11 and run:

```powershell
cd D:\EmotionAI\ai
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```
