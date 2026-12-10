# Official Ladybird alpha AppImage. nixpkgs' `ladybird` is an unstable source
# snapshot that lags the tagged releases. Bump from the release feed, which
# lists a sha256 per artifact:
#   curl -s https://download.ladybird.org/releases.json | jq '.releases[0]'
{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
}:

let
  pname = "ladybird";
  version = "2026.50.1";

  sources = {
    x86_64-linux = {
      arch = "x86_64";
      hash = "sha256-OwF3iRxHAOBqQXxVo5askiECdvF7XPw9ILm+lwkBIWg=";
    };
    aarch64-linux = {
      arch = "aarch64";
      hash = "sha256-hjaF+8HFEZseFKHxkVQSmqGnCUl7wj0b0uOclwv4i3o=";
    };
  };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "ladybird-bin: unsupported system ${stdenv.hostPlatform.system}");

  src = fetchurl {
    url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-${source.arch}.AppImage";
    inherit (source) hash;
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -m 444 -D ${contents}/usr/share/applications/org.ladybird.Ladybird.desktop \
      $out/share/applications/org.ladybird.Ladybird.desktop
    cp -r ${contents}/usr/share/icons $out/share/
  '';

  meta = {
    description = "Ladybird, an independent web browser (official alpha AppImage)";
    homepage = "https://ladybird.org";
    license = lib.licenses.bsd2;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = pname;
  };
}
