# Milestone 1: Project Setup

<!-- Purpose: Records the objective, architecture, files, commands, and verification for Milestone 1. -->

## Objective

Create a clean repository structure for an offline emotion recognition product with separate AI and Flutter workspaces.

## Architecture

The repository is split into:

- `ai/`: Python 3.11 TensorFlow workspace for dataset preparation, training, evaluation, and TensorFlow Lite export.
- `flutter/`: Flutter MVVM mobile app workspace for camera, face detection, inference, history, and settings.
- `docs/`: milestone documentation.

The Flutter app starts with Clean Architecture folders and a small MVVM app shell. Later milestones will add real camera, ML Kit, TensorFlow Lite, storage, and performance code.

## Commands

```powershell
cd D:\EmotionAI\flutter
flutter pub get
flutter analyze
flutter test
```

```powershell
cd D:\EmotionAI\ai
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

## Expected Output

- Flutter dependency resolution succeeds.
- Flutter analyzer reports no issues.
- Flutter widget tests pass.
- Python 3.11 environment can install AI dependencies.

## Common Errors and Fixes

- `python is not recognized`: install Python 3.11 and enable PATH, or use the `py -3.11` launcher.
- `TensorFlow install fails`: verify the active interpreter is Python 3.11, not Python 3.13.
- `flutter command hangs`: run `flutter doctor -v` once in a normal terminal so the SDK can initialize its cache.

