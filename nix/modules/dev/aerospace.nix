# macOS window management: the aerospace config plus the helper scripts it
# invokes. Guarded with mkIf rather than a conditional import, because
# referencing pkgs from an imports list makes the module system recurse.
{
  pkgs,
  lib,
  dotfilesRoot,
  ...
}: let
  theme = import ../../theme/modus-operandi-tinted.nix;
  aerospaceBorders = import ../../theme/aerospace-borders.nix {inherit lib theme;};

  # Both helper scripts start the same way; their bodies do genuinely
  # different things and stay inline.
  scriptPrologue = ''
    #!/bin/sh
    set -eu

    aerospace=${pkgs.aerospace}/bin/aerospace
    emacsclient=${pkgs.emacs}/bin/emacsclient
  '';
in
  lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    xdg.configFile = {
      "aerospace/borders.sh" = {
        text = aerospaceBorders;
        executable = true;
      };
      "aerospace/open-emacs.sh" = {
        text =
          scriptPrologue
          + ''
            emacs_app="$HOME/Applications/Home Manager Apps/Emacs.app"

            emacs_window_id="$("$aerospace" list-windows --monitor all --app-bundle-id org.gnu.Emacs --format '%{window-id}' | /usr/bin/head -n 1)"

            if [ -n "$emacs_window_id" ]; then
              "$aerospace" move-node-to-workspace --window-id "$emacs_window_id" E
              "$aerospace" workspace E
              exec "$aerospace" focus --window-id "$emacs_window_id"
            fi

            "$emacsclient" -c -n >/dev/null 2>&1 || open "$emacs_app"
            exec "$aerospace" workspace E
          '';
        executable = true;
      };
      "aerospace/focus-app-here.sh" = {
        text =
          scriptPrologue
          + ''
            profile="''${1:-}"

            case "$profile" in
              finder)
                app_id=com.apple.finder
                open_target=/System/Library/CoreServices/Finder.app
                ;;
              emacs)
                app_id=org.gnu.Emacs
                open_target="$HOME/Applications/Home Manager Apps/Emacs.app"
                ;;
              *)
                printf '%s\n' "usage: $0 finder|emacs" >&2
                exit 2
                ;;
            esac

            window_id() {
              "$aerospace" list-windows --monitor all --app-bundle-id "$app_id" --format '%{window-id}' | /usr/bin/head -n 1
            }

            focus_target_window() {
              "$aerospace" focus --window-id "$target_window_id"
              /usr/bin/osascript -e "tell application id \"$app_id\" to activate" >/dev/null 2>&1 || true
            }

            current_workspace="$("$aerospace" list-workspaces --focused | /usr/bin/head -n 1)"
            [ -n "$current_workspace" ] || exit 1

            target_window_id="$(window_id || true)"

            if [ -z "$target_window_id" ]; then
              case "$profile" in
                emacs)
                  "$emacsclient" -c -n >/dev/null 2>&1 || open "$open_target"
                  ;;
                *)
                  open "$open_target"
                  ;;
              esac

              for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
                sleep 0.1
                target_window_id="$(window_id || true)"
                [ -n "$target_window_id" ] && break
              done
            fi

            [ -n "$target_window_id" ] || exit 0

            "$aerospace" move-node-to-workspace --focus-follows-window --window-id "$target_window_id" "$current_workspace"

            case "$profile" in
              finder)
                "$aerospace" layout --window-id "$target_window_id" floating
                ;;
              emacs)
                "$aerospace" layout --window-id "$target_window_id" tiling
                "$aerospace" split --window-id "$target_window_id" horizontal
                "$aerospace" move --window-id "$target_window_id" right || true
                ;;
            esac

            focus_target_window
          '';
        executable = true;
      };
    };

    home.file.".aerospace.toml".source = dotfilesRoot + /aerospace/aerospace.toml;
  }
