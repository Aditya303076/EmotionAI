"""Purpose: Acquire FER2013 source data from local archives or configured URLs."""

from __future__ import annotations

import argparse
import shutil
import urllib.request
import zipfile
from pathlib import Path

from utils.config import load_project_config
from utils.logging import build_logger

LOGGER = build_logger(__name__)


class DatasetDownloadError(RuntimeError):
    """Raised when FER2013 source acquisition fails."""


def download_file(url: str, output_path: Path, timeout_seconds: int = 60) -> Path:
    """Download a dataset file to disk using the standard library."""
    if not url.startswith(("https://", "http://")):
        raise DatasetDownloadError("Dataset URL must start with http:// or https://.")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    try:
        with urllib.request.urlopen(url, timeout=timeout_seconds) as response:
            with output_path.open("wb") as output_file:
                shutil.copyfileobj(response, output_file)
    except OSError as error:
        raise DatasetDownloadError(f"Failed to download dataset from {url}.") from error

    return output_path


def extract_fer2013_csv(source_path: Path, raw_dataset_dir: Path) -> Path:
    """Extract or copy fer2013.csv into the raw dataset directory."""
    raw_dataset_dir.mkdir(parents=True, exist_ok=True)
    target_path = raw_dataset_dir / "fer2013.csv"

    if source_path.suffix.lower() == ".csv":
        shutil.copy2(source_path, target_path)
        return target_path

    if source_path.suffix.lower() != ".zip":
        raise DatasetDownloadError(
            "FER2013 source must be a .csv file or a .zip archive containing "
            "fer2013.csv.",
        )

    with zipfile.ZipFile(source_path) as archive:
        csv_members = [
            member
            for member in archive.namelist()
            if Path(member).name == "fer2013.csv"
        ]
        if not csv_members:
            raise DatasetDownloadError("Archive does not contain fer2013.csv.")
        with archive.open(csv_members[0]) as source_file:
            with target_path.open("wb") as target_file:
                shutil.copyfileobj(source_file, target_file)

    return target_path


def main() -> None:
    """Run FER2013 acquisition from the command line."""
    parser = argparse.ArgumentParser(description="Acquire FER2013 source data.")
    parser.add_argument(
        "--config",
        type=Path,
        default=Path("configs/project.yaml"),
        help="Path to the project YAML configuration.",
    )
    parser.add_argument(
        "--source",
        type=Path,
        help="Local fer2013.csv or zip archive containing fer2013.csv.",
    )
    parser.add_argument(
        "--url",
        type=str,
        help="Direct URL to a FER2013 CSV or zip archive.",
    )
    args = parser.parse_args()

    config = load_project_config(args.config)
    if args.source is None and args.url is None:
        raise DatasetDownloadError(
            "Provide --source for a local FER2013 file or --url for a direct "
            "download. Kaggle-hosted FER2013 usually requires downloading the "
            "archive from your Kaggle account first.",
        )

    source_path = args.source
    if args.url:
        filename = Path(args.url.split("/")[-1]).name or "fer2013.zip"
        source_path = download_file(args.url, config.paths.raw_dataset_dir / filename)

    if source_path is None or not source_path.exists():
        raise DatasetDownloadError(f"Dataset source does not exist: {source_path}")

    csv_path = extract_fer2013_csv(source_path, config.paths.raw_dataset_dir)
    LOGGER.info("FER2013 CSV is ready at %s", csv_path)


if __name__ == "__main__":
    main()
