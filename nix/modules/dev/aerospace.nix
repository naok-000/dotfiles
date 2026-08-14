# macOS window management via nix-darwin's `services.aerospace`, running the
# AeroSpace server as a launchd user agent instead of as a macOS login item.
#
# Why a launchd agent instead of `start-at-login`: with `start-at-login`,
# AeroSpace launches its own app bundle at login and keeps running
# indefinitely. A later `home-manager`/`darwin-rebuild switch` that bumps
# the aerospace package swaps the app bundle out from under the
# still-running server, and nothing restarts it. The stale server keeps
# running against the old bundle and silently stops registering newly
# launched applications -- this is exactly what broke Emacs tiling: the
# running server was still 0.21.1 while the CLI had moved to 0.21.2.
# `services.aerospace` instead bakes the resolved package and generated
# config store paths straight into the launchd plist, so
# `darwin-rebuild switch` reloads the agent whenever either one changes.
#
# Trade-off to be aware of: AeroSpace is ad-hoc signed (no Team ID), so macOS
# keys its Accessibility grant on path + cdhash. The agent now launches the
# version-dependent /nix/store path rather than the stable
# ~/Applications/Home Manager Apps path, so a version bump can invalidate the
# grant and must be re-approved in System Settings. The module hardcodes
# KeepAlive = true, and AeroSpace exits when it lacks that permission, so the
# symptom is a respawn loop until the grant is given.
#
# This is a faithful Nix port of aerospace/aerospace.toml. Every key from
# the TOML is ported explicitly (even ones matching module defaults) so the
# equivalence diff against the original stays reviewable, except:
#   - `start-at-login`: omitted; the module asserts it must be false, since
#     launchd (not AeroSpace itself) is what starts the server now.
#   - `after-startup-command`: omitted; it only ran the JankyBorders
#     integration, which never worked (`borders` was never installed) and
#     is being deleted along with nix/theme/aerospace-borders.nix.
{lib, ...}: let
  # h/j/k/l are deliberately absent, matching the TOML exactly: they stay
  # unbound in mode.workspace so they can't shadow the cmd-alt-h/j/k/l focus
  # bindings in mode.main.
  workspaceKeys =
    ["0" "1" "2" "3" "4" "5" "6" "7" "8" "9"]
    ++ ["a" "b" "c" "d" "e" "f" "g" "i" "m" "n" "o" "p" "q" "r" "s" "t" "u" "v" "w" "x" "y" "z"];

  workspaceBindings = lib.listToAttrs (map (k: {
      name = "alt-${k}";
      value = ["workspace ${lib.toUpper k}" "mode main"];
    })
    workspaceKeys);

  moveToWorkspaceBindings = lib.listToAttrs (map (k: {
      name = "alt-shift-${k}";
      value = ["move-node-to-workspace ${lib.toUpper k}" "mode main"];
    })
    workspaceKeys);
in {
  services.aerospace.enable = true;

  services.aerospace.settings = {
    config-version = 2;

    enable-normalization-flatten-containers = true;
    enable-normalization-opposite-orientation-for-nested-containers = true;

    accordion-padding = 30;
    default-root-container-layout = "tiles";
    default-root-container-orientation = "auto";

    on-focused-monitor-changed = ["move-mouse monitor-lazy-center"];
    automatically-unhide-macos-hidden-apps = false;
    persistent-workspaces = [];
    on-mode-changed = [];

    key-mapping.preset = "qwerty";

    gaps = {
      inner.horizontal = 10;
      inner.vertical = 10;
      outer.left = 10;
      outer.bottom = 10;
      outer.top = 10;
      outer.right = 10;
    };

    workspace-to-monitor-force-assignment = {
      "1" = "main";
      "2" = "main";
      "3" = "main";
      "4" = "main";
      "5" = "main";
      "6" = ["EV2780" "secondary"];
      "7" = ["EV2780" "secondary"];
      "8" = ["EV2780" "secondary"];
      "9" = ["EV2780" "secondary"];
      "0" = ["EV2780" "secondary"];
      B = ["EV2780" "secondary"]; # Browsers (Arc, Chrome, Dia)
      C = "main"; # Codex
      E = "main"; # Emacs
      M = ["EV2780" "secondary"]; # Message apps (Slack, Teams, Discord, Outlook, Mail)
      O = ["EV2780" "secondary"]; # Obsidian
      P = ["EV2780" "secondary"]; # PDF (Preview, Skim)
      Q = ["secondary"];
      S = "main"; # Slides (Powerpoint)
      V = "main"; # VSCode
      W = "main"; # WezTerm
      Z = ["EV2780" "main"]; # zotero
    };

    # 'main' binding mode declaration.
    mode.main.binding = {
      cmd-alt-slash = "layout tiles horizontal vertical";
      cmd-alt-comma = "layout accordion horizontal vertical";

      cmd-alt-h = "focus left";
      cmd-alt-j = "focus down";
      cmd-alt-k = "focus up";
      cmd-alt-l = "focus right";

      cmd-alt-shift-h = "move left";
      cmd-alt-shift-j = "move down";
      cmd-alt-shift-k = "move up";
      cmd-alt-shift-l = "move right";

      cmd-alt-minus = "resize smart -50";
      cmd-alt-equal = "resize smart +50";

      alt-tab = "mode workspace";
      cmd-alt-shift-semicolon = "mode service";
    };

    # 'workspace' binding mode declaration. Use alt-tab as a prefix for
    # workspace operations. Generated alt-<k>/alt-shift-<k> bindings cover
    # every plain workspace switch / move; the 13 alt-* keys below override
    # the generated entry with one that also launches/finds the app. Note
    # alt-f and alt-r do NOT switch workspace -- they only run the helper
    # script and return to mode main. alt-shift-* has no exceptions.
    mode.workspace.binding =
      workspaceBindings
      // moveToWorkspaceBindings
      // {
        esc = "mode main";

        alt-b = ["exec-and-forget open /Applications/Vivaldi.app" "workspace B" "mode main"];
        alt-c = ["exec-and-forget open /Applications/Codex.app" "workspace C" "mode main"];
        alt-d = ["exec-and-forget open /Applications/Discord.app" "workspace M" "mode main"];
        alt-e = [''exec-and-forget /bin/sh -lc "exec $HOME/.config/aerospace/open-emacs.sh"'' "workspace E" "mode main"];
        alt-f = [''exec-and-forget /bin/sh -lc "exec $HOME/.config/aerospace/focus-app-here.sh finder"'' "mode main"];
        alt-m = ["exec-and-forget open /Applications/Slack.app" "workspace M" "mode main"];
        alt-o = ["exec-and-forget open /Applications/Obsidian.app" "workspace O" "mode main"];
        alt-r = [''exec-and-forget /bin/sh -lc "exec $HOME/.config/aerospace/focus-app-here.sh emacs"'' "mode main"];
        alt-s = ["exec-and-forget open /Applications/Powerpoint.app" "workspace S" "mode main"];
        alt-t = [''exec-and-forget open /Applications/Microsoft\ Teams.app'' "workspace M" "mode main"];
        alt-v = [''exec-and-forget open /Applications/Visual\ Studio\ Code.app'' "workspace V" "mode main"];
        alt-w = [''exec-and-forget open ~/Applications/Home\ Manager\ Apps/WezTerm.app'' "workspace W" "mode main"];
        alt-z = ["exec-and-forget open /Applications/Zotero.app" "workspace Z" "mode main"];

        alt-tab = ["workspace-back-and-forth" "mode main"];
        alt-shift-tab = ["move-workspace-to-monitor --wrap-around next" "mode main"];
      };

    # 'service' binding mode declaration.
    mode.service.binding = {
      esc = ["reload-config" "mode main"];
      r = ["flatten-workspace-tree" "mode main"]; # reset layout
      f = ["layout floating tiling" "mode main"]; # Toggle between floating and tiling layout
      backspace = ["close-all-windows-but-current" "mode main"];

      cmd-alt-shift-h = ["join-with left" "mode main"];
      cmd-alt-shift-j = ["join-with down" "mode main"];
      cmd-alt-shift-k = ["join-with up" "mode main"];
      cmd-alt-shift-l = ["join-with right" "mode main"];
    };

    # move some apps to specific workspaces
    on-window-detected = [
      # Workspace 1: setting
      {
        "if".app-id = "com.apple.systempreferences";
        run = "move-node-to-workspace 1";
      }

      # Workspace B: Browsers
      ## dia
      {
        "if".app-id = "company.thebrowser.dia";
        run = "move-node-to-workspace B";
      }
      ## Arc
      {
        "if".app-id = "company.thebrowser.Browser";
        run = "move-node-to-workspace B";
      }
      ## Chrome
      {
        "if".app-id = "com.google.Chrome";
        run = "move-node-to-workspace B";
      }
      ## Zen
      {
        "if".app-id = "app.zen-browser.zen";
        run = "move-node-to-workspace B";
      }
      ## Vivaldi
      {
	"if".app-id = "com.vivaldi.Vivaldi";
	run = "move-node-to-workspace B";
      }

      # Workspace C: Codex
      {
        "if".app-id = "com.openai.codex";
        run = "move-node-to-workspace C";
      }

      # workspace E: Emacs
      {
        "if".app-id = "org.gnu.Emacs";
        run = "move-node-to-workspace E";
      }

      # Workspace F: finder
      {
        "if".app-id = "com.apple.finder";
        run = "layout floating";
      }

      # Workspace M: message apps
      ## discord
      {
        "if".app-id = "com.hnc.Discord";
        run = ["move-node-to-workspace M"];
      }
      ## teams
      {
        "if".app-id = "com.microsoft.teams";
        run = ["move-node-to-workspace M" "layout accordion horizontal vertical"];
      }
      ## slack
      {
        "if".app-id = "com.tinyspeck.slackmacgap";
        run = ["move-node-to-workspace M" "layout accordion horizontal vertical"];
      }
      ## outlook
      {
        "if".app-id = "com.microsoft.Outlook";
        run = ["move-node-to-workspace M" "layout accordion horizontal vertical"];
      }
      ## Apple Mail
      {
        "if".app-id = "com.apple.mail";
        run = ["move-node-to-workspace M" "layout accordion horizontal vertical"];
      }

      # Workspace O: obsidian
      {
        "if".app-id = "md.obsidian";
        run = ["move-node-to-workspace O" "layout accordion horizontal vertical"];
      }

      # Workspace P: PDF
      ## Preview
      {
        "if".app-id = "com.apple.Preview";
        run = "move-node-to-workspace P";
      }
      ## Skim
      {
        "if".app-id = "net.sourceforge.skim-app.skim";
        run = "move-node-to-workspace P";
      }

      # Workspace S: Slides
      {
        "if".app-id = "com.microsoft.Powerpoint";
        run = "move-node-to-workspace S";
      }

      # workspace V: VSCode
      {
        "if".app-id = "com.microsoft.VSCode";
        run = "move-node-to-workspace V";
      }

      # workspace W: wezterm
      {
        "if".app-id = "com.github.wez.wezterm";
        run = "move-node-to-workspace W";
      }

      # workspace Z: zotero
      {
        "if".app-id = "org.zotero.zotero";
        run = "move-node-to-workspace Z";
      }
    ];
  };
}
