---
title: "0004. Modules are inert, namespaced under my.*, and imported wholesale"
description: Every module does nothing until enabled; module libraries are auto-imported, while hosts and profiles import explicitly.
---

- Date: 2026-09-30

## Context

Directories used to be auto-imported with `builtins.readDir`, host
directories included. Dropping a file into a folder could change a host's
behaviour without any trace in its `default.nix`. Custom options lived under
`modules.*`, a name already used by the module system, and names like
`modules.security` read as if they were upstream options.

## Decision

1. **Namespace.** All custom options live under `my.*`, nested by area
   (`my.hyprland.enable`, `my.ai.opencode.terminal.enable`, `my.secrets.sshKeys`).
2. **Inert.** A module declares options and emits config only inside
   `lib.mkIf cfg.enable`. Data-only modules (`my.identity`, `my.theme`) and
   interfaces (`my.secrets`, whose enable follows the secrets file) are the
   exceptions.
3. **No hidden enables.** A module never sets another module's `enable`;
   profiles do that.
4. **Wholesale import.** `lib/` imports every module for the platform
   (`importTree`). Because modules are inert, this is safe, and every option is
   always declared.
5. **Explicit imports elsewhere.** Hosts and profiles list their imports. There's
   no `readDir` in `hosts/` or `profiles/`.

## Consequences

- Reading a host file tells you everything it turns on.
- A new module is available everywhere as soon as it's `git add`-ed, and does
  nothing until something enables it.
- `grep 'my\.'` finds every custom option use.
