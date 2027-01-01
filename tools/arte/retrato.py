"""Recorta un retrato de origami de su hoja y lo deja listo para el juego.

Las láminas de personaje (assets/<nombre>-origami.webp) traen el busto grande a la
izquierda y la miniatura a la derecha, sobre papel crema. De acá sale el busto solo, con
el fondo transparente:

  godot/art/retratos/<nombre>.webp     para la ficha y los diálogos en Godot
  src/art/retratos/<nombre>.js         el mismo, más chico, para la versión web

    python3 tools/arte/retrato.py lena [ancho_del_busto] [cara] [tolerancia] [claros]

El ancho es hasta qué columna de la lámina llega el busto (por defecto 885). La cara es
el recuadro que usa la web, donde el retrato va en un cuadradito: x,y,lado, con x y lado
en fracciones del ancho del busto e y en fracción de su alto (por defecto 0.22,0.09,0.74).

La tolerancia es cuánto se puede apartar del crema del papel un píxel de fondo (por
defecto 26), y claros dice si los huecos crema encerrados entre mechones también son
fondo (por defecto si). A quien viste de blanco hay que bajarle la tolerancia y apagarle
los claros, o el recorte se le come el traje. Greta, cuya lámina trae solo el busto:

    python3 tools/arte/retrato.py greta 1254 0.22,0.09,0.74 6 no

Con «contorno» en lugar de los claros, el corte sale del contorno oscuro del dibujo: el fondo
llega hasta la línea, el borde queda con su transparencia y no se pierde nada del trazo. Es lo
que piden las láminas de Greta, Quiroga y Noemí, que visten de blanco:

    python3 tools/arte/retrato.py quiroga 2000 0.22,0.09,0.74 60 contorno

Una lámina que ya viene con el fondo transparente se usa tal cual, sin recortar nada (salvo
la raya que a veces trae en el borde por donde corta la figura). Otro
gesto del mismo personaje va como <nombre>-<gesto> (noemi-alegre): el juego lo pone en las
líneas que lo piden con cara: '<gesto>'.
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


def por_contorno(lamina, tolerancia):
    """El busto de un dibujo con contorno oscuro y cerrado, sobre papel claro. El fondo entra
    desde arriba y los costados hasta la línea; en el borde, cada píxel es una mezcla de papel y
    línea: cuánto tiene de línea es su opacidad, y el papel se le descuenta del color."""
    px = np.asarray(lamina).astype(float)
    alto, ancho, _ = px.shape
    crema = np.median(px[:12].reshape(-1, 3), axis=0)
    lejos = np.abs(px - crema).sum(axis=2)
    orilla = [(0, x) for x in range(ancho)] + [(y, x) for y in range(alto) for x in (0, ancho - 1)]
    fondo = inundar(lejos <= tolerancia, orilla)
    def crecer(m, veces):
        for _ in range(veces):
            m = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))) > 127
        return m
    anillo = crecer(fondo, 2) & ~fondo                         # los dos primeros píxeles del trazo
    oscuro = np.asarray(Image.fromarray(np.clip(np.where(fondo, 0, lejos) / 3, 0, 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))) * 3.0
    alfa = np.where(fondo, 0.0, 1.0)
    alfa[anillo] = np.clip(lejos[anillo] / np.maximum(oscuro[anillo], 1), 0, 1)
    # lo que quedó del papel pegado a la línea, dentro de la tolerancia
    roce = crecer(~fondo, 1) & fondo
    alfa[roce] = np.clip(lejos[roce] / 600, 0, 1)
    a = np.maximum(alfa, 0.05)[..., None]
    color = np.where((alfa < 1)[..., None], np.clip((px - (1 - a) * crema) / a, 0, 255), px)
    busto = Image.fromarray(np.dstack([color, alfa * 255]).round().astype(np.uint8), 'RGBA')
    return busto.crop(busto.getchannel('A').point(lambda v: 255 if v > 40 else 0).getbbox())


def sin_raya(busto):
    """Si la lámina corta la figura al costado y dejó ahí una raya oscura, la saca."""
    px = np.asarray(busto).astype(float)
    def raya(borde, adentro):
        hay = (px[:, borde, 3] > 200) & (px[:, adentro, 3] > 200)
        return hay.sum() > 60 and np.median(px[hay, adentro, :3].max(axis=1) - px[hay, borde, :3].max(axis=1)) > 8
    return busto.crop((2 if raya(0, 4) else 0, 0, busto.width - (2 if raya(-1, -5) else 0), busto.height))


def recortar(nombre, hasta=885, tolerancia=TOLERANCIA, claros=True):
    lamina = Image.open(os.path.join(RAIZ, 'assets', nombre + '-origami.webp'))
    if lamina.mode == 'RGBA' and lamina.getextrema()[3][0] < 8:
        # ya recortada: solo se lleva a opaco lo que es figura (suele venir en 252 o 253)
        lamina.putalpha(lamina.getchannel('A').point(lambda a: 255 if a >= 248 else a))
        return sin_raya(lamina.crop(lamina.getchannel('A').getbbox()))
    lamina = lamina.convert('RGB')
    lamina = lamina.crop((0, 0, min(hasta, lamina.width), lamina.height))
    if claros == 'contorno':
        return por_contorno(lamina, tolerancia)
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
    fondo = inundar(lejos <= tolerancia, borde)
    # y los claros encerrados entre los mechones
    resto = (lejos <= min(20, tolerancia)) & ~fondo
    if not claros:
        resto[:] = False
    for y, x in zip(*np.nonzero(resto)):
        if not resto[y, x]:
            continue
        isla = inundar(resto, [(y, x)])
        resto &= ~isla
        if isla.sum() >= HUECO:
            fondo |= isla

    if tolerancia < TOLERANCIA:
        # con la tolerancia baja queda afuera el anillo donde el crema se funde con el
        # contorno: el fondo avanza dos píxeles sobre lo que todavía es claro
        for _ in range(2):
            vecino = np.zeros_like(fondo)
            vecino[1:] |= fondo[:-1]
            vecino[:-1] |= fondo[1:]
            vecino[:, 1:] |= fondo[:, :-1]
            vecino[:, :-1] |= fondo[:, 1:]
            fondo |= vecino & (lejos <= 90)

    # un píxel menos de figura y el borde suavizado, para que no quede un filo crema
    figura = Image.fromarray((~fondo * 255).astype(np.uint8))
    figura = figura.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    busto = lamina.convert('RGBA')
    busto.putalpha(figura)
    return busto.crop(busto.getbbox())


def main():
    nombre = sys.argv[1] if len(sys.argv) > 1 else 'lena'
    busto = recortar(nombre, int(sys.argv[2]) if len(sys.argv) > 2 else 885,
                     int(sys.argv[4]) if len(sys.argv) > 4 else TOLERANCIA,
                     {'no': False, 'contorno': 'contorno'}.get(sys.argv[5] if len(sys.argv) > 5 else 'si', True))
    cx, cy, cl = [float(v) for v in (sys.argv[3] if len(sys.argv) > 3 else '0.22,0.09,0.74').split(',')]

    godot = os.path.join(RAIZ, 'godot', 'art', 'retratos')
    os.makedirs(godot, exist_ok=True)
    grande = busto.resize((round(busto.width * 1024 / busto.height), 1024), Image.LANCZOS)
    if busto.height < 900:                       # una lámina chica: al agrandarla se le devuelve el filo
        grande = grande.filter(ImageFilter.UnsharpMask(1.6, 70, 2))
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
