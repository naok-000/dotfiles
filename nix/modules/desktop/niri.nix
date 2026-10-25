# User-level half of the niri desktop on naotaro-lifebook-nix. The compositor,
# greeter, portals and input method are system-level (nix/nixos/lifebook.nix);
# this adds what a bare compositor leaves out. Waybar, swayidle, wpaperd and the
# polkit agent run as systemd user services off niri's graphical-session.target,
# mako is D-Bus activated, and fuzzel, swaylock and the Mod+P palette are
# spawned from key bindings in config.kdl.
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
  # Dark chrome around light applications: editors and terminals keep
  # modus-operandi-tinted, the bar, launcher, notifications, lock screen and
  # wallpaper take its dark sibling. niri/config.kdl repeats three of these
  # colours by hand because it is not generated.
  theme = import ../../theme/modus-vivendi-tinted.nix;
  # Monospace so the numbers in the bar do not jitter, with Japanese glyphs
  # for window titles.
  font = "HackGen Console NF";

  hex = lib.removePrefix "#";
  # fuzzel takes RRGGBBAA with no leading "#".
  fuzzelColor = color: "${hex color}ff";

  # Nerd Font glyphs by code point, so the source stays readable ASCII instead
  # of private-use characters no editor font is guaranteed to show.
  icon = code: builtins.fromJSON ''"\u${code}"'';

  lock = "${config.programs.swaylock.package}/bin/swaylock -f";
  # Matched by a window-rule in config.kdl that floats it.
  tui = "wezterm start --class tui-popup --";

  # Mod+P. niri has no command palette, and this machine has no settings app:
  # this is where Wi-Fi, Bluetooth and the power actions are reached from.
  menu = {
    "Audio mixer" = "${tui} ${pkgs.wiremix}/bin/wiremix";
    "Bluetooth" = "blueman-manager";
    "Lock" = lock;
    "Power off" = "systemctl poweroff";
    "Reboot" = "systemctl reboot";
    "Suspend" = "systemctl suspend";
    "Wi-Fi" = "${tui} nmtui";
  };
  palette = pkgs.writeShellScriptBin "niri-palette" ''
    case "$(printf '%s\n' ${lib.escapeShellArgs (lib.attrNames menu)} | fuzzel --dmenu)" in
    ${lib.concatStrings (lib.mapAttrsToList (label: command: "  ${lib.escapeShellArg label}) exec ${command} ;;\n") menu)}
    esac
  '';

  # Generated from the theme so it follows a palette change, and so no binary
  # lives in the repository.
  generatedWallpaper = pkgs.runCommand "wallpaper.png" {nativeBuildInputs = [pkgs.resvg];} ''
    resvg ${pkgs.writeText "wallpaper.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080">
        <defs>
          <radialGradient id="glow" cx="50%" cy="40%" r="75%">
            <stop offset="0" stop-color="${theme.surface}"/>
            <stop offset="1" stop-color="${theme.background}"/>
          </radialGradient>
          <pattern id="dots" width="32" height="32" patternUnits="userSpaceOnUse">
            <circle cx="16" cy="16" r="1.2" fill="${theme.surfaceHover}"/>
          </pattern>
        </defs>
        <rect width="100%" height="100%" fill="url(#glow)"/>
        <rect width="100%" height="100%" fill="url(#dots)"/>
      </svg>
    ''} $out
  '';

  # What wpaperd rotates through: the generated one plus the dark ones out of
  # nixos-artwork. Copied, not linked, in case wpaperd skips symlinks.
  wallpapers = pkgs.runCommand "wallpapers" {} ''
    mkdir $out
    cp ${generatedWallpaper} $out/generated.png
    cp ${lib.concatMapStringsSep " " (name: pkgs.nixos-artwork.wallpapers.${name}.gnomeFilePath) [
      "binary-black"
      "binary-blue"
      "catppuccin-macchiato"
      "catppuccin-mocha"
      "dracula"
      "moonscape"
      "mosaic-blue"
      "nineish-catppuccin-mocha"
      "nineish-dark-gray"
      "nineish-solarized-dark"
      "simple-dark-gray"
    ]} $out/
  '';
in
  lib.mkIf features.niri {
    xdg.configFile."niri".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/niri";

    # These take their Wayland, input-method and PipeWire flags from
    # NIXOS_OZONE_WL (nix/nixos/lifebook.nix), except where noted below.
    # nautilus is not here: programs.niri already pulls the system one in
    # (nix/nixos/lifebook.nix).
    home.packages = with pkgs; [
      brightnessctl
      # grim and slurp are what feed satty: niri's own screenshot UI writes to
      # a file and the clipboard, and cannot pipe into an annotator.
      grim
      imv
      mpv
      palette
      playerctl
      satty
      # nixpkgs' wrapper stops at --enable-wayland-ime, and Chromium then
      # negotiates text-input v1, which niri does not implement: fcitx5 could
      # not type into Slack at all. Chrome takes the same flag through its own
      # commandLineArgs option below; the Slack package has no such argument,
      # and its .desktop file runs $out/bin/slack, so the flag has to go into
      # that path rather than into a wrapper beside it.
      (slack.overrideAttrs {
        postInstall = ''
          wrapProgram $out/bin/slack --add-flags --wayland-text-input-version=3
        '';
      })
      slurp
      vscode
      wl-clipboard
      # niri starts this on demand for X11 clients once it is on PATH.
      xwayland-satellite
      zathura
    ];

    # Read back by the Mod+Shift+C binding in niri/config.kdl.
    services.cliphist.enable = true;

    # Without these, xdg-open picks whichever .desktop file sorts first, and
    # with Firefox installed system-wide next to Chrome that is a coin toss.
    # The browser and claude-cli lines were the hand-written ~/.config/
    # mimeapps.list this replaces; the file becomes read-only, so the file
    # manager's "always open with" stops taking and a default changes here.
    xdg.mimeApps = {
      enable = true;
      defaultApplications = let
        browser = ["google-chrome.desktop"];
        image = ["imv.desktop"];
        video = ["mpv.desktop"];
      in {
        # The core zathura .desktop declares no MIME type of its own; this is
        # the one the PDF plugin registers.
        "application/pdf" = ["org.pwmt.zathura-pdf-mupdf.desktop"];
        "image/gif" = image;
        "image/jpeg" = image;
        "image/png" = image;
        "image/webp" = image;
        "inode/directory" = ["org.gnome.Nautilus.desktop"];
        "text/html" = browser;
        "video/mp4" = video;
        "video/x-matroska" = video;
        # Written by Claude Code into ~/.local/share/applications.
        "x-scheme-handler/claude-cli" = ["claude-code-url-handler.desktop"];
        "x-scheme-handler/about" = browser;
        "x-scheme-handler/http" = browser;
        "x-scheme-handler/https" = browser;
        "x-scheme-handler/unknown" = browser;
      };
    };

    services.wpaperd = {
      enable = true;
      settings.default = {
        path = wallpapers;
        duration = "30m";
        sorting = "random";
      };
    };

    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "${font}:size=12";
          terminal = "wezterm start --";
          prompt = "'> '";
          width = 40;
          horizontal-pad = 16;
          vertical-pad = 12;
        };
        border = {
          width = 1;
          radius = 10;
        };
        colors = {
          background = fuzzelColor theme.background;
          text = fuzzelColor theme.foreground;
          prompt = fuzzelColor theme.ansi.blue;
          input = fuzzelColor theme.foreground;
          match = fuzzelColor theme.ansi.blue;
          selection = fuzzelColor theme.surfaceDim;
          selection-text = fuzzelColor theme.foreground;
          selection-match = fuzzelColor theme.ansi.blue;
          border = fuzzelColor theme.surfaceHover;
        };
      };
    };

    # Applications stay light, so this is the light adw-gtk3 (GTK 3 made to
    # look like libadwaita) and the Papirus variant for light backgrounds; the
    # bar's taskbar asks for Papirus-Dark itself. niri takes the cursor from
    # config.kdl, which has to name the same theme and size.
    home.pointerCursor = {
      enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
      gtk.enable = true;
    };
    gtk = {
      enable = true;
      theme = {
        package = pkgs.adw-gtk3;
        name = "adw-gtk3";
      };
      # adw-gtk3 ships no GTK 4 assets, and the libadwaita applications this
      # machine has ignore a theme name anyway. Home Manager's pre-26.05
      # default pointed GTK 4 at the GTK 3 theme; null is what it defaults to
      # now, and naming it here is what settles the option either way.
      gtk4.theme = null;
      iconTheme = {
        package = pkgs.papirus-icon-theme;
        name = "Papirus";
      };
      font = {
        name = "Inter";
        size = 11;
      };
    };

    # NIXOS_OZONE_WL (nix/nixos/lifebook.nix) already gets Chrome onto Wayland
    # with an input method, but it stops at text-input v1; v3 is the version
    # niri speaks, and nothing but this list passes it.
    programs.google-chrome = {
      enable = true;
      commandLineArgs = [
        "--enable-wayland-ime"
        "--wayland-text-input-version=3"
      ];
    };

    # niri enables polkit but nothing that can show its password prompt.
    services.polkit-gnome.enable = true;

    services.mako = {
      enable = true;
      settings = {
        font = "${font} 11";
        background-color = theme.background;
        text-color = theme.foreground;
        border-color = theme.surfaceHover;
        border-size = 1;
        border-radius = 10;
        padding = "10,14";
        default-timeout = 5000;
      };
    };

    # swaylock-effects for the blurred screenshot and the clock: plain
    # swaylock shows a bare ring, which does not say "type your password".
    programs.swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;
      settings = {
        screenshots = true;
        effect-blur = "8x4";
        effect-vignette = "0.4:0.6";
        clock = true;
        timestr = "%H:%M";
        datestr = "%m/%d %a";
        indicator = true;
        indicator-radius = 100;
        font = font;
        # Fallback when the screenshot fails, e.g. with the monitors off.
        color = hex theme.background;
        inside-color = "${hex theme.background}cc";
        ring-color = hex theme.surfaceHover;
        key-hl-color = hex theme.ansi.blue;
        text-color = hex theme.foreground;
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
        height = 30;
        # Same inset as niri's gaps, so the bar lines up with the windows.
        margin-top = 8;
        margin-left = 8;
        margin-right = 8;
        modules-left = ["niri/workspaces" "wlr/taskbar"];
        modules-center = ["clock"];
        modules-right = ["tray" "cpu" "temperature" "network" "wireplumber" "battery"];

        # Every open window as an icon, as OmniWM's bar shows them; the title
        # is in the tooltip and a click focuses the window.
        "wlr/taskbar" = {
          format = "{icon}";
          icon-size = 16;
          icon-theme = "Papirus-Dark";
          tooltip-format = "{title}";
          on-click = "activate";
        };
        clock = {
          format = "{:%m/%d %a %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
        };
        cpu.format = "${icon "f2db"} {usage}%";
        # Keeping this machine cool is the point of its setup, so the CPU
        # temperature stays on screen. Without a path waybar reads
        # thermal_zone0, which need not be the CPU; coretemp's temp1 is the
        # package sensor ("Package id 0" in temp1_label).
        temperature = {
          hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
          input-filename = "temp1_input";
          format = "${icon "f2c9"} {temperatureC}°C";
          critical-threshold = 85;
        };
        network = {
          format-wifi = "${icon "f1eb"} {essid}";
          format-ethernet = "${icon "f1e6"} eth";
          format-disconnected = "${icon "f1eb"} offline";
          tooltip-format-wifi = "{essid} {signalStrength}% {ipaddr}";
          on-click = menu."Wi-Fi";
        };
        wireplumber = {
          format = "${icon "f028"} {volume}%";
          format-muted = "${icon "f026"} mute";
          on-click = menu."Audio mixer";
        };
        battery = {
          format = "{icon} {capacity}%";
          format-charging = "${icon "f0e7"} {capacity}%";
          format-icons = map icon ["f244" "f243" "f242" "f241" "f240"];
          states = {
            warning = 30;
            critical = 15;
          };
        };
        tray.spacing = 8;
      };
      # Three pills floating over the wallpaper rather than a full-width strip.
      style = ''
        * {
          font-family: "${font}", "Symbols Nerd Font";
          font-size: 13px;
          min-height: 0;
        }

        window#waybar {
          background: transparent;
          color: ${theme.foreground};
        }

        .modules-left, .modules-center, .modules-right {
          background: ${theme.background};
          border: 1px solid ${theme.surfaceHover};
          border-radius: 10px;
          padding: 0 6px;
        }

        tooltip {
          background: ${theme.background};
          border: 1px solid ${theme.surfaceHover};
        }

        #workspaces button {
          padding: 0 6px;
          color: ${theme.ansi.brightBlack};
        }

        #workspaces button.active {
          color: ${theme.ansi.blue};
        }

        #taskbar button {
          padding: 0 5px;
          border-radius: 6px;
        }

        #taskbar button.active {
          background: ${theme.surfaceDim};
        }

        #clock, #tray, #cpu, #temperature, #network, #wireplumber, #battery {
          padding: 0 10px;
        }

        #battery.warning, #network.disconnected {
          color: ${theme.ansi.yellow};
        }

        #temperature.critical, #battery.critical {
          color: ${theme.ansi.red};
        }
      '';
    };
  }
