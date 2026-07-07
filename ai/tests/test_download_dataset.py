"""Purpose: Tests FER2013 dataset source extraction helpers."""

import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from preprocessing.download_dataset import (  # noqa: E402
    DatasetDownloadError,
    extract_fer2013_csv,
)


class DownloadDatasetTests(unittest.TestCase):
    """Unit tests for dataset acquisition helpers."""

    def test_extract_fer2013_csv_from_zip(self) -> None:
        """Verify fer2013.csv can be extracted from an archive."""
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            archive_path = root / "fer2013.zip"
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("data/fer2013.csv", "emotion,pixels,Usage\n")

            output_path = extract_fer2013_csv(archive_path, root / "raw")

            self.assertTrue(output_path.exists())
            self.assertEqual(output_path.name, "fer2013.csv")

    def test_extract_fer2013_csv_rejects_unknown_extension(self) -> None:
        """Verify unsupported source files fail with a clear error."""
        with tempfile.TemporaryDirectory() as temp_dir:
            source_path = Path(temp_dir) / "fer2013.txt"
            source_path.write_text("invalid", encoding="utf-8")

            with self.assertRaises(DatasetDownloadError):
                extract_fer2013_csv(source_path, Path(temp_dir) / "raw")


if __name__ == "__main__":
    unittest.main()

