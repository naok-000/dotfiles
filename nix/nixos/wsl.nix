{username, ...}: {
  imports = [./common.nix];

  networking.hostName = "nixos-wsl";

  wsl = {
    enable = true;
    defaultUser = username;
  };

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
