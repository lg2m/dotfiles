# syn0201: corp-managed Linux laptop, standalone Home Manager.
# The OS, ghostty and desktop are managed by IT; we only own ~.
{ config, pkgs, ... }:
{
  imports = [
    ../../users/zmeyer/home.nix
    ../../profiles/home/dev.nix
    ../../profiles/home/gui.nix
  ];

  my = {
    ghostty = {
      enable = true;
      installPackage = false; # corp-installed; manage config only
    };
    rice.enable = false;
    # Ubuntu has no /run/opengl-driver. Scope Mesa discovery to Rex Rune.
    rex.client.package =
      pkgs.runCommand "rex-rune-ubuntu"
        {
          nativeBuildInputs = [ pkgs.makeWrapper ];
          meta.mainProgram = "rex-rune";
        }
        ''
          mkdir -p $out/bin $out/share/applications
          makeWrapper ${pkgs.rex-rune}/bin/rex-rune $out/bin/rex-rune \
            --set VK_DRIVER_FILES ${pkgs.mesa}/share/vulkan/icd.d
          ln -s ${pkgs.rex-rune}/share/icons $out/share/icons
          substitute ${pkgs.rex-rune}/share/applications/dev.shuv.rex-rune.desktop \
            $out/share/applications/dev.shuv.rex-rune.desktop \
            --replace-fail '${pkgs.rex-rune}/bin/rex-rune' "$out/bin/rex-rune"
        '';
  };

  programs.home-manager.enable = true;

  home = {
    stateVersion = "25.05";
    sessionVariables = {
      SHELL = "${config.home.profileDirectory}/bin/zsh";
    };
    packages = [ pkgs.flameshot ];
  };
}
