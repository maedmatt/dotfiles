---
name: python
description: "Write, refactor, and review Python using the uv, ruff, and ty toolchain with typed signatures, tyro config dataclasses, Google-style docstrings, and flat functions. Use for any task that writes, edits, or reviews Python code, or sets up a Python project."
---

# Python

Write Python that is typed, flat, and consistent across projects. The examples below come from robotics and reinforcement learning, and the conventions apply to any Python project.

## Precedence and missing tools

1. Project configuration comes first. Existing formatter, linter, type checker settings, indent width, and naming patterns in neighboring files override this skill. Read two or three nearby files before writing.
2. In a new Python project, scaffold `pyproject.toml` with `uv`, `ruff`, `ty`, and `pytest` using `references/project-setup.md`.
3. In an existing project that has no `ruff` or `ty` setup, or when a required CLI tool is missing on the machine, propose adding the configuration or installing the tool and ask the user once before modifying project tooling.
4. For standalone single-file utility scripts outside a package, declare inline dependencies with PEP 723 metadata (`# /// script`) and run them via `uv run script.py`.

Load reference files when needed:

- `references/tensors.md`: PyTorch and NumPy tensor shapes, coordinate frames, and devices.
- `references/project-setup.md`: `pyproject.toml`, `ruff`, `ty`, `pytest`, pre-commit, and `Makefile` defaults.
- `references/example.py` and `references/test_example.py`: complete module and test suite following these rules.

## Deterministic checks and anti-gaming

Use the project's own check target (`make check`, `make test`) when defined. Otherwise run:

```sh
uv run ruff format
uv run ruff check --fix
uv run ty check
uv run pytest tests/test_<module>.py
```

`ruff` and `ty` own mechanical formatting (2-space indentation, 88 columns), import sorting, modern typing syntax (`X | None`, `list[int]`), `TYPE_CHECKING` imports, top-level imports, and McCabe complexity (`C901 <= 12`). Do not work around those checks by adding bare `# noqa` or `# type: ignore`, weakening signatures with `Any`, or cramming branches into dense one-liners. When a suppression is genuinely unavoidable, include the exact rule or error code plus a short reason comment. Code that fails `ruff` or `ty` is not finished.

## Modules and names

- Open every module with a one-line docstring stating what it owns, followed by `from __future__ import annotations` when annotations are present.
- Keep one concept per module (aim for 150 to 200 lines, and consider splitting past 500 lines). Leave `__init__.py` empty or use explicit `from pkg.mod import Name as Name` re-exports rather than `__all__`.
- Spell names out (`default_joint_pos`, `motion_times`, `num_transitions`), shortening only terms standard across robotics and machine learning (`pos`, `vel`, `quat`, `cfg`, `obs`, `dt`, `ids`, `idx`).
- Follow consistent suffixes and prefixes: `num_<things>` for counts, `<thing>_dim` for widths, `<thing>_ids` for index collections, unit suffixes (`episode_length_s`, `max_force_n`), boolean statements (`is_fixed_base`, `has_delay`), `FooCfg` for configs, `FooSpec` for immutable specs, and verb-led function names (`build_mlp`, `compute_wm_obs`).
- Keep acronyms camel-cased in class names (`ManagerBasedRlEnv`, `IdealPdActuator`), prefix module-private helpers with an underscore, and put `UPPER_SNAKE` constants under imports with a comment when a magic value is non-obvious.

## Types and config dataclasses

- Annotate every parameter and return value, including `-> None`. Use `Literal[...]` for closed string sets, `tuple[...]` for fixed-length config vectors and config defaults, and `collections.abc` (`Callable`, `Sequence`, `Iterable`) for abstract types.
- Narrow `X | None` with `assert x is not None` only when an internal invariant guarantees it (name that invariant in a comment). If a caller can trigger `None`, raise an explicit error instead.
- Store tunable parameters in `@dataclass(kw_only=True)` classes named `<Thing>Cfg`, with `frozen=True` when immutable and `field(default_factory=...)` for nested configs or mutable defaults. Document each field with a string directly under it (including units and special values like `0 disables`), because `tyro` turns those strings into CLI help text.
- Validate config invariants in `__post_init__` so invalid settings fail where the config is created.
- Pair config dataclasses with standalone, importable functions such as `run_train(cfg: TrainCfg)` rather than putting execution logic inside `main()`. Let `main()` parse CLI arguments via `tyro.cli(...)` and call the entry function.
- Build config variants by calling a base factory function and editing the returned object rather than subclassing configs deeply. Return fresh instances from factory functions, and `deepcopy` any config stored and mutated by a class.

## Functions and classes

- Prefer module-level functions for stateless logic. Write a class only when state must persist across calls, and use `@property` instead of `get_x()` for argument-free derived values.
- Keep functions flat and single-purpose (check preconditions early with guard clauses and return early, aiming for at most one level of nesting). When `ruff` flags `C901`, follow the `cyclomatic-complexity` skill.
- Make boolean flags and optional tuning knobs keyword-only (`*, scale_by_dt: bool = True`). Pass arguments by keyword when a call takes multiple values of the same type.
- Order class bodies consistently: class attributes, `__init__`, special methods, then `# Properties.`, `# Methods.`, and `# Private methods.`.

## Docstrings and comments

- Use Google-style docstrings on functions and methods: a concise one-line summary followed by `Args:` and `Returns:` sections that state tensor shapes, units, coordinate frames, and edge-case behavior where relevant. Use plain prose and backticks rather than Sphinx `:class:` markup unless the repository builds Sphinx docs.
- Write comments to explain why or state an invariant, never to restate the next line. Keep comments plain ASCII sentences without em-dashes or arrows, and remove commented-out dead code before finishing.

## Errors and tests

- Raise specific built-in exceptions (`ValueError` for bad values, `RuntimeError` for invalid call order or state, `TypeError` for wrong types, `NotImplementedError` for abstract hooks) with messages naming the actual bad value, the allowed range or options, and the fix when clear.
- Validate inputs at boundaries (`__post_init__`, constructors, public entry points) and trust them deeper in. Do not wrap code in `try` unless handling a specific, expected exception.
- Use `warnings.warn(message, UserWarning, stacklevel=2)` for valid but suspicious settings. Avoid per-step `print` calls inside library code.
- Put tests in `tests/test_<module>.py` as plain functions using pytest fixtures (no test classes), with `@pytest.mark.parametrize` for multi-case checks, `pytest.raises(..., match=...)` for error paths, and `@pytest.mark.slow` for multi-second tests. Run only the relevant test file while iterating.
