# Flake registry entries for standalone Home Manager hosts. System hosts get
# the same entry from modules/common/nix.nix.
{ lib, host, ... }:
lib.mkIf (host.kind == "home") {
  # `nix flake init -t dotfiles#rust` (flake/templates.nix, ADR 0014).
  nix.registry.dotfiles.to = {
    type = "github";
    owner = "lg2m";
    repo = "dotfiles";
  };
}
