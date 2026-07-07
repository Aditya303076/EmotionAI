"""Purpose: Validate TensorFlow Lite emotion model assets before mobile use."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import numpy as np
import tensorflow as tf

from utils.config import ProjectConfig


class TfliteValidationError(RuntimeError):
    """Raised when a TensorFlow Lite model fails validation checks."""


@dataclass(frozen=True)
class TfliteValidationResult:
    """Validation metadata for a TensorFlow Lite model."""

    input_shape: tuple[int, ...]
    output_shape: tuple[int, ...]
    predicted_index: int
    confidence: float


def validate_tflite_model(
    config: ProjectConfig,
    tflite_path: Path | None = None,
    labels_path: Path | None = None,
) -> TfliteValidationResult:
    """Validate TFLite input/output metadata and run one sample inference."""
    model_path = tflite_path or config.paths.export_dir / config.export.tflite_filename
    label_file_path = (
        labels_path
        or config.paths.export_dir / config.export.labels_filename
    )
    labels = load_labels(label_file_path)

    if not model_path.exists():
        raise TfliteValidationError(f"TFLite model does not exist: {model_path}")
    if len(labels) != len(config.data.classes):
        raise TfliteValidationError(
            f"Expected {len(config.data.classes)} labels but found {len(labels)}.",
        )

    interpreter = tf.lite.Interpreter(model_path=str(model_path))
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    if not input_details or not output_details:
        raise TfliteValidationError("TFLite model has missing input or output tensors.")

    input_shape = tuple(int(value) for value in input_details[0]["shape"])
    expected_input_shape = (
        1,
        config.data.image_height,
        config.data.image_width,
        config.data.channels,
    )
    if input_shape != expected_input_shape:
        raise TfliteValidationError(
            f"Expected input shape {expected_input_shape} but found {input_shape}.",
        )

    sample = np.zeros(input_shape, dtype=np.float32)
    interpreter.set_tensor(input_details[0]["index"], sample)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]["index"])
    output_shape = tuple(int(value) for value in output.shape)
    if output_shape[-1] != len(labels):
        raise TfliteValidationError(
            f"Expected {len(labels)} output scores but found {output_shape[-1]}.",
        )

    predicted_index = int(np.argmax(output[0]))
    confidence = float(output[0][predicted_index])
    return TfliteValidationResult(
        input_shape=input_shape,
        output_shape=output_shape,
        predicted_index=predicted_index,
        confidence=confidence,
    )


def load_labels(labels_path: Path) -> tuple[str, ...]:
    """Load and validate a TensorFlow Lite labels text file."""
    if not labels_path.exists():
        raise TfliteValidationError(f"Labels file does not exist: {labels_path}")
    labels = tuple(
        line.strip()
        for line in labels_path.read_text(encoding="utf-8").splitlines()
        if line.strip()
    )
    if not labels:
        raise TfliteValidationError("Labels file is empty.")
    return labels
