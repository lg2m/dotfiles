---
title: "0008. Tooling is just, nh, treefmt-nix, a devShell and CI"
description: One command surface for every platform, formatting enforced by flake checks, and CI that evaluates every host on each push.
---

- Date: 2026-09-30, revised 2026-12-02

## Context

Commands differ per platform (`nixos-rebuild`, `darwin-rebuild`,
`home-manager`) and used to be remembered rather than written down. Checks only ran
when someone remembered to run them.

## Decision

- **`justfile`** is the command surface (`just switch`, `just check`,
  `just deploy mimir`). It reads `kind` from the inventory to pick the right
  tool.
- **nh** does local switching (diffs, `nh clean`).
- **treefmt-nix** powers `nix fmt`: nixfmt, deadnix, statix, shfmt and shellcheck.
  Its check is part of `nix flake check`.
- **The devShell** (`nix develop`, or direnv) provides just, nh, dix, nom,
  sops, age and ssh-to-age.
- **`nix flake check`** evaluates and builds every host for the current
  system, plus the validation checks ([0010](0010-validate-generated-config.md))
  and VM tests. Locally, that's `just check`.
- **CI** (GitHub Actions, `.github/workflows/check.yml`) runs `just ci` on
  every push to `main` and on every pull request, on a GitHub-hosted runner.
  `just ci` evaluates every output for every system and builds the light
  checks (formatting, generated-config validation, both host templates). It
  skips full system closures and VM tests, which are too heavy for a hosted
  runner and need no network.
- **A weekly workflow** (`.github/workflows/update.yml`) runs
  `nix flake update`, then `just ci`, and opens a pull request with the new
  lock file. Nothing reaches `main` without that pull request being merged.

## Consequences

- There's one place to learn commands (`just --list`), and CI runs the same recipe.
- A change that breaks evaluation of any host, formatting or a generated config
  fails CI before anyone switches.
- Building full closures and VM tests remains a local step (`just check`)
  before switching.
- This repo's CI uses a GitHub-hosted runner, not mimir. It's public, it doesn't
  need mimir's capacity for `just ci`, and CI shouldn't depend on the machine
  it deploys to ([0013](0013-ci-runners.md)).
