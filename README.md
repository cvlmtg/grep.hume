# grep.hume

[![ci](https://github.com/cvlmtg/grep.hume/actions/workflows/ci.yml/badge.svg)](https://github.com/cvlmtg/grep.hume/actions/workflows/ci.yml)

![grep.hume live grep in the HUME picker](assets/screenshot.png)

Live grep for [HUME](https://github.com/cvlmtg/hume), in the fuzzy picker.
Open the picker, type a pattern, and matches appear as you type.

Uses [`rg`](https://github.com/BurntSushi/ripgrep) when it's on `PATH`,
falling back to `grep`. Any other program can be configured (see below).

## Requirements

- HUME 0.25.0 or later.
- `rg` or `grep` on `PATH` (or another program you configure) — checked at
  load; a missing or misconfigured binary errors immediately instead of
  producing a silently empty picker.

These are the latest commit's requirements. A release's own HUME version is at
the top of its entry in [CHANGELOG.md](CHANGELOG.md).

## Install

Add the plugin to your `init.scm`, pinned to its latest release:

```scheme
(load-plugin! "core:stdlib")
(load-plugin! "cvlmtg/grep.hume" #:ref "v5.0.0")
```

Then, from inside HUME:

```
:plum-install-plugins
:reload-config
```

`:plum-install-plugins` clones the repo *after* `init.scm` has already run,
so the plugin doesn't exist on disk yet at that point — `:reload-config`
re-evaluates `init.scm` now that it does.

To move to a newer release, change the tag, run `:plum-update-plugins`, then
`:reload-config`. [CHANGELOG.md](CHANGELOG.md) lists each release and the HUME
version it needs.

### Latest commit

To run the plugin on HUME's nightly build, or to try its next release before
it is tagged, leave out `#:ref`:

```scheme
(load-plugin! "cvlmtg/grep.hume")
```

`:plum-update-plugins` then pulls the latest commit, and `:reload-config`
loads it. The latest commit can need a HUME newer than the latest release:
see [Requirements](#requirements).

## Usage

| Key   | Command       | Effect |
|-------|---------------|--------|
| `z /` | `grep/picker` | Live-grep, seeded with the primary selection if it's non-collapsed and confined to one line |

Typed commands:

- `:grep` — opens empty.
- `:grep TODO` — opens seeded with `TODO`.

Inside the picker: type to search (each keystroke re-runs the search after a
short debounce), `Up`/`Down`/`Ctrl+p`/`Ctrl+n` move the selection,
`PageUp`/`PageDown` page it, `Ctrl+u`/`Ctrl+d` move it half a page,
`Backspace` edits the pattern, `Enter`/`Ctrl+o` jumps to the match's file,
line, and column in the current pane, `Ctrl+t`/`Ctrl+v`/`Ctrl+s` jump there
in a new tab, a side-by-side split, or a stacked split instead, `Esc`
dismisses (killing the search if one is still running).

Each row shows the file's directory dimmed, its line and column numbers in
color, and the match highlighted, without the line's indentation. A row too
wide for the picker shortens the directory from its front, so the file name,
the location and the match stay in view. Themes set these colors with the
`comment`, `constant.numeric` and `ui.cursor.match.search` scopes; on the
selected row the directory and numbers take the selected row's color.

## Config

```scheme
(load-plugin! "cvlmtg/grep.hume" #:config (hash 'program "grep"))
```

| Key            | Default                                    | Effect |
|----------------|---------------------------------------------|--------|
| `'program`     | `"rg"` if on `PATH`, else `"grep"`          | The search binary. Checked at load — an unresolvable program errors immediately, naming the plugin and the key. |
| `'format`      | `'vimgrep-null` if `'program` is `"rg"`, else `'grep` | Output shape to parse: `'vimgrep-null`, `'vimgrep`, or `'grep` — see [Output shapes](#output-shapes). Set this if you configure a third program, or if you override `'args` to drop `--null` (pair that with `'format 'vimgrep`). |
| `'args`        | rg: `'("--column" "--with-filename" "--no-heading" "--color" "never" "--null" "--smart-case" "-m" "1000" "-M" "512" "--max-columns-preview" "--")`<br>grep: `'("-rnI" "-i" "--exclude-dir=.git" "--color=never" "--")` | Argv placed before the pattern. The pattern and the search root (`.`) are always appended after. `-m`/`-M` bound per-file and per-row cost — see Known limitations. |
| `'debounce-ms` | `120`                                        | Milliseconds to wait after the last keystroke before re-running the search. Must be a non-negative integer. |

### Output shapes

- `'vimgrep-null` — `path\0line:col:text` (rg's `--column --null`,
  NUL-terminated path).
- `'vimgrep` — `path:line:col:text` (same without `--null`; also what rg's
  `--vimgrep` prints).
- `'grep` — `path:line:text` (no column).

## Known limitations

- `'format` is a closed set of three shapes (see [Output
  shapes](#output-shapes)) — a third program needs `'args` set to match
  one of them, and a program whose output matches none of the three can't
  be configured at all. The `'vimgrep` shape (no `--null`) also breaks on a
  literal `:` in the path, the same limitation vim's own `errorformat` has
  for this shape; `'vimgrep-null` doesn't have that problem.
- rg shows one row per matching line: a line with several matches appears
  once, and `Enter` lands on its first match.
- A match is highlighted only when its text is the pattern's, ignoring
  case: a regular expression such as `fo+` finds its rows but highlights
  nothing in them.
- `-m` in the default `'args` caps rows per file searched, not the search
  as a whole — a broadly matching pattern across a large tree can still
  produce many rows. `-M`
  bounds each row's own width instead, showing a truncated preview
  (`--max-columns-preview`) rather than an unusable placeholder — `Enter`
  lands on the real column for a match within the limit, or the preview's
  end for one beyond it.
- Case: rg's default `'args` carry `--smart-case` — an all-lowercase pattern
  matches either case, and typing any uppercase character narrows the search
  to that case. `grep` has no such mode, so its default `'args` carry the
  blunter `-i` instead — always case-insensitive, with no way to narrow by
  case. Both are ordinary flags in `'args`, so overriding that key changes
  or drops this behavior like any other.

## Contributing

Bug reports and pull requests — see [CONTRIBUTING.md](CONTRIBUTING.md). Release
notes are in [CHANGELOG.md](CHANGELOG.md).

This plugin doubles as a minimal reference for a HUME plugin that lives in its own
repository and installs through PLUM — see [PLUGIN-AUTHORING.md](PLUGIN-AUTHORING.md).
