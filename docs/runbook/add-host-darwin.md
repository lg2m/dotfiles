---
title: Add a Mac
description: Bring a Mac under this flake with nix-darwin and Home Manager.
---

The example name is `freya`, an Apple Silicon Mac.

## 1. Prepare macOS

1. Finish the setup assistant with the user **zmeyer**, then set the computer name:
   `sudo scutil --set HostName freya; sudo scutil --set LocalHostName freya; sudo scutil --set ComputerName freya`
2. Install the Xcode command line tools: `xcode-select --install`
3. Turn on **System Settings → General → Sharing → Remote Login**. This
   generates `/etc/ssh/ssh_host_ed25519_key`, which sops uses.
4. Install Tailscale from the App Store and log in.

## 2. Install Nix

Pick one, and note which:

| Installer | Command | Then in `hosts/freya/default.nix` |
|-----------|---------|-----------------------------------|
| Upstream (recommended) | `curl -L https://nixos.org/nix/install \| sh -s -- --daemon` | nothing; nix-darwin manages Nix |
| Determinate | `curl -fsSL https://install.determinate.systems/nix \| sh -s -- install` | `my.core.determinateNix = true;` |

With Determinate, nix-darwin doesn't manage Nix. Put the equivalent of
`modules/common/nix.nix` (at least `trusted-users = root zmeyer`) into
`/etc/nix/nix.custom.conf` by hand.

If the installer didn't enable flakes:
`echo 'experimental-features = nix-command flakes' | sudo tee -a /etc/nix/nix.conf`

## 3. Create the host (on your workstation)

```sh
cp -r templates/darwin hosts/freya
```

Review `hosts/freya/default.nix` and `home.nix`. The template sets
`my.ghostty.installPackage = false` because nixpkgs' ghostty is Linux-only, so
install Ghostty.app from ghostty.org.

```nix
# inventory.nix
freya = {
  kind = "darwin";
  system = "aarch64-darwin";
  user = "zmeyer";
  hostKey = "<ssh-keyscan -t ed25519 freya | cut -d' ' -f2-3>";
  userKey = null;
  userKeyFile = "freya_ed25519";
  sshFrom = [ "thor" ];
  deploy = null;          # darwin switches locally
};
```

On Linux, darwin systems can be evaluated but not built:

```sh
git add -A
nix eval --raw .#darwinConfigurations.freya.config.system.build.toplevel.drvPath
```

Commit and push.

## 4. First switch (on the Mac)

```sh
git clone git@github.com:lg2m/dotfiles.git ~/Development/repos/github.com/lg2m/dotfiles
cd ~/Development/repos/github.com/lg2m/dotfiles
sudo nix run nix-darwin -- switch --flake .#freya
```

nix-darwin may refuse to overwrite `/etc/zshrc`, `/etc/bashrc` or
`/etc/nix/nix.conf`. Move them aside as it instructs
(`sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin`) and run it again.

Open a new terminal. From now on, `just switch` runs `nh darwin switch`.

## 5. Optional: sops secrets

See [Secrets → Enrol a host](secrets.md#enrol-a-host). The host key comes from
Remote Login (step 1.3).

## 6. Document it

Add a row to [Hosts](../design/hosts.md).

## Notes

- `system.stateVersion` for nix-darwin is an integer. Keep the template's value.
- Linux-only Home Manager modules (`modules/home/linux/`: Hyprland, the browser
  module) don't exist on a Mac, so setting them is an error, not a silent no-op.
- GUI apps that nixpkgs doesn't package for darwin are installed by hand. If that list
  grows, write an ADR for nix-homebrew.
