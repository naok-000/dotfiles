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

## Initial setup (Ubuntu)

Standalone Home Manager only; there is no system configuration to apply:

```console
$ nix run home-manager -- switch --flake .#ubuntu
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

## Update (Ubuntu)

```console
$ home-manager switch --flake .#ubuntu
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
- Ubuntu 26.04 is used for projects that require apt, a conventional FHS
  layout, or Ubuntu-specific vendor tooling.
- Whether Ubuntu uses Home Manager is decided per machine. Use apt and
  project-local setup instructions where that is enough; apply the `ubuntu`
  profile when the same dotfiles are wanted there.
- Repositories are cloned separately in each distribution and synchronized
  through Git rather than a shared `/mnt/c` working tree.

## Profiles

| Profile | Output | Applied with |
| --- | --- | --- |
| `kobayashinaotaro` | `darwinConfigurations` | `darwin-rebuild` |
| `nixos-wsl` | `nixosConfigurations` + `homeConfigurations` | `nixos-rebuild` then `home-manager` |
| `ubuntu` | `homeConfigurations` | `home-manager` |

Optional package groups are selected per profile through the `features`
attrset in `flake.nix`. macOS enables every group; both Linux profiles share
the same lighter set, which drops LaTeX, GUI applications, cloud tooling,
containers, virtualization, and embedded tooling. LLM agents stay enabled
everywhere.

The same attrset carries `nightlyEditors`, which is off on every profile. Left
off, Neovim comes from the nixpkgs release and is fetched from the binary cache.
Turned on for a profile, Neovim is built from upstream HEAD through
`neovim-nightly-overlay`: expect a full local compile on every input bump, and
an occasional build failure when HEAD is broken.
