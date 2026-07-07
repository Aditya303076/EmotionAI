"""Purpose: Evaluate saved TensorFlow models on prepared FER2013 test data."""

from __future__ import annotations

from pathlib import Path

import tensorflow as tf

from evaluation.metrics import (
    EvaluationResult,
    collect_labels_and_predictions,
    evaluate_predictions,
)
from training.data_loader import build_emotion_datasets
from utils.config import ProjectConfig
from utils.logging import build_logger

LOGGER = build_logger(__name__)


def evaluate_saved_model(config: ProjectConfig, model_path: Path) -> EvaluationResult:
    """Load a saved model and evaluate it against the configured test split."""
    if not model_path.exists():
        raise FileNotFoundError(f"Model file does not exist: {model_path}")

    datasets = build_emotion_datasets(config)
    model = tf.keras.models.load_model(model_path)
    true_labels, probabilities = collect_labels_and_predictions(model, datasets.test)
    result = evaluate_predictions(
        true_labels=true_labels,
        predicted_probabilities=probabilities,
        class_names=datasets.class_names,
        output_dir=config.paths.model_dir,
    )
    LOGGER.info("Accuracy: %.4f", result.accuracy)
    LOGGER.info("Precision: %.4f", result.precision)
    LOGGER.info("Recall: %.4f", result.recall)
    LOGGER.info("F1-score: %.4f", result.f1_score)
    return result

