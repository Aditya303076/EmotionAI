"""Purpose: Tests TensorFlow callback construction for training."""

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from training.callbacks import build_training_callbacks  # noqa: E402
from utils.config import load_project_config  # noqa: E402


class CallbackTests(unittest.TestCase):
    """Unit tests for training callback setup."""

    def test_build_training_callbacks_returns_required_callbacks(self) -> None:
        """Verify callback factory creates the expected callback set."""
        config_path = Path(__file__).resolve().parents[1] / "configs" / "project.yaml"
        base_config = load_project_config(config_path)

        with tempfile.TemporaryDirectory() as temp_dir:
            config = _with_temp_output_paths(base_config, Path(temp_dir))
            callbacks = build_training_callbacks(config)

            callback_names = {callback.__class__.__name__ for callback in callbacks}
            self.assertIn("ModelCheckpoint", callback_names)
            self.assertIn("EarlyStopping", callback_names)
            self.assertIn("ReduceLROnPlateau", callback_names)
            self.assertIn("TensorBoard", callback_names)


def _with_temp_output_paths(base_config, root: Path):
    """Return a project config copy with output paths redirected to a temp dir."""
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
    training = base_config.training.__class__(
        batch_size=base_config.training.batch_size,
        epochs=base_config.training.epochs,
        early_stopping_patience=base_config.training.early_stopping_patience,
        learning_rate=base_config.training.learning_rate,
        reduce_lr_patience=base_config.training.reduce_lr_patience,
        reduce_lr_factor=base_config.training.reduce_lr_factor,
        minimum_learning_rate=base_config.training.minimum_learning_rate,
        checkpoint_filename=base_config.training.checkpoint_filename,
        final_model_filename=base_config.training.final_model_filename,
        tensorboard_log_dir=root / "logs" / "tensorboard",
    )
    return base_config.__class__(
        name=base_config.name,
        random_seed=base_config.random_seed,
        paths=paths,
        data=base_config.data,
        training=training,
        model=base_config.model,
        export=base_config.export,
        preprocessing=base_config.preprocessing,
        augmentation=base_config.augmentation,
    )


if __name__ == "__main__":
    unittest.main()
