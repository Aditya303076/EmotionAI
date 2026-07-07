# EmotionAI AI Workspace

<!-- Purpose: Documents the Python-side project setup and validation commands. -->

This workspace contains the FER2013 preprocessing, TensorFlow training, evaluation, inference, and TensorFlow Lite export code.

## Setup

Use Python 3.11.

```powershell
cd D:\EmotionAI\ai
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

## Validation

```powershell
python -m pytest
python -m ruff check src tests
```

## FER2013 Preparation

Download FER2013 from your licensed source, then place `fer2013.csv` or a zip archive containing it under `dataset/raw`.

```powershell
python -m preprocessing.download_dataset --source dataset\raw\fer2013.zip
python -m preprocessing.prepare_dataset
```

The preparation command writes class folders under `dataset/train`, `dataset/validation`, and `dataset/test`.

## Model Training and Evaluation

After the dataset is prepared, run:

```powershell
python -m training.train_model
python -m evaluation.evaluate_model
```

Training writes `.keras` models to `models` and TensorBoard logs to `logs/tensorboard`.

## TensorFlow Lite Export

After training produces `models/final_emotion_model.keras`, run:

```powershell
python -m inference.export_tflite
```

The command writes TensorFlow Lite assets to `exports` and copies them into `flutter/assets/model`.
