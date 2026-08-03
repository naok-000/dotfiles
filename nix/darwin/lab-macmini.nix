{
  lib,
  pkgs,
  username,
  homeDirectory,
  ...
}: let
  serviceRoot = "${homeDirectory}/services/webdav";
  configPath = "${serviceRoot}/config.yml";
in {
  networking = {
    hostName = "naotaro-lab-macmini";
    computerName = "naotaro-lab-macmini";
    localHostName = "naotaro-lab-macmini";
  };

  power = {
    restartAfterPowerFailure = true;
    sleep.computer = "never";
  };

  system.defaults.SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;

  services.tailscale.enable = true;

  environment.systemPackages = [pkgs.webdav];

  launchd.daemons.webdav = {
    command = "${lib.getExe pkgs.webdav} -c ${lib.escapeShellArg configPath} --address 127.0.0.1 --port 6065";
    serviceConfig = {
      Label = "local.webdav";
      UserName = username;
      WorkingDirectory = serviceRoot;
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      ThrottleInterval = 10;
      StandardOutPath = "${homeDirectory}/Library/Logs/webdav.stdout.log";
      StandardErrorPath = "${homeDirectory}/Library/Logs/webdav.stderr.log";
      EnvironmentVariables.HOME = homeDirectory;
    };
  };
}
