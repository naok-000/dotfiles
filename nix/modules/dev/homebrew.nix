{...}: {
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "uninstall";
    };
    taps = [];
    brews = [];
    casks = [
      "azookey"
      "xquartz"
    ];
  };
}
