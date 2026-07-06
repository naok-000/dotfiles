{
  config,
  pkgs,
  dotfilesMutableRoot,
  ...
}: {
  home.file = {
    ".emacs.d".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/emacs";
  };

  home.packages = [
    pkgs.emacs
  ];

  # Path contract: consumed by emacs/lisp/my-dev.el via treesit-extra-load-path.
  xdg.dataFile."emacs/tree-sitter".source = "${pkgs.emacsPackages.treesit-grammars.with-grammars (grammars:
    with grammars; [
      tree-sitter-python
      tree-sitter-c
      tree-sitter-cpp
      tree-sitter-bash
      tree-sitter-json
      tree-sitter-toml
      tree-sitter-rust
      tree-sitter-go
      tree-sitter-gomod
      tree-sitter-lua
      tree-sitter-yaml
      tree-sitter-dockerfile
      tree-sitter-nix
    ])}/lib";
}
