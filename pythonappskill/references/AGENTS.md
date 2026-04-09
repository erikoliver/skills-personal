# Agents.md — How to work in this repo (for AI assistants)

This file tells AI coding tools how to navigate, code, test, and contribute here.

## Project structure
- `AGENTS.md` — this guide (keep at repo root)
- `<main_module>.py` — main program entry point
- `<package_dir>/` — app package (repo-derived name)
- You need to add some tests

## Environments & dependencies
- Python: `{{PYTHON_VERSION}}` (strict, default 3.14+)
- Environment: `uv venv .venv`
- Install: Rely on `pyproject.toml` and `uv.lock`

## Coding conventions
- Style: PEP 8, format with **black**
- Imports: **isort** (profile=black)
- Lint: **ruff** (treat warnings as errors in CI)
- Types: **mypy** (strict for app package)
- Docstrings: Google or NumPy style
- Logging: use `logging` (INFO by default), no `print` in library code
- Errors: raise typed exceptions; avoid bare `except`

## Testing
- Framework: **pytest**
- Run all: `pytest -q`
- With coverage: `pytest --cov=<package_dir> --cov-report=term-missing`
- Min coverage: `{{MIN_COVERAGE}}%` (CI gate)
- Use fixtures in `tests/conftest.py`
- Mark slow/integration tests with `@pytest.mark.slow`

## Programmatic checks (run before committing)
- Format: `make fmt` → black + isort
- Lint: `make lint` → ruff
- Types: `make typecheck` → mypy
- Tests: `make test` → pytest (with coverage)
- All: `make ci` → fmt + lint + typecheck + test

## Pull requests
- Include: problem statement, approach, notable tradeoffs
- Ensure: all checks pass (`make ci`)
- Keep PRs focused; add before/after snippets for API/CLI changes
- For data/ML code: record random seeds; avoid non-determinism unless documented

## I/O & conventions
- File I/O: prefer pathlib; read/write UTF-8; avoid hard-coded paths
- CLI: build with `argparse` / `typer`; provide `--help` and exit codes
- Data: accept CSV/XLSX/JSON/Parquet; validate with Pydantic models where applicable
