#!/usr/bin/env bash
# Abre en KLayout la vista 3D del GDS final.
# Uso: scripts/ver3d.sh [carpeta_del_run] [zscale]
#   sin argumentos usa el último run de runs/ y escala vertical 1 (real).
#   ZONA="x1 y1 x2 y2" (µm) muestra solo esa ventana del layout.
set -euo pipefail
cd "$(dirname "$0")/.."
RUN="${1:-}"; RUN="${RUN:-$(ls -d runs/RUN_* | sort | tail -1)}"
export GDS="$(realpath "$RUN/final/gds/contador.gds")"
export LYP="$(ls ~/.ciel/ciel/sky130/versions/*/sky130A/libs.tech/klayout/tech/sky130A.lyp | head -1)"
export MAGIC_TECH="${LYP%/klayout/tech/*}/magic/sky130A.tech"
export ZSCALE="${2:-1}"
SCRIPT="$(realpath scripts/abrir_3d.rb)"
echo "GDS: $GDS"
# KLayout del sistema, no el de Nix: el de Nix no encuentra los drivers OpenGL
# fuera de NixOS y se cierra al abrir la vista 3D.
KLAYOUT_DIR="${KLAYOUT_DIR:-$HOME/klayout/bin-release}"
export LD_LIBRARY_PATH="$KLAYOUT_DIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$KLAYOUT_DIR/klayout" -e -rm "$SCRIPT"
