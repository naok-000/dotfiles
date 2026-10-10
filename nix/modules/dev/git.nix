{config, ...}: let
  # The public half, at a path fixed across profiles (README.md, "SSH keys"):
  # ssh-keygen loads the private key beside it with no agent running, whereas
  # the `key::<literal>` form from git-config(1) needs one.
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
        # Read from nix/modules/shell/zsh.nix rather than written out:
        # core.editor outranks $EDITOR, so a literal here would silently keep
        # git on a different editor from every other CLI tool.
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
