---
title: "0012. The tailnet is trusted at the firewall; Tailscale ACLs gate it"
description: The NixOS firewall has no tailscale0 rules of its own; tailscaled accepts tailnet traffic and access is controlled in the Tailscale admin.
---

- Date: 2026-12-02

## Context

`my.core` carried `networking.firewall.extraInputRules` accepting
`tailscale0`. That option only applies with the nftables backend, and these
hosts use iptables, so it never did anything. Meanwhile tailnet-only services
(SSH on mimir with `openFirewall = false`, `tailscale serve` for opencode) work.
That's because tailscaled, in its default netfilter mode, inserts a `ts-input`
chain that accepts everything arriving on `tailscale0`.

## Decision

- Don't add NixOS firewall rules for `tailscale0`. Tailnet traffic is
  accepted by tailscaled's own chain.
- Who can reach what on the tailnet is decided by **Tailscale ACLs**, not
  per-host ports.
- Services that should be reachable *only* over the tailnet keep
  `openFirewall = false` and bind as usual. The LAN and WAN stay closed.
- Services that must stay local bind to `127.0.0.1` (as opencode does,
  exposed through `tailscale serve`).

## Consequences

- No dead config: what the firewall module says is what's enforced.
- Every tailnet device the ACLs allow can reach every listening port on these
  hosts. Keep the ACLs tight, and bind sensitive services to localhost.
- Turning on nftables, or setting tailscaled's netfilter mode to `off`, changes
  this behaviour. Revisit this record if that happens.

## Alternatives considered

- **`trustedInterfaces = [ "tailscale0" ]`.** This states the same result in
  NixOS, but duplicates tailscaled.
- **Explicit per-service ports on `tailscale0`.** That only takes effect if
  tailscaled's netfilter mode is off, and it duplicates the ACLs.
