# Agent Guide

## What this is

`tsvtool` (repo root, single file) is a Python script that pretty-prints and
converts tabular data (TSV/JSON/YAML/TOML) for terminal/pipeline use. Its
shebang is `#!/usr/bin/env -S uv run --script --quiet` with an inline
[PEP 723](https://peps.python.org/pep-0723/) dependency block, so it runs
standalone via `uv` with no separate install step. `flake.nix` +
`pkgs/tsvtool` package it for Nix, swapping that shebang for a
`python3.withPackages` interpreter at build time (see the `sed` in
`pkgs/tsvtool/default.nix`) -- the Nix package has no runtime dependency on
`uv`.

## Keep the README up to date

Whenever you add/rename/remove a flag or subcommand, or change output
behavior (format detection, coloring, table layout), update `README.md` in
the same change. Don't let it drift from `--help`.

## Working on the script

- Keep the shebang and the PEP 723 dependency block (top-of-file `# ///
  script ... # ///` comment) in sync with actual imports -- if you add a new
  import that needs a package, add it to both the PEP 723 block and
  `pkgs/tsvtool/default.nix`'s `python3.withPackages` list.
- Test standalone first (`./tsvtool ...`, relies on `uv` being installed),
  then rebuild and test the Nix package (`nix build .#tsvtool && result/bin/tsvtool ...`)
  -- the two run under different interpreters, so a Nix-only regression
  (e.g. a dependency version mismatch) won't show up in the standalone run.
- Color/table-width logic depends on `wcwidth` and on stripping vs
  preserving ANSI escapes (`-k`/`--keep`) correctly; when touching that code
  path, test with a real terminal (a pty), not just piped output -- piped
  output always takes the no-color/no-tty branch and won't exercise it.

## Nix packaging

- `pkgs/tsvtool/default.nix` is a plain `stdenvNoCC.mkDerivation`, not
  `buildPythonApplication` -- there's no `pyproject.toml`/package structure
  here, just one file, so it's simpler to `install` it directly and patch
  its shebang than to shoehorn it into the Python package builders.
- If you add a new PyPI dependency to the PEP 723 block, add the matching
  `python3Packages.<name>` to the `withPackages` list in the same change, or
  the Nix build will still succeed (imports aren't checked at build time)
  but fail at runtime.

## Shared CI

- Before changing GitHub Actions, inspect the current guidance in `pschmitt/ci-workflows`. Use `@main` in every `uses:` reference to a shared workflow or action.
