{...}: {
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "none";
    };
    taps = [
      "k1LoW/tap"
    ];
    brews = [
      "k1LoW/tap/mo"
      "freerdp"
    ];
    casks = [
      "azookey"
      "jordanbaird-ice"
      "skim"
      "xquartz"
    ];
  };
}
