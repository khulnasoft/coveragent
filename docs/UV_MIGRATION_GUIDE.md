# UV Migration Guide

This guide covers the migration from Poetry to UV for the coveragent project.

## Overview

UV is a modern, ultra-fast Python package installer that provides significant performance improvements over Poetry.

## Configuration

The project uses a standard src-layout with setuptools as the build backend:

```toml
[build-system]
requires = ["setuptools>=61.0"]
build-backend = "setuptools.build_meta"

[tool.setuptools]
package-dir = {"" = "src"}

[tool.setuptools.packages.find]
where = ["src"]
include = ["coveragent*"]
```

Development dependencies live in the standard `[dependency-groups]` table (the `dev` group). `uv.lock` is generated locally by `uv sync` and is gitignored.

## Commands

| Poetry Command | UV Command | Description |
|---------------|------------|-------------|
| `poetry install` | `uv sync --dev` | Install dependencies |
| `poetry run pytest` | `uv run pytest` (or `make test`) | Run tests |
| `poetry run` | `uv run` | Run any command |
| `poetry build` | `uv build` | Build package |
| `poetry shell` | `uv run <cmd>` or `source .venv/bin/activate` | Run in the project environment |

## CI/CD

GitHub Actions workflows use UV:

- **Setup**: `astral-sh/setup-uv@v3` action
- **Caching**: `~/.cache/uv` keyed on `uv.lock`
- **Installation**: `uv sync --dev` and `uv pip install -e .`
- **Testing**: `make test` (which runs `uv run pytest`)

## Verification

```bash
# Install UV
pip install uv

# Sync dependencies and run the test suite
uv sync --dev
make test
```

## Rollback Plan

If issues arise, rollback by reverting the `[build-system]`/`[project]` tables to Poetry, restoring Poetry commands in workflows and docs, and removing `uv.lock`.

## Support

For migration issues, check:
- UV documentation: https://docs.astral.sh/uv/
- Project issues: https://github.com/astral-sh/uv/issues
