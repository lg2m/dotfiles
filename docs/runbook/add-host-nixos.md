---
title: Add a NixOS host
description: Install NixOS on a new machine and bring it under this flake.
---

The example name is `odin`. Allow about 30 minutes.

## 1. Install NixOS

Use the standard installer (graphical or minimal). Create the user `zmeyer`, and
enable flakes and SSH:

```nix
# /etc/nixos/configuration.nix on the fresh install
nix.settings.experimental-features = [ "nix-command" "flakes" ];
services.openssh.enable = true;
```

For a remote first deploy, add the following setting on the new machine before
rebuilding. This grants `zmeyer` root-equivalent access through the Nix daemon.
The deployment copies locally built paths as `zmeyer` before sudo activates
the system. The managed configuration keeps this setting after the first deploy.

```nix
nix.settings.trusted-users = [ "root" "zmeyer" ];
```

Run `sudo nixos-rebuild switch` and reboot. Join the tailnet with
`sudo tailscale up` (install `pkgs.tailscale` temporarily if needed).

## 2. Create the host (on your workstation)

```sh
cp -r templates/nixos hosts/odin
ssh odin nixos-generate-config --show-hardware-config > hosts/odin/hardware.nix
```

The second command replaces the placeholder `hardware.nix` from the template.
A host that keeps the placeholder fails to evaluate and says so.

Edit `hosts/odin/default.nix`:

- Pick profiles: `workstation` (a person sits at it) or `base` (a server),
  plus a desktop, `docker`, `always-on` and so on.
- Set `system.stateVersion` to the release the installer used: the first two
  components of `ssh odin nixos-version`, for example `"26.05"`. **Never change it
  afterwards.**

Edit `hosts/odin/home.nix` to pick Home Manager profiles, and set `home.stateVersion` to the
same release.

## 3. Add it to the inventory

```nix
# inventory.nix
odin = {
  kind = "nixos";
  system = "x86_64-linux";
  user = "zmeyer";
  hostKey = "<ssh-keyscan -t ed25519 odin | cut -d' ' -f2-3>";
  userKey = null;              # set in step 7 if odin should SSH elsewhere
  userKeyFile = "odin_ed25519";
  sshFrom = [ "thor" ];        # who may SSH into odin
  deploy.target = "zmeyer@odin";
};
```

That entry is enough for thor to reach odin: thor's `userKey` is authorized on
odin, and thor gets a `Host odin` block on its next switch.

## 4. Build it

```sh
git add -A          # flakes only see tracked files
just build odin
just ci
```

## 5. Deploy

The target needs your key for the first deploy. Copy it once with
`ssh-copy-id zmeyer@odin` while password authentication is still on. Before
deploying, check that `ssh zmeyer@odin 'nix store info --json'` reports
`"trusted": true`. Then:

```sh
just deploy-test odin     # a reboot reverts it if SSH or networking breaks
just deploy odin
```

Alternatively, clone the repo on the machine itself and run `just switch` there.

After this, SSH on odin accepts keys only.

## 6. Optional: sops secrets

See [Secrets → Enrol a host](secrets.md#enrol-a-host).

## 7. Optional: odin's own SSH key

If odin should SSH into other machines:

```sh
ssh odin 'ssh-keygen -t ed25519 -f ~/.ssh/odin_ed25519 -C odin -N ""'
ssh odin cat ~/.ssh/odin_ed25519.pub     # → inventory.nix odin.userKey
```

Add `"odin"` to the targets' `sshFrom`, then deploy those targets.

## 8. Document it

Add a row to [Hosts](../design/hosts.md), then commit.
