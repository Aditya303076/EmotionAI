"""Purpose: Tests FER2013 image parsing and normalization helpers."""

import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from preprocessing.image_ops import (  # noqa: E402
    ImagePreprocessingError,
    normalize_image,
    parse_fer2013_pixels,
)


class ImageOpsTests(unittest.TestCase):
    """Unit tests for low-level image preprocessing operations."""

    def test_parse_fer2013_pixels_returns_expected_shape(self) -> None:
        """Verify a valid pixel string becomes a 48 by 48 image."""
        pixels = " ".join("1" for _ in range(48 * 48))

        image = parse_fer2013_pixels(pixels, image_height=48, image_width=48)

        self.assertEqual(image.shape, (48, 48))
        self.assertEqual(image.dtype, np.uint8)

    def test_parse_fer2013_pixels_rejects_wrong_size(self) -> None:
        """Verify invalid pixel counts raise a preprocessing error."""
        with self.assertRaises(ImagePreprocessingError):
            parse_fer2013_pixels("1 2 3", image_height=48, image_width=48)

    def test_normalize_image_scales_to_unit_range(self) -> None:
        """Verify normalization converts uint8 pixels to float32 unit values."""
        image = np.array([[0, 255]], dtype=np.uint8)

        normalized = normalize_image(image)

        self.assertEqual(normalized.dtype, np.float32)
        self.assertAlmostEqual(float(normalized[0, 0]), 0.0)
        self.assertAlmostEqual(float(normalized[0, 1]), 1.0)


if __name__ == "__main__":
    unittest.main()

