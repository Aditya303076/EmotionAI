"""Purpose: Build and compile the TensorFlow emotion recognition model."""

from __future__ import annotations

import tensorflow as tf

from utils.config import ProjectConfig


def build_emotion_model(config: ProjectConfig) -> tf.keras.Model:
    """Create a compact convolutional neural network for FER2013 emotions."""
    input_shape = (
        config.data.image_height,
        config.data.image_width,
        config.data.channels,
    )
    regularizer = tf.keras.regularizers.L2(config.model.l2_regularization)

    inputs = tf.keras.Input(shape=input_shape, name="emotion_image")
    x = _convolution_block(inputs, 32, regularizer, name="block_1")
    x = _convolution_block(x, 64, regularizer, name="block_2")
    x = _convolution_block(x, 128, regularizer, name="block_3")
    x = _convolution_block(x, 256, regularizer, name="block_4")
    x = tf.keras.layers.GlobalAveragePooling2D(name="global_average_pooling")(x)
    x = tf.keras.layers.Dense(
        config.model.dense_units,
        activation="relu",
        kernel_regularizer=regularizer,
        name="classifier_dense",
    )(x)
    x = tf.keras.layers.BatchNormalization(name="classifier_batch_norm")(x)
    x = tf.keras.layers.Dropout(config.model.dropout_rate, name="classifier_dropout")(x)
    outputs = tf.keras.layers.Dense(
        len(config.data.classes),
        activation="softmax",
        name="emotion_probabilities",
    )(x)

    model = tf.keras.Model(inputs=inputs, outputs=outputs, name=config.model.name)
    compile_emotion_model(model, config)
    return model


def compile_emotion_model(model: tf.keras.Model, config: ProjectConfig) -> None:
    """Compile an emotion model with optimizer, loss, and validation metrics."""
    optimizer = tf.keras.optimizers.Adam(learning_rate=config.training.learning_rate)
    model.compile(
        optimizer=optimizer,
        loss="categorical_crossentropy",
        metrics=[
            tf.keras.metrics.CategoricalAccuracy(name="accuracy"),
            tf.keras.metrics.Precision(name="precision"),
            tf.keras.metrics.Recall(name="recall"),
        ],
    )


def _convolution_block(
    inputs: tf.Tensor,
    filters: int,
    regularizer: tf.keras.regularizers.Regularizer,
    name: str,
) -> tf.Tensor:
    """Apply two convolution layers followed by normalization and pooling."""
    x = tf.keras.layers.Conv2D(
        filters,
        kernel_size=3,
        padding="same",
        use_bias=False,
        kernel_regularizer=regularizer,
        name=f"{name}_conv_1",
    )(inputs)
    x = tf.keras.layers.BatchNormalization(name=f"{name}_batch_norm_1")(x)
    x = tf.keras.layers.ReLU(name=f"{name}_relu_1")(x)
    x = tf.keras.layers.Conv2D(
        filters,
        kernel_size=3,
        padding="same",
        use_bias=False,
        kernel_regularizer=regularizer,
        name=f"{name}_conv_2",
    )(x)
    x = tf.keras.layers.BatchNormalization(name=f"{name}_batch_norm_2")(x)
    x = tf.keras.layers.ReLU(name=f"{name}_relu_2")(x)
    return tf.keras.layers.MaxPooling2D(pool_size=2, name=f"{name}_pool")(x)

