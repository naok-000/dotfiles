# User-level half of the niri desktop on naotaro-lifebook-nix. The compositor,
# greeter, portals and input method are system-level (nix/nixos/lifebook.nix);
# this adds what a bare compositor leaves out. Waybar, swayidle and the polkit
# agent run as systemd user services off niri's graphical-session.target, mako
# is D-Bus activated, and fuzzel and swaylock are spawned from key bindings in
# config.kdl.
#
# - ~/.config/niri is a mutable symlink into this repo (same pattern as
#   omniwm and karabiner): niri live-reloads config.kdl, so an edit takes
#   effect on save instead of on the next switch. That is also why the file is
#   hand-written KDL rather than generated from Nix, nix/AGENTS.md
#   notwithstanding: the only generator is the third-party niri-flake, and
#   going through it would trade live reload for a switch per edit.
# - Guarded with mkIf rather than a conditional import, for the same reason
#   as nix/modules/dev/omniwm.nix.
{
  config,
  pkgs,
  lib,
  features,
  dotfilesMutableRoot,
  ...
}: let
  theme = import ../../theme/modus-operandi-tinted.nix;
  font = "Inter";

  # fuzzel takes RRGGBBAA with no leading "#".
  fuzzelColor = color: "${lib.removePrefix "#" color}ff";

  lock = "${config.programs.swaylock.package}/bin/swaylock -f";
in
  lib.mkIf features.niri {
    xdg.configFile."niri".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/niri";

    home.packages = with pkgs; [
      brightnessctl
      playerctl
      wl-clipboard
      # niri starts this on demand for X11 clients once it is on PATH.
      xwayland-satellite
    ];

    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "${font}:size=12";
          terminal = "wezterm start --";
        };
        colors = {
          background = fuzzelColor theme.background;
          text = fuzzelColor theme.foreground;
          match = fuzzelColor theme.ansi.blue;
          selection = fuzzelColor theme.selection;
          selection-text = fuzzelColor theme.foreground;
          selection-match = fuzzelColor theme.ansi.blue;
          border = fuzzelColor theme.ansi.blue;
        };
      };
    };

    # niri enables polkit but nothing that can show its password prompt.
    services.polkit-gnome.enable = true;

    services.mako = {
      enable = true;
      settings = {
        font = "${font} 11";
        background-color = theme.surface;
        text-color = theme.foreground;
        border-color = theme.ansi.blue;
        default-timeout = 5000;
      };
    };

    programs.swaylock = {
      enable = true;
      settings = {
        color = lib.removePrefix "#" theme.surfaceDim;
        show-failed-attempts = true;
      };
    };

    services.swayidle = {
      enable = true;
      timeouts = [
        {
          timeout = 300;
          command = lock;
        }
        {
          timeout = 600;
          command = "${pkgs.niri}/bin/niri msg action power-off-monitors";
        }
      ];
      events.before-sleep = lock;
    };

    programs.waybar = {
      enable = true;
      systemd.enable = true;
      settings.main = {
        layer = "top";
        position = "top";
        height = 28;
        modules-left = ["niri/workspaces" "niri/window"];
        modules-center = ["clock"];
        modules-right = ["tray" "cpu" "temperature" "network" "wireplumber" "battery"];

        clock.format = "{:%m/%d %a %H:%M}";
        cpu.format = "CPU {usage}%";
        # Keeping this machine cool is the point of its setup, so the CPU
        # temperature stays on screen. Without a path waybar reads
        # thermal_zone0, which need not be the CPU; coretemp's temp1 is the
        # package sensor. Not yet checked on the hardware -- confirm with
        # `cat /sys/devices/platform/coretemp.0/hwmon/hwmon*/temp1_label`.
        temperature = {
          hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
          input-filename = "temp1_input";
          format = "{temperatureC}°C";
          critical-threshold = 85;
        };
        network = {
          format-wifi = "{essid} {signalStrength}%";
          format-ethernet = "eth";
          format-disconnected = "offline";
        };
        wireplumber = {
          format = "vol {volume}%";
          format-muted = "muted";
        };
        battery = {
          format = "bat {capacity}%";
          format-charging = "chg {capacity}%";
          states.critical = 15;
        };
        tray.spacing = 8;
      };
      style = ''
        * {
          font-family: "${font}", "Symbols Nerd Font";
          font-size: 13px;
          min-height: 0;
        }

        window#waybar {
          background: ${theme.surface};
          color: ${theme.foreground};
        }

        #workspaces button {
          padding: 0 6px;
          color: ${theme.ansi.brightBlack};
        }

        #workspaces button.active {
          color: ${theme.ansi.blue};
        }

        #window, #clock, #tray, #cpu, #temperature, #network, #wireplumber, #battery {
          padding: 0 10px;
        }

        #temperature.critical, #battery.critical {
          color: ${theme.ansi.red};
        }
      '';
    };
  }
