"""Helpers for reading the application version (template)."""

from __future__ import annotations

import logging
import sys
from pathlib import Path

LOGGER = logging.getLogger(__name__)
VERSION_FILENAME = "VERSION"


def _base_dir() -> Path:
    if getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"):
        return Path(getattr(sys, "_MEIPASS"))
    return Path(__file__).resolve().parents[1]


def get_version() -> str:
    """Return the application version string from the VERSION file."""

    version_path = _base_dir() / VERSION_FILENAME
    try:
        version = version_path.read_text(encoding="utf-8").strip()
    except FileNotFoundError:
        LOGGER.warning("Version file missing at %s", version_path)
        return "unknown"
    except OSError as exc:
        LOGGER.warning("Failed to read version file at %s: %s", version_path, exc)
        return "unknown"
    if not version:
        LOGGER.warning("Version file at %s is empty", version_path)
        return "unknown"
    return version


__all__ = ["get_version"]
