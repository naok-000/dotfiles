{config, ...}: let
  # The *public* half, on purpose: ssh-keygen strips ".pub" and loads the
  # private key next to it, falling back to the agent only if that fails, so
  # this one string signs on every machine with or without an agent. The
  # `key::<literal>` form from git-config(1) *requires* an agent, and the
  # private key's path would differ per profile.
  #
  # The name is fixed across profiles: see README.md, "SSH keys".
  signingKey = "${config.home.homeDirectory}/.ssh/id_ed25519_sign.pub";
in {
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "naok-000";
        email = "naotaro.kobayashi.000@gmail.com";
      };
      core = {
        # Editor contract: this must track home.sessionVariables.EDITOR from
        # nix/modules/shell/zsh.nix. core.editor outranks $EDITOR, so leaving a
        # literal here would silently keep git on a different editor from every
        # other CLI tool.
        editor = config.home.sessionVariables.EDITOR;
      };
      gpg = {
        format = "ssh";
      };
      ghq = {
        root = "~/workspace/ghq";
        user = "naok-000";
      };
      url = {
        "git@github.com:" = {
          insteadOf = "https://github.com/";
        };
      };
      init = {
        defaultBranch = "main";
      };
    };
    includes = [
      {
        path = "${config.home.homeDirectory}/.gitconfig.d/modus-operandi-tinted.gitconfig";
      }
    ];
    signing = {
      signByDefault = true;
      key = signingKey;
    };
  };
}
