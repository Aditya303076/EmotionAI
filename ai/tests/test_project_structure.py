"""Purpose: Verifies the Milestone 1 AI workspace structure."""

from pathlib import Path


def test_required_ai_directories_exist() -> None:
    """Ensure the required AI milestone directories are present."""
    project_root = Path(__file__).resolve().parents[1]
    required_paths = [
        "dataset/raw",
        "dataset/processed",
        "dataset/train",
        "dataset/validation",
        "dataset/test",
        "models",
        "exports",
        "src/preprocessing",
        "src/training",
        "src/evaluation",
        "src/inference",
        "src/utils",
    ]

    missing_paths = [
        path for path in required_paths if not (project_root / path).exists()
    ]

    assert not missing_paths

