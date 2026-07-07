# Milestone 3: TensorFlow Model Training and Evaluation

<!-- Purpose: Documents model architecture, training commands, evaluation, and verification. -->

## Objective

Build a custom TensorFlow emotion recognition model, train it on prepared FER2013 data, and evaluate it with accuracy, precision, recall, F1-score, and a confusion matrix.

## Architecture

- `training/model.py` builds and compiles a compact CNN for 48 by 48 grayscale faces.
- `training/callbacks.py` provides checkpointing, early stopping, TensorBoard, and learning-rate scheduling.
- `training/trainer.py` orchestrates dataset loading, model fitting, and final model persistence.
- `training/train_model.py` exposes training as a CLI command.
- `evaluation/metrics.py` computes classification metrics and saves a confusion matrix image.
- `evaluation/evaluator.py` loads a saved model and evaluates it on the test split.
- `evaluation/evaluate_model.py` exposes evaluation as a CLI command.

## Files Created

- `ai/src/training/model.py`
- `ai/src/training/callbacks.py`
- `ai/src/training/trainer.py`
- `ai/src/training/train_model.py`
- `ai/src/evaluation/metrics.py`
- `ai/src/evaluation/evaluator.py`
- `ai/src/evaluation/evaluate_model.py`
- `ai/tests/test_model.py`
- `ai/tests/test_metrics.py`
- `ai/tests/test_callbacks.py`

## Commands

```powershell
cd D:\EmotionAI\ai
$env:PYTHONPATH='src'
python -m preprocessing.prepare_dataset
python -m training.train_model
python -m evaluation.evaluate_model
```

## Expected Output

- `ai/models/best_emotion_model.keras`
- `ai/models/final_emotion_model.keras`
- `ai/models/confusion_matrix.png`
- TensorBoard logs under `ai/logs/tensorboard/EmotionCompactCNN`

## Testing Procedure

```powershell
cd D:\EmotionAI\ai
$env:PYTHONPATH='src'
python -m unittest discover -s tests
python -m ruff check src tests
```

## Common Errors and Fixes

- `Found 0 files belonging to 7 classes`: run Milestone 2 dataset preparation first.
- `TensorFlow install fails`: recreate the virtual environment with Python 3.11.
- `No module named training`: set `PYTHONPATH=src` from the `ai` directory.
- Slow training on CPU is expected; use early stopping and monitor TensorBoard.

