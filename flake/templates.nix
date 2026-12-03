# Project dev environments: `nix flake init -t <this flake>#<name>`.
# Hosts pin this flake as `dotfiles` in the registry (modules/common/nix.nix,
# and modules/home/common/registry.nix for standalone Home Manager),
# so `nix flake init -t dotfiles#rust` works from any directory.
{
  flake.templates = {
    default = {
      path = ../templates/project/base;
      description = "Minimal devShell with direnv";
    };
    rust = {
      path = ../templates/project/rust;
      description = "Rust from rust-toolchain.toml (rust-overlay)";
    };
    zig = {
      path = ../templates/project/zig;
      description = "Zig with the matching ZLS";
    };
    node = {
      path = ../templates/project/node;
      description = "Node.js with pnpm";
    };
  };
}
