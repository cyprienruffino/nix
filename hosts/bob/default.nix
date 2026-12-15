# bob — the TV desktop (Fujitsu ESPRIMO Q920, i5-4590T, 8 GB, Intel HD 4600).
# Inventoried from its Arch install on 2026-12-15 and reproduced here: GNOME
# on GDM, the Wiimote remote, docker, sshd. The box lives at bob.soup.ovh and
# the laptop unisons FreeTube profiles and this repo onto it (see
# home-manager/unison-sync.nix).
#
# Not carried over from Arch, by design: logins (ProtonVPN, Spotify, Firefox
# profile), docker containers/volumes, /home data, and the never-enabled
# openweather/pixel-saver GNOME extensions (not in nixpkgs).
{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "bob";

  time.timeZone = "Europe/Paris";
  # The Arch box never set a locale and ran on systemd's C.UTF-8 fallback.
  i18n.defaultLocale = "C.UTF-8";

  # GNOME on GDM, Wayland session (what the Arch box ran; plank lives in
  # XWayland).
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.openssh.enable = true;
  users.users."cyprien".openssh.authorizedKeys.keys = [
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCr75c32l1ZJdVz+li8Ddm4/YhT4UFfg4TY+XuJOoqNy0+2N3H1b82yrDlwUzsh14TUZzx6MvWIqNAs4g2YY0Nkgx36zMVCqjBepk0byXAjI9IiXtBAFAEIM2CCd68CVJltW5fK0PF/LlkB7bL+7ufxfwtsM23dRE1n0QcCqB5OXTu5pMaXcfmjVJelMZ52nuCqlIThafDK+l3hWo0tAYkrqyGe6i1uOdFoK5idgekvWO9T2ditS4fW3GQ0v5wwsS8ujR76qKGX5+4obqqMyNCRJUPb2N8CgF4OpXPGuNWnC5RyBHDJe7afIDRMCHSZQ7kZiX7blLgAgtrVFm2F+2wn"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKERGEA1KJk8vQxl+FQLUXRTBjbSlUNJg0aPogFDMF2q cyprien@nixos"
  ];

  virtualisation.docker.enable = true;

  # 32-bit GL for lutris/wine runners.
  hardware.graphics.enable32Bit = true;

  # Wiimote → pointer/remote mapping (cwiid), same unit as Arch's
  # wminput_wii.service. wminput injects events through uinput.
  boot.kernelModules = [ "uinput" ];
  environment.etc."cwiid/wminput/custom".source = ./wminput-custom;
  systemd.services.wminput-wii = {
    description = "Wiimote service";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      StartLimitIntervalSec = 400;
      StartLimitBurst = 3;
    };
    serviceConfig = {
      ExecStart = "${pkgs.cwiid}/bin/wminput -c /etc/cwiid/wminput/custom -w";
      Restart = "always";
      RestartSec = 5;
    };
  };

  # CLI/system tools that were explicit on Arch; GNOME core apps come with the
  # desktop module, the extra GNOME apps live here too.
  environment.systemPackages = with pkgs; [
    git
    wget
    htop
    micro
    nano
    net-tools
    wmctrl
    efibootmgr
    unison # server side of the laptop's hourly sync (home-manager/unison-sync.nix)
    # GNOME extras beyond the core set
    gnome-tweaks
    gnome-maps
    gnome-music
    gnome-weather
    gnome-contacts
    gnome-calendar
    gnome-clocks
  ];
}
