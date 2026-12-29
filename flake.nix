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
    # nixpkgs has no Zen Browser.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    openai-skills = {
      url = "github:openai/skills";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    i-have-adhd = {
      url = "github:ayghri/i-have-adhd";
      flake = false;
    };
    shokai-skills = {
      url = "github:shokai/agent-skills";
      flake = false;
    };
    pstack = {
      url = "github:michael-denyer/pstack-claude";
      flake = false;
    };
    rose-pine-wallpapers = {
      url = "github:rose-pine/wallpapers";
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
    ...
  }: let
    inherit (nixpkgs) lib;

    systems = ["aarch64-darwin" "x86_64-linux"];
    forAllSystems = lib.genAttrs systems;

    dotfilesRoot = ./.;

    overlaysFor = {nightlyEditors}:
      import ./nix/overlays/default.nix {
        inherit lib neovim-nightly-overlay llm-agents nightlyEditors;
      };

    # Unfree packages are opted into one at a time rather than with a blanket
    # allowUnfree, so that adding one stays a visible decision.
    unfreePackages = [
      "copilot-language-server"
      # DisplayLink's EULA on its USB graphics driver. naotaro-lifebook-nix
      # only (nix/nixos/lifebook.nix).
      "displaylink"
      # Firefox Terms of Use on Mozilla's binary build, which zotero bundles
      # as its runtime. naotaro-lifebook-nix only
      # (nix/modules/desktop/niri.nix).
      "firefox-esr-140-bin-unwrapped"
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
      # Vivaldi's own EULA; its UI is closed source. naotaro-lifebook-nix only
      # (nix/modules/desktop/niri.nix).
      "vivaldi"
    ];

    # darwinSystem and nixosSystem build their own pkgs through the nixpkgs
    # module instead of mkPkgs, so nix/darwin/system.nix and
    # nix/nixos/common.nix need this config handed over separately.
    nixpkgsConfig = {
      allowUnfreePredicate = pkg:
        builtins.elem (lib.getName pkg) unfreePackages;
      # zotero still bundles Firefox ESR 140, which went end-of-life on
      # 2026-10-13. Drop this once nixpkgs moves zotero to a newer ESR.
      permittedInsecurePackages = ["firefox-esr-140-bin-unwrapped-140.17.0esr"];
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

    allFeatures = {
      llmAgents = true;
      latex = true;
      gui = true;
      cloud = true;
      containers = true;
      virtualization = true;
      embedded = true;
      # Neovim from upstream HEAD; nix/overlays/default.nix says why it is off.
      nightlyEditors = false;
      # Separate from `gui`: a profile can want graphical applications without
      # niri owning its session.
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
            latex = true;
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

    mkUserHome = {
      username,
      homeDirectory,
    }: {
      home.username = username;
      home.homeDirectory = homeDirectory;
    };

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
        inherit inputs dotfilesRoot dotfilesMutableRoot features;
      };
      home-manager.users.${username} =
        {
          imports = [homeModule];
        }
        // (mkUserHome {
          inherit username homeDirectory;
        });
    };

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
          inherit inputs dotfilesRoot dotfilesMutableRoot features;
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

    # Stable nixpkgs and no overlays: these provide the base system only.
    # User-level packages come from the standalone Home Manager profiles below,
    # on unstable.
    nixosConfigurations = {
      nixos-wsl = nixpkgs-stable.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit (profiles.nixos-wsl) username;
          inherit nixpkgsConfig;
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
          inherit nixpkgsConfig;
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
      in {
        inherit (pkgs) czg;
      }
    );

    formatter = forAllSystems mkFormatter;

    checks = forAllSystems (system: let
      pkgs = mkPkgs {inherit system;};
    in
      {
        fmt = pkgs.runCommand "fmt-check" {nativeBuildInputs = [pkgs.alejandra];} ''
          alejandra --check ${./.} && touch $out
        '';
      }
      // lib.optionalAttrs (system == "x86_64-linux") {
        niri = pkgs.runCommand "niri-validate" {nativeBuildInputs = [pkgs.niri];} ''
          niri validate -c ${./niri/config.kdl} && touch $out
        '';
        home-ubuntu = self.homeConfigurations.ubuntu.activationPackage;
        home-nixos-wsl = self.homeConfigurations.nixos-wsl.activationPackage;
        home-lifebook = self.homeConfigurations.naotaro-lifebook-nix.activationPackage;
      }
      // lib.optionalAttrs (system == "aarch64-darwin") {
        darwin-main = self.darwinConfigurations.kobayashinaotaro.system;
        darwin-lab = self.darwinConfigurations.naotaro-lab-macmini.system;
      });
  };
}
