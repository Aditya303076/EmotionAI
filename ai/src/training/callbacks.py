"""Purpose: Build TensorFlow callbacks for robust model training."""

from __future__ import annotations

from pathlib import Path

import tensorflow as tf

from utils.config import ProjectConfig


def build_training_callbacks(
    config: ProjectConfig,
) -> list[tf.keras.callbacks.Callback]:
    """Create early stopping, checkpoint, TensorBoard, and LR callbacks."""
    config.paths.model_dir.mkdir(parents=True, exist_ok=True)
    config.training.tensorboard_log_dir.mkdir(parents=True, exist_ok=True)

    checkpoint_path = config.paths.model_dir / config.training.checkpoint_filename
    return [
        tf.keras.callbacks.ModelCheckpoint(
            filepath=str(checkpoint_path),
            monitor="val_accuracy",
            mode="max",
            save_best_only=True,
            save_weights_only=False,
            verbose=1,
        ),
        tf.keras.callbacks.EarlyStopping(
            monitor="val_accuracy",
            mode="max",
            patience=config.training.early_stopping_patience,
            restore_best_weights=True,
            verbose=1,
        ),
        tf.keras.callbacks.ReduceLROnPlateau(
            monitor="val_loss",
            factor=config.training.reduce_lr_factor,
            patience=config.training.reduce_lr_patience,
            min_lr=config.training.minimum_learning_rate,
            verbose=1,
        ),
        tf.keras.callbacks.TensorBoard(
            log_dir=str(_build_tensorboard_run_dir(config)),
            histogram_freq=1,
        ),
    ]


def _build_tensorboard_run_dir(config: ProjectConfig) -> Path:
    """Build a stable TensorBoard log directory for the configured model."""
    return config.training.tensorboard_log_dir / config.model.name
