# xAI's Grok Bot desktop app (not in nixpkgs). Upstream ships an AppImage per
# release; bump by reading the feed:
#   curl -s https://api2.cursor.sh/updates/api/download/stable/linux-x64/sand
{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
}:

let
  pname = "grok-bot";
  version = "1.6.0";
  commitSha = "ac942b3e91e8891c45b496c5a401c5be5ca37abd";

  sources = {
    x86_64-linux = {
      arch = "x64";
      hash = "sha256-FKGHoyJM6MpoCAOvwP66MuMunSFEt11cj13Wkb5zDV4=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-whmPuqDzyKy++keXrvSAIcItsvxLts84ARNlkXW7swc=";
    };
  };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "grok-bot: unsupported system ${stdenv.hostPlatform.system}");

  src = fetchurl {
    url = "https://downloads.cursor.com/grokbot/stable/${commitSha}/linux/${source.arch}/Grok_Bot_${version}.AppImage";
    inherit (source) hash;
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -m 444 -D ${contents}/${pname}.desktop $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    cp -r ${contents}/usr/share/icons $out/share/
  '';

  meta = {
    description = "xAI Grok Bot desktop app: AI teammates on a shared cloud computer";
    homepage = "https://docs.x.ai/grok-bot/overview";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = pname;
  };
}
