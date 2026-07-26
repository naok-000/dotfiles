{...}: let
  theme = import ../../theme/modus-operandi-tinted.nix;
in {
  programs.wezterm = {
    enable = true;
    enableBashIntegration = false;
    enableZshIntegration = false;

    colorSchemes.Modus-Operandi-Tinted-Dotfiles = {
      background = theme.background;
      foreground = theme.foreground;
      cursor_bg = theme.cursor;
      cursor_border = theme.cursor;
      cursor_fg = theme.background;
      selection_bg = theme.selection;
      selection_fg = theme.foreground;

      ansi = with theme.ansi; [
        black
        red
        green
        yellow
        blue
        magenta
        cyan
        white
      ];

      brights = with theme.ansi; [
        brightBlack
        brightRed
        brightGreen
        brightYellow
        brightBlue
        brightMagenta
        brightCyan
        brightWhite
      ];
    };
  };
}
