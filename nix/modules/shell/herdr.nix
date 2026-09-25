{...}: let
  theme = import ../../theme/modus-operandi-tinted.nix;
in {
  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;

      # herdr's default prefix is ctrl+b, which is backward-char in the Emacs
      # running inside its panes. ctrl+t only costs transpose-chars. Kept in
      # sync with the tmux prefix in ./tmux.nix -- pressing it twice sends a
      # literal C-t, so both the nested tmux and Emacs still see the key.
      keys.prefix = "ctrl+t";

      theme = {
        name = "terminal";

        custom = {
          accent = theme.ansi.blue;
          panel_bg = theme.background;
          active_row_bg = theme.surfaceHover;
          selection_bg = theme.selection;
          surface0 = theme.surface;
          surface1 = theme.surfaceHover;
          surface_dim = theme.surfaceDim;
          overlay0 = theme.ansi.brightBlack;
          overlay1 = theme.ansi.brightBlack;
          text = theme.foreground;
          subtext0 = theme.ansi.brightBlack;
          mauve = theme.ansi.magenta;
          green = theme.ansi.green;
          yellow = theme.ansi.yellow;
          red = theme.ansi.red;
          blue = theme.ansi.blue;
          teal = theme.ansi.cyan;
          peach = theme.ansi.brightRed;
        };
      };

      ui.accent = theme.ansi.blue;
    };
  };
}
