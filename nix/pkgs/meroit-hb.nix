{
  lib,
  stdenvNoCC,
  fetchzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "meroit-hb";
  version = "2.0.2";

  src = fetchzip {
    url = "https://github.com/omonomo/Meroit/releases/download/v${finalAttrs.version}/Meroit_v${finalAttrs.version}.zip";
    stripRoot = false;
    hash = "sha256-yunoFwiIgsuDTweutguKNGINVFqNjnqKv5AZ9uT3ZEo=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm444 -t "$out/share/fonts/truetype" HB/*.ttf
    runHook postInstall
  '';

  meta = with lib; {
    description = "Meroit HB, the Meroit variant with visible spaces and glyph tweaks turned off";
    homepage = "https://omonomo.github.io/Meroit/";
    license = licenses.ofl;
    platforms = platforms.all;
  };
})
