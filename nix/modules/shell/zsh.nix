{
  config,
  pkgs,
  lib,
  ...
}: let
  # Editor contract: nix/modules/dev/git.nix reads this back out of
  # home.sessionVariables as core.editor.
  #
  # emacsclient attaches to the launchd daemon from nix/modules/dev/emacs.nix
  # instead of paying a cold Emacs startup on every `git commit`.
  #
  # `--alternate-editor=` (empty) makes emacsclient start a daemon itself when
  # none is running, covering the hosts with no launchd agent (WSL, NixOS). It
  # equals `-a ''` but needs no quotes: Claude Code splits the value on spaces
  # and spawns it directly, so a quoted empty argument would reach emacsclient
  # as a literal `''`.
  #
  # Darwin falls back to Neovim instead: a daemon that emacsclient spawns
  # during a restart takes the socket before launchd's agent, whose Emacs then
  # dies with "Another instance of Emacs is running the server" and retries
  # until someone kills the stray one.
  editorCommand =
    if pkgs.stdenv.hostPlatform.isDarwin
    then "emacsclient -nw --alternate-editor=nvim"
    else "emacsclient -nw --alternate-editor=";
in {
  home.sessionPath =
    [
      "$HOME/.local/bin"
      "$HOME/.cargo/bin"
      "$HOME/.lmstudio/bin"
      "$HOME/.antigravity/antigravity/bin"
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
      "/Library/Frameworks/Python.framework/Versions/3.11/bin"
      "/Applications/WezTerm.app/Contents/MacOS"
    ];

  home.sessionVariables =
    {
      COLORTERM = "truecolor";
      LANG = "en_US.UTF-8";
      EDITOR = editorCommand;
      # VISUAL outranks EDITOR in Claude Code and many other CLI tools, so it
      # must be set too: long-lived shells and tmux servers started before the
      # switch still carry VISUAL=nvim and would keep opening Neovim.
      VISUAL = editorCommand;
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      STM32_PRG_PATH = "/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin";
    };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    dotDir = config.home.homeDirectory;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases =
      {
        vi = "nvim";
        vim = "nvim";
        view = "nvim";
        rm = ''echo "This is not the command you are looking for. Use trash-put instead."; false'';
        tp = "trash-put";
        awsume = ". awsume";
        ls = "eza --icons always";
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
      };

    envExtra = ''
      SHELL_SESSIONS_DISABLE=1
      export ZDOTDIR="$HOME"
      export PATH

      [[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"
    '';

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
      ];
    };

    plugins = [
      {
        name = "zsh-completions";
        src = "${pkgs.zsh-completions}/share/zsh-completions";
      }
      {
        name = "fzf-tab";
        src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
      }
    ];

    initContent = ''

      # Auto-complete function for AWSume
      fpath=(~/.awsume/zsh-autocomplete/ $fpath)

      bindkey -e

      zstyle ':fzf-tab:complete:*' fzf-preview 'bat --style=numbers --color=always $realpath'

      function __fzf_ghq_cd() {
        local src=$(ghq list | fzf --preview "bat --color=always --style=header,grid --line-range :80 $(ghq root)/{}/README.*")
        if [ -n "$src" ]; then
          BUFFER="cd $(ghq root)/$src"
          zle accept-line
        fi
        zle -R -c
      }
      zle -N __fzf_ghq_cd
      bindkey '^G' __fzf_ghq_cd

      bindkey -r '^[c'
      bindkey '^[c' fzf-cd-widget

      fpath+=("${pkgs.pure-prompt}/share/zsh/site-functions")
      autoload -U promptinit; promptinit
      prompt pure
    '';
  };
}
