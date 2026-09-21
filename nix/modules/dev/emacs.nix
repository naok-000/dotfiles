{
  config,
  pkgs,
  lib,
  features,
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

  # Run Cocoa Emacs as a launchd daemon so `emacsclient` always has a warm
  # Emacs to attach to, instead of paying startup cost (package loads,
  # skk/tree-sitter setup) on every new frame.
  #
  # 1. ProgramArguments points at the app-bundle binary
  #    (Applications/Emacs.app/Contents/MacOS/Emacs), not ${pkgs.emacs}/bin/emacs
  #    -- these are two distinct binaries in the same store path. Only the
  #    bundle binary lives inside a .app whose Info.plist declares
  #    CFBundleIdentifier = org.gnu.Emacs; macOS derives a process's bundle
  #    identity from its executable's enclosing .app, so a daemon started
  #    from bin/emacs has no bundle identifier, and the GUI frames it creates
  #    for `emacsclient -c` would not match the org.gnu.Emacs bundle-ID app
  #    rule in omniwm/settings.toml -- they would never be routed to the
  #    Emacs workspace. Home Manager wraps ProgramArguments in
  #    `/bin/sh -c "/bin/wait4path /nix/store && exec ..."`, and exec
  #    replaces the process image, so bundle identity survives the wrapper.
  # 2. `enable = isDarwin` rather than `lib.mkIf`: Home Manager's launchd
  #    module filters out disabled agents before generating any plist, so
  #    the non-Darwin hosts that import this module (WSL, NixOS) build
  #    nothing and trip no assertion.
  # 3. The store path is interpolated into ProgramArguments even though that
  #    means the daemon restarts on every Emacs closure bump: the plist
  #    changes, so Home Manager's activation boots the agent out and back
  #    in. That trades "unsaved buffers can be lost on a flake bump"
  #    (auto-save/recovery files survive) for never silently running a stale
  #    daemon -- the same call made for the same reason for the window
  #    manager in nix/modules/dev/omniwm.nix.
  # 4. KeepAlive plus a long ThrottleInterval, which together handle a socket
  #    conflict without either of the two obvious failure modes.
  #
  #    The conflict is reachable in normal use: `open Emacs.app` (or a bare
  #    `emacs` from a shell) starts a standalone Emacs, emacs/init.el gives
  #    it a server on $TMPDIR/emacs$UID/server, and a later switch that
  #    changes this plist then tries to bootstrap a daemon against a socket it
  #    cannot have. startup.el:1652 gives up with `(kill-emacs 1)` -- measured:
  #    a second `--fg-daemon` against the live daemon exits 1.
  #
  #    Per launchd.plist(5), `SuccessfulExit = false` restarts the job "in the
  #    inverse condition" of exiting with status zero, i.e. on any non-zero
  #    exit, so on its own it spins the daemon every ThrottleInterval (10s by
  #    default) for as long as the standalone Emacs lives, reloading the whole
  #    config each time. Dropping it stops the spin but loses the self-heal:
  #    RunAtLoad has already fired, nothing else triggers the job on demand,
  #    and an activation that leaves the plist unchanged sees the job as
  #    loaded and skips it -- so the daemon would stay down until logout or a
  #    manual `launchctl kickstart`, silently giving up the warm daemon this
  #    module exists to provide.
  #
  #    Keeping SuccessfulExit and stretching ThrottleInterval to 300s keeps
  #    the self-heal (a retry succeeds within five minutes of the standalone
  #    Emacs quitting) while cutting the retry cost by thirty. Crashed covers
  #    death by SIGILL/SIGSEGV and friends. A deliberate `kill-emacs` exits
  #    zero and stops the daemon under any of these shapes.
  #    `Unable to start daemon` lands in StandardErrorPath for diagnosis.
  # 5. emacs/init.el keeps its own (server-start) on purpose, so a
  #    standalone `emacs` GUI still works; under the daemon it is a no-op
  #    because server-running-p is already true.
  # 6. LANG has to be passed explicitly. launchd gives an agent none of the
  #    shell's environment, so home.sessionVariables never reaches the
  #    daemon; Emacs then derives a locale from the macOS region settings and
  #    gets "en_JP.UTF-8" (English language, Japan region), which is not a
  #    locale that exists, and logs `LANG=en_JP.UTF-8 cannot be used`.
  #    Locale contract: this must track home.sessionVariables.LANG from
  #    nix/modules/shell/zsh.nix, so that a daemon frame and an Emacs
  #    started from the shell agree on coding systems.
  # 7. COLORTERM is passed for the same reason and under the same contract.
  #    Emacs decides how many colours a tty has when it initialises the
  #    terminal, and it takes truecolor from COLORTERM -- terminfo does not
  #    advertise it (xterm-256color says colors#256, and Emacs ignores the
  #    `RGB' extension). Without it an `emacsclient -nw' frame is capped at
  #    256 colours and modus-operandi-tinted's #fbf7f0 background is rounded
  #    to color-255, #eeeeee: a flat grey with none of the cream in it.
  #
  #    Passing it from the client is not enough. emacsclient does forward
  #    COLORTERM into the frame's environment, but the terminal's colour
  #    depth is already fixed by then, so the frame reads "truecolor" and
  #    still draws in 256 colours. It has to be in the daemon's own
  #    environment, which on a Mac means here. Hosts without launchd start
  #    the daemon from a shell via `emacsclient --alternate-editor=', where
  #    it is inherited already.
  # The same warm daemon where this profile owns the desktop session
  # (naotaro-lifebook-nix), as a systemd user service. The other Linux hosts
  # keep starting it lazily from the shell alias in nix/modules/shell/zsh.nix,
  # and pay for a full startup on the first emacsclient after login. LANG and
  # COLORTERM for the reasons in 6 and 7 below: a user service inherits
  # nothing from the shell either. RestartSec for the reason in 4: with
  # another Emacs holding the server socket the daemon exits 1 within two
  # seconds, and systemd's default 100ms delay turns that into a busy loop.
  services.emacs = {
    enable = features.niri;
    startWithUserSession = "graphical";
  };
  systemd.user.services.emacs.Service = lib.mkIf features.niri {
    Environment = [
      "LANG=${config.home.sessionVariables.LANG}"
      "COLORTERM=${config.home.sessionVariables.COLORTERM}"
    ];
    RestartSec = 300;
  };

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
