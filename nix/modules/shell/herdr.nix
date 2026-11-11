{...}: {
  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;

      # Same key, for the same reason, as the tmux prefix in ./tmux.nix.
      keys.prefix = "ctrl+t";

      theme.name = "rose-pine-dawn";
    };
  };
}
