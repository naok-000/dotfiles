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

The DisplayLink driver sits behind an EULA, so the first `nixos-rebuild` on a
fresh store fails until its zip is added by hand. There is no Nix build of it:
nixpkgs unpacks Synaptics' Ubuntu one, and only the version nixpkgs pins
matches its hash. The URL below is the one the failing build prints, copied
from `pkgs/os-specific/linux/displaylink/default.nix`; when nixpkgs moves to
a newer driver, take the name and URL from that error instead.

```console
$ nix-prefetch-url --name displaylink-620.zip 'https://www.synaptics.com/sites/default/files/exe_files/2025-09/DisplayLink%20USB%20Graphics%20Software%20for%20Ubuntu6.2-EXE.zip'
```

```console
$ sudo nixos-rebuild switch --flake .#naotaro-lifebook-nix
$ nix run home-manager -- switch --flake .#naotaro-lifebook-nix   # first time
$ home-manager switch --flake .#naotaro-lifebook-nix              # afterwards
```

The Echo Dot Max keeps a pairing with this machine only if it ran the key
exchange a phone would (`nix/nixos/lifebook.nix`). Pairing it needs the steps
below; after that, DMS's Bluetooth panel connects it. Forget this machine in
the Alexa app, say "Alexa, pair", and then:

```console
$ sudo hciconfig hci0 lm accept,master
$ bluetoothctl --timeout 420 advertise on &
$ bluetoothctl --timeout 420 scan on &
$ bluetoothctl remove 30:4D:1F:18:8D:95
$ bluetoothctl trust 30:4D:1F:18:8D:95   # once the scan has found it
$ bluetoothctl pair 30:4D:1F:18:8D:95
$ bluetoothctl connect 30:4D:1F:18:8D:95
$ sudo hciconfig hci0 lm accept          # after the pairing mode ends, ~5 min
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

## Removing old generations

Every switch leaves the previous generation behind. Old generations live in
two places, so clean both, then let the store drop what nothing refers to:

```console
$ sudo nix-collect-garbage --delete-older-than 14d   # NixOS / nix-darwin system generations
$ nix-collect-garbage --delete-older-than 14d        # standalone Home Manager and `nix profile`
```

The first covers the profiles under `/nix/var/nix/profiles`, which on the
Macs include Home Manager. The second covers the ones under
`~/.local/state/nix/profiles`, where the standalone Home Manager profiles
(`nixos-wsl`, `naotaro-lifebook-nix`, `ubuntu`) keep theirs; `sudo` alone
would not reach them. The current generation is never removed. Use `-d` in
place of `--delete-older-than 14d` to keep only the current one, at the cost
of having nothing to roll back to.

On NixOS the boot menu keeps listing removed generations until the next
switch; to rewrite it now:

```console
$ sudo /run/current-system/bin/switch-to-configuration boot
```

## SSH keys

Every profile expects these keys on each machine:

| Purpose | Path |
| --- | --- |
| GitHub authentication | `~/.ssh/id_ed25519` |
| GitHub commit signing | `~/.ssh/id_ed25519_sign`, without a passphrase |

Register the signing key at GitHub as a *Signing key*, or commits show as
unverified.

## SSH config

`~/.ssh/config` is written by hand on each machine. Every profile links the
settings shared across machines to `~/.ssh/dotfiles.conf`; end
`~/.ssh/config` with these lines to read them:

```
Match all
Include dotfiles.conf
```

`Match all` closes the preceding host block, which would otherwise make the
`Include` apply to that host only. Being last, the host blocks above it take
precedence. Emacs relies on its connection sharing for TRAMP.
