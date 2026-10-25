# dotfiles

## Profiles

| Profile | Machine | Output | Applied with |
| --- | --- | --- | --- |
| `kobayashinaotaro` | Main Mac | `darwinConfigurations` | `darwin-rebuild` |
| `naotaro-lab-macmini` | Headless lab Mac mini | `darwinConfigurations` | `darwin-rebuild` |
| `nixos-wsl` | NixOS-WSL | `nixosConfigurations` + `homeConfigurations` | `nixos-rebuild` then `home-manager` |
| `naotaro-lifebook-nix` | LIFEBOOK, bare-metal NixOS | `nixosConfigurations` + `homeConfigurations` | `nixos-rebuild` then `home-manager` |
| `ubuntu` | Ubuntu | `homeConfigurations` | `home-manager` |

Clone this repository to `~/workspace/ghq/github.com/naok-000/dotfiles` on
every machine; some configs are linked to that path.

### Main Mac (`kobayashinaotaro`)

```console
$ sudo nix run nix-darwin -- switch --flake .#kobayashinaotaro   # first time
$ sudo darwin-rebuild switch --flake .#kobayashinaotaro          # afterwards
```

### Lab Mac mini (`naotaro-lab-macmini`)

`~/services/webdav/config.yml` must exist before the first switch.

```console
$ sudo nix run nix-darwin -- switch --flake .#naotaro-lab-macmini   # first time
$ sudo darwin-rebuild switch --flake .#naotaro-lab-macmini          # afterwards
```

### NixOS-WSL (`nixos-wsl`)

```console
$ sudo nixos-rebuild switch --flake .#nixos-wsl
$ nix run home-manager -- switch --flake .#nixos-wsl   # first time
$ home-manager switch --flake .#nixos-wsl              # afterwards
```

### LIFEBOOK (`naotaro-lifebook-nix`)

`nix/nixos/lifebook-hardware.nix` is the installed machine's own
`nixos-generate-config --show-hardware-config`, root filesystem UUID included,
so a reinstall has to regenerate it.

```console
$ sudo nixos-rebuild switch --flake .#naotaro-lifebook-nix
$ nix run home-manager -- switch --flake .#naotaro-lifebook-nix   # first time
$ home-manager switch --flake .#naotaro-lifebook-nix              # afterwards
```

### Ubuntu (`ubuntu`)

```console
$ nix run home-manager -- switch --flake .#ubuntu   # first time
$ home-manager switch --flake .#ubuntu              # afterwards
```

## Updating LLM agents

Codex, Claude Code and the other agents come from the `llm-agents` input:

```console
$ nix flake update llm-agents
```

then switch as above.

## SSH keys

Every profile expects these keys on each machine:

| Purpose | Path |
| --- | --- |
| GitHub authentication | `~/.ssh/id_ed25519` |
| GitHub commit signing | `~/.ssh/id_ed25519_sign`, without a passphrase |

Register the signing key at GitHub as a *Signing key*, or commits show as
unverified.
