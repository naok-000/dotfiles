# Every overlay applied to the nixpkgs instance used by Home Manager and
# nix-darwin. Returns the overlay list itself so flake.nix only has to import it.
{
  neovim-nightly-overlay,
  llm-agents,
  markdown-formatter-ja,
  orgo,
}: [
  neovim-nightly-overlay.overlays.default

  # Packages that come from other flakes.
  (final: _: {
    llm-agents = llm-agents.packages.${final.stdenv.hostPlatform.system} or {};
    orgo = orgo.packages.${final.stdenv.hostPlatform.system}.default;
  })

  # Packages built from this repository.
  (final: _: {
    czg = final.callPackage ../pkgs/czg.nix {};
    markdown-formatter-ja = final.rustPlatform.buildRustPackage {
      pname = "markdown-formatter-ja";
      version = "0.1.0";
      src = markdown-formatter-ja;
      cargoHash = "sha256-UwVk6Y/1ewdzo7ehJCKKW8sv4TX7orQdTtQCRR4EjRs=";
    };
    mo = final.callPackage ../pkgs/mo.nix {};
  })

  (_: prev:
    prev.lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
      emacs = prev.emacs.overrideAttrs (old: {
        # Emacs 30.2 detects C23 C keywords, but Darwin Objective-C sources are
        # compiled without those keywords in the local macOS toolchain.
        postPatch =
          (old.postPatch or "")
          + ''
            sed -i '/#if defined WINDOWSNT/i #include <stdalign.h>\n#include <stdbool.h>' src/conf_post.h
          '';
      });
    })
]
