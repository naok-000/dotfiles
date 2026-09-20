# PLACEHOLDER, written before the machine was installed so the profile could be
# evaluated and built ahead of time. Replace the whole file during install:
#
#   $ nixos-generate-config --root /mnt --show-hardware-config \
#       > nix/nixos/lifebook-hardware.nix
#
# The root label is what README.md tells the installer to create; the ESP is
# the existing Windows one, identified by its GPT partition GUID.
{
  lib,
  modulesPath,
  ...
}: {
  imports = [(modulesPath + "/installer/scan/not-detected.nix")];

  boot.initrd.availableKernelModules = ["xhci_pci" "thunderbolt" "nvme" "usb_storage" "sd_mod"];
  boot.kernelModules = ["kvm-intel"];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-partuuid/d4b72493-05ec-4938-9b17-ec5d774db259";
    fsType = "vfat";
    options = ["fmask=0077" "dmask=0077"];
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
