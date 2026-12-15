# NixOS Configuration

Personal NixOS setup managed with flakes and Home Manager.

- **System changes** (require sudo): `sudo nixos-rebuild switch --flake . --impure`
- **User changes** (no sudo): `home-manager switch --flake .`

The machine's hostname selects the profile: `nixos` machines get the personal
profile, `nixos-work` machines the work one (docker, work packages, keyboard
fixes). The same commands and aliases work everywhere.
To move a machine to the other profile, run one explicit rebuild — e.g.
`sudo nixos-rebuild switch --flake .#nixos-work --impure` — after which the
bare aliases follow the new hostname (an activation script updates the runtime
hostname immediately; no reboot needed).

`--impure` is deliberate: the machine-specific `hardware-configuration.nix` is
imported from `/etc/nixos/` rather than tracked here, so one repo works on any
machine (see [Fresh install setup](#fresh-install-setup)).

## Cheat-sheet

### Day-to-day

| Command | What it does |
|---|---|
| `hms` | Apply home-manager changes (also `git add --intent-to-add`s new files so the flake can see them) |
| `hmn` | Show home-manager changelog |
| `nrs` or `sudo nixos-rebuild switch --flake /home/cyprien/nix --impure` | Apply system changes |
| `sudo nixos-rebuild test --flake ... --impure` | Apply without making it the boot default |
| `sudo nixos-rebuild boot --flake ... --impure` | Stage for next boot only |
| `nfu` or `nix flake update` | Update all inputs to latest (nixpkgs, home-manager…) |
| `nix flake update nixpkgs` | Update a single input |

### Packages

| Command | What it does |
|---|---|
| `nix search nixpkgs#<name>` | Search for a package |
| `nix shell nixpkgs#<name>` | Temporarily add a package to PATH |
| `nix run nixpkgs#<name>` | Run a package without installing it |
| `nix eval nixpkgs#<name>.version` | Check the version in nixpkgs |

### Generations & cleanup

| Command | What it does |
|---|---|
| `nixos-rebuild list-generations` | List system generations |
| `home-manager generations` | List home-manager generations |
| `sudo nix-collect-garbage -d` | Delete all old system generations and GC |
| `nix-collect-garbage -d` | Delete old home-manager generations and GC |
| `nix store gc` | GC without deleting generations |

### Debugging

| Command | What it does |
|---|---|
| `nix flake check` | Validate the flake |
| `home-manager build --flake .#"cyprien@nixos"` | Build without activating |
| `nix log <drv-path>` | Show build log for a derivation |
| `nix why-depends nixpkgs#foo nixpkgs#bar` | Why does foo pull in bar? |
| `nix-store -q --references <path>` | List runtime dependencies of a store path |


## Fresh install setup

After a fresh NixOS install, clone this repo and run these steps once.

On the laptops, the installer-generated `/etc/nixos/hardware-configuration.nix`
stays where it is — it is the machine-specific source of truth, and
`system/laptop.nix` imports it from there. That import is what makes laptop
system rebuilds need `--impure`; the trade-off is that this repo works
unmodified on any laptop. (`/etc/nixos/configuration.nix` becomes dead weight
once the flake is in charge.) bob is the exception: its hardware config is
tracked in-repo (`hosts/bob/hardware-configuration.nix`), so `.#bob` rebuilds
are pure.

### 1. Rebuild the system from the flake

Flakes and git aren't available yet on a bare install, so bring your own git
and enable flakes for just this one command (the rebuild then enables them
permanently):

```bash
nix-shell -p git
sudo env PATH="$PATH" nixos-rebuild switch --flake .#nixos --impure \
  --option extra-experimental-features "nix-command flakes"
```

> **Work machine?** Use `.#nixos-work` instead. The explicit fragment is only
> needed this first time: the work profile sets the hostname to `nixos-work`,
> and every later rebuild auto-selects the profile from the hostname.

> **bob (the TV box)?** Use `.#bob`, no `--impure` needed. First partition like
> the old Arch layout (1G ESP + swap + ext4 root), run `nixos-generate-config`
> and update `hosts/bob/hardware-configuration.nix` with the new UUIDs. After
> install: pair the Wiimote, log ProtonVPN/Spotify/Firefox back in, and check
> `sudo docker ps` on the old system before wiping — containers and /home data
> are not reproduced (full notes in `hosts/bob/default.nix`).

### 2. Bootstrap Home Manager

```bash
mkdir -p ~/.local/state/nix/profiles
nix shell nixpkgs#home-manager --command home-manager switch --flake .
```

Home Manager now manages itself — no need to repeat this step. It also picks
its profile from the hostname (`cyprien@nixos` vs `cyprien@nixos-work`), so
rebuild the system first on a work machine.

> Nix flakes only see git-tracked files. The `hms` alias runs
> `git add --intent-to-add -A` before switching, which makes new files visible
> to the flake without staging their content.

## Directory structure

```
.
├── flake.nix               # Outputs; each variant is the list of modules it imports
├── lib/
│   └── import-dir.nix      # importDir: every module in a directory, for `imports`
├── system/
│   ├── configuration.nix   # Core shared by every machine (sudo required to apply)
│   ├── laptop.nix          # Laptop base: KDE, kernel pin, DisplayLink, fr keymap
│   └── nix-ld.nix          # Libraries for pip-installed native binaries
├── hosts/
│   ├── nixos-work/         # The work laptop: hostname, keyd Copilot-key remap
│   └── bob/                # The TV box: GNOME+plank, Wiimote, own hardware config & home
├── work/                   # Work role, imported only by the *-work outputs
│   ├── system.nix          # docker
│   └── home/               # Same layout as home-manager/: packages.nix + packages/, shell/
└── home-manager/           # home.nix auto-imports every subdir and .nix file
    ├── home.nix            # Entry point; maps res/ into ~/.local/res
    ├── packages.nix        # Flat list of user packages
    ├── fonts.nix           # fontconfig + JetBrains Mono Nerd Font
    ├── packages/           # Per-package config (git, kitty, plasma, …)
    ├── scripts/            # Small personal scripts wrapped as packages
    ├── shell/              # zsh, aliases, direnv, zoxide
    └── portals/            # xdg-desktop-portal/kwallet ordering fixes
```
