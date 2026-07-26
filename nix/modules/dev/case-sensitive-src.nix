{
  config,
  pkgs,
  ...
}: let
  username = config.system.primaryUser;
  homeDirectory = config.users.users.${username}.home;
  image = "${homeDirectory}/workspace-case.sparsebundle";
  mountpoint = "${homeDirectory}/workspace-case";
  attachSrcCase = pkgs.writeShellScript "attach-src-case" ''
    set -eu

    /bin/mkdir -p "${mountpoint}"

    if /sbin/mount | /usr/bin/grep -Fq " on ${mountpoint} ("; then
      exit 0
    fi

    exec /usr/bin/hdiutil attach "${image}" -mountpoint "${mountpoint}" -nobrowse
  '';
in {
  launchd.user.agents.attach-src-case = {
    serviceConfig = {
      Label = "local.attach-src-case";
      ProgramArguments = [
        "${attachSrcCase}"
      ];
      RunAtLoad = true;
      ProcessType = "Interactive";
      StandardOutPath = "${homeDirectory}/Library/Logs/attach-src-case.stdout.log";
      StandardErrorPath = "${homeDirectory}/Library/Logs/attach-src-case.stderr.log";
    };
  };
}
