{ appimageTools, fetchurl }:

# PoE2 price-check overlay (fork of Awakened PoE Trade). Not in nixpkgs.
let
  pname = "exiled-exchange-2";
  version = "1.0.104";
  src = fetchurl {
    url = "https://github.com/Kvan7/Exiled-Exchange-2/releases/download/v${version}/Exiled-Exchange-2-${version}.AppImage";
    hash = "sha256-P6Rr0jtXna3up4A0bQtVuJwF6jMqozMjUKo0ULJ7eZY=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    desktop=$(find ${contents} -maxdepth 1 -name '*.desktop' | head -1)
    if [ -n "$desktop" ]; then
      install -Dm444 "$desktop" $out/share/applications/${pname}.desktop
      substituteInPlace $out/share/applications/${pname}.desktop \
        --replace-quiet 'Exec=AppRun --no-sandbox' 'Exec=${pname}' \
        --replace-quiet 'Exec=AppRun' 'Exec=${pname}'
    fi
    cp -r ${contents}/usr/share/icons $out/share/ 2>/dev/null || true
  '';
  meta.mainProgram = pname;
}
