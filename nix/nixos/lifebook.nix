# Fujitsu LIFEBOOK WU2/F3 (FMVWF3U28): Core i5-1135G7, 16GB, dual-booted with
# a small Windows kept around for Office.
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

  time = {
    timeZone = "Asia/Tokyo";
    # Windows keeps the RTC in local time; without this each OS shifts the
    # other's clock by nine hours.
    hardwareClockInLocalTime = true;
  };

  # Measured under Windows: the chassis sustains ~15W (all cores at 100% settle
  # at 2.4GHz / 83C without throttling), but one or two busy threads turbo to
  # 85-91C. Turbo off held the same two-thread load at 66-71C, and all-core
  # throughput is power-limited below the turbo range anyway.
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

  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  programs.niri.enable = true;
  # The keyring niri brings along ships its own SSH agent, which NixOS refuses
  # to run next to programs.ssh.startAgent. Keep the OpenSSH one from
  # common.nix so every host resolves keys the same way.
  services.gnome.gcr-ssh-agent.enable = false;

  services.greetd = {
    enable = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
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

  programs.firefox.enable = true;

  # Applying the Home Manager profile for the first time already needs git.
  programs.git.enable = true;

  system.stateVersion = "26.05";
}
