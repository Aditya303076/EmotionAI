"""Purpose: Build optimized TensorFlow datasets for FER2013 image folders."""

from __future__ import annotations

from dataclasses import dataclass

import tensorflow as tf

from training.augmentation import build_augmentation_model
from utils.config import ProjectConfig


@dataclass(frozen=True)
class EmotionDatasets:
    """Container for train, validation, and test TensorFlow datasets."""

    train: tf.data.Dataset
    validation: tf.data.Dataset
    test: tf.data.Dataset
    class_names: tuple[str, ...]


def build_emotion_datasets(config: ProjectConfig) -> EmotionDatasets:
    """Create cached and prefetched TensorFlow datasets for training."""
    image_size = (config.data.image_height, config.data.image_width)

    train = _load_split(config, config.paths.train_dir, image_size, shuffle=True)
    validation = _load_split(
        config,
        config.paths.validation_dir,
        image_size,
        shuffle=False,
    )
    test = _load_split(config, config.paths.test_dir, image_size, shuffle=False)

    augmentation = build_augmentation_model(config.augmentation)
    train = train.map(
        lambda images, labels: (augmentation(images, training=True), labels),
        num_parallel_calls=tf.data.AUTOTUNE,
    )

    return EmotionDatasets(
        train=_optimize_dataset(train),
        validation=_optimize_dataset(validation),
        test=_optimize_dataset(test),
        class_names=config.data.classes,
    )


def _load_split(
    config: ProjectConfig,
    directory: object,
    image_size: tuple[int, int],
    shuffle: bool,
) -> tf.data.Dataset:
    """Load one directory split as a normalized TensorFlow dataset."""
    dataset = tf.keras.utils.image_dataset_from_directory(
        directory,
        labels="inferred",
        label_mode="categorical",
        class_names=list(config.data.classes),
        color_mode="grayscale",
        batch_size=config.training.batch_size,
        image_size=image_size,
        shuffle=shuffle,
        seed=config.random_seed,
    )
    return dataset.map(_normalize_batch, num_parallel_calls=tf.data.AUTOTUNE)


def _normalize_batch(
    images: tf.Tensor,
    labels: tf.Tensor,
) -> tuple[tf.Tensor, tf.Tensor]:
    """Normalize image batches to float32 values between zero and one."""
    return tf.cast(images, tf.float32) / 255.0, labels


def _optimize_dataset(dataset: tf.data.Dataset) -> tf.data.Dataset:
    """Apply cache and prefetch optimizations to a TensorFlow dataset."""
    return dataset.cache().prefetch(tf.data.AUTOTUNE)

