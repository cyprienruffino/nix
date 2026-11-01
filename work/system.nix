# Work role, system side: docker. Only the `nixos-work` flake output imports
# this; being imported is what makes it active. Hardware quirks of the work laptop live in
# hosts/nixos-work/, not here.
{ ... }:

{
  # Docker daemon + CLI. The daemon is work-only; the docker group grant
  # lives here too (docker group ≈ passwordless root, so it should not
  # exist on machines without the daemon).
  virtualisation.docker.enable = true;
  users.users."cyprien".extraGroups = [ "docker" ];

}
