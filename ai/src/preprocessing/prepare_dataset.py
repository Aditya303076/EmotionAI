"""Purpose: Command-line entry point for preparing FER2013 image folders."""

from __future__ import annotations

import argparse
from pathlib import Path

from preprocessing.fer2013 import prepare_fer2013_dataset
from utils.config import load_project_config
from utils.logging import build_logger

LOGGER = build_logger(__name__)


def main() -> None:
    """Prepare FER2013 CSV data into model-ready image folders."""
    parser = argparse.ArgumentParser(description="Prepare FER2013 image folders.")
    parser.add_argument(
        "--config",
        type=Path,
        default=Path("configs/project.yaml"),
        help="Path to the project YAML configuration.",
    )
    args = parser.parse_args()

    config = load_project_config(args.config)
    summary = prepare_fer2013_dataset(config)
    LOGGER.info(
        "Prepared FER2013 dataset. train=%s validation=%s test=%s skipped=%s",
        summary.train_count,
        summary.validation_count,
        summary.test_count,
        summary.skipped_count,
    )


if __name__ == "__main__":
    main()

