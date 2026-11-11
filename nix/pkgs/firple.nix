{
  lib,
  stdenvNoCC,
  fetchzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "firple";
  version = "6.400";

  src = fetchzip {
    url = "https://github.com/negset/Firple/releases/download/${finalAttrs.version}/Firple.zip";
    stripRoot = false;
    hash = "sha256-ZQlz3vqdH2874DyaJ1mSPOSiO9oOv1TWj54fcsUXJq0=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm444 -t "$out/share/fonts/truetype" *.ttf
    runHook postInstall
  '';

  meta = with lib; {
    description = "Fira Code and IBM Plex Sans JP, merged with full-width glyphs twice the half-width ones";
    homepage = "https://github.com/negset/Firple";
    license = licenses.ofl;
    platforms = platforms.all;
  };
})
