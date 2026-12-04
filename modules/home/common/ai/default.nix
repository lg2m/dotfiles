# Home Manager AI tooling, grouped by vendor. Every tool has its own enable.
# agent-context.md is the global instruction file every enabled agent CLI
# reads (opencode, Claude Code, Codex, pi).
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
