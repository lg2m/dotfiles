---
title: "0016. Shell shortcuts are abbreviations from a small zle widget"
description: Short words like gp expand in place to the full command before it runs; a few lines in zsh.nix do it instead of a plugin.
---

- Date: 2026-12-08

## Context

Aliases hide the real command: history, the screen and anything copied from
the terminal show `gp`, not `git push`. That's harder to read back, to share
with an agent, and to edit before running (adding `--force-with-lease` to `gp`
means remembering what `gp` is).

## Decision

`my.zsh.abbreviations` maps a word to a command. When that word is in command
position (line start, after `;` `|` `&` `(` `{` or `sudo`) and is followed
by Space or Enter, the widget replaces it with the command. Ctrl+Space inserts
a space without expanding.

The widget is about 20 lines in `modules/home/common/zsh.nix`. Every
abbreviation is also an alias, so syntax highlighting marks it valid and it
still works where the widget doesn't run.

Abbreviations cover multi-word commands from shell history (`gp`, `cr`, `nd`,
`js`). Aliases stay for replacements and one-word helpers (`cat` → `bat`, `l`,
`c`, `mk`).

## Consequences

- History records full commands, so atuin and Ctrl-R search them by their real
  names.
- Adding one is a single line in the attrset; hosts can override an entry.
- The widget owns Space and Enter in the emacs keymap. Anything else that
  rebinds them (a vi-mode switch, another plugin) has to call it.
- No global abbreviations (expanding in any position) or cursor placement
  markers. Add them if a real need comes up.

## Alternatives considered

- **zsh-abbr.** It has more features (global abbreviations, cursor markers,
  runtime `abbr add`) and Home Manager supports it, but it's licensed
  CC-BY-NC-SA plus the Hippocratic licence, which isn't free software, and it
  is far larger than the feature needed here.
- **Plain aliases.** These have the readability problem described above.
- **zsh-abbrev-alias / globalias.** These expand every alias, including
  replacements like `cat` → `bat`, which then shows up in history.
