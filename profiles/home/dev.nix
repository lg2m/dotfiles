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
      plannotator.enable = lib.mkDefault true;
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
    just
    linear-cli
    nix-output-monitor # `just build` pipes through nom when present
    nvd

    # Language servers (project toolchains belong in per-repo flakes)
    bash-language-server
    dockerfile-language-server
    helm-ls
    marksman
    nil
    nixd
    taplo
    terraform-ls
    tombi
    vscode-langservers-extracted
    yaml-language-server
  ];
}
