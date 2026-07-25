# macOS system configuration, the darwin counterpart of nix/nixos/wsl.nix.
{
  pkgs,
  username,
  homeDirectory,
  hostPlatform,
  overlays,
  configurationRevision,
  ...
}: {
  users.users.${username} = {
    home = homeDirectory;
  };

  nixpkgs.hostPlatform = hostPlatform;
  nixpkgs.overlays = overlays;

  environment.systemPackages = [
    pkgs.vim
  ];

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # Disable nix-darwin's nix management; use Determinate Nix instead.
  nix.enable = false;

  system = {
    inherit configurationRevision;
    stateVersion = 6;
    primaryUser = username;
  };
}
