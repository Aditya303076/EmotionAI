"""Purpose: Load and validate project configuration for the AI pipeline."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any

import yaml


class ConfigError(ValueError):
    """Raised when the project configuration is missing or invalid."""


@dataclass(frozen=True)
class PathConfig:
    """Resolved filesystem paths used by the AI pipeline."""

    project_root: Path
    raw_dataset_dir: Path
    processed_dataset_dir: Path
    train_dir: Path
    validation_dir: Path
    test_dir: Path
    model_dir: Path
    export_dir: Path


@dataclass(frozen=True)
class DataConfig:
    """Dataset-specific configuration values."""

    image_height: int
    image_width: int
    channels: int
    classes: tuple[str, ...]
    fer2013_csv_name: str
    validation_usage_name: str
    test_usage_name: str


@dataclass(frozen=True)
class TrainingConfig:
    """Training defaults shared by data loaders and model training."""

    batch_size: int
    epochs: int
    early_stopping_patience: int
    learning_rate: float
    reduce_lr_patience: int
    reduce_lr_factor: float
    minimum_learning_rate: float
    checkpoint_filename: str
    final_model_filename: str
    tensorboard_log_dir: Path


@dataclass(frozen=True)
class ModelConfig:
    """Neural network architecture configuration values."""

    name: str
    dropout_rate: float
    l2_regularization: float
    dense_units: int


@dataclass(frozen=True)
class ExportConfig:
    """TensorFlow Lite export configuration values."""

    tflite_filename: str
    labels_filename: str
    quantize_float16: bool
    flutter_asset_model_dir: Path


@dataclass(frozen=True)
class PreprocessingConfig:
    """Image preprocessing settings for FER2013 export."""

    normalize_min: float
    normalize_max: float
    output_image_extension: str
    overwrite_existing: bool


@dataclass(frozen=True)
class AugmentationConfig:
    """Data augmentation settings for TensorFlow training datasets."""

    rotation_factor: float
    translation_factor: float
    zoom_factor: float
    contrast_factor: float
    horizontal_flip: bool


@dataclass(frozen=True)
class ProjectConfig:
    """Typed configuration object for the complete AI workspace."""

    name: str
    random_seed: int
    paths: PathConfig
    data: DataConfig
    training: TrainingConfig
    model: ModelConfig
    export: ExportConfig
    preprocessing: PreprocessingConfig
    augmentation: AugmentationConfig


def load_project_config(config_path: Path) -> ProjectConfig:
    """Load, validate, and resolve a YAML project configuration file."""
    if not config_path.exists():
        raise ConfigError(f"Configuration file does not exist: {config_path}")

    with config_path.open("r", encoding="utf-8") as config_file:
        raw_config = yaml.safe_load(config_file) or {}

    project_root = config_path.resolve().parents[1]
    return _parse_project_config(raw_config, project_root)


def _parse_project_config(
    raw_config: dict[str, Any],
    project_root: Path,
) -> ProjectConfig:
    """Parse raw configuration dictionaries into typed dataclasses."""
    project = _required_mapping(raw_config, "project")
    paths = _required_mapping(raw_config, "paths")
    data = _required_mapping(raw_config, "data")
    training = _required_mapping(raw_config, "training")
    model = _required_mapping(raw_config, "model")
    export = _required_mapping(raw_config, "export")
    preprocessing = _required_mapping(raw_config, "preprocessing")
    augmentation = _required_mapping(raw_config, "augmentation")

    return ProjectConfig(
        name=_required_str(project, "name"),
        random_seed=_required_int(project, "random_seed"),
        paths=PathConfig(
            project_root=project_root,
            raw_dataset_dir=_resolve_path(project_root, paths, "raw_dataset_dir"),
            processed_dataset_dir=_resolve_path(
                project_root,
                paths,
                "processed_dataset_dir",
            ),
            train_dir=_resolve_path(project_root, paths, "train_dir"),
            validation_dir=_resolve_path(project_root, paths, "validation_dir"),
            test_dir=_resolve_path(project_root, paths, "test_dir"),
            model_dir=_resolve_path(project_root, paths, "model_dir"),
            export_dir=_resolve_path(project_root, paths, "export_dir"),
        ),
        data=DataConfig(
            image_height=_required_int(data, "image_height"),
            image_width=_required_int(data, "image_width"),
            channels=_required_int(data, "channels"),
            classes=tuple(_required_list(data, "classes")),
            fer2013_csv_name=_required_str(data, "fer2013_csv_name"),
            validation_usage_name=_required_str(data, "validation_usage_name"),
            test_usage_name=_required_str(data, "test_usage_name"),
        ),
        training=TrainingConfig(
            batch_size=_required_int(training, "batch_size"),
            epochs=_required_int(training, "epochs"),
            early_stopping_patience=_required_int(
                training,
                "early_stopping_patience",
            ),
            learning_rate=float(_required_number(training, "learning_rate")),
            reduce_lr_patience=_required_int(training, "reduce_lr_patience"),
            reduce_lr_factor=float(_required_number(training, "reduce_lr_factor")),
            minimum_learning_rate=float(
                _required_number(training, "minimum_learning_rate"),
            ),
            checkpoint_filename=_required_str(training, "checkpoint_filename"),
            final_model_filename=_required_str(training, "final_model_filename"),
            tensorboard_log_dir=_resolve_path(
                project_root,
                training,
                "tensorboard_log_dir",
            ),
        ),
        model=ModelConfig(
            name=_required_str(model, "name"),
            dropout_rate=float(_required_number(model, "dropout_rate")),
            l2_regularization=float(_required_number(model, "l2_regularization")),
            dense_units=_required_int(model, "dense_units"),
        ),
        export=ExportConfig(
            tflite_filename=_required_str(export, "tflite_filename"),
            labels_filename=_required_str(export, "labels_filename"),
            quantize_float16=_required_bool(export, "quantize_float16"),
            flutter_asset_model_dir=_resolve_path(
                project_root,
                export,
                "flutter_asset_model_dir",
            ),
        ),
        preprocessing=PreprocessingConfig(
            normalize_min=float(_required_number(preprocessing, "normalize_min")),
            normalize_max=float(_required_number(preprocessing, "normalize_max")),
            output_image_extension=_required_str(
                preprocessing,
                "output_image_extension",
            ),
            overwrite_existing=bool(
                _required_bool(preprocessing, "overwrite_existing"),
            ),
        ),
        augmentation=AugmentationConfig(
            rotation_factor=float(_required_number(augmentation, "rotation_factor")),
            translation_factor=float(
                _required_number(augmentation, "translation_factor"),
            ),
            zoom_factor=float(_required_number(augmentation, "zoom_factor")),
            contrast_factor=float(_required_number(augmentation, "contrast_factor")),
            horizontal_flip=bool(_required_bool(augmentation, "horizontal_flip")),
        ),
    )


def _required_mapping(config: dict[str, Any], key: str) -> dict[str, Any]:
    """Return a required nested mapping from a configuration dictionary."""
    value = config.get(key)
    if not isinstance(value, dict):
        raise ConfigError(f"Missing or invalid mapping: {key}")
    return value


def _required_str(config: dict[str, Any], key: str) -> str:
    """Return a required non-empty string configuration value."""
    value = config.get(key)
    if not isinstance(value, str) or not value.strip():
        raise ConfigError(f"Missing or invalid string: {key}")
    return value


def _required_int(config: dict[str, Any], key: str) -> int:
    """Return a required integer configuration value."""
    value = config.get(key)
    if not isinstance(value, int):
        raise ConfigError(f"Missing or invalid integer: {key}")
    return value


def _required_number(config: dict[str, Any], key: str) -> float | int:
    """Return a required numeric configuration value."""
    value = config.get(key)
    if not isinstance(value, int | float):
        raise ConfigError(f"Missing or invalid number: {key}")
    return value


def _required_bool(config: dict[str, Any], key: str) -> bool:
    """Return a required boolean configuration value."""
    value = config.get(key)
    if not isinstance(value, bool):
        raise ConfigError(f"Missing or invalid boolean: {key}")
    return value


def _required_list(config: dict[str, Any], key: str) -> list[str]:
    """Return a required non-empty string list configuration value."""
    value = config.get(key)
    if not isinstance(value, list) or not value:
        raise ConfigError(f"Missing or invalid list: {key}")
    if any(not isinstance(item, str) or not item.strip() for item in value):
        raise ConfigError(f"List contains invalid values: {key}")
    return value


def _resolve_path(project_root: Path, config: dict[str, Any], key: str) -> Path:
    """Resolve a required relative path against the AI project root."""
    raw_path = _required_str(config, key)
    path = Path(raw_path)
    if path.is_absolute():
        raise ConfigError(f"Path must be relative to the AI root: {key}")
    return project_root / path
