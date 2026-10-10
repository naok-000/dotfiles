# AGENTS.md

Dotfiles and system configuration for macOS and Linux, built with Nix flakes,
nix-darwin, NixOS and Home Manager.

`README.md` is the user's runbook: per-profile setup and apply commands. Take
the command you hand the user from it, and update it when a change alters a
profile, its `features` or a setup step.

## Where things go

- Profiles: the `profiles` attrset in `flake.nix`, each with its identity and
  `features`. Home Manager starts at `nix/home/default.nix`;
  `naotaro-lab-macmini` alone starts at `nix/home/lab-macmini.nix`, which
  carries its own package list and imports only some of the shared modules.
- System level: `nix/darwin/system.nix` and `nix/nixos/common.nix`, plus one
  file per host.
- Packages: `nix/home/packages.nix`, in the list for the tool's group
  (`shellPackages`, `languagePackages`, …). Single-platform tools go in
  `darwinOnlyPackages` or `linuxOnlyPackages`; a group only some profiles want
  goes behind a `features` flag set per profile in `flake.nix`.
- macOS GUI apps: Homebrew casks in `nix/modules/dev/homebrew.nix`. Fonts:
  `nix/modules/dev/fonts.nix`.
- Which build of a tool: `nix/overlays/default.nix`. Take the plain nixpkgs
  package so it comes from the binary cache; reach for `overrideAttrs` only
  when a local rebuild is worth its cost. HEAD/nightly builds go behind a
  `features` flag (`nightlyEditors`).
- Config files: `nix/home/config-files.nix`, with `xdg.configFile` for
  `~/.config` and `home.file` only for dotfiles that must sit in `$HOME`.
  `emacs/`, `karabiner/`, `omniwm/` and `niri/` are linked from this checkout
  (`mkOutOfStoreSymlink`), so an edit there is live at once; every other
  config is a store copy that reaches `$HOME` at the user's next switch.
- Config generated in Nix: a structured format (TOML, JSON, YAML, INI, Lua
  tables) is written as an attribute set, through a Home Manager program
  option or, failing that, `pkgs.formats.*`. Raw text is for scripts and for
  formats with no maintained generator.
- App behavior: `nix/modules/{dev,shell,desktop}/` (editor and development
  tools, shell and CLI tools, the Linux niri session).
- SSH keys sit at fixed paths shared by every machine (`~/.ssh/id_ed25519`,
  `~/.ssh/id_ed25519_sign`), outside any profile. Read README.md, "SSH keys",
  before changing either path.

## Built-ins first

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

Before reporting a change as done, run every check below that the change
touches:

- Nix: `nix fmt`, then `nix flake check`, which evaluates the NixOS systems
  only. Home Manager and nix-darwin modules are evaluated by
  `darwin-rebuild build --flake .#kobayashinaotaro` (build only; switching is
  the user's step). For code only another profile reaches, substitute
  `.#naotaro-lab-macmini`, or evaluate a Linux profile from the Mac with
  `nix eval --raw .#homeConfigurations.<profile>.activationPackage.drvPath`.
  The flake sees only files Git knows about, so `git add -N` new files first.
- Emacs: `emacs --batch -l emacs/init.el` catches load errors only. A new
  package that fails with `Not found` has a stale archive index: see
  `emacs/README.md`, "package.el archive cache".
- Neovim: `XDG_CONFIG_HOME="$PWD" nvim --headless "+qa"` from the repository
  root catches config errors. A bare `nvim` loads the store copy from the last
  switch, not the working tree.
- niri, on the LIFEBOOK: `niri validate`.
- After non-trivial implementation changes, run an independent review, such as
  `codex review` or a review subagent that has not seen the implementation
  context. Report what was reviewed and whether findings remain.

Fonts, SKK and appearance are verified only in the GUI. After changing Emacs
fonts or faces, measure them in the running GUI daemon by following
`.agents/skills/emacs-font-verification/SKILL.md`; for anything else, report
the change as unverified and give the user exact steps to check.
