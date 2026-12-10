{
  config,
  pkgs,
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

      # Scanning the whole directory would also catalog its `teach`, whose id
      # collides with pstack's.
      mattpocock = {
        input = "mattpocock-skills";
        subdir = "skills/productivity";
        filter.nameRegex = "writing-for-agents";
      };

      ponytail = {
        input = "ponytail";
        subdir = "skills";
      };

      i-have-adhd = {
        input = "i-have-adhd";
        subdir = "skills";
      };

      kuden = {
        input = "shokai-skills";
        subdir = "plugins/kuden/skills";
      };

      # The Claude Code port of cursor/plugins' pstack. Upstream's skills name
      # Cursor tools and leave agents to translate them at runtime.
      pstack = {
        input = "pstack";
        subdir = "plugins/pstack/skills";
      };

      # Reading a package output at evaluation time is import-from-derivation,
      # but herdr comes from the binary cache and vendoring its SKILL.md would
      # let it drift from the installed herdr. The same goes for herdr-core.
      herdr.path = "${config.programs.herdr.package}/share/skills/herdr";
      herdr-core.path = "${pkgs.llm-agents.herdr-core}/share/skills/herdr-core";
    };

    skills = {
      enableAll = ["local" "herdr" "herdr-core" "ponytail" "i-have-adhd" "mattpocock" "pstack"];
      enable = [
        "gh-address-comments"
        "linear"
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
