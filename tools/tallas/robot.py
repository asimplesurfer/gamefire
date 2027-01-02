"""El robot que arma quien sale solo al casco («El mismo cable»), con lo que sacó del carro de la
cosecha: cuatro de sus ruedas, medio chasis con la placa de choque recortada, un faro, la batería, y
un caño de la baranda que hace de brazo para el cabrestante. Atrás, atada con correas, va la mochila de espuma
de repuesto. No fue hecho para esto, y se tiene que notar: costuras a la vista, una chapa de cada
color, los cables por afuera.

Mide lo que una pieza de la tripulación y mira hacia +z, como ellas. Medidas en décimas de casilla.

    python3 tools/tallas/robot.py --fotos <carpeta> [--borrador]
    python3 tools/tallas/robot.py                # hornea y escribe src/art/tallas/robot.js
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
from figura import Taller  # noqa: E402
from nave import L, LIMPIAS  # noqa: E402
from garganta import PINTURAS, barra, caja  # noqa: E402

TAU = math.tau

LO_SUYO = {
    'soldadura': L('#8a93a0', rugoso=0.55), 'oxido': L('#8f5a34', rugoso=0.7), 'correa': L('#4b413c', rugoso=0.65),
    'mostaza': L('#b98a2a', rugoso=0.55), 'chasis': L('#39404b', rugoso=0.55), 'trenza': L('#c98f3a', rugoso=0.5), 'iman': L('#7d8794', rugoso=0.3), 'vidrio': L('#3a4756', rugoso=0.2),
}


def rueda(t, x, z, r=1.55, ancho=1.35):
    """La del carro, con un zuncho de imán alrededor: sin peso, la goma sola no agarra."""
    s = 1 if x > 0 else -1
    with t.con(mover=(x, r, z), girar=(0, 0, 90)):
        t.torno([(0, -ancho / 2), (r * 0.7, -ancho / 2), (r * 0.92, -ancho / 2 + 0.12), (r * 0.92, ancho / 2 - 0.12), (r * 0.7, ancho / 2), (0, ancho / 2)], 16, 'goma', bisel=0.05)
        for i in range(14):
            with t.con(girar=(0, i / 14 * 360, 0)):
                t.bloque([(xx, yy, zz) for xx in (r * 0.84, r) for yy in (-ancho / 2 + 0.06, ancho / 2 - 0.06) for zz in (-0.17, 0.17)], 'goma', bisel=0.03)
        t.torno([(r * 0.86, -0.24), (r * 0.985, -0.2), (r * 0.985, 0.2), (r * 0.86, 0.24)], 16, 'iman', bisel=0.03)
        for lado in (-1, 1):
            t.torno([(0, lado * (ancho / 2 - 0.08)), (r * 0.42, lado * (ancho / 2 - 0.08)), (r * 0.36, lado * (ancho / 2 + 0.1)), (0, lado * (ancho / 2 + 0.14))], 8, 'nervio', bisel=0.04)
    caja(t, x - s * 1.5, r - 0.3, z - 0.3, x - s * 0.5, r + 0.3, z + 0.3, 'nervio', bisel=0.06)      # el eje


def curva(t, puntos, r, mat):
    for a, b in zip(puntos, puntos[1:]):
        barra(t, a, b, r, mat, n=6, bisel=0.03)


def robot(t):
    # el chasis, cortado del carro: las dos vigas y la cubierta antideslizante
    caja(t, -2.1, 1.5, -3.5, 2.1, 2.9, 3.1, 'chasis')
    caja(t, -2.75, 2.75, -3.9, 2.75, 3.35, 3.5, 'mostaza', bisel=0.1)
    caja(t, -2.45, 3.25, -3.6, 2.45, 3.5, 3.2, 'cubierta', bisel=0.06)
    for z in (-2.7, -1.5, 1.4, 2.6):
        caja(t, -2.2, 3.46, z - 0.2, 2.2, 3.57, z + 0.2, 'tira', bisel=0.02)
    for z in (-2.35, 2.35):
        for x in (-2.95, 2.95):
            rueda(t, x, z)
    # la placa de choque, recortada torcida, con dos de sus franjas
    t.bloque([(-2.9, 0.95, 3.45), (2.7, 0.95, 3.45), (-2.9, 3.0, 3.4), (2.5, 2.8, 3.4), (-2.3, 1.05, 4.15), (2.1, 1.05, 4.15), (-2.5, 2.75, 3.85), (2.1, 2.55, 3.85)], 'nervio', bisel=0.1)
    for x in (-1.35, 0.35):
        t.bloque([(x - 0.35, 1.2, 4.16), (x + 0.35, 1.2, 4.16), (x + 0.2, 2.45, 3.94), (x + 0.9, 2.45, 3.94), (x - 0.35, 1.2, 3.9), (x + 0.35, 1.2, 3.9), (x + 0.2, 2.45, 3.7), (x + 0.9, 2.45, 3.7)], 'mostaza', bisel=0.03)

    # el cuerpo: la batería del carro parada, cerrada con una chapa de cada color
    t.bloque([(sx * 1.5, y, z) for sx in (-1, 1) for y, z in ((3.4, -1.1), (3.4, 1.35), (5.75, -0.95), (5.5, 1.0))], 'chapaOsc', bisel=0.1)
    for i in range(3):                         # sus luces
        caja(t, 1.45, 3.85 + i * 0.52, -0.5, 1.6, 4.1 + i * 0.52, 0.3, 'luz' if i < 2 else 'grafito', bisel=0.03)
    for sx, mat, lado in ((-1, 'oxido', [(3.7, 1.0), (5.2, 0.88), (4.95, -0.75), (3.85, -0.6)]), (1, 'chapa', [(3.62, 1.2), (5.35, 1.02), (5.3, 0.42), (3.7, 0.5)])):
        t.bloque([(sx * x, y, z) for x in (1.44, 1.6) for y, z in lado], mat, bisel=0.03)
        for y, z in lado:                      # los remaches
            with t.con(mover=(sx * 1.6, y + (4.4 - y) * 0.16, z * 0.82), girar=(0, 0, 90)):
                t.torno([(0, -0.12), (0.12, -0.1), (0.09, 0.1), (0, 0.12)], 6, 'soldadura', bisel=0.01)
    t.bloque([(-1.2, 5.62, -0.85), (0.95, 5.66, -0.95), (-1.05, 5.52, 0.78), (1.15, 5.46, 0.9), (-1.2, 5.84, -0.8), (0.95, 5.88, -0.9), (-1.05, 5.7, 0.74), (1.15, 5.64, 0.86)], 'mostaza', bisel=0.04)
    for sx in (-1, 1):                         # el cordón de soldadura contra la cubierta
        for i in range(6):
            with t.con(mover=(sx * 1.52, 3.5, -0.95 + i * 0.4), escala=0.85 + 0.25 * (i % 2)):
                t.torno([(0, -0.14), (0.2, -0.04), (0.16, 0.12), (0, 0.16)], 6, 'soldadura', bisel=0.02)

    # el faro, corrido a un costado, en su jaula de varilla
    barra(t, (-0.45, 5.6, 0.0), (-0.5, 6.5, 0.2), 0.24, 'nervio', n=8, bisel=0.04)
    with t.con(mover=(-0.5, 6.95, 0.45), girar=(82, 6, 0)):
        t.torno([(0, -0.95), (0.55, -0.9), (0.86, -0.25), (0.95, 0.42), (0.82, 0.5), (0, 0.5)], 12, 'chasis', bisel=0.05)
        t.torno([(0.74, 0.34), (0.98, 0.34), (0.98, 0.52), (0.74, 0.52)], 12, 'nervio', bisel=0.03)
        t.torno([(0, 0.36), (0.74, 0.38), (0.6, 0.6), (0, 0.7)], 12, 'faro', bisel=0.04)
        for x in (-0.34, 0.34):
            curva(t, [(x, 0.44, -0.86), (x, 0.86, -0.6), (x, 0.94, 0.0), (x, 0.86, 0.6), (x, 0.44, 0.86)], 0.06, 'acero')
    # al lado, el tablero de mando arrancado de su lugar
    t.bloque([(0.35, 5.55, -0.5), (1.35, 5.5, -0.35), (0.3, 5.55, 0.25), (1.3, 5.5, 0.4), (0.42, 6.75, -0.5), (1.36, 6.6, -0.38), (0.38, 6.35, 0.2), (1.32, 6.2, 0.32)], 'chasis', bisel=0.07)
    t.bloque([(0.55, 6.72, -0.34), (1.18, 6.6, -0.26), (0.52, 6.46, 0.1), (1.15, 6.33, 0.18), (0.55, 6.78, -0.3), (1.18, 6.66, -0.22), (0.52, 6.52, 0.14), (1.15, 6.39, 0.22)], 'luz', bisel=0.02)

    # el cabrestante, adelante: el tambor con su cable, entre dos chapas
    for sx in (-1, 1):
        t.bloque([(sx * x, y, z) for x in (1.28, 1.5) for y, z in ((3.45, 1.5), (3.45, 3.1), (4.95, 1.75), (5.05, 2.6))], 'nervio', bisel=0.05)
    with t.con(mover=(0, 4.35, 2.2), girar=(0, 0, 90)):
        t.torno([(0, -1.26), (0.42, -1.26), (0.42, 1.26), (0, 1.26)], 10, 'acero', bisel=0.03)
        for i in range(7):
            y = -0.96 + i * 0.32
            t.torno([(0.4, y - 0.17), (0.86, y - 0.13), (0.94, y), (0.86, y + 0.13), (0.4, y + 0.17)], 14, 'trenza', bisel=0.03)
    # el brazo, un caño de la baranda doblado, con su roldana y el gancho
    brazo = [(1.95, 3.5, 1.2), (1.95, 6.3, 2.2), (1.3, 7.1, 3.5), (0.55, 7.0, 4.15)]
    curva(t, brazo, 0.27, 'baranda')
    for p in brazo[1:3]:
        with t.con(mover=p):
            t.torno([(0, -0.3), (0.3, -0.16), (0.3, 0.16), (0, 0.3)], 8, 'baranda', bisel=0.04)
    with t.con(mover=(0.35, 6.85, 4.25), girar=(0, 0, 90)):
        t.torno([(0, -0.2), (0.52, -0.2), (0.4, 0), (0.52, 0.2), (0, 0.2)], 12, 'acero', bisel=0.03)
    barra(t, (0.1, 5.15, 2.55), (0.35, 6.55, 4.6), 0.09, 'trenza')
    barra(t, (0.35, 6.75, 4.74), (0.35, 5.5, 4.74), 0.09, 'trenza')
    curva(t, [(0.35, 5.55, 4.74), (0.35, 5.1, 4.74), (0.35, 4.72, 4.95), (0.35, 4.62, 5.3), (0.35, 4.85, 5.55), (0.35, 5.15, 5.5)], 0.15, 'acero')

    # la mochila de espuma, atada atrás
    t.bloque([(sx * 1.62, y, z) for sx in (-1, 1) for y in (3.55, 7.3) for z in (-1.35, -3.3)], 'traje', bisel=0.2)
    for sx in (-0.78, 0.78):                   # los dos tubos, con su banda rosada
        with t.con(mover=(sx, 0, -3.35)):
            t.torno([(0, 3.9), (0.6, 3.95), (0.72, 4.3), (0.72, 6.9), (0.5, 7.35), (0.22, 7.45), (0.22, 7.75), (0, 7.75)], 12, 'gris', bisel=0.05)
            t.torno([(0.7, 4.75), (0.79, 4.8), (0.79, 5.75), (0.7, 5.8)], 12, 'chicle', bisel=0.03)
    for y in (4.35, 6.45):                     # las correas
        t.bloque([(sx * 1.75, yy, z) for sx in (-1, 1) for yy in (y - 0.17, y + 0.17) for z in (-0.6, -3.45)], 'correa', bisel=0.04)
        t.bloque([(sx * 1.0, yy, z) for sx in (-1, 1) for yy in (y - 0.17, y + 0.17) for z in (-3.3, -4.2)], 'correa', bisel=0.06)
    curva(t, [(-0.78, 7.7, -3.35), (-1.35, 8.05, -2.9), (-1.95, 7.5, -2.1), (-2.05, 6.0, -1.2), (-1.85, 4.9, -0.3)], 0.17, 'goma')      # la manguera, con su boquilla
    with t.con(mover=(-1.85, 4.7, -0.15), girar=(20, 0, 0)):
        t.torno([(0, -0.95), (0.16, -0.95), (0.2, -0.45), (0.34, -0.35), (0.34, 0.35), (0, 0.4)], 8, 'chicleOsc', bisel=0.03)

    # los cables, por afuera
    curva(t, [(1.35, 5.9, 0.3), (1.8, 5.7, 0.5), (1.8, 4.9, 0.8), (1.5, 4.5, 1.1)], 0.1, 'cable')
    curva(t, [(0.4, 6.5, -0.3), (0.1, 7.0, -0.5), (-0.3, 7.0, -0.3)], 0.1, 'goma')
    curva(t, [(1.4, 3.7, 1.25), (2.2, 3.85, 0.7), (2.25, 3.75, -0.9), (1.7, 4.0, -1.5)], 0.1, 'cable')
    curva(t, [(-1.3, 5.6, -0.3), (-1.55, 6.3, -0.2), (-1.2, 6.8, -0.2), (-0.7, 6.95, -0.2)], 0.09, 'cable')
    barra(t, (-1.1, 6.2, -0.6), (-1.1, 9.5, -0.9), 0.07, 'acero')      # la antena
    with t.con(mover=(-1.1, 9.55, -0.9)):
        t.torno([(0, -0.16), (0.17, 0), (0, 0.18)], 8, 'alarma', bisel=0.02)


def construir():
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **dict(PINTURAS, **LO_SUYO))))
    t.poda_exacta = True
    robot(t)
    return t


if __name__ == '__main__':
    F.principal('robot', construir, densas=('faro', 'luz'), hornear=dict(tam=512, muestras=48),
                retrato=dict(giro=-28, cabeceo=14, dist=38, centro=(0, 5.2, 0.6)), juego=dict(centro=(0, 4.6, 0), dist=50))
