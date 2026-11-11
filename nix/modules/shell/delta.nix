{...}: {
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      features = "rose-pine-dawn";
      # Highlighting in the terminal's own colours, as bat does (./bat.nix).
      syntax-theme = "ansi";
      true-color = "always";
      line-numbers = "true";
    };
  };
}
