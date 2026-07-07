# Milestone 2: FER2013 Preparation

<!-- Purpose: Documents dataset acquisition, preprocessing, augmentation, and loaders. -->

## Objective

Prepare FER2013 for model training by acquiring `fer2013.csv`, validating its schema, exporting image folders, configuring augmentation, and providing TensorFlow data loaders.

## Architecture

- `utils/config.py` loads typed YAML configuration.
- `preprocessing/download_dataset.py` copies or extracts `fer2013.csv` into `dataset/raw`.
- `preprocessing/fer2013.py` validates FER2013 rows and writes class-folder image splits.
- `preprocessing/image_ops.py` parses pixel strings and writes grayscale images.
- `training/augmentation.py` builds Keras augmentation layers.
- `training/data_loader.py` builds cached and prefetched TensorFlow datasets.

## Files Created

- `ai/src/utils/config.py`
- `ai/src/utils/logging.py`
- `ai/src/preprocessing/image_ops.py`
- `ai/src/preprocessing/fer2013.py`
- `ai/src/preprocessing/download_dataset.py`
- `ai/src/preprocessing/prepare_dataset.py`
- `ai/src/training/augmentation.py`
- `ai/src/training/data_loader.py`
- `ai/tests/test_config.py`
- `ai/tests/test_image_ops.py`
- `ai/tests/test_fer2013.py`
- `ai/tests/test_download_dataset.py`

## Commands

```powershell
cd D:\EmotionAI\ai
$env:PYTHONPATH='src'
python -m preprocessing.download_dataset --source dataset\raw\fer2013.zip
python -m preprocessing.prepare_dataset
python -m unittest discover -s tests
```

## Expected Output

- `dataset/raw/fer2013.csv` exists.
- `dataset/train`, `dataset/validation`, and `dataset/test` contain class folders.
- Class folders contain `.png` images exported from FER2013 pixel rows.
- Unit tests pass.

## Common Errors and Fixes

- `FER2013 CSV was not found`: place `fer2013.csv` in `dataset/raw` or run `download_dataset` with `--source`.
- `Archive does not contain fer2013.csv`: verify the downloaded archive is the FER2013 CSV archive.
- `No module named preprocessing`: set `PYTHONPATH=src` or run commands from `D:\EmotionAI\ai`.
- `TensorFlow install fails`: use Python 3.11, not Python 3.12 or 3.13.

