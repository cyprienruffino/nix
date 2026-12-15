# System configuration shared by ALL machines (laptops and bob alike): boot
# loader, networking, audio, the user, nix itself. Desktop environment and
# machine-class quirks live elsewhere — system/laptop.nix for the laptops,
# hosts/<name>/ for per-machine identity.

{ config, pkgs, lib, ... }:

{
  imports = [ ./nix-ld.nix ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  # The hostname selects the flake output: `--flake .` resolves to
  # nixosConfigurations.<hostname>, so `nixos` machines get the personal
  # profile, `nixos-work` machines (set in hosts/nixos-work/) the work one,
  # and `bob` (set in hosts/bob/) the TV box.
  networking.hostName = lib.mkDefault "nixos";

  # nixos-rebuild switch updates /etc/hostname but NOT the kernel hostname —
  # that normally happens only at boot. Without this, switching a machine to
  # the other profile leaves `hostname` stale, and the next bare nrs/hms
  # quietly selects the OLD profile again (this actually happened). Setting it
  # during activation makes profile switches take effect immediately.
  system.activationScripts.setHostname = ''
    ${pkgs.nettools}/bin/hostname ${lib.escapeShellArg config.networking.hostName}
  '';
  networking.nameservers = [ "9.9.9.9" "149.112.112.112" ]; # Quad9

  # Enable networking
  networking.networkmanager.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable bluetooth.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;

    extraConfig.pipewire."92-low-latency" = {
      context.properties = {
        default.clock.rate = 48000;
        default.clock.quantum = 128;
        default.clock.min-quantum = 64;
        default.clock.max-quantum = 512;
      };
    };
  };



  # Define a user account. Don't forget to set a password with ‘passwd’.
  # (adbusers only matters on the laptops, but group membership is a merged
  # list — keeping it here keeps the laptop closures byte-identical.)
  users.users."cyprien" = {
    isNormalUser = true;
    description = "Cyprien Ruffino";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "adbusers" ];
  };

  # Enable zsh system-wide (required to set it as default shell)
  programs.zsh.enable = true;

  # Enable flakes and new nix CLI
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # nh handles generation cleanup + GC for both system and user profiles
  # (runs as root, unlike a home-manager nh timer). Replaces nix.gc, which
  # cannot be enabled alongside it. `flake` sets NH_FLAKE for the nh CLI.
  programs.nh = {
    enable = true;
    flake = "/home/cyprien/nix";
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
