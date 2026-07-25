{
  description = "naok-000 Home Manager configuration";
  nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = ["niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="];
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
  };

  outputs = inputs @ {
    self,
    nix-darwin,
    nixpkgs,
    nixpkgs-stable,
    nixos-wsl,
    neovim-nightly-overlay,
    home-manager,
    llm-agents,
    markdown-formatter-ja,
    orgo,
    ...
  }: let
    darwinUsername = "kobayashinaotaro";
    linuxUsername = "naotaro-kobayashi";
    darwinProfileName = darwinUsername;
    ubuntuProfileName = "ubuntu";
    nixosWslProfileName = "nixos-wsl";
    darwinHomeDirectory = "/Users/${darwinUsername}";
    linuxHomeDirectory = "/home/${linuxUsername}";
    dotfilesRoot = ./.;
    allFeatures = {
      languages = true;
      apps = true;
      llmAgents = true;
      latex = true;
      gui = true;
      cloud = true;
      containers = true;
      virtualization = true;
      embedded = true;
    };
    # Shared by every Linux profile (Ubuntu and NixOS-WSL alike).
    linuxFeatures = {
      languages = true;
      apps = true;
      llmAgents = true;
      latex = false;
      gui = false;
      cloud = false;
      containers = false;
      virtualization = false;
      embedded = false;
    };
    overlays = [
      neovim-nightly-overlay.overlays.default
      (final: _: {
        llm-agents = llm-agents.packages.${final.stdenv.hostPlatform.system} or {};
      })
      (import ./nix/overlays/default.nix {inherit markdown-formatter-ja;})
      (final: _: {orgo = orgo.packages.${final.system}.default;})
    ];
    githubSigningKeys = {
      ${darwinProfileName} = "${darwinHomeDirectory}/.ssh/id_ed25519-github_sign";
      ${ubuntuProfileName} = "${linuxHomeDirectory}/.ssh/id_ed25519-github_sign_ubuntu";
      # NixOS-WSL forwards the Windows SSH agent, so the signing key is resolved
      # at runtime with `ssh-add -L` instead of a fixed path.
      ${nixosWslProfileName} = null;
    };

    mkDotfilesMutableRoot = homeDirectory: "${homeDirectory}/workspace/ghq/github.com/naok-000/dotfiles";

    mkPkgs = system:
      import nixpkgs {
        inherit system overlays;
      };

    mkFormatter = system: let
      pkgs = mkPkgs system;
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
      profileName,
      githubSigningKey,
      dotfilesMutableRoot,
      features,
    }: {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.backupFileExtension = "backup";
      home-manager.extraSpecialArgs = {
        inherit dotfilesRoot dotfilesMutableRoot profileName githubSigningKey features;
      };
      home-manager.users.${username} =
        {
          imports = [./nix/home/default.nix];
        }
        // (mkUserHome {
          inherit username homeDirectory;
        });
    };

    # Build a nix-darwin system with shared overlays and Home Manager integration.
    mkDarwin = {
      system,
      username,
      homeDirectory,
      profileName,
      githubSigningKey,
      dotfilesMutableRoot,
    }:
      nix-darwin.lib.darwinSystem {
        inherit system;
        modules = [
          ({pkgs, ...}: {
            users.users.${username} = {
              home = homeDirectory;
            };
            nixpkgs.overlays = overlays;
            environment.systemPackages = [
              pkgs.vim
            ];
            security.pam.services.sudo_local = {
              touchIdAuth = true;
              reattach = true;
            };
            # Disable nix-darwin's nix management; use Determinate Nix instead.
            nix.enable = false;
            system = {
              configurationRevision = self.rev or self.dirtyRev or null;
              stateVersion = 6;
              primaryUser = username;
            };
            nixpkgs.hostPlatform = system;
          })
          ./nix/modules/dev/fonts.nix
          ./nix/modules/dev/homebrew.nix
          ./nix/modules/dev/case-sensitive-src.nix
          ./nix/modules/dev/colima.nix
          ./nix/modules/dev/mlx-lm-server.nix
          home-manager.darwinModules.home-manager
          (mkHomeManagerModule {
            inherit username homeDirectory profileName githubSigningKey dotfilesMutableRoot;
            features = allFeatures;
          })
        ];
      };

    # Build a standalone Home Manager configuration for non-darwin systems.
    mkHome = {
      system,
      username,
      homeDirectory,
      profileName,
      githubSigningKey,
      dotfilesMutableRoot,
      features,
    }:
      home-manager.lib.homeManagerConfiguration {
        pkgs = mkPkgs system;
        extraSpecialArgs = {
          inherit dotfilesRoot dotfilesMutableRoot profileName githubSigningKey features;
        };
        modules = [
          ./nix/home/default.nix
          (mkUserHome {
            inherit username homeDirectory;
          })
        ];
      };
  in {
    darwinConfigurations.${darwinUsername} = mkDarwin {
      system = "aarch64-darwin";
      username = darwinUsername;
      homeDirectory = darwinHomeDirectory;
      profileName = darwinProfileName;
      githubSigningKey = githubSigningKeys.${darwinProfileName};
      dotfilesMutableRoot = mkDotfilesMutableRoot darwinHomeDirectory;
    };

    nixosConfigurations.nixos-wsl = nixpkgs-stable.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        username = linuxUsername;
      };
      modules = [
        nixos-wsl.nixosModules.default
        ./nix/nixos/wsl.nix
      ];
    };

    homeConfigurations = {
      ubuntu = mkHome {
        system = "x86_64-linux";
        username = linuxUsername;
        homeDirectory = linuxHomeDirectory;
        profileName = ubuntuProfileName;
        githubSigningKey = githubSigningKeys.${ubuntuProfileName};
        dotfilesMutableRoot = mkDotfilesMutableRoot linuxHomeDirectory;
        features = linuxFeatures;
      };

      nixos-wsl = mkHome {
        system = "x86_64-linux";
        username = linuxUsername;
        homeDirectory = linuxHomeDirectory;
        profileName = nixosWslProfileName;
        githubSigningKey = githubSigningKeys.${nixosWslProfileName};
        dotfilesMutableRoot = mkDotfilesMutableRoot linuxHomeDirectory;
        features = linuxFeatures;
      };
    };

    packages = {
      aarch64-darwin = let
        pkgs = mkPkgs "aarch64-darwin";
      in {
        inherit (pkgs) czg;
      };

      x86_64-linux = let
        pkgs = mkPkgs "x86_64-linux";
      in {
        inherit (pkgs) czg mo;
      };
    };

    formatter = {
      aarch64-darwin = mkFormatter "aarch64-darwin";
      x86_64-linux = mkFormatter "x86_64-linux";
    };
  };
}
