"""Lo que va de bulto en la cubierta helada («Todos arriba»): la carga, el hielo que envuelve a los
bichos, el montacargas con su mando, el control de la calefacción y la carga que lanza Amparo. Las cunas están en capsulas.py. La escarcha que las cubre no va tallada: la pone el sombreador
(pieza_fria.gdshader), que la junta en lo que mira para arriba.

Las medidas van en décimas de casilla, con el piso en y = 0. Todo mira hacia +z.

    python3 tools/tallas/helada.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/helada.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/helada.py --lista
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
from garganta import barra, caja  # noqa: E402

TAU = math.tau

PINTURAS = {
    'cajon': L('#5d6673', rugoso=0.6), 'cajonB': L('#7c5a45', rugoso=0.65), 'cajonC': L('#4e6470', rugoso=0.6), 'canto': L('#343b46', rugoso=0.5),
    'fleje': L('#20252d', rugoso=0.5), 'herraje': L('#a9b3be', rugoso=0.35), 'marca': L('#d9824a', rugoso=0.5), 'rotulo': L('#c9d2da', rugoso=0.5),
    'lona': L('#6f7b70', rugoso=0.8),
    'cristal': L('#bfe3f2', rugoso=0.2), 
    'viga': L('#59636f', rugoso=0.5), 'chapa': L('#454e5a', rugoso=0.55), 'aviso': L('#c1912c', rugoso=0.55), 'cable': L('#14181e', rugoso=0.6), 'motor': L('#8a5a35', rugoso=0.55),
    'masilla': L('#b9ab86', rugoso=0.75), 'cinta': L('#3a3f35', rugoso=0.6), 'detonador': L('#262c35', rugoso=0.45), 'testigo': L('#ff6b45', rugoso=0.3),
}


def azar(look):
    return random.Random(look + '-helada')


def cajon(t, w, h, d, mat, y0=0.0, tapa=True):
    """Un cajón de carga: cuerpo, cantoneras, tapa, dos flejes y el pestillo."""
    a, b = w / 2, d / 2
    caja(t, -a, y0 + 0.5, -b, a, y0 + h - 0.7, b, mat, bisel=0.12)
    for x in (-1, 1):
        for z in (-1, 1):
            caja(t, x * a - 0.42, y0 + 0.1, z * b - 0.42, x * a + 0.42, y0 + h - 0.5, z * b + 0.42, 'canto', bisel=0.1)
    caja(t, -a - 0.12, y0, -b - 0.12, a + 0.12, y0 + 0.62, b + 0.12, 'canto', bisel=0.1)
    if tapa:
        caja(t, -a - 0.2, y0 + h - 0.95, -b - 0.2, a + 0.2, y0 + h, b + 0.2, 'canto', bisel=0.16)
        caja(t, -a + 0.7, y0 + h - 0.1, -b + 0.7, a - 0.7, y0 + h + 0.12, b - 0.7, mat, bisel=0.08)
    for x in (-0.24 * w, 0.24 * w):
        caja(t, x - 0.34, y0 + 0.2, -b - 0.26, x + 0.34, y0 + h + 0.2, b + 0.26, 'fleje', bisel=0.05)
    for z in (-1, 1):                               # los nervios de los costados y el pestillo
        for y in (0.36, 0.66):
            caja(t, -a + 0.5, y0 + h * y - 0.14, min(z * b, z * (b + 0.16)), a - 0.5, y0 + h * y + 0.14, max(z * b, z * (b + 0.16)), 'canto', bisel=0.03)
        caja(t, -0.62, y0 + h - 1.7, min(z * b, z * (b + 0.4)), 0.62, y0 + h - 0.5, max(z * b, z * (b + 0.4)), 'herraje', bisel=0.06)
        caja(t, -a + 0.9, y0 + 0.9, min(z * b, z * (b + 0.1)), -a + 2.3, y0 + 1.9, max(z * b, z * (b + 0.1)), 'marca', bisel=0.02)
        caja(t, a - 2.6, y0 + h * 0.44, min(z * b, z * (b + 0.1)), a - 1.0, y0 + h * 0.6, max(z * b, z * (b + 0.1)), 'rotulo', bisel=0.02)


def carga_a(t):
    """Dos cajones, uno sobre otro, el de arriba corrido."""
    cajon(t, 9.0, 5.6, 9.0, 'cajon')
    with t.con(mover=(0.35, 5.72, -0.3), girar=(0, 7, 0)):
        cajon(t, 7.6, 4.6, 7.4, 'cajonB')


def carga_b(t):
    """Un contenedor bajo y ancho, con dos bidones atados al costado."""
    with t.con(mover=(-1.25, 0, 0)):
        cajon(t, 6.4, 8.0, 9.0, 'cajonC')
    for z in (-2.35, 2.35):
        with t.con(mover=(4.05, 0, z)):
            t.torno([(0, 0), (1.75, 0), (1.85, 0.3), (1.85, 2.2), (1.98, 2.35), (1.85, 2.5), (1.85, 4.4), (1.98, 4.55), (1.85, 4.7), (1.85, 6.6), (1.7, 6.9), (0, 6.9)], 18, 'cajonB', bisel=0.05)
            t.torno([(0.5, 6.85), (0.5, 7.15), (0, 7.15)], 8, 'herraje', bisel=0.04)
    caja(t, 2.0, 5.2, -4.35, 6.05, 5.75, 4.35, 'fleje', bisel=0.06)


def carga_c(t):
    """Carga tapada con una lona, con los flejes marcándole los cajones de abajo."""
    caja(t, -4.9, 0, -4.9, 4.9, 0.9, 4.9, 'canto', bisel=0.14)
    n = 14
    anillos = []
    for y, k, onda in ((0.75, 4.75, 0.16), (2.4, 4.6, 0.1), (5.6, 4.45, 0.05), (7.0, 4.2, 0.04), (7.9, 3.1, 0.03), (8.15, 1.4, 0.0)):
        an = []
        for i in range(n * 4):
            g = i / (n * 4) * TAU
            c, s = math.cos(g), math.sin(g)
            q = (abs(c) ** 5 + abs(s) ** 5) ** (-1 / 5)
            m = k * q * (1 + onda * math.sin(i * 2.1))
            an.append((c * m, y + (0.35 * math.sin(g * 3 + 1) if y > 6 else 0), s * m))
        anillos.append(an)
    t.tramo(anillos, 'lona', bisel=0.02)
    for x in (-2.3, 2.1):
        for a, b in (((x, 0.7, 5.0), (x, 7.2, 4.4)), ((x, 7.2, 4.4), (x, 8.2, 2.4)), ((x, 8.2, 2.4), (x, 8.2, -2.4)), ((x, 8.2, -2.4), (x, 7.2, -4.4)), ((x, 7.2, -4.4), (x, 0.7, -5.0))):
            barra(t, a, b, 0.24, 'fleje', n=5, bisel=0.03)


# ---------- el hielo ----------

def hielo(t):
    """El bloque de hielo en el que quedó un bicho: una masa facetada, ancha abajo, que lo
    agarra hasta el lomo. Va traslúcida (hielo.gdshader); la textura casi no se usa."""
    r = azar('hielo')
    for x, z, giro, w, h, sale in ((0.2, 0.1, 10, 2.9, 7.2, 0.5), (-1.7, 0.9, 38, 1.9, 5.0, -0.9), (1.8, -0.7, -24, 2.0, 5.7, 1.0), (0.4, 2.0, 62, 1.7, 3.6, 0.3), (-0.8, -1.9, -50, 1.8, 4.3, -0.4)):
        n = 7
        with t.con(mover=(x, 0, z), girar=(0, giro, 0)):
            pts = []
            for y, k in ((0, 1.12), (h * 0.55, 1.0), (h * 0.86, 0.72), (h, 0.34)):
                for i in range(n):
                    g = i / n * TAU + 0.2 * (y > 0)
                    m = w * k * r.uniform(0.86, 1.1)
                    pts.append((math.cos(g) * m + sale * y / h, y + (r.uniform(-0.3, 0.3) if y else 0), math.sin(g) * m * 0.92))
            t.bloque(pts, 'cristal', bisel=0.1)
    for i in range(9):
        g = i / 9 * TAU
        m = r.uniform(3.0, 3.7)
        with t.con(mover=(math.cos(g) * m, 0, math.sin(g) * m), girar=(r.uniform(-14, 14), r.uniform(0, 90), r.uniform(-14, 14))):
            k = r.uniform(0.7, 1.3)
            t.bloque([(math.cos(j / 5 * TAU) * k, 0, math.sin(j / 5 * TAU) * k) for j in range(5)] + [(math.cos(j / 5 * TAU + 0.4) * k * 0.5, k * r.uniform(0.9, 1.4), math.sin(j / 5 * TAU + 0.4) * k * 0.5) for j in range(5)], 'cristal', bisel=0.05)


# ---------- el montacargas ----------

def doble_t(t, x, z, y0, y1, mat='viga'):
    """Una guía: un perfil doble T parado."""
    caja(t, x - 0.75, y0, z - 0.8, x + 0.75, y1, z - 0.45, mat, bisel=0.05)
    caja(t, x - 0.75, y0, z + 0.45, x + 0.75, y1, z + 0.8, mat, bisel=0.05)
    caja(t, x - 0.2, y0, z - 0.5, x + 0.2, y1, z + 0.5, 'canto', bisel=0.02)


def montacargas(t):
    """La plataforma, de tres casillas por dos, con sus dos guías contra el mamparo del fondo y el
    motor arriba, en el travesaño. El frente y el costado del mando quedan abiertos."""
    caja(t, -14.9, 0, -9.9, 14.9, 0.5, 9.9, 'canto', bisel=0.1)
    for i in range(3):                              # el piso: seis chapas, con su tira labrada
        for j in range(2):
            x, z = -9.7 + i * 9.7, -5.0 + j * 9.1
            caja(t, x - 4.7, 0.45, z - 4.4, x + 4.7, 0.8, z + 4.4, 'chapa', bisel=0.08)
            for k in range(5):
                caja(t, x - 3.9, 0.78, z - 3.4 + k * 1.7 - 0.16, x + 3.9, 0.9, z - 3.4 + k * 1.7 + 0.16, 'viga', bisel=0.04)
    n = 20                                          # el canto pintado, del lado por donde se sube
    for i in range(n):
        x0 = -14.8 + i * 29.6 / n
        caja(t, x0 + 0.03, 0.45, 8.75, x0 + 29.6 / n - 0.03, 0.84, 9.85, 'aviso' if i % 2 else 'fleje', bisel=0.05)
    for x in (-1, 1):
        doble_t(t, x * 13.9, -8.9, 0.4, 25.0)
        caja(t, x * 13.9 - 1.3, 0.4, -9.9, x * 13.9 + 1.3, 1.6, -7.6, 'canto', bisel=0.1)
        caja(t, x * 13.9 - 1.05, 2.6, -9.6, x * 13.9 + 1.05, 6.0, -7.5, 'herraje', bisel=0.12)       # el patín que corre por la guía
        for y in (11.0, 18.5):
            caja(t, x * 13.9 - 1.0, y, -9.85, x * 13.9 + 1.0, y + 0.7, -8.0, 'canto', bisel=0.06)
    for y in (5.2, 9.4):                            # la baranda del fondo
        barra(t, (-13.0, y, -8.7), (13.0, y, -8.7), 0.3, 'herraje', n=8)
    for x in (-6.5, 0, 6.5):
        barra(t, (x, 0.7, -8.7), (x, 9.4, -8.7), 0.26, 'herraje', n=8)
    for y in (5.2, 9.4):                            # y la del costado que da al otro mamparo
        barra(t, (-14.2, y, -8.0), (-14.2, y, 8.0), 0.3, 'herraje', n=8)
    for z in (-0.4, 8.0):
        barra(t, (-14.2, 0.7, z), (-14.2, 9.4, z), 0.32, 'herraje', n=8)
    caja(t, -14.9, 24.6, -10.0, 14.9, 26.4, -7.8, 'viga', bisel=0.14)                                # el travesaño
    caja(t, -14.9, 25.1, -7.82, 14.9, 25.9, -7.6, 'canto', bisel=0.04)
    caja(t, -4.4, 26.3, -10.6, 2.2, 29.8, -6.9, 'motor', bisel=0.24)                                 # el motor, con sus aletas
    for i in range(6):
        caja(t, -4.0 + i * 1.05, 26.8, -6.95, -3.55 + i * 1.05, 29.3, -6.6, 'canto', bisel=0.04)
    with t.con(mover=(2.2, 28.0, -8.8), girar=(0, 0, -90)):                                          # el tambor
        t.torno([(0, 0), (1.7, 0), (1.7, 0.3), (1.25, 0.4), (1.25, 2.4), (1.7, 2.5), (1.7, 2.8), (0, 2.8)], 20, 'herraje', bisel=0.05)
    for x in (-9.5, 9.5):                           # las roldanas y los cables que bajan
        with t.con(mover=(x, 26.6, -9.4), girar=(90, 0, 0)):
            t.torno([(0, 0), (1.35, 0), (1.35, 0.3), (1.05, 0.45), (1.05, 0.75), (1.35, 0.9), (1.35, 1.2), (0, 1.2)], 18, 'herraje', bisel=0.04)
        for lado in (-0.35, 0.35):
            barra(t, (x + lado, 0.8, -8.75), (x + lado, 26.4, -8.75), 0.14, 'cable', n=6, bisel=0.02)
        caja(t, x - 1.0, 0.7, -9.4, x + 1.0, 2.3, -8.1, 'herraje', bisel=0.1)
        barra(t, (x, 27.7, -8.8), (math.copysign(3.4, x) if x > 0 else -3.9, 28.2, -8.8), 0.16, 'cable', n=6, bisel=0.02)


def mando(t):
    """El mando del montacargas: un pie, la caja con su tapa inclinada, la palanca y el caño del
    cable que va hasta la plataforma. El testigo lo pone el juego (ver helada.gd)."""
    caja(t, -2.6, 0, -2.4, 2.6, 0.5, 2.4, 'canto', bisel=0.1)
    caja(t, -1.5, 0.4, -1.4, 1.5, 6.0, 1.2, 'viga', bisel=0.16)
    t.bloque([(-2.5, 5.6, -2.0), (2.5, 5.6, -2.0), (-2.5, 9.6, -2.0), (2.5, 9.6, -2.0), (-2.5, 5.6, 1.9), (2.5, 5.6, 1.9), (-2.5, 7.4, 1.9), (2.5, 7.4, 1.9)], 'cajon', bisel=0.16)
    inclina = -math.degrees(math.atan2(2.2, 3.9))
    with t.con(mover=(0, 8.55, -0.05), girar=(-inclina, 0, 0)):
        caja(t, -2.1, 0, -1.9, 2.1, 0.22, 1.9, 'fleje', bisel=0.05)
        for i in range(3):
            caja(t, -1.7 + i * 0.95, 0.2, 0.5, -1.05 + i * 0.95, 0.42, 1.3, 'aviso' if i == 0 else 'rotulo', bisel=0.05)
        caja(t, -1.75, 0.2, -1.5, 0.35, 0.34, -0.2, 'cristal', bisel=0.04)
    caja(t, 2.45, 5.9, -0.9, 3.1, 8.0, 0.9, 'canto', bisel=0.08)                                     # la palanca, al costado
    barra(t, (2.9, 6.6, 0), (3.5, 10.6, -1.5), 0.24, 'herraje', n=8)
    barra(t, (3.45, 10.3, -1.4), (3.62, 11.6, -1.85), 0.52, 'marca', n=10, bisel=0.1)
    for a, b in (((-1.4, 1.1, -0.6), (-3.6, 1.1, -0.6)), ((-3.6, 1.1, -0.6), (-4.9, 0.7, -0.6))):
        barra(t, a, b, 0.42, 'cable', n=8, bisel=0.05)


def calefactor(t):
    """El control de la calefacción del depósito, contra el mamparo del fondo de su hueco: los dos
    caños del circuito que suben por la pared, el cuerpo con sus aletas, el volante que abre el paso
    y el reloj de la presión. El testigo lo pone el juego (ver helada.gd)."""
    caja(t, -4.4, 0, -4.7, 4.4, 0.6, -0.4, 'canto', bisel=0.1)
    caja(t, -4.0, 0.5, -4.7, 4.0, 6.0, -2.6, 'viga', bisel=0.14)                                       # el cuerpo
    for i in range(9):                                                                               # las aletas
        x = -3.5 + i * 0.875
        caja(t, x - 0.24, 0.9, -2.8, x + 0.24, 5.5, -1.0, 'cajonB', bisel=0.1)
    for y in (1.5, 4.9):
        barra(t, (-4.1, y, -1.9), (4.1, y, -1.9), 0.3, 'herraje', n=10, bisel=0.05)
    caja(t, -4.25, 5.9, -4.75, 4.25, 6.6, -1.1, 'canto', bisel=0.14)
    for x in (-2.7, 2.7):                                                                            # los dos caños, con sus bridas
        barra(t, (x, 6.4, -3.5), (x, 14.4, -3.5), 0.62, 'motor', n=14, bisel=0.08)
        for y in (6.6, 9.9, 13.2):
            barra(t, (x, y, -3.5), (x, y + 0.55, -3.5), 0.95, 'herraje', n=14, bisel=0.08)
        caja(t, x - 0.4, 11.3, -4.9, x + 0.4, 11.9, -3.2, 'canto', bisel=0.06)
    barra(t, (-2.7, 8.6, -3.5), (2.7, 8.6, -3.5), 0.62, 'motor', n=14, bisel=0.08)                     # el puente, con la llave en el medio
    barra(t, (0, 8.6, -4.0), (0, 8.6, -2.5), 1.0, 'herraje', n=14, bisel=0.1)
    barra(t, (0, 8.6, -2.6), (0, 8.6, -1.5), 0.3, 'canto', n=10, bisel=0.04)
    for i in range(20):                                                                              # el volante
        a, b = TAU * i / 20, TAU * (i + 1) / 20
        barra(t, (1.95 * math.cos(a), 8.6 + 1.95 * math.sin(a), -1.6), (1.95 * math.cos(b), 8.6 + 1.95 * math.sin(b), -1.6), 0.27, 'marca', n=8, bisel=0.02)
    for i in range(5):
        a = TAU * i / 5 + 0.31
        barra(t, (0, 8.6, -1.6), (1.9 * math.cos(a), 8.6 + 1.9 * math.sin(a), -1.6), 0.17, 'marca', n=8, bisel=0.02)
    barra(t, (0, 8.6, -1.75), (0, 8.6, -1.25), 0.5, 'herraje', n=12, bisel=0.06)
    barra(t, (0, 11.9, -4.95), (0, 11.9, -3.1), 1.15, 'canto', n=20, bisel=0.08)                        # el reloj
    barra(t, (0, 11.9, -3.15), (0, 11.9, -3.02), 0.92, 'rotulo', n=20, bisel=0.02)
    caja(t, -0.07, 11.85, -3.03, 0.07, 12.65, -2.95, 'marca', bisel=0.01)


# ---------- la carga de Amparo ----------

def explosivo(t):
    """Una carga de demolición: tres panes de masilla atados con cinta, y el detonador encima."""
    for i in (-1, 0, 1):
        caja(t, i * 1.32 - 0.62, 0.05, -1.75, i * 1.32 + 0.62, 1.25, 1.75, 'masilla', bisel=0.14)
    for z in (-1.0, 1.0):
        caja(t, -2.06, 0, z - 0.24, 2.06, 1.34, z + 0.24, 'cinta', bisel=0.05)
    caja(t, -1.0, 1.25, -0.72, 1.0, 1.95, 0.72, 'detonador', bisel=0.1)
    caja(t, -0.75, 1.9, -0.1, 0.1, 2.04, 0.5, 'cristal', bisel=0.03)
    with t.con(mover=(0.58, 1.9, 0.22)):
        t.torno([(0, 0), (0.26, 0), (0.26, 0.2), (0.12, 0.34), (0, 0.34)], 10, 'testigo', liso=True, bisel=0.03)
    barra(t, (0.78, 1.9, -0.5), (1.0, 3.5, -0.75), 0.07, 'herraje', n=6, bisel=0.02)
    for x, m in ((-0.8, 'marca'), (-0.45, 'fleje')):                                                  # los cables que entran en los panes
        barra(t, (x, 1.6, 0.7), (x - 0.35, 1.45, 1.35), 0.09, m, n=6, bisel=0.02)
        barra(t, (x - 0.35, 1.45, 1.35), (x - 0.5, 1.1, 1.5), 0.09, m, n=6, bisel=0.02)


# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
HELADA = {
    'cargaA': (carga_a, 512, (0, 5, 0), 62), 'cargaB': (carga_b, 512, (0, 4, 0), 62), 'cargaC': (carga_c, 256, (0, 4, 0), 62),
    'hielo': (hielo, 128, (0, 3.5, 0), 48),
    'montacargas': (montacargas, 1024, (0, 11, 0), 110), 'mando': (mando, 256, (0, 5, 0), 46), 'calefactor': (calefactor, 512, (0, 7, -2), 58), 'explosivo': (explosivo, 256, (0, 1, 0), 26),
}


def hacer(look):
    fn, tam, centro, dist = HELADA[look]
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **PINTURAS)))
    t.poda_exacta = True
    fn(t)
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=10, tam=(420, 420)) if '--borrador' in sys.argv else dict(tam=(640, 640))
        t.foto(os.path.join(carpeta, look + '.png'), giro=-32, cabeceo=38, dist=dist, centro=centro, **b)
        return
    tmp = tempfile.mkdtemp()
    textura = t.hornear(os.path.join(tmp, look + '.png'), tam=tam, muestras=32)
    print('helada:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/helada.py'), flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in HELADA]
    if '--lista' in sys.argv or not looks:
        print(' '.join(HELADA))
    for look in looks:
        hacer(look)
