# Dark counterpart of modus-operandi-tinted.nix, used for the desktop chrome on
# naotaro-lifebook-nix (nix/modules/desktop/niri.nix) while editors and
# terminals stay light. Same keys, minus `diff`, which only delta reads.
# Values are from modus-themes-vivendi-tinted-palette in Emacs' modus-themes.el.
rec {
  name = "modus-vivendi-tinted";
  displayName = "Modus Vivendi Tinted";

  background = "#0d0e1c";
  foreground = "#ffffff";
  cursor = "#ff66ff";
  selection = "#555a66";

  surface = "#1d2235";
  surfaceDim = "#2b3045";
  surfaceHover = "#4a4f69";

  ansi = rec {
    black = "#000000";
    red = "#ff5f59";
    green = "#44bc44";
    yellow = "#d0bc00";
    blue = "#2fafff";
    magenta = "#feacd0";
    cyan = "#00d3d0";
    white = "#a6a6a6";

    brightBlack = "#989898";
    brightRed = "#ff6b55";
    brightGreen = "#11c777";
    brightYellow = "#fec43f";
    brightBlue = "#79a8ff";
    brightMagenta = "#b6a0ff";
    brightCyan = "#6ae4b9";
    brightWhite = "#ffffff";

    purple = magenta;
    brightPurple = brightMagenta;
  };
}
