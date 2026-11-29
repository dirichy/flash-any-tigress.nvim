# flash-any-tigress.nvim

[简体中文](README.md)

A Tigress source for [flash-any.nvim](https://github.com/dirichy/flash-any.nvim),
supporting character and phrase search and jumps in Neovim.
It contains characters and phrases, using the same text/code/weight TSV layout as the tiger source.

The 2026.08.14 dictionary has 233,929 distinct text keys, including 130,444
multi-codepoint keys. The update script follows Rime imports and preserves codes, weights and row order,
omitting the stem column. Word generation and dynamic frequency changes are not executed.

## Installation

Requires flash-any.nvim main with the source table interface, Neovim 0.11+ and a C compiler.
This source itself needs no build. With lazy.nvim:

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  build = "lua/flash-any/compiler.lua",
  dependencies = {
    "folke/flash.nvim",
    "dirichy/flash-any-tigress.nvim",
  },
  opts = { sources = { "tigress" } },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
  },
}
```

## Usage

Press `s`, type a code, then press a displayed label to jump. Continue typing to match longer text.

- `dgrn` matches 中国; `drjd` matches 中国人民.
- `zhmn` matches 虎码; `drjdzhmn` matches 中国人民虎码.
- Original character codes still work: `zhh` matches 虎.

Phrases may overlap, must start and end at grapheme boundaries, and cannot cross
lines. Type ASCII literally. Space/semicolon selectors are enabled by default and use original
weights for first/second candidates; bare codes remain valid for every candidate.
Disable selectors with:

```lua
opts = { sources = { { name = "tigress", selection = false } } }
```

The separate `tigress` source does not replace an installed `tiger` source.

## Test and update

```sh
nvim --clean -l tests/run.lua ~/flash-any.nvim /path/to/flash.nvim
python3 scripts/update.py /path/to/tiger.zip
```

Tests require a compiled flash-any.nvim and folke/flash.nvim. If the second path is omitted,
the core's `.dev/flash.nvim` is used. GitHub Actions runs these tests with core main and Flash main.
Tests build the full dictionary and check imports, characters, overlapping phrases,
continuation, selectors and real Flash integration. Updating reads four original
files and writes TSV; `data.json` records original, generated and archive SHA256 hashes. After changing dictionaries
or build rules, bump the source version. Restart Neovim after installing updates; for manual data edits, call `require("flash-any").rebuild()`.

For local development, replace `"dirichy/flash-any-tigress.nvim"` with `{ dir = vim.fn.expand("~/flash-any-tigress.nvim") }`.

Project code: [MIT](LICENSE). Dictionary provenance: [THIRD_PARTY.md](THIRD_PARTY.md).
