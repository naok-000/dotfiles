{pkgs, ...}: {
  imports = [
    ../modules/shell/zsh.nix
    ../modules/shell/bat.nix
    ../modules/shell/fzf.nix
    ../modules/shell/herdr.nix
    ../modules/shell/direnv.nix
    ../modules/shell/ssh.nix
    ../modules/dev/git.nix
    ../modules/dev/emacs.nix
    ../modules/dev/agent-skills.nix
    ../modules/dev/skk.nix
  ];

  home = {
    stateVersion = "25.11";
    packages = with pkgs; [
      eza
      fd
      ghq
      jq
      neovim
      nodejs
      python3
      ripgrep
      trash-cli
      tree
      uv
      llm-agents.claude-code
      llm-agents.codex
    ];
  };

  programs = {
    home-manager.enable = true;

    gh = {
      enable = true;
      settings.git_protocol = "ssh";
    };

    tmux = {
      enable = true;
      prefix = "C-t";
      mouse = true;
      keyMode = "vi";
      terminal = "tmux-256color";
      baseIndex = 1;
      extraConfig = "set -g history-limit 50000";
    };
  };

  xdg.enable = true;
}
