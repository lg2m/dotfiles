# Hyprland plugins from nixpkgs (built against the same Hyprland, so no ABI
# drift). Each is opt-in; config is emitted inside `if hl.plugin.<x>` so the
# file still verifies when a plugin fails to load.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.plugins;
  theme = config.my.theme;
  c = theme.colors;
  toLua = lib.generators.toLua { };

  guarded = name: settings: ''
    if hl.plugin.${name} then
      hl.config(${toLua { plugin.${name} = settings; }})
    end
  '';
in
{
  options.my.hyprland.plugins = {
    overview.enable = lib.mkEnableOption "Hyprspace workspace overview (SUPER+O)";
  };

  config = lib.mkIf hyprCfg.enable (
    lib.mkMerge [
      (lib.mkIf cfg.overview.enable {
        my.hyprland = {
          pluginPackages = [ pkgs.hyprlandPlugins.hyprspace ];
          binds = [
            {
              keys = "${hyprCfg.mod} + O";
              dispatcher = ''
                function()
                  if hl.plugin.overview then hl.plugin.overview.toggle() end
                end'';
            }
          ];
        };
        wayland.windowManager.hyprland.extraConfig = guarded "overview" {
          panelColor = "rgba(${c.base}cc)";
          panelBorderColor = "rgba(${c.highlightMed}ff)";
          panelBorderWidth = 1;
          workspaceActiveBackground = "rgba(${c.overlay}cc)";
          workspaceInactiveBackground = "rgba(${c.surface}99)";
          workspaceActiveBorder = "rgba(${c.iris}ff)";
          workspaceInactiveBorder = "rgba(${c.highlightMed}aa)";
          workspaceBorderSize = 2;
          workspaceMargin = theme.gap * 2;
          panelHeight = 220;
          centerAligned = true;
          showNewWorkspace = true;
          showEmptyWorkspace = false;
          autoDrag = true;
          exitOnClick = true;
          switchOnDrop = true;
          hideRealLayers = false;
        };
      })
    ]
  );
}
