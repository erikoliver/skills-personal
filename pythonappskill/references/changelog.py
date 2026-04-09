"""Helpers for loading and parsing the CHANGELOG (template)."""

from __future__ import annotations

import logging
import sys
import webbrowser
from pathlib import Path

LOGGER = logging.getLogger(__name__)


def _base_dir() -> Path:
    if getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"):
        return Path(getattr(sys, "_MEIPASS"))
    return Path(__file__).resolve().parents[1]


CHANGELOG_PATH = _base_dir() / "CHANGELOG.md"


def _extract_top_section(markdown_text: str) -> str | None:
    """Return the first heading and its body from ``markdown_text``."""

    lines = markdown_text.splitlines()
    start = None
    for idx, line in enumerate(lines):
        if line.lstrip().startswith("#"):
            start = idx
            break
    if start is None:
        return None
    end = len(lines)
    for idx in range(start + 1, len(lines)):
        if lines[idx].lstrip().startswith("#"):
            end = idx
            break
    section = "\n".join(lines[start:end]).strip()
    return section or None


def load_latest_changelog_section(path: Path = CHANGELOG_PATH) -> str | None:
    """Return the top changelog section from ``path``."""

    try:
        text = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        LOGGER.warning("CHANGELOG.md not found at %s", path)
        return None
    except OSError as exc:
        LOGGER.warning("Failed to read CHANGELOG.md at %s: %s", path, exc)
        return None
    return _extract_top_section(text)


def open_changelog_in_browser(path: Path = CHANGELOG_PATH) -> bool:
    """Open ``path`` in the default web browser."""

    try:
        exists = path.exists()
    except OSError as exc:
        LOGGER.warning("Failed to stat CHANGELOG.md at %s: %s", path, exc)
        return False
    if not exists:
        LOGGER.warning("CHANGELOG.md not found at %s", path)
        return False
    opened = webbrowser.open(path.resolve().as_uri())
    if not opened:
        LOGGER.warning("Could not open CHANGELOG.md in browser at %s", path)
    return opened


__all__ = ["load_latest_changelog_section", "open_changelog_in_browser"]
