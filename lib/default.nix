# Builders that turn inventory entries into flake configurations.
# See docs/design/architecture.md for the data flow.
{ inputs }:
let
  inherit (inputs.nixpkgs) lib;

  repo = ../.;
  # A typo in the inventory otherwise fails open: an unknown `kind` drops the
  # host from every output, and an unknown `sshFrom` name authorises nobody.
  inventory =
    let
      raw = import (repo + "/inventory.nix");
      kinds = [
        "nixos"
        "darwin"
        "home"
      ];
      problems = lib.concatLists (
        lib.mapAttrsToList (
          name: host:
          lib.optional (
            !lib.elem (host.kind or null) kinds
          ) "${name}: kind must be one of ${lib.concatStringsSep ", " kinds}"
          ++ map (
            from:
            if !(raw ? ${from}) then
              "${name}: sshFrom names \"${from}\", which is not in the inventory"
            else
              "${name}: sshFrom names \"${from}\", which has no userKey"
          ) (lib.filter (from: (raw.${from}.userKey or null) == null) (host.sshFrom or [ ]))
        ) raw
      );
    in
    if problems == [ ] then raw else throw "inventory.nix:\n  ${lib.concatStringsSep "\n  " problems}";

  # The nixpkgs policy, defined once: every pkgs set in this flake (system
  # hosts, standalone Home Manager, `perSystem`) gets this overlay and config.
  overlay = import (repo + "/overlays") { inherit inputs; };
  nixpkgsConfig.allowUnfree = true;
  pkgsFor =
    system:
    import inputs.nixpkgs {
      inherit system;
      overlays = [ overlay ];
      config = nixpkgsConfig;
    };

  # Recursively collect modules under `dir` in a stable (sorted) order.
  # - `<dir>/<name>/default.nix` → the directory is one module (it owns its imports)
  # - `<dir>/<name>/`            → recurse
  # - `<dir>/<name>.nix`         → a module
  # Names starting with `_` are skipped (private helpers, templates).
  importTree =
    dir:
    let
      entries = builtins.readDir dir;
      names = builtins.filter (n: !lib.hasPrefix "_" n) (builtins.attrNames entries);
      go =
        name:
        let
          path = dir + "/${name}";
          type = entries.${name};
        in
        if type == "directory" then
          if builtins.pathExists (path + "/default.nix") then [ path ] else importTree path
        else if type == "regular" && lib.hasSuffix ".nix" name && name != "default.nix" then
          [ path ]
        else
          [ ];
    in
    lib.concatMap go names;

  platformOf = system: if lib.hasSuffix "-darwin" system then "darwin" else "linux";

  # Home Manager module library for a platform (ADR 0003). Sorted by file
  # name so moving a module between common/ and linux/ doesn't reorder list
  # options such as home.packages.
  homeLibrary =
    system:
    lib.sort (a: b: baseNameOf a < baseNameOf b) (
      importTree (repo + "/modules/home/common")
      ++ importTree (repo + "/modules/home/${platformOf system}")
    );

  # System module library for "nixos" or "darwin" (ADR 0003).
  systemLibrary =
    platform: importTree (repo + "/modules/${platform}") ++ importTree (repo + "/modules/common");

  # A host's config directory. `dir` lets checks build a template as a host.
  hostDir = name: host: host.dir or (repo + "/hosts/${name}");

  # Everything a host's Home Manager configuration is built from, whether it
  # runs inside NixOS / nix-darwin or standalone.
  homeModules = name: host: [ (hostDir name host + "/home.nix") ] ++ homeLibrary host.system;

  specialArgsFor = name: host: {
    inherit inputs inventory host;
    hostName = name;
  };

  # Shared shape of NixOS and nix-darwin systems; Home Manager runs as a
  # system module with the system's pkgs.
  systemModules =
    platform: name: host:
    [
      (hostDir name host)
      {
        networking.hostName = name;
        nixpkgs = {
          overlays = [ overlay ];
          config = nixpkgsConfig;
        };
        home-manager = {
          extraSpecialArgs = specialArgsFor name host;
          useGlobalPkgs = true;
          useUserPackages = true;
          # Move an unmanaged file aside instead of failing the activation.
          backupFileExtension = lib.mkDefault "hm-backup";
          users.${host.user}.imports = homeModules name host;
        };
      }
    ]
    ++ systemLibrary platform;

  mkNixos =
    name: host:
    lib.nixosSystem {
      inherit (host) system;
      specialArgs = specialArgsFor name host;
      modules = systemModules "nixos" name host ++ [
        inputs.home-manager.nixosModules.home-manager
      ];
    };

  mkDarwin =
    name: host:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = specialArgsFor name host;
      modules = systemModules "darwin" name host ++ [
        inputs.home-manager.darwinModules.home-manager
        { nixpkgs.hostPlatform = host.system; }
      ];
    };

  mkHome =
    name: host:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = pkgsFor host.system;
      extraSpecialArgs = specialArgsFor name host;
      modules = homeModules name host;
    };

  ofKind = kind: lib.filterAttrs (_: h: h.kind == kind) inventory;
in
{
  inherit
    mkDarwin
    mkNixos
    overlay
    pkgsFor
    ;

  nixosConfigurations = lib.mapAttrs mkNixos (ofKind "nixos");
  darwinConfigurations = lib.mapAttrs mkDarwin (ofKind "darwin");
  homeConfigurations = lib.mapAttrs' (
    name: host: lib.nameValuePair "${host.user}@${name}" (mkHome name host)
  ) (ofKind "home");
}
