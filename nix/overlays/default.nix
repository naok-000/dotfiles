{
  lib,
  neovim-nightly-overlay,
  llm-agents,
  orgo,
  nightlyEditors,
}:
# Opt-in: Neovim HEAD is rebuilt against our own nixpkgs, a full local build on
# every input bump that occasionally fails outright.
lib.optional nightlyEditors neovim-nightly-overlay.overlays.default
++ [
  (final: _: {
    llm-agents = llm-agents.packages.${final.stdenv.hostPlatform.system} or {};
    orgo = orgo.packages.${final.stdenv.hostPlatform.system}.default;
  })

  (final: _: {
    czg = final.callPackage ../pkgs/czg.nix {};
  })
]
