---
title: "0001. Record decisions as ADRs that are kept current"
description: Structural decisions are written down in docs/adr/, and the set always describes the repo as it is now.
---

- Date: 2026-09-30, revised 2026-12-02

## Context

This repo configures several machines across NixOS, nix-darwin and standalone
Home Manager. Structural choices (where code lives, how secrets work, how
hosts are built) are easy to forget, and easy to wear down one "quick fix" at a
time. Humans and AI agents both need to find the *why* quickly.

An append-only log of decisions, where old records are marked superseded,
turns into archaeology: a reader has to replay history to learn the current
rules.

## Decision

Record structural decisions as short ADRs in `docs/adr/`.

Write one when a change:

- adds or removes a layer, directory convention or kind of flake input,
- changes how secrets, keys, deployment or CI work,
- sets a rule that contributors (human or agent) must follow.

The set describes the **current** design:

- When a decision changes, rewrite its ADR, or delete it and add a new one.
  Don't keep superseded or deprecated records.
- Records may be merged, split and renumbered so the list stays short and
  gap-free. Update links in the same commit.
- Git history is the archive. The commit that changes an ADR says what changed
  and why.

## Consequences

- Reading `docs/adr/` tells you the rules in force today, with no replay.
- Old reasoning is still in `git log -p docs/adr/`, but not on the site.
- Code comments that cite an ADR number must be updated whenever ADRs are renumbered.

## Alternatives considered

- **Classic immutable ADRs (supersede, never edit).** Good for large teams
  auditing history. Here it only adds stale pages.
