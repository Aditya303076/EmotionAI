"""Purpose: Orchestrate TensorFlow model training for prepared FER2013 data."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import tensorflow as tf

from training.callbacks import build_training_callbacks
from training.data_loader import EmotionDatasets, build_emotion_datasets
from training.model import build_emotion_model
from utils.config import ProjectConfig
from utils.logging import build_logger

LOGGER = build_logger(__name__)


@dataclass(frozen=True)
class TrainingResult:
    """Result metadata produced after model training finishes."""

    model_path: Path
    history: tf.keras.callbacks.History


def train_emotion_model(config: ProjectConfig) -> TrainingResult:
    """Train and save an emotion recognition model from prepared datasets."""
    datasets = build_emotion_datasets(config)
    model = build_emotion_model(config)
    return fit_emotion_model(model=model, datasets=datasets, config=config)


def fit_emotion_model(
    model: tf.keras.Model,
    datasets: EmotionDatasets,
    config: ProjectConfig,
) -> TrainingResult:
    """Fit a compiled emotion model and persist the final model artifact."""
    callbacks = build_training_callbacks(config)
    history = model.fit(
        datasets.train,
        validation_data=datasets.validation,
        epochs=config.training.epochs,
        callbacks=callbacks,
    )

    output_path = config.paths.model_dir / config.training.final_model_filename
    config.paths.model_dir.mkdir(parents=True, exist_ok=True)
    model.save(output_path)
    LOGGER.info("Saved final model to %s", output_path)

    return TrainingResult(model_path=output_path, history=history)

