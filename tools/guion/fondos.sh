#!/usr/bin/env bash
# Saca los fondos del simulador de diálogos (docs/guion/fondos/) del juego de verdad y los achica.
# Hay que correrlo si cambia cómo se ve una sala. Los capítulos van de a tres a la vez.
#   bash tools/guion/fondos.sh <ruta al binario de Godot> [capítulos, por ejemplo "1 2 9"]
set -euo pipefail
godot=$(realpath "${1:?falta la ruta al binario de Godot}")
caps=${2:-"1 2 3 4 5 6 7 8 9"}
raiz=$(cd "$(dirname "$0")/../.." && pwd)
fotos=$(mktemp -d)
trap 'rm -rf "$fotos"' EXIT
cd "$raiz/godot"
sacar() {
	XDG_DATA_HOME="$fotos/datos$1" timeout 300 xvfb-run -a -s "-screen 0 1700x1000x24" "$godot" --path . --rendering-driver opengl3 \
		--resolution 1600x900 --fixed-fps 60 --script "$raiz/tools/guion/fondos.gd" -- "$fotos" "$1" > "$fotos/$1.txt" 2>&1 || { tail -n 5 "$fotos/$1.txt"; exit 1; }
}
export -f sacar; export fotos godot raiz
printf '%s\n' $caps | xargs -P 3 -I{} bash -c 'sacar {}'
python3 "$raiz/tools/guion/fondos.py" "$fotos"
