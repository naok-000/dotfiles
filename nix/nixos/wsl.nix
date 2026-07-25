{
  pkgs,
  username,
  ...
}: {
  networking.hostName = "nixos-wsl";

  wsl = {
    enable = true;
    defaultUser = username;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = ["https://cache.numtide.com"];
    trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  programs = {
    ssh.startAgent = true;
    zsh.enable = true;
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "Naotaro Kobayashi";
    extraGroups = ["wheel"];
    linger = true;
    shell = pkgs.zsh;
  };

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
