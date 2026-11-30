# tsvtool

[![circus](https://build.brkn.lol/badge/tsvtool.svg)](https://build.brkn.lol/badge/tsvtool)

Pretty-print and convert tabular data (TSV, JSON, YAML, TOML) on the command
line, with sensible auto-detection, per-column colors, and clean table
output -- built for piping into, out of, or between shell scripts.

```console
$ printf 'name\tage\tcity\nAlice\t30\tNYC\nBob\t25\tLA\n' | tsvtool pretty
name   age  city
Alice  30   NYC
Bob    25   LA
```

Per-column colors and a bold header show up automatically on a real
terminal; piped output degrades gracefully to plain aligned text (or pass
`-n`/`--no-color` explicitly).

## Commands

### `pretty` -- pretty-print or convert

```console
$ tsvtool pretty [OPTIONS]
```

Reads TSV (or JSON/YAML/TOML, see `-i`/`--input-format`) from stdin and
renders it as an aligned table by default. Key options:

| Flag | Description |
|---|---|
| `-i, --input-format {auto,tsv,json,yaml,toml}` | Input format (default: `auto`-detect) |
| `-o, --output-format {table,tsv,json,yaml,toml}` | Output format (default: `table`) |
| `-H, --no-header` | Treat input as headerless |
| `--header HEADERS` | Override header columns (comma-separated) |
| `-n, --no-color` | Disable colorized output |
| `-z, --zebra` | Zebra-stripe rows |
| `-E, --allow-empty` | Don't mark empty cells as N/A |
| `-m, --max-length N` | Truncate string fields longer than N |
| `-I, --ignore KEY` | Drop a key from structured (JSON/YAML/TOML) input (repeatable) |
| `-k, --keep` | Preserve existing ANSI escape sequences in values instead of stripping them |

Run `tsvtool pretty --help` for the full list (newline-handling, footer
control, emoji-stripping, and more).

Converting between formats works the same way, just with a different
`-o`:

```console
$ printf 'name\tage\nAlice\t30\n' | tsvtool pretty -o json
[
  {
    "name": "Alice",
    "age": "30"
  }
]
```

### `header` -- render just a header row

```console
$ tsvtool header name age city
$ tsvtool header --bold name age city
```

## Why not just `column -t`?

`column -t` doesn't know about JSON/YAML/TOML, doesn't color anything, and
mishandles embedded ANSI escapes and wide/emoji characters. `tsvtool` is
meant as a drop-in upgrade for scripts that already emit TSV and want nicer
terminal output without pulling in a heavier dependency -- pipe your TSV
into it and get readable, colored tables; pipe something else in and get a
useful error instead of garbage.

## Installation

### Nix flake

```console
$ nix run github:pschmitt/tsvtool -- pretty
```

Or as a flake input:

```nix
{
  inputs.tsvtool.url = "github:pschmitt/tsvtool";

  outputs = { self, nixpkgs, tsvtool, ... }: {
    home.packages = [
      tsvtool.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
```

### Standalone (no Nix)

The `tsvtool` script is a self-contained [PEP 723](https://peps.python.org/pep-0723/)
script -- its shebang (`uv run --script`) makes [uv](https://docs.astral.sh/uv/)
build an ephemeral venv with the right dependencies (`regex`, `wcwidth`,
`rich`, `rich-argparse`, `pyyaml`, `tomli`, `tomli-w`) on first run, cached
after that. Just:

```console
$ curl -o ~/bin/tsvtool https://raw.githubusercontent.com/pschmitt/tsvtool/main/tsvtool
$ chmod +x ~/bin/tsvtool
```

(The Nix package swaps this shebang for a `python3.withPackages` interpreter
at build time instead, so it has no runtime dependency on `uv`.)

## Used by

[declaroid](https://github.com/pschmitt/declaroid) shells out to `tsvtool`
for its `devices`/`diff` table output when it's on `$PATH`, falling back to
plain `column -t` otherwise.

## License

GPL-3.0-or-later. See [LICENSE](./LICENSE).
