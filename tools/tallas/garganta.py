"""Lo que va de bulto en «La garganta»: el carro de carga, los escombros, las columnas de la
antesala, la puerta de la bodega, la espuma de sellado y lo que le falta al perforador mayor
(la cola, y la cabeza con la garganta abierta). El resto de él está en huerta.py.

Las medidas van en décimas de casilla, con el piso en y = 0. Lo que se mueve o apunta a algún
lado mira hacia +z.

    python3 tools/tallas/garganta.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/garganta.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/garganta.py --lista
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
from huerta import BAJO_EL_EJE, RADIO, placas_del_lomo  # noqa: E402
import bmesh  # noqa: E402
from mathutils import Vector  # noqa: E402

TAU = math.tau

PINTURAS = {
    'chasis': L('#39404b', rugoso=0.5), 'cubierta': L('#59616d', rugoso=0.6), 'tira': L('#3f4651', rugoso=0.7),
    'mostaza': L('#d2a02c', rugoso=0.42), 'goma': L('#23272e', rugoso=0.75), 'baranda': L('#d9dfe6', rugoso=0.32),
    'faro': L('#fff0c4', rugoso=0.2), 'alarma': L('#e2503c', rugoso=0.3),
    'fuste': L('#8c95a1', rugoso=0.45), 'nervio': L('#6b7480', rugoso=0.45), 'corte': L('#2a2f38', rugoso=0.6), 'hormigon': L('#a7a49b', rugoso=0.75),
    'cable': L('#a34c30', rugoso=0.5),
    'chapa': L('#a9b1bb', rugoso=0.45), 'chapaOsc': L('#4c535f', rugoso=0.5), 'aislante': L('#b0672a', rugoso=0.7), 'tiznada': L('#33363d', rugoso=0.7),
    'chicle': L('#cf9aa0', rugoso=0.4), 'chicleClaro': L('#e6c0c1', rugoso=0.36), 'chicleOsc': L('#a9737d', rugoso=0.45),
    'hoja': L('#6d3a30', rugoso=0.5), 'hojaOsc': L('#4a2a26', rugoso=0.55),
    'carne': L('#a8324a', rugoso=0.3), 'carneOsc': L('#5e1c33', rugoso=0.4),
}


def azar(look):
    return random.Random(look + '-garganta')


def caja(t, x0, y0, z0, x1, y1, z1, mat, bisel=0.12, **o):
    t.bloque([(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], mat, bisel=bisel, **o)


def barra(t, a, b, r, mat, n=6, bisel=0.05):
    """Un caño recto entre dos puntos."""
    a, b = Vector(a), Vector(b)
    eje = (b - a).normalized()
    u = eje.cross(Vector((0.31, 0.22, 0.93))).normalized()
    v = eje.cross(u)
    t.tramo([[tuple(c + u * math.cos(i / n * TAU) * r + v * math.sin(i / n * TAU) * r) for i in range(n)] for c in (a, b)], mat, bisel=bisel)


# ---------- el carro ----------

def rueda(t, x, z, r=1.95, ancho=2.6):
    with t.con(mover=(x, r, z), girar=(0, 0, 90)):
        t.torno([(0, -ancho / 2), (r * 0.62, -ancho / 2), (r * 0.94, -ancho / 2 + 0.1), (r, -ancho / 2 + 0.5), (r, ancho / 2 - 0.5), (r * 0.94, ancho / 2 - 0.1), (r * 0.62, ancho / 2), (0, ancho / 2)], 16, 'goma', bisel=0.06)
        for lado in (-1, 1):
            t.torno([(0, lado * (ancho / 2 - 0.1)), (r * 0.56, lado * (ancho / 2 - 0.1)), (r * 0.5, lado * (ancho / 2 + 0.16)), (0, lado * (ancho / 2 + 0.24))], 8, 'baranda', bisel=0.05)


def carro(t):
    """Una plataforma de carga de tres por dos: seis ruedas, cubierta antideslizante, baranda
    a los costados y atrás, y una plancha de choque adelante. Las piezas van paradas encima,
    con los pies en y = 4,2."""
    caja(t, -7.0, 1.5, -13.2, 7.0, 3.5, 12.6, 'chasis')
    for z in (-9.6, 0.0, 9.6):
        for x in (-8.0, 8.0):
            rueda(t, x, z)
    # la cubierta, con su canto mostaza y las tiras que agarran las botas
    caja(t, -9.7, 3.3, -14.3, 9.7, 4.0, 13.2, 'mostaza', bisel=0.14)
    caja(t, -9.3, 3.9, -13.9, 9.3, 4.2, 12.8, 'cubierta', bisel=0.08)
    for i in range(9):
        z = -12.4 + i * 3.0
        for x in (-4.7, 4.7):
            caja(t, x - 3.6, 4.15, z - 0.42, x + 3.6, 4.27, z + 0.42, 'tira', bisel=0.03)
    # los guardabarros, partidos sobre cada rueda
    for x in (-9.55, 9.55):
        for z in (-9.6, 0.0, 9.6):
            t.bloque([(x + s * 0.35, y, z + dz) for s in (-1, 1) for y, dz in ((3.4, -3.3), (3.4, 3.3), (2.3, -4.3), (2.3, 4.3), (2.3, -3.6), (2.3, 3.6))], 'mostaza', bisel=0.06)
    # la plancha de choque: una cuña de acero con sus franjas
    t.bloque([(-9.2, 0.7, 13.2), (9.2, 0.7, 13.2), (-9.2, 5.0, 13.0), (9.2, 5.0, 13.0), (-7.0, 0.9, 15.2), (7.0, 0.9, 15.2), (-7.6, 4.2, 14.4), (7.6, 4.2, 14.4)], 'nervio', bisel=0.14)
    for i in range(5):
        x = -5.6 + i * 2.8
        t.bloque([(x - 0.75, 1.2, 15.18), (x + 0.55, 1.2, 15.18), (x + 0.05, 3.9, 14.62), (x + 1.35, 3.9, 14.62), (x - 0.75, 1.2, 14.9), (x + 0.55, 1.2, 14.9), (x + 0.05, 3.9, 14.3), (x + 1.35, 3.9, 14.3)], 'mostaza', bisel=0.03)
    for x in (-8.0, 8.0):                          # los faros
        with t.con(mover=(x, 5.5, 13.3), girar=(90, 0, 0)):
            t.torno([(0, -0.8), (0.95, -0.8), (1.15, 0.2), (1.15, 0.5), (0.9, 0.55), (0, 0.55)], 10, 'chasis', bisel=0.05)
            t.torno([(0, 0.4), (0.86, 0.45), (0.7, 0.72), (0, 0.82)], 10, 'faro', bisel=0.04)
    # la baranda: postes y dos barras; el frente queda abierto
    for x in (-9.2, 9.2):
        for z in (-13.6, -6.8, 0.0, 6.8, 12.2):
            caja(t, x - 0.26, 4.0, z - 0.26, x + 0.26, 7.3, z + 0.26, 'baranda', bisel=0.06)
        barra(t, (x, 7.3, -13.8), (x, 7.3, 12.4), 0.34, 'baranda')
        barra(t, (x, 5.8, -13.6), (x, 5.8, 12.2), 0.2, 'nervio')
    for y, r, m in ((7.3, 0.34, 'baranda'), (5.8, 0.2, 'nervio')):
        barra(t, (-9.2, y, -13.7), (9.2, y, -13.7), r, m)
    # el puesto de quien maneja: un tablero bajo, adelante a babor
    t.bloque([(1.6, 4.1, 12.9), (7.4, 4.1, 12.9), (1.9, 4.1, 14.0), (7.1, 4.1, 14.0), (1.9, 7.2, 13.5), (7.1, 7.2, 13.5), (2.1, 6.8, 14.1), (6.9, 6.8, 14.1), (1.7, 6.2, 12.7), (7.3, 6.2, 12.7)], 'chasis', bisel=0.1)
    t.bloque([(2.4, 6.35, 12.72), (6.6, 6.35, 12.72), (2.5, 7.1, 13.36), (6.5, 7.1, 13.36), (2.4, 6.2, 12.9), (6.6, 6.2, 12.9), (2.5, 6.95, 13.5), (6.5, 6.95, 13.5)], 'luz', bisel=0.03)
    # la batería, atrás, por debajo de la cubierta
    caja(t, -5.6, 1.8, -14.9, 5.6, 3.7, -13.0, 'baranda', bisel=0.12)
    for i in range(4):
        caja(t, -4.4 + i * 2.4, 2.4, -15.06, -3.0 + i * 2.4, 3.1, -14.8, 'luz', bisel=0.03)


# ---------- la antesala ----------

FUSTE = 3.5


def octogono(r, y, giro=0.5):
    return [(math.sin((i + giro) / 8 * TAU) * r, y, math.cos((i + giro) / 8 * TAU) * r) for i in range(8)]


def pie_de_columna(t):
    caja(t, -4.9, 0, -4.9, 4.9, 1.5, 4.9, 'corte', bisel=0.18)
    caja(t, -4.5, 1.4, -4.5, 4.5, 2.6, 4.5, 'mostaza', bisel=0.14)
    for lado in range(4):                          # las franjas negras del zócalo
        with t.con(girar=(0, lado * 90, 0)):
            for i in range(4):
                x = -3.7 + i * 2.1
                t.bloque([(x, 1.5, 4.56), (x + 0.95, 1.5, 4.56), (x + 0.6, 2.5, 4.56), (x + 1.55, 2.5, 4.56), (x, 1.5, 4.3), (x + 0.95, 1.5, 4.3), (x + 0.6, 2.5, 4.3), (x + 1.55, 2.5, 4.3)], 'corte', bisel=0.02)
    t.torno([(4.3, 2.5), (4.3, 3.1), (3.9, 3.6), (0, 3.6)], 8, 'nervio', fase=22.5, bisel=0.1)


def columna(t):
    """Una columna del casco: aguanta la cubierta de arriba, que no se dibuja; por eso va
    cortada, como los mamparos."""
    pie_de_columna(t)
    t.tramo([octogono(FUSTE, 3.4), octogono(FUSTE, 17.6)], 'fuste', bisel=0.14)
    for i in range(4):                             # los nervios
        with t.con(girar=(0, i * 90, 0)):
            caja(t, -0.85, 3.4, FUSTE * 0.82, 0.85, 17.6, FUSTE * 0.92 + 0.62, 'nervio', bisel=0.1)
            caja(t, -0.4, 5.4, FUSTE * 0.92 + 0.5, 0.4, 7.6, FUSTE * 0.92 + 0.76, 'faro', bisel=0.05)
    for y in (4.4, 9.4, 14.6):
        t.torno([(FUSTE * 1.0, y - 0.45), (FUSTE * 1.13, y - 0.3), (FUSTE * 1.13, y + 0.3), (FUSTE * 1.0, y + 0.45)], 8, 'nervio', fase=22.5, bisel=0.06)
    t.torno([(FUSTE * 1.0, 16.6), (4.5, 17.6), (4.7, 18.4), (4.7, 19.0), (0, 19.0)], 8, 'nervio', fase=22.5, bisel=0.12)
    t.torno([(0, 18.9), (3.9, 18.95), (3.7, 19.12), (0, 19.12)], 8, 'corte', fase=22.5, bisel=0.04)


def columna_rota(t):
    """Lo que queda después de un golpe: el pie, el fuste quebrado a media altura con la
    armadura torcida a la vista, y el resto tumbado contra él."""
    r = azar('columnaRota')
    pie_de_columna(t)
    alto = [6.6, 5.2, 4.6, 5.4, 7.4, 8.6, 9.2, 8.0]
    ext = octogono(FUSTE, 0)
    t.tramo([octogono(FUSTE, 3.4), [(x, alto[i], z) for i, (x, _, z) in enumerate(ext)]], 'fuste', bisel=0.1)
    inn = octogono(FUSTE * 0.72, 0)
    t.tramo([octogono(FUSTE * 0.72, 3.4), [(x, alto[i] + 0.5 + r.random() * 0.5, z) for i, (x, _, z) in enumerate(inn)]], 'hormigon', bisel=0.12)
    for i, (dx, dz, h) in enumerate(((0.9, 1.6, 2.4), (-1.5, 0.6, 3.0), (1.5, -1.2, 2.0), (-0.6, -1.9, 2.6))):       # la armadura
        y0 = 6.2 + (i % 2) * 1.6
        barra(t, (dx, 4.0, dz), (dx * 1.1, y0 + 1.6, dz * 1.1), 0.17, 'cable', n=5, bisel=0.02)
        barra(t, (dx * 1.1, y0 + 1.5, dz * 1.1), (dx * 1.1 + r.uniform(-1.3, 1.3), y0 + 1.5 + h * 0.7, dz * 1.1 + r.uniform(-1.3, 1.3)), 0.15, 'cable', n=5, bisel=0.02)
    # el tramo caído, recostado contra el pie
    with t.con(mover=(3.7, 2.6, 2.6), girar=(74, 38, 0)):
        t.tramo([octogono(FUSTE * 0.78, -4.2), octogono(FUSTE * 0.78, 3.2)], 'fuste', bisel=0.12)
        t.tramo([octogono(FUSTE * 0.6, 3.1), octogono(FUSTE * 0.5, 4.0)], 'hormigon', bisel=0.14)
        t.torno([(FUSTE * 0.78, -1.4), (FUSTE * 0.9, -1.2), (FUSTE * 0.9, -0.6), (FUSTE * 0.78, -0.4)], 8, 'nervio', fase=22.5, bisel=0.05)
    for i in range(9):
        g = i / 9 * TAU + r.uniform(-0.2, 0.2)
        d = r.uniform(4.6, 6.4)
        k = r.uniform(0.6, 1.3)
        trozo(t, r, (math.sin(g) * d, 0, math.cos(g) * d), k, r.choice(['hormigon', 'hormigon', 'fuste', 'nervio']))


def trozo(t, r, donde, k, mat):
    """Un pedazo de lo que sea, apoyado en el piso."""
    pts = []
    for i in range(7):
        a = i / 7 * TAU + r.uniform(-0.3, 0.3)
        pts.append((donde[0] + math.cos(a) * k * r.uniform(0.8, 1.15), donde[1] + (0 if i % 2 else 0.1), donde[2] + math.sin(a) * k * r.uniform(0.7, 1.05)))
        pts.append((donde[0] + math.cos(a) * k * r.uniform(0.5, 0.85), donde[1] + k * r.uniform(0.7, 1.15), donde[2] + math.sin(a) * k * r.uniform(0.5, 0.8)))
    t.bloque(pts, mat, bisel=0.06)


def plancha(t, donde, giro, w, h, mat, dorso=None):
    """Una chapa del casco, doblada."""
    with t.con(mover=donde, girar=giro):
        t.bloque([(-w, 0, -h), (w * 0.9, 0, -h * 0.94), (-w * 0.86, 0, h), (w, 0, h * 0.8), (-w, 0.4, -h), (w * 0.9, 0.4, -h * 0.94), (-w * 0.86, 0.4, h), (w, 0.4, h * 0.8)], mat, bisel=0.06)
        if dorso:
            t.bloque([(-w * 0.8, -0.36, -h * 0.8), (w * 0.72, -0.36, -h * 0.78), (-w * 0.7, -0.36, h * 0.78), (w * 0.8, -0.36, h * 0.62), (-w * 0.8, 0.05, -h * 0.8), (w * 0.72, 0.05, -h * 0.78), (-w * 0.7, 0.05, h * 0.78), (w * 0.8, 0.05, h * 0.62)], dorso, bisel=0.05)


def escombro(t):
    """Lo que el perforador arranca y deja en el camino: chapas del casco, una viga, aislante."""
    r = azar('escombro')
    for i in range(8):
        g = i / 8 * TAU
        trozo(t, r, (math.sin(g) * 3.0, 0, math.cos(g) * 2.9), r.uniform(1.2, 1.9), r.choice(['tiznada', 'chapaOsc', 'aislante', 'tiznada']))
    trozo(t, r, (0.2, 0, 0.1), 3.0, 'tiznada')
    trozo(t, r, (-1.3, 1.6, -0.9), 1.9, 'aislante')
    plancha(t, (1.2, 3.1, 0.9), (24, 32, -16), 2.9, 2.2, 'chapa', 'aislante')
    plancha(t, (-2.3, 2.5, 1.7), (-20, -40, 34), 2.0, 1.8, 'chapaOsc', 'aislante')
    plancha(t, (-0.6, 4.4, -1.3), (-32, 14, 12), 2.2, 1.6, 'chapa', 'tiznada')
    # la viga, en doble T, cruzada encima
    with t.con(mover=(0.3, 3.3, -0.3), girar=(0, 22, 13)):
        caja(t, -4.5, -0.14, -0.62, 4.5, 0.14, 0.62, 'nervio', bisel=0.05)
        caja(t, -4.5, 0.1, -0.13, 4.5, 1.2, 0.13, 'nervio', bisel=0.04)
        caja(t, -4.5, 1.16, -0.62, 4.2, 1.44, 0.62, 'nervio', bisel=0.05)
    for a, b, c in (((-2.8, 1.0, 2.6), (-4.0, 2.2, 3.4), (-4.4, 0.4, 4.2)), ((2.8, 2.6, -2.6), (4.1, 3.0, -3.4), (4.3, 0.4, -4.1))):
        barra(t, a, b, 0.16, 'cable', n=5, bisel=0.02)
        barra(t, b, c, 0.16, 'cable', n=5, bisel=0.02)


# ---------- la puerta de la bodega ----------

ALTO_PUERTA = 16.4


def puerta(t, golpes=0.0):
    """Dos hojas pesadas de tres casillas de ancho en total, con la cerradura al medio. Mira
    hacia +z. golpes: cuánto cedió, de 0 a 1."""
    A = ALTO_PUERTA
    r = azar('puerta')
    for x in (-1, 1):
        caja(t, min(x * 13.2, x * 15), 0, -2.0, max(x * 13.2, x * 15), A - 0.8, 3.8, 'nervio', bisel=0.16)
        for i in range(3):
            caja(t, x * 14.1 - 0.35, 3.4 + i * 4.4, 3.7, x * 14.1 + 0.35, 5.6 + i * 4.4, 3.98, 'alarma' if golpes else 'faro', bisel=0.05)
    caja(t, -15, A - 0.9, -2.0, 15, A + 1.2, 3.4, 'nervio', bisel=0.16)

    def cede(x, y):                                # cuánto se hundió la chapa en ese punto
        if not golpes:
            return 0.0
        d = 0.0
        for cx, cy, rr, h in ((-2.6, 7.4, 5.2, 3.0), (4.2, 8.8, 4.4, 2.4), (0.6, 3.6, 3.6, 1.5), (-8.0, 10.6, 3.4, 1.2), (8.8, 5.0, 3.2, 1.0)):
            q = math.hypot(x - cx, y - cy) / rr
            d += h * max(0.0, 1 - q * q) ** 1.6
        return d * golpes
    nx, ny = 14, 16
    for lado in (-1, 1):
        abre = 0.75 * golpes                       # las hojas se separaron
        x0, x1 = 0.18 + abre, 13.3
        G = []
        for j in range(ny + 1):
            y = 0.3 + (A - 0.9) * j / ny
            G.append([(lado * (x0 + (x1 - x0) * i / nx + (0.35 * golpes * math.sin(j * 1.9) if i == 0 else 0)), y, 1.4 - cede(lado * (x0 + (x1 - x0) * i / nx), y) + (r.uniform(-0.12, 0.12) if golpes else 0)) for i in range(nx + 1)])
        t.malla(G, 'hoja', cerrada=False, grosor=1.6, ref=(lado * 6.5, A / 2, -30), bisel=0.0)
        # refuerzos: tres travesaños y un marco por hoja
        for y in (4.6, 9.0, 13.0):
            for k in range(6):
                xa, xb = x0 + 0.9 + (x1 - x0 - 1.6) * k / 6, x0 + 0.9 + (x1 - x0 - 1.6) * (k + 1) / 6
                za, zb = 1.5 - cede(lado * xa, y), 1.5 - cede(lado * xb, y)
                t.bloque([(lado * xa, y - 0.62, za - 0.5), (lado * xb, y - 0.62, zb - 0.5), (lado * xa, y + 0.62, za - 0.5), (lado * xb, y + 0.62, zb - 0.5), (lado * xa, y - 0.45, za + 0.6), (lado * xb, y - 0.45, zb + 0.6), (lado * xa, y + 0.45, za + 0.6), (lado * xb, y + 0.45, zb + 0.6)], 'hojaOsc', bisel=0.04)
        # la franja de advertencia, al pie
        for k in range(6):
            xa = x0 + 0.8 + k * (x1 - x0 - 1.4) / 6
            w = (x1 - x0 - 1.4) / 12
            z = lambda q, y: 1.62 - cede(lado * q, y)
            q0, q1, s = xa, xa + w, w * 0.9
            t.bloque([(lado * q0, 0.9, z(q0, 0.9)), (lado * q1, 0.9, z(q1, 0.9)), (lado * (q0 + s), 3.1, z(q0 + s, 3.1)), (lado * (q1 + s), 3.1, z(q1 + s, 3.1)),
                      (lado * q0, 0.9, z(q0, 0.9) - 0.4), (lado * q1, 0.9, z(q1, 0.9) - 0.4), (lado * (q0 + s), 3.1, z(q0 + s, 3.1) - 0.4), (lado * (q1 + s), 3.1, z(q1 + s, 3.1) - 0.4)], 'mostaza', bisel=0.02)
    # la cerradura: un disco sobre la junta, con su luz
    with t.con(mover=(0.0, 9.0, 1.9 - cede(0, 9.0) * 0.8), girar=(90 + 9 * golpes, 0, 7 * golpes)):
        t.torno([(3.5, -0.6), (3.5, 0.5), (3.1, 0.95), (0, 0.95)], 12, 'nervio', bisel=0.1)
        t.torno([(2.5, 0.7), (2.5, 1.2), (2.05, 1.2), (2.05, 0.7)], 12, 'alarma', bisel=0.04)
        t.torno([(1.6, 0.7), (1.6, 1.5), (1.2, 1.75), (0, 1.75)], 6, 'corte', bisel=0.08)
        for i in range(6):
            with t.con(girar=(0, i * 60, 0)):
                caja(t, -0.35, 0.8, 2.7, 0.35, 1.3, 3.3, 'baranda', bisel=0.05)
    # el lector de la tarjeta, en el marco de la derecha
    caja(t, 13.4, 6.0, 3.7, 14.8, 8.6, 4.5, 'corte', bisel=0.08)
    caja(t, 13.65, 7.3, 4.4, 14.55, 8.3, 4.62, 'alarma' if golpes else 'luz', bisel=0.03)


def puerta_vencida(t):
    """La misma puerta, atravesada: el marco reventado, las hojas rajadas por el medio y dobladas
    hacia adentro (-z) alrededor del cuerpo que pasó, y la cerradura tirada en el piso."""
    A = ALTO_PUERTA
    r = azar('vencida')
    eje, R = 10.7, 13.3                            # por dónde pasó el perforador, y lo que ocupa
    for x in (-1, 1):                              # las jambas, vencidas hacia adentro
        y0 = [0, 3.6, 7.4, 11.2, A + 0.6]
        for i in range(4):
            a, b = y0[i], y0[i + 1]
            da, db = 0.014 * a * a * 0.5, 0.014 * b * b * 0.5
            t.bloque([(x * (13.3 + da * 0.5), a, -2.0 - da), (x * (15.2 + da * 0.3), a, -2.0 - da), (x * (13.3 + db * 0.5), b, -2.0 - db), (x * (15.2 + db * 0.3), b, -2.0 - db),
                      (x * (13.3 + da * 0.5), a, 3.8 - da), (x * (15.2 + da * 0.3), a, 3.8 - da), (x * (13.3 + db * 0.5), b, 3.8 - db), (x * (15.2 + db * 0.3), b, 3.8 - db)], 'nervio', bisel=0.14)
        for i in range(2):
            caja(t, x * 14.3 - 0.35, 3.4 + i * 4.4, 3.5 - 0.2 * i, x * 14.3 + 0.35, 5.6 + i * 4.4, 3.95 - 0.2 * i, 'alarma', bisel=0.05)
        # el dintel, partido: cada punta quedó levantada por donde pasó el lomo
        tramos = 4 if x < 0 else 3
        pts = []
        for i in range(tramos + 1):
            a = math.radians(24 + (58 if x < 0 else 44) * i / tramos)
            pts.append((x * (R + 1.0) * math.cos(a) * 1.02, eje + (R + 1.0) * math.sin(a), -0.9 * i))
        for i in range(tramos):
            (xa, ya, za), (xb, yb, zb) = pts[i], pts[i + 1]
            g = 1.9 - 0.12 * i
            h = 1.9 - 0.12 * (i + 1)
            na, nb = Vector((xa, ya - eje, 0)).normalized(), Vector((xb, yb - eje, 0)).normalized()
            t.bloque([(xa, ya, za - 2.4), (xa + na.x * g, ya + na.y * g, za - 2.4), (xb, yb, zb - 2.4), (xb + nb.x * h, yb + nb.y * h, zb - 2.4),
                      (xa, ya, za + 2.6), (xa + na.x * g, ya + na.y * g, za + 2.6), (xb, yb, zb + 2.6), (xb + nb.x * h, yb + nb.y * h, zb + 2.6)], 'nervio', bisel=0.14)
        # la hoja: arranca de la jamba, dobla y sigue el cuerpo hacia adentro; el borde, rasgado
        nx, ny = 9, 13
        hondo = [9.8 + 1.5 * math.sin(j * 1.05 + x) + r.uniform(-0.45, 0.45) for j in range(ny + 1)]
        def punto(i, j, sale=0.0):
            y = 0.3 + (A - 0.6) * j / ny
            q = i / nx
            pared = math.sqrt(max(0.0, R * R - (y - eje) ** 2))         # hasta dónde llega el cuerpo a esa altura
            dobla = min(1.0, q * 2.6)
            fx = 13.4 + (min(13.6, pared + 0.5) - 13.4) * (1 - (1 - dobla) ** 2)
            z = 1.2 - hondo[j] * max(0.0, q - 0.06) ** 1.15
            return (x * (fx + 0.5 * math.sin(j * 0.9) * q - sale), y + 0.35 * math.sin(j * 2.1) * q, z)
        G = [[punto(i, j) for i in range(nx + 1)] for j in range(ny + 1)]
        t.malla(G, 'hoja', cerrada=False, grosor=1.1, ref=(x * 40, A / 2, -6), bisel=0.0)
        for j in (3, 7, 11):                       # los travesaños, doblados con ella
            for i in range(0, 6):
                a0, a1 = punto(i, j, 0.75), punto(i + 1, j, 0.75)
                b0, b1 = punto(i, j, -0.1), punto(i + 1, j, -0.1)
                t.bloque([(b0[0], b0[1] - 0.6, b0[2]), (b1[0], b1[1] - 0.6, b1[2]), (b0[0], b0[1] + 0.6, b0[2]), (b1[0], b1[1] + 0.6, b1[2]),
                          (a0[0], a0[1] - 0.45, a0[2]), (a1[0], a1[1] - 0.45, a1[2]), (a0[0], a0[1] + 0.45, a0[2]), (a1[0], a1[1] + 0.45, a1[2])], 'hojaOsc', bisel=0.04)
    # el umbral, con la franja de advertencia raspada
    caja(t, -13.3, 0, -1.8, 13.3, 0.5, 2.8, 'nervio', bisel=0.1)
    # la cerradura y un pedazo de hoja, tirados del lado de la sala
    with t.con(mover=(11.2, 0.75, 10.4), girar=(6, 24, 4)):
        t.torno([(3.5, -0.6), (3.5, 0.5), (3.1, 0.95), (0, 0.95)], 12, 'nervio', bisel=0.1)
        t.torno([(2.5, 0.7), (2.5, 1.2), (2.05, 1.2), (2.05, 0.7)], 12, 'corte', bisel=0.04)
        t.torno([(1.6, 0.7), (1.6, 1.5), (1.2, 1.75), (0, 1.75)], 6, 'corte', bisel=0.08)
    with t.con(mover=(-11.6, 0.5, 9.2), girar=(4, -18, 3)):
        t.malla([[(-3.2, 0, -2.4), (0, 0.5, -2.8), (3.0, 0.2, -2.0)], [(-3.8, 0.4, 0), (0, 1.0, 0.2), (3.6, 0.5, 0.3)], [(-2.4, 0.1, 2.6), (0.4, 0.6, 3.0), (2.8, 0.0, 2.2)]], 'hoja', cerrada=False, grosor=0.9, ref=(0, -20, 0), bisel=0.0)


# ---------- la espuma ----------

def masa(t, bolas, mat, fino=0.42, alisa=9, queda=0.5):
    """Una sola masa blanda a partir de varias bolas [(x, y, z, rx, ry, rz)]: se funden entre
    sí, se alisan y se les quita lo que sobra de malla."""
    import bpy
    bm = bmesh.new()
    for x, y, z, rx, ry, rz in bolas:
        r = bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
        for v in r['verts']:
            v.co = t.P((x + v.co.x * rx, y + v.co.z * ry, z + v.co.y * rz))
    me = bpy.data.meshes.new(mat)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(mat, me)
    t.sc.collection.objects.link(ob)
    me.materials.append(t.mat(mat))
    m = ob.modifiers.new('funde', 'REMESH')
    m.mode, m.voxel_size, m.use_smooth_shade = 'VOXEL', fino, True
    m = ob.modifiers.new('alisa', 'SMOOTH')
    m.factor, m.iterations = 0.6, alisa
    m = ob.modifiers.new('poda', 'DECIMATE')
    m.ratio = queda
    t.objs.append(ob)
    return ob


def espuma(t):
    """Una casilla de pared de espuma ya fraguada: una masa de goma que se estiró al echarla,
    con el pie desparramado, dos o tres lomos y los hilos que quedaron tirantes entre ellos."""
    r = azar('espuma')
    pie = [(0, 0.5, 0, 4.9, 1.5, 4.7)]
    for i in range(7):
        g = i / 7 * TAU + 0.3
        pie.append((math.sin(g) * 3.7, 0.7, math.cos(g) * 3.6, r.uniform(1.3, 1.9), r.uniform(1.0, 1.5), r.uniform(1.3, 1.9)))
    lomos = [(-2.4, 2.8, 0.4, 2.2, 3.4, 2.5), (0.5, 3.4, -0.6, 2.5, 4.3, 2.6), (2.7, 2.6, 0.7, 2.0, 3.0, 2.3), (0.2, 2.4, 2.3, 2.3, 2.4, 1.9), (-0.8, 2.2, -2.6, 2.2, 2.2, 1.8),
             (0.8, 7.0, -0.5, 1.45, 1.7, 1.5), (-2.3, 5.6, 0.5, 1.3, 1.5, 1.4), (2.9, 4.9, 0.6, 1.15, 1.4, 1.3)]
    masa(t, pie + lomos, 'chicle')
    for a, b in (((0.6, 7.6, -0.3), (-2.2, 6.3, 0.5)), ((0.9, 7.2, -0.6), (3.0, 5.6, 0.6)), ((-2.6, 5.2, 0.9), (-0.2, 3.6, 3.2)), ((3.0, 4.8, 0.9), (0.8, 3.4, 3.3))):
        medio = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 0.7, (a[2] + b[2]) / 2)      # los hilos, vencidos por su peso
        for p, q in ((a, medio), (medio, b)):
            barra(t, p, q, 0.24, 'chicleClaro', n=6, bisel=0.05)
    for x, y, z, k in ((-3.9, 0.5, 3.6, 0.6), (4.2, 0.4, -3.4, 0.55), (4.3, 0.5, 3.2, 0.5), (-4.2, 0.4, -3.2, 0.5)):
        masa(t, [(x, y, z, k * 1.2, k * 0.7, k)], 'chicleOsc', fino=0.25, alisa=2, queda=0.25)


# ---------- el perforador mayor ----------

def cola_mayor(t):
    """El último tramo: se afina hasta dos garfios. Va detrás del último anillo; mira hacia +z,
    así que termina en -z."""
    with t.con(girar=(90, 0, 0)):
        t.torno([(0, -21), (RADIO * 0.16, -20), (RADIO * 0.36, -14), (RADIO * 0.6, -8), (RADIO * 0.82, -2.4), (RADIO * 0.92, 1.6), (RADIO * 0.8, 4.6), (RADIO * 0.4, 5.2)], 14, 'quitina', bisel=0.22)
        for y, k in ((-13.4, 0.42), (-7.4, 0.66), (-1.6, 0.88)):
            t.torno([(RADIO * (k - 0.03), y - 1.5), (RADIO * (k + 0.05), y - 0.7), (RADIO * (k + 0.07), y + 0.5), (RADIO * (k - 0.02), y + 1.3)], 14, 'placa', bisel=0.1)
            t.torno([(RADIO * k, y - 1.9), (RADIO * (k + 0.035), y - 1.6), (RADIO * k, y - 1.3)], 14, 'filo', bisel=0.05)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            F.pua(t, (1.6, 0.4, -18.2), (6.4, 4.6, -29.0), 2.1, 'placa', n=5, bisel=0.12)
            F.pua(t, (2.0, 0.4, -19.6), (6.7, 4.9, -29.8), 0.8, 'filo', n=4, bisel=0.05)
            for z, k in ((-3.5, 0.9), (-9.5, 0.66)):
                F.gajo(t, (RADIO * k * 0.8, -3.0, z), (RADIO * k * 1.22, -4.0, z + 1.6), 1.6, 1.2, 'quitina', n=6, bisel=0.12)
                F.pua(t, (RADIO * k * 1.18, -3.6, z + 1.4), (RADIO * k * 1.3, -8.4, z + 3.6), 1.2, 'filo', n=4, bisel=0.06)
    for i, (z, h) in enumerate(((-1.0, 5.0), (-7.0, 4.2), (-12.8, 3.2))):       # la cresta
        k = (0.92, 0.68, 0.42)[i]
        F.pua(t, (0, RADIO * k, z), (0, RADIO * k + h, z - 4.0), 1.4, 'quitina', n=4, bisel=0.1)


def mayor_abierto(t):
    """La misma cabeza, aturdida: el taladro se le abrió en flor y queda la garganta a la
    vista. Es el único lugar por donde se lo puede lastimar."""
    R = RADIO
    with t.con(girar=(90, 0, 0)):
        t.torno([(R * 0.96, -9.5), (R, -6), (R * 0.98, -2), (R * 0.92, 1.4), (R * 0.84, 3.4), (R * 0.74, 3.6)], 16, 'quitina', bisel=0.25)
        t.torno([(R * 0.9, 0.6), (R * 0.98, 1.3), (R * 0.88, 3.6), (R * 0.78, 4.1)], 16, 'filo', bisel=0.1)
        # la garganta: un embudo de carne, en tres pliegues, con la brasa al fondo
        t.torno([(0, -5.6), (R * 0.2, -5.2), (R * 0.3, -3.4), (R * 0.46, -2.6), (R * 0.5, -0.8), (R * 0.64, 0.2), (R * 0.67, 2.2), (R * 0.76, 3.7), (R * 0.82, 3.2), (R * 0.82, -7), (0, -7)], 16, 'carne', bisel=0.12)
        for y, k in ((-2.9, 0.4), (-0.4, 0.58), (2.5, 0.72)):
            t.torno([(R * k, y - 0.5), (R * (k - 0.035), y), (R * k, y + 0.5), (R * (k + 0.05), y)], 16, 'carneOsc', bisel=0.06)
        t.torno([(0, -5.4), (R * 0.2, -5.0), (R * 0.19, -3.6), (R * 0.1, -2.6), (0, -2.3)], 10, 'ambar', liso=True)
        for n, y, k, h in ((12, 1.0, 0.62, 3.0), (9, -1.6, 0.45, 2.4)):          # las dos coronas de dientes
            for i in range(n):
                g = (i + 0.5) / n * TAU
                F.pua(t, (math.sin(g) * R * k, y, math.cos(g) * R * k), (math.sin(g) * R * (k - 0.2), y + h * 0.7, math.cos(g) * R * (k - 0.2)), 0.72, 'filo', n=4, bisel=0.05)
        for i in range(6):                         # las seis mandíbulas, abiertas hacia afuera
            grande = i % 2 == 0
            k = 1.0 if grande else 0.72
            b = R * 0.86
            # se apoya en el piso: la de abajo queda tendida hacia adelante, como una lengua, y
            # las dos de los costados de abajo apenas se abren; las de arriba, en abanico
            abre = {0: 8, 1: 34, 5: 34, 2: 58, 4: 58, 3: 66}[i]
            with t.con(girar=(0, i * 60, 0)):
                with t.con(mover=(0, 1.6, b), girar=(abre, 0, 0)):
                    q = lambda x, y, z: (x, y, z)
                    t.bloque([q(-4.6 * k, -0.4, -0.2), q(4.6 * k, -0.4, -0.2), q(-3.8 * k, 0.6, 2.2), q(3.8 * k, 0.6, 2.2), q(0, 0.2, 3.2),
                              q(-3.6 * k, 8.6 * k, -1.6), q(3.6 * k, 8.6 * k, -1.6), q(0, 8.6 * k, 1.6 * k),
                              q(-1.7 * k, 15.4 * k, -4.4 * k), q(1.7 * k, 15.4 * k, -4.4 * k), q(0, 15.4 * k, -2.6 * k), q(0.4, 20.0 * k, -7.4 * k)], 'placa' if grande else 'quitina', bisel=0.22)
                    t.bloque([q(-0.7, 1.2, 2.6), q(0.7, 1.2, 2.6), q(0, 1.6, 4.0), q(-0.4, 8.8 * k, 1.1 * k), q(1.0, 8.8 * k, 1.1 * k), q(0.4, 8.8 * k, 2.4 * k),
                              q(0.0, 15.4 * k, -3.0 * k), q(0.9, 15.4 * k, -3.0 * k), q(0.4, 21.4 * k, -7.9 * k)], 'filo', bisel=0.06)
                    # la cara de adentro, blanda
                    t.bloque([q(-3.0 * k, 0.6, -0.7), q(3.0 * k, 0.6, -0.7), q(-2.6 * k, 7.6 * k, -2.0), q(2.6 * k, 7.6 * k, -2.0), q(-1.0 * k, 12.6 * k, -3.9 * k), q(1.0 * k, 12.6 * k, -3.9 * k), q(0, 6.0 * k, 0)], 'carne', bisel=0.15)
        for i in range(6):                         # los racimos de puntos, apagados a medias
            with t.con(girar=(0, i * 60 + 30, 0)):
                for dx, y, r in ((0, 1.4, 1.0), (1.9, 0.2, 0.68), (-1.9, 0.2, 0.68)):
                    with t.con(mover=(dx, y, R * 0.96), girar=(58, 0, 0)):
                        t.torno([(r * 1.3, -0.4), (r * 1.3, 0.2), (r, 0.4)], 8, 'filo')
                        t.torno([(r, -0.3), (r, 0.45), (r * 0.6, 0.8), (0, 0.9)], 8, 'ambar', bisel=0.05)
    placas_del_lomo(t, -8.5, 7.5, 1.06)


# ---------- cada cosa ----------

# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
GARGANTA = {
    'carro': (carro, 512, (0, 3.5, 0), 130),
    'columna': (columna, 512, (0, 9, 0), 86), 'columnaRota': (columna_rota, 512, (0, 5, 0), 62),
    'escombro': (escombro, 256, (0, 3, 0), 46),
    'puerta': (lambda t: puerta(t, 0.0), 512, (0, 8, 0), 120), 'puertaRota': (lambda t: puerta(t, 1.0), 512, (0, 8, 0), 120),
    'puertaVencida': (puerta_vencida, 512, (0, 8, 0), 140),
    'espuma': (espuma, 256, (0, 4, 0), 44),
    'colaMayor': (cola_mayor, 512, (0, 0, -10), 130), 'mayorAbierto': (mayor_abierto, 512, (0, 0, 4), 170),
}


def construir(look):
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **PINTURAS)))
    t.poda_exacta = True
    if look in ('colaMayor', 'mayorAbierto'):
        t.suelo = BAJO_EL_EJE
    GARGANTA[look][0](t)
    return t


def hacer(look):
    _, tam, centro, dist = GARGANTA[look]
    t = construir(look)
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=10, tam=(420, 420)) if '--borrador' in sys.argv else dict(tam=(640, 640))
        t.foto(os.path.join(carpeta, look + '.png'), giro=-32, cabeceo=38, dist=dist, centro=centro, **b)
        return
    tmp = tempfile.mkdtemp()
    textura = t.hornear(os.path.join(tmp, look + '.png'), tam=tam, muestras=32)
    print('garganta:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/garganta.py'), flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in GARGANTA]
    if '--lista' in sys.argv or not looks:
        print(' '.join(GARGANTA))
    for look in looks:
        hacer(look)
