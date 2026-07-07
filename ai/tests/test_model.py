"""Purpose: Tests TensorFlow emotion model construction."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from training.model import build_emotion_model  # noqa: E402
from utils.config import load_project_config  # noqa: E402


class ModelTests(unittest.TestCase):
    """Unit tests for the emotion model architecture."""

    def test_build_emotion_model_compiles_expected_shape(self) -> None:
        """Verify the configured model has the correct input and output shapes."""
        config_path = Path(__file__).resolve().parents[1] / "configs" / "project.yaml"
        config = load_project_config(config_path)

        model = build_emotion_model(config)

        self.assertEqual(model.input_shape, (None, 48, 48, 1))
        self.assertEqual(model.output_shape, (None, len(config.data.classes)))
        self.assertEqual(model.name, config.model.name)


if __name__ == "__main__":
    unittest.main()

