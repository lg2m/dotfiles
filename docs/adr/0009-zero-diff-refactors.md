---
title: "0009. Refactors are verified as zero-diff"
description: A change called a refactor must not change any host's derivation; behavioural changes are reviewed with nvd.
---

- Date: 2026-09-30

## Context

Moving files and rewriting glue can quietly change a system.

## Decision

A change labelled *refactor* must not change any host's derivation path
(`system.build.toplevel` or Home Manager `activationPackage`). Verify it:

```sh
just drvs > /tmp/before.txt
# refactor
just drvs | diff /tmp/before.txt - && echo zero-diff
```

When a change is *meant* to change behaviour, review it with
`just diff <host>` (nvd) and say in the commit message what changed.

## Consequences

- Structural and behavioural changes land in separate commits.
- Some refactors need care to stay zero-diff. List-option order follows import
  order, so moving a module can reorder `home.packages`. When that isn't worth
  preserving, reclassify the change as behavioural and review the diff.
