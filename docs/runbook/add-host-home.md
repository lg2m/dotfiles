---
title: Add a Home Manager host
description: Manage only the home directory on a Linux machine whose OS you don't own.
---

This is for machines where someone else owns the OS, such as corporate laptops like
syn0201. The example name is `loki`.

## 1. Install Nix

```sh
curl -L https://nixos.org/nix/install | sh -s -- --daemon
echo 'experimental-features = nix-command flakes' | sudo tee -a /etc/nix/nix.conf
```

## 2. Create the host

```sh
mkdir hosts/loki
cp templates/nixos/home.nix hosts/loki/home.nix
```

In `hosts/loki/home.nix`:

- uncomment `programs.home-manager.enable = true;`
- add machine-specific settings (see `hosts/syn0201/home.nix`), for example
  `my.rex.client.enable = false` on a non-NixOS distro (Rex Rune needs nixGL
  there), and `my.ghostty = { enable = true; installPackage = false; }` if IT
  installs Ghostty.

```nix
# inventory.nix
loki = {
  kind = "home";
  system = "x86_64-linux";
  user = "zmeyer";
  hostKey = null;
  userKey = "<cat ~/.ssh/loki_ed25519.pub on loki>";
  userKeyFile = "loki_ed25519";
  sshFrom = [ ];
  deploy = null;
};
```

To let loki SSH into thor, add `"loki"` to `thor.sshFrom` and switch thor.

```sh
git add -A && just build loki
```

## 3. First switch (on loki)

```sh
git clone git@github.com:lg2m/dotfiles.git ~/Development/repos/github.com/lg2m/dotfiles
cd ~/Development/repos/github.com/lg2m/dotfiles
nix run home-manager -- switch --flake '.#zmeyer@loki' -b backup
```

`-b backup` renames conflicting dotfiles to `*.backup` instead of failing.
From then on, use `just switch`.

## 4. Optional: sops secrets

Standalone Home Manager has no system sops, so it decrypts with a **user** age key:

```sh
# on loki
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
age-keygen -y ~/.config/sops/age/keys.txt     # → the recipient
```

Then follow [Secrets → Enrol a host](secrets.md#enrol-a-host), using
`secrets/home/loki.yaml` and that recipient. Back the key up in 1Password.

## 5. Document it

Add a row to [Hosts](../design/hosts.md).
