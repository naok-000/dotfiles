# dotfiles

## Initial setup

```console
$ sudo nix run nix-darwin -- switch --flake .#kobayashinaotaro
```

## Initial setup (NixOS-WSL)

Apply the stable NixOS system configuration first, then the standalone
Home Manager profile backed by unstable nixpkgs:

```console
$ sudo nixos-rebuild switch --flake .#nixos-wsl
$ nix run home-manager -- switch --flake .#nixos-wsl
```

## Update

```console
$ sudo darwin-rebuild switch --flake .#kobayashinaotaro
```

## Update (NixOS-WSL)

```console
$ sudo nixos-rebuild test --flake .#nixos-wsl
$ sudo nixos-rebuild switch --flake .#nixos-wsl
$ home-manager switch --flake .#nixos-wsl
```

## Update codex (llm-agents)

```console
$ nix flake update --update-input llm-agents
$ git add . && sudo darwin-rebuild switch --flake .#kobayashinaotaro
```

## Package Management Policy

- CLI and development tools are managed by Nix (`nix/home/packages.nix` and modules).
- Fonts are managed by Nixpkgs through `nix/modules/dev/fonts.nix`.
- GUI apps are managed by Homebrew Casks declared through `nix-darwin` `homebrew` options.
- Avoid installing unmanaged packages with ad-hoc `brew install` where possible.

## WSL policy

- NixOS-WSL is the default development environment.
- Ubuntu 26.04 is reserved for projects that require apt, a conventional
  FHS layout, or Ubuntu-specific vendor tooling.
- Ubuntu is managed with apt and project-local setup instructions only.
  Do not install Nix or Home Manager there.
- Repositories are cloned separately in each distribution and synchronized
  through Git rather than a shared `/mnt/c` working tree.
- Heavy package groups such as LLM agents, LaTeX, GUI applications, cloud
  tooling, containers, virtualization, and embedded tooling are disabled by
  default on the NixOS-WSL profile.
