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

      i-have-adhd = {
        input = "i-have-adhd";
        subdir = "skills";
      };

      agent-rules-review = {
        input = "agent-rules-review";
        subdir = "skills";
      };

      kuden = {
        input = "shokai-skills";
        subdir = "plugins/kuden/skills";
      };

      # Reading a package output at evaluation time is import-from-derivation,
      # but herdr comes from the binary cache and vendoring its SKILL.md would
      # let it drift from the installed herdr.
      herdr.path = "${config.programs.herdr.package}/share/skills/herdr";
    };

    skills = {
      enableAll = ["local" "herdr" "ponytail" "i-have-adhd" "agent-rules-review"];
      enable = [
        "gh-address-comments"
        "linear"
        "writing-for-agents"
        "writing"
        "code-comment"
        "common-rules-for-agent-instructions"
        "persistent-instructions"
        "agent-skill"
      ];
    };

    # `link`, not the default symlink-tree: that one runs rsync --delete over
    # the whole skills directory in activation, where Claude Code keeps
    # `synced/` and Codex `.system/`. `link` cannot expand the
    # $CLAUDE_CONFIG_DIR/$CODEX_HOME defaults, hence the static paths.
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
