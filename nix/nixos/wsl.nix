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

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  programs.zsh.enable = true;

  users.users.${username} = {
    isNormalUser = true;
    description = "Naotaro Kobayashi";
    extraGroups = ["wheel"];
    shell = pkgs.zsh;
  };

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
