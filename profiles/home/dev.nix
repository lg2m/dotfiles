# Development machine: AI tooling, cloud/k8s CLIs, language servers.
{ lib, pkgs, ... }:
{
  imports = [ ./base.nix ];

  my = {
    cli.dev = lib.mkDefault true;
    ai = {
      herdr.enable = lib.mkDefault true;
      opencode.terminal.enable = lib.mkDefault true;
      anthropic.claude-code.enable = lib.mkDefault true;
    };
    rex = {
      enable = lib.mkDefault true;
      server.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;
      agentSkill.enable = lib.mkDefault true;
    };
  };

  home.packages = with pkgs; [
    # Cloud & containers
    awscli2
    k9s
    kubectl
    kubectx
    kubernetes-helm
    kustomize

    # Project tooling
    ast-grep # structural search and rewrite; run as `ast-grep`
    gh
    glab
    just
    linear-cli
    dix # closure diffs for `just diff`
    nix-output-monitor # `just build` pipes through nom when present

    # Language servers (project toolchains belong in per-repo flakes)
    bash-language-server
    dockerfile-language-server
    helm-ls
    just-lsp
    marksman
    nixd
    terraform-ls
    tombi
    vscode-langservers-extracted
    yaml-language-server
  ];
}
