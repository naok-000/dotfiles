{...}: {
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      # Flexoki has no delta theme: highlighting in the terminal's own colours,
      # as bat does (./bat.nix), over delta's own light diff colours.
      light = true;
      syntax-theme = "ansi";
      true-color = "always";
      line-numbers = "true";
    };
  };
}
