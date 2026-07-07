"""Purpose: Compute classification metrics for trained emotion models."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import numpy as np
import tensorflow as tf
from sklearn.metrics import (
    ConfusionMatrixDisplay,
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
)


@dataclass(frozen=True)
class EvaluationResult:
    """Evaluation metrics and artifact paths for a trained model."""

    accuracy: float
    precision: float
    recall: float
    f1_score: float
    classification_report_text: str
    confusion_matrix_path: Path


def evaluate_predictions(
    true_labels: np.ndarray,
    predicted_probabilities: np.ndarray,
    class_names: tuple[str, ...],
    output_dir: Path,
) -> EvaluationResult:
    """Compute metrics and save a confusion matrix image."""
    if true_labels.size == 0:
        raise ValueError("Cannot evaluate an empty label array.")
    if predicted_probabilities.size == 0:
        raise ValueError("Cannot evaluate empty model predictions.")

    predicted_labels = np.argmax(predicted_probabilities, axis=1)
    output_dir.mkdir(parents=True, exist_ok=True)
    matrix_path = output_dir / "confusion_matrix.png"
    _save_confusion_matrix(true_labels, predicted_labels, class_names, matrix_path)

    return EvaluationResult(
        accuracy=accuracy_score(true_labels, predicted_labels),
        precision=precision_score(
            true_labels,
            predicted_labels,
            average="weighted",
            zero_division=0,
        ),
        recall=recall_score(
            true_labels,
            predicted_labels,
            average="weighted",
            zero_division=0,
        ),
        f1_score=f1_score(
            true_labels,
            predicted_labels,
            average="weighted",
            zero_division=0,
        ),
        classification_report_text=classification_report(
            true_labels,
            predicted_labels,
            target_names=list(class_names),
            zero_division=0,
        ),
        confusion_matrix_path=matrix_path,
    )


def collect_labels_and_predictions(
    model: tf.keras.Model,
    dataset: tf.data.Dataset,
) -> tuple[np.ndarray, np.ndarray]:
    """Run model inference over a dataset and collect labels and probabilities."""
    true_batches: list[np.ndarray] = []
    prediction_batches: list[np.ndarray] = []

    for images, labels in dataset:
        probabilities = model.predict(images, verbose=0)
        true_batches.append(np.argmax(labels.numpy(), axis=1))
        prediction_batches.append(probabilities)

    if not true_batches:
        return np.array([], dtype=np.int64), np.array([], dtype=np.float32)

    return np.concatenate(true_batches), np.concatenate(prediction_batches)


def _save_confusion_matrix(
    true_labels: np.ndarray,
    predicted_labels: np.ndarray,
    class_names: tuple[str, ...],
    output_path: Path,
) -> None:
    """Save a confusion matrix plot for model evaluation."""
    matrix = confusion_matrix(true_labels, predicted_labels)
    display = ConfusionMatrixDisplay(
        confusion_matrix=matrix,
        display_labels=list(class_names),
    )
    figure, axis = plt.subplots(figsize=(10, 10))
    display.plot(ax=axis, cmap="Blues", colorbar=False, xticks_rotation=45)
    figure.tight_layout()
    figure.savefig(output_path, dpi=160)
    plt.close(figure)
