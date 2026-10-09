#!/bin/sh
# One-time setup: clone the suckless sources INTO the flake repo.
# Run from anywhere:  sh ~/dots/nixos/setup-suckless.sh
set -e
cd ~/dots/nixos
mkdir -p suckless ~/dots/config/dwm

for p in dwm st dmenu slstatus; do
  [ -d "suckless/$p" ] || git clone "https://git.suckless.org/$p" "suckless/$p"
  rm -rf "suckless/$p/.git"                 # nested .git would hide the files from the flake
  cp -n "suckless/$p/config.def.h" "suckless/$p/config.h"   # the file you actually edit
done

chmod +x ~/dots/config/dwm/autostart.sh 2>/dev/null || true
git add suckless modules        # flakes ignore untracked files!
echo "Done. Now: sudo nixos-rebuild switch --flake ~/dots/nixos#VDNHk"
