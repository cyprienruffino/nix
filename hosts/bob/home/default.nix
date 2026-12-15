# bob's home profile — standalone, like the laptop ones, but it does NOT
# share home-manager/ (that tree is the laptop desktop: KDE bits, dev tools,
# heavy apps). The TV box wants a small fixed set.
{ config, pkgs, lib, ... }:

let
  dash-to-plank = pkgs.callPackage ./packages/dash-to-plank { };
in
{
  nixpkgs.config.allowUnfree = true; # spotify

  home.username = "cyprien";
  home.homeDirectory = "/home/cyprien";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    firefox
    freetube
    jellyfin-desktop
    spotify
    vlc
    lutris
    tilda
    plank
    ulauncher
    proton-vpn
    # The python libs the Arch box carried for ulauncher extensions
    (python3.withPackages (ps: with ps; [
      deepl
      parsedatetime
      pint
      pylatexenc
      simpleeval
      thefuzz
      tornado
    ]))
    # GNOME shell extensions (installed; only the dconf list below is enabled)
    dash-to-plank
    gnomeExtensions.appindicator
    gnomeExtensions.applications-menu
    gnomeExtensions.hide-top-bar
  ];

  home.sessionVariables.EDITOR = "micro";
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.zsh = {
    enable = true;
    history = {
      path = "$HOME/.histfile";
      size = 1000;
      save = 1000;
    };
    defaultKeymap = "emacs";
    initContent = ''
      setopt extendedglob nomatch notify
      unsetopt autocd beep
      autoload -Uz promptinit && promptinit && prompt redhat
      bindkey "^[[1;5C" forward-word
      bindkey "^[[1;5D" backward-word
      bindkey "^[[3~"   delete-char
      bindkey '^[[3;5~' kill-word
      bindkey '\e[1~'   beginning-of-line
      bindkey '\e[H'    beginning-of-line
      bindkey '\eOH'    beginning-of-line
      bindkey '\e[4~'   end-of-line
      bindkey '\e[F'    end-of-line
      bindkey '\eOF'    end-of-line
    '';
  };

  # Same user units as on Arch: ulauncher daemon + plank autostarted.
  systemd.user.services.ulauncher = {
    Unit = {
      Description = "Linux Application Launcher";
      After = [ "graphical-session.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.ulauncher}/bin/ulauncher --hide-window";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  xdg.configFile."autostart/plank.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Plank
    Exec=plank
    Icon=plank
    Categories=Utility;
  '';

  dconf.settings = {
    "org/gnome/shell" = {
      enabled-extensions = [
        "dash-to-plank@hardpixel.eu"
        "apps-menu@gnome-shell-extensions.gcampax.github.com"
        "appindicatorsupport@rgcjonas.gmail.com"
      ];
      favorite-apps = [
        "firefox.desktop"
        "freetube.desktop"
        "org.gnome.Nautilus.desktop"
        "net.lutris.Lutris.desktop"
      ];
    };
    # TV box: never blank or suspend.
    "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";
    "org/gnome/desktop/session".idle-delay = lib.hm.gvariant.mkUint32 0;
    "org/gnome/desktop/interface".color-scheme = "prefer-dark";
    "net/launchpad/plank/docks/dock1" = {
      dock-items = [
        "net.launchpad.plank.AppsLauncher.dockitem"
        "firefox.dockitem"
        "freetube.dockitem"
        "spotify.dockitem"
        "org.gnome.Nautilus.dockitem"
        "net.lutris.Lutris.dockitem"
      ];
      pinned-only = false;
      theme = "DashToPlank";
    };
  };
}
