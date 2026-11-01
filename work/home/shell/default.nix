# Work-only shell environment, mirroring home-manager/shell/.
{ ... }:

{
  # Global npm installs (`npm i -g`, prefix ~/.npm-global) land here.
  home.sessionPath = [ "$HOME/.npm-global/bin" ];
}
