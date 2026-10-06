{
  lib,
  neovim-nightly-overlay,
  llm-agents,
  markdown-formatter-ja,
  orgo,
  nightlyEditors,
}:
# Neovim HEAD is rebuilt against our own nixpkgs: a full local build on every
# input bump that occasionally fails outright. Only features.nightlyEditors
# opts in; everyone else keeps the cached nixpkgs release.
lib.optional nightlyEditors neovim-nightly-overlay.overlays.default
++ [
  (final: _: {
    llm-agents = llm-agents.packages.${final.stdenv.hostPlatform.system} or {};
    orgo = orgo.packages.${final.stdenv.hostPlatform.system}.default;
  })

  (final: _: {
    czg = final.callPackage ../pkgs/czg.nix {};
    markdown-formatter-ja = final.rustPlatform.buildRustPackage {
      pname = "markdown-formatter-ja";
      version = "0.1.0";
      src = markdown-formatter-ja;
      cargoHash = "sha256-UwVk6Y/1ewdzo7ehJCKKW8sv4TX7orQdTtQCRR4EjRs=";
    };
  })
]
