"""Recorta un retrato de origami de su hoja y lo deja listo para el juego.

Las láminas de personaje (assets/<nombre>-origami.webp) traen el busto grande a la
izquierda y la miniatura a la derecha, sobre papel crema. De acá sale el busto solo, con
el fondo transparente:

  godot/art/retratos/<nombre>.webp     para la ficha y los diálogos en Godot
  src/art/retratos/<nombre>.js         el mismo, más chico, para la versión web

    python3 tools/arte/retrato.py lena [ancho_del_busto] [cara]

El ancho es hasta qué columna de la lámina llega el busto (por defecto 885). La cara es
el recuadro que usa la web, donde el retrato va en un cuadradito: x,y,lado, con x y lado
en fracciones del ancho del busto e y en fracción de su alto (por defecto 0.22,0.09,0.74).
"""
import base64
import io
import os
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageFilter

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
TOLERANCIA = 26        # cuánto se puede apartar del crema del fondo un píxel de fondo
HUECO = 1000           # un claro encerrado entre mechones, de este tamaño para arriba, también es fondo


def inundar(ok, semillas):
    """Píxeles de ok alcanzables desde las semillas, de a un vecino."""
    alto, ancho = ok.shape
    visto = np.zeros(ok.shape, bool)
    cola = deque()
    for y, x in semillas:
        if ok[y, x] and not visto[y, x]:
            visto[y, x] = True
            cola.append((y, x))
    while cola:
        y, x = cola.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            yy, xx = y + dy, x + dx
            if 0 <= yy < alto and 0 <= xx < ancho and ok[yy, xx] and not visto[yy, xx]:
                visto[yy, xx] = True
                cola.append((yy, xx))
    return visto


def recortar(nombre, hasta=885):
    lamina = Image.open(os.path.join(RAIZ, 'assets', nombre + '-origami.webp')).convert('RGB')
    lamina = lamina.crop((0, 0, hasta, lamina.height))
    px = np.asarray(lamina).astype(np.int32)
    alto, ancho, _ = px.shape
    # el crema del papel: el color que más se repite en el marco de la lámina (la figura
    # puede llegar hasta algún borde, así que no alcanza con promediar las orillas)
    marco = np.concatenate([px[:6].reshape(-1, 3), px[-6:].reshape(-1, 3), px[:, :6].reshape(-1, 3), px[:, -6:].reshape(-1, 3)])
    cubos = (marco // 24) @ np.array([10000, 100, 1])
    valores, cuantos = np.unique(cubos, return_counts=True)
    crema = np.median(marco[cubos == valores[cuantos.argmax()]], axis=0)
    lejos = np.abs(px - crema).sum(axis=2)

    # el fondo: lo que se alcanza desde el borde sin cruzar la figura
    borde = [(y, x) for x in range(ancho) for y in (0, alto - 1)] + [(y, x) for y in range(alto) for x in (0, ancho - 1)]
    fondo = inundar(lejos <= TOLERANCIA, borde)
    # y los claros encerrados entre los mechones
    resto = (lejos <= 20) & ~fondo
    for y, x in zip(*np.nonzero(resto)):
        if not resto[y, x]:
            continue
        isla = inundar(resto, [(y, x)])
        resto &= ~isla
        if isla.sum() >= HUECO:
            fondo |= isla

    # un píxel menos de figura y el borde suavizado, para que no quede un filo crema
    figura = Image.fromarray((~fondo * 255).astype(np.uint8))
    figura = figura.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    busto = lamina.convert('RGBA')
    busto.putalpha(figura)
    return busto.crop(busto.getbbox())


def main():
    nombre = sys.argv[1] if len(sys.argv) > 1 else 'lena'
    busto = recortar(nombre, int(sys.argv[2]) if len(sys.argv) > 2 else 885)
    cx, cy, cl = [float(v) for v in (sys.argv[3] if len(sys.argv) > 3 else '0.22,0.09,0.74').split(',')]

    godot = os.path.join(RAIZ, 'godot', 'art', 'retratos')
    os.makedirs(godot, exist_ok=True)
    grande = busto.resize((round(busto.width * 1024 / busto.height), 1024), Image.LANCZOS)
    grande.save(os.path.join(godot, nombre + '.webp'), quality=92, method=6)

    web = os.path.join(RAIZ, 'src', 'art', 'retratos')
    os.makedirs(web, exist_ok=True)
    chico = busto.resize((round(busto.width * 520 / busto.height), 520), Image.LANCZOS)
    datos = io.BytesIO()
    chico.save(datos, 'WEBP', quality=86, method=6)
    with open(os.path.join(web, nombre + '.js'), 'w') as f:
        f.write('// Retrato de origami de %s. Lo genera tools/arte/retrato.py; no editar a mano.\n' % nombre.capitalize())
        f.write('export const ancho = %d, alto = %d;\n' % chico.size)
        f.write('export const cara = [%d, %d, %d];     // x, y, lado: el cuadrado de la cara\n' % (round(cx * chico.width), round(cy * chico.height), round(cl * chico.width)))
        f.write("export const retrato = 'data:image/webp;base64,%s';\n" % base64.b64encode(datos.getvalue()).decode())
    print(nombre, busto.size, '->', grande.size, 'y', chico.size, len(datos.getvalue()) // 1024, 'KB')


if __name__ == '__main__':
    main()
