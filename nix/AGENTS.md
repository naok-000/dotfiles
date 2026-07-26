# AGENTS.md

## Structured Configuration

- Represent structured configuration formats such as TOML, JSON, YAML, INI,
  and Lua tables as Nix attribute sets.
- Prefer a Home Manager program option, then `pkgs.formats.*`, instead of
  constructing the complete file with multiline strings or string
  interpolation.
- Use raw text only for inherently textual content such as scripts, or when no
  maintained structured generator is available.
