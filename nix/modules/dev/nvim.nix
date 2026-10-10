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
  programs.neovim = {
    enable = true;
    # defaultEditor would define home.sessionVariables.EDITOR, which
    # nix/modules/shell/zsh.nix owns; two disagreeing definitions are a build
    # error.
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

  # Keeps copilot-language-server's token-encryption key out of the macOS
  # keychain, where every nvim launch popped a password prompt: the keychain
  # ACL trusts a client by code signature, and nixpkgs' ad-hoc signed node has
  # only a cdhash, which changes on every nodejs bump and undoes "Always
  # Allow". The variable is the server's internal.auth.tokenEncryption
  # setting.
  #
  # Trade-off: the OAuth token is stored unencrypted, which it effectively was
  # already: ~/.config/github-copilot/apps.json holds ghu_ tokens in plaintext.
  home.sessionVariables.GITHUB_COPILOT_AUTH_TOKEN_ENCRYPTION = "false";

  xdg.configFile."nvim".source = dotfilesRoot + /nvim;
  home.file.".local/share/nvim/nix-treesitter".source = tsBundle;
}
