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

  # image.nvim's magick_rock processor needs the `magick` rock built against the
  # same LuaJIT that Neovim embeds. programs.neovim.extraLuaPackages cannot be
  # used: Home Manager wraps with wrapRc = false, which drops the generated
  # package.path/package.cpath snippet, so the rock never reaches Neovim. Export
  # the paths on the wrapper instead, the way nixpkgs' makeNeovimConfig does.
  nvimLua = pkgs.neovim-unwrapped.lua;
  nvimLuaEnv = nvimLua.withPackages (ps: [ps.magick]);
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
    extraWrapperArgs = [
      "--prefix"
      "LUA_PATH"
      ";"
      (nvimLua.pkgs.luaLib.genLuaPathAbsStr nvimLuaEnv)
      "--prefix"
      "LUA_CPATH"
      ";"
      (nvimLua.pkgs.luaLib.genLuaCPathAbsStr nvimLuaEnv)
    ];
  };

  home.sessionVariables.NVIM_LAZY_LOCKFILE = "${dotfilesMutableRoot}/nvim/lazy-lock.json";

  # Stop copilot-language-server from keeping its token-encryption master key
  # in the macOS keychain, which made every nvim launch pop a password prompt.
  #
  # The keychain item's ACL trusts a client by code signature, and for a nix
  # binary that means a bare cdhash: nixpkgs' node is ad-hoc signed, so it has
  # no stable designated requirement to anchor to. Every nodejs bump gives it a
  # new store path and a new cdhash, the ACL stops matching, and "Always Allow"
  # is undone -- the item here had accumulated grants for two superseded node
  # versions before this. Using pkgs.copilot-language-server does not help,
  # since that is a wrapper around the same nix node.
  #
  # The server has a first-class switch for this (internal.auth.tokenEncryption,
  # reachable as GITHUB_COPILOT_-prefixed screaming snake case), and turning it
  # off skips the keychain entirely, so no node churn can bring the prompt back.
  #
  # Trade-off: the OAuth token is then stored unencrypted. That is where it
  # effectively was already -- ~/.config/github-copilot/apps.json holds ghu_
  # tokens in plaintext regardless of this setting.
  home.sessionVariables.GITHUB_COPILOT_AUTH_TOKEN_ENCRYPTION = "false";

  xdg.configFile."nvim".source = dotfilesRoot + /nvim;
  home.file.".local/share/nvim/nix-treesitter".source = tsBundle;
}
