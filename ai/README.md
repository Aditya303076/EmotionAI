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

Milestone 2 will add the FER2013 dataset preparation modules and tests.

