---
title: dotfiles
description: NixOS, nix-darwin and Home Manager configuration for every machine, in one flake.
---

One flake builds every machine: NixOS workstations and servers, Macs
(nix-darwin), and Linux machines where only the home directory is managed
(standalone Home Manager).

```sh
direnv allow     # or: nix develop
just             # list commands
just switch      # apply this machine's configuration
```

## Sections

| Section | Read it when you want to know... |
|---------|----------------------------------|
| [Design](design/index.md) | how the repo works: layers, module rules, hosts, secrets, desktop |
| [Runbook](runbook/index.md) | how to do something: switch, deploy, add a host, manage secrets, recover |
| [Decisions](adr/index.md) | why it's built this way |

New here? Read [Architecture](design/architecture.md), then
[Writing modules](design/modules.md), then the [Runbook](runbook/index.md).

## Keeping docs current

- Docs describe the repo **as it is now**. A change that alters how something
  works updates the page in the same commit. Stale text gets deleted, not
  marked stale.
- Decisions follow [ADR 0001](adr/0001-record-decisions.md): rewrite or
  replace them, and renumber if needed.
- Every page starts with YAML front matter (`title`, `description`), and
  links between pages are relative `.md` paths, so the folder can be published
  as a static site as-is. Each section's landing page is `index.md`.
- Links to code use repository paths in backticks (`hosts/thor/home.nix`),
  not links, so they work both on the site and in an editor.
