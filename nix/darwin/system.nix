# macOS system configuration, the darwin counterpart of nix/nixos/wsl.nix.
{
  pkgs,
  username,
  homeDirectory,
  hostPlatform,
  overlays,
  nixpkgsConfig,
  configurationRevision,
  ...
}: {
  users.users.${username} = {
    home = homeDirectory;
  };

  nixpkgs.hostPlatform = hostPlatform;
  nixpkgs.overlays = overlays;
  nixpkgs.config = nixpkgsConfig;

  environment.systemPackages = [
    pkgs.vim
  ];

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # Determinate Nix manages nix itself.
  nix.enable = false;

  # Determinate Nix owns nix.conf and includes this file for user settings.
  # nix.settings is unavailable while nix.enable is false, hence /etc.
  environment.etc."nix/nix.custom.conf".text = ''
    extra-substituters = https://cache.numtide.com https://nix-community.cachix.org
    extra-trusted-substituters = https://cache.numtide.com https://nix-community.cachix.org
    extra-trusted-public-keys = niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
  '';

  system = {
    inherit configurationRevision;
    stateVersion = 6;
    primaryUser = username;
  };
}
