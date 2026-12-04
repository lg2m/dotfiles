# System half of Rex (modules/home/common/rex.nix). Both knobs default to the
# primary user's Home Manager settings, so a host turns Rex on in one place.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.rex;
  user = config.my.core.username;
  hm = config.home-manager.users.${user}.my.rex or { };
in
{
  options.my.rex = {
    linger = lib.mkOption {
      type = lib.types.bool;
      default = (hm.enable or false) && (hm.server.enable or false);
      defaultText = lib.literalExpression "Home Manager's my.rex.server.enable for my.core.username";
      description = ''
        Enable systemd lingering for the primary user, so the personal Rex
        server starts at boot and its sessions survive logout.
      '';
    };

    runeCache = lib.mkOption {
      type = lib.types.bool;
      default = (hm.enable or false) && (hm.client.enable or false);
      defaultText = lib.literalExpression "Home Manager's my.rex.client.enable for my.core.username";
      description = ''
        Trust the rex-rune Cachix cache, so Rex Rune is substituted instead of
        built from source. Only hits while the rex-rune input keeps its own
        nixpkgs pin.
      '';
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.linger { users.users.${user}.linger = true; })
    (lib.mkIf cfg.runeCache {
      nix.settings = {
        extra-substituters = [ "https://rex-rune.cachix.org" ];
        extra-trusted-public-keys = [
          "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E="
        ];
      };
    })
  ];
}
