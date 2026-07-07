"""Purpose: Command-line entry point for saved model evaluation."""

from __future__ import annotations

import argparse
from pathlib import Path

from evaluation.evaluator import evaluate_saved_model
from utils.config import load_project_config
from utils.logging import build_logger

LOGGER = build_logger(__name__)


def main() -> None:
    """Evaluate a saved TensorFlow model with configured test data."""
    parser = argparse.ArgumentParser(description="Evaluate an EmotionAI model.")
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
    model_path = (
        args.model
        or config.paths.model_dir / config.training.final_model_filename
    )
    result = evaluate_saved_model(config, model_path)
    LOGGER.info("Classification report:\n%s", result.classification_report_text)
    LOGGER.info("Confusion matrix: %s", result.confusion_matrix_path)


if __name__ == "__main__":
    main()
