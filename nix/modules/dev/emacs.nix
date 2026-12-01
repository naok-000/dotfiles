{
  config,
  pkgs,
  lib,
  features,
  dotfilesMutableRoot,
  ...
}: let
  # pkgs.emacs is built against X11/Lucid, so under niri it is an XWayland
  # client: the compositor rasterises it at scale 1 and stretches it on the
  # 1.25 panel, and it never sees the Wayland input method. pgtk is the same
  # 31.1 as a native Wayland client. Darwin keeps the Cocoa build, which is
  # the one with the .app the launchd agent below reaches into.
  emacs =
    if features.niri
    then pkgs.emacs-pgtk
    else pkgs.emacs;
in {
  home.file = {
    ".emacs.d".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/emacs";
  };

  home.packages = [
    emacs
  ];

  # Path contract: consumed by emacs/lisp/my-dev.el via treesit-extra-load-path.
  xdg.dataFile."emacs/tree-sitter".source = "${pkgs.emacsPackages.treesit-grammars.with-grammars (grammars:
    with grammars; [
      tree-sitter-python
      tree-sitter-c
      tree-sitter-cpp
      tree-sitter-bash
      tree-sitter-json
      tree-sitter-toml
      tree-sitter-rust
      tree-sitter-go
      tree-sitter-gomod
      tree-sitter-lua
      tree-sitter-yaml
      tree-sitter-dockerfile
      tree-sitter-nix
    ])}/lib";

  # The same warm daemon where this profile owns the desktop session
  # (naotaro-lifebook-nix), as a systemd user service. The other Linux hosts
  # keep starting it lazily from the shell alias in nix/modules/shell/zsh.nix.
  # LANG and COLORTERM for the reasons given on EnvironmentVariables below: a
  # user service inherits nothing from the shell either. RestartSec for the
  # reason given on KeepAlive: with another Emacs holding the server socket
  # the daemon exits 1 within two seconds, and systemd's default 100ms delay
  # turns that into a busy loop.
  services.emacs = {
    enable = features.niri;
    package = emacs;
    startWithUserSession = "graphical";
  };
  systemd.user.services.emacs.Service = lib.mkIf features.niri {
    Environment = [
      "LANG=${config.home.sessionVariables.LANG}"
      "COLORTERM=${config.home.sessionVariables.COLORTERM}"
    ];
    RestartSec = 300;
  };

  # lib.mkIf rather than `enable`: services.emacs above defines this agent
  # with `enable = true` on naotaro-lifebook-nix too, inert there because
  # launchd.enable is false off Darwin.
  launchd.agents.emacs = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    config = {
      # The app-bundle binary, not ${pkgs.emacs}/bin/emacs: macOS derives
      # bundle identity from the enclosing .app, and without org.gnu.Emacs the
      # `emacsclient -c` frames miss the app rule in omniwm/settings.toml.
      #
      # The store path restarts the daemon on every Emacs bump. Unsaved buffers
      # are at risk (auto-save files survive), but a stale daemon never keeps
      # running.
      ProgramArguments = [
        "${pkgs.emacs}/Applications/Emacs.app/Contents/MacOS/Emacs"
        "--fg-daemon"
      ];
      # launchd passes an agent none of the shell's environment.
      # - LANG: Emacs would otherwise derive "en_JP.UTF-8" from the macOS
      #   region settings, which is not a real locale.
      # - COLORTERM: Emacs takes truecolor from COLORTERM, not terminfo, and
      #   fixes the colour depth from the daemon's own environment; the copy
      #   emacsclient forwards arrives too late. Without it an
      #   `emacsclient -nw` frame is capped at 256 colours.
      EnvironmentVariables = {
        LANG = config.home.sessionVariables.LANG;
        COLORTERM = config.home.sessionVariables.COLORTERM;
      };
      RunAtLoad = true;
      # The daemon exits 1 while another Emacs holds the server socket.
      # SuccessfulExit = false alone would then respawn it at the default
      # ThrottleInterval, reloading the whole config every 10s. Dropping it
      # loses the self-heal instead: the daemon stays down until logout or a
      # manual `launchctl kickstart`. 300s keeps the self-heal at a thirtieth
      # of the retry cost.
      KeepAlive = {
        Crashed = true;
        SuccessfulExit = false;
      };
      ThrottleInterval = 300;
      ProcessType = "Interactive";
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/emacs.stdout.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/emacs.stderr.log";
    };
  };
}
