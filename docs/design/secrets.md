---
title: Secrets
description: How a secret gets from an encrypted file in git to a file a service can read.
---

The decision is [ADR 0006](../adr/0006-secrets.md). For procedures, see the
[secrets runbook](../runbook/secrets.md).

## Components

```text
.sops.yaml                   recipients for each file path
secrets/hosts/<host>.yaml    encrypted YAML (values encrypted, keys readable)
secrets/home/<host>.yaml     the same, for standalone Home Manager hosts
secrets/common.yaml          shared by every system host (rare)

modules/common/secrets.nix       my.secrets interface for NixOS and darwin
modules/nixos/secrets.nix        sops-nix NixOS module, plus my.secrets.userPassword
modules/darwin/secrets.nix       sops-nix darwin module
modules/home/common/secrets.nix  my.secrets for standalone Home Manager (user age key)
```

## Keys

| Key | Private half | Can decrypt |
|-----|--------------|-------------|
| `admin` age key | `~/.config/sops/age/keys.txt` on a workstation, backed up in 1Password | everything (for editing) |
| host SSH key (NixOS, darwin) | `/etc/ssh/ssh_host_ed25519_key`, created by sshd | `secrets/hosts/<host>.yaml`, `secrets/common.yaml` |
| user age key (standalone Home Manager) | `~/.config/sops/age/keys.txt` on that machine | `secrets/home/<host>.yaml` |

The public halves go in `.sops.yaml`. A host's recipient is its SSH host key
converted with `ssh-to-age` (`just host-age <host>`).

## The `my.secrets` interface

`my.secrets.enable` turns on by itself once the host's secrets file exists. Until then:

- a host that hasn't been enrolled builds and works normally, and
- every consumer falls back to a hand-placed file.

Adding the file is the single switch that moves a host to sops.

| Option or consumer | Effect | YAML key | Fallback before enrolment |
|--------------------|--------|----------|---------------------------|
| `my.secrets.sshKeys = [ "github" ]` | `~/.ssh/github_ed25519` (mode 0600, owned by the user) | `ssh.github` | keys stay as regular files |
| `my.secrets.userPassword = true` (NixOS) | `hashedPasswordFile` for the primary user | `users.zmeyer.password` | `passwd` |
| `my.networkmanager.merakiVpn.fromSops = true` | NetworkManager VPN env file | `meraki-vpn.env` | `/etc/nm-secrets/meraki-vpn.env` |
| mimir veyr-lang runners (automatic) | runner `tokenFile` | `github-runner.token` | `/etc/github-runner/mimir.token` |
| mimir Waypoint runners (automatic) | runner `tokenFile` | `github-runner.waypoint` | `/etc/idle-ci/github-token` |

Nested YAML keys map to `/`-separated sops-nix names: `ssh.github` becomes
`sops.secrets."ssh/github"`.

For anything else, use sops-nix directly in the host, and pass the path:

```nix
sops.secrets."myservice/api-key" = {
  owner = "myservice";
  restartUnits = [ "myservice.service" ];
};
services.myservice.apiKeyFile = config.sops.secrets."myservice/api-key".path;
```

## Activation flow (NixOS)

1. The system build references the encrypted file, which is copied to the store still
   encrypted.
2. During activation, `sops-install-secrets` decrypts it with the host SSH key into
   `/run/secrets/` (tmpfs, never on disk), with the configured owner and mode.
3. Secrets with `neededForUsers = true` (the login password) are decrypted
   earlier, into `/run/secrets-for-users/`, before users are created.
4. Secrets with a custom `path` (SSH keys) are symlinked there, for example
   `~/.ssh/github_ed25519 → /run/secrets/ssh/github`.
5. Services listed in `restartUnits` restart when their secret changes.

darwin works the same way, through launchd. Standalone Home Manager decrypts in a user
service with the user age key.

## Threat model

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| Repo leaked | none; values are encrypted | private keys never enter git (`.gitignore`: `*.env`, `.tmp_*`) |
| One host compromised | that host's file plus `common.yaml` | per-host files; rotate that host's secrets |
| Admin key lost | secrets can't be edited; hosts still decrypt | 1Password backup; worst case, re-create the files from `/run/secrets` |
| Admin key leaked | all secrets | rotate the admin key and every secret value |
| Host reinstalled | the new host key can't decrypt | re-enrol: `just host-age`, update `.sops.yaml`, run `just secrets-updatekeys` |

## Not managed by sops

- **The thor LUKS keyfile** (`/root/.keys/data.key`) is needed in early boot,
  before activation. TPM2 enrolment (`systemd-cryptenroll --tpm2-device=auto`)
  would remove the keyfile.
- **AI and API tokens** in tool configs. The tools own their mutable config.
