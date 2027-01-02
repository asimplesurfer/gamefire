"""Los muebles de cada sala de la nave en corte (el capítulo 9; los de «La sacudida» son otros: ver
sacudida.py).

Las medidas van en décimas de casilla, con el piso en y = 0; miran hacia +z y los que ocupan más de
una casilla se extienden hacia +x desde el centro de la primera.

    python3 tools/tallas/peso.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/peso.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/peso.py --lista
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
    'mueble': L('#8b95a1', rugoso=0.45), 'muebleOsc': L('#454d59', rugoso=0.5), 'zocalo': L('#2b313a', rugoso=0.6), 'tubo': L('#a9b3be', rugoso=0.32),
    'tablero': L('#8a6a48', rugoso=0.6), 'tableroOsc': L('#5d4632', rugoso=0.65), 'blanco': L('#e2e8ec', rugoso=0.4), 'sabana': L('#c9dce0', rugoso=0.75),
    'verde': L('#2c9c7c', rugoso=0.45), 'rojo': L('#b8483a', rugoso=0.45), 'naranja': L('#d9824a', rugoso=0.45), 'mostaza': L('#c99a34', rugoso=0.45), 'azul': L('#4a6f96', rugoso=0.6),
    'manta': L('#55708c', rugoso=0.85), 'mantaB': L('#8a5f4a', rugoso=0.85), 'almohada': L('#d5d9dc', rugoso=0.8), 'lona': L('#7a7f6c', rugoso=0.8),
    'cristal': L('#9fd4e2', rugoso=0.15), 'pantalla': L('#16343f', rugoso=0.2), 'papel': L('#d9d2bd', rugoso=0.75), 'carton': L('#a98a62', rugoso=0.8),
    'lata': L('#9aa9b0', rugoso=0.3), 'verdura': L('#6f9f45', rugoso=0.55), 'fruta': L('#d8753a', rugoso=0.45), 'goma': L('#23272e', rugoso=0.7),
}


def azar(look):
    return random.Random(look + '-peso')


# ---------- las palancas de acople ----------

# ---------- los muebles ----------

def patas(t, x0, z0, x1, z1, h, mat='tubo', r=0.34):
    for x in (x0, x1):
        for z in (z0, z1):
            barra(t, (x, 0, z), (x, h, z), r, mat, n=6)


def banco(t):
    """Un banco de trabajo: la tapa de madera gastada, la cajonera, la morsa y lo que quedó a medio arreglar."""
    caja(t, -4.9, 5.4, -4.4, 4.9, 6.3, 4.4, 'tablero', bisel=0.16)
    caja(t, -4.95, 5.2, -4.45, 4.95, 5.5, 4.45, 'muebleOsc', bisel=0.05)
    patas(t, -4.3, -3.8, 4.3, 3.8, 5.3, 'muebleOsc', 0.42)
    caja(t, -4.4, 1.0, -3.6, -0.6, 5.2, 3.8, 'mueble', bisel=0.12)
    for i in range(3):
        caja(t, -4.1, 1.3 + i * 1.3, 3.7, -0.9, 2.4 + i * 1.3, 4.0, 'muebleOsc', bisel=0.05)
        caja(t, -3.1, 1.75 + i * 1.3, 3.95, -1.9, 2.0 + i * 1.3, 4.25, 'tubo', bisel=0.04)
    caja(t, 0.2, 1.0, -3.4, 4.2, 1.4, 3.4, 'muebleOsc', bisel=0.05)
    caja(t, 0.9, 1.4, -2.4, 3.6, 3.4, 1.6, 'carton', bisel=0.1)
    caja(t, 2.5, 6.2, 1.9, 4.3, 7.2, 4.0, 'azul', bisel=0.12)                           # la morsa
    caja(t, 2.7, 7.1, 2.0, 4.1, 8.1, 2.7, 'azul', bisel=0.08)
    caja(t, 2.7, 7.1, 3.2, 4.1, 8.1, 3.9, 'azul', bisel=0.08)
    barra(t, (3.4, 7.5, 3.8), (3.4, 7.5, 5.2), 0.2, 'tubo', n=6)
    barra(t, (2.5, 7.5, 5.1), (4.3, 7.5, 5.1), 0.13, 'tubo', n=6)
    with t.con(mover=(-1.6, 6.3, -0.6), girar=(0, 24, 0)):                               # una pieza abierta, con sus cables
        caja(t, -1.8, 0, -1.3, 1.8, 1.1, 1.3, 'muebleOsc', bisel=0.1)
        caja(t, -1.4, 1.0, -0.9, 0.5, 1.5, 0.9, 'mostaza', bisel=0.06)
        for k in range(3):
            barra(t, (0.9 + k * 0.25, 0.9, -0.4 + k * 0.4), (2.5, 0.25, -0.9 + k * 0.9), 0.1, 'rojo' if k % 2 else 'goma', n=5, bisel=0.02)
    for x, z, g, l in ((-3.6, 2.6, 14, 2.6), (-2.2, 3.2, -8, 2.0)):                      # dos llaves
        with t.con(mover=(x, 6.4, z), girar=(0, g, 0)):
            caja(t, -l / 2, 0, -0.16, l / 2, 0.16, 0.16, 'tubo', bisel=0.03)
            caja(t, l / 2 - 0.3, 0, -0.42, l / 2 + 0.3, 0.2, 0.42, 'tubo', bisel=0.05)


def estante(t):
    """El estante de los repuestos: alto, con cajones de colores y tubos parados."""
    for x in (-4.5, 4.5):
        for z in (-2.9, 2.9):
            caja(t, x - 0.35, 0, z - 0.35, x + 0.35, 13.2, z + 0.35, 'muebleOsc', bisel=0.06)
    caja(t, -4.7, 0.3, -3.2, 4.7, 13.0, -2.9, 'mueble', bisel=0.05)
    for y in (0.6, 4.6, 8.6, 12.4):
        caja(t, -4.7, y, -3.1, 4.7, y + 0.45, 3.1, 'mueble', bisel=0.06)
    r = azar('estante')
    for y, n in ((1.05, 2), (5.05, 4), (9.05, 3)):
        w = 8.4 / n
        for i in range(n):
            x = -4.2 + w * (i + 0.5)
            h = r.uniform(1.9, 2.9)
            caja(t, x - w * 0.43, y, -2.4, x + w * 0.43, y + h, 2.7, ('naranja', 'azul', 'mueble', 'mostaza')[(i + n) % 4], bisel=0.12)
            caja(t, x - w * 0.24, y + h * 0.5, 2.65, x + w * 0.24, y + h * 0.78, 2.86, 'papel', bisel=0.02)
    for i, x in enumerate((-3.0, -1.5, 0.2, 2.4)):                                       # arriba, tubos y un rollo de cable
        barra(t, (x, 13.1, -1.9), (x, 13.1, 2.4), 0.5 + 0.1 * (i % 2), 'tubo' if i % 2 else 'lata', n=8)


def camilla(t):
    """Una camilla de dos casillas: el colchón, la sábana doblada, la baranda y el suero."""
    with t.con(mover=(5, 0, 0)):
        for x in (-8.2, 8.2):
            for z in (-2.9, 2.9):
                barra(t, (x, 0.7, z), (x, 4.0, z), 0.32, 'tubo', n=6)
                with t.con(mover=(x, 0.7, z), girar=(0, 0, 90)):
                    t.torno([(0, -0.3), (0.7, -0.3), (0.7, 0.3), (0, 0.3)], 10, 'goma', bisel=0.06)
        caja(t, -8.8, 3.7, -3.4, 8.8, 4.3, 3.4, 'mueble', bisel=0.14)
        caja(t, -8.6, 4.2, -3.2, 8.6, 5.3, 3.2, 'blanco', bisel=0.34)
        caja(t, -3.6, 5.1, -3.45, 8.3, 5.65, 3.45, 'sabana', bisel=0.2)
        caja(t, -3.9, 5.3, -3.5, -2.2, 5.95, 3.5, 'blanco', bisel=0.2)
        caja(t, -8.1, 5.2, -2.3, -5.3, 6.3, 2.3, 'almohada', bisel=0.42)
        for z in (-3.5, 3.5):
            barra(t, (-1.5, 7.0, z), (6.0, 7.0, z), 0.24, 'tubo', n=6)
            for x in (-1.5, 2.2, 6.0):
                barra(t, (x, 4.2, z), (x, 7.0, z), 0.2, 'tubo', n=6)
        barra(t, (-8.5, 4.0, -3.0), (-8.5, 12.4, -3.0), 0.22, 'tubo', n=6)                # el suero
        barra(t, (-8.5, 12.3, -3.0), (-7.1, 12.3, -3.0), 0.18, 'tubo', n=6)
        caja(t, -7.9, 9.9, -3.3, -6.5, 12.1, -2.7, 'cristal', bisel=0.24)
        barra(t, (-7.2, 9.9, -3.0), (-6.2, 5.6, -1.6), 0.08, 'verde', n=5, bisel=0.02)


def vitrina(t):
    """La vitrina de la enfermería: puertas de vidrio arriba, cajones abajo y la cruz."""
    caja(t, -4.6, 0, -3.0, 4.6, 0.7, 3.0, 'zocalo', bisel=0.1)
    caja(t, -4.5, 0.6, -2.9, 4.5, 13.0, 2.7, 'blanco', bisel=0.2)
    for i in range(2):
        caja(t, -4.1, 1.0 + i * 2.2, 2.6, 4.1, 2.9 + i * 2.2, 3.0, 'sabana', bisel=0.08)
        caja(t, -0.9, 1.8 + i * 2.2, 2.95, 0.9, 2.1 + i * 2.2, 3.25, 'tubo', bisel=0.05)
    caja(t, -4.0, 5.7, 2.5, 4.0, 11.4, 2.8, 'pantalla', bisel=0.05)
    r = azar('vitrina')
    for y in (5.8, 8.6):
        caja(t, -3.9, y + 2.6, 2.6, 3.9, y + 2.8, 3.0, 'tubo', bisel=0.03)
        for i in range(6):
            x, h = -3.3 + i * 1.3, r.uniform(1.0, 2.1)
            caja(t, x - 0.45, y + 0.1, 2.6, x + 0.45, y + 0.1 + h, 3.02, ('verde', 'blanco', 'naranja', 'cristal')[r.randrange(4)], bisel=0.08)
    for x in (-4.05, 0.0, 4.05):
        caja(t, x - 0.14, 5.6, 2.9, x + 0.14, 11.5, 3.2, 'blanco', bisel=0.03)
    caja(t, -0.4, 11.7, 2.6, 0.4, 12.8, 2.95, 'verde', bisel=0.03)
    caja(t, -0.95, 12.0, 2.6, 0.95, 12.5, 2.98, 'verde', bisel=0.03)
    caja(t, -3.4, 13.0, -2.0, -0.4, 14.4, 1.4, 'blanco', bisel=0.2)
    caja(t, -2.3, 13.3, 1.3, -1.5, 14.1, 1.55, 'verde', bisel=0.03)


def alacena(t):
    """Un estante de la despensa: latas, cajas de cartón, frascos y dos canastos."""
    for x in (-4.5, 4.5):
        caja(t, x - 0.3, 0, -3.1, x + 0.3, 12.1, 3.1, 'mueble', bisel=0.08)
    for y in (0.5, 4.5, 8.5, 12.0):
        caja(t, -4.7, y, -3.2, 4.7, y + 0.4, 3.2, 'mueble', bisel=0.06)
    r = azar('alacena')
    for z in (-1.5, 1.6):                           # latas, en dos hileras, de los dos lados
        for i in range(5):
            x = -3.5 + i * 1.75
            with t.con(mover=(x, 4.9, z)):
                t.torno([(0, 0), (0.74, 0), (0.78, 0.12), (0.74, 0.25), (0.74, 2.0), (0.78, 2.12), (0.7, 2.25), (0, 2.25)], 10, 'lata', bisel=0.03)
                t.torno([(0, 0.5), (0.81, 0.5), (0.81, 1.75), (0, 1.75)], 10, ('rojo', 'mostaza', 'verde')[r.randrange(3)], bisel=0.02)
    caja(t, -4.1, 0.9, -2.7, -0.3, 3.7, 2.8, 'carton', bisel=0.14)
    caja(t, 0.3, 0.9, -2.7, 4.1, 3.3, 2.8, 'carton', bisel=0.14)
    for x in (-2.2, 2.2):
        caja(t, x - 0.4, 0.95, -2.8, x + 0.4, 3.75 if x < 0 else 3.35, 2.9, 'papel', bisel=0.02)
    caja(t, -4.0, 8.9, -2.6, 0.2, 10.6, 2.6, 'mostaza', bisel=0.12)                       # un canasto con verdura
    for i in range(7):
        g = i / 7 * TAU
        with t.con(mover=(-1.9 + math.cos(g) * 1.2, 10.6, math.sin(g) * 1.5)):
            t.torno([(0, -0.6), (0.66, -0.3), (0.72, 0.2), (0.4, 0.7), (0, 0.8)], 8, 'fruta' if i % 3 else 'verdura', bisel=0.03)
    for i in range(3):
        for z in (-1.4, 1.4):
            with t.con(mover=(1.2 + i * 1.35, 8.9, z)):
                t.torno([(0, 0), (0.6, 0), (0.6, 1.7), (0.42, 2.0), (0.42, 2.3), (0, 2.3)], 8, 'cristal', bisel=0.03)
                t.torno([(0, 2.2), (0.5, 2.2), (0.5, 2.5), (0, 2.5)], 8, 'rojo', bisel=0.03)
    for i, x in enumerate((-2.6, 1.6)):
        caja(t, x - 1.6, 12.4, -2.2, x + 1.6, 14.0 - i * 0.5, 2.2, 'carton', bisel=0.14)


def litera(t):
    """Una litera de dos casillas, dos camas: las mantas corridas, la escalera y lo que cada uno dejó."""
    with t.con(mover=(5, 0, 0)):
        for x in (-9.2, 9.2):
            for z in (-3.5, 3.5):
                caja(t, x - 0.4, 0, z - 0.4, x + 0.4, 10.6, z + 0.4, 'mueble', bisel=0.08)
            caja(t, x - 0.25, 2.0, -3.4, x + 0.25, 3.0, 3.4, 'muebleOsc', bisel=0.05)
            caja(t, x - 0.25, 8.6, -3.4, x + 0.25, 9.6, 3.4, 'muebleOsc', bisel=0.05)
        for y, manta, corre in ((2.0, 'manta', -2.2), (7.0, 'mantaB', 0.6)):
            caja(t, -9.3, y, -3.5, 9.3, y + 0.5, 3.5, 'muebleOsc', bisel=0.08)
            caja(t, -9.0, y + 0.45, -3.3, 9.0, y + 1.3, 3.3, 'blanco', bisel=0.3)
            caja(t, corre, y + 1.1, -3.5, 9.1, y + 1.65, 3.6, manta, bisel=0.22)
            caja(t, corre - 1.0, y + 1.25, -3.5, corre + 0.9, y + 1.95, 3.55, 'sabana', bisel=0.22)
            caja(t, -8.5, y + 1.2, -2.4, -5.6, y + 2.2, 2.4, 'almohada', bisel=0.4)
        for x in (5.4, 8.0):                        # la escalera
            barra(t, (x, 0.1, 4.0), (x, 9.6, 3.9), 0.26, 'tubo', n=6)
        for y in (1.8, 3.6, 5.4, 7.2):
            barra(t, (5.4, y, 4.0), (8.0, y, 4.0), 0.22, 'tubo', n=6)
        caja(t, -8.2, 0.1, -2.6, -2.6, 1.7, 2.8, 'lona', bisel=0.3)                       # el bolso, abajo
        caja(t, -5.9, 0.0, -2.8, -5.0, 1.85, 3.0, 'tableroOsc', bisel=0.06)
        for x, y, w in ((-4.0, 5.1, 1.5), (-1.6, 4.9, 1.2), (1.0, 5.2, 1.7)):             # papeles pegados en el larguero
            caja(t, x - w / 2, y, -3.62, x + w / 2, y + 1.7, -3.5, 'papel', bisel=0.02)


def consola(t):
    """Un puesto del puente: el pupitre inclinado, con tres pantallas chicas y sus teclas."""
    caja(t, -4.9, 0, -3.4, 4.9, 0.6, 3.0, 'zocalo', bisel=0.1)
    caja(t, -4.7, 0.5, -3.4, 4.7, 5.0, 1.6, 'muebleOsc', bisel=0.16)
    t.bloque([(-4.9, 5.0, -3.4), (4.9, 5.0, -3.4), (-4.9, 7.6, -3.4), (4.9, 7.6, -3.4), (-4.9, 5.0, 3.0), (4.9, 5.0, 3.0), (-4.9, 5.5, 3.0), (4.9, 5.5, 3.0), (-4.9, 7.2, -1.0), (4.9, 7.2, -1.0)], 'mueble', bisel=0.14)
    inclina = math.degrees(math.atan2(7.2 - 5.5, 4.0))
    with t.con(mover=(0, 6.36, 1.0), girar=(inclina, 0, 0)):
        for x, w in ((-3.1, 1.4), (0, 1.4), (3.1, 1.4)):
            caja(t, x - w, 0.0, -1.9, x + w, 0.18, -0.1, 'pantalla', bisel=0.04)
            caja(t, x - w + 0.3, 0.16, -1.6, x + w - 0.9, 0.24, -1.3, 'luz', bisel=0.02)
            caja(t, x - w + 0.3, 0.16, -1.0, x + w - 0.4, 0.24, -0.8, 'luz', bisel=0.02)
        for i in range(9):
            caja(t, -4.3 + i * 0.97, 0.0, 0.3, -3.65 + i * 0.97, 0.26, 0.9, 'mostaza' if i == 2 else ('rojo' if i == 7 else 'tubo'), bisel=0.05)
        for i in range(4):
            caja(t, -4.3 + i * 2.2, 0.0, 1.2, -2.6 + i * 2.2, 0.2, 1.75, 'goma', bisel=0.04)
    caja(t, -4.6, 7.4, -3.5, 4.6, 8.0, -2.6, 'muebleOsc', bisel=0.08)


def bultos(t):
    """Lo que quedó tirado en el pasillo: dos cajones bajos atados y un rollo de manguera."""
    caja(t, -4.6, 0, -4.2, 4.6, 0.7, 4.2, 'tableroOsc', bisel=0.1)
    caja(t, -4.2, 0.7, -3.8, 0.9, 4.4, 3.8, 'lona', bisel=0.24)
    caja(t, 1.2, 0.7, -3.8, 4.3, 3.0, 0.6, 'muebleOsc', bisel=0.14)
    caja(t, 1.1, 2.9, -3.9, 4.4, 3.3, 0.7, 'naranja', bisel=0.08)
    for z in (-2.0, 1.9):
        caja(t, -4.4, 0.6, z - 0.28, 1.05, 4.6, z + 0.28, 'zocalo', bisel=0.04)
    with t.con(mover=(2.7, 0.7, 2.5)):
        for y in (0.35, 1.0, 1.65):
            t.torno([(0.9, y - 0.3), (1.55, y - 0.3), (1.7, y), (1.55, y + 0.3), (0.9, y + 0.3), (0.75, y)], 14, 'mostaza', bisel=0.06)


# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
PESO = {
    'banco': (banco, 512, (0, 4, 0), 50), 'estante': (estante, 512, (0, 7, 0), 62),
    'camilla': (camilla, 512, (5, 5, 0), 78), 'vitrina': (vitrina, 512, (0, 7, 0), 62),
    'alacena': (alacena, 512, (0, 7, 0), 62), 'litera': (litera, 512, (5, 5, 0), 84),
    'consola': (consola, 512, (0, 4, 0), 50), 'bultos': (bultos, 256, (0, 2, 0), 44),
}


def hacer(look):
    fn, tam, centro, dist = PESO[look]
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
    print('peso:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/peso.py'), flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in PESO]
    if '--lista' in sys.argv or not looks:
        print(' '.join(PESO))
    for look in looks:
        hacer(look)
