# Work home-manager profile. Only the `cyprien@nixos-work` flake output imports
# this directory, so nothing here needs gating: being imported is what makes it
# active. Layered on top of home-manager/home.nix, mirroring its layout
# (packages.nix + packages/, shell/).
{ lib, ... }:

{
  imports = import ../../lib/import-dir.nix { inherit lib; } { dir = ./.; };
}
