{
  pkgs,
  lib,
  features,
  ...
}: {
  home.packages =
    [pkgs.llm-agents.herdr-core]
    ++ lib.optional features.gui pkgs.llm-agents.herdr-app;

  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;

      # Same key, for the same reason, as the tmux prefix in ./tmux.nix.
      keys.prefix = "ctrl+t";

      # herdr has no Flexoki, and its "terminal" theme assumes a dark terminal:
      # its surfaces are ANSI 8 and its secondary text ANSI 7 and 15, which
      # light schemes put near the text and the background. Rosé Pine Dawn is
      # the built-in closest to Flexoki Light's warm paper.
      theme.name = "rose-pine-dawn";
    };
  };
}
