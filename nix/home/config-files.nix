{
  config,
  pkgs,
  lib,
  dotfilesRoot,
  dotfilesMutableRoot,
  ...
}: {
  xdg.configFile =
    {
      "awsume/config.yaml".source = dotfilesRoot + /awsume/config.yaml;
      "gh/config.yml".source = dotfilesRoot + /gh/config.yml;
      "ghostty/config".source = dotfilesRoot + /ghostty/config;
      "git/ignore".source = dotfilesRoot + /git/ignore;
      "wezterm/config".source = dotfilesRoot + /wezterm/config;
      "wezterm/wezterm.lua".source = dotfilesRoot + /wezterm/wezterm.lua;
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      "karabiner".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesMutableRoot}/karabiner";
    };

  home.file = {
    ".npmrc".source = dotfilesRoot + /npm/npmrc;
  };

  home.activation.dockerConfig =
    lib.hm.dag.entryAfter [
      "writeBoundary"
    ] (lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      dockerConfigDir="${config.home.homeDirectory}/.docker"
      dockerConfigFile="$dockerConfigDir/config.json"

      if [[ -n "''${DRY_RUN:-}" ]]; then
        echo "Would initialize $dockerConfigFile"
      else
        mkdir -p "$dockerConfigDir"

        if [[ ! -e "$dockerConfigFile" ]]; then
          printf '%s\n' '{"credsStore":"osxkeychain"}' > "$dockerConfigFile"
        fi
      fi
    '');
}
