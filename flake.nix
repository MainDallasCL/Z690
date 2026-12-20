{
  description = "Z690 config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    
    # CachyOS kernel for NixOS
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # NixOS hardware
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixPak the backbone of sandboxing here
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixFlix for pirated movies
    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Flatpaks for pirated minecraft xD
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # Vintage Story
    vintagestory-nix = {
      url = "git+https://codeberg.org/PierreBorine/vintagestory-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Noctalia desktop shell (bar, launcher, lock screen, notifications...).
    # Provides `homeModules.default` -> `programs.noctalia`.
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin theme ports for home-manager.
    catppuccin = {
      url = "github:catppuccin/nix/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ryan4yin's wallpapers (plain files, not a flake).
    wallpapers = {
      url = "github:ryan4yin/wallpapers";
      flake = false;
    };

    # Gonna try omarchy-like config too
    nixarchy.url = "github:olafkfreund/nixarchy/v4.0.1-1";
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-unstable,
    home-manager,
    nix-cachyos-kernel,
    nixos-hardware,
    nixpak,
    nixflix,
    nix-flatpak,
    ...
  } @ inputs: let
    userArgs = import ./specialArgs.nix;
    pkgs-unstable = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
    };
  in {
    packages.x86_64-linux.lsw-gpu = nixpkgs.legacyPackages.x86_64-linux.callPackage ./modules/lsw-gpu.nix { };

    nixosConfigurations = {
      Z690 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; } // userArgs;
        modules = [
          {
            nixpkgs.overlays = [
              nix-cachyos-kernel.overlays.pinned
            ];
          }
          { networking.hostName = "Z690"; }

          # Since my machine is a desktop, Next line has been prohibited by the State of Vatican
          nixos-hardware.nixosModules.asus-zephyrus-gu603h

          nixflix.nixosModules.default
          nix-flatpak.nixosModules.nix-flatpak
          ./hosts/Z690.nix
          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs pkgs-unstable; } // userArgs;
            home-manager.users.dallas = import ./home-manager/hosts/Z690.nix;
          }
        ];
      };
      CY13 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; } // userArgs;
        modules = [
          {
            nixpkgs.overlays = [
              nix-cachyos-kernel.overlays.pinned
            ];
          }
          { networking.hostName = "CY13"; }
          nixos-hardware.nixosModules.common-cpu-amd
          nixos-hardware.nixosModules.common-gpu-amd
          nixos-hardware.nixosModules.common-pc-laptop
          nixos-hardware.nixosModules.common-pc-laptop-ssd
          nix-flatpak.nixosModules.nix-flatpak
          ./hosts/CY13.nix
          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs pkgs-unstable; } // userArgs;
            home-manager.users.dallas = import ./home-manager/hosts/CY13.nix;
          }
        ];
      };
      QPlus = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { inherit inputs; } // userArgs;
        modules = [
          { networking.hostName = "QPlus"; }
          ./hosts/QPlus.nix
#          home-manager.nixosModules.home-manager {
#            home-manager.useGlobalPkgs = true;
#            home-manager.useUserPackages = true;
#            home-manager.extraSpecialArgs = { inherit inputs; } // userArgs;
#            home-manager.users.dallas = import ./home-manager/hosts/CY13.nix;
#          }
        ];
      };
    };
  };
}
