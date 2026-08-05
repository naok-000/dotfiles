# Every overlay applied to the nixpkgs instance used by Home Manager and
# nix-darwin. Returns the overlay list itself so flake.nix only has to import it.
{
  lib,
  neovim-nightly-overlay,
  llm-agents,
  markdown-formatter-ja,
  orgo,
  nightlyEditors,
}:
# Neovim HEAD is rebuilt against our own nixpkgs, so it is a full local build on
# every input bump and occasionally fails outright. Profiles that want it ask
# through features.nightlyEditors; everyone else gets the nixpkgs release
# straight from the binary cache.
lib.optional nightlyEditors neovim-nightly-overlay.overlays.default
++ [
  # Keep Cocoa Emacs on Darwin, but do not pull in GNU Mailutils solely for
  # movemail. Mailutils 3.21 currently fails to link on aarch64-darwin, and
  # this configuration has no Rmail workflow that uses it.
  (_: prev:
    lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
      emacs = prev.emacs.override {
        withMailutils = false;
      };
    })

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
]
