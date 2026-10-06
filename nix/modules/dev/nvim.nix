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

  # Keep copilot-language-server's token-encryption master key out of the macOS
  # keychain, where every nvim launch popped a password prompt.
  #
  # The keychain ACL trusts a client by code signature, which for nixpkgs'
  # ad-hoc signed node is a bare cdhash. Every nodejs bump changes the store
  # path and cdhash, so the ACL stops matching and "Always Allow" is undone.
  # pkgs.copilot-language-server does not help: it wraps the same nix node.
  #
  # The server's own switch (internal.auth.tokenEncryption, set through the
  # GITHUB_COPILOT_-prefixed screaming-snake-case env var) skips the keychain
  # entirely, so no node churn can bring the prompt back.
  #
  # Trade-off: the OAuth token is stored unencrypted, which it effectively
  # was already -- ~/.config/github-copilot/apps.json holds ghu_ tokens in
  # plaintext regardless.
  home.sessionVariables.GITHUB_COPILOT_AUTH_TOKEN_ENCRYPTION = "false";

  xdg.configFile."nvim".source = dotfilesRoot + /nvim;
  home.file.".local/share/nvim/nix-treesitter".source = tsBundle;
}
