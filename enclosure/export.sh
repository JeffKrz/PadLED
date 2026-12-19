#!/usr/bin/env bash
# Export every printable part of the enclosure to stl/ (needs OpenSCAD).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p stl
for part in rear_left rear_right hook foot cradle; do
  echo "== $part"
  openscad -q -D "part=\"$part\"" -o "stl/$part.stl" padled_enclosure.scad &
done
wait
