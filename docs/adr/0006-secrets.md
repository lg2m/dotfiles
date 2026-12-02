---
title: "0006. Secrets use sops-nix, host SSH keys and per-host files"
description: Secrets are age-encrypted YAML in git, decrypted at activation by each host's SSH host key, with one file per host.
---

- Date: 2026-09-30

## Context

Secrets used to be placed by hand (`/etc/nm-secrets/meraki-vpn.env`, runner
tokens, SSH private keys copied between machines). Rebuilding a machine meant
remembering those steps. A single secrets file encrypted to every host would
mean any compromised machine leaks everything.

## Decision

Use [sops-nix](https://github.com/Mic92/sops-nix) with age.

| Recipient | Private key | Used for |
|-----------|-------------|----------|
| `admin` | `~/.config/sops/age/keys.txt` on a workstation, backed up in 1Password | editing any file |
| each NixOS / darwin host | `/etc/ssh/ssh_host_ed25519_key`, converted with `ssh-to-age` | decrypting at activation |
| each standalone Home Manager host | a user age key at `~/.config/sops/age/keys.txt` | decrypting in Home Manager activation |

Files are scoped by path, and `.sops.yaml` enforces the recipients:

```text
secrets/hosts/<host>.yaml   admin + that host
secrets/home/<host>.yaml    admin + that standalone Home Manager host
secrets/common.yaml         admin + every system host (use sparingly)
```

Modules never read secret values at evaluation time. They pass the decrypted
*path* to the service. A host is enrolled by creating its file:
`my.secrets.enable` defaults to "the file exists", and consumers fall back to
hand-placed files until then.

## Consequences

- NixOS and darwin hosts need no extra key material, because the SSH host key already exists.
- A compromised host leaks only its own file (plus `common.yaml`).
- Reinstalling a host changes its recipient: update `.sops.yaml`, then run
  `just secrets-updatekeys`.
- A secret two hosts need is duplicated into both files.
- Losing the admin key is recoverable only from the 1Password backup. Hosts
  keep decrypting in the meantime.

## Alternatives considered

- **agenix.** A similar model, but one secret per file, and no `updatekeys`.
- **A dedicated age key per host.** That's one more file to provision and back up.
