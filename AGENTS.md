# Agent guide

This is a NixOS / nix-darwin / Home Manager flake. Read these before changing anything:

- `docs/design/architecture.md`: layers and directory map
- `docs/design/modules.md`: where code goes, module shape, the `my.*` namespace
- `docs/adr/`: decisions in force. Don't silently undo them; change them
  explicitly (docs/adr/0001-record-decisions.md).

Rules:

- Put code in the most general place that works: `modules/{common,nixos,darwin}`,
  `modules/home/{common,linux,darwin}`. Guard small platform-specific pieces with
  `pkgs.stdenv.hostPlatform.is{Linux,Darwin}`.
- Modules are inert (`lib.mkIf cfg.enable`); profiles use `lib.mkDefault`;
  hosts import explicitly (no `readDir`).
- Never commit plaintext secrets. Use `sops.secrets` / `my.secrets` and pass
  *paths* to services (docs/design/secrets.md).
- New files must be `git add`-ed before flake evaluation can see them.
- Keep docs current in the same change. Delete stale text rather than marking
  it stale. Every docs page has `title`/`description` front matter and uses
  relative `.md` links.

Verify:

```sh
nix fmt                 # format
just ci                 # what CI runs: evaluate every output + light checks
just check              # nix flake check: full builds, VM tests, treefmt
just drvs               # compare before/after for refactors (must be identical)
just diff <host>        # dix diff for behavioral changes
```

Don't run `just switch` / `just deploy` unless asked.
