# The work laptop as a machine: identity and hardware quirks. The work *role*
# (agents, docker, work packages) lives in work/; the `nixos-work` flake output
# combines the two.
{ ... }:

{
  imports = [ ./keyboard.nix ];

  # Distinct hostname so `--flake .` (no fragment) auto-selects the work
  # profile — both for nixos-rebuild and for standalone home-manager, which
  # matches homeConfigurations."cyprien@<hostname>". Prevents a plain `nrs`
  # from silently reverting a work machine to the personal profile and
  # de-enrolling the agents in work/system.nix.
  networking.hostName = "nixos-work";
}
