"""Purpose: Command-line entry point for model training."""

from __future__ import annotations

import argparse
from pathlib import Path

from training.trainer import train_emotion_model
from utils.config import load_project_config
from utils.logging import build_logger

LOGGER = build_logger(__name__)


def main() -> None:
    """Train the configured emotion recognition model from prepared data."""
    parser = argparse.ArgumentParser(description="Train the EmotionAI model.")
    parser.add_argument(
        "--config",
        type=Path,
        default=Path("configs/project.yaml"),
        help="Path to the project YAML configuration.",
    )
    args = parser.parse_args()

    config = load_project_config(args.config)
    result = train_emotion_model(config)
    LOGGER.info("Training finished. Final model: %s", result.model_path)


if __name__ == "__main__":
    main()

