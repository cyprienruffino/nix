# herdr — agent multiplexer (github:herdrdev/herdr), the upstream project the
# retired Runway fork tracked. Unlike the fork (which had to run from a git
# checkout so its self-updater and `herdr host update` could rebuild it), the
# upstream binary is a plain package; it ships in nixpkgs-unstable only, so it
# comes from pkgsUnstable.
#
# NOTE: the old fork binary at ~/.local/bin/herdr shadows this one (PATH puts
# ~/.local/bin first); delete it to switch over. The fork's build toolchain
# (rustup, gcc, zig) is gone from here with the checkout model.
{ pkgsUnstable, ... }:

{
  home.packages = [
    pkgsUnstable.herdr
  ];
}
