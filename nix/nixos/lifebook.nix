{
  pkgs,
  username,
  ...
}: {
  imports = [
    ./common.nix
    ./lifebook-hardware.nix
  ];

  networking = {
    hostName = "naotaro-lifebook-nix";
    networkmanager.enable = true;
  };

  users.users.${username}.extraGroups = ["networkmanager"];

  services.tailscale.enable = true;

  boot.loader = {
    # Shares the 1GB ESP Windows already created, so old generations have to
    # be pruned rather than left to fill it.
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
      # Fedora keeps its kernels on its own ext4 /boot, which systemd-boot
      # cannot read, so hand over to the Fedora grub that can.
      extraEntries."fedora.conf" = ''
        title Fedora
        efi /EFI/fedora/shimx64.efi
        sort-key fedora
      '';
    };
    efi.canTouchEfiVariables = true;
  };

  # Without this the screen stays dark after every suspend: the firmware's
  # graphics SSDT cuts panel power underneath i915 (details in the .dsl
  # header). The kernel takes replacement ACPI tables from an uncompressed
  # cpio at the front of the initrd; check with `dmesg | grep -i override`.
  boot.initrd.prepend = [
    "${pkgs.runCommand "acpi-override.cpio" {nativeBuildInputs = [pkgs.acpica-tools pkgs.cpio];} ''
      mkdir -p kernel/firmware/acpi
      iasl -p kernel/firmware/acpi/ssdt4 ${./lifebook-ssdt4.dsl}
      find kernel | sort | cpio -H newc --create --reproducible > $out
    ''}"
  ];

  boot.kernelParams = ["mem_sleep_default=deep"];

  # The power button is a control-method one (PNP0C0C) reached through the EC,
  # and the press that wakes the machine from S3 still arrives as KEY_POWER
  # once resume is done. Acting on it put the machine straight back to sleep,
  # and that second suspend, a second after the first resume, never came back.
  # niri hands the key to logind (niri/config.kdl), which ignores it; a long
  # press still forces the power off in hardware.
  services.logind.settings.Login.HandlePowerKey = "ignore";

  # The lid's GPE 0x24 is also its wake GPE (_PRW in the DSDT), and Linux
  # leaves wake GPEs off at runtime: the firmware's _E24, which notifies LID,
  # never ran, so neither logind nor niri saw the lid close and the panel
  # stayed on in clamshell. Windows enables it; check with
  # `cat /sys/firmware/acpi/interrupts/gpe24`, which counts once it is. The
  # kernel matches "enable\n" newline and all, and tmpfiles writes none of its
  # own, so the escape has to reach it.
  systemd.tmpfiles.rules = ["w /sys/firmware/acpi/interrupts/gpe24 - - - - enable\\n"];

  time = {
    timeZone = "Asia/Tokyo";
    # Windows keeps the RTC in local time; without this each OS shifts the
    # other's clock by nine hours.
    hardwareClockInLocalTime = true;
  };

  # Turbo off. Measured under Windows, one or two busy threads turbo to 85-91C
  # against 66-71C without, and all-core throughput is power-limited (~15W)
  # below the turbo range anyway.
  services.thermald.enable = true;
  # TLP names its profiles after the suffixes: _AC is "performance", _BAT
  # "balanced" and _SAV "power-saver", the last falling back to _BAT. It picks
  # performance on AC and balanced on battery; pd is the
  # power-profiles-daemon D-Bus interface that lets DMS switch among them.
  services.tlp = {
    enable = true;
    pd.enable = true;
    settings = {
      CPU_BOOST_ON_AC = 0;
      CPU_BOOST_ON_BAT = 0;
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_SAV = "power";
    };
  };

  # NixOS defaults to grayscale antialiasing (10-sub-pixel-none.conf). Both
  # panels here are RGB-stripe LCDs, at roughly 90 and 170 DPI, where the
  # three subpixels are worth having.
  fonts.fontconfig.subpixel.rgba = "rgb";
  # DejaVu, the NixOS default, has no Japanese, and without a Japanese font
  # named here fontconfig takes whichever installed font covers it, coding
  # fonts such as Firple included. The CJK fonts come from
  # fonts.enableDefaultPackages.
  fonts.fontconfig.defaultFonts = {
    sansSerif = ["Noto Sans" "Noto Sans CJK JP"];
    serif = ["Noto Serif" "Noto Serif CJK JP"];
    monospace = ["Noto Sans Mono" "Noto Sans Mono CJK JP"];
  };

  hardware.enableRedistributableFirmware = true;

  # A DisplayLink dock's monitors. Despite the name this needs no X server: it
  # is what loads the evdi module and starts the dlm service that feeds it.
  # The driver zip sits behind an EULA, so a fresh store needs it added by hand
  # first (README.md).
  services.xserver.videoDrivers = ["displaylink" "modesetting"];
  # The driver's suspend and shutdown hooks talk to DisplayLinkManager through
  # two FIFOs in /tmp, and opening a FIFO waits for the other end before any
  # read timeout starts. /tmp outlives a reboot here, so in a boot without the
  # dock the previous boot's FIFOs had no manager behind them: suspend never
  # got past the hooks and shutdown waited out its 90 seconds. "!" removes them
  # at boot only, never under a manager a dock has already started.
  systemd.tmpfiles.settings.displaylink = {
    "/tmp/PmMessagesPort_in"."r!" = {};
    "/tmp/PmMessagesPort_out"."r!" = {};
  };

  hardware.bluetooth = {
    enable = true;
    # An Amazon Echo hangs up within seconds of pairing and forgets this
    # machine unless it also gets an identity key over BR/EDR and can then
    # reach this machine over LE, as it does with phones. BlueZ hands out the
    # key only with privacy on, and the kernel starts that exchange only as
    # central, so pairing an Echo also takes the steps in README.md.
    settings.General.Privacy = "device";
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;

    # The UCM profiles this card exposes are mutually exclusive and each one
    # bundles the three HDMI outputs with exactly one analog output:
    #
    #   HiFi (HDMI1, HDMI2, HDMI3, Headphones, Mic1)  priority 10100
    #   HiFi (HDMI1, HDMI2, HDMI3, Mic1, Speaker)     priority 10000
    #
    # so the internal speaker only exists in the second one. With nothing in
    # the headphone jack its route reports available=no, but the HDMI1 route
    # in the same profile reports yes, which is enough for WirePlumber to call
    # the whole Headphones profile available and keep it for its higher
    # priority. The result is a card with no speaker sink whenever a monitor
    # is plugged in -- unplug HDMI and every output of that profile goes away,
    # it drops to the Speaker one and the speaker comes back.
    #
    # device.profile wins over the priorities in find-best-profile.lua as long
    # as the named profile is not unavailable, so pinning it here keeps the
    # speaker. Headphones then need a manual switch (DMS's audio panel, or
    # `wpctl set-profile <card> <n>`); no setting gets both, because the two
    # outputs never live in the same profile.
    wireplumber.extraConfig."50-lifebook-speaker" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            {
              "device.name" = "alsa_card.pci-0000_00_1f.3-platform-skl_hda_dsp_generic";
            }
          ];
          actions.update-props."device.profile" = "HiFi (HDMI1, HDMI2, HDMI3, Mic1, Speaker)";
        }
      ];
    };

    # With the sink roles on, BlueZ sets the Audio and Rendering bits in this
    # machine's class of device, and a speaker that can also play to others
    # (an Echo) takes it for a speaker: it offers only its source endpoints,
    # so it never shows up as an output here. This machine never needs to be
    # a Bluetooth speaker or headset, so keep the source-side roles only.
    wireplumber.extraConfig."51-bluetooth-source-only" = {
      "monitor.bluez.properties"."bluez5.roles" = ["a2dp_source" "bap_source" "hfp_ag"];
    };
  };

  programs.niri.enable = true;
  # The keyring niri brings along ships its own SSH agent, which NixOS refuses
  # to run next to programs.ssh.startAgent. Keep the OpenSSH one from
  # common.nix so every host resolves keys the same way.
  services.gnome.gcr-ssh-agent.enable = false;

  # Bar, launcher, notifications, lock screen, wallpaper and the settings
  # panels this machine otherwise lacks (Wi-Fi, Bluetooth, audio), in one
  # process. Here rather than in Home Manager because only NixOS has a module
  # for it, and the module also turns on the system services it reads
  # (accounts-daemon, i2c for external monitors' brightness). Its settings are
  # made in its own GUI and land in DankMaterialShell/ of this checkout
  # (nix/modules/desktop/niri.nix).
  programs.dms-shell.enable = true;
  # The module turns this on for its power-profile switch, but TLP above
  # already owns the CPU policy and serves the same interface through pd.
  services.power-profiles-daemon.enable = false;
  # DMS learns about the battery only through UPower; without the daemon its
  # bar and control center show none.
  services.upower.enable = true;

  # nixpkgs wraps the Electron applications (Slack, Visual Studio Code, Chrome)
  # so that they pass their Wayland, input-method and PipeWire flags only when
  # this is set; without it they run through XWayland, where fcitx5 cannot
  # reach them. It has to be a system session variable: home.sessionVariables
  # reaches a shell, not the graphical session (nix/modules/dev/emacs.nix).
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  # DMS opens Terminal=true entries (htop, bottom) as `$TERMINAL -e`, falling
  # back to xterm, which is not installed. DMS runs as a systemd user service,
  # so niri's environment block would not reach it either.
  environment.sessionVariables.TERMINAL = "wezterm";

  # programs.niri already puts nautilus in the closure as
  # xdg-desktop-portal-gnome's file chooser. This is what also puts it on PATH
  # and in the launcher; installing it from Home Manager instead would pull a
  # second copy out of unstable nixpkgs.
  environment.systemPackages = [pkgs.nautilus];

  # Trash and removable media in nautilus: without gvfs, deleting a file there
  # fails instead of moving it aside.
  services.gvfs.enable = true;

  services.greetd = {
    enable = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --theme 'border=blue;title=blue;time=blue;prompt=cyan;action=darkgray;button=blue' --cmd niri-session";
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = [pkgs.fcitx5-skk];
      # Installing the addon does not select it: with an en_US locale fcitx5
      # starts with the keyboard layout alone.
      settings.inputMethod = {
        GroupOrder."0" = "Default";
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "skk";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "skk";
      };
    };
  };

  # Caps Lock and Left Control trade places on the built-in keyboard only, as
  # karabiner does per device on the Macs. keyd rather than an xkb option
  # because xkb options are not per device under niri, and because this also
  # covers the greeter, the lock screen and the console.
  services.keyd = {
    enable = true;
    keyboards.internal = {
      ids = ["0001:0001"];
      settings.main = {
        capslock = "leftcontrol";
        leftcontrol = "capslock";
      };
    };
  };
  # keyd re-emits keys from a virtual keyboard, which libinput does not take
  # for a laptop's own: without this the touchpad's disable-while-typing
  # (niri/config.kdl) stops working.
  environment.etc."libinput/local-overrides.quirks".text = ''
    [keyd virtual keyboard]
    MatchUdevType=keyboard
    MatchName=keyd virtual keyboard
    AttrKeyboardIntegration=internal
  '';

  # The uaccess tag only takes effect before 73-seat-late.rules turns it into
  # ACLs, so these rules can't live in extraRules (99-local.rules).
  services.udev.packages = [
    # Remap (remap-keys.app) reaches the Keyball through WebHID, which opens
    # /dev/hidraw* as the logged-in user; hidraw nodes are root-only otherwise.
    # Its firmware is written through Web Serial (promicro-web-updater) to the
    # Pro Micro's Caterina bootloader, whose /dev/ttyACM* is root:dialout;
    # ModemManager must not probe it while the bootloader waits.
    (pkgs.writeTextDir "lib/udev/rules.d/70-keyball.rules" ''
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="5957", TAG+="uaccess"
      SUBSYSTEM=="tty", ATTRS{idVendor}=="1b4f", ATTRS{idProduct}=="9205", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
    '')
    # ZMK Studio reaches the torabo-tsuki through Web Serial, on the
    # /dev/ttyACM* its ZMK firmware exposes over USB, root:dialout as well;
    # ModemManager must not probe it either. 1d50:615e is the USB ID every
    # ZMK keyboard shares.
    (pkgs.writeTextDir "lib/udev/rules.d/70-torabo-tsuki.rules" ''
      SUBSYSTEM=="tty", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="615e", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
    '')
  ];

  programs.firefox.enable = true;

  # Applying the Home Manager profile for the first time already needs git.
  programs.git.enable = true;

  system.stateVersion = "26.05";
}
