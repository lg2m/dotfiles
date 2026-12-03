{
  description = "lg2m dotfiles: NixOS, nix-darwin and Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Prebuilt nix-index database for `nix-locate`, `,` and command-not-found
    # (re-exported in overlays/default.nix).
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # JSON schemas for yazi's TOML (flake/checks.nix). Pin to the commit that
    # matches the packaged yazi; `nix flake update yazi-schemas` when it bumps.
    yazi-schemas = {
      url = "github:yazi-rs/schemas/0a86623a771139104eba47c87ef669dfb280c61c";
      flake = false;
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [
        ./flake/checks.nix
        ./flake/devshell.nix
        ./flake/hosts.nix
        ./flake/packages.nix
        ./flake/templates.nix
        ./flake/treefmt.nix
      ];
    };
}
