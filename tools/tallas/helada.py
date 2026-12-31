"""Lo que va de bulto en la cubierta helada («Todos arriba»): la carga, el hielo que envuelve a los
bichos y las minas. Las cunas están en capsulas.py. La escarcha que las cubre no va tallada: la pone el sombreador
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
    'cristal': L('#bfe3f2', rugoso=0.2), 'mina': L('#3b424d', rugoso=0.45), 'minaAro': L('#d2a02c', rugoso=0.4), 'minaLuz': L('#ff6b45', rugoso=0.3),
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


def mina(t):
    """Una mina de Amparo: chata, con tres patas y la luz arriba."""
    t.torno([(0, 0.25), (1.9, 0.25), (2.2, 0.55), (2.2, 0.95), (1.85, 1.35), (0.9, 1.5), (0, 1.5)], 20, 'mina', bisel=0.06)
    t.torno([(2.28, 0.62), (2.28, 0.88), (2.1, 0.9), (2.1, 0.6)], 20, 'minaAro', bisel=0.02)
    t.torno([(0.75, 1.45), (0.75, 1.75), (0.45, 1.95), (0, 1.95)], 12, 'minaLuz', liso=True, bisel=0.04)
    for i in range(3):
        with t.con(girar=(0, i * 120 + 20, 0)):
            t.bloque([(-0.35, 0, 1.6), (0.35, 0, 1.6), (-0.45, 0, 3.1), (0.45, 0, 3.1), (-0.35, 0.75, 1.6), (0.35, 0.75, 1.6), (-0.4, 0.22, 3.1), (0.4, 0.22, 3.1)], 'mina', bisel=0.05)
            caja(t, -0.22, 1.2, 1.0, 0.22, 1.42, 1.7, 'herraje', bisel=0.03)


# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
HELADA = {
    'cargaA': (carga_a, 512, (0, 5, 0), 62), 'cargaB': (carga_b, 512, (0, 4, 0), 62), 'cargaC': (carga_c, 256, (0, 4, 0), 62),
    'hielo': (hielo, 128, (0, 3.5, 0), 48), 'mina': (mina, 256, (0, 1, 0), 30),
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
