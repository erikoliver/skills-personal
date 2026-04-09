---
name: macos-python-app
description: "Build reproducible macOS desktop apps using Python, Qt/PySide, uv, and a CI flow with Makefile, including icon generation and notarization scripts. Alias: macospythonapp."
---

# macOS Qt/PySide App Skill — Draft

## When to use this skill
Use this skill when building or maintaining a Python Qt/PySide macOS desktop application that must follow reproducible build, packaging, and notarization practices.

## How to invoke
Mention the skill name in the user request, e.g.:
- "Use the macos-python-app skill to set up a new project"
- "Apply macos-python-app conventions to this repository"
- "Use macospythonapp for this repo"

If the skill name is not mentioned but the task clearly involves a macOS Qt/PySide app with packaging and notarization needs, apply this skill automatically.

## Goals
- Consistent macOS UX and filesystem conventions
- Reproducible build and CI steps
- Clear packaging/notarization workflow
- Scripted icon and signing steps
- uv-based Python environment management

## Project structure (recommended)
- Use a repo-derived package directory instead of `src/` or `app/` (e.g., `<repo_short_name>/`)
- If unclear, ask the user for a short name to use as the top-level package folder
- `scripts/` for build/notarization utilities
- `assets/` for icons and app resources
- `tests/` for pytest
- `Makefile` with `make ci`

## macOS app conventions
- Use `~/Library/Caches/<AppName>/` for caches
- Use `~/Library/Preferences/<BundleId>.plist` for prefs
- Use `~/Library/Application Support/<AppName>/` for state/data
- Prefer `pathlib.Path` and `appdirs`/`platformdirs` style APIs
- Bundle identifier convention: `com.yourorg.<shortprojectname>` (use repo-derived short name)

## CHANGELOG + VERSION conventions
- Maintain root-level `CHANGELOG.md` and `VERSION` files.
- Wire version + changelog helpers into the app (see references) so the app can show new release notes on launch.
- Tests that boot the app/UI may trigger changelog display; guard headless runs or allow bypass to avoid flaky tests.

## Qt/PySide macOS gotchas
- Ensure macOS standard menu shortcuts are present: Quit, Hide, Hide Others, Minimize
- App icon must be set in both Qt app and packaged bundle
- Use a `.icns` icon for macOS; confirm it shows in Dock and Cmd+Tab
- Avoid blocking the main thread; use signals/slots or QThread for long tasks
- Prefer `QtGui.QKeySequence.StandardKey` for platform-appropriate shortcuts

## Resource pathing (bundled apps)
- When packaged (PyInstaller), resources live under `sys._MEIPASS`; otherwise use the source tree.
- Centralize resource lookup so icons, CHANGELOG, VERSION, templates, and bundled tools resolve in both dev and packaged runs.
- Use `pathlib.Path` and avoid hardcoding relative paths in GUI code.

## Native persistent settings (macOS)
- Use `QSettings` with `NativeFormat` so settings land in a plist on macOS.
- Keep a clear bundle identifier and consistent settings keys for API keys, OCR settings, DB creds, and last‑seen version.
- Provide a safe fallback when QtCore is unavailable (headless tests).

## Mac app icon handling
- Set the Qt application/window icon and also set the Dock icon via AppKit on macOS.
- Keep a single canonical icon (e.g., `icon.png`) and generate `.icns` during build.

## Packaging specifics (PyInstaller)
- Maintain a `.spec` file that:
  - includes data files (icon, CHANGELOG, VERSION, bundled tools),
  - sets macOS bundle metadata (name, version strings, display name),
  - uses platform‑specific icons (`.icns` on macOS, `.ico` on Windows),
  - includes any required hidden imports.
- Ensure the build script signs the `.app`, creates a DMG, submits for notarization, and staples tickets.

## Changelog UX
- On startup, compare current version to last‑seen version and show the top CHANGELOG section only when it changes.
- Provide a “View Full Changelog” action that opens the file in the default browser.
- Skip changelog display in headless runs/tests to avoid UI hangs.

## uv and Python
- Use `uv venv .venv`
- Depend only on `pyproject.toml` + `uv.lock`
- Default to Python 3.14+ unless a repo policy overrides it
- Never suggest downgrading Python below 3.14; keep solutions compatible with modern typing.
- Define dev tools under `[dependency-groups].dev` (uv) and include at least `pyinstaller`.

## Makefile / CI flow
Provide these targets (at minimum):
- `make fmt` (black + isort)
- `make lint` (ruff)
- `make typecheck` (mypy, strict for app package)
- `make test` (pytest with coverage)
- `make ci` (fmt + lint + typecheck + test)
Also include uv venv targets consistent with the template:
- `make venv` (create/sync `.venv` using uv)
- `make venv-clean` (remove `.venv`)
Use `references/Makefile` as the baseline.

## Scripts (required)
- `makeicons.zsh`: generate `.icns` from source assets
- `build_and_notarized.zsh`: codesign + notarize + staple
- `run_win_logs.zsh` (optional): run GUI app with unified logging capture

## Packaging & notarization (high level)
- Use `codesign --deep --force --options runtime` on app bundle
- Use `notarytool` for notarization, `stapler` to finalize
- Store credentials in Keychain or use environment variables
- Default signing identity: `Developer ID Application: Example Company LLC (TEAMID1234)`
- Default notary profile name: `example-notary-profile`

## Testing & coverage
- Use pytest with coverage gates; keep UI tests minimal
- Mock OS-level APIs (filesystem, Keychain) in unit tests

## Checklist for new projects
- [ ] Define app name + bundle id
- [ ] Establish PySide version in dependencies
- [ ] Configure paths for cache/prefs/support
- [ ] Add icons + icon build script
- [ ] Add Makefile with CI targets
- [ ] Add notarization script
- [ ] Add minimal pytest coverage

## Final checklist (must pass before release)
- [ ] `make fmt`, `make lint`, `make typecheck`, `make test`, `make ci` all succeed
- [ ] `Makefile` includes `make ci` and uv venv targets
- [ ] `pyproject.toml` uses `[dependency-groups].dev` for tooling (at least: pyinstaller, pytest, ruff, black, isort, mypy)
- [ ] Resource pathing works in dev and PyInstaller (`sys._MEIPASS`)
- [ ] macOS Dock + window icon set; `.icns` generated from canonical PNG
- [ ] `CHANGELOG.md` + `VERSION` present and changelog UX only shows on version change
- [ ] PyInstaller `.spec` includes data files (icon, CHANGELOG, VERSION, bundled tools)
- [ ] Build + sign + notarize scripts exist and are idempotent

## References (draft)
- `references/build_and_notarize.zsh` (packaging/signing/notarization flow)
- `references/makeicons.zsh` (generate `.icns` + `.ico` from canonical PNG)
- `references/entitlements.plist` (macOS codesign entitlements)
- `references/app.spec` (PyInstaller spec template: datas, icons, bundle metadata)
- `references/run_with_logs.zsh` (unified logging capture for GUI apps)
- `references/Makefile` (uv + Swift OCR build + CI targets)
- `references/AGENTS.md` (template)
- `references/qt_shortcuts.md` (shortcut/action checklist)
- `references/changelog.py` (load latest section; open in browser)
- `references/version.py` (read VERSION file via bundled path)
- `references/CHANGELOG.md` (template)
- `references/VERSION` (template)
- macOS path conventions reference
- Qt macOS menu and icon guidance
- Notarization steps with expected command flags
- uv usage notes

## Filling in template placeholders
When copying templates from `references/`, replace the placeholders with repo-specific values:
- `YourApp` / `APP_NAME` → the product/app name shown in the Dock
- `yourapp` / `PACKAGE_DIR` → repo-derived package folder (avoid `src/` or `app/`)
- `com.yourorg.yourapp` → bundle identifier (reverse‑DNS)
- `{{PYTHON_VERSION}}` / `{{MIN_COVERAGE}}` → repo policy values (default to Python 3.14+)
- `Developer ID Application: ... (TEAMID)` → signing identity
- `your-notary-profile` → notarytool profile name

## Keychain setup hints (notarization)
If the signing identity or notary profile is missing on a machine:
- Confirm the “Developer ID Application” certificate is installed in Keychain Access under the login keychain.
- Create the notary profile once per machine:
  `xcrun notarytool store-credentials "example-notary-profile" --apple-id "you@example.com" --team-id "TEAMID1234" --password "xxxx-xxxx-xxxx-xxxx"`
