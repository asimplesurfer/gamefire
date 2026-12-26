# Lastre (título provisional)

Juego táctico por turnos en cuadrícula, corto: 9 capítulos y 4 decisiones, en una ciudad
flotante de celdas hexagonales que suelta a sus pobres para no caer.

El **capítulo 1, La Poda,** ya se puede jugar.

## Jugar

No hay nada que instalar ni compilar. Desde la carpeta del repositorio:

```bash
python3 -m http.server 8080
```

y abrir <http://localhost:8080>. Hace falta el servidor porque el juego usa módulos de
JavaScript, que el navegador no carga desde `file://`.

Se juega con ratón o con el dedo: tocar una unidad de base azul, tocar una casilla azul y
elegir la acción. El botón **Cómo se juega** explica el resto.

## Qué hay en el repositorio

| Ruta | Qué es |
|---|---|
| `index.html`, `src/ui/` | La página y los paneles (ficha de unidad, menús, diálogos) |
| `src/core/` | Las reglas, sin nada de pantalla: movimiento, combate, turnos, IA |
| `src/data/` | Clases, armas y el capítulo 1 (mapa, unidades, diálogos) |
| `src/render/` | El dibujo: baldosas y figuras hechas por código, cámara, animaciones |
| `assets/` | El retrato y la figura de Lena |
| `tools/simulate.mjs` | Un bot que juega cientos de partidas para medir la dificultad (`npm run sim`) |
| `docs/` | Historia, los 9 capítulos y el detalle del capítulo 1 |

## Diseño

- [docs/historia.md](docs/historia.md): mundo, personajes, decisiones y los 9 capítulos.
- [docs/capitulo-1.md](docs/capitulo-1.md): el capítulo 1 en detalle, con las reglas del
  prototipo y la dificultad medida.
