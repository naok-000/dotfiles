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
  # Shared with the standalone Home Manager profiles; defined in flake.nix so
  # the unfree allowlist has one home.
  nixpkgs.config = nixpkgsConfig;

  environment.systemPackages = [
    pkgs.vim
  ];

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # Disable nix-darwin's nix management; use Determinate Nix instead.
  nix.enable = false;

  # Determinate Nix owns nix.conf but includes this file for user settings.
  # nix.settings cannot be used while nix.enable is false, so manage the
  # included file through nix-darwin's standard /etc support instead.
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
