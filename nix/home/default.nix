{...}: {
  imports = [
    ./packages.nix
    ./config-files.nix
    ../modules/shell/zsh.nix
    ../modules/shell/starship.nix
    ../modules/shell/tmux.nix
    ../modules/shell/lazygit.nix
    ../modules/shell/bat.nix
    ../modules/shell/delta.nix
    ../modules/shell/fzf.nix
    ../modules/shell/direnv.nix
    ../modules/shell/herdr.nix
    ../modules/shell/wezterm.nix
    ../modules/dev/git.nix
    ../modules/dev/agent-skills.nix
    ../modules/dev/emacs.nix
    ../modules/dev/nvim.nix
    ../modules/dev/skk.nix
    # darwin-only; the module guards itself with mkIf.
    ../modules/dev/omniwm.nix
    # Only with features.niri; guarded the same way.
    ../modules/desktop/niri.nix
  ];

  home.stateVersion = "25.11";
  programs.home-manager.enable = true;
  xdg.enable = true;
}
