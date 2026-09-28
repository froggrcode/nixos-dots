# Official prebuilt Catppuccin GTK release — fetched as the ready-made zip
# rather than built from source by nixpkgs. This matters specifically
# because nixpkgs' own `catppuccin-gtk` build is missing real xfwm4
# border/title-bar assets (a known upstream packaging gap — the xfwm4
# assets need Inkscape to render, and prebuilt distributions often skip
# that step, see https://github.com/catppuccin/gtk/issues/77). The
# official GitHub *release* zip already has everything pre-rendered,
# GTK3 + GTK4 + xfwm4 included, so fetching it directly sidesteps the
# problem entirely.
{ lib, stdenvNoCC, fetchzip }:

stdenvNoCC.mkDerivation {
  pname = "catppuccin-gtk-mocha-blue";
  version = "1.0.3";

  src = fetchzip {
    url = "https://github.com/catppuccin/gtk/releases/download/v1.0.3/catppuccin-mocha-blue-standard+default.zip";
    stripRoot = false; # this release zip is a flat file list, not one wrapping folder
    # PLACEHOLDER — this build WILL fail the first time with a hash
    # mismatch error that prints the real hash. Copy that hash back in
    # here and rebuild. Standard workflow for pinning a fetchzip source.
    hash = "sha256-AtYLGiez+Hm36KO788aS6FwSOzOkvuNKflDepACsL+o=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/themes
    # The release zip contains three variants side by side
    # (base / hdpi / xhdpi) — use the base one directly as the theme root
    # so GTK finds index.theme where it expects it.
    cp -r "catppuccin-mocha-blue-standard+default" "$out/share/themes/Catppuccin-Mocha-Blue-Standard"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Official Catppuccin GTK theme (Mocha/Blue), prebuilt release with real xfwm4 assets";
    homepage = "https://github.com/catppuccin/gtk";
    license = licenses.mit;
    platforms = platforms.linux;
  };
}
