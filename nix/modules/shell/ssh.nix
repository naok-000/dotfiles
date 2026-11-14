{dotfilesRoot, ...}: {
  # Not programs.ssh: that owns ~/.ssh/config, which each machine writes by
  # hand.
  home.file.".ssh/dotfiles.conf".source = dotfilesRoot + /ssh/config;
}
