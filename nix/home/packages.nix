{
  pkgs,
  lib,
  features,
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
    go
    golangci-lint
    lua
    markdownlint-cli2
    nodejs
    textlint
    python3
    python314Packages.pylatexenc
    rustc
    uv
  ];

  languageToolPackages = with pkgs; [
    # Pinned here so copilot.vim stops resolving the server through `npx` on
    # every startup, which hit the npm registry each time. Wired up in
    # nvim/lua/plugins/copilot.lua; unfree, so also listed in flake.nix.
    copilot-language-server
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

  appPackages = with pkgs; [
    hugo
    imagemagick
    orgo
    pandoc
    poppler-utils
  ];

  llmAgentPackages = with pkgs; [
    llm-agents.claude-code
    llm-agents.codex
    llm-agents.codex-acp
  ];

  latexPackages = with pkgs; [
    bibtex-tidy
    inkscape
    texliveFull
  ];

  cloudPackages = with pkgs; [
    gdk
  ];

  containerPackages = with pkgs; [
    docker
    docker-compose
  ];

  virtualizationPackages = with pkgs; [
    qemu
  ];

  guiPackages = with pkgs; [
  ];

  embeddedPackages = with pkgs; [
    minicom
    openocd
  ];

  commonPackages = lib.concatLists [
    nixPackages
    shellPackages
    gitPackages
    buildPackages
    languagePackages
    languageToolPackages
    appPackages
  ];

  darwinOnlyPackages = with pkgs; [
    colima
    docker-credential-helpers
    macskk
  ];

  linuxOnlyPackages = with pkgs; [
    gcc
    mo
  ];
in {
  home.packages =
    commonPackages
    ++ lib.optionals features.llmAgents llmAgentPackages
    ++ lib.optionals features.latex latexPackages
    ++ lib.optionals features.gui guiPackages
    ++ lib.optionals features.cloud cloudPackages
    ++ lib.optionals features.containers containerPackages
    ++ lib.optionals features.virtualization virtualizationPackages
    ++ lib.optionals features.embedded embeddedPackages
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin darwinOnlyPackages
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux linuxOnlyPackages;
}
