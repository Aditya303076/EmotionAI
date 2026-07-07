"""Purpose: Export trained Keras emotion models to TensorFlow Lite assets."""

from __future__ import annotations

import shutil
from dataclasses import dataclass
from pathlib import Path

import tensorflow as tf

from utils.config import ProjectConfig
from utils.logging import build_logger

LOGGER = build_logger(__name__)


class TfliteExportError(RuntimeError):
    """Raised when TensorFlow Lite export cannot complete safely."""


@dataclass(frozen=True)
class TfliteExportResult:
    """Paths produced by a successful TensorFlow Lite export."""

    tflite_path: Path
    labels_path: Path
    flutter_tflite_path: Path
    flutter_labels_path: Path


def export_saved_model_to_tflite(
    config: ProjectConfig,
    model_path: Path | None = None,
) -> TfliteExportResult:
    """Convert a saved Keras model to TensorFlow Lite and copy mobile assets."""
    source_model_path = (
        model_path or config.paths.model_dir / config.training.final_model_filename
    )
    if not source_model_path.exists():
        raise TfliteExportError(f"Model file does not exist: {source_model_path}")

    model = tf.keras.models.load_model(source_model_path)
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    if config.export.quantize_float16:
        converter.target_spec.supported_types = [tf.float16]

    try:
        tflite_model = converter.convert()
    except Exception as error:
        message = "Failed to convert model to TensorFlow Lite."
        raise TfliteExportError(message) from error

    config.paths.export_dir.mkdir(parents=True, exist_ok=True)
    tflite_path = config.paths.export_dir / config.export.tflite_filename
    labels_path = config.paths.export_dir / config.export.labels_filename
    tflite_path.write_bytes(tflite_model)
    write_labels_file(labels_path, config.data.classes)

    flutter_tflite_path, flutter_labels_path = copy_assets_to_flutter(config)
    LOGGER.info("Exported TensorFlow Lite model to %s", tflite_path)
    return TfliteExportResult(
        tflite_path=tflite_path,
        labels_path=labels_path,
        flutter_tflite_path=flutter_tflite_path,
        flutter_labels_path=flutter_labels_path,
    )


def write_labels_file(labels_path: Path, class_names: tuple[str, ...]) -> None:
    """Write emotion labels in model output order."""
    if not class_names:
        raise TfliteExportError("Cannot write an empty labels file.")
    labels_path.parent.mkdir(parents=True, exist_ok=True)
    labels_path.write_text("\n".join(class_names) + "\n", encoding="utf-8")


def copy_assets_to_flutter(config: ProjectConfig) -> tuple[Path, Path]:
    """Copy exported TensorFlow Lite assets into Flutter's asset directory."""
    source_tflite_path = config.paths.export_dir / config.export.tflite_filename
    source_labels_path = config.paths.export_dir / config.export.labels_filename
    if not source_tflite_path.exists() or not source_labels_path.exists():
        raise TfliteExportError("TFLite model and labels must exist before copying.")

    config.export.flutter_asset_model_dir.mkdir(parents=True, exist_ok=True)
    target_tflite_path = (
        config.export.flutter_asset_model_dir / config.export.tflite_filename
    )
    target_labels_path = (
        config.export.flutter_asset_model_dir / config.export.labels_filename
    )
    shutil.copy2(source_tflite_path, target_tflite_path)
    shutil.copy2(source_labels_path, target_labels_path)
    return target_tflite_path, target_labels_path
