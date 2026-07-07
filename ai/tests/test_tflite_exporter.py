"""Purpose: Tests TensorFlow Lite export and asset copy helpers."""

import sys
import tempfile
import unittest
from pathlib import Path

import tensorflow as tf

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from inference.tflite_exporter import (  # noqa: E402
    export_saved_model_to_tflite,
    write_labels_file,
)
from inference.tflite_validator import load_labels, validate_tflite_model  # noqa: E402
from utils.config import load_project_config  # noqa: E402


class TfliteExporterTests(unittest.TestCase):
    """Unit tests for TensorFlow Lite export behavior."""

    def test_write_labels_file_preserves_order(self) -> None:
        """Verify labels are written and loaded in model output order."""
        with tempfile.TemporaryDirectory() as temp_dir:
            labels_path = Path(temp_dir) / "labels.txt"

            write_labels_file(labels_path, ("Happy", "Sad"))

            self.assertEqual(load_labels(labels_path), ("Happy", "Sad"))

    def test_export_saved_model_to_tflite_validates_sample_inference(self) -> None:
        """Verify a saved model exports to TFLite and passes validation."""
        base_config = load_project_config(
            Path(__file__).resolve().parents[1] / "configs" / "project.yaml",
        )

        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            config = _with_temp_export_paths(base_config, root)
            model_path = root / "models" / "sample.keras"
            model_path.parent.mkdir(parents=True, exist_ok=True)
            _build_sample_model(len(config.data.classes)).save(model_path)

            export_result = export_saved_model_to_tflite(config, model_path)
            validation_result = validate_tflite_model(
                config,
                export_result.tflite_path,
                export_result.labels_path,
            )

            self.assertTrue(export_result.tflite_path.exists())
            self.assertTrue(export_result.flutter_tflite_path.exists())
            self.assertEqual(
                validation_result.output_shape[-1],
                len(config.data.classes),
            )


def _build_sample_model(class_count: int) -> tf.keras.Model:
    """Build a tiny model suitable for fast TFLite export tests."""
    inputs = tf.keras.Input(shape=(48, 48, 1), name="emotion_image")
    x = tf.keras.layers.Flatten()(inputs)
    outputs = tf.keras.layers.Dense(class_count, activation="softmax")(x)
    model = tf.keras.Model(inputs=inputs, outputs=outputs)
    model.compile(optimizer="adam", loss="categorical_crossentropy")
    return model


def _with_temp_export_paths(base_config, root: Path):
    """Return a config copy with model/export paths redirected to a temp dir."""
    paths = base_config.paths.__class__(
        project_root=root,
        raw_dataset_dir=root / "dataset" / "raw",
        processed_dataset_dir=root / "dataset" / "processed",
        train_dir=root / "dataset" / "train",
        validation_dir=root / "dataset" / "validation",
        test_dir=root / "dataset" / "test",
        model_dir=root / "models",
        export_dir=root / "exports",
    )
    export = base_config.export.__class__(
        tflite_filename=base_config.export.tflite_filename,
        labels_filename=base_config.export.labels_filename,
        quantize_float16=False,
        flutter_asset_model_dir=root / "flutter" / "assets" / "model",
    )
    return base_config.__class__(
        name=base_config.name,
        random_seed=base_config.random_seed,
        paths=paths,
        data=base_config.data,
        training=base_config.training,
        model=base_config.model,
        export=export,
        preprocessing=base_config.preprocessing,
        augmentation=base_config.augmentation,
    )


if __name__ == "__main__":
    unittest.main()
