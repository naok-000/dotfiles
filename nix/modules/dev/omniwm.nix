# OmniWM: macOS window manager (Niri-style scrolling columns on native
# Spaces). Replaces AeroSpace; see git history for that setup.
#
# - Runs as a Home Manager launchd agent rather than a login item, for the
#   same reason the Emacs daemon does (nix/modules/dev/emacs.nix): a switch
#   that bumps the package restarts the agent, so a stale binary never keeps
#   running against a swapped-out app bundle. Keep "Launch at login" off in
#   OmniWM's own settings so it is not started twice.
# - KeepAlive: OmniWM exits when it lacks Accessibility / Input Monitoring,
#   so a missing grant shows up as a respawn loop until it is approved.
# - settings.toml is GUI-managed and rewritten in place by OmniWM, so the
#   whole ~/.config/omniwm directory is a mutable symlink into this repo
#   (same pattern as karabiner): GUI edits land in the working tree and get
#   committed like any other change, instead of being clobbered by a store
#   template on the next switch.
#
# Guarded with mkIf rather than a conditional import, because referencing
# pkgs from an imports list makes the module system recurse.
{
  config,
  pkgs,
  lib,
  dotfilesMutableRoot,
  ...
}:
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  home.packages = [pkgs.omniwm];

  launchd.agents.omniwm = {
    enable = true;
    config = {
      ProgramArguments = ["${pkgs.omniwm}/Applications/OmniWM.app/Contents/MacOS/OmniWM"];
      RunAtLoad = true;
      KeepAlive = true;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/omniwm.err.log";
    };
  };

  xdg.configFile."omniwm".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/omniwm";
}
