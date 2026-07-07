"""Purpose: Provide consistent logging setup for AI command-line tools."""

from __future__ import annotations

import logging


def build_logger(name: str) -> logging.Logger:
    """Create a configured logger without duplicating handlers."""
    logger = logging.getLogger(name)
    logger.setLevel(logging.INFO)

    if not logger.handlers:
        handler = logging.StreamHandler()
        formatter = logging.Formatter(
            fmt="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
            datefmt="%Y-%m-%d %H:%M:%S",
        )
        handler.setFormatter(formatter)
        logger.addHandler(handler)

    return logger

