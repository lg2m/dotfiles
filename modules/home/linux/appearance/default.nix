# GTK / Qt / icons / cursor follow my.theme, so non-terminal apps (Thunar,
# pavucontrol, file pickers, Qt tools) match the rest of the desktop.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.appearance;
  theme = config.my.theme;
  inherit (theme) hex;

  # Kvantum ships rose-pine-<accent> / rose-pine-moon-<accent>.
  kvantumTheme = "${theme.name}-${cfg.accent}";

  # adw-gtk3 is libadwaita's look for GTK3; recolour both GTK3 and GTK4
  # (libadwaita) with named colours instead of shipping a full theme.
  gtkCss = ''
    @define-color accent_color ${hex.${cfg.accent}};
    @define-color accent_bg_color ${hex.${cfg.accent}};
    @define-color accent_fg_color ${hex.base};
    @define-color destructive_color ${hex.love};
    @define-color destructive_bg_color ${hex.love};
    @define-color success_color ${hex.foam};
    @define-color warning_color ${hex.gold};
    @define-color error_color ${hex.love};
    @define-color window_bg_color ${hex.base};
    @define-color window_fg_color ${hex.text};
    @define-color view_bg_color ${hex.surface};
    @define-color view_fg_color ${hex.text};
    @define-color headerbar_bg_color ${hex.base};
    @define-color headerbar_fg_color ${hex.text};
    @define-color headerbar_backdrop_color ${hex.base};
    @define-color sidebar_bg_color ${hex.surface};
    @define-color sidebar_fg_color ${hex.text};
    @define-color card_bg_color ${hex.surface};
    @define-color card_fg_color ${hex.text};
    @define-color dialog_bg_color ${hex.surface};
    @define-color dialog_fg_color ${hex.text};
    @define-color popover_bg_color ${hex.overlay};
    @define-color popover_fg_color ${hex.text};
  '';
in
{
  options.my.appearance = {
    enable = lib.mkEnableOption "themed GTK/Qt/icons/cursor from my.theme";

    accent = lib.mkOption {
      type = lib.types.enum [
        "iris"
        "foam"
        "pine"
        "rose"
        "love"
        "gold"
      ];
      default = "iris";
      description = "Accent colour for GTK, Qt (Kvantum) and icon folders.";
    };

    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Cursor size for XCursor and hyprcursor.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.isLinux;
        message = "my.appearance themes Linux desktops only.";
      }
    ];

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;
      package = pkgs.rose-pine-cursor;
      name = "BreezeX-RosePine-Linux";
      size = cfg.cursorSize;
    };

    gtk = {
      enable = true;
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };
      iconTheme = {
        name = "Papirus-Dark";
        # Papirus propagates breeze-icons (its fallback), whose -dev output
        # drags qtbase-dev and every Qt SQL driver into the profile. Keep only
        # the icon files.
        package = (pkgs.papirus-icon-theme.override { color = "violet"; }).overrideAttrs (_: {
          propagatedBuildInputs = [
            pkgs.hicolor-icon-theme
            (lib.getOutput "out" pkgs.kdePackages.breeze-icons)
          ];
        });
      };
      font = {
        inherit (theme.fonts.sans) name size;
      };
      gtk3.extraCss = gtkCss;
      gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
      gtk4 = {
        inherit (config.gtk) theme;
        extraCss = gtkCss;
        extraConfig.gtk-application-prefer-dark-theme = true;
      };
    };

    dconf.settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
      icon-theme = "Papirus-Dark";
      cursor-theme = config.home.pointerCursor.name;
      cursor-size = cfg.cursorSize;
      font-name = "${theme.fonts.sans.name} ${toString theme.fonts.sans.size}";
      monospace-font-name = "${theme.fonts.mono.name} ${toString theme.fonts.mono.size}";
    };

    qt = {
      enable = true;
      platformTheme.name = "kvantum";
      style.name = "kvantum";
      kvantum = {
        enable = true;
        settings.General.theme = kvantumTheme;
      };
    };

    # rose-pine-kvantum nests themes one level deeper (share/Kvantum/themes/)
    # than qt.kvantum.themes expects, so link the chosen one directly.
    xdg.configFile."Kvantum/${kvantumTheme}".source =
      "${pkgs.rose-pine-kvantum}/share/Kvantum/themes/${kvantumTheme}";
  };
}
