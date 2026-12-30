"""Lo que crece (y lo que arrasa) en la sala de agricultura: los ocho cultivos, el árbol, el
tronco, las torres de brotes, el nido de la plaga y el perforador mayor.

No son personajes: son lo que el tablero reparte por las casillas (ver «la huerta» en
godot/src/render/huerta.gd). Por eso van livianos: hojas de una sola cara, sin bisel, y
texturas chicas. Los cultivos se tallan para una casilla (de -5 a 5 en décimas de casilla,
con la tierra en y = 0), en dos surcos a lo largo de x, y el tablero los repite por todo el
cantero.

    python3 tools/tallas/huerta.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/huerta.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/huerta.py --lista
"""
import math
import os
import random
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
from figura import RAIZ, Taller  # noqa: E402
from nave import L, LIMPIAS  # noqa: E402
import bmesh  # noqa: E402
from mathutils import Vector  # noqa: E402

TAU = math.tau

VERDES = {
    'maizHoja': L('#6f9f45'), 'maizTallo': L('#9bb25c'), 'grano': L('#f0b93a', rugoso=0.4), 'penacho': L('#cfa865'),
    'espiga': L('#dba63e'), 'paja': L('#c0a24f'),
    'frijolHoja': L('#4f8f4a'), 'vaina': L('#b9533f'), 'cania': L('#a8865a'),
    'tomateHoja': L('#4a8541'), 'tomate': L('#d8402f', rugoso=0.28),
    'papaHoja': L('#5d9150'), 'papa': L('#c79a5c'), 'tierra': L('#5a4334', rugoso=0.8),
    'espinaca': L('#46864a'), 'espinacaClara': L('#5c9c56'),
    'calabazaHoja': L('#5b8a43'), 'calabaza': L('#e07f2c', rugoso=0.36), 'cabo': L('#8a7a48'),
    'pluma': L('#6cae4c'), 'zanahoria': L('#ea7a2a'),
    'corteza': L('#7b5f49', rugoso=0.7), 'cortezaClara': L('#94765a', rugoso=0.7), 'musgo': L('#6d8f4a', rugoso=0.7),
    'copaOsc': L('#2f5f3a', rugoso=0.6), 'copa': L('#4b8a47'), 'copaClara': L('#74ac55'),
    'albura': L('#d9b88a', rugoso=0.6),
    'bandeja': L('#dfe5ea', rugoso=0.35), 'poste': L('#8d98a3'), 'brote': L('#86c65a'), 'lampara': L('#fff3cf', rugoso=0.3),
}


def azar(look):
    return random.Random('huerta ' + look)


def hoja(t, base, rumbo, largo, ancho, mat, sube=1.0, cae=1.0, n=3, pliegue=0.28, talle=0.3, panza=0.45):
    """Una hoja: una cinta doblada por el medio que sale de base hacia rumbo (grados), sube
    y después cae. talle: el ancho en el arranque; panza: a qué altura es más ancha."""
    a = math.radians(rumbo)
    d = Vector((math.sin(a), 0, math.cos(a)))
    lado = Vector((d.z, 0, -d.x))
    b = Vector(base)
    bm = bmesh.new()
    filas = []
    for k in range(n + 1):
        f = k / n
        c = b + d * (largo * f) + Vector((0, sube * f - cae * f * f, 0))
        if k == n:
            filas.append([bm.verts.new(t.P(c))])
            break
        w = ancho / 2 * (talle + (1 - talle) * math.sin(math.pi * min(1.0, f / (2 * panza)) if f <= panza else math.pi / 2 + math.pi / 2 * (f - panza) / (1 - panza)))
        filas.append([bm.verts.new(t.P(c - lado * w)), bm.verts.new(t.P(c - Vector((0, w * pliegue * 2, 0)))), bm.verts.new(t.P(c + lado * w))])
    for p, q in zip(filas, filas[1:]):
        for i in range(2):
            bm.faces.new((p[i], p[i + 1], q[0]) if len(q) == 1 else (p[i], p[i + 1], q[i + 1], q[i]))
    medio = b + d * largo * 0.5
    return t.obj(bm, mat, ref=tuple(medio - Vector((0, largo * 2 + 4, 0))))


def tallo(t, a, b, r, mat, n=4):
    F.vara(t, a, b, r, mat, n=n, bisel=0)


def bola(t, c, r, mat, n=7, alto=1.0, anillos=3, gajos=0.0, fase=0.0):
    """Un fruto: una bola facetada. gajos: cuánto se hunde uno de cada dos meridianos."""
    perfil = [(0, -r * alto)]
    for i in range(1, anillos + 1):
        g = -math.pi / 2 + math.pi * i / (anillos + 1)
        perfil.append((r * math.cos(g), r * alto * math.sin(g)))
    perfil.append((0, r * alto * (1 - gajos * 1.4)))
    with t.con(mover=c):
        if not gajos:
            t.torno(perfil, n, mat, fase=fase)
            return
        anillo = lambda rr, y: [(math.sin(i / n * TAU) * rr * (1 - gajos * (i % 2)), y, math.cos(i / n * TAU) * rr * (1 - gajos * (i % 2))) for i in range(n)]
        t.tramo([anillo(max(rr, 0.02), y) for rr, y in perfil], mat)


# ---------- los cultivos ----------

def maiz(t):
    r = azar('maiz')
    for z in (-2.5, 2.5):
        for x in (-3.4, 0, 3.4):
            x0, z0 = x + r.uniform(-0.35, 0.35), z + r.uniform(-0.4, 0.4)
            alto = r.uniform(6.8, 8.0)
            tallo(t, (x0, -0.2, z0), (x0 + r.uniform(-0.2, 0.2), alto, z0), 0.2, 'maizTallo')
            giro = r.uniform(0, 360)
            for i in range(6):
                y = 0.9 + (alto - 2.0) * i / 5
                hoja(t, (x0, y, z0), giro + i * 178 + r.uniform(-22, 22), r.uniform(2.6, 3.5), 0.78, 'maizHoja', sube=2.6, cae=3.0, n=4, talle=0.8, panza=0.3)
            for i in range(4):
                hoja(t, (x0, alto - 0.1, z0), giro + i * 90, 0.7, 0.2, 'penacho', sube=1.9, cae=0.9, n=2)
            for i in range(2):
                with t.con(mover=(x0, alto * (0.42 + 0.17 * i), z0), girar=(28, giro + 40 + i * 170, 0)):
                    with t.con(mover=(0, 0, 0.34)):
                        t.torno([(0.0, 0), (0.42, 0.35), (0.46, 1.0), (0.3, 1.75), (0, 2.1)], 6, 'grano')
                        for g in (0, 130, 230):
                            hoja(t, (math.sin(math.radians(g)) * 0.3, 0.05, math.cos(math.radians(g)) * 0.3), g, 0.45, 0.8, 'maizTallo', sube=1.7, cae=0.5, n=2, talle=0.9)


def trigo(t):
    r = azar('trigo')
    for z in (-3.6, -1.3, 1.2, 3.5):
        for i in range(8):
            x0 = -4.5 + i * 1.28 + r.uniform(-0.3, 0.3)
            z0 = z + r.uniform(-0.55, 0.55)
            alto = r.uniform(4.0, 5.3)
            dx, dz = r.uniform(-0.5, 0.7), r.uniform(-0.3, 0.6)
            tallo(t, (x0, -0.2, z0), (x0 + dx, alto, z0 + dz), 0.07, 'paja', n=3)
            punta = (x0 + dx * 1.5, alto + 1.5, z0 + dz * 1.5)
            F.gajo(t, (x0 + dx, alto, z0 + dz), punta, 0.24, 0.13, 'espiga', n=4, bisel=0)
            for g in (0, 180):
                hoja(t, (x0 + dx, alto + 0.6, z0 + dz), r.uniform(0, 40) + g, 0.55, 0.09, 'espiga', sube=1.7, cae=0.1, n=2)
            hoja(t, (x0 + dx * 0.4, alto * 0.4, z0 + dz * 0.4), r.uniform(0, 360), 1.5, 0.24, 'paja', sube=1.6, cae=1.7, n=2, talle=0.8)


def frijoles(t):
    r = azar('frijoles')
    for z in (-2.7, 2.7):
        for x in (-3.3, 0, 3.3):
            alto = 6.6
            for s in (-1, 1):
                tallo(t, (x + s * 0.85, -0.2, z), (x - s * 0.18, alto, z), 0.11, 'cania')
            for i in range(13):
                f = i / 12
                y = 0.6 + (alto - 0.9) * f
                g = i * 137 + r.uniform(-20, 20)
                w = 0.75 * (1 - f) + 0.2
                p = (x + math.sin(math.radians(g)) * w * 0.7, y, z + math.cos(math.radians(g)) * w * 0.5)
                hoja(t, p, g, r.uniform(1.3, 1.75), 1.3, 'frijolHoja', sube=0.6, cae=1.0, n=3, panza=0.35)
            for i in range(4):
                g = 60 + i * 97 + r.uniform(-15, 15)
                y = 2.1 + i * 1.05
                a = (x + math.sin(math.radians(g)) * 0.7, y, z + math.cos(math.radians(g)) * 0.7)
                F.gajo(t, a, (a[0] * 1.0 + math.sin(math.radians(g)) * 0.35, y - 1.7, a[2] + math.cos(math.radians(g)) * 0.35), 0.17, 0.1, 'vaina', n=4, bisel=0)
        tallo(t, (-4.6, 6.3, z), (4.6, 6.3, z), 0.1, 'cania')


def tomates(t):
    r = azar('tomates')
    for z in (-2.5, 2.5):
        for x in (-2.5, 2.5):
            x0, z0 = x + r.uniform(-0.2, 0.2), z + r.uniform(-0.2, 0.2)
            tallo(t, (x0, -0.2, z0), (x0, 6.0, z0), 0.13, 'cania')
            for i in range(17):
                f = i / 16
                g = i * 137.5 + r.uniform(-15, 15)
                hoja(t, (x0, 0.8 + 4.4 * f, z0), g, r.uniform(1.7, 2.3) * (1.08 - 0.55 * f), 1.15, 'tomateHoja', sube=1.0, cae=1.7, n=3)
            for i in range(5):
                g = 20 + i * 144
                w = 1.35 - i * 0.1
                bola(t, (x0 + math.sin(math.radians(g)) * w, 1.35 + i * 0.72, z0 + math.cos(math.radians(g)) * w), 0.52 - 0.03 * i, 'tomate', n=7, alto=0.86, fase=i * 20)


def papas(t):
    r = azar('papas')
    for z in (-2.5, 2.5):
        for x in (-3.3, 0, 3.3):
            x0, z0 = x + r.uniform(-0.25, 0.25), z + r.uniform(-0.2, 0.2)
            with t.con(mover=(x0, 0, z0)):
                t.torno([(1.7, -0.2), (1.45, 0.35), (0.8, 0.75), (0, 0.85)], 7, 'tierra', fase=r.uniform(0, 50))
            for i in range(13):
                f = i / 12
                hoja(t, (x0, 0.7 + f * 0.9, z0), i * 137.5 + r.uniform(-15, 15), 1.9 - 0.95 * f, 1.05, 'papaHoja', sube=1.5, cae=1.5, n=3)
            for i in range(2):
                g = math.radians(40 + i * 190 + r.uniform(-30, 30))
                bola(t, (x0 + math.sin(g) * 1.5, 0.28, z0 + math.cos(g) * 1.35), 0.46, 'papa', n=6, alto=0.72, anillos=2)


def espinaca(t):
    r = azar('espinaca')
    for z in (-3.3, 0, 3.3):
        for x in (-3.4, 0, 3.4):
            x0, z0 = x + r.uniform(-0.25, 0.25), z + r.uniform(-0.25, 0.25)
            giro = r.uniform(0, 360)
            for i in range(11):
                afuera = i < 6
                hoja(t, (x0, 0.05, z0), giro + i * (60 if afuera else 72) + (0 if afuera else 25), (1.65 if afuera else 0.95) * r.uniform(0.9, 1.1), 1.0 if afuera else 0.8,
                     'espinaca' if afuera else 'espinacaClara', sube=1.9 if afuera else 2.3, cae=1.3 if afuera else 0.8, n=3, panza=0.55)


def calabazas(t):
    r = azar('calabazas')
    for x, z, rr in ((-2.1, -1.4, 1.75), (2.5, 1.9, 1.45), (2.9, -2.9, 0.95)):
        bola(t, (x, rr * 0.72, z), rr, 'calabaza', n=16, alto=0.78, anillos=4, gajos=0.1)
        tallo(t, (x, rr * 1.36, z), (x + 0.25, rr * 1.36 + 0.62, z + 0.12), 0.17, 'cabo', n=5)
    puntos = [(-4.4, -3.6), (-3.8, 0.9), (-1.6, 2.6), (-3.6, 3.6), (0.4, -3.2), (0.5, 0.3), (0.2, 3.9), (4.3, -0.6), (4.2, 3.9), (1.2, -1.2), (4.3, -4.2), (-0.6, -4.4)]
    for i, (x, z) in enumerate(puntos):
        alto = r.uniform(0.9, 1.7)
        tallo(t, (x, -0.2, z), (x, alto, z), 0.08, 'cabo', n=3)
        for k in range(5):                         # una hoja ancha de cinco lóbulos
            hoja(t, (x, alto, z), i * 40 + k * 72, 1.35, 1.25, 'calabazaHoja', sube=0.35, cae=0.55, n=2, talle=0.35, panza=0.5)
    for (x0, z0), (x1, z1) in zip(puntos, puntos[1:4]):
        tallo(t, (x0, 0.12, z0), (x1, 0.12, z1), 0.09, 'cabo', n=3)


def zanahorias(t):
    r = azar('zanahorias')
    for z in (-3.4, -1.1, 1.2, 3.5):
        for x in (-3.7, -1.2, 1.3, 3.8):
            x0, z0 = x + r.uniform(-0.25, 0.25), z + r.uniform(-0.2, 0.2)
            with t.con(mover=(x0, 0, z0)):
                t.torno([(0.4, -0.2), (0.46, 0.22), (0.3, 0.46), (0, 0.5)], 6, 'zanahoria', fase=r.uniform(0, 60))
            giro = r.uniform(0, 360)
            for i in range(7):
                hoja(t, (x0, 0.4, z0), giro + i * 51.4, r.uniform(0.85, 1.4), 0.46, 'pluma', sube=r.uniform(2.6, 3.5), cae=1.5, n=3, talle=0.25, panza=0.65)


def rastrojo(t):
    """Lo que queda después de cosechar: tallos cortados al ras y alguna hoja seca."""
    r = azar('rastrojo')
    for z in (-3.3, -1.1, 1.1, 3.3):
        for i in range(5):
            x0, z0 = -4.0 + i * 2.0 + r.uniform(-0.5, 0.5), z + r.uniform(-0.35, 0.35)
            tallo(t, (x0, -0.2, z0), (x0 + r.uniform(-0.2, 0.2), r.uniform(0.35, 0.95), z0 + r.uniform(-0.2, 0.2)), 0.13, 'paja', n=4)
    for i in range(7):
        hoja(t, (r.uniform(-4, 4), 0.1, r.uniform(-4, 4)), r.uniform(0, 360), r.uniform(1.2, 1.9), 0.5, 'penacho', sube=0.25, cae=0.2, n=2)


def nido(t):
    """Donde prendió la plaga: un bulto de quitina que se abre entre las plantas, con sus
    brasas adentro y las raíces corriendo por la tierra."""
    r = azar('nido')
    with t.con(mover=(0, 0.05, 0)):
        t.torno([(2.5, -0.3), (2.3, 0.7), (1.7, 1.7), (1.0, 2.2), (0.72, 2.05), (0.4, 1.3), (0, 1.2)], 9, 'quitina', ez=0.86)
        t.torno([(1.16, 2.12), (1.02, 2.36), (0.78, 2.3), (0.72, 2.0)], 9, 'filo', ez=0.86)
        t.torno([(0.6, 1.3), (0.5, 1.75), (0, 1.95)], 7, 'ambar', ez=0.86)
    for g, d, k in ((35, 2.5, 0.95), (155, 2.7, 0.8), (265, 2.4, 1.05)):
        a = math.radians(g)
        with t.con(mover=(math.sin(a) * d, 0, math.cos(a) * d)):
            t.torno([(k * 1.15, -0.2), (k * 1.08, 0.45), (k * 0.7, 1.05), (k * 0.36, 1.2), (k * 0.26, 0.9), (0, 0.85)], 7, 'placa', fase=g)
            t.torno([(k * 0.3, 0.86), (k * 0.2, 1.1), (0, 1.18)], 6, 'ambar')
    for i in range(9):
        g = i * 40 + r.uniform(-12, 12)
        a = math.radians(g)
        largo = r.uniform(2.0, 2.9)
        hoja(t, (math.sin(a) * 1.9, 0.5, math.cos(a) * 1.7), g, largo, 0.62, 'quitina', sube=0.3, cae=0.75, n=3, pliegue=-0.5, talle=1.0, panza=0.1)
    for i in range(5):
        g = 20 + i * 72
        a = math.radians(g)
        F.pua(t, (math.sin(a) * 1.7, 1.2, math.cos(a) * 1.5), (math.sin(a) * 2.7, 2.6 + (i % 2) * 0.5, math.cos(a) * 2.4), 0.26, 'filo', n=3, bisel=0)


def torre(t):
    """Una torre de brotes: cuatro bandejas redondas ensartadas en un poste, cada una con su
    aro de luz por debajo."""
    r = azar('torre')
    t.torno([(3.7, 0), (3.7, 0.5), (3.3, 0.8), (0, 0.8)], 20, 'poste', bisel=0.08)
    t.torno([(0.55, 0.7), (0.5, 9.7), (0.8, 9.9), (0.8, 10.3), (0, 10.45)], 10, 'poste')
    for i, (y, rr) in enumerate(((1.5, 3.9), (4.1, 3.6), (6.6, 3.2))):
        t.torno([(0.6, y), (rr * 0.92, y), (rr, y + 0.22), (rr, y + 0.75), (rr * 0.9, y + 0.75), (rr * 0.86, y + 0.55), (0.5, y + 0.55)], 20, 'bandeja', bisel=0.05)
        if i:
            t.torno([(rr * 0.5, y - 0.12), (rr * 0.8, y - 0.12), (rr * 0.8, y + 0.02), (rr * 0.5, y + 0.02)], 16, 'lampara')
        n = int(9 - i * 1)
        for k in range(n):
            g = k / n * 360 + i * 19
            a = math.radians(g)
            c = (math.sin(a) * rr * 0.66, y + 0.5, math.cos(a) * rr * 0.66)
            for j in range(6):
                hoja(t, c, g + j * 60 + r.uniform(-12, 12), r.uniform(0.75, 1.05), 0.55, 'brote' if (k + i) % 3 else 'espinacaClara', sube=1.3, cae=0.9, n=2, panza=0.55)


# ---------- el árbol ----------

def rama(t, puntos, mat, lados=9, costillas=0.0, fase=0.0, tapas=True, bisel=0.0):
    """Un tubo facetado que sigue [(x, y, z, r), …]. costillas: cuánto sobresale una de
    cada dos aristas, como la corteza de un árbol viejo."""
    P = [Vector(p[:3]) for p in puntos]
    aros = []
    u = None
    for i, p in enumerate(P):
        eje = (P[min(len(P) - 1, i + 1)] - P[max(0, i - 1)]).normalized()
        u = (u - eje * u.dot(eje)).normalized() if u is not None else eje.cross(Vector((0.13, 0.2, 1))).normalized()
        v = eje.cross(u)
        r = puntos[i][3]
        aros.append([tuple(p + (u * math.cos((k + fase) / lados * TAU) + v * math.sin((k + fase) / lados * TAU)) * r * (1 + (costillas if k % 2 else -costillas * 0.6))) for k in range(lados)])
    t.tramo(aros, mat, tapas=tapas, bisel=bisel)


# Las ramas maestras: hacia dónde salen (grados), hasta qué distancia y hasta qué altura.
MAESTRAS = ((24, 29.0, 70), (96, 27.0, 66), (165, 30.0, 71), (238, 27.5, 67), (310, 28.5, 69))


def arbol(t):
    """El árbol en pie, sin las hojas: el tronco (más de cuatro casillas hasta la horqueta),
    las raíces que se abren como contrafuertes por todo el macetón y cinco ramas maestras,
    cada una con las suyas. Las hojas las reparte el tablero (ramo y grumo)."""
    rama(t, [(0, -0.5, 0, 10.4), (0, 2.2, 0, 8.6), (0.3, 5.5, 0.1, 7.3), (0.8, 11, 0.2, 6.5), (1.1, 20, 0.0, 6.0), (0.6, 30, -0.3, 6.0), (0.1, 38, -0.2, 6.7), (0, 44, 0, 7.4), (0, 48.5, 0, 6.0)],
         'corteza', lados=22, costillas=0.1, bisel=0.14)
    raices = ((8, 13.4, 8.5), (52, 15.8, 6.4), (97, 13.2, 9.2), (141, 16.2, 6.8), (184, 13.4, 8.8), (229, 16.0, 6.2), (273, 13.3, 9.0), (318, 16.2, 7.2))
    for i, (g, largo, alto) in enumerate(raices):
        a = math.radians(g)
        d = lambda k, y, r, giro=0.0: (math.sin(a + giro) * k, y, math.cos(a + giro) * k, r)
        rama(t, [d(4.6, alto + 6.0, 1.3), d(6.2, alto, 2.3), d(8.2, alto * 0.46, 2.5, 0.05), d(10.6, 1.5, 2.0, 0.12), d(largo, -0.6, 0.9, 0.2)], 'cortezaClara' if i % 2 else 'corteza', lados=9, costillas=0.09, bisel=0.1)
    for i, (g, largo, alto) in enumerate(MAESTRAS):
        a = math.radians(g)
        d = lambda k, y, r, giro=0.0: (math.sin(a + giro) * k, y, math.cos(a + giro) * k, r)
        rama(t, [d(1.8, 38, 4.0), d(5.6, 46, 3.7), d(11, 53, 3.0, 0.08), d(18, 60, 2.2, -0.02), d(largo, alto, 1.0, 0.08)], 'corteza', lados=9, costillas=0.08, bisel=0.1)
        rama(t, [d(10.4, 52.2, 2.1, 0.08), d(15, 54.6, 1.6, 0.34), d(22, 57.5, 1.1, 0.5), d(29, 60, 0.5, 0.58)], 'cortezaClara', lados=7, costillas=0.06)
        rama(t, [d(8.0, 49.5, 2.0, 0.04), d(10.5, 58, 1.6, -0.3), d(13.5, 68, 1.0, -0.5), d(15, 76, 0.45, -0.6)], 'corteza', lados=7, costillas=0.06)
    r = azar('arbol')
    for i in range(26):                            # musgo del lado del norte y sobre las raíces
        g = 180 + r.uniform(-80, 80)
        a = math.radians(g)
        y = r.uniform(2, 30)
        rr = 6.4 + 3.0 * max(0, 1 - y / 7)
        with t.con(mover=(math.sin(a) * rr * 0.93, y, math.cos(a) * rr * 0.93), girar=(90 - 6, g, 0)):
            t.torno([(r.uniform(0.9, 1.7), -0.2), (0.75, 0.55), (0, 0.7)], 6, 'musgo', fase=r.uniform(0, 60))


def tronco(t):
    """El árbol ya caído: el mismo tronco, tendido a lo largo de x, partido en la base (en
    x = 0) y con las ramas hacia +x."""
    r = azar('tronco')
    rama(t, [(-1.2, 6.2, 0, 5.4), (1.0, 6.0, 0.2, 6.4), (8, 5.7, 0.4, 5.9), (18, 5.6, -0.2, 5.6), (28, 5.7, 0.2, 5.7), (36, 6.0, 0.1, 6.3), (42, 6.4, 0.2, 5.4)], 'corteza', lados=22, costillas=0.1, bisel=0.14)
    for i in range(17):                            # las astillas de donde se partió
        g = i / 17 * TAU
        k = r.uniform(0.45, 1.0) * 4.8
        c = (-0.8, 6.2 + math.cos(g) * k, math.sin(g) * k)
        F.pua(t, c, (c[0] - r.uniform(2.0, 6.4), c[1] + r.uniform(-0.8, 0.8), c[2] + r.uniform(-0.7, 0.7)), r.uniform(0.6, 1.25), 'albura', n=4, bisel=0.03)
    for i, (g, largo, sube) in enumerate(((58, 27, 6.0), (-54, 28, 4.0), (24, 36, 13.0), (-20, 37, 2.0), (3, 34, 17.0))):
        a = math.radians(g)
        d = lambda k, y, rr, giro=0.0: (37 + math.cos(a + giro) * k, y, math.sin(a + giro) * k, rr)
        rama(t, [d(0, 6.2, 3.9), d(7, 6.0 + sube * 0.3, 3.2), d(16, 5.0 + sube * 0.75, 2.2, 0.08), d(largo, 3.4 + sube, 0.9, 0.02)], 'cortezaClara' if i % 2 else 'corteza', lados=9, costillas=0.08, bisel=0.08)
        rama(t, [d(12, 5.4 + sube * 0.55, 1.6, 0.05), d(18, 5.0 + sube * 0.8, 1.1, 0.32), d(25, 4.0 + sube * 0.7, 0.5, 0.44)], 'cortezaClara', lados=6, costillas=0.05)
    for x, z, y in ((10, 4.6, 9.8), (21, -3.8, 10.6), (30, 3.4, 10.4)):      # muñones de ramas
        rama(t, [(x, 8.0, z * 0.6, 1.9), (x + 1.0, y, z, 1.5), (x + 1.6, y + 2.2, z * 1.25, 1.1)], 'cortezaClara', lados=7, costillas=0.06)


def ramo(t):
    """Una ramita con sus hojas, que se abren hacia arriba y a los costados. La copa del
    árbol son cientos de estas: crece hacia +y, y el tablero la inclina hacia afuera."""
    r = azar('ramo')
    for i in range(15):
        afuera = 1 - i / 15                        # de abajo (acostadas) hacia arriba (paradas)
        g = i * 137.5 + r.uniform(-14, 14)
        largo = r.uniform(2.9, 3.6) * (0.68 + 0.34 * afuera)
        a = math.radians(g)
        w = 1.75 * afuera
        c = (math.sin(a) * w, 0.1 + 2.0 * (1 - afuera) + r.uniform(-0.2, 0.2), math.cos(a) * w)
        hoja(t, c, g + r.uniform(-16, 16), largo, r.uniform(1.45, 1.8), 'copaClara' if i % 5 == 4 else 'copa', sube=largo * (0.3 + 0.55 * (1 - afuera)), cae=largo * 0.62, n=2, pliegue=0.24, talle=0.4, panza=0.5)


def grumo(t):
    """El corazón de la copa: un bulto oscuro que tapa los huecos entre las ramitas."""
    r = azar('grumo')
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in bm.verts:
        k = r.uniform(0.84, 1.0)
        v.co = t.P((v.co.x * 10 * k, v.co.z * 10 * k, v.co.y * 10 * k))
    t.obj(bm, 'copaOsc')


# ---------- el perforador mayor ----------

RADIO = 13.0


# el eje del cuerpo va a esta altura del piso (ver ALTO en godot/src/render/perforador.gd)
BAJO_EL_EJE = -11.0


def mayor(t):
    """La cabeza del perforador mayor: la del perforador común, crecida hasta ocupar tres
    casillas. Mira hacia +z; el eje del cuerpo pasa por el origen."""
    with t.con(girar=(90, 0, 0)):                 # de acá en más, y es hacia adelante
        t.torno([(RADIO * 0.96, -9.5), (RADIO, -6), (RADIO * 0.98, -2), (RADIO * 0.86, 1.6), (RADIO * 0.7, 3.4), (RADIO * 0.5, 2.4)], 16, 'quitina', bisel=0.25)
        t.torno([(RADIO * 0.9, 0.6), (RADIO * 0.98, 1.3), (RADIO * 0.86, 3.6), (RADIO * 0.74, 4.0)], 16, 'filo', bisel=0.1)
        # la garganta: brasa adentro
        t.torno([(RADIO * 0.52, 2.0), (RADIO * 0.44, 4.0), (RADIO * 0.2, 7.0), (0, 9.0)], 9, 'ambar', bisel=0.1)
        for i in range(6):                         # las seis mandíbulas del taladro, alternadas
            grande = i % 2 == 0
            with t.con(girar=(0, i * 60, 0)):
                k = 1.0 if grande else 0.72
                b = RADIO * 0.8
                t.bloque([(-4.6 * k, 0.5, b), (4.6 * k, 0.5, b), (-3.8 * k, 1.5, b + 2.4), (3.8 * k, 1.5, b + 2.4), (0, 1.0, b + 3.6),
                          (-3.6 * k, 9.0 * k, b * 0.72), (3.6 * k, 9.0 * k, b * 0.72), (0, 9.0 * k, b * 0.72 + 3.2 * k),
                          (-1.7 * k, 16.5 * k, b * 0.36), (1.7 * k, 16.5 * k, b * 0.36), (0, 16.5 * k, b * 0.36 + 1.8 * k), (0.4, 21.5 * k, b * 0.1)], 'placa' if grande else 'quitina', bisel=0.22)
                # el filo que corre por el lomo de cada una, algo torcido: por eso taladra
                t.bloque([(-0.7, 2.0, b + 3.0), (0.7, 2.0, b + 3.0), (0, 2.4, b + 4.4), (-0.4, 9.5 * k, b * 0.72 + 2.7 * k), (1.0, 9.5 * k, b * 0.72 + 2.7 * k), (0.4, 9.5 * k, b * 0.72 + 4.0 * k),
                          (0.0, 16.5 * k, b * 0.36 + 1.4 * k), (0.9, 16.5 * k, b * 0.36 + 1.4 * k), (0.4, 23.0 * k, b * 0.1)], 'filo', bisel=0.06)
        for i in range(6):                         # los racimos de puntos de luz, entre mandíbula y mandíbula
            with t.con(girar=(0, i * 60 + 30, 0)):
                for dx, y, r in ((0, 1.4, 1.0), (1.9, 0.2, 0.68), (-1.9, 0.2, 0.68)):
                    with t.con(mover=(dx, y, RADIO * 0.94), girar=(58, 0, 0)):
                        t.torno([(r * 1.3, -0.4), (r * 1.3, 0.2), (r, 0.4)], 8, 'filo')
                        t.torno([(r, -0.3), (r, 0.45), (r * 0.6, 0.8), (0, 0.9)], 8, 'ambar', bisel=0.05)
    placas_del_lomo(t, -8.5, 7.5, 1.06)


def placas_del_lomo(t, z, largo, k):
    """Una coraza de cinco placas sobre la mitad de arriba, con su canto de otro tono y una
    púa echada hacia atrás en cada una."""
    for i in range(5):
        a0, a1 = -100 + i * 40 + 1.5, -100 + (i + 1) * 40 - 1.5
        def pt(ang, r, zz):
            a = math.radians(ang)
            return (math.sin(a) * r, math.cos(a) * r, zz)
        r0, r1 = RADIO * k, RADIO * (k - 0.05)
        medio = (a0 + a1) / 2
        t.bloque([pt(a0, r1 - 1.5, z), pt(a1, r1 - 1.5, z), pt(a0, r1, z), pt(a1, r1, z), pt(medio, r0 + 0.9, z), pt(a0, r0 + 0.5, z + largo * 0.8), pt(a1, r0 + 0.5, z + largo * 0.8),
                  pt(medio, r0 + 1.7, z + largo * 0.8), pt(a0 + 7, r0 - 0.3, z + largo), pt(a1 - 7, r0 - 0.3, z + largo), pt(medio, r0 + 0.5, z + largo * 1.06), pt(medio, r1 - 2.0, z + largo * 0.9)], 'placa', bisel=0.2)
        t.bloque([pt(a0 + 1, r0 - 0.2, z - 0.5), pt(a1 - 1, r0 - 0.2, z - 0.5), pt(medio, r0 + 0.7, z - 0.5), pt(a0 + 1, r0 + 0.3, z + 0.6), pt(a1 - 1, r0 + 0.3, z + 0.6), pt(medio, r0 + 1.35, z + 0.6), pt(medio, r1 - 1.6, z)], 'filo', bisel=0.08)
        if i % 2 == 0:
            p, q = Vector(pt(medio, r0 + 0.6, z + largo * 0.45)), Vector(pt(medio, r0 + 5.2, z - 1.5))
            F.pua(t, tuple(p), tuple(q), 1.5, 'quitina', n=4, bisel=0.1)


def anillo_mayor(t):
    """Un tramo del cuerpo. Se ensartan varios, uno detrás del otro, hasta la cola."""
    with t.con(girar=(90, 0, 0)):
        t.torno([(RADIO * 0.78, -6.6), (RADIO * 0.96, -4.6), (RADIO, -0.5), (RADIO * 0.94, 3.6), (RADIO * 0.8, 5.6), (RADIO * 0.4, 6.0)], 16, 'quitina', bisel=0.25)
    placas_del_lomo(t, -5.2, 8.2, 1.05)
    for espejo in (False, True):                   # las patas: cortas, de garra, a los costados
        with t.con(espejo=espejo):
            F.gajo(t, (RADIO * 0.86, -3.5, -1.0), (RADIO * 1.26, -4.4, 1.6), 2.0, 1.5, 'quitina', n=6, bisel=0.15)
            F.pua(t, (RADIO * 1.22, -3.8, 1.4), (RADIO * 1.32, -9.6, 4.4), 1.5, 'filo', n=4, bisel=0.08)


# ---------- cada cosa ----------

# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
HUERTA = {
    'maiz': (maiz, 256, (0, 3.6, 0), 40), 'trigo': (trigo, 256, (0, 2.6, 0), 36), 'frijoles': (frijoles, 256, (0, 3.0, 0), 38),
    'tomates': (tomates, 256, (0, 2.6, 0), 36), 'papas': (papas, 256, (0, 1.2, 0), 34), 'espinaca': (espinaca, 256, (0, 0.8, 0), 34),
    'calabazas': (calabazas, 256, (0, 1.0, 0), 34), 'zanahorias': (zanahorias, 256, (0, 1.4, 0), 34), 'rastrojo': (rastrojo, 128, (0, 0.4, 0), 34),
    'nido': (nido, 256, (0, 1.0, 0), 30), 'torre': (torre, 256, (0, 5, 0), 44),
    'arbol': (arbol, 512, (0, 34, 0), 270), 'tronco': (tronco, 512, (30, 6, 0), 260),
    'ramo': (ramo, 128, (0, 1, 0), 34), 'grumo': (grumo, 128, (0, 0, 0), 76),
    'mayor': (mayor, 512, (0, 0, 6), 150), 'anilloMayor': (anillo_mayor, 512, (0, 0, 0), 130),
}


def construir(look):
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **VERDES)))
    t.poda_exacta = True
    if look in ('mayor', 'anilloMayor'):
        t.suelo = BAJO_EL_EJE
    HUERTA[look][0](t)
    return t


def hacer(look):
    _, tam, centro, dist = HUERTA[look]
    t = construir(look)
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=10, tam=(360, 360)) if '--borrador' in sys.argv else dict(tam=(640, 640))
        t.foto(os.path.join(carpeta, look + '.png'), giro=-24, cabeceo=42, dist=dist, centro=centro, **b)
        return
    tmp = tempfile.mkdtemp()
    textura = t.hornear(os.path.join(tmp, look + '.png'), tam=tam, muestras=32)
    print('huerta:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/huerta.py'), flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in HUERTA]
    if '--lista' in sys.argv or not looks:
        print(' '.join(HUERTA))
    for look in looks:
        hacer(look)
