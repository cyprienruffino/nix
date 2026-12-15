# bob's hardware config. Unlike the laptops (which import theirs from
# /etc/nixos — see system/laptop.nix), bob's is tracked in-repo: it is a
# remote headless-ish box, and keeping it here means `nixos-rebuild --flake
# .#bob` needs no --impure and no per-machine state.
#
# Partition UUIDs are from the live Arch system (one 480 GB SATA SSD: 1G ESP +
# 8G swap + ext4 root). If you reformat during the NixOS install (you will),
# run `nixos-generate-config` from the installer and update the
# fileSystems/swapDevices blocks below.
{ config, lib, modulesPath, ... }:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ehci_pci" "ahci" "usb_storage" "usbhid" "sd_mod" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/b530e556-cc51-42f4-bdee-9569e95a72ea";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/F1BE-B9C2";
    fsType = "vfat";
    options = [ "fmask=0022" "dmask=0022" ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/8e651507-67ed-49a9-ad98-b78d63e85db5"; }
  ];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
