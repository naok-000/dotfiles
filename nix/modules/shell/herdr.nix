{...}: {
  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;

      # Same key, for the same reason, as the tmux prefix in ./tmux.nix.
      keys.prefix = "ctrl+t";

      # herdr has no Flexoki; this one takes the terminal's colours.
      theme.name = "terminal";
    };
  };
}
