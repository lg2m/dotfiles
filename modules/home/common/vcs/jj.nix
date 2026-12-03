{ lib, config, ... }:
let
  cfg = config.my.vcs.jj;
  id = config.my.identity;
  reposDir = "${config.home.homeDirectory}/Development/repos";
in
{
  options.my.vcs.jj = {
    enable = lib.mkEnableOption "Jujutsu version control configuration";
    jjui.enable = lib.mkEnableOption "jjui, the Jujutsu TUI" // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    programs.jujutsu = {
      enable = true;
      settings = {
        user = {
          inherit (id) email;
          name = id.fullName;
        };
        # Same per-directory emails as git (my.identity.gitIncludes).
        "--scope" = lib.mapAttrsToList (prefix: email: {
          "--when".repositories = [ "${reposDir}/${prefix}" ];
          user.email = email;
        }) id.gitIncludes;
      };
    };

    programs.jjui.enable = cfg.jjui.enable;
  };
}
