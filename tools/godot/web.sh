#!/usr/bin/env bash
# Exporta el proyecto de Godot para navegador en docs/jugar/, que es lo que publica GitHub Pages.
#
#   tools/godot/web.sh [ejecutable de Godot]
#
# Hace falta el mismo Godot con el que se trabaja y sus plantillas de exportación Web
# instaladas (en el editor: Editor → Administrar plantillas de exportación).
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"
godot="${1:-${GODOT:-godot}}"
mkdir -p "$raiz/docs/jugar"
"$godot" --headless --path "$raiz/godot" --import
"$godot" --headless --path "$raiz/godot" --export-release "Web" "$raiz/docs/jugar/index.html"
ls -la "$raiz/docs/jugar"
