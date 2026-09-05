{
  config,
  pkgs,
  lib,
  ...
}: let
  # Editor contract: nix/modules/dev/git.nix reads this back out of
  # home.sessionVariables as core.editor.
  #
  # emacsclient attaches to the launchd daemon from nix/modules/dev/emacs.nix,
  # so the frame opens instantly instead of paying a cold Emacs startup on every
  # `git commit`.
  #
  # `--alternate-editor=` (an empty value) makes emacsclient start a daemon
  # itself and reconnect when none is running -- it covers the hosts with no
  # launchd agent (WSL, NixOS). It is the same thing as `-a ''`, spelled
  # without quotes because not every consumer goes through a shell: Claude Code
  # splits the value on spaces and spawns it directly, so a quoted empty
  # argument would reach emacsclient as a literal `''`.
  #
  # Not on Darwin, though. There the daemon is launchd's, and a daemon that
  # emacsclient spawns during a restart (or before the agent is up) takes the
  # socket first; the agent's Emacs then dies with "Another instance of Emacs
  # is running the server" and stays in retry until someone finds and kills
  # the stray one. Falling back to Neovim instead keeps `git commit` working
  # while leaving the socket to launchd.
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
      # VISUAL outranks EDITOR in Claude Code and in plenty of other CLI tools,
      # and programs.neovim.defaultEditor used to set both -- so defining only
      # EDITOR would leave a stale VISUAL=nvim in every shell, tmux server, and
      # long-lived process that predates the switch, and those would keep
      # opening Neovim. Overwrite it rather than relying on it being absent.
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

      # keybindings
      bindkey -e

      # fzf-tab preview
      zstyle ':fzf-tab:complete:*' fzf-preview 'bat --style=numbers --color=always $realpath'

      # ghq repo selector (C-G)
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

      # fzf cd widget (M-c / Alt-c)
      bindkey -r '^[c'
      bindkey '^[c' fzf-cd-widget

      fpath+=("${pkgs.pure-prompt}/share/zsh/site-functions")
      autoload -U promptinit; promptinit
      prompt pure
    '';
  };
}
