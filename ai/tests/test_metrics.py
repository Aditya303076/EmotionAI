"""Purpose: Tests model evaluation metric calculations."""

import sys
import tempfile
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from evaluation.metrics import evaluate_predictions  # noqa: E402


class MetricsTests(unittest.TestCase):
    """Unit tests for evaluation metrics and artifacts."""

    def test_evaluate_predictions_returns_metrics_and_confusion_matrix(self) -> None:
        """Verify metrics are computed and a confusion matrix image is saved."""
        true_labels = np.array([0, 1, 1, 0])
        probabilities = np.array(
            [
                [0.9, 0.1],
                [0.2, 0.8],
                [0.4, 0.6],
                [0.7, 0.3],
            ],
        )

        with tempfile.TemporaryDirectory() as temp_dir:
            result = evaluate_predictions(
                true_labels=true_labels,
                predicted_probabilities=probabilities,
                class_names=("Angry", "Happy"),
                output_dir=Path(temp_dir),
            )

            self.assertAlmostEqual(result.accuracy, 1.0)
            self.assertTrue(result.confusion_matrix_path.exists())
            self.assertIn("Angry", result.classification_report_text)

    def test_evaluate_predictions_rejects_empty_labels(self) -> None:
        """Verify empty label arrays fail clearly."""
        with self.assertRaises(ValueError):
            evaluate_predictions(
                true_labels=np.array([]),
                predicted_probabilities=np.array([]),
                class_names=("Angry",),
                output_dir=Path("."),
            )


if __name__ == "__main__":
    unittest.main()

