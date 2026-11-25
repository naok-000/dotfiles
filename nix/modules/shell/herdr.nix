{
  pkgs,
  lib,
  features,
  ...
}: let
  theme = import ../../theme/flexoki-light.nix;

  # Herdr's own `main` layout without its status bar, Files and Changes
  # panels, pane headers or card frames, so the terminal takes the room. The
  # sidebar's header and footer only repeat the palette, ctrl-shift-b and
  # Settings, but macOS draws its window buttons where the header was.
  layout = {
    id = "root";
    type = "row";
    titlebar = "none";
    traffic_lights = [12 16];
    theme = "flexoki-light";
    background = "canvas";
    terminal_padding = [4 6];
    divider = {
      width = 1;
      color = "border";
    };
    children = [
      {
        id = "sidebar";
        type = "column";
        size.px = 240;
        min = 44;
        max = 480;
        background = "chrome";
        children =
          lib.optional pkgs.stdenv.hostPlatform.isDarwin {
            id = "brand";
            type = "block";
            size.px = 46;
            window_drag = true;
            content.mod = "workspace-chrome";
          }
          ++ [
            {
              id = "spaces";
              type = "block";
              size.weight = 1;
              min = 90;
              content.mod = "spaces";
            }
            {
              id = "agents";
              type = "block";
              size.weight = 1;
              min = 90;
              content.mod = "agents";
            }
          ];
      }
      {
        id = "work";
        type = "column";
        children = [
          {
            id = "tabs";
            type = "block";
            size.px = 36;
            window_drag = true;
            content.mod = "tabs";
          }
          {
            id = "main";
            type = "block";
            content = {
              tab = "active";
              pane = {
                gap = 2;
                radius = 0;
                lone = false;
                border = {
                  width = 1;
                  color = "border";
                };
                focus = {
                  width = 1;
                  color = "accent";
                };
              };
            };
          }
        ];
      }
    ];
  };
in {
  home.packages =
    [pkgs.llm-agents.herdr-core]
    ++ lib.optional features.gui pkgs.llm-agents.herdr-app;

  # Only the files written here: herdr-app rewrites the rest of its home on
  # every start, and settings.json is the person's, changed from its own UI.
  # Pick the layout once with `herdr-app do layout.switch --name minimal`.
  xdg.configFile = lib.mkIf features.gui {
    "herdr-app/layouts/minimal.json".text = builtins.toJSON layout;

    # Herdr ships no Flexoki, and its paper theme is whiter than the
    # terminals beside it.
    "herdr-app/themes/flexoki-light.json".text = builtins.toJSON {
      background = theme.bg;
      foreground = theme.tx;
      selection = theme.ui;
      cursor = theme.tx;
      ansi = with theme; [
        tx
        red
        green
        yellow
        blue
        magenta
        cyan
        tx2
        tx3
        bright.red
        bright.green
        bright.yellow
        bright.blue
        bright.magenta
        bright.cyan
        ui3
      ];
    };
  };

  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;

      # Same key, for the same reason, as the tmux prefix in ./tmux.nix.
      keys.prefix = "ctrl+t";

      # herdr has no Flexoki, and its "terminal" theme assumes a dark terminal:
      # its surfaces are ANSI 8 and its secondary text ANSI 7 and 15, which
      # light schemes put near the text and the background. Rosé Pine Dawn is
      # the built-in closest to Flexoki Light's warm paper.
      theme.name = "rose-pine-dawn";
    };
  };
}
