"""Purpose: Build TensorFlow data augmentation pipelines for emotion training."""

from __future__ import annotations

import tensorflow as tf

from utils.config import AugmentationConfig


def build_augmentation_model(config: AugmentationConfig) -> tf.keras.Sequential:
    """Create a Keras augmentation model from configured transform settings."""
    layers: list[tf.keras.layers.Layer] = []
    if config.horizontal_flip:
        layers.append(tf.keras.layers.RandomFlip("horizontal"))
    if config.rotation_factor > 0:
        layers.append(tf.keras.layers.RandomRotation(config.rotation_factor))
    if config.translation_factor > 0:
        layers.append(
            tf.keras.layers.RandomTranslation(
                height_factor=config.translation_factor,
                width_factor=config.translation_factor,
            ),
        )
    if config.zoom_factor > 0:
        layers.append(tf.keras.layers.RandomZoom(config.zoom_factor))
    if config.contrast_factor > 0:
        layers.append(tf.keras.layers.RandomContrast(config.contrast_factor))

    return tf.keras.Sequential(layers, name="emotion_augmentation")

