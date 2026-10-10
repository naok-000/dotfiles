{
  config,
  inputs,
  ...
}: {
  imports = [inputs.agent-skills.homeManagerModules.default];

  programs.agent-skills = {
    enable = true;

    sources = {
      local.path = ../../../skills;

      openai = {
        input = "openai-skills";
        subdir = "skills/.curated";
      };

      mattpocock = {
        input = "mattpocock-skills";
        subdir = "skills/productivity";
      };

      ponytail = {
        input = "ponytail";
        subdir = "skills";
      };

      # Reading a package output at evaluation time is import-from-derivation,
      # but herdr comes from the binary cache and vendoring its SKILL.md would
      # let it drift from the installed herdr.
      herdr.path = "${config.programs.herdr.package}/share/skills/herdr";
    };

    skills = {
      enableAll = ["local" "herdr" "ponytail"];
      enable = [
        "gh-address-comments"
        "linear"
        "writing-for-agents"
      ];
    };

    # `link` hands the skill directories to home.file, so the rest of each
    # skills directory stays untouched: Claude Code keeps `synced/` and Codex
    # keeps `.system/` there. The default symlink-tree runs rsync --delete in
    # activation and needs an ownership marker in the same directory. `link`
    # cannot expand the $CLAUDE_CONFIG_DIR/$CODEX_HOME defaults, hence the
    # static paths.
    targets = {
      claude = {
        enable = true;
        structure = "link";
        dest = ".claude/skills";
      };
      codex = {
        enable = true;
        structure = "link";
        dest = ".codex/skills";
      };
    };
  };
}
