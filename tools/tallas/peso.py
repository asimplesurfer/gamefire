"""Lo que va de bulto en la nave en corte («Peso muerto»): los muebles de cada sala, las palancas de
acople y la cabeza del gigante que tiene la popa en la boca.

Las medidas de los muebles van en décimas de casilla, con el piso en y = 0; miran hacia +z y los que
ocupan más de una casilla se extienden hacia +x desde el centro de la primera.

El gigante es el mismo bicho que el perforador mayor (huerta.py y garganta.py), crecido: las medidas
son las de aquel y el juego lo agranda (ver godot/src/render/peso.gd). Mira hacia +z. Va en tres
partes: la cabeza con la garganta abierta (fauces), una mandíbula suelta, con la bisagra en el
origen, que el juego repite alrededor y mueve al morder, y un tramo del cuerpo (anilloEnorme).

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
from huerta import RADIO  # noqa: E402

TAU = math.tau

PINTURAS = {
    'mueble': L('#8b95a1', rugoso=0.45), 'muebleOsc': L('#454d59', rugoso=0.5), 'zocalo': L('#2b313a', rugoso=0.6), 'tubo': L('#a9b3be', rugoso=0.32),
    'tablero': L('#8a6a48', rugoso=0.6), 'tableroOsc': L('#5d4632', rugoso=0.65), 'blanco': L('#e2e8ec', rugoso=0.4), 'sabana': L('#c9dce0', rugoso=0.75),
    'verde': L('#2c9c7c', rugoso=0.45), 'rojo': L('#b8483a', rugoso=0.45), 'naranja': L('#d9824a', rugoso=0.45), 'mostaza': L('#c99a34', rugoso=0.45), 'azul': L('#4a6f96', rugoso=0.6),
    'manta': L('#55708c', rugoso=0.85), 'mantaB': L('#8a5f4a', rugoso=0.85), 'almohada': L('#d5d9dc', rugoso=0.8), 'lona': L('#7a7f6c', rugoso=0.8),
    'cristal': L('#9fd4e2', rugoso=0.15), 'pantalla': L('#16343f', rugoso=0.2), 'papel': L('#d9d2bd', rugoso=0.75), 'carton': L('#a98a62', rugoso=0.8),
    'lata': L('#9aa9b0', rugoso=0.3), 'verdura': L('#6f9f45', rugoso=0.55), 'fruta': L('#d8753a', rugoso=0.45), 'goma': L('#23272e', rugoso=0.7),
    'carne': L('#a8324a', rugoso=0.3), 'carneOsc': L('#5e1c33', rugoso=0.4), 'carneClara': L('#c9536a', rugoso=0.28), 'hueso': L('#d9c9b4', rugoso=0.35), 'huesoOsc': L('#8d6f74', rugoso=0.45),
    'costra': L('#211b33', rugoso=0.5),
}


def azar(look):
    return random.Random(look + '-peso')


# ---------- las palancas de acople ----------

def palanca(t):
    """La base: un cajón de chapa con dos mejillas y la ranura por donde baja el brazo. Va sobre el
    mamparo, mirando a quien la baja. El testigo lo pone el juego."""
    caja(t, -3.6, 0, -2.6, 3.6, 0.7, 2.6, 'zocalo', bisel=0.12)
    caja(t, -3.0, 0.6, -2.2, 3.0, 2.6, 2.2, 'mueble', bisel=0.2)
    for i in range(4):                              # la franja a rayas, al frente
        x = -2.5 + i * 1.3
        t.bloque([(x, 0.8, 2.15), (x + 0.65, 0.8, 2.15), (x + 0.65, 1.5, 2.15), (x + 1.3, 1.5, 2.15), (x, 0.8, 2.34), (x + 0.65, 0.8, 2.34), (x + 0.65, 1.5, 2.34), (x + 1.3, 1.5, 2.34)], 'mostaza', bisel=0.02)
    for x in (-1, 1):                               # las mejillas que agarran el eje
        t.bloque([(x * 0.75, 2.4, -1.9), (x * 1.5, 2.4, -1.9), (x * 0.75, 2.4, 1.9), (x * 1.5, 2.4, 1.9), (x * 0.75, 5.0, -0.9), (x * 1.5, 5.0, -0.9), (x * 0.75, 5.0, 0.9), (x * 1.5, 5.0, 0.9)], 'muebleOsc', bisel=0.14)
    barra(t, (-2.0, 4.0, 0), (2.0, 4.0, 0), 0.55, 'tubo', n=10)
    for x in (-2.5, 2.5):
        barra(t, (x, 2.5, -1.4), (x, 2.5, 1.4), 0.32, 'tubo', n=8)


def brazo(t):
    """El brazo, con el eje en el origen: sube derecho. El juego lo inclina."""
    t.torno([(0, -0.5), (0.9, -0.5), (0.9, 0.5), (0, 0.5)], 12, 'muebleOsc', bisel=0.08)
    barra(t, (0, 0, 0), (0, 6.0, 0), 0.42, 'tubo', n=8)
    barra(t, (-1.9, 6.1, 0), (1.9, 6.1, 0), 0.72, 'rojo', n=10, bisel=0.16)
    for x in (-1.95, 1.95):
        barra(t, (x - 0.14, 6.1, 0), (x + 0.14, 6.1, 0), 0.9, 'goma', n=10, bisel=0.05)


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


def mesa(t):
    """La mesa donde se sientan todos: cuatro casillas, con los bancos de los dos lados y lo que
    quedó servido cuando la nave frenó."""
    with t.con(mover=(15, 0, 0)):
        caja(t, -19.2, 5.3, -3.0, 19.2, 6.1, 3.0, 'tablero', bisel=0.2)
        for z in (-1.5, 0.0, 1.5):
            caja(t, -19.0, 6.02, z - 0.05, 19.0, 6.14, z + 0.05, 'tableroOsc', bisel=0.01)
        for x in (-14.5, 0.0, 14.5):
            caja(t, x - 0.6, 0, -2.0, x + 0.6, 5.4, 2.0, 'muebleOsc', bisel=0.14)
            caja(t, x - 1.1, 0, -4.9, x + 1.1, 0.5, 4.9, 'zocalo', bisel=0.1)
        for z in (-4.3, 4.3):
            caja(t, -18.4, 2.7, z - 0.8, 18.4, 3.3, z + 0.8, 'tableroOsc', bisel=0.14)
            for x in (-14.5, 0.0, 14.5):
                caja(t, x - 0.35, 0.3, z - 0.35, x + 0.35, 2.8, z + 0.35, 'muebleOsc', bisel=0.05)
        r = azar('mesa')
        for i in range(6):                          # los platos, los vasos; dos, volcados
            for z in (-1.9, 1.9):
                x = -16.4 + i * 6.5 + r.uniform(-0.8, 0.8)
                with t.con(mover=(x, 6.1, z + r.uniform(-0.2, 0.2))):
                    t.torno([(0, 0), (0.9, 0), (1.35, 0.22), (1.3, 0.3), (0.85, 0.12), (0, 0.1)], 14, 'blanco', liso=True)
                    if r.random() < 0.6:
                        t.torno([(0, 0.05), (0.7, 0.12), (0.4, 0.42), (0, 0.5)], 7, 'mostaza' if i % 2 else 'verdura', bisel=0.03)
                with t.con(mover=(x + 1.9, 6.1, z * 0.72), girar=(0, 30, 90 if i in (1, 4) and z > 0 else 0)):
                    t.torno([(0, 0), (0.42, 0), (0.5, 1.25), (0.42, 1.25), (0.36, 0.14), (0, 0.14)], 10, 'lata', liso=True)
        with t.con(mover=(-3.0, 6.1, 0)):            # la olla
            t.torno([(0, 0), (1.5, 0), (1.7, 0.25), (1.7, 2.0), (1.85, 2.15), (1.5, 2.15), (1.45, 0.6), (0, 0.5)], 16, 'lata', bisel=0.05)
            for x in (-1, 1):
                caja(t, min(x * 1.6, x * 2.3), 1.3, -0.5, max(x * 1.6, x * 2.3), 1.6, 0.5, 'goma', bisel=0.05)


def cocina(t):
    """La cocina del comedor, dos casillas: anafe, pileta, campana y los cucharones colgados."""
    with t.con(mover=(5, 0, 0)):
        caja(t, -9.6, 0, -3.2, 9.6, 0.7, 3.2, 'zocalo', bisel=0.1)
        caja(t, -9.5, 0.6, -3.1, 9.5, 6.0, 2.9, 'mueble', bisel=0.16)
        caja(t, -9.7, 5.9, -3.3, 9.7, 6.5, 3.3, 'tubo', bisel=0.1)
        for x in (-7.2, -2.4, 2.4, 7.2):
            caja(t, x - 2.0, 1.1, 2.8, x + 2.0, 5.4, 3.15, 'muebleOsc' if x < 0 else 'mueble', bisel=0.1)
            caja(t, x - 1.3, 4.7, 3.1, x + 1.3, 4.95, 3.4, 'tubo', bisel=0.04)
        for x, z in ((-7.3, -1.2), (-4.3, -1.2), (-7.3, 1.5), (-4.3, 1.5)):
            with t.con(mover=(x, 6.5, z)):
                t.torno([(0, 0), (1.1, 0), (1.1, 0.25), (0.8, 0.32), (0, 0.2)], 12, 'goma', bisel=0.04)
        with t.con(mover=(-4.3, 6.8, -1.2)):
            t.torno([(0, 0), (1.3, 0), (1.4, 1.6), (1.55, 1.7), (1.2, 1.7), (1.15, 0.3), (0, 0.3)], 14, 'lata', bisel=0.04)
        caja(t, 2.0, 6.45, -2.0, 7.6, 6.6, 2.2, 'muebleOsc', bisel=0.05)
        barra(t, (4.8, 6.5, -2.4), (4.8, 8.6, -2.4), 0.22, 'tubo', n=6)
        barra(t, (4.8, 8.5, -2.5), (4.8, 8.4, -0.4), 0.2, 'tubo', n=6)
        caja(t, -9.5, 6.4, -3.3, 9.5, 13.0, -2.9, 'mueble', bisel=0.06)
        t.bloque([(-8.8, 11.0, -3.0), (-2.8, 11.0, -3.0), (-8.8, 11.0, 1.9), (-2.8, 11.0, 1.9), (-7.4, 13.6, -3.0), (-4.2, 13.6, -3.0), (-7.4, 13.6, -0.6), (-4.2, 13.6, -0.6)], 'tubo', bisel=0.1)
        barra(t, (-1.2, 11.2, -2.6), (8.8, 11.2, -2.6), 0.16, 'tubo', n=6)
        for i in range(6):
            x = -0.4 + i * 1.6
            barra(t, (x, 11.2, -2.5), (x, 9.3, -2.5), 0.12, 'tubo', n=5, bisel=0.02)
            caja(t, x - 0.42, 8.5, -2.7, x + 0.42, 9.4, -2.3, 'lata' if i % 2 else 'tablero', bisel=0.1)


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


# ---------- el gigante ----------

R = RADIO


def coraza(t, z, largo, k, n=11, a_tope=112, puas=True):
    """Las placas del lomo: dos hiladas que se pisan, con su canto y una costilla en cada una."""
    paso = 2 * a_tope / n
    for i in range(n):
        a0, a1 = -a_tope + i * paso + 0.7, -a_tope + (i + 1) * paso - 0.7

        def pt(ang, r, zz):
            a = math.radians(ang)
            return (math.sin(a) * r, math.cos(a) * r, zz)
        corre = 0.9 if i % 2 else 0.0
        r0, r1, m = R * k, R * (k - 0.05), (a0 + a1) / 2
        zz, ll = z - corre, largo
        t.bloque([pt(a0, r1 - 1.2, zz), pt(a1, r1 - 1.2, zz), pt(a0, r1, zz), pt(a1, r1, zz), pt(m, r0 + 0.6, zz), pt(a0, r0 + 0.3, zz + ll * 0.8), pt(a1, r0 + 0.3, zz + ll * 0.8),
                  pt(m, r0 + 1.1, zz + ll * 0.8), pt(a0 + paso * 0.16, r0 - 0.3, zz + ll), pt(a1 - paso * 0.16, r0 - 0.3, zz + ll), pt(m, r0 + 0.3, zz + ll * 1.05), pt(m, r1 - 1.6, zz + ll * 0.9)], 'placa' if i % 2 == 0 else 'quitina', bisel=0.12)
        t.bloque([pt(a0 + 0.5, r0 - 0.1, zz - 0.3), pt(a1 - 0.5, r0 - 0.1, zz - 0.3), pt(m, r0 + 0.5, zz - 0.3), pt(a0 + 0.5, r0 + 0.2, zz + 0.3), pt(a1 - 0.5, r0 + 0.2, zz + 0.3), pt(m, r0 + 0.95, zz + 0.3), pt(m, r1 - 1.2, zz)], 'filo', bisel=0.05)
        t.bloque([pt(m - 1.0, r0 + 0.5, zz + 0.9), pt(m + 1.0, r0 + 0.5, zz + 0.9), pt(m, r0 + 1.3, zz + 1.4), pt(m - 0.8, r0 + 0.9, zz + ll * 0.78), pt(m + 0.8, r0 + 0.9, zz + ll * 0.78), pt(m, r0 + 1.75, zz + ll * 0.72)], 'costra', bisel=0.06)
        if puas and i % 2 == 0:
            F.pua(t, pt(m, r0 + 0.4, zz + ll * 0.5), pt(m, r0 + 3.6, zz - 0.4), 0.85, 'quitina', n=5, bisel=0.06)


def fauces(t):
    """La cabeza, de frente abierta: el labio con su cresta, tres coronas de dientes y la garganta, que
    baja en pliegues hasta la brasa. Las mandíbulas van aparte."""
    r = azar('fauces')
    with t.con(girar=(90, 0, 0)):                   # de acá en más, y es hacia adelante
        t.torno([(R * 0.9, -13), (R * 0.985, -11.4), (R, -6), (R * 0.985, -2), (R * 0.95, 0.9), (R * 0.9, 2.4), (R * 0.83, 2.9)], 36, 'quitina', bisel=0.16)
        t.torno([(R * 0.88, 0.9), (R * 0.95, 1.5), (R * 0.925, 2.9), (R * 0.86, 3.9), (R * 0.8, 3.1)], 36, 'carneOsc', bisel=0.1)
        t.torno([(R * 0.92, 0.9), (R * 0.985, 1.3), (R * 0.975, 2.0), (R * 0.92, 2.3)], 36, 'filo', bisel=0.06)
        for i in range(48):                         # el labio, arrugado
            with t.con(girar=(0, i * 7.5, 0)):
                t.bloque([(-0.42, 3.0, R * 0.8), (0.42, 3.0, R * 0.8), (-0.3, 4.2 + 0.3 * (i % 3), R * 0.865), (0.3, 4.2 + 0.3 * (i % 3), R * 0.865), (-0.36, 2.9, R * 0.93), (0.36, 2.9, R * 0.93)], 'carneClara' if i % 2 else 'carne', bisel=0.1)
        # la garganta: un embudo largo, en pliegues
        perfil = [(0, -12.6), (R * 0.26, -12.3)]
        for i in range(7):
            y, k = -11.4 + i * 2.0, 0.34 + i * 0.076
            perfil += [(R * (k - 0.03), y - 0.55), (R * (k + 0.045), y + 0.45)]
        perfil += [(R * 0.86, 3.0), (R * 0.9, 2.4), (R * 0.9, -12.9), (0, -12.9)]
        t.torno(perfil, 36, 'carne', bisel=0.1)
        for i in range(6):
            y, k = -10.5 + i * 2.0, 0.375 + i * 0.076
            t.torno([(R * k, y - 0.3), (R * (k - 0.03), y), (R * k, y + 0.34), (R * (k + 0.05), y)], 36, 'carneOsc' if i % 2 else 'carneClara', bisel=0.05)
        t.torno([(0, -12.4), (R * 0.25, -12.0), (R * 0.22, -11.0), (R * 0.1, -10.4), (0, -10.2)], 16, 'ambar', liso=True)
        for n, y, k, h, g in ((30, 2.6, 0.84, 3.6, 0.52), (26, -0.4, 0.7, 2.5, 0.4), (22, -3.6, 0.58, 2.1, 0.36), (18, -7.0, 0.47, 1.7, 0.3)):      # las coronas de dientes, hacia adentro
            for i in range(n):
                a = (i + 0.5 * (n % 4)) / n * TAU
                l = h * r.uniform(0.7, 1.15)
                s, c = math.sin(a), math.cos(a)
                F.pua(t, (s * R * k, y, c * R * k), (s * (R * k - l), y - l * 0.35, c * (R * k - l)), g, 'hueso', n=5, bisel=0.04)
                F.pua(t, (s * (R * k + 0.25), y - 0.05, c * (R * k + 0.25)), (s * (R * k - l * 0.34), y - l * 0.1, c * (R * k - l * 0.34)), g * 1.45, 'carneOsc', n=5, bisel=0.04)
        for i in range(6):                          # los racimos de luces, entre mandíbula y mandíbula
            with t.con(girar=(0, i * 60, 0)):
                for dx, y, q in ((0, 0.2, 0.62), (1.3, -0.7, 0.42), (-1.3, -0.7, 0.42), (0.2, -2.0, 0.34), (2.3, -1.9, 0.28), (-2.2, -1.9, 0.28)):
                    with t.con(mover=(dx, y, R * 0.975 - abs(dx) * 0.16), girar=(74, 0, 0)):
                        t.torno([(q * 1.4, -0.3), (q * 1.4, 0.16), (q, 0.3)], 9, 'costra')
                        t.torno([(q, -0.2), (q, 0.34), (q * 0.6, 0.58), (0, 0.66)], 9, 'ambar', bisel=0.03)
        for i in range(6):                          # la bisagra de cada mandíbula
            with t.con(girar=(0, i * 60 + 30, 0)):
                t.bloque([(-3.2, -0.6, R * 0.94), (3.2, -0.6, R * 0.94), (-2.6, 2.2, R * 0.93), (2.6, 2.2, R * 0.93), (-2.6, -0.2, R * 1.06), (2.6, -0.2, R * 1.06), (-2.2, 1.8, R * 1.04), (2.2, 1.8, R * 1.04)], 'costra', bisel=0.12)
    coraza(t, -12.4, 6.6, 1.03)
    coraza(t, -7.0, 7.4, 1.045)


def mandibula(t):
    """Una mandíbula, con la bisagra en el origen: se extiende hacia +z (adelante) y su lomo mira a +y
    (afuera). La cara de adentro lleva carne y dientes."""
    r = azar('mandibula')
    filas = [(0.0, 3.5, 1.2, -0.6), (3.2, 3.9, 1.7, -0.9), (7.0, 3.4, 1.9, -0.9), (11.0, 2.5, 1.5, -0.8), (14.6, 1.4, 0.7, -0.9), (17.6, 0.25, -1.1, -1.5)]
    an = [[(-w, h * 0.35 + b * 0.65, z), (-w * 0.62, h, z), (0, h + 0.7, z), (w * 0.62, h, z), (w, h * 0.35 + b * 0.65, z), (w * 0.55, b, z), (0, b - 0.25, z), (-w * 0.55, b, z)] for z, w, h, b in filas]
    t.tramo(an, 'quitina', bisel=0.14)
    for i in range(4):                              # las placas del lomo, pisándose
        z0, z1 = 0.4 + i * 3.7, 4.9 + i * 3.5
        w0, w1 = 3.3 - i * 0.55, 2.7 - i * 0.62
        h0, h1 = 1.9 + 0.2 * (i < 2) - 0.25 * (i > 2), 2.5 - 0.35 * max(0, i - 1) * 1.1
        t.bloque([(-w0, h0 - 0.9, z0), (w0, h0 - 0.9, z0), (-w0 * 0.6, h0 + 0.2, z0), (w0 * 0.6, h0 + 0.2, z0), (0, h0 + 0.7, z0), (-w1, h1 - 0.8, z1), (w1, h1 - 0.8, z1), (-w1 * 0.5, h1 + 0.1, z1), (w1 * 0.5, h1 + 0.1, z1), (0, h1 + 0.5, z1 + 0.5)], 'placa', bisel=0.1)
        t.bloque([(-w1 * 0.96, h1 - 0.7, z1 - 0.2), (w1 * 0.96, h1 - 0.7, z1 - 0.2), (0, h1 + 0.55, z1 + 0.3), (-w1 * 0.9, h1 - 0.85, z1 + 0.35), (w1 * 0.9, h1 - 0.85, z1 + 0.35), (0, h1 + 0.3, z1 + 0.85)], 'filo', bisel=0.05)
    t.bloque([(-0.35, 2.4, 1.0), (0.35, 2.4, 1.0), (0, 3.5, 2.0), (-0.3, 2.7, 9.0), (0.3, 2.7, 9.0), (0, 3.7, 8.0), (-0.2, 1.3, 14.0), (0.2, 1.3, 14.0), (0, 2.1, 13.0), (0, -0.9, 18.2)], 'filo', bisel=0.05)
    t.bloque([(-2.9, -0.75, 0.3), (2.9, -0.75, 0.3), (-2.6, -1.5, 3.0), (2.6, -1.5, 3.0), (-1.9, -1.5, 9.0), (1.9, -1.5, 9.0), (0, -1.9, 5.0), (-0.9, -1.3, 13.4), (0.9, -1.3, 13.4), (0, -0.7, 14.2)], 'carne', bisel=0.14)
    for i in range(4):
        z = 1.8 + i * 3.0
        caja(t, -2.3 + i * 0.35, -1.95, z, 2.3 - i * 0.35, -1.3, z + 0.8, 'carneClara', bisel=0.24)
    for lado in (-1, 1):                            # los dientes, en los dos bordes
        for i in range(8):
            z = 1.2 + i * 1.9
            w = 3.1 - i * 0.3
            l = (2.3 - i * 0.12) * r.uniform(0.75, 1.1)
            F.pua(t, (lado * w, -0.6, z), (lado * (w * 0.82), -0.9 - l, z + 0.7), 0.42, 'hueso', n=5, bisel=0.03)
            F.pua(t, (lado * (w + 0.1), -0.35, z), (lado * w * 0.94, -0.9 - l * 0.25, z + 0.2), 0.66, 'carneOsc', n=5, bisel=0.03)
    F.pua(t, (0, -0.9, 16.2), (0.1, -3.0, 20.2), 0.85, 'hueso', n=6, bisel=0.05)


def anillo_enorme(t):
    """Un tramo del cuerpo. Se ensartan varios detrás de la cabeza."""
    with t.con(girar=(90, 0, 0)):
        t.torno([(R * 0.86, -7.0), (R * 0.95, -5.6), (R * 0.985, -1), (R * 0.95, 4.2), (R * 0.86, 6.0), (R * 0.6, 6.4)], 36, 'quitina', bisel=0.16)
        t.torno([(R * 0.9, -6.9), (R * 0.965, -6.2), (R * 0.9, -5.5)], 36, 'costra', bisel=0.06)
    coraza(t, -6.0, 5.6, 1.02)
    coraza(t, -1.6, 6.4, 1.03)
    for espejo in (False, True):                    # las patas, de garra
        with t.con(espejo=espejo):
            F.gajo(t, (R * 0.84, -5.2, -1.0), (R * 1.16, -6.6, 1.6), 1.7, 1.1, 'quitina', n=8, bisel=0.1)
            F.pua(t, (R * 1.12, -6.2, 1.4), (R * 1.2, -11.6, 4.4), 1.0, 'filo', n=5, bisel=0.06)


# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
PESO = {
    'palanca': (palanca, 256, (0, 2.5, 0), 34), 'brazo': (brazo, 128, (0, 3, 0), 34),
    'banco': (banco, 512, (0, 4, 0), 50), 'estante': (estante, 512, (0, 7, 0), 62),
    'camilla': (camilla, 512, (5, 5, 0), 78), 'vitrina': (vitrina, 512, (0, 7, 0), 62),
    'alacena': (alacena, 512, (0, 7, 0), 62), 'litera': (litera, 512, (5, 5, 0), 84),
    'mesa': (mesa, 1024, (15, 4, 0), 130), 'cocina': (cocina, 512, (5, 6, 0), 84),
    'consola': (consola, 512, (0, 4, 0), 50), 'bultos': (bultos, 256, (0, 2, 0), 44),
    'fauces': (fauces, 2048, (0, 0, -2), 120), 'mandibula': (mandibula, 1024, (0, 0, 9), 80), 'anilloEnorme': (anillo_enorme, 1024, (0, 0, 0), 120),
}
GIGANTE = ('fauces', 'mandibula', 'anilloEnorme')


def hacer(look):
    fn, tam, centro, dist = PESO[look]
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **PINTURAS)))
    t.poda_exacta = look not in GIGANTE
    if look in GIGANTE:
        t.suelo = -200.0                             # flota: que no le dé la sombra de ningún piso
    fn(t)
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=10, tam=(420, 420)) if '--borrador' in sys.argv else dict(tam=(640, 640))
        t.foto(os.path.join(carpeta, look + '.png'), giro=-32, cabeceo=12 if look == 'fauces' else 38, dist=dist, centro=centro, **b)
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
