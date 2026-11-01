{ lib, ... }:

{
  nixpkgs.config.allowUnfree = true;

  home.username = "cyprien";
  home.homeDirectory = "/home/cyprien";
  home.stateVersion = "26.05";

  # Auto-import every sibling module: subdirectories (via their default.nix)
  # and plain .nix files, so flat modules like packages.nix don't need a
  # directory of their own.
  imports = import ../lib/import-dir.nix { inherit lib; } {
    dir = ./.;
    except = [ "home.nix" ];
  };

  home.file = lib.mapAttrs'
    (name: _: lib.nameValuePair ".local/res/${name}" { source = ../res + "/${name}"; })
    (lib.filterAttrs (_: t: t == "regular") (builtins.readDir ../res));

  programs.home-manager.enable = true;
}
