# Milestone 4: TensorFlow Lite Export

<!-- Purpose: Documents TensorFlow Lite conversion, validation, and mobile asset copy. -->

## Objective

Export the trained Keras emotion model to TensorFlow Lite, validate interpreter input and output tensors, save `labels.txt`, and copy mobile-ready assets into the Flutter app.

## Architecture

- `inference/tflite_exporter.py` loads a `.keras` model, converts it to `.tflite`, writes labels, and copies assets.
- `inference/tflite_validator.py` loads the `.tflite` model with the TensorFlow Lite interpreter and runs one sample inference.
- `inference/export_tflite.py` exposes export and validation through a CLI command.

## Files Created

- `ai/src/inference/tflite_exporter.py`
- `ai/src/inference/tflite_validator.py`
- `ai/src/inference/export_tflite.py`
- `ai/tests/test_tflite_exporter.py`

## Commands

```powershell
cd D:\EmotionAI\ai
$env:PYTHONPATH='src'
python -m inference.export_tflite
```

## Expected Output

- `ai/exports/emotion.tflite`
- `ai/exports/labels.txt`
- `flutter/assets/model/emotion.tflite`
- `flutter/assets/model/labels.txt`

## Testing Procedure

```powershell
cd D:\EmotionAI\ai
$env:PYTHONPATH='src'
python -m unittest discover -s tests
python -m ruff check src tests
```

## Common Errors and Fixes

- `Model file does not exist`: run Milestone 3 training first or pass `--model`.
- `Expected input shape`: confirm the trained model uses `(48, 48, 1)` input.
- `Labels file is empty`: verify configured classes in `configs/project.yaml`.

