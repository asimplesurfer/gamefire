"""Lo que va de bulto en «Mantener encendido»: la puerta de la bóveda (el marco y sus dos hojas, que
corren hacia los costados), el timón, la mesa de tres por tres y las dos cosas que la abren. Lo que hay del
otro lado de la puerta está en boveda.py.

Las medidas van en décimas de casilla, con el piso en y = 0; miran hacia +z. La puerta es la de la
bodega en «La garganta» (garganta.py), que aquí por fin se abre.

    python3 tools/tallas/motin.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/motin.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/motin.py --lista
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
from garganta import ALTO_PUERTA, PINTURAS as DE_PUERTA, barra, caja  # noqa: E402
from peso import PINTURAS as DE_MUEBLES  # noqa: E402

TAU = math.tau

PINTURAS = {
    'casco': L('#3a4350', rugoso=0.5), 'cascoOsc': L('#232a34', rugoso=0.55), 'metal': L('#a4afba', rugoso=0.3), 'cobre': L('#b06a3c', rugoso=0.35),
    'ambar': L('#ffc06a', rugoso=0.3), 'plastico': L('#dfe5ea', rugoso=0.35), 'bronce': L('#b98a4a', rugoso=0.32), 'cinta': L('#1b2027', rugoso=0.5),
    'silla': L('#55606e', rugoso=0.55),
}


def azar(look):
    return random.Random(look + '-motin')


def marco(t):
    """Las jambas y el dintel, con las luces de las cerraduras."""
    A = ALTO_PUERTA
    for x in (-1, 1):
        caja(t, min(x * 13.2, x * 15), 0, -2.0, max(x * 13.2, x * 15), A - 0.8, 3.8, 'nervio', bisel=0.16)
        for i in range(3):
            caja(t, x * 14.1 - 0.35, 3.4 + i * 4.4, 3.7, x * 14.1 + 0.35, 5.6 + i * 4.4, 3.98, 'faro', bisel=0.05)
    caja(t, -15, A - 0.9, -2.0, 15, A + 1.2, 3.4, 'nervio', bisel=0.16)
    caja(t, -13.2, 0, -0.9, 13.2, 0.14, 1.9, 'nervio', bisel=0.03)          # la corredera
    for x, m in ((-11.6, 'ambar'), (11.6, 'ambar')):                          # las dos cerraduras: tarjeta y llave
        caja(t, x - 1.3, A - 0.5, 3.3, x + 1.3, A + 0.8, 3.9, 'hojaOsc', bisel=0.08)
        caja(t, x - 0.9, A - 0.1, 3.8, x + 0.9, A + 0.4, 4.0, m, bisel=0.03)


def hoja(t, lado):
    """Una de las dos hojas: la chapa, los travesaños, la franja de advertencia y su mitad del disco."""
    A = ALTO_PUERTA
    x0, x1 = 0.12, 13.3
    caja(t, min(lado * x0, lado * x1), 0.3, -0.4, max(lado * x0, lado * x1), A - 0.7, 1.4, 'hoja', bisel=0.1)
    for y in (4.6, 9.0, 13.0):
        caja(t, min(lado * (x0 + 0.9), lado * (x1 - 0.7)), y - 0.6, 1.2, max(lado * (x0 + 0.9), lado * (x1 - 0.7)), y + 0.6, 2.1, 'hojaOsc', bisel=0.08)
    for k in range(6):
        w = (x1 - x0 - 1.4) / 12
        q0 = x0 + 0.8 + k * w * 2
        q1, s = q0 + w, w * 0.9
        t.bloque([(lado * q0, 0.9, 1.2), (lado * q1, 0.9, 1.2), (lado * (q0 + s), 3.1, 1.2), (lado * (q1 + s), 3.1, 1.2),
                  (lado * q0, 0.9, 1.62), (lado * q1, 0.9, 1.62), (lado * (q0 + s), 3.1, 1.62), (lado * (q1 + s), 3.1, 1.62)], 'mostaza', bisel=0.02)
    for (ra, rb, za, zb, mat) in ((0.0, 3.5, 1.3, 2.5, 'nervio'), (2.05, 2.5, 2.4, 2.75, 'faro')):       # media cerradura
        n = 10
        for i in range(n):
            a, b = i / n * math.pi, (i + 1) / n * math.pi
            P = [(lado * math.sin(g) * q + lado * 0.1, 9.0 + math.cos(g) * q) for g in (a, b) for q in (ra, rb)]
            if ra == 0.0:
                P[0] = (lado * 0.1, 9.0 + math.cos(a) * 0.02)
                P[2] = (lado * 0.1, 9.0 - 0.02)
            t.bloque([(x, y, z) for z in (za, zb) for x, y in P], mat, bisel=0.02)


def timon(t):
    """El puesto de mando: el pie, el tablero inclinado con su pantalla y la rueda partida que se empuja
    con las dos manos."""
    caja(t, -4.9, 0, -3.6, 4.9, 0.7, 3.4, 'zocalo', bisel=0.14)
    t.bloque([(-3.9, 0.6, -3.2), (3.9, 0.6, -3.2), (-3.9, 6.6, -3.0), (3.9, 6.6, -3.0), (-3.9, 0.6, 1.2), (3.9, 0.6, 1.2), (-3.9, 5.2, 2.2), (3.9, 5.2, 2.2)], 'muebleOsc', bisel=0.2)
    for x in (-1, 1):                                            # las alas del pupitre, que envuelven a quien maneja
        t.bloque([(x * 3.6, 4.4, -3.2), (x * 4.9, 4.4, -2.0), (x * 3.6, 7.0, -3.0), (x * 4.9, 7.0, -1.9), (x * 3.6, 4.4, 2.0), (x * 4.9, 4.4, 3.4), (x * 3.6, 5.5, 2.2), (x * 4.9, 5.5, 3.4)], 'mueble', bisel=0.14)
    inclina = math.degrees(math.atan2(1.5, 5.2))
    with t.con(mover=(0, 5.9, -0.4), girar=(inclina, 0, 0)):
        caja(t, -3.7, -0.3, -2.6, 3.7, 0.2, 2.6, 'mueble', bisel=0.1)
        caja(t, -3.2, 0.1, -2.3, 3.2, 0.36, -0.5, 'pantalla', bisel=0.06)
        for i, (x, l) in enumerate(((-2.8, 3.1), (-2.8, 1.7), (-2.8, 4.0))):
            caja(t, x, 0.34, -2.0 + i * 0.46, x + l, 0.42, -1.82 + i * 0.46, 'luz', bisel=0.02)
        caja(t, 1.9, 0.34, -1.9, 2.8, 0.42, -0.9, 'ambar', bisel=0.02)
        for i in range(6):
            caja(t, -3.3 + i * 0.5, 0.1, 1.5, -2.95 + i * 0.5, 0.42, 2.0, 'rojo' if i == 1 else ('mostaza' if i == 4 else 'tubo'), bisel=0.04)
        for i, h in enumerate((0.9, 0.3, 0.6)):                   # los aceleradores
            caja(t, 1.5 + i * 0.66, 0.1, 0.5, 1.72 + i * 0.66, 0.24, 2.2, 'goma', bisel=0.02)
            caja(t, 1.42 + i * 0.66, 0.2, 0.7 + h, 1.8 + i * 0.66, 0.95, 1.1 + h, 'metal', bisel=0.06)
    caja(t, -3.4, 6.8, -3.9, 3.4, 9.0, -3.3, 'muebleOsc', bisel=0.12)               # la pantalla de rumbo, parada
    caja(t, -3.0, 7.1, -3.4, 3.0, 8.7, -3.2, 'pantalla', bisel=0.03)
    for i in range(5):
        caja(t, -2.6 + i * 1.1, 7.5, -3.26, -2.0 + i * 1.1, 7.6 + (0.7, 0.3, 0.9, 0.5, 0.2)[i], -3.14, 'luz', bisel=0.01)
    with t.con(mover=(0, 6.4, 1.1), girar=(-58, 0, 0)):                                 # la columna y la rueda
        barra(t, (0, -1.6, 0), (0, 1.3, 0), 0.5, 'metal', n=10)
        t.torno([(0, 1.1), (1.0, 1.1), (1.0, 1.7), (0.7, 1.9), (0, 1.9)], 12, 'casco', bisel=0.06)
        for x in (-1, 1):
            barra(t, (x * 0.7, 1.45, 0), (x * 2.3, 1.45, 0), 0.26, 'metal', n=8)
            p = [(x * (2.3 + 0.32 * math.cos(k)), 1.45, 1.9 * math.sin(k)) for k in (-1.3, -0.8, -0.3, 0.3, 0.8, 1.3)]
            for a, b in zip(p, p[1:]):
                barra(t, a, b, 0.42, 'goma', n=8, bisel=0.06)


def mesa_grande(t):
    """La mesa de la tripulación, de tres casillas por tres, con los bancos corridos de cualquier manera:
    el que estaba sentado se levantó sin cuidado. Ver sala.comedor, en peso.py."""
    caja(t, -12.4, 5.3, -6.2, 12.4, 6.2, 6.2, 'tablero', bisel=0.24)
    for z in (-3.7, -1.2, 1.2, 3.7):
        caja(t, -12.2, 6.12, z - 0.06, 12.2, 6.24, z + 0.06, 'tableroOsc', bisel=0.01)
    for x in (-8.8, 8.8):
        caja(t, x - 0.7, 0, -3.8, x + 0.7, 5.4, 3.8, 'muebleOsc', bisel=0.16)
        caja(t, x - 1.3, 0, -5.4, x + 1.3, 0.6, 5.4, 'zocalo', bisel=0.1)
    caja(t, -8.8, 1.6, -0.4, 8.8, 2.3, 0.4, 'muebleOsc', bisel=0.08)
    r = azar('mesa')

    def banqueta(x, z, giro, volcada=False):
        with t.con(mover=(x, 1.9 if volcada else 0, z), girar=(90 if volcada else 0, giro, 0)):
            t.torno([(0, 3.1), (1.7, 3.1), (1.85, 3.4), (1.7, 3.75), (0, 3.75)], 14, 'silla', bisel=0.08)
            t.torno([(0.28, 0.3), (0.28, 3.2)], 8, 'tubo', bisel=0.03)
            t.torno([(0, 0), (1.35, 0), (1.35, 0.25), (0.5, 0.5), (0, 0.5)], 14, 'muebleOsc', bisel=0.05)
    for x, z, g, v in ((-8.6, 9.4, 10, 0), (-2.6, 10.6, 40, 0), (3.4, 9.2, 0, 0), (9.0, 11.2, 65, 1), (-9.6, -9.6, 0, 0), (-3.4, -11.4, -50, 1), (3.0, -9.3, 20, 0), (9.2, -10.0, 0, 0)):
        banqueta(x, z, g, bool(v))
    for x, z in ((-8.0, 4.0), (-2.4, 4.3), (3.6, 4.1), (8.6, 3.6), (-8.4, -4.0), (3.0, -4.2)):     # los vasos y los platos de la última cena
        with t.con(mover=(x, 6.2, z)):
            t.torno([(0, 0), (1.1, 0), (1.6, 0.26), (1.54, 0.36), (1.0, 0.14), (0, 0.12)], 14, 'blanco', liso=True)
        with t.con(mover=(x + 2.1, 6.2, z * 0.84 + r.uniform(-0.2, 0.2)), girar=(0, 20, 90 if x in (8.6, -8.4) else 0)):
            t.torno([(0, 0), (0.46, 0), (0.56, 1.4), (0.48, 1.4), (0.4, 0.16), (0, 0.16)], 10, 'lata', liso=True)
    with t.con(mover=(-1.0, 6.2, 0.2), girar=(0, 12, 0)):                          # el plano de la nave, extendido, con dos pesos
        caja(t, -3.6, 0, -2.3, 3.6, 0.1, 2.3, 'papel', bisel=0.02)
        for k in range(4):
            caja(t, -3.0, 0.09, -1.6 + k * 0.9, 3.0 - k * 0.5, 0.14, -1.5 + k * 0.9, 'azul', bisel=0.0)
        for x, z in ((-3.1, -1.8), (3.1, 1.8)):
            caja(t, x - 0.4, 0.08, z - 0.4, x + 0.4, 0.8, z + 0.4, 'muebleOsc', bisel=0.06)


def tarjeta(t):
    """La tarjeta del capitán, con su cordón. En el juego gira apenas sobre el piso."""
    with t.con(mover=(0, 0.3, 0), girar=(14, 0, 0)):
        caja(t, -1.9, 0, -1.2, 1.9, 0.26, 1.2, 'plastico', bisel=0.1)
        caja(t, -1.9, 0.2, -0.95, 1.9, 0.32, -0.45, 'cinta', bisel=0.02)
        caja(t, -1.5, 0.2, 0.0, -0.5, 0.34, 0.9, 'ambar', bisel=0.03)
        for k in range(2):
            caja(t, -0.1, 0.2, 0.1 + k * 0.45, 1.4, 0.32, 0.28 + k * 0.45, 'casco', bisel=0.01)
    p = [(1.7 + 0.9 * math.sin(k * 0.8) + k * 0.1, 0.22, -0.9 - 1.3 * (1 - math.cos(k * 0.8)) * 0.8) for k in range(7)]
    for a, b in zip(p, p[1:]):
        barra(t, a, b, 0.14, 'rojo', n=5, bisel=0.02)


def llave(t):
    """La llave de Duarte: de las viejas, de bronce, con el diente ancho."""
    with t.con(mover=(0, 0.45, 0)):
        for i in range(10):
            a, b = i / 10 * TAU, (i + 1) / 10 * TAU
            barra(t, (-1.9 + math.cos(a) * 0.95, 0, math.sin(a) * 0.95), (-1.9 + math.cos(b) * 0.95, 0, math.sin(b) * 0.95), 0.28, 'bronce', n=7, bisel=0.04)
        barra(t, (-1.0, 0, 0), (2.5, 0, 0), 0.3, 'bronce', n=8, bisel=0.04)
        barra(t, (-0.7, 0, 0), (-0.3, 0, 0), 0.5, 'bronce', n=8, bisel=0.04)
        for x, l in ((1.3, 1.1), (1.9, 0.8), (2.4, 1.2)):
            caja(t, x - 0.2, -0.16, 0.0, x + 0.2, 0.16, l, 'bronce', bisel=0.04)


MOTIN = {
    'bovedaMarco': (marco, 512, (0, 8, 0), 110),
    'bovedaIzq': (lambda t: hoja(t, -1), 512, (-6, 8, 0), 90), 'bovedaDer': (lambda t: hoja(t, 1), 512, (6, 8, 0), 90),
    'timon': (timon, 512, (0, 4.5, 0), 56), 'mesaGrande': (mesa_grande, 1024, (0, 3, 0), 110),
    'tarjeta': (tarjeta, 256, (0, 0.4, 0), 22), 'llave': (llave, 256, (0, 0.4, 0), 22),
}


def hacer(look):
    fn, tam, centro, dist = MOTIN[look]
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **dict(DE_PUERTA, **dict(DE_MUEBLES, **PINTURAS)))))
    t.poda_exacta = True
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
    print('motin:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/motin.py'), flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in MOTIN]
    if '--lista' in sys.argv or not looks:
        print(' '.join(MOTIN))
    for look in looks:
        hacer(look)
