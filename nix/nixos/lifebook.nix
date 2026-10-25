# Fujitsu LIFEBOOK WU2/F3 (FMVWF3U28): Core i5-1135G7, 16GB, dual-booted with
# a small Windows kept around for Office. The bare-metal counterpart of
# nix/nixos/wsl.nix; the desktop itself (niri config, bar, launcher) is
# user-level and lives in nix/modules/desktop/niri.nix.
{
  pkgs,
  lib,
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

  boot.loader = {
    # Shares the 1GB ESP Windows already created, so old generations have to
    # be pruned rather than left to fill it.
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
      # C: is BitLocker-encrypted and sealed to the TPM. Chainloading Windows
      # from systemd-boot changes the measured boot path, which makes BitLocker
      # demand the recovery key on every boot. With this set, picking Windows
      # in the menu sets BootNext and reboots so the firmware starts it
      # directly.
      rebootForBitlocker = true;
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

  time = {
    timeZone = "Asia/Tokyo";
    # Windows keeps the RTC in local time; without this each OS shifts the
    # other's clock by nine hours.
    hardwareClockInLocalTime = true;
  };

  # Thermals are the reason this machine runs NixOS at all. Measured under
  # Windows before the switch: the chassis sustains roughly 15W (all cores at
  # 100% settle at 2.4GHz / 83C without throttling), but one or two busy
  # threads turbo their way to 85-91C and the fan follows. With turbo off the
  # same two-thread load held 66-71C, at no cost to all-core throughput, which
  # is power-limited below the turbo range anyway.
  services.thermald.enable = true;
  services.tlp = {
    enable = true;
    settings = {
      CPU_BOOST_ON_AC = 0;
      CPU_BOOST_ON_BAT = 0;
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
    };
  };

  # SOF audio and the AX201 both need firmware blobs.
  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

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
    # speaker. Headphones then need a manual switch (wiremix, or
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
  };

  # Pulls in the portals, polkit and keyring a bare compositor lacks.
  programs.niri.enable = true;
  # The keyring niri brings along ships its own SSH agent, which NixOS refuses
  # to run next to programs.ssh.startAgent. Keep the OpenSSH one from
  # common.nix so every host resolves keys the same way.
  services.gnome.gcr-ssh-agent.enable = false;

  # nixpkgs wraps the Electron applications (Slack, Visual Studio Code, Chrome)
  # so that they pass their Wayland, input-method and PipeWire flags only when
  # this is set; without it they run through XWayland, where fcitx5 cannot
  # reach them. It has to be a system session variable: home.sessionVariables
  # reaches a shell, not the graphical session (nix/modules/dev/emacs.nix).
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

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
    # Colour names are the console's 16, which console.colors below maps to
    # the desktop's palette.
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --theme 'border=blue;title=blue;time=blue;prompt=cyan;action=darkgray;button=blue' --cmd niri-session";
  };

  # The greeter and the ttys in the colours of the desktop chrome
  # (nix/modules/desktop/niri.nix). Black is the theme's background rather
  # than its pure black, which is what makes the console match.
  console.colors = let
    theme = import ../theme/modus-vivendi-tinted.nix;
  in
    map (lib.removePrefix "#") (with theme.ansi; [
      theme.background
      red
      green
      yellow
      blue
      magenta
      cyan
      white
      brightBlack
      brightRed
      brightGreen
      brightYellow
      brightBlue
      brightMagenta
      brightCyan
      brightWhite
    ]);

  # System-wide SKK, matching DDSKK/skkeleton in the editors and macSKK on
  # macOS (nix/modules/dev/skk.nix).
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

  programs.firefox.enable = true;

  # User tools come from Home Manager, but applying that profile for the first
  # time already means working in this repository.
  programs.git.enable = true;

  system.stateVersion = "26.05";
}
