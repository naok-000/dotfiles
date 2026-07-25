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
    substituters = [
      "https://cache.numtide.com"
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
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
