"""Purpose: Tests FER2013 schema validation and dataset preparation."""

import sys
import tempfile
import unittest
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from preprocessing.fer2013 import (  # noqa: E402
    Fer2013Error,
    emotion_id_to_name,
    prepare_fer2013_dataset,
    validate_fer2013_frame,
)
from utils.config import load_project_config  # noqa: E402


class Fer2013Tests(unittest.TestCase):
    """Unit tests for FER2013 preparation behavior."""

    def test_validate_fer2013_frame_rejects_missing_columns(self) -> None:
        """Verify schema validation rejects incomplete CSV data."""
        frame = pd.DataFrame({"emotion": [0]})

        with self.assertRaises(Fer2013Error):
            validate_fer2013_frame(frame)

    def test_emotion_id_to_name_maps_known_label(self) -> None:
        """Verify FER2013 numeric labels map to configured class names."""
        config_path = Path(__file__).resolve().parents[1] / "configs" / "project.yaml"
        config = load_project_config(config_path)

        self.assertEqual(emotion_id_to_name(3, config), "Happy")

    def test_prepare_fer2013_dataset_writes_split_images(self) -> None:
        """Verify a minimal FER2013 CSV exports train, validation, and test images."""
        config_path = Path(__file__).resolve().parents[1] / "configs" / "project.yaml"
        base_config = load_project_config(config_path)

        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            raw_dir = root / "dataset" / "raw"
            raw_dir.mkdir(parents=True)
            frame = pd.DataFrame(
                {
                    "emotion": [3, 4, 6],
                    "pixels": [_pixels(), _pixels(), _pixels()],
                    "Usage": ["Training", "PublicTest", "PrivateTest"],
                },
            )
            frame.to_csv(raw_dir / "fer2013.csv", index=False)
            config = _with_temp_paths(base_config, root)

            summary = prepare_fer2013_dataset(config)

            self.assertEqual(summary.train_count, 1)
            self.assertEqual(summary.validation_count, 1)
            self.assertEqual(summary.test_count, 1)
            exported_image = root / "dataset" / "train" / "Happy" / "0000000.png"
            self.assertTrue(exported_image.exists())


def _pixels() -> str:
    """Build one valid FER2013 pixel string for tests."""
    return " ".join("0" for _ in range(48 * 48))


def _with_temp_paths(base_config, root: Path):
    """Return a project config copy with paths redirected into a temp directory."""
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
    return base_config.__class__(
        name=base_config.name,
        random_seed=base_config.random_seed,
        paths=paths,
        data=base_config.data,
        training=base_config.training,
        model=base_config.model,
        export=base_config.export,
        preprocessing=base_config.preprocessing.__class__(
            normalize_min=base_config.preprocessing.normalize_min,
            normalize_max=base_config.preprocessing.normalize_max,
            output_image_extension=base_config.preprocessing.output_image_extension,
            overwrite_existing=True,
        ),
        augmentation=base_config.augmentation,
    )


if __name__ == "__main__":
    unittest.main()
