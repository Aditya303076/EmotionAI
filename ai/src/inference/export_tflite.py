"""Purpose: Command-line entry point for TensorFlow Lite export."""

from __future__ import annotations

import argparse
from pathlib import Path

from inference.tflite_exporter import export_saved_model_to_tflite
from inference.tflite_validator import validate_tflite_model
from utils.config import load_project_config
from utils.logging import build_logger

LOGGER = build_logger(__name__)


def main() -> None:
    """Export a trained model to TFLite and validate the exported artifact."""
    parser = argparse.ArgumentParser(description="Export EmotionAI model to TFLite.")
    parser.add_argument(
        "--config",
        type=Path,
        default=Path("configs/project.yaml"),
        help="Path to the project YAML configuration.",
    )
    parser.add_argument(
        "--model",
        type=Path,
        default=None,
        help="Path to a saved .keras model. Defaults to configured final model.",
    )
    args = parser.parse_args()

    config = load_project_config(args.config)
    export_result = export_saved_model_to_tflite(config=config, model_path=args.model)
    validation_result = validate_tflite_model(
        config=config,
        tflite_path=export_result.tflite_path,
        labels_path=export_result.labels_path,
    )
    LOGGER.info(
        "Validated TFLite model. input=%s output=%s confidence=%.4f",
        validation_result.input_shape,
        validation_result.output_shape,
        validation_result.confidence,
    )


if __name__ == "__main__":
    main()

