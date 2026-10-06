{
  config,
  pkgs,
  dotfilesMutableRoot,
  ...
}: {
  home.file = {
    ".emacs.d".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/emacs";
  };

  home.packages = [
    pkgs.emacs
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

  # Cocoa Emacs runs as a launchd daemon so `emacsclient` always has a warm
  # Emacs to attach to.
  #
  # 1. ProgramArguments points at the app-bundle binary, not
  #    ${pkgs.emacs}/bin/emacs: macOS derives bundle identity from the
  #    executable's enclosing .app, and only the bundle binary gets
  #    org.gnu.Emacs. Without it the `emacsclient -c` GUI frames miss the
  #    org.gnu.Emacs app rule in omniwm/settings.toml and never reach the Emacs
  #    workspace. Home Manager's `/bin/sh -c "... && exec ..."` wrapper keeps
  #    the identity because exec replaces the process image.
  # 2. `enable = isDarwin` rather than `lib.mkIf`: Home Manager filters
  #    disabled agents out before generating any plist, so WSL and NixOS
  #    build nothing and trip no assertion.
  # 3. The store path is interpolated into ProgramArguments, so the daemon
  #    restarts on every Emacs closure bump. That risks unsaved buffers
  #    (auto-save/recovery files survive) but never leaves a stale daemon
  #    running -- the same call as for the window manager in
  #    nix/modules/dev/omniwm.nix.
  # 4. KeepAlive with a long ThrottleInterval handles a socket conflict
  #    without either obvious failure mode. The conflict needs a second Emacs
  #    holding $TMPDIR/emacs$UID/server, such as a hand-started
  #    `emacs --daemon`; the daemon then exits 1 (measured with a second
  #    `--fg-daemon`).
  #
  #    Per launchd.plist(5), `SuccessfulExit = false` restarts on any non-zero
  #    exit, so alone it respawns the daemon every ThrottleInterval (10s by
  #    default) while the other Emacs lives, reloading the whole config each
  #    time. Dropping it stops the spin but loses the self-heal: RunAtLoad has
  #    already fired, and an activation that leaves the plist unchanged skips
  #    the loaded job, so the daemon would stay down until logout or a manual
  #    `launchctl kickstart`.
  #
  #    300s keeps the self-heal (a retry succeeds within five minutes of the
  #    other Emacs quitting) at a thirtieth of the retry cost. Crashed covers
  #    SIGILL/SIGSEGV and friends; a deliberate `kill-emacs` exits zero and
  #    stops the daemon under any of these shapes. `Unable to start daemon`
  #    lands in StandardErrorPath.
  # 5. emacs/init.el skips its own (server-start) on Darwin: a standalone
  #    Emacs.app opened while the daemon was still initialising (minutes after
  #    a switch) took the socket first and the daemon exited 1. The cost is
  #    that a standalone Emacs here never serves emacsclient.
  # 6. LANG is passed explicitly because launchd gives an agent none of the
  #    shell's environment, so home.sessionVariables never reaches the
  #    daemon. Emacs would derive "en_JP.UTF-8" from the macOS region
  #    settings, which is not a real locale. Must track
  #    home.sessionVariables.LANG from nix/modules/shell/zsh.nix so daemon
  #    frames and shell-started Emacs agree on coding systems.
  # 7. COLORTERM is passed for the same reason and under the same contract.
  #    Emacs takes truecolor from COLORTERM, not terminfo (xterm-256color
  #    says colors#256 and Emacs ignores the `RGB' extension). Without it an
  #    `emacsclient -nw' frame is capped at 256 colours and
  #    modus-operandi-tinted's #fbf7f0 background rounds to the flat grey
  #    #eeeeee.
  #
  #    Passing it from the client is not enough: emacsclient forwards
  #    COLORTERM into the frame's environment, but the terminal's colour depth
  #    is fixed by then. It has to be in the daemon's own environment, which
  #    on a Mac means here. Hosts without launchd start the daemon from a
  #    shell via `emacsclient --alternate-editor=', where it is inherited.
  launchd.agents.emacs = {
    enable = pkgs.stdenv.hostPlatform.isDarwin;
    config = {
      ProgramArguments = [
        "${pkgs.emacs}/Applications/Emacs.app/Contents/MacOS/Emacs"
        "--fg-daemon"
      ];
      EnvironmentVariables = {
        LANG = config.home.sessionVariables.LANG;
        COLORTERM = config.home.sessionVariables.COLORTERM;
      };
      RunAtLoad = true;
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
