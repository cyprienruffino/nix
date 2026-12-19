# Builds aarch64-linux packages under QEMU, for the reMarkable tablets
# (reNix): the laptop builds the same native derivations as the tablets,
# then pushes them with `nix copy`. Also adds aarch64-linux to Nix's
# extra-platforms, so those builds run locally.
{ ... }:

{
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
}
