"""Purpose: Validate and transform FER2013 CSV rows into class folders."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import pandas as pd

from preprocessing.image_ops import parse_fer2013_pixels, save_grayscale_image
from utils.config import ProjectConfig
from utils.logging import build_logger

LOGGER = build_logger(__name__)

FER2013_LABELS: dict[int, str] = {
    0: "Angry",
    1: "Disgust",
    2: "Fear",
    3: "Happy",
    4: "Sad",
    5: "Surprise",
    6: "Neutral",
}

USAGE_TO_SPLIT: dict[str, str] = {
    "Training": "train",
    "PublicTest": "validation",
    "PrivateTest": "test",
}

REQUIRED_COLUMNS = frozenset({"emotion", "pixels", "Usage"})


class Fer2013Error(ValueError):
    """Raised when FER2013 input data is invalid."""


@dataclass(frozen=True)
class PreparedDatasetSummary:
    """Summary of records exported from FER2013."""

    train_count: int
    validation_count: int
    test_count: int
    skipped_count: int


def prepare_fer2013_dataset(config: ProjectConfig) -> PreparedDatasetSummary:
    """Prepare FER2013 CSV data into train, validation, and test image folders."""
    csv_path = config.paths.raw_dataset_dir / config.data.fer2013_csv_name
    if not csv_path.exists():
        raise Fer2013Error(
            "FER2013 CSV was not found. Place fer2013.csv in "
            f"{config.paths.raw_dataset_dir} before preparing the dataset.",
        )

    frame = pd.read_csv(csv_path)
    validate_fer2013_frame(frame)
    _create_class_directories(config)

    counts = {"train": 0, "validation": 0, "test": 0}
    skipped_count = 0

    for row_index, row in frame.iterrows():
        try:
            split_name = usage_to_split(str(row["Usage"]), config)
            emotion_name = emotion_id_to_name(int(row["emotion"]), config)
            output_path = _build_image_path(
                config=config,
                split_name=split_name,
                emotion_name=emotion_name,
                row_index=int(row_index),
            )

            if output_path.exists() and not config.preprocessing.overwrite_existing:
                skipped_count += 1
                continue

            image = parse_fer2013_pixels(
                pixels=str(row["pixels"]),
                image_height=config.data.image_height,
                image_width=config.data.image_width,
            )
            save_grayscale_image(image, output_path)
            counts[split_name] += 1
        except (Fer2013Error, ValueError) as error:
            skipped_count += 1
            LOGGER.warning("Skipping row %s: %s", row_index, error)

    return PreparedDatasetSummary(
        train_count=counts["train"],
        validation_count=counts["validation"],
        test_count=counts["test"],
        skipped_count=skipped_count,
    )


def validate_fer2013_frame(frame: pd.DataFrame) -> None:
    """Validate that a DataFrame has the expected FER2013 schema."""
    missing_columns = REQUIRED_COLUMNS.difference(frame.columns)
    if missing_columns:
        raise Fer2013Error(
            f"FER2013 CSV is missing required columns: {sorted(missing_columns)}",
        )
    if frame.empty:
        raise Fer2013Error("FER2013 CSV does not contain any rows.")


def emotion_id_to_name(emotion_id: int, config: ProjectConfig) -> str:
    """Map a FER2013 numeric emotion ID to a configured class name."""
    try:
        emotion_name = FER2013_LABELS[emotion_id]
    except KeyError as error:
        raise Fer2013Error(f"Unsupported FER2013 emotion ID: {emotion_id}") from error

    if emotion_name not in config.data.classes:
        raise Fer2013Error(f"Configured classes do not include {emotion_name}.")
    return emotion_name


def usage_to_split(usage: str, config: ProjectConfig) -> str:
    """Map a FER2013 Usage value to a local dataset split name."""
    usage_mapping = {
        "Training": "train",
        config.data.validation_usage_name: "validation",
        config.data.test_usage_name: "test",
    }
    try:
        return usage_mapping[usage]
    except KeyError as error:
        raise Fer2013Error(f"Unsupported FER2013 Usage value: {usage}") from error


def _create_class_directories(config: ProjectConfig) -> None:
    """Create split and class directories required by image loaders."""
    for split_dir in (
        config.paths.train_dir,
        config.paths.validation_dir,
        config.paths.test_dir,
    ):
        for class_name in config.data.classes:
            (split_dir / class_name).mkdir(parents=True, exist_ok=True)


def _build_image_path(
    config: ProjectConfig,
    split_name: str,
    emotion_name: str,
    row_index: int,
) -> Path:
    """Build a deterministic output path for one prepared FER2013 image."""
    split_directories = {
        "train": config.paths.train_dir,
        "validation": config.paths.validation_dir,
        "test": config.paths.test_dir,
    }
    filename = f"{row_index:07d}{config.preprocessing.output_image_extension}"
    return split_directories[split_name] / emotion_name / filename

