# AGENTS.md

Dotfiles and system configuration for macOS and Linux, built with Nix flakes,
nix-darwin, NixOS and Home Manager. `README.md` holds the per-profile setup and
apply commands, and the SSH key scheme.

## Where things go

- Profiles live in the `profiles` attrset in `flake.nix`, each with its
  identity and `features`. Every profile loads Home Manager from
  `nix/home/default.nix`.
- SSH keys sit at fixed paths shared by every machine (`~/.ssh/id_ed25519`,
  `~/.ssh/id_ed25519_sign`), outside any profile. Read README.md, "SSH keys",
  before renaming either.
- System level: `nix/darwin/system.nix`; for NixOS, `nix/nixos/common.nix`
  plus one file per host.
- Packages: `nix/home/packages.nix`. CLI and development tools go in the one
  `packages` list, macOS-only ones in `darwinOnlyPackages`, and groups only
  some profiles want behind a `features` flag set per profile in `flake.nix`.
- Which build of a tool: `nix/overlays/default.nix`. Take the plain nixpkgs
  package so it comes from the binary cache; reach for `overrideAttrs` only
  when a local rebuild is genuinely worth it. HEAD/nightly builds go behind a
  `features` flag (`nightlyEditors`).
- Config files: `nix/home/config-files.nix`, with `xdg.configFile` for
  `~/.config` and `home.file` only for dotfiles that must sit in `$HOME`.
- App behavior: `nix/modules/{dev,shell,desktop}/` (editor and development
  tools, shell and CLI tools, the Linux niri session).

## Maintenance

Reach first for what Nix, Home Manager, Emacs, Neovim or the package already
provides. A local helper earns its place only by encoding repository-specific
policy or workflow, and only when it stays simpler than calling the tool
directly; a thin `my/` wrapper around a package command does neither.

## Comments

Comments are English and follow t_wada's split:

| Where | What goes there |
| --- | --- |
| Code | How |
| Tests | What |
| Commit log | Why |
| Code comments | Why not |

"Why not" marks where a later reader would stumble: an obvious-looking
alternative that was rejected, a departure from the de-facto approach, or
unavoidably complex code. Say what would go wrong the other way, usually in
one sentence. Code that is simply the correct, obvious implementation carries
no comment. What the code already says, how the neighbouring code is laid out,
and what it replaced belong to the code and the commit log.

## Verification

Before reporting a change as done, run the checks that apply:

- Nix: `nix fmt`, then `nix flake check`. For system-level changes,
  `darwin-rebuild build --flake .#kobayashinaotaro` — build only; switching is
  the user's step. The flake sees only files Git knows about, so `git add -N`
  new files first.
- Emacs: `emacs --batch -l emacs/init.el` catches load errors only.
- Neovim: `nvim --headless "+qa"` catches config errors.
- After non-trivial implementation changes, run an independent review, such as
  `codex review` or a review subagent that has not seen the implementation
  context. Report what was reviewed and whether findings remain.

Fonts, SKK and appearance are verified only in the GUI. Emacs fonts can be
measured in the running GUI daemon with
`.agents/skills/emacs-font-verification/SKILL.md`; for anything else, report
the change as unverified and give the user exact steps to check.
