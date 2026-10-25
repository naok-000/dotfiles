# Run by hand; no shell starts it. Colours are ANSI names, so they follow
# whatever palette the terminal has.
{...}: {
  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        type = "small";
        padding = {
          top = 1;
          right = 3;
        };
      };
      display = {
        separator = "";
        key.width = 11;
        color.keys = "blue";
      };
      modules =
        ["title" "separator"]
        ++ map (type: {
          inherit type;
          key = type;
        }) ["os" "host" "kernel" "uptime" "packages" "shell" "wm" "terminal" "cpu" "memory" "disk" "battery"]
        ++ [
          "break"
          {
            type = "colors";
            symbol = "circle";
          }
        ];
    };
  };
}
