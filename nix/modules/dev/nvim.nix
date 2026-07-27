{
  pkgs,
  dotfilesRoot,
  dotfilesMutableRoot,
  ...
}: let
  tsSelected = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
    p.nix
    p.lua
    p.vim
    p.vimdoc
    p.query
    p.regex
    p.markdown
    p.markdown_inline
    p.json
    p.yaml
    p.toml
    p.bash
    p.gitignore
    p.dockerfile
    p.html
    p.ruby
    p.latex
    p.go
    p.rust
    p.python
    p.cpp
  ]);
  tsBundle = pkgs.symlinkJoin {
    name = "nix-treesitter-bundle";
    paths = [tsSelected] ++ tsSelected.dependencies;
  };
in {
  # package is left at the Home Manager default, pkgs.neovim-unwrapped, so the
  # nightly overlay swaps the build in without this module knowing about it.
  programs.neovim = {
    enable = true;
    # defaultEditor is off because it defines home.sessionVariables.EDITOR, and
    # nix/modules/shell/zsh.nix owns that option now that $EDITOR points at
    # emacsclient. Two definitions of the same option are a build error unless
    # they agree, which is the only reason this stayed unnoticed while both
    # said "nvim".
    defaultEditor = false;
    withRuby = true;
    withPython3 = true;
  };

  home.sessionVariables.NVIM_LAZY_LOCKFILE = "${dotfilesMutableRoot}/nvim/lazy-lock.json";
  xdg.configFile."nvim".source = dotfilesRoot + /nvim;
  home.file.".local/share/nvim/nix-treesitter".source = tsBundle;
}
