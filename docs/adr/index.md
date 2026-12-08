---
title: Architecture decisions
description: Why the repo is shaped the way it is. Every record here is in effect.
---

Architecture Decision Records (ADRs) are short notes on *why* the repo is
shaped the way it is. Every record on this page is a decision that's in
effect today.

| # | Decision |
|---|----------|
| [0001](0001-record-decisions.md) | Record decisions as ADRs that are kept current |
| [0002](0002-layers-and-inventory.md) | Four layers: inventory, hosts, profiles, modules |
| [0003](0003-platform-split.md) | Modules are split by the platform they run on |
| [0004](0004-module-contract.md) | Modules are inert, namespaced under `my.*`, and imported wholesale |
| [0005](0005-profiles.md) | Profiles are imported bundles that set `mkDefault` values; desktops are profile pairs |
| [0006](0006-secrets.md) | Secrets use sops-nix, host SSH keys and per-host files |
| [0007](0007-remote-deploy.md) | Remote deploys use `nixos-rebuild --target-host` |
| [0008](0008-tooling-and-ci.md) | Tooling is just, nh, treefmt-nix, a devShell and CI |
| [0009](0009-zero-diff-refactors.md) | Refactors are verified as zero-diff |
| [0010](0010-validate-generated-config.md) | Generated app configs are validated in flake checks |
| [0011](0011-theme.md) | One theme module, no theming framework |
| [0012](0012-tailnet-firewall.md) | The tailnet is trusted at the firewall; Tailscale ACLs gate it |
| [0013](0013-ci-runners.md) | CI runners on mimir: the same small and large runner for every scope |
| [0014](0014-project-toolchains.md) | Language toolchains live in project flakes, started from templates |
| [0015](0015-rex.md) | Rex is the terminal; Rex Rune keeps its own nixpkgs |
| [0016](0016-shell-abbreviations.md) | Shell shortcuts are abbreviations from a small zle widget |

## Writing one

Copy this shape to `NNNN-short-title.md`, using the next free number:

```markdown
---
title: "NNNN. Title"
description: One sentence stating the decision.
---

- Date: YYYY-MM-DD

## Context

What problem are we solving? What constraints apply?

## Decision

What we chose, stated plainly.

## Consequences

What becomes easier, what becomes harder, what we must now do.

## Alternatives considered

- Option: why not.
```

Then add a row to the table above.
