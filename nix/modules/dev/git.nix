{
  config,
  githubSigningKey,
  lib,
  ...
}: let
  useAgentSigningKey = githubSigningKey == null;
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
      gpg =
        {
          format = "ssh";
        }
        // lib.optionalAttrs useAgentSigningKey {
          ssh.defaultKeyCommand = "ssh-add -L";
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
    signing =
      {
        signByDefault = true;
      }
      // lib.optionalAttrs (!useAgentSigningKey) {
        key = githubSigningKey;
      };
  };
}
