{ lib, stdenv, fetchFromGitHub }:

# Not in nixpkgs; the Arch box ran it from the AUR. GNOME Shell integration
# for plank — this is what turns plank into the main dock on bob.
stdenv.mkDerivation {
  pname = "gnome-shell-extension-dash-to-plank";
  version = "20-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "hardpixel";
    repo = "dash-to-plank";
    rev = "13f607d87f418b955ff22a47da2199f64d1e24c5";
    hash = "sha256-wJT+lI7Wo9gMmDkiD6cXhlt55UsoRhZGF4nA5bm0sFY=";
  };

  # Upstream metadata stops at GNOME 49, but it runs fine on 50 (that is what
  # the Arch box did, GNOME Shell 50.3).
  postPatch = ''
    substituteInPlace "dash-to-plank@hardpixel.eu/metadata.json" \
      --replace-fail '"49"' '"49", "50"'
  '';

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/gnome-shell/extensions
    cp -r "dash-to-plank@hardpixel.eu" $out/share/gnome-shell/extensions/
    runHook postInstall
  '';

  passthru.extensionUuid = "dash-to-plank@hardpixel.eu";

  meta = with lib; {
    description = "GNOME Shell integration for Plank";
    homepage = "https://github.com/hardpixel/dash-to-plank";
    license = licenses.gpl3Plus;
    platforms = platforms.linux;
  };
}
