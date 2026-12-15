# Hourly Unison sync with bob, the TV box (bob.soup.ovh): FreeTube's
# profiles.db both ways, and a full mirror of this repo (~/nix, .git included)
# onto bob. Driven from this side because bob always runs sshd while the
# laptop has none. Needs the ssh key to work non-interactively (agent or no
# passphrase) and unison on bob's PATH — declared in bob's own config, or
# `pacman -S unison` while it is still on Arch.
{ pkgs, ... }:

{
  home.packages = [ pkgs.unison ];

  home.file.".unison/bob-freetube.prf".text = ''
    # FreeTube profiles/subscriptions, two-way; newer side wins on conflict.
    root = /home/cyprien/.config/FreeTube
    root = ssh://cyprien@bob.soup.ovh//home/cyprien/.config/FreeTube
    path = profiles.db
    batch = true
    prefer = newer
    times = true
    sshargs = -o BatchMode=yes
  '';

  home.file.".unison/bob-nix.prf".text = ''
    # Mirror of the whole config repo, .git included, so bob holds a usable
    # backup of the laptop's config.
    root = /home/cyprien/nix
    root = ssh://cyprien@bob.soup.ovh//home/cyprien/nix
    batch = true
    prefer = newer
    times = true
    ignore = Name result
    ignore = Name .direnv
    ignore = Path .claude/worktrees
    sshargs = -o BatchMode=yes
  '';

  systemd.user.services.unison-bob = {
    Unit.Description = "Unison sync of FreeTube profiles and ~/nix with bob";
    Service = {
      Type = "oneshot";
      # Run both profiles even if the first one fails; surface any failure.
      ExecStart = pkgs.writeShellScript "unison-bob" ''
        rc=0
        ${pkgs.unison}/bin/unison bob-freetube || rc=$?
        ${pkgs.unison}/bin/unison bob-nix || rc=$?
        exit $rc
      '';
    };
  };

  systemd.user.timers.unison-bob = {
    Unit.Description = "Hourly unison sync with bob";
    Timer = {
      OnCalendar = "hourly";
      Persistent = true;
      RandomizedDelaySec = "5m";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
