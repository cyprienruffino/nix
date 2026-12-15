{
  description = "Cyprien's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    # Kernel pin: the nixos-26.05 rev that shipped linux 7.2.7. 7.2.11 never
    # registers the CS35L63 amps' DAI, so sof_sdw builds no sound card at all.
    # Only boot.kernelPackages comes from here; drop once 7.2.x is fixed.
    nixpkgs-kernel.url = "github:nixos/nixpkgs/1bc55b9def8165e82073919945c3239903fe4dc2";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # Claude Desktop for Linux — not in nixpkgs. Built against unstable, so
    # follow nixpkgs-unstable rather than our 26.05 pin.
    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, nixpkgs-kernel, home-manager, plasma-manager, claude-desktop, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      # Instantiate unstable with allowUnfree so unfree deps resolve (e.g. the
      # coder CLI wraps itself with terraform, which is BSL-licensed).
      pkgsUnstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      # Build the host, optionally layering extra modules on top. Variants are
      # selected by what they import, not by flags: the work outputs add the
      # work/ role and the work laptop's
      # hosts/ entry; the personal outputs never see any of it.
      mkHost = extraModules: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs.pkgsKernel = nixpkgs-kernel.legacyPackages.${system};
        modules = [ ./system/configuration.nix ] ++ extraModules;
      };

      # Claude Desktop's flake package, ready to drop into home.packages.
      claude-desktop-pkg = claude-desktop.packages.${system}.default;

      mkHome = extraModules: home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit pkgsUnstable claude-desktop-pkg; };
        modules = [
          ./home-manager/home.nix
          plasma-manager.homeModules.plasma-manager
        ] ++ extraModules;
      };
    in {
      nixosConfigurations = {
        nixos = mkHost [ ./system/laptop.nix ];
        nixos-work = mkHost [
          ./system/laptop.nix
          ./hosts/nixos-work
          ./work/system.nix
        ];
        bob = mkHost [ ./hosts/bob ];
      };

      homeConfigurations = {
        "cyprien@nixos" = mkHome [ ];
        "cyprien@nixos-work" = mkHome [ ./work/home ];
        # bob shares nothing with the laptop home profile (home-manager/ is
        # the KDE/dev desktop), so it is built directly from its own module.
        "cyprien@bob" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [ ./hosts/bob/home ];
        };
      };
    };
}
