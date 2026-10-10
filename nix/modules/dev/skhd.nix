{
  config,
  pkgs,
  ...
}: let
  skhd = "${config.services.skhd.package}/bin/skhd";
  emacsclient = "${pkgs.emacs}/bin/emacsclient";
  hmApps = "$HOME/Applications/Home Manager Apps";

  run = cmd: "${cmd}; ${skhd} -k escape";

  # Emacs runs as a daemon (nix/modules/dev/emacs.nix), so `open -a Emacs`
  # would start a second instance.
  focusEmacs = ''if ${emacsclient} -e '(seq-some (function display-graphic-p) (frame-list))' 2>/dev/null | /usr/bin/grep -q t; then /usr/bin/osascript -e 'tell application id "org.gnu.Emacs" to activate'; else ${emacsclient} -c -n; fi'';
in {
  # A one-shot launcher mode behind Left Option+Space rather than direct
  # chords: Left Option is OmniWM's layer (omniwm/settings.toml), and on the
  # keyball39's home-row mods (Left Option = hold S) a launch stays two
  # sequential keystrokes.
  #
  # skhd is ad-hoc signed and runs from its store path, which is what its
  # Accessibility grant is keyed on: a version bump can require re-approving
  # it in System Settings.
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
