{
  config,
  pkgs,
  lib,
  dotfilesMutableRoot,
  ...
}:
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  home.packages = [pkgs.omniwm];

  # A launchd agent rather than OmniWM's own "Launch at login" (keep that off,
  # or it starts twice): a switch that bumps the package restarts the agent, so
  # a stale binary never keeps running against a swapped-out app bundle.
  launchd.agents.omniwm = {
    enable = true;
    config = {
      ProgramArguments = ["${pkgs.omniwm}/Applications/OmniWM.app/Contents/MacOS/OmniWM"];
      RunAtLoad = true;
      # OmniWM exits when it lacks Accessibility or Input Monitoring, so a
      # missing grant shows up as a respawn loop until it is approved.
      KeepAlive = true;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/omniwm.err.log";
    };
  };

  # OmniWM rewrites settings.toml in place from its GUI, so the directory is
  # linked from the checkout: GUI edits land in the working tree instead of
  # being clobbered by a store copy on the next switch.
  xdg.configFile."omniwm".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/omniwm";
}
