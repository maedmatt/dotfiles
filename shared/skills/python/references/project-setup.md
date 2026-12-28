# Project setup

Default toolchain setup for a Python project. Apply it automatically when scaffolding a new Python project. In an existing repository that lacks a formatter, linter, or type checker, propose adding this setup and ask the user once before changing project tooling.

## Layout

```text
<project>/
  pyproject.toml
  uv.lock
  .python-version
  .pre-commit-config.yaml
  Makefile
  README.md
  src/<package>/      # importable package code
  tests/              # test_<module>.py files and conftest.py
```

- Place importable code under `src/<package>/` and tests under top-level `tests/`.
- Put runnable CLI entry points under `src/<package>/scripts/`, each parsing its config dataclass with `tyro.cli(...)` inside `main()` and calling an importable function. Register them as console script entry points under `[project.scripts]` so users and agents run `uv run <command>` (for example `uv run train`) instead of `uv run python path/to/script.py`.
- Manage environments with `uv` and run all commands through `uv run` rather than bare `python` or `pip`.

## pyproject.toml

```toml
[build-system]
requires = ["uv_build>=0.12.1,<0.13.0"]
build-backend = "uv_build"

[project]
name = "<package>"
version = "0.1.0"
description = "<one sentence>"
readme = "README.md"
requires-python = ">=3.11"
dependencies = []

[project.scripts]
train = "<package>.scripts.train:main"
evaluate = "<package>.scripts.evaluate:main"

[dependency-groups]
dev = [
  "pre-commit",
  "pytest",
  "ruff",
  "ty",
]

[tool.ruff]
src = ["src"]
# Copy remaining Ruff settings from ~/.config/ruff/ruff.toml so CI and other
# machines reproduce the same rules without depending on user dotfiles.

[tool.ty.src]
include = ["src", "tests"]

[tool.pytest.ini_options]
testpaths = ["tests"]
markers = [
  "slow: marks tests as slow (deselect with '-m \"not slow\"')",
]
addopts = "--strict-markers"
```

For repositories, embed the active settings from `~/.config/ruff/ruff.toml` under `[tool.ruff]` (adding `src = ["src"]`) so GitHub Actions, cloud sessions, and collaborators run identical checks without needing your home-directory config. If `~/.config/ruff/ruff.toml` is absent on the machine, fall back to 2-space indentation, 88 columns, `C901` (`max-complexity = 12`), `PGH003`, `PGH004`, `PLC0415`, and `TC`. Key defaults:

- `indent-width = 2` and `line-length = 88`: compact formatting that stays readable inside split terminal panes.
- `C901` (`max-complexity = 12`): catches overly branchy functions without firing on ordinary 8 to 10 branch helpers.
- `PGH003`, `PGH004`, and `RUF` (`RUF100`): block bare `# type: ignore` and bare `# noqa` suppressions and flag unused `# noqa` comments.
- `PLC0415` and `TC`: keep imports at top level and move type-only imports under `if TYPE_CHECKING:`.
- `ty`: Astral's Rust type checker, checking both `src` and `tests` natively with `uv`.
- `--strict-markers`: fails immediately on misspelled pytest markers.

## Standalone scripts (PEP 723)

For single-file scripts or scratch folders outside a repository, skip adding a local `ruff.toml` (Ruff automatically picks up `~/.config/ruff/ruff.toml`) and embed dependencies inline so `uv run script.py` executes cleanly in an isolated environment:

```python
# /// script
# requires-python = ">=3.11"
# dependencies = ["tyro", "torch"]
# ///
```

## Pre-commit

`.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.15.0
    hooks:
      - id: ruff-check
        args: [--fix]
      - id: ruff-format
```

Install once with `uv run pre-commit install`.

## Makefile

```make
.PHONY: format
format:
	uv run ruff format
	uv run ruff check --fix

.PHONY: lint
lint:
	uv run ruff format --check
	uv run ruff check

.PHONY: type
type:
	uv run ty check

.PHONY: check
check: lint type

.PHONY: test
test:
	uv run pytest

.PHONY: test-fast
test-fast:
	uv run pytest -m "not slow"

.PHONY: test-all
test-all: check test
```

Run `make format` while editing, `make check` before committing, and `make test-all` before opening a pull request.

## Continuous integration

Run three separate jobs on every push and pull request: `ruff format --check` plus `ruff check`, `ty check`, and `pytest`. Do not merge a pull request that fails linting or type checking.

## Lines for the project AGENTS.md

Include these exact rules in the project's `AGENTS.md` (and symlink `CLAUDE.md -> AGENTS.md`):

- Run all Python commands through `uv run`, never bare `python`.
- Run `make check` before committing. Do not commit code that fails `ruff` or `ty`.
- Do not silence `ruff` or `ty` with bare `# noqa`, `# type: ignore`, or `Any`.
