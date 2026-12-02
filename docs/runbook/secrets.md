---
title: Secrets
description: Edit, add and rotate sops secrets; enrol a host; migrate hand-placed secrets.
---

For the design and threat model, see [Secrets design](../design/secrets.md).

Run everything from the repo root with the devShell loaded (`direnv allow` or
`nix develop`). Editing needs the admin key at `~/.config/sops/age/keys.txt`;
`just my-age` should print the `&admin` recipient from `.sops.yaml`.

## Current state

mimir is enrolled. The other hosts have no secrets file yet, so their consumers read the hand-placed fallbacks.

| Host | Recipient | Next step |
|------|-----------|-----------|
| thor | `&thor` in `.sops.yaml` | create `secrets/hosts/thor.yaml` |
| mimir | `&mimir` in `.sops.yaml` | enrolled: `github-runner.waypoint` |
| syn0201 | – | generate a user age key on syn0201, then the full enrolment |

## Edit a secret

```sh
just secrets-edit secrets/hosts/thor.yaml     # opens $EDITOR on the decrypted YAML
git add secrets/hosts/thor.yaml && git commit -m "secrets(thor): ..."
just switch                                   # or: just deploy <host>
```

sops re-encrypts the file when you save. Services listed in `restartUnits` restart on
the next switch.

## Enrol a host

Do this once per host to move it from hand-placed files to sops.

1. **Get the recipient.**
   - NixOS or darwin: `just host-age <host>` reads the SSH host key (over SSH
     for a remote host).
   - Standalone Home Manager: the user age key (see
     [Add a Home Manager host](add-host-home.md#4-optional-sops-secrets)).
2. **Record it** in `.sops.yaml`: add a key anchor and a `creation_rules`
   entry for `secrets/hosts/<host>.yaml` (or `secrets/home/<host>.yaml`). If the host
   needs common secrets, add the anchor to the `secrets/common.yaml` rule too. Also put
   the SSH host key in `inventory.nix` → `hostKey`.
3. **Create the file** with every secret the host's consumers expect. Once the file
   exists, the automatic consumers (mimir's runner tokens) switch over, so include their
   values from the start:

   ```sh
   just secrets-edit secrets/hosts/<host>.yaml
   ```

4. `git add` the file (flakes only see tracked files), then run `just test`,
   verify, and run `just switch` (remotely: `just deploy-test <host>`, then
   `just deploy <host>`).
5. **Opt into the optional consumers** one at a time ([Migrations](#migrations)).

### Key names

```yaml
# secrets/hosts/<host>.yaml (decrypted view)
ssh:
  github: |
    -----BEGIN OPENSSH PRIVATE KEY-----
    ...
    -----END OPENSSH PRIVATE KEY-----
  codeberg: |
    ...
users:
  zmeyer:
    password: $y$j9T$...          # mkpasswd -m yescrypt
meraki-vpn.env: |                 # thor
  MERAKI_GATEWAY=...
  MERAKI_USER=...
  MERAKI_PASSWORD=...
  MERAKI_PSK=...
github-runner:                    # mimir
  waypoint: github_pat_...        # Waypoint-Interactive organization runners
  lg2m: github_pat_...            # lg2m repository runners (only once lg2mRepos is non-empty)
```

## Migrations

Do these one at a time. For each: add the value, flip the option if there is
one, run `just test`, verify, run `just switch`, and only *then* delete the old file.

### mimir: runner tokens

`hosts/mimir/waypoint-token.nix` switches the Waypoint runners to sops as soon
as `secrets/hosts/mimir.yaml` exists. There's no option to flip.

1. Copy the current Waypoint token into the new file before committing it:

   ```sh
   ssh mimir sudo cat /etc/idle-ci/github-token        # → github-runner.waypoint
   ```

2. `just deploy-test mimir`, then check that both runners are still registered:
   `ssh mimir systemctl status 'github-runner-waypoint-*'`. Also check that they show
   as Idle on GitHub.
3. `just deploy mimir`
4. Remove the old file: `ssh mimir sudo rm -r /etc/idle-ci`

`github-runner.lg2m` is only needed once `lg2mRepos` lists a repository
([CI runners](ci-runners.md#add-an-lg2m-repository)).

### thor: Meraki VPN

1. `sudo cat /etc/nm-secrets/meraki-vpn.env` → paste as a `meraki-vpn.env: |` block.
2. In `hosts/thor/default.nix`: `my.networkmanager.merakiVpn.fromSops = true;`
3. `just test` → `nmcli connection up meraki` works → `just switch`
4. `sudo rm -r /etc/nm-secrets`

### SSH private keys (each host)

1. For each key the host uses (`ls ~/.ssh/*_ed25519`), add it under
   `ssh.<name>`, where `<name>` is the file name without `_ed25519`.
2. In `hosts/<host>/default.nix`:
   `my.secrets.sshKeys = [ "github" "gitlab" "codeberg" ];`
   (on standalone Home Manager, set the same option in `hosts/<host>/home.nix`).
3. **Move the originals aside first**, because sops-nix won't overwrite a regular file:
   `mkdir ~/.ssh/pre-sops && mv ~/.ssh/github_ed25519 ~/.ssh/pre-sops/`
4. `just switch` → `ls -l ~/.ssh/github_ed25519` shows a symlink into
   `/run/secrets/` → `ssh -T git@github.com` works.
5. Once it has also survived a reboot, delete `~/.ssh/pre-sops`.

Public keys (`*.pub`) aren't secret. Keep them as they are, or regenerate them with
`ssh-keygen -y -f ~/.ssh/github_ed25519`.

### Login password (NixOS)

This is risky: a wrong hash locks you out. Keep a root shell open.

1. `mkpasswd -m yescrypt` → add the hash under `users.zmeyer.password`.
2. In `hosts/<host>/default.nix`: `my.secrets.userPassword = true;`
3. `just test`, then **in a second TTY** (Ctrl+Alt+F3) log in with the
   password. Check `sudo -k; sudo true` too.
4. `just switch`.
5. Optional, after it has survived a reboot: `users.mutableUsers = false;` makes
   the repo the only source of passwords, and `passwd` stops working.

## Rotate a secret

Change the value at its source (the GitHub token page, the VPN admin,
`ssh-keygen`), then run `just secrets-edit` and switch or deploy. For SSH keys, also
update the public key wherever it's authorized (`inventory.nix` → `userKey`).

## Add or replace a recipient

- **Host reinstalled** (new host key): run `just host-age <host>`, update the anchor in
  `.sops.yaml` and `hostKey` in the inventory, run `just secrets-updatekeys`, then
  commit and deploy.
- **New admin key** (for example, adding a YubiKey): add a second admin recipient to
  every rule and run `just secrets-updatekeys`. Remove the old key the same way.

`secrets-updatekeys` re-encrypts each file's data key for the new recipients.
The values don't change.

## Lost or leaked admin key

- **Lost:** restore it from 1Password ([one-time setup](index.md#one-time-setup-on-a-workstation)).
  Hosts keep decrypting in the meantime. If the backup is gone too, generate a new key
  (`age-keygen`) and replace `&admin`. Then, on each host, re-create its file from the
  values in `/run/secrets` (`sudo cat`) and encrypt it again.
- **Leaked:** treat every secret as compromised. Create a new admin key, rotate every
  value at its source, re-encrypt, and deploy everywhere.
