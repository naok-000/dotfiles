# dotfiles

## Initial setup

```console
$ sudo nix run nix-darwin -- switch --flake .#kobayashinaotaro
```

## Initial setup (lab Mac mini)

Install Determinate Nix, clone this public repository, and apply the headless
Mac mini profile:

Before the first switch, remove the standalone GUI Tailscale app, empty the
Trash, and reboot as described in Tailscale's macOS variant migration guide.
This prevents the GUI and system variants from running together. Keep a local
console available because the reboot interrupts the current Tailscale path.

```console
$ sudo nix run nix-darwin -- switch --flake .#naotaro-lab-macmini
$ sudo tailscale up --hostname naotaro-lab-macmini --ssh
```

Verify SSH through the new CLI node before removing the old node from the
Tailscale admin console.

The profile manages the system `tailscaled` daemon, the WebDAV launch daemon,
power settings, the same interactive zsh and herdr setup as the main Mac
profile, and a lightweight Home Manager environment for Codex and Claude Code.
Emacs runs as a daemon, terminal `emacsclient` is the default editor for Git and
the agents' external-editor shortcuts, and DDSKK dictionaries are provisioned
under `~/.local/skk`. The profile deliberately does not install Homebrew, GUI
applications, Colima, or Docker.

The WebDAV configuration and data stay outside the Nix store under
`~/services/webdav/`. The profile expects `config.yml` to exist there before
the first switch. Tailscale login, Tailscale Serve, GitHub keys, and agent login
tokens are also machine-local state and are not stored in this repository.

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

## Update (lab Mac mini)

```console
$ sudo darwin-rebuild switch --flake .#naotaro-lab-macmini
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

## SSH keys

Two keys per machine, at **fixed names shared by every profile**. The names are
what make the setup work with no configuration at all, so do not rename them:

| Purpose | Path | Why this name |
| --- | --- | --- |
| GitHub authentication | `~/.ssh/id_ed25519` | An OpenSSH default identity, so `ssh` offers it without an `IdentityFile` line — a fresh machine clones with no `~/.ssh/config` and no agent |
| GitHub commit signing | `~/.ssh/id_ed25519_sign` | Same path on every machine, so `nix/modules/dev/git.nix` needs no per-profile branch |

Set up a new machine:

```console
$ ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -C "$(hostname)"
$ ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_sign -C "$(hostname) signing"
```

Register both at GitHub → Settings → SSH and GPG keys, as **two separate
entries**: the first as an *Authentication key*, the second as a *Signing key*.
A key registered only for authentication will not verify signatures, and the
commit shows up as unverified with no local error.

Git is pointed at the *public* half, `~/.ssh/id_ed25519_sign.pub`, which is how
signing works with no agent running: `ssh-keygen` trims the `.pub` suffix from
the path and loads the private key beside it, consulting an agent only if that
fails.

Leave the signing key without a passphrase. Since the private key is read
directly rather than held by an agent, a passphrase would be prompted for on
every commit.

Private keys are never stored in this repository and are not synchronized
between machines; generate a separate pair on each one. Nothing secret is
committed here — only the path above.

### Migrating a machine that predates the fixed names

Machines set up before this scheme have per-machine key names
(`id_ed25519-github_sign`, `id_ed25519-github_sign_ubuntu`,
`id_ed25519-github_login_mac`, …). Delete this section once every machine has
been through it.

**Rename before applying the profile.** After the switch, Git looks for
`~/.ssh/id_ed25519_sign.pub` immediately, so renaming afterwards leaves every
commit failing to sign in between.

1. Find the keys currently in use, so the right pair gets renamed:

   ```console
   $ git config --get user.signingKey
   $ ssh -G github.com 2>/dev/null | grep -i '^identityfile'
   ```

   `ssh -G` reports the key it would actually offer. A single entry outside the
   stock `id_rsa` / `id_ecdsa` / `id_ed25519` / … list is the authentication key
   this machine is on; seeing that stock list instead means no explicit key is
   configured, and only the rename in step 2 is needed.

2. Rename both pairs, private and public half together:

   ```console
   $ cd ~/.ssh
   $ mv <old-signing-key> id_ed25519_sign && mv <old-signing-key>.pub id_ed25519_sign.pub
   $ mv <old-auth-key> id_ed25519 && mv <old-auth-key>.pub id_ed25519.pub
   ```

   GitHub needs no re-registration: keys are registered by content, not by
   filename.

3. Drop the now-redundant `Host github.com` block from `~/.ssh/config`. The
   authentication key is at a default name, so `IdentityFile` is what this
   change exists to remove.

4. Apply the profile. Standalone Home Manager has no `backupFileExtension`, so
   pass `-b` on Linux:

   ```console
   $ sudo darwin-rebuild switch --flake .#kobayashinaotaro      # macOS
   $ home-manager switch -b backup --flake .#ubuntu             # Linux
   ```

5. On macOS, reload the agent so Keychain holds the key under its new path:

   ```console
   $ ssh-add -D && ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```

6. Verify, then push and confirm GitHub still marks the commit verified:

   ```console
   $ env -u SSH_AUTH_SOCK git commit --allow-empty -m 'signing smoke test'
   $ env -u SSH_AUTH_SOCK ssh -T git@github.com
   $ gh api repos/naok-000/dotfiles/commits/HEAD --jq .commit.verification
   ```

   Unsetting `SSH_AUTH_SOCK` is the point of the first two: they prove signing
   and authentication no longer depend on an agent being alive. A machine with
   no dedicated signing key yet — NixOS-WSL used to resolve one at runtime with
   `ssh-add -L` — needs one generated and registered as above before step 1.

While you are in `~/.ssh`, check for stale keys left over from earlier setups:

```console
$ for f in ~/.ssh/*.pub; do echo "$(ssh-keygen -lf "$f" | awk '{print $2}')  $f"; done
$ gh api /user/keys --jq '.[] | "\(.title)"'
```

A local key whose fingerprint matches nothing registered on GitHub and that no
`~/.ssh/config` entry names is dead weight, and having two similarly named keys
around is how the wrong one ends up in a config.

### Machine-local SSH configuration

`~/.ssh/config` is deliberately *not* managed by Nix. This repository is
public, and the host entries that matter in practice — lab machines, HPC
accounts, internal container names — must not be committed. GitHub needs no
entry there, so what is left is machine-specific by nature.

One caveat from using a default identity name: `~/.ssh/id_ed25519` is offered
to *every* host, not just GitHub. Add `IdentitiesOnly yes` to a host block if
you would rather not present the GitHub key to it, or if the server closes the
connection after too many offered keys.

## Package Management Policy

- CLI and development tools are managed by Nix (`nix/home/packages.nix` and modules).
- Fonts are managed by Nixpkgs through `nix/modules/dev/fonts.nix`.
- GUI apps on workstation profiles are managed by Homebrew Casks declared through `nix-darwin` `homebrew` options.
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
| `naotaro-lab-macmini` | `darwinConfigurations` | `darwin-rebuild` |
| `nixos-wsl` | `nixosConfigurations` + `homeConfigurations` | `nixos-rebuild` then `home-manager` |
| `ubuntu` | `homeConfigurations` | `home-manager` |

Optional package groups are selected per profile through the `features`
attrset in `flake.nix`. The workstation macOS profile enables every group. The
lab Mac mini and both Linux profiles use the lighter headless feature set,
which drops LaTeX, GUI applications, cloud tooling, containers,
virtualization, and embedded tooling. LLM agents stay enabled everywhere.

The same attrset carries `nightlyEditors`, which is off on every profile. Left
off, Neovim comes from the nixpkgs release and is fetched from the binary cache.
Turned on for a profile, Neovim is built from upstream HEAD through
`neovim-nightly-overlay`: expect a full local compile on every input bump, and
an occasional build failure when HEAD is broken.
