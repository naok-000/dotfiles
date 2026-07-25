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
        editor = "nvim";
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
