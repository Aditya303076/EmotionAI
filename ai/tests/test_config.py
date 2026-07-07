"""Purpose: Tests project configuration loading and validation."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from utils.config import ConfigError, load_project_config  # noqa: E402


class ProjectConfigTests(unittest.TestCase):
    """Unit tests for YAML-backed project configuration."""

    def test_load_project_config_resolves_paths(self) -> None:
        """Verify the default configuration loads with resolved AI paths."""
        config_path = Path(__file__).resolve().parents[1] / "configs" / "project.yaml"

        config = load_project_config(config_path)

        self.assertEqual(config.name, "EmotionAI")
        self.assertEqual(config.data.image_height, 48)
        self.assertIn("Happy", config.data.classes)
        self.assertEqual(config.model.name, "EmotionCompactCNN")
        self.assertEqual(config.export.tflite_filename, "emotion.tflite")
        self.assertGreater(config.training.reduce_lr_patience, 0)
        self.assertEqual(config.paths.project_root, config_path.parents[1])

    def test_missing_config_raises_error(self) -> None:
        """Verify a missing configuration file fails loudly."""
        with self.assertRaises(ConfigError):
            load_project_config(Path("missing.yaml"))


if __name__ == "__main__":
    unittest.main()
