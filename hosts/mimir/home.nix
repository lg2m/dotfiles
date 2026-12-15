_: {
  imports = [
    ../../users/zmeyer/home.nix
    ../../profiles/home/dev.nix
    ../../profiles/home/docker.nix
    ../../profiles/desktop/plasma/home.nix
  ];

  my = {
    rex.client.enable = false;
    ai = {
      oai.codex.enable = true;
      pi.enable = true;
    };
    browsers = {
      default = "helium";
      helium.enable = true;
    };
  };

  home.stateVersion = "25.05";
}
