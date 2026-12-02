{ lib, config, ... }:
let
  cfg = config.my.bat;
  theme = config.my.theme;
in
{
  options.my.bat.enable = lib.mkEnableOption "bat (cat with syntax highlighting), themed from my.theme";

  config = lib.mkIf cfg.enable {
    programs.bat = {
      enable = true;
      config = {
        paging = "auto";
        style = "plain,header,grid";
        theme = theme.name;
      };
      themes.${theme.name}.src = theme.tmTheme;
    };
  };
}
