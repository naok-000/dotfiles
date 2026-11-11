{pkgs, ...}: {
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    hackgen-font
    hackgen-nf-font
    (callPackage ../../pkgs/meroit-hb.nix {})
    # WezTerm's font (wezterm/config/appearance.lua).
    (callPackage ../../pkgs/firple.nix {})
    jetbrains-mono
    nerd-fonts.jetbrains-mono
    udev-gothic-nf
    biz-ud-gothic
    inter
    noto-fonts-color-emoji
    nerd-fonts.symbols-only
    atkinson-hyperlegible
    noto-fonts
  ];
}
