"""Purpose: Convert FER2013 pixel strings into validated image arrays and files."""

from __future__ import annotations

from pathlib import Path

import cv2
import numpy as np


class ImagePreprocessingError(ValueError):
    """Raised when an input image cannot be parsed or processed."""


def parse_fer2013_pixels(
    pixels: str,
    image_height: int,
    image_width: int,
) -> np.ndarray:
    """Parse one FER2013 pixel string into a grayscale uint8 image array."""
    if not isinstance(pixels, str) or not pixels.strip():
        raise ImagePreprocessingError("FER2013 pixel string is empty.")

    values = np.fromstring(pixels, dtype=np.uint8, sep=" ")
    expected_size = image_height * image_width
    if values.size != expected_size:
        raise ImagePreprocessingError(
            f"Expected {expected_size} pixels but received {values.size}.",
        )

    return values.reshape((image_height, image_width))


def normalize_image(image: np.ndarray) -> np.ndarray:
    """Normalize an image array to float32 values in the range zero to one."""
    if image.size == 0:
        raise ImagePreprocessingError("Cannot normalize an empty image array.")
    return image.astype(np.float32) / np.float32(255.0)


def save_grayscale_image(image: np.ndarray, output_path: Path) -> None:
    """Persist a grayscale image array to disk with OpenCV error handling."""
    output_path.parent.mkdir(parents=True, exist_ok=True)
    success = cv2.imwrite(str(output_path), image)
    if not success:
        raise ImagePreprocessingError(f"Failed to write image: {output_path}")

