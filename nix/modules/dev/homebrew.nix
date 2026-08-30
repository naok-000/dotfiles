{...}: {
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "none";
    };
    taps = [];
    brews = [];
    casks = [
      "azookey"
      "xquartz"
    ];
  };
}
