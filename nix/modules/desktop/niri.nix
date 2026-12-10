{
  config,
  pkgs,
  lib,
  features,
  dotfilesMutableRoot,
  inputs,
  ...
}: let
  # Offered in DMS's wallpaper picker, which takes JPEG XL but neither SVG nor
  # HEIC: GNOME's set, each in a light and a dark version, nixos-artwork's,
  # KDE Plasma's, elementary OS's and Rosé Pine's.
  wallpapers = pkgs.runCommand "wallpapers" {} ''
    mkdir $out
    shopt -s nullglob
    # KDE ships each wallpaper at several sizes, some with a dark version
    # beside it; one landscape size per version is enough.
    for dir in ${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/*; do
      for variant in images images_dark; do
        for size in 5120x2880 3840x2160 3200x2000 2560x1600; do
          srcs=("$dir/contents/$variant/$size".*)
          if (( ''${#srcs[@]} )); then
            suffix=""
            [[ $variant == images_dark ]] && suffix=-dark
            cp "''${srcs[0]}" "$out/kde-$(basename "$dir")$suffix.''${srcs[0]##*.}"
            break
          fi
        done
      done
    done
    cp ${pkgs.pantheon.elementary-wallpapers}/share/backgrounds/*.jpg $out/
    find ${inputs.rose-pine-wallpapers} -type f \
      \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' -o -name '*.webp' \) \
      -exec cp -t $out {} +
    cp ${pkgs.gnome-backgrounds}/share/backgrounds/gnome/*.{jxl,png} $out/
    cp ${lib.concatMapStringsSep " " (name: pkgs.nixos-artwork.wallpapers.${name}.gnomeFilePath) [
      "binary-black"
      "binary-blue"
      "binary-white"
      "catppuccin-latte"
      "catppuccin-macchiato"
      "catppuccin-mocha"
      "dracula"
      "moonscape"
      "mosaic-blue"
      "nineish"
      "nineish-catppuccin-latte"
      "nineish-catppuccin-mocha"
      "nineish-dark-gray"
      "nineish-solarized-dark"
      "nineish-solarized-light"
      "simple-dark-gray"
      "simple-light-gray"
      "waterfall"
      "watersplash"
    ]} $out/
  '';
in
  lib.mkIf features.niri {
    # Linked from the checkout and hand-written KDL, not generated from Nix:
    # niri live-reloads config.kdl, and the only generator (the third-party
    # niri-flake) would trade that for a switch per edit.
    xdg.configFile."niri".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/niri";
    # Linked so that what DMS's settings GUI writes shows up as a diff, to be
    # committed when worth keeping.
    xdg.configFile."DankMaterialShell".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/DankMaterialShell";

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
      tracecompass
      vscode
      wl-clipboard
      # niri starts this on demand for X11 clients once it is on PATH.
      xwayland-satellite
      zathura
      # Firefox-based, so on Wayland with an input method by itself.
      inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
      zotero
    ];

    # Without these, xdg-open picks whichever .desktop file sorts first, and
    # with Firefox, Chrome and Zen installed side by side that is a coin toss.
    # The browser and claude-cli lines were the hand-written ~/.config/
    # mimeapps.list this replaces; the file becomes read-only, so the file
    # manager's "always open with" stops taking and a default changes here.
    xdg.mimeApps = {
      enable = true;
      defaultApplications = let
        browser = ["zen-beta.desktop"];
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

    home.file."Pictures/Wallpapers".source = wallpapers;

    # Applications stay light, so this is the light adw-gtk3 (GTK 3 made to
    # look like libadwaita) and the Papirus variant for light backgrounds. niri takes the cursor from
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

    # pgtk Emacs takes its antialiasing from here rather than from fontconfig,
    # and the default is greyscale; subpixel is what Chrome and WezTerm
    # (wezterm/config/appearance.lua) draw with, and what reads sharpest on
    # the 1x external monitor.
    dconf.settings."org/gnome/desktop/interface".font-antialiasing = "rgba";

    # NIXOS_OZONE_WL (nix/nixos/lifebook.nix) already gets these Chromium
    # browsers onto Wayland with an input method, but it stops at text-input
    # v1; v3 is the version niri speaks, and nothing but this list passes it.
    programs = let
      browser = {
        enable = true;
        commandLineArgs = [
          "--enable-wayland-ime"
          "--wayland-text-input-version=3"
        ];
      };
    in {
      google-chrome = browser;
      vivaldi = browser;
    };
  }
