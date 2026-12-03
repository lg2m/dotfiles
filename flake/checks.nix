# `nix flake check` evaluates (and builds, lazily) every host that targets the
# current system. Darwin hosts are checked on darwin; Linux hosts on Linux.
#
# On top of that, generated app configs are validated by the app (or its
# published schema), so a typo fails `just check` instead of being silently
# ignored at runtime.
{
  self,
  lib,
  inputs,
  ...
}:
let
  # Every Home Manager config with a name, from NixOS, darwin and standalone hosts.
  hmUsers = lib.concatMapAttrs (
    host: cfg:
    lib.mapAttrs' (user: hm: lib.nameValuePair "${host}-${user}" hm) (
      cfg.config.home-manager.users or { }
    )
  ) ((self.nixosConfigurations or { }) // (self.darwinConfigurations or { }));

  hmStandalone = lib.mapAttrs' (
    name: cfg:
    let
      parts = lib.splitString "@" name;
    in
    lib.nameValuePair "${lib.last parts}-${lib.head parts}" cfg.config
  ) (self.homeConfigurations or { });

  allHm = hmUsers // hmStandalone;

  # Evaluate the host templates as stand-in hosts, so a change that breaks a
  # new machine fails here and not on the day one is added. Evaluation only
  # (the drvPath, with its context dropped), so the darwin one runs on Linux
  # and catches darwin breakage such as a package broken on darwin.
  my = import ../lib { inherit inputs; };
  templateHost = kind: system: {
    inherit kind system;
    user = "zmeyer";
    dir = ../templates + "/${kind}";
    hostKey = null;
    userKey = null;
    userKeyFile = "id_ed25519";
    sshFrom = [ ];
    deploy = null;
  };
  nixosTemplate = my.mkNixos "template-nixos" (templateHost "nixos" "x86_64-linux");
  darwinTemplate = my.mkDarwin "template-darwin" (templateHost "darwin" "aarch64-darwin");
  # Both ways to install Nix on a Mac (docs/runbook/add-host-darwin.md).
  darwinTemplateDrvs = map (c: c.config.system.build.toplevel.drvPath) [
    darwinTemplate
    (darwinTemplate.extendModules { modules = [ { my.core.determinateNix = true; } ]; })
  ];
in
{
  perSystem =
    {
      system,
      pkgs,
      config,
      ...
    }:
    let
      forSystem = lib.filterAttrs (_: drv: drv.system == system);
      hmForSystem = lib.filterAttrs (_: hm: hm.home.activationPackage.system == system) allHm;

      nixos = lib.mapAttrs' (
        name: cfg: lib.nameValuePair "nixos-${name}" cfg.config.system.build.toplevel
      ) (self.nixosConfigurations or { });

      darwin = lib.mapAttrs' (
        name: cfg: lib.nameValuePair "darwin-${name}" cfg.config.system.build.toplevel
      ) (self.darwinConfigurations or { });

      home = lib.mapAttrs' (
        name: cfg: lib.nameValuePair "home-${lib.replaceStrings [ "@" ] [ "-" ] name}" cfg.activationPackage
      ) (self.homeConfigurations or { });

      # Parse each generated hyprland.lua with the Hyprland that will run it,
      # so a config the compositor rejects fails `just check` instead of the
      # next boot (0.57 dropped hyprlang without warning).
      hyprlandConfigs = lib.mapAttrs' (
        name: hm:
        let
          hypr = hm.wayland.windowManager.hyprland;
        in
        lib.nameValuePair "hyprland-${name}" (
          pkgs.runCommand "hyprland-verify-${name}" { } ''
            export HOME=$TMPDIR XDG_RUNTIME_DIR=$TMPDIR
            out_log=$(${hypr.finalPackage}/bin/Hyprland --verify-config \
              -c ${hm.xdg.configFile."hypr/hyprland.lua".source} 2>&1 || true)
            if ! grep -q '^config ok$' <<<"$out_log"; then
              echo "$out_log" >&2
              exit 1
            fi
            touch $out
          ''
        )
      ) (lib.filterAttrs (_: hm: hm.wayland.windowManager.hyprland.enable) hmForSystem);

      # Yazi accepts unknown keys without a word (a misspelt option, or icons
      # outside [icon], just don't apply), so check its TOML against the
      # upstream schemas. Prepared for offline use: root-relative `$ref`s
      # become relative paths, and draft-2019 tuple `items` becomes
      # `prefixItems` as the declared draft 2020-12 requires.
      yaziSchemas = pkgs.runCommand "yazi-schemas" { nativeBuildInputs = [ pkgs.jq ]; } ''
        mkdir -p $out/types
        cp ${inputs.yazi-schemas}/schemas/types/*.json $out/types/
        for f in yazi theme keymap vfs; do
          jq 'walk(if type == "object" then
                (if (.items | type) == "array" then .prefixItems = .items | del(.items) else . end)
                | (if (.["$ref"] | type) == "string" then .["$ref"] |= sub("^/schemas/"; "./") else . end)
                | del(.["$id"])
              else . end)' \
            ${inputs.yazi-schemas}/schemas/$f.json > $out/$f.json
        done
      '';

      yaziConfigs = lib.mapAttrs' (
        name: hm:
        let
          files = lib.filterAttrs (n: _: lib.hasPrefix "yazi/" n) hm.xdg.configFile;
          schemaFor = {
            "yazi/yazi.toml" = "yazi";
            "yazi/theme.toml" = "theme";
            "yazi/keymap.toml" = "keymap";
            "yazi/vfs.toml" = "vfs";
          };
          tomls = lib.filterAttrs (n: _: schemaFor ? ${n}) files;
          flavors = lib.mapAttrsToList (_: f: "${f}/flavor.toml") hm.programs.yazi.flavors;
          check = schema: file: ''
            check-jsonschema --force-filetype toml --schemafile ${yaziSchemas}/${schema}.json ${file}
          '';
        in
        lib.nameValuePair "yazi-${name}" (
          pkgs.runCommand "yazi-verify-${name}" { nativeBuildInputs = [ pkgs.check-jsonschema ]; } ''
            ${lib.concatStrings (lib.mapAttrsToList (n: f: check schemaFor.${n} f.source) tomls)}
            ${lib.concatMapStrings (check "theme") flavors}
            touch $out
          ''
        )
      ) (lib.filterAttrs (_: hm: hm.programs.yazi.enable) hmForSystem);

      # Cheap enough for a hosted CI runner: no system closures, no VMs.
      light =
        hyprlandConfigs
        // yaziConfigs
        // lib.optionalAttrs (system == "x86_64-linux") {
          eval-darwin-template = pkgs.writeText "eval-darwin-template" (
            builtins.unsafeDiscardStringContext (lib.concatLines darwinTemplateDrvs)
          );
          eval-nixos-template = pkgs.writeText "eval-nixos-template" (
            builtins.unsafeDiscardStringContext nixosTemplate.config.system.build.toplevel.drvPath
          );
        };

      # treefmt can't parse a justfile, so a broken shebang recipe would only
      # fail when someone runs it. Render each one and let bash parse it.
      justfileRecipes =
        pkgs.runCommand "justfile-recipes"
          {
            nativeBuildInputs = [
              pkgs.just
              pkgs.jq
            ];
          }
          ''
            cp ${../justfile} justfile
            just --dump --dump-format json \
              | jq -r '.recipes[] | select(.shebang) | [.name] + [.parameters[] | select(.default == null and .kind == "singular") | "x"] | join(" ")' \
              | while read -r recipe; do
                # A dry run prints the rendered script on stderr.
                # shellcheck disable=SC2086
                just --set host x --dry-run $recipe 2>&1 | bash -n || {
                  echo "justfile: recipe '$recipe' is not valid bash" >&2
                  exit 1
                }
              done
            touch $out
          '';

      # Full closures and VM tests: `just check` only.
      heavy =
        forSystem (nixos // darwin // home)
        // lib.optionalAttrs (system == "x86_64-linux") {
          waypoint-runner-workspace = import ../tests/waypoint-runner-workspace.nix { inherit pkgs; };
        };
    in
    {
      checks = light // heavy // { justfile = justfileRecipes; };

      # What `just ci` builds: every light check plus formatting. A new check
      # joins CI by being added to `light`.
      packages.ci = pkgs.linkFarm "ci" (
        light
        // {
          inherit (config.checks) treefmt;
          justfile = justfileRecipes;
        }
      );
    };
}
