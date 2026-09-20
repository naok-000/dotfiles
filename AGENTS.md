# AGENTS.md

## Project Overview

This repository is for managing dotfiles and system configuration using Nix, Nix Flakes, and home-manager. The goal is to create a portable and reproducible configuration that can be easily applied to different machines, including both macOS and Linux systems.

## Key Features

- Dotfiles are managed using _Nix_, _Nix Flakes_, and _home-manager_.
- The configuration is designed to be portable and reproducible across different machines, includes macOS and Linux.

## Usage

### Initial Setup

```console
$ sudo nix run nix-darwin -- switch --flake .#kobayashinaotaro
```

### Update

```console
$ git add . && sudo darwin-rebuild -- switch --flake .#kobayashinaotaro
```

See `README.md` for the NixOS-WSL, LIFEBOOK (bare-metal NixOS) and Ubuntu
profiles.

## Quick Guide

- Entry point: `flake.nix`
  - Profiles (`kobayashinaotaro`, `naotaro-lab-macmini`, `ubuntu`,
    `nixos-wsl`, `naotaro-lifebook-nix`) are declared in one `profiles`
    attrset; each carries its identity and features.
  - SSH keys are not part of a profile. Both live at fixed paths shared by
    every machine (`~/.ssh/id_ed25519`, `~/.ssh/id_ed25519_sign`); the signing
    one is wired up in `nix/modules/dev/git.nix`. See README.md, "SSH keys",
    before changing either name.
  - Home Manager is loaded from `nix/home/default.nix` for every profile.
- System-level configuration: `nix/darwin/system.nix`; for NixOS,
  `nix/nixos/common.nix` plus one file per host (`wsl.nix`, `lifebook.nix`)
- Add packages: `nix/home/packages.nix`
  - Put CLI and development tools in a single `packages` list.
  - Keep platform-specific additions in `darwinOnlyPackages`.
  - Groups that only some profiles want go behind a `features` flag, which is
    set per profile in `flake.nix`.
- Choose which build of a tool is used: `nix/overlays/default.nix`
  - Default to the plain nixpkgs package so it comes from the binary cache.
    Avoid `overrideAttrs` unless a local rebuild is genuinely worth it.
  - HEAD/nightly builds go behind a `features` flag set in `flake.nix`
    (`nightlyEditors` today).
- Manage config files: `nix/home/config-files.nix`
  - Use `xdg.configFile` for files under `~/.config`.
  - Use `home.file` only for minimal exceptions (for example dotfiles in `$HOME` root).
- Add or change app behavior: `nix/modules/`
  - `nix/modules/dev/` for editor/development tools.
  - `nix/modules/shell/` for shell and CLI tools.
  - `nix/modules/desktop/` for the Linux desktop session (niri).

## Maintenance Guidelines

- Prefer built-in features, standard library functions, and package-provided APIs over custom helper functions.
- Before adding a new helper, check whether Nix, Home Manager, Emacs, NeoVim, or the relevant package already provides the behavior.
- Add local abstractions only when they clearly reduce repeated complexity and remain simpler than using the existing tool directly.
- Avoid thin `my/` wrappers around package commands. Use local helpers only when they encode real repository-specific policy or workflow.

## Comments

Write comments in English.

Follow t_wada's split of where each kind of explanation belongs:

| Where | What goes there |
| --- | --- |
| Code | How |
| Tests | What |
| Commit log | Why |
| Code comments | Why not |

"Why not" is not a literal phrasing rule. It means: comment the places where a
later reader would stumble — where an obvious-looking alternative was rejected,
where the code departs from the de-facto approach, or where the implementation
is unavoidably complex. Explain what would go wrong the other way.

Do not comment what the code already says. When an implementation is simply the
correct and obvious one, it needs no comment at all — neither a "why" nor a
"why not". Redundant comments are worse than none.

Before reporting a change as done, run the checks that apply:

- Nix: `nix fmt`, then `nix flake check`. For system-level changes,
  `darwin-rebuild build --flake .#kobayashinaotaro` (build only — never switch).
- Emacs: `emacs --batch -l emacs/init.el` catches load errors. It cannot
  verify fonts, faces, or GUI behavior.
- Neovim: `nvim --headless "+qa"` catches config errors.
- After non-trivial implementation changes, run an independent review step
  when available, such as `codex review` or a review subagent.
  Prefer a reviewer that has not seen the implementation context. Report
  what was reviewed and whether any findings remain.

Fonts, SKK, and appearance can only be verified in the GUI. For those, report
the change as unverified and give the user exact steps to check.
