# modules/dwm.nix
#
# dwm + the rest of the suckless stack (st, dmenu, slstatus), built from the
# source trees in ./suckless (see the tonybtw "suckless on NixOS" tutorial).
#
# HOW IT WORKS
#   Each program is the stock nixpkgs package with `src` swapped for our own
#   git-tracked source tree. nixpkgs still supplies the build inputs and
#   install steps, we only supply the code (config.h, patches, ...).
#   To change anything: edit suckless/<prog>/config.h, then rebuild.
#
# IMPORTANT
#   * The source trees MUST live inside the flake repo (~/dots/nixos/suckless)
#     and be `git add`-ed: flakes only see tracked files, and a pure flake
#     cannot reach ~/dots/config (it is outside the repo).
#   * Delete the .git folder inside each clone before `git add`, otherwise git
#     records it as an embedded repo and the files never reach the flake.
#   * Do NOT also put dwm/st/dmenu in environment.systemPackages or
#     home.packages: the stock build would shadow ours.
{
  config,
  lib,
  pkgs,
  ...
}: let
  dwm = pkgs.dwm.overrideAttrs (old: {
    src = ../suckless/dwm;
    buildInputs = (old.buildInputs or []) ++ [(pkgs.libxcursor or pkgs.xorg.libXcursor)];
  });
  st = pkgs.st.overrideAttrs {src = ../suckless/st;};
  dmenu = pkgs.dmenu.overrideAttrs {src = ../suckless/dmenu;};
  slstatus = pkgs.slstatus.overrideAttrs {src = ../suckless/slstatus;};

  # Session launcher. The stock services.xserver.windowManager.dwm module only
  # runs `dwm &` with no autostart hook, so we start dwm through this small
  # wrapper instead: it runs ~/.config/dwm/autostart.sh in the background
  # (editable WITHOUT a rebuild, symlinked from ~/dots/config/dwm) and then
  # hands the session over to dwm.
  dwmStart = pkgs.writeShellScript "dwm-start" ''
    if [ -x "$HOME/.config/dwm/autostart.sh" ]; then
      "$HOME/.config/dwm/autostart.sh" &
    fi
    export XCURSOR_THEME=Bibata-Modern-Ice
    export XCURSOR_SIZE=16
    exec dwm
  '';

  # Login-manager (Ly) entry for the wrapper above. providedSessions tells
  # NixOS which session names this package contributes.
  dwmSession =
    pkgs.runCommand "dwm-session"
    {passthru.providedSessions = ["dwm"];}
    ''
      mkdir -p $out/share/xsessions
      cat > $out/share/xsessions/dwm.desktop <<EOF
      [Desktop Entry]
      Name=dwm
      Comment=dwm with ~/.config/dwm/autostart.sh
      Exec=${dwmStart}
      Type=Application
      EOF
    '';
in {
  services.displayManager.sessionPackages = [dwmSession];

  environment.systemPackages = [
    dwm # on PATH too: `pkill dwm` / quick checks
    st # tiny terminal (kitty stays installed for bookokrat's images)
    dmenu # launcher
    slstatus # status bar text, started from autostart.sh
  ];
}
