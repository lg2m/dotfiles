# `nix fmt` / `nix flake check` formatting via treefmt-nix.
{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem = {
    treefmt = {
      projectRootFile = "flake.nix";
      programs = {
        nixfmt.enable = true;
        deadnix.enable = true;
        statix.enable = true;
        shfmt.enable = true;
        shellcheck.enable = true;
      };
      settings.global.excludes = [
        "wallpapers/*"
        "*.lock"
        # Vendored agent skills; reformatting them makes every update conflict.
        ".agents/*"
        "secrets/*"
      ];
      settings.formatter = {
        shellcheck.includes = [
          "scripts/*"
          "*.sh"
        ];
        shfmt.includes = [
          "scripts/*"
          "*.sh"
        ];
      };
      # shfmt >= 3.14 defaults to tabs; keep the repo's 2-space style.
      programs.shfmt.indent_size = 2;
    };
  };
}
