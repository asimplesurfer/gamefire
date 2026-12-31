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
node "$raiz/tools/godot/parche-web.mjs" "$raiz/docs/jugar"
ls -la "$raiz/docs/jugar"
# GitHub no recibe archivos de más de 100 MB: mejor enterarse ahora que al subir.
if [ "$(stat -c %s "$raiz/docs/jugar/index.pck" 2>/dev/null || stat -f %z "$raiz/docs/jugar/index.pck")" -gt 95000000 ]; then
  echo "docs/jugar/index.pck pesa más de 95 MB: mirar qué creció en godot/art" >&2
  exit 1
fi
