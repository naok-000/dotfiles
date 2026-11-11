{
  lib,
  stdenvNoCC,
  fetchzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "meroit";
  version = "2.0.2";

  src = fetchzip {
    url = "https://github.com/omonomo/Meroit/releases/download/v${finalAttrs.version}/Meroit_v${finalAttrs.version}.zip";
    stripRoot = false;
    hash = "sha256-yunoFwiIgsuDTweutguKNGINVFqNjnqKv5AZ9uT3ZEo=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm444 -t "$out/share/fonts/truetype" HB/*.ttf TM/*.ttf
    runHook postInstall
  '';

  meta = with lib; {
    # HB for Emacs, which draws East Asian ambiguous-width characters wide in
    # a Japanese language environment; TM for terminals, which count them
    # one cell, as TM draws them, Nerd Font icons and arrows included.
    description = "Meroit HB and TM: the plain variant and the terminal variant";
    homepage = "https://omonomo.github.io/Meroit/";
    license = licenses.ofl;
    platforms = platforms.all;
  };
})
