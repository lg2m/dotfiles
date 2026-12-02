# Hyprland session. ./core is the my.hyprland.* interface, look and feel,
# shared binds/rules and the Lua renderer; the rest are opt-in components.
{
  imports = [
    ./core/options.nix
    ./core/look.nix
    ./core/binds.nix
    ./core/rules.nix
    ./core/render.nix

    ./awww.nix
    ./clipboard.nix
    ./eww
    ./hypridle.nix
    ./hyprlock.nix
    ./mako.nix
    ./plugins.nix
    ./screencast.nix
    ./screenshot.nix
    ./services.nix
    ./thunar.nix
    ./vicinae.nix
  ];
}
