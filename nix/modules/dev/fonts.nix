{pkgs, ...}: {
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    hackgen-font
    hackgen-nf-font
    # Emacs's and WezTerm's font (emacs/lisp/my-font.el,
    # wezterm/config/appearance.lua).
    explex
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
