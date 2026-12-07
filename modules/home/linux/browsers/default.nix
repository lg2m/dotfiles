# Web browsers. Each browser has its own enable (my.browsers.<name>.enable);
# `my.browsers.default` picks the one BROWSER, xdg-open and Hyprland launch.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.browsers;

  # Desktop entry and executable for each browser that can be the default.
  browsers = {
    helium = {
      desktop = "helium.desktop";
      exe = lib.getExe cfg.helium.package;
    };
    firefox = {
      desktop = "firefox.desktop";
      exe = lib.getExe config.programs.firefox.finalPackage;
    };
    ladybird = {
      desktop = "org.ladybird.Ladybird.desktop";
      exe = lib.getExe cfg.ladybird.package;
    };
  };

  default = browsers.${cfg.default};
in
{
  imports = [
    ./firefox.nix
    ./helium.nix
    ./ladybird.nix
  ];

  options.my.browsers.default = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum (lib.attrNames browsers));
    default = null;
    example = "helium";
    description = "Browser to set as BROWSER, the xdg http/https handler and the Hyprland browser. It must also be enabled.";
  };

  config = lib.mkIf (cfg.default != null) {
    assertions = [
      {
        assertion = cfg.${cfg.default}.enable;
        message = "my.browsers.default = \"${cfg.default}\" requires my.browsers.${cfg.default}.enable.";
      }
    ];

    home.sessionVariables = {
      BROWSER = default.exe;
      DEFAULT_BROWSER = default.exe;
    };

    my.hyprland.apps.browser = lib.mkDefault default.exe;

    xdg.mimeApps.defaultApplications = lib.genAttrs [
      "text/html"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
    ] (_: default.desktop);
  };
}
