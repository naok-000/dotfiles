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
      # from systemd-boot changes the measured boot path, so BitLocker would
      # demand the recovery key on every boot.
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

  # Turbo off. Measured under Windows, one or two busy threads turbo to 85-91C
  # against 66-71C without, and all-core throughput is power-limited (~15W)
  # below the turbo range anyway.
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
