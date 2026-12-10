{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixwrap.url = "github:rti/nixwrap";
    millennium = {
      url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-shell = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter/stable-2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-files = {
      url = "github:duxlabs-dev/dux-files/stable-2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-search = {
      url = "github:duxlabs-dev/dux-search/stable-2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-gop = {
      url = "github:duxlabs-dev/dux-gop/stable-2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-calendar = {
      url = "github:duxlabs-dev/dux-calendar/stable-2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # niri-spicy: niri + feature branches (Vulkan renderer, HDR). It builds
    # against a patched smithay checked out next to it (Cargo `path` patch).
    niri-spicy = {
      url = "github:losnoco/niri/spicy-main";
      flake = false;
    };
    smithay-spicy = {
      url = "github:losnoco/smithay/spicy-master";
      flake = false;
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apple-silicon = {
      url = "github:nix-community/nixos-apple-silicon";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # M3 GPU/display stack for the asahi host. Not following nixpkgs on
    # purpose: the host builds on Aurora's pins to hit its binary cache.
    # On main because channel-testing still pins a kernel without
    # aurora-silicon/linux#3114/#3513 and an aura without aura#604 (the J504
    # display and GPU). Go back to channel-testing once it carries both.
    aurora.url = "github:aurora-silicon/nixos-aurora/main";
    catppuccin-limine = {
      url = "github:catppuccin/limine";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-darwin,
      nix-darwin,
      home-manager,
      nix-index-database,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ self.overlays.default ];
      };

      # A host directory holds the system config (default.nix) and the
      # home-manager config (home.nix).
      homeManagerConfig = host: {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.guillaume = import (host + "/home.nix");
        home-manager.extraSpecialArgs = { inherit inputs; };
      };

      mkHost =
        {
          host,
          lib ? nixpkgs.lib,
        }:
        lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            host
            nix-index-database.nixosModules.default
            home-manager.nixosModules.home-manager
            { nixpkgs.overlays = [ self.overlays.default ]; }
            (homeManagerConfig host)
          ];
        };
    in
    {
      overlays.default = import ./pkgs;

      packages.${system} = {
        inherit (pkgs)
          openrgb-git
          deezer-tui
          deezer-downloader
          xrizer-git
          ;
      };

      formatter.${system} = pkgs.nixfmt-tree;

      # `nix flake check` builds every NixOS host and checks formatting.
      checks.${system} = {
        formatting = pkgs.runCommand "check-formatting" { } ''
          find ${self} -name '*.nix' -exec ${pkgs.lib.getExe pkgs.nixfmt} --check {} +
          touch $out
        '';
      }
      # (only hosts of this system: the aarch64 pi would build under emulation)
      // nixpkgs.lib.mapAttrs (_: host: host.config.system.build.toplevel) (
        nixpkgs.lib.filterAttrs (
          _: host: host.pkgs.stdenv.hostPlatform.system == system
        ) self.nixosConfigurations
      );

      nixosConfigurations = {
        guillaume-desktop = mkHost { host = ./hosts/desktop; };
        guillaume-laptop = mkHost { host = ./hosts/laptop; };
        # Headless Docker host, no home-manager. SD image:
        #   nix build .#nixosConfigurations.pi.config.system.build.sdImage
        pi = nixpkgs.lib.nixosSystem {
          modules = [ ./hosts/pi ];
        };
        guillaume-asahi = mkHost {
          host = ./hosts/asahi;
          inherit (inputs.aurora.inputs.nixpkgs) lib;
        };
      };

      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        pkgs = import nixpkgs-darwin {
          system = "aarch64-darwin";
          config.allowUnfree = true;
        };

        modules = [
          ./hosts/mac
          home-manager.darwinModules.home-manager
          (homeManagerConfig ./hosts/mac)
          { home-manager.backupFileExtension = "bak"; }
        ];
      };
    };
}
