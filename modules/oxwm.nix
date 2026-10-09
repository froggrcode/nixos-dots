# modules/oxwm.nix
#
# OXWM (TonyBtw's Zig tiling WM), kept as the FALLBACK session next to dwm.
# Its config lives in ~/.config/oxwm (symlinked from ~/dots/config/oxwm via
# the `configs` map in home.nix). Pick it in Ly when dwm misbehaves.
#
# To drop it later: remove the import in configuration.nix.
{ ... }:

{
  services.xserver.windowManager.oxwm.enable = true;
}
