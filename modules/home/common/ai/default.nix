# Home Manager AI tooling, grouped by vendor. Every tool has its own enable.
{
  imports = [
    ./anthropic.nix
    ./aseprite-mcp.nix
    ./google.nix
    ./herdr.nix
    ./oai.nix
    ./opencode
    ./pi.nix
    ./xai.nix
  ];
}
