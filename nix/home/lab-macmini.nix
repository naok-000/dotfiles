{
  config,
  pkgs,
  ...
}: {
  home = {
    stateVersion = "25.11";
    sessionPath = ["$HOME/.local/bin"];
    sessionVariables = {
      LANG = "en_US.UTF-8";
      EDITOR = "vim";
      VISUAL = "vim";
    };
    packages = with pkgs; [
      fd
      ghq
      jq
      nodejs
      python3
      ripgrep
      tree
      uv
      llm-agents.claude-code
      llm-agents.codex
    ];
  };

  programs = {
    home-manager.enable = true;

    zsh = {
      enable = true;
      enableCompletion = true;
      dotDir = config.home.homeDirectory;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
    };

    git = {
      enable = true;
      lfs.enable = true;
      settings = {
        user = {
          name = "naok-000";
          email = "naotaro.kobayashi.000@gmail.com";
        };
        core.editor = "vim";
        gpg.format = "ssh";
        ghq = {
          root = "~/workspace/ghq";
          user = "naok-000";
        };
        url."git@github.com:".insteadOf = "https://github.com/";
        init.defaultBranch = "main";
      };
      signing = {
        signByDefault = true;
        key = "${config.home.homeDirectory}/.ssh/id_ed25519_sign.pub";
      };
    };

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

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };

  xdg.enable = true;
}
