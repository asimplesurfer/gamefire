"""Lo que hay adentro de la bóveda («Mantener encendido»): la baliza grande, los aros que giran a su
alrededor, las garras que la sostienen, la pasarela, los cajones de la colonia que nunca llevaron nada, la
mesa con el rumbo y las costillas de la nave. Y, aparte, el enjambre de lejos: las mismas piezas que
pelean, con muchas menos caras, porque ahí se ven cientos.

Las medidas van en décimas de casilla, con el piso de la pasarela en y = 0 y el fondo del pozo en
y = FONDO; miran hacia +z.

    python3 tools/tallas/boveda.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/boveda.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/boveda.py --lejos              # escribe godot/art/boveda/lejos_<bicho>.glb
    python3 tools/tallas/boveda.py --lista
"""
import json
import math
import os
import random
import struct
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
from figura import RAIZ, Taller  # noqa: E402
from nave import L, LIMPIAS  # noqa: E402
from garganta import PINTURAS as DE_PUERTA, barra, caja  # noqa: E402
from peso import PINTURAS as DE_MUEBLES  # noqa: E402

TAU = math.tau
FONDO = -14.0

PINTURAS = {
    'casco': L('#414b59', rugoso=0.5), 'cascoOsc': L('#262d38', rugoso=0.55), 'cascoClaro': L('#66727f', rugoso=0.42), 'metal': L('#a4afba', rugoso=0.3),
    'cobre': L('#b06a3c', rugoso=0.35), 'ambar': L('#ffc06a', rugoso=0.3), 'bronce': L('#b98a4a', rugoso=0.32), 'cinta': L('#1b2027', rugoso=0.5),
    'vidrioN': L('#0c1118', rugoso=0.18), 'colonia': L('#456b59', rugoso=0.55), 'coloniaOsc': L('#2b463a', rugoso=0.6), 'hueso': L('#d9dcd4', rugoso=0.5),
    'adentro': L('#15191f', rugoso=0.8), 'madera': L('#8a6a48', rugoso=0.6),
}


def polar(a, r, y=0.0):
    return (math.sin(a) * r, y, math.cos(a) * r)


def costado(t, a, perfil, ancho, mat, bisel=0.1):
    """Una pieza plana de canto, en el plano que sale del eje con ángulo a. perfil: (r adentro, r afuera,
    y) o con dos alturas (ra, ya, rb, yb), de un extremo al otro."""
    s, c = math.sin(a), math.cos(a)
    G = []
    for p in perfil:
        ra, ya, rb, yb = p if len(p) == 4 else (p[0], p[2], p[1], p[2])
        w = ancho if not callable(ancho) else ancho(len(G))
        G.append([(s * ra + c * w, ya, c * ra - s * w), (s * rb + c * w, yb, c * rb - s * w), (s * rb - c * w, yb, c * rb + s * w), (s * ra - c * w, ya, c * ra + s * w)])
    t.tramo(G, mat, bisel=bisel)


def faro(t):
    """La baliza. Ocupa tres casillas por tres y mide más que cualquier otra cosa de la nave: el pie con las
    ocho baterías, ocho costillas abiertas al medio y arriba una corona de antenas. La luz la pone el juego:
    un cilindro de radio 4.2 entre y = 10 e y = 43."""
    t.torno([(14.6, 0), (14.9, 0.4), (14.9, 1.6), (14.2, 2.3), (0, 2.3)], 16, 'cascoOsc', bisel=0.18)
    t.torno([(12.9, 2.2), (13.1, 2.5), (13.1, 4.0), (12.2, 4.8), (0, 4.8)], 16, 'casco', bisel=0.18)
    for i in range(24):                                            # los bulones
        a = (i + 0.5) / 24 * TAU
        with t.con(mover=polar(a, 13.9, 2.2)):
            t.torno([(0.42, 0), (0.42, 0.6), (0, 0.6)], 6, 'metal', bisel=0.05)
    for i in range(8):                                             # las baterías, una delante de cada costilla
        a = i / 8 * TAU
        with t.con(mover=(0, 0, 0), girar=(0, math.degrees(a), 0)):
            t.bloque([(-2.9, 4.6, 7.0), (2.9, 4.6, 7.0), (-3.5, 4.6, 11.9), (3.5, 4.6, 11.9), (-2.5, 11.2, 7.0), (2.5, 11.2, 7.0), (-3.0, 9.8, 10.9), (3.0, 9.8, 10.9)], 'cascoOsc' if i % 2 else 'casco', bisel=0.22)
            for k in range(3):
                caja(t, -2.1, 5.5 + k * 0.9, 11.5 - k * 0.19, 2.1, 5.9 + k * 0.9, 11.95 - k * 0.19, 'cinta', bisel=0.04)
            for x in (-1.5, 0, 1.5):
                caja(t, x - 0.42, 8.5, 10.9, x + 0.42, 9.2, 11.32, 'ambar', bisel=0.06)
            barra(t, (0, 10.4, 9.0), (0, 12.4, 6.9), 0.8, 'cobre', n=10, bisel=0.06)
    t.torno([(8.2, 4.7), (8.2, 9.2), (6.8, 10.6), (0, 10.6)], 16, 'cascoOsc', bisel=0.16)
    for i in range(8):                                             # las costillas
        a = (i + 0.5) / 8 * TAU
        costado(t, a, [(6.2, 9.4, 4.8), (6.0, 8.8, 10.5), (5.2, 7.2, 18.0), (5.0, 6.7, 27.0), (5.1, 7.0, 36.0), (5.6, 8.6, 43.5)], lambda k: (1.5, 1.2, 0.85, 0.75, 0.9, 1.3)[k], 'casco', bisel=0.14)
        for y, r in ((15.5, 7.75), (21.0, 7.15), (27.0, 6.85), (33.0, 7.0)):
            with t.con(mover=polar(a, r, y), girar=(0, math.degrees(a), 0)):
                caja(t, -0.42, -0.8, -0.3, 0.42, 0.8, 0.28, 'ambar', bisel=0.08)
    for y, r in ((12.8, 8.0), (24.0, 6.6), (39.0, 7.2)):           # los aros que las abrazan
        t.torno([(r - 0.7, y - 0.7), (r + 0.5, y - 0.7), (r + 0.9, y), (r + 0.5, y + 0.7), (r - 0.7, y + 0.7)], 32, 'metal', liso=True, bisel=0.08)
    t.torno([(0, 42.6), (8.6, 42.6), (9.6, 43.6), (9.6, 45.4), (7.6, 47.6), (4.4, 49.4), (0, 49.8)], 16, 'casco', bisel=0.2)
    t.torno([(9.5, 44.0), (10.3, 44.1), (10.3, 44.9), (9.5, 45.0)], 32, 'ambar', liso=True, bisel=0.05)
    for i in range(16):                                            # la corona
        a = i / 16 * TAU
        larga = i % 2 == 0
        barra(t, polar(a, 8.4, 45.6), polar(a, 15.5 if larga else 12.6, 55.0 if larga else 51.0), 0.36, 'metal', n=7, bisel=0.05)
        with t.con(mover=polar(a, 15.6 if larga else 12.7, 55.2 if larga else 51.1)):
            t.torno([(0, -0.5), (0.5, 0), (0, 0.5)], 8, 'ambar' if larga else 'cobre', bisel=0.03)
    t.torno([(2.2, 49.4), (2.2, 52.0), (1.1, 53.0), (1.1, 58.0), (0.6, 60.0), (0, 60.4)], 12, 'cascoClaro', bisel=0.1)
    for y, r in ((53.6, 3.4), (56.2, 2.5)):
        t.torno([(0, y), (r, y + 0.5), (r, y + 0.8), (0, y + 0.5)], 16, 'metal', liso=True, bisel=0.04)
    r = azar('faro')
    for i in range(11):                                            # los cables que salen del pie, por el piso
        a0 = (i + 0.5 + r.uniform(-0.2, 0.2)) / 11 * TAU
        p = [polar(a0, 12.4, 3.6), polar(a0 + 0.02, 14.9, 2.5), polar(a0 + r.uniform(-0.05, 0.05), 16.3, 0.7), polar(a0 + r.uniform(-0.09, 0.09), 19.5, 0.45)]
        for u, v in zip(p, p[1:]):
            barra(t, u, v, 0.55, 'cinta' if r.random() < 0.6 else 'cobre', n=8, bisel=0.06)


def azar(look):
    return random.Random(look + '-boveda')


def aro(t):
    """Uno de los aros que giran alrededor de la luz. El centro está en el origen."""
    R = 11.0
    t.torno([(R - 0.55, -0.7), (R + 0.55, -0.7), (R + 0.85, 0), (R + 0.55, 0.7), (R - 0.55, 0.7), (R - 0.85, 0)], 48, 'cascoClaro', liso=True, bisel=0.08, cerrado=True) if 'cerrado' in Taller.torno.__code__.co_varnames else t.torno([(R - 0.85, -0.05), (R - 0.55, -0.7), (R + 0.55, -0.7), (R + 0.85, 0), (R + 0.55, 0.7), (R - 0.55, 0.7), (R - 0.85, 0.05)], 48, 'cascoClaro', liso=True, bisel=0.06)
    for i in range(12):
        a = i / 12 * TAU
        with t.con(mover=polar(a, R, 0), girar=(0, math.degrees(a), 0)):
            if i % 3 == 0:
                caja(t, -1.5, -1.2, -1.1, 1.5, 1.2, 1.1, 'casco', bisel=0.16)
                caja(t, -0.8, -0.5, 0.95, 0.8, 0.5, 1.3, 'ambar', bisel=0.08)
                caja(t, -0.8, -0.5, -1.3, 0.8, 0.5, -0.95, 'ambar', bisel=0.08)
            else:
                caja(t, -0.35, -0.85, -0.95, 0.35, 0.85, 0.95, 'cobre', bisel=0.08)


def garra(t):
    """Una de las cuatro que la sostienen: sale del pozo, pasa por encima de la pasarela y se cierra arriba.
    El eje de la baliza está en el origen; la garra va hacia +z."""
    G = [(50.0, FONDO, 60.5, FONDO), (50.6, 4.0, 59.0, 2.0), (47.8, 18.0, 55.2, 20.5), (39.0, 30.5, 45.0, 36.0), (26.0, 38.0, 29.5, 43.6), (14.0, 40.6, 15.0, 45.0), (8.8, 40.4, 8.9, 44.4)]
    costado(t, 0, G, lambda k: (2.9, 2.4, 2.1, 1.9, 1.6, 1.4, 1.2)[k], 'casco', bisel=0.22)
    for d in (-1, 1):                                              # los nervios de los costados y los caños
        H = [(z0 + (z1 - z0) * 0.32, y0 + (y1 - y0) * 0.32, z0 + (z1 - z0) * 0.68, y0 + (y1 - y0) * 0.68) for z0, y0, z1, y1 in G[:-1]]
        with t.con(mover=(d * 1.1, 0, 0)):
            costado(t, 0, H, lambda k: (2.3, 1.8, 1.5, 1.3, 1.0, 0.8)[k], 'cascoOsc', bisel=0.1)
        p = [(d * 1.2, y1 + 0.9, z1 + 0.5) for _, _, z1, y1 in G]
        for u, v in zip(p, p[1:]):
            barra(t, u, v, 0.55, 'cobre' if d > 0 else 'cinta', n=8, bisel=0.06)
    for k, (z0, y0, z1, y1) in enumerate(G[1:-1]):                 # las abrazaderas
        m = ((z0 + z1) / 2, (y0 + y1) / 2)
        giro = math.degrees(math.atan2(y1 - y0, z1 - z0))
        w = (2.9, 2.6, 2.3, 2.0, 1.7)[k]
        l = math.hypot(z1 - z0, y1 - y0) / 2 + 0.6
        with t.con(mover=(0, m[1], m[0]), girar=(-giro, 0, 0)):
            caja(t, -w, -0.8, -l, w, 0.8, l, 'cascoClaro', bisel=0.14)
            for d in (-1, 1):
                caja(t, min(d * w, d * (w + 0.35)), -0.35, -1.1, max(d * w, d * (w + 0.35)), 0.35, 1.1, 'ambar', bisel=0.05)
    caja(t, -4.6, FONDO, 46.0, 4.6, FONDO + 2.2, 64.0, 'cascoOsc', bisel=0.3)
    caja(t, -1.5, 39.6, 7.2, 1.5, 45.0, 9.4, 'metal', bisel=0.16)


def baranda(t):
    """Un tramo del borde de la pasarela, de una casilla: la viga con sus caños, la tira de luz y la
    baranda. El piso queda hacia -z."""
    caja(t, -5, -2.6, -0.7, 5, 0.12, 0.3, 'casco', bisel=0.1)
    caja(t, -5, -0.5, 0.2, 5, -0.12, 0.42, 'ambar', bisel=0.04)
    caja(t, -5, -3.9, -1.6, 5, -2.5, 0.0, 'cascoOsc', bisel=0.1)
    for y, z, m in ((-4.5, -0.5, 'cobre'), (-4.6, -1.7, 'cinta')):
        barra(t, (-5, y, z), (5, y, z), 0.5, m, n=8, bisel=0.05)
    caja(t, -0.3, -5.3, -2.3, 0.3, -2.4, 0.2, 'cascoClaro', bisel=0.06)
    for x in (-3.4, 3.4):
        caja(t, x - 0.24, 0, -0.45, x + 0.24, 5.6, 0.03, 'cascoClaro', bisel=0.06)
        caja(t, x - 0.55, 0, -0.75, x + 0.55, 0.5, 0.3, 'cascoOsc', bisel=0.06)
    barra(t, (-5, 5.6, -0.2), (5, 5.6, -0.2), 0.36, 'metal', n=8, bisel=0.04)
    barra(t, (-5, 3.1, -0.2), (5, 3.1, -0.2), 0.2, 'casco', n=7, bisel=0.03)


def pila(t):
    """Lo que sostiene la pasarela, hasta el fondo del pozo."""
    for x in (-3.2, 3.2):
        caja(t, x - 0.8, FONDO, -0.8, x + 0.8, -2.5, 0.8, 'casco', bisel=0.14)
        caja(t, x - 1.5, FONDO, -1.5, x + 1.5, FONDO + 1.0, 1.5, 'cascoOsc', bisel=0.14)
    for a, b in ((-3.2, 3.2), (3.2, -3.2)):
        barra(t, (a, FONDO + 1.4, 0), (b, -3.2, 0), 0.4, 'cascoOsc', n=7, bisel=0.05)
    caja(t, -4.6, -3.4, -1.2, 4.6, -2.4, 1.2, 'cascoClaro', bisel=0.12)


def etiqueta(t, x, y, z, w, h):
    """El cartel blanco de los cajones, con sus renglones."""
    caja(t, x - w, y - h, z, x + w, y + h, z + 0.16, 'hueso', bisel=0.03)
    for k in range(3):
        caja(t, x - w * 0.78, y + h * (0.55 - k * 0.5), z + 0.1, x + w * (0.7 - k * 0.3), y + h * (0.72 - k * 0.5), z + 0.24, 'coloniaOsc', bisel=0.01)


def cajon_vacio(t):
    """Un cajón de la colonia, abierto: el forro, y nada. La tapa quedó corrida, apoyada en el borde."""
    for x in (-1, 1):
        caja(t, min(x * 4.0, x * 4.5), 0, -3.4, max(x * 4.0, x * 4.5), 6.4, 3.4, 'colonia', bisel=0.12)
    caja(t, -4.5, 0, -3.6, 4.5, 6.4, -3.1, 'colonia', bisel=0.1)
    caja(t, -4.5, 0, 3.0, 4.5, 3.9, 3.5, 'colonia', bisel=0.1)
    caja(t, -4.3, 0, -3.3, 4.3, 0.6, 3.3, 'adentro', bisel=0.04)
    for x in (-1, 1):
        caja(t, min(x * 3.95, x * 4.05), 0.5, -3.1, max(x * 3.95, x * 4.05), 6.0, 3.1, 'adentro', bisel=0.01)
        for z in (-3.3, 3.2):
            caja(t, x * 4.25 - 0.45, 0, z - 0.45, x * 4.25 + 0.45, 6.7 if z < 0 else 4.2, z + 0.45, 'coloniaOsc', bisel=0.08)
    caja(t, -4.0, 0.5, -3.15, 4.0, 6.0, -3.0, 'adentro', bisel=0.01)
    etiqueta(t, 0, 2.2, 3.5, 2.3, 1.0)
    with t.con(mover=(0.6, 6.55, -3.0), girar=(0, 13, 0)):
        caja(t, -4.5, 0, -3.3, 4.5, 0.55, 2.6, 'colonia', bisel=0.1)
        caja(t, -3.4, 0.5, -2.4, 3.4, 0.72, -1.8, 'coloniaOsc', bisel=0.03)


def cajon_falso(t):
    """Otro: de frente, igual a los demás. Por detrás, un panel sostenido con dos listones."""
    caja(t, -4.5, 0, 2.4, 4.5, 8.4, 3.0, 'colonia', bisel=0.1)
    for x in (-4.1, 4.1):
        caja(t, x - 0.45, 0, 2.2, x + 0.45, 8.6, 3.25, 'coloniaOsc', bisel=0.08)
    for y in (0.5, 7.9):
        caja(t, -4.5, y - 0.4, 2.25, 4.5, y + 0.4, 3.2, 'coloniaOsc', bisel=0.08)
    etiqueta(t, 0, 4.6, 3.0, 2.6, 1.3)
    for x in (-2.8, 2.8):                                          # lo que lo tiene parado
        barra(t, (x, 7.0, 2.4), (x + 0.3, 0.3, -3.2), 0.34, 'madera', n=5, bisel=0.05)
        caja(t, x - 0.5, 0, -4.0, x + 1.0, 0.7, -2.6, 'cascoOsc', bisel=0.06)
        caja(t, x - 0.3, 0.1, -3.2, x + 0.7, 0.45, 2.5, 'madera', bisel=0.05)


def mesa_rumbo(t):
    """La mesa donde está dibujado el rumbo. Lo que se ve encima lo pone el juego."""
    t.torno([(6.8, 0), (7.1, 0.3), (7.1, 1.2), (5.6, 1.9), (0, 1.9)], 16, 'cascoOsc', bisel=0.14)
    t.torno([(3.6, 1.8), (3.0, 3.0), (3.0, 4.4), (5.0, 5.6), (0, 5.6)], 16, 'casco', bisel=0.12)
    t.torno([(0, 5.5), (8.0, 5.5), (8.5, 5.9), (8.5, 6.9), (8.1, 7.2), (7.3, 7.2), (7.1, 6.9), (0, 6.9)], 32, 'cascoClaro', liso=True, bisel=0.1)
    t.torno([(0, 6.85), (7.1, 6.85), (7.1, 7.0), (0, 7.0)], 32, 'vidrioN', liso=True, bisel=0.02)
    for i in range(16):
        a = i / 16 * TAU
        with t.con(mover=polar(a, 8.5, 6.4), girar=(0, math.degrees(a), 0)):
            caja(t, -0.5, -0.24, -0.1, 0.5, 0.24, 0.16, 'ambar' if i % 4 == 0 else 'cinta', bisel=0.04)
    for i in range(4):
        a = (i + 0.5) / 4 * TAU
        barra(t, polar(a, 5.9, 1.4), polar(a, 4.4, 5.3), 0.34, 'cobre', n=7, bisel=0.05)


def placa(t):
    """El atril de la baliza: la chapa de bronce con la única instrucción, y debajo el registro."""
    caja(t, -3.4, 0, -2.2, 3.4, 0.9, 2.0, 'cascoOsc', bisel=0.16)
    t.bloque([(-2.3, 0.8, -1.5), (2.3, 0.8, -1.5), (-1.9, 7.6, -1.5), (1.9, 7.6, -1.5), (-2.3, 0.8, 1.1), (2.3, 0.8, 1.1), (-1.9, 6.0, 0.5), (1.9, 6.0, 0.5)], 'casco', bisel=0.16)
    with t.con(mover=(0, 7.1, -0.1), girar=(38, 0, 0)):
        caja(t, -4.1, -0.4, -2.9, 4.1, 0.3, 2.9, 'cascoClaro', bisel=0.14)
        caja(t, -3.5, 0.2, -2.4, 3.5, 0.52, 0.4, 'bronce', bisel=0.08)
        for z, l in ((-1.8, 2.7), (-0.7, 1.9)):
            caja(t, -l, 0.48, z - 0.24, l, 0.6, z + 0.24, 'cinta', bisel=0.02)
        caja(t, -3.5, 0.2, 0.9, 1.2, 0.46, 2.4, 'vidrioN', bisel=0.05)
        for k in range(3):
            caja(t, -3.1, 0.44, 1.15 + k * 0.4, -0.9 + k * 0.7, 0.52, 1.3 + k * 0.4, 'ambar', bisel=0.01)
        caja(t, 1.9, 0.2, 1.1, 3.3, 0.7, 2.2, 'ambar', bisel=0.1)


def costilla(t):
    """Una cuaderna del casco, por dentro: sale del pozo y se pierde arriba. El eje está hacia +z."""
    G = [(0, FONDO), (-1.0, 4), (-0.6, 22), (2.6, 42), (9.0, 60), (18.5, 74)]
    for d in (-1, 1):
        H = [(z, y, z + 5.0 - k * 0.5, y + (0 if k < 3 else -1.6 * (k - 2))) for k, (z, y) in enumerate(G)]
        with t.con(mover=(d * 3.2, 0, 0)):
            costado(t, 0, H, 0.8, 'casco', bisel=0.16)
    for k, (z, y) in enumerate(G[:-1]):                            # los travesaños
        z2, y2 = G[k + 1]
        for f in (0.15, 0.6):
            zz, yy = z + (z2 - z) * f, y + (y2 - y) * f
            caja(t, -3.4, yy - 0.7, zz + 0.9, 3.4, yy + 0.7, zz + 2.3, 'cascoOsc', bisel=0.1)
    for x, m in ((-1.4, 'cobre'), (0.2, 'cinta'), (1.6, 'cinta')):
        for (z, y), (z2, y2) in zip(G, G[1:]):
            barra(t, (x, y, z + 1.0), (x, y2, z2 + 1.0), 0.5, m, n=7, bisel=0.05)
    caja(t, -4.8, FONDO, -1.4, 4.8, FONDO + 3.0, 7.0, 'cascoOsc', bisel=0.3)


BOVEDA = {
    'faro': (faro, 1024, (0, 28, 0), 190), 'aro': (aro, 512, (0, 0, 0), 70), 'garra': (garra, 512, (0, 15, 34), 200),
    'baranda': (baranda, 512, (0, 1, 0), 42), 'pila': (pila, 256, (0, -8, 0), 50), 'cajonVacio': (cajon_vacio, 512, (0, 3, 0), 42),
    'cajonFalso': (cajon_falso, 512, (0, 4, 0), 42), 'mesaRumbo': (mesa_rumbo, 512, (0, 3.5, 0), 48), 'placa': (placa, 512, (0, 4, 0), 36),
    'costilla': (costilla, 512, (0, 30, 6), 240),
}


def hacer(look):
    fn, tam, centro, dist = BOVEDA[look]
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **dict(DE_PUERTA, **dict(DE_MUEBLES, **PINTURAS)))))
    t.poda_exacta = True
    if look in ('aro', 'garra', 'baranda', 'pila', 'costilla'):
        t.suelo = -100                                               # no apoyan en el piso de la pasarela: se ven también por debajo
    fn(t)
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=10, tam=(420, 420)) if '--borrador' in sys.argv else dict(tam=(640, 640))
        t.foto(os.path.join(carpeta, look + '.png'), giro=-32, cabeceo=24, dist=dist, centro=centro, **b)
        return
    tmp = tempfile.mkdtemp()
    textura = t.hornear(os.path.join(tmp, look + '.png'), tam=tam, muestras=32)
    print('boveda:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/boveda.py'), flush=True)


# ---------- el enjambre de lejos ----------

LEJOS = {'cortador': 0.1, 'roedor': 0.085, 'mosquito': 0.085, 'perforador': 0.085}      # con qué parte de las caras queda


def leer_glb(ruta):
    import numpy as np
    d = open(ruta, 'rb').read()
    n = struct.unpack('<I', d[12:16])[0]
    j, bin_ = json.loads(d[20:20 + n]), d[28 + n:]

    def datos(i, tipo, k):
        a = j['accessors'][i]
        v = j['bufferViews'][a['bufferView']]
        return np.frombuffer(bin_, tipo, a['count'] * (1 if a['type'] == 'SCALAR' else k), v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, k)
    p = j['meshes'][0]['primitives'][0]
    return datos(p['attributes']['POSITION'], '<f4', 3), datos(p['attributes']['TEXCOORD_0'], '<f4', 2), datos(p['indices'], '<u4' if j['accessors'][p['indices']]['componentType'] == 5125 else '<u2', 3)


def escribir_glb(ruta, nombre, pos, nor, uv, idx):
    import numpy as np
    partes = [pos.astype('<f4').tobytes(), nor.astype('<f4').tobytes(), uv.astype('<f4').tobytes(), idx.astype('<u2').tobytes()]
    vistas, largo = [], 0
    for k, p in enumerate(partes):
        vistas.append({'buffer': 0, 'byteOffset': largo, 'byteLength': len(p), 'target': 34963 if k == 3 else 34962})
        largo += len(p) + (-len(p)) % 4
    bin_ = b''.join(p + b'\0' * ((-len(p)) % 4) for p in partes)
    n = len(pos)
    doc = {'asset': {'version': '2.0', 'generator': 'Lastre: tools/tallas/boveda.py'}, 'scene': 0, 'scenes': [{'nodes': [0]}], 'nodes': [{'name': nombre, 'mesh': 0}],
           'meshes': [{'name': nombre, 'primitives': [{'attributes': {'POSITION': 0, 'NORMAL': 1, 'TEXCOORD_0': 2}, 'indices': 3}]}],
           'buffers': [{'byteLength': largo}], 'bufferViews': vistas,
           'accessors': [{'bufferView': 0, 'componentType': 5126, 'count': n, 'type': 'VEC3', 'min': [float(x) for x in np.min(pos, 0)], 'max': [float(x) for x in np.max(pos, 0)]},
                         {'bufferView': 1, 'componentType': 5126, 'count': n, 'type': 'VEC3'}, {'bufferView': 2, 'componentType': 5126, 'count': n, 'type': 'VEC2'},
                         {'bufferView': 3, 'componentType': 5123, 'count': int(idx.size), 'type': 'SCALAR'}]}
    t = json.dumps(doc, separators=(',', ':')).encode()
    t += b' ' * ((-len(t)) % 4)
    with open(ruta, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(bin_)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(bin_), 0x004E4942) + bin_)


def lejos(look, parte):
    """La pieza que pelea, con la misma pintura y una décima parte de las caras."""
    import bpy
    import numpy as np
    pos, uv, idx = leer_glb(os.path.join(RAIZ, 'godot', 'art', 'piezas', look + '.glb'))
    unicos, cual = np.unique(np.round(pos, 5), axis=0, return_inverse=True)      # los vértices que la costura de la pintura partió en dos
    cual = cual.reshape(-1)
    caras = cual[idx]
    sirve = (caras[:, 0] != caras[:, 1]) & (caras[:, 1] != caras[:, 2]) & (caras[:, 0] != caras[:, 2])
    idx, caras = idx[sirve], caras[sirve]
    m = bpy.data.meshes.new(look)
    m.from_pydata(unicos.tolist(), [], caras.tolist())
    capa = m.uv_layers.new()
    capa.data.foreach_set('uv', uv[idx.reshape(-1)].reshape(-1)) if len(m.polygons) == len(idx) else sys.exit('no cierran las caras de ' + look)
    o = bpy.data.objects.new(look, m)
    bpy.context.scene.collection.objects.link(o)
    d = o.modifiers.new('menos', 'DECIMATE')
    d.ratio = parte
    r = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    r.calc_loop_triangles()
    lu = np.zeros(len(r.loops) * 2, 'f4'); r.uv_layers.active.data.foreach_get('uv', lu); lu = lu.reshape(-1, 2)
    P, N, U, I, vistos = [], [], [], [], {}
    for tri in r.loop_triangles:
        for li in tri.loops:
            vi = r.loops[li].vertex_index
            k = (vi, round(float(lu[li][0]), 5), round(float(lu[li][1]), 5))
            if k not in vistos:
                vistos[k] = len(P)
                P.append(r.vertices[vi].co[:]); N.append(r.vertices[vi].normal[:]); U.append(lu[li])
            I.append(vistos[k])
    escribir_glb(os.path.join(RAIZ, 'godot', 'art', 'boveda', 'lejos_%s.glb' % look), 'lejos_' + look, np.array(P), np.array(N), np.array(U), np.array(I))
    print('boveda: lejos', look, len(I) // 3, 'caras,', len(P), 'vértices', flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in BOVEDA]
    if '--lejos' in sys.argv:
        for look, parte in LEJOS.items():
            lejos(look, parte)
    elif '--lista' in sys.argv or not looks:
        print(' '.join(BOVEDA))
    for look in looks:
        hacer(look)
