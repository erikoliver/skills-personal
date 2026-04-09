# Makefile template for macOS Qt/PySide app

UV_BIN ?= $(shell command -v uv 2>/dev/null)
ifeq ($(UV_BIN),)
UV_LOCAL := $(HOME)/.local/bin/uv
ifneq ("$(wildcard $(UV_LOCAL))","")
UV_BIN := $(UV_LOCAL)
endif
endif
ifeq ($(UV_BIN),)
PYTHON=python
else
PYTHON=$(UV_BIN) run --group dev python
endif

PACKAGE_DIR ?= yourapp
BLACK_TARGETS=*.py $(PACKAGE_DIR) tests
EXCLUDE_DIRS=--exclude '(^|/)(env|build|dist|\.venv)/' --force-exclude '(^|/)(env|build|dist|\.venv)/'
ISORT_SKIP=--skip env --skip build --skip dist --skip .venv
VENV_DIR=.venv
VENV_MARKER=$(VENV_DIR)/.synced

fmt: venv
	$(PYTHON) -m black $(BLACK_TARGETS) $(EXCLUDE_DIRS)
	$(PYTHON) -m isort $(BLACK_TARGETS) --profile black $(ISORT_SKIP)

lint: venv
	$(PYTHON) -m ruff check . --fix

typecheck: venv
	$(PYTHON) -m mypy $(PACKAGE_DIR) main.py --ignore-missing-imports

test: venv
	$(PYTHON) -m pytest -q --disable-warnings

ci: venv fmt lint typecheck test

venv: $(VENV_MARKER)

$(VENV_MARKER): pyproject.toml uv.lock
ifeq ($(UV_BIN),)
	@echo "uv not found in PATH or $$HOME/.local/bin"; exit 1
else
	test -d $(VENV_DIR) || $(UV_BIN) venv $(VENV_DIR)
	$(UV_BIN) sync --group dev --frozen
	@mkdir -p $(VENV_DIR)
	@touch $(VENV_MARKER)
endif

venv-clean:
	rm -rf $(VENV_DIR)
