# App launcher hotkeys via nix-darwin's `services.skhd`.
#
# Left Option is the window-manager layer: OmniWM owns Left Option+hjkl,
# u/i, p, digits, Tab, ... (see ~/.config/omniwm/settings.toml, edited via
# its GUI). skhd only adds one chord on top of that -- Left Option+Space
# enters a one-shot "launcher" mode where a single bare letter opens or
# focuses an app, then drops back to the default mode. This keeps every
# launch at two keystrokes with no simultaneous chord beyond the prefix,
# which matters on the keyball39 (home-row mods: Left Option = hold S).
#
# Emacs is special: it runs as a daemon (nix/modules/dev/emacs.nix), so
# `open Emacs.app` would spawn a second instance. Reuse an existing GUI
# frame if there is one, otherwise ask the daemon for a new frame.
#
# skhd is ad-hoc signed and runs from its /nix/store path, so its
# Accessibility grant is keyed on that path: a version bump can require
# re-approving it in System Settings (same caveat as the old AeroSpace
# agent).
{
  config,
  pkgs,
  ...
}: let
  skhd = "${config.services.skhd.package}/bin/skhd";
  emacsclient = "${pkgs.emacs}/bin/emacsclient";
  hmApps = "$HOME/Applications/Home Manager Apps";

  # Leave launcher mode after running the command.
  run = cmd: "${cmd}; ${skhd} -k escape";

  focusEmacs = ''if ${emacsclient} -e '(seq-some (function display-graphic-p) (frame-list))' 2>/dev/null | /usr/bin/grep -q t; then /usr/bin/osascript -e 'tell application id "org.gnu.Emacs" to activate'; else ${emacsclient} -c -n; fi'';
in {
  services.skhd = {
    enable = true;
    skhdConfig = ''
      :: default
      :: launcher @

      lalt - space ; launcher
      launcher < escape ; default
      launcher < lalt - space ; default

      launcher < b : ${run ''open -a "Vivaldi"''}
      launcher < c : ${run ''open -a "Codex"''}
      launcher < d : ${run ''open -a "Discord"''}
      launcher < e : ${run focusEmacs}
      launcher < f : ${run ''open -a "Finder"''}
      launcher < m : ${run ''open -a "Slack"''}
      launcher < o : ${run ''open -a "Obsidian"''}
      launcher < s : ${run ''open -a "Microsoft PowerPoint"''}
      launcher < t : ${run ''open -a "Microsoft Teams"''}
      launcher < v : ${run ''open -a "Visual Studio Code"''}
      launcher < w : ${run ''open "${hmApps}/WezTerm.app"''}
      launcher < z : ${run ''open -a "Zotero"''}
    '';
  };
}
