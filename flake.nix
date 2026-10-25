{
  description = "naok-000 Home Manager configuration";
  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    markdown-formatter-ja.url = "github:naok-000/markdown-formatter-ja";
    orgo = {
      url = "github:naok-000/orgo";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # OmniWM is not in nixpkgs; the upstream README points at this
    # community package. Taken as a plain source tree (not a flake) so only
    # pkgs/omniwm.nix is used, evaluated against our own nixpkgs, and none
    # of that repository's inputs end up in flake.lock.
    omniwm-src = {
      url = "github:DavSanchez/nix-dotfiles";
      flake = false;
    };
  };

  outputs = inputs @ {
    self,
    nix-darwin,
    nixpkgs,
    nixpkgs-stable,
    nixos-wsl,
    nixos-hardware,
    neovim-nightly-overlay,
    home-manager,
    llm-agents,
    markdown-formatter-ja,
    orgo,
    omniwm-src,
    ...
  }: let
    inherit (nixpkgs) lib;

    systems = ["aarch64-darwin" "x86_64-linux"];
    forAllSystems = lib.genAttrs systems;

    dotfilesRoot = ./.;

    overlaysFor = {nightlyEditors}:
      import ./nix/overlays/default.nix {
        inherit lib neovim-nightly-overlay llm-agents markdown-formatter-ja orgo omniwm-src nightlyEditors;
      };

    # Unfree packages are opted into one at a time rather than with a blanket
    # allowUnfree, so that adding one stays a visible decision.
    unfreePackages = [
      # GitHub Copilot Product Specific Terms. Pulled in by
      # nix/home/packages.nix so copilot.vim can run a pinned language server
      # instead of shelling out to npx on every startup.
      "copilot-language-server"
      # Google Chrome Terms of Service. naotaro-lifebook-nix only
      # (nix/modules/desktop/niri.nix).
      "google-chrome"
      # Slack Terms of Service. naotaro-lifebook-nix only
      # (nix/modules/desktop/niri.nix).
      "slack"
      # Microsoft's own licence on the Microsoft build of Visual Studio Code;
      # only the source it is built from is MIT. naotaro-lifebook-nix only
      # (nix/modules/desktop/niri.nix).
      "vscode"
    ];

    # The nixpkgs `config` every profile shares. It has to be handed out twice:
    # mkPkgs imports nixpkgs itself, but darwinSystem builds its own pkgs
    # through the nixpkgs module, so nix/darwin/system.nix takes this through
    # specialArgs the same way it already takes the overlays.
    nixpkgsConfig = {
      allowUnfreePredicate = pkg:
        builtins.elem (lib.getName pkg) unfreePackages;
    };

    mkPkgs = {
      system,
      nightlyEditors ? false,
    }:
      import nixpkgs {
        inherit system;
        overlays = overlaysFor {inherit nightlyEditors;};
        config = nixpkgsConfig;
      };

    # Optional package groups from nix/home/packages.nix, plus the toggle that
    # picks which build of an editor a profile gets. macOS gets every group;
    # Linux profiles opt out of the heavy ones they have no use for.
    allFeatures = {
      llmAgents = true;
      latex = true;
      gui = true;
      cloud = true;
      containers = true;
      virtualization = true;
      embedded = true;
      # Build Neovim from upstream HEAD instead of the cached nixpkgs release.
      # Off everywhere by default: the nightly is a full local build and it
      # sometimes fails to compile.
      nightlyEditors = false;
      # Configure a niri desktop session (nix/modules/desktop/niri.nix).
      # Separate from `gui`, which only means "wants graphical applications":
      # a profile can want those without niri owning its session.
      niri = false;
    };
    headlessFeatures =
      allFeatures
      // {
        latex = false;
        gui = false;
        cloud = false;
        containers = false;
        virtualization = false;
        embedded = false;
      };
    linuxFeatures = headlessFeatures;

    mkProfile = profile @ {homeDirectory, ...}:
      profile
      // {
        dotfilesMutableRoot = "${homeDirectory}/workspace/ghq/github.com/naok-000/dotfiles";
      };

    profiles = {
      kobayashinaotaro = mkProfile {
        system = "aarch64-darwin";
        username = "kobayashinaotaro";
        homeDirectory = "/Users/kobayashinaotaro";
        features = allFeatures;
        darwinModules = [
          ./nix/modules/dev/fonts.nix
          ./nix/modules/dev/homebrew.nix
          ./nix/modules/dev/case-sensitive-src.nix
          ./nix/modules/dev/colima.nix
          ./nix/modules/dev/mlx-lm-server.nix
          ./nix/modules/dev/skhd.nix
        ];
        homeModule = ./nix/home/default.nix;
      };

      naotaro-lab-macmini = mkProfile {
        system = "aarch64-darwin";
        username = "kobayashinaotaro";
        homeDirectory = "/Users/kobayashinaotaro";
        features = headlessFeatures;
        darwinModules = [./nix/darwin/lab-macmini.nix];
        homeModule = ./nix/home/lab-macmini.nix;
      };

      ubuntu = mkProfile {
        system = "x86_64-linux";
        username = "naotaro-kobayashi";
        homeDirectory = "/home/naotaro-kobayashi";
        features = linuxFeatures;
      };

      nixos-wsl = mkProfile {
        system = "x86_64-linux";
        username = "naotaro-kobayashi";
        homeDirectory = "/home/naotaro-kobayashi";
        features = linuxFeatures;
      };

      naotaro-lifebook-nix = mkProfile {
        system = "x86_64-linux";
        username = "naotaro-kobayashi";
        homeDirectory = "/home/naotaro-kobayashi";
        features =
          linuxFeatures
          // {
            gui = true;
            niri = true;
          };
      };
    };

    mkFormatter = system: let
      pkgs = mkPkgs {inherit system;};
    in
      pkgs.writeShellApplication {
        name = "dotfiles-fmt";
        runtimeInputs = [pkgs.alejandra];
        text = ''
          if [ "$#" -eq 0 ]; then
            exec alejandra .
          fi

          exec alejandra "$@"
        '';
      };

    # Build common Home Manager user identity fields.
    mkUserHome = {
      username,
      homeDirectory,
    }: {
      home.username = username;
      home.homeDirectory = homeDirectory;
    };

    # Build the shared Home Manager module block for nix-darwin.
    mkHomeManagerModule = {
      username,
      homeDirectory,
      dotfilesMutableRoot,
      features,
      homeModule,
      ...
    }: {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.backupFileExtension = "backup";
      home-manager.extraSpecialArgs = {
        inherit dotfilesRoot dotfilesMutableRoot features;
      };
      home-manager.users.${username} =
        {
          imports = [homeModule];
        }
        // (mkUserHome {
          inherit username homeDirectory;
        });
    };

    # Build a nix-darwin system with shared overlays and Home Manager integration.
    mkDarwin = profile @ {
      system,
      username,
      homeDirectory,
      features,
      darwinModules,
      ...
    }:
      nix-darwin.lib.darwinSystem {
        inherit system;
        specialArgs = {
          inherit username homeDirectory nixpkgsConfig;
          overlays = overlaysFor {inherit (features) nightlyEditors;};
          hostPlatform = system;
          configurationRevision = self.rev or self.dirtyRev or null;
        };
        modules =
          [./nix/darwin/system.nix]
          ++ darwinModules
          ++ [
            home-manager.darwinModules.home-manager
            (mkHomeManagerModule profile)
          ];
      };

    # Build a standalone Home Manager configuration for non-darwin systems.
    mkHome = {
      system,
      username,
      homeDirectory,
      dotfilesMutableRoot,
      features,
    }:
      home-manager.lib.homeManagerConfiguration {
        pkgs = mkPkgs {
          inherit system;
          inherit (features) nightlyEditors;
        };
        extraSpecialArgs = {
          inherit dotfilesRoot dotfilesMutableRoot features;
        };
        modules = [
          ./nix/home/default.nix
          (mkUserHome {
            inherit username homeDirectory;
          })
        ];
      };
  in {
    darwinConfigurations = {
      kobayashinaotaro = mkDarwin profiles.kobayashinaotaro;
      naotaro-lab-macmini = mkDarwin profiles.naotaro-lab-macmini;
    };

    # The NixOS systems stay on stable nixpkgs without the overlays above: they
    # only need a base system, and pulling neovim-nightly or the Emacs patch
    # into them would rebuild the world for no benefit. User-level packages
    # come from the standalone Home Manager profiles below, which use unstable.
    nixosConfigurations = {
      nixos-wsl = nixpkgs-stable.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit (profiles.nixos-wsl) username;
        };
        modules = [
          nixos-wsl.nixosModules.default
          ./nix/nixos/wsl.nix
          ./nix/modules/dev/fonts.nix
        ];
      };

      naotaro-lifebook-nix = nixpkgs-stable.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit (profiles.naotaro-lifebook-nix) username;
        };
        modules = [
          nixos-hardware.nixosModules.common-cpu-intel
          nixos-hardware.nixosModules.common-pc-laptop
          nixos-hardware.nixosModules.common-pc-ssd
          ./nix/nixos/lifebook.nix
          ./nix/modules/dev/fonts.nix
        ];
      };
    };

    homeConfigurations = {
      ubuntu = mkHome profiles.ubuntu;
      nixos-wsl = mkHome profiles.nixos-wsl;
      naotaro-lifebook-nix = mkHome profiles.naotaro-lifebook-nix;
    };

    packages = forAllSystems (
      system: let
        pkgs = mkPkgs {inherit system;};
      in
        {
          inherit (pkgs) czg;
        }
    );

    formatter = forAllSystems mkFormatter;
  };
}
