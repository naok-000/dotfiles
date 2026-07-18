{
  pkgs,
  lib,
  ...
}: let
  gdk = pkgs.google-cloud-sdk.withExtraComponents (
    with pkgs.google-cloud-sdk.components; [
      gke-gcloud-auth-plugin
    ]
  );

  nixPackages = with pkgs; [
    alejandra
  ];

  shellPackages = with pkgs; [
    bottom
    coreutils
    eza
    fastfetch
    fd
    fzf
    htop
    mtr
    ripgrep
    tldr
    trash-cli
    tree
    wget
  ];

  gitPackages = with pkgs; [
    czg
    gh
    ghq
    git
    pre-commit
  ];

  buildPackages = with pkgs; [
    buf
    ccache
    cmake
    gperf
    libtool
    ninja
    pkg-config
    tree-sitter
  ];

  languagePackages = with pkgs; [
    cargo
    deno
    golangci-lint
    lua
    luarocks
    markdownlint-cli2
    nodejs
    textlint
    python3
    python314Packages.pylatexenc
    rustc
    uv
  ];

  languageToolPackages = with pkgs; [
    lua-language-server
    markdown-formatter-ja
    nil
    prettier
    prettierd
    pyright
    ruff
    rust-analyzer
    stylua
    taplo
    texlab
    vscode-langservers-extracted
  ];

  latexPackages = with pkgs; [
    inkscape
    texliveFull
  ];

  cloudPackages = with pkgs; [
    docker
    docker-compose
    gdk
    qemu
  ];

  embeddedPackages = with pkgs; [
    minicom
    openocd
  ];

  appPackages = with pkgs; [
    bibtex-tidy
    llm-agents.codex-acp
    hugo
    imagemagick
    llm-agents.claude-code
    llm-agents.codex
    orgo
    pandoc
    poppler-utils
    wezterm
  ];

  packages = lib.concatLists [
    nixPackages
    shellPackages
    gitPackages
    buildPackages
    languagePackages
    languageToolPackages
    latexPackages
    cloudPackages
    embeddedPackages
    appPackages
  ];

  darwinOnlyPackages = with pkgs; [
    aerospace
    colima
    docker-credential-helpers
    macskk
  ];

  linuxOnlyPackages = with pkgs; [
    mo
  ];
in {
  home.packages =
    packages
    ++ lib.optionals pkgs.stdenv.isDarwin darwinOnlyPackages
    ++ lib.optionals pkgs.stdenv.isLinux linuxOnlyPackages;
}
