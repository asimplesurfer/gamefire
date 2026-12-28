"""Lena, la cartógrafa: busto de madera pintada sobre una peana torneada.

    python3 tools/tallas/lena.py --fotos <carpeta>     # vistas de prueba
    python3 tools/tallas/lena.py                       # hornea y escribe src/art/tallas/lena.js
    python3 tools/tallas/lena.py --prueba              # lo mismo, rápido y en borrador
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import TAU, Taller, rrect, suave  # noqa: E402  (carga Blender)
from mathutils import Vector  # noqa: E402

# Todo sale del mismo taco: cada color es una pintura más o menos cubritiva sobre la
# misma madera. El pelo va del mismo azul que los ojos.
AZUL = '#5a63a8'
PALETA = {
    'nogal': dict(color='#a8632f', cubre=0.88, veta=0.6, gasto=0.3),
    'oro': dict(color='#e39a35', cubre=0.9, veta=0.35, gasto=0.4, rugoso=0.42),
    'crema': dict(color='#f3dca6', cubre=0.82, veta=0.4, gasto=0.3),
    'tunica': dict(color='#553621', cubre=0.9, veta=0.45, gasto=0.3),
    'piel': dict(color='#d3a268', cubre=0.82, veta=0.18, gasto=0.1),
    'oreja': dict(color='#b47f4d', cubre=0.85, veta=0.2, gasto=0.1),
    'pelo': dict(color=AZUL, cubre=1, veta=0.4, gasto=0.08, hebra=(0.55, 0.56, 0.58)),
    'iris': dict(color=AZUL, cubre=1, veta=0.12, gasto=0.05, hebra=(0.55, 0.56, 0.58), rugoso=0.35),
    'irisOsc': dict(color='#3a3656', cubre=0.96, veta=0.12, gasto=0.05, rugoso=0.35),
    'irisClaro': dict(color='#8f97ca', cubre=0.96, veta=0.12, gasto=0.05, rugoso=0.35),
    'ceja': dict(color='#3b2f36', cubre=0.96, veta=0.15, gasto=0.08),
    'brillo': dict(color='#f4e8cc', cubre=0.97, veta=0.05, gasto=0, rugoso=0.3),
}


def anillo(y, rx, rz, n=10, f=0.5):
    return [(math.sin((i + f) / n * TAU) * rx, y, math.cos((i + f) / n * TAU) * rz) for i in range(n)]


def peana(t):
    """Igual para todas las piezas: pie ancho, aro de latón, cintura y copa."""
    t.torno([(2.8, 0), (3, 0.2), (3, 1.2), (2.86, 1.48), (2.6, 1.6)], 48, 'nogal', liso=True, bisel=0.06, angulo=20)
    t.torno([(2.5, 1.56), (2.66, 1.66), (2.66, 2.08), (2.5, 2.18)], 48, 'oro', liso=True, bisel=0.04, angulo=20)
    t.torno([(2.4, 2.12), (2.18, 2.3), (1.88, 2.6), (1.78, 2.9), (1.88, 3.16), (2.15, 3.4), (2.42, 3.54), (2.52, 3.68), (2.5, 3.84), (2.36, 3.9), (0, 3.9)], 48, 'nogal', liso=True)
    t.bloque([(0, 3.3, 2.06), (0, 2.5, 2.03), (-0.42, 2.9, 1.8), (0.42, 2.9, 1.8), (0, 2.9, 2.22), (0, 2.9, 1.3)], 'oro', bisel=0.03)


# ---------- el busto ----------

TUN = [(3.8, 2.5, 2.05), (4.25, 2.72, 2.22), (5.1, 2.1, 1.75), (6, 1.05, 1)]


def tunica_z(x, y):
    i = 0
    while i < len(TUN) - 2 and y > TUN[i + 1][0]:
        i += 1
    a, b = TUN[i], TUN[i + 1]
    k = (y - a[0]) / (b[0] - a[0])
    rx, rz = a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k
    return rz * math.sqrt(max(0.05, 1 - (x / rx) ** 2)) * 0.975


def busto(t):
    t.tramo([anillo(y, rx, rz) for y, rx, rz in TUN], 'tunica', bisel=0.05)
    # el pecho: tira y arco de latón
    t.calco(tunica_z, [(-0.16, 4.58), (0.16, 4.58), (0.16, 5.66), (-0.16, 5.66)], 'oro', alto=0.09, bisel=0.03)
    t.calco(tunica_z, [(-0.86, 4.3), (0.86, 4.3), (0.86, 4.62), (-0.86, 4.62)], 'oro', alto=0.09, bisel=0.03)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(tunica_z, [(0.86, 3.86), (1.12, 3.86), (0.86, 4.4), (0.6, 4.4)], 'oro', alto=0.09, bisel=0.03)

    # la capa: un manto facetado que cae sobre la copa de la peana, abierto adelante y
    # con el canto de latón
    manto = [(3.66, 2.98, 2.52, 29), (4.15, 3.2, 2.72, 27), (5, 2.8, 2.38, 20), (5.55, 2.2, 1.95, 13), (5.85, 1.8, 1.65, 7)]
    t.cinta([(y, rx, rz, a, 360 - a) for y, rx, rz, a in manto], 9, 'crema', grosor=0.5, bisel=0.08)
    t.cinta([(y, rx + 0.07, rz + 0.07, a - 1.5, a + 7.5) for y, rx, rz, a in manto], 1, 'oro', grosor=0.6, bisel=0.03)
    t.cinta([(y, rx + 0.07, rz + 0.07, 360 - a - 7.5, 360 - a + 1.5) for y, rx, rz, a in manto], 1, 'oro', grosor=0.6, bisel=0.03)

    # cuello de la capa, broche, y el cuello
    t.torno([(1.2, 5.7), (1.9, 5.63), (2.14, 5.95), (2.02, 6.37), (1.55, 6.6), (1.05, 6.5)], 10, 'crema', ez=0.92, fase=18, bisel=0.08)
    ocho = [(math.sin((i + 0.5) / 8 * TAU) * 0.52, math.cos((i + 0.5) / 8 * TAU) * 0.52) for i in range(8)]
    with t.con(mover=(0, 6.02, 1.78), girar=(-10, 0, 0)):
        t.placa(ocho, 0, 0.4, 'oro', bisel=0.1)
    t.torno([(0.5, 5.95), (1.02, 6.05), (1, 6.47), (0.38, 6.52)], 10, 'crema', bisel=0.04)   # cerrado contra el cuello: el hueco se leía como una boca
    t.tramo([anillo(5.95, 0.52, 0.52, 12), anillo(7.4, 0.44, 0.44, 12)], 'oreja', tapas=False, liso=True)


# ---------- la cabeza ----------

CAB = dict(c=(0, 9.05, 0.2), rx=2.25, ry=2.15, rz=1.98, n=2.5)


def perfil(s):
    return max(0.0, 1 - s ** 2.5) ** (1 / 2.5) if s >= 0 else max(0.0, 1 - (-s) ** 2.1) ** (1 / 2.3)


def campana(x, y, cx, cy, sx, sy):
    return math.exp(-(((x - cx) / sx) ** 2 + ((y - cy) / sy) ** 2))


def relieve(x, y):
    """Cuánto sale o entra la cara en cada punto: mejillas, cuencas y frente (sin nariz)."""
    ax = abs(x)
    d = 0.08 * campana(ax, y, 1.35, 7.7, 0.6, 0.5)
    d -= 0.07 * campana(ax, y, 1.02, 8.3, 0.62, 0.6)
    d += 0.03 * campana(x, y, 0, 9.15, 1.6, 0.35)
    return d


def cara_z(x, y):
    c = perfil((y - CAB['c'][1]) / CAB['ry'])
    q = c ** CAB['n'] - (abs(x) / CAB['rx']) ** CAB['n']
    return CAB['c'][2] + CAB['rz'] * max(1e-4, q) ** (1 / CAB['n']) + relieve(x, y)


def cabeza(t):
    NU, NV, e = 72, 44, 2 / CAB['n']
    pot = lambda v: math.copysign(abs(v) ** e, v)

    def huevo(u, v):
        s = -math.cos(math.pi * v)
        c, a = perfil(s), u * TAU
        ancho = CAB['rx'] * (1 - 0.14 * suave(-0.15, -0.95, s))     # la mandíbula se afina
        return Vector((CAB['c'][0] + ancho * c * pot(math.sin(a)), CAB['c'][1] + CAB['ry'] * s, CAB['c'][2] + CAB['rz'] * c * pot(math.cos(a))))

    pts = []
    for j in range(NV + 1):
        fila = []
        for i in range(NU):
            u, v = i / NU, j / NV
            p = huevo(u, v)
            if 0 < j < NV:
                d = 0.004
                n = (huevo(u + d, v) - huevo(u - d, v)).cross(huevo(u, v + d) - huevo(u, v - d)).normalized()
                if n.dot(p - Vector(CAB['c'])) < 0:
                    n = -n
                p = p + n * relieve(p.x, p.y) * suave(0.15, 0.6, n.z)
            fila.append(tuple(p))
        pts.append(fila)
    t.malla(pts, 'piel', liso=True)

    for espejo in (False, True):
        with t.con(espejo=espejo):
            # el ojo, en capas: iris, sombra del párpado, reflejo de abajo y brillo
            t.calco(cara_z, rrect(0.6, 7.74, 1.46, 8.76, 0.16), 'iris', alto=0.03)
            t.calco(cara_z, rrect(0.6, 8.34, 1.46, 8.76, 0.12), 'irisOsc', alto=0.045)
            t.calco(cara_z, rrect(0.68, 7.8, 1.38, 8.02, 0.1), 'irisClaro', alto=0.045)
            t.calco(cara_z, rrect(1.1, 8.4, 1.32, 8.62, 0.06, 2), 'brillo', alto=0.065, anillos=2)
            # una sola ceja sobre el ojo: pareja, apenas más alta hacia afuera (la cara se curva
            # y si no parece caída) y con el lomo redondeado; ni enojada ni triste
            t.calco(cara_z, [(0.46, 9.0), (1.8, 9.07), (1.85, 9.21), (1.5, 9.29), (0.95, 9.27), (0.46, 9.19)], 'ceja', alto=0.09, bisel=0.03)
            # oreja en punta, con su hueco
            t.bloque([(-1.9, 9.15, 0.62), (-1.9, 8.05, 0.5), (-1.9, 8.25, -0.35), (-1.9, 9.1, -0.4), (-3.2, 9.15, -0.28), (-2.5, 8.42, 0.14), (-2.45, 9.1, 0.28)], 'piel', bisel=0.06)
            t.bloque([(-2.02, 8.95, 0.5), (-2.02, 8.35, 0.44), (-2.9, 9.02, -0.05), (-2.45, 8.55, 0.25), (-2.2, 8.7, 0.1)], 'oreja', bisel=0.03)


# ---------- el pelo ----------

def gajo(t, a, b, ra, rb, mat, fase=0.0, n=5, bisel=0.12):
    """Taco de coleta: un huso facetado entre dos puntos."""
    a, b = Vector(a), Vector(b)
    eje = (b - a).normalized()
    u = eje.cross(Vector((0.3, 0.2, 1))).normalized()
    v = eje.cross(u)
    largo = (b - a).length
    pts = [tuple(a - eje * ra * 0.5), tuple(b + eje * rb * 0.5)]
    for k, (f, r) in enumerate(((0.12, ra * 0.92), (0.55, max(ra, rb) * 1.04), (0.92, rb * 0.82))):
        c = a + eje * largo * f
        for i in range(n):
            g = (i + fase + k * 0.5) / n * TAU
            pts.append(tuple(c + u * math.cos(g) * r + v * math.sin(g) * r * 0.8))
    t.bloque(pts, mat, bisel=bisel)


def pelo(t):
    t.melena(
        centro=(0, 9.95, -0.5), radios=(3, 2.85, 2.9), mat='pelo',
        valles=[(-162, 101), (-124, 107), (-79, 111), (-50, 105), (-23, 99), (0, 93), (24, 99), (52, 105), (80, 111), (125, 107), (163, 101)],
        puntas=[(-2, 6.8, -3), (-3.3, 7.4, -0.9), (-2.6, 6.3, 1.3), (-1.75, 9.45, 1.9), (-0.6, 9.85, 2.4),
                (0.66, 9.75, 2.4), (1.8, 9.4, 1.9), (2.7, 6.05, 1.3), (3.35, 7.2, -0.9), (2.05, 6.7, -3), (0, 6.6, -3.3)])

    # la coleta, a un costado: un aro de latón y una cascada de tacos, uno detrás de otro
    with t.con(mover=(-0.52, 13.17, -2.11), girar=(-50, 35, 0)):
        t.torno([(0.5, -0.5), (0.98, -0.48), (1.1, -0.22), (1.1, 0.22), (0.98, 0.48), (0.5, 0.5)], 8, 'oro', bisel=0.08)
        t.tramo([anillo(-1.2, 0.7, 0.7, 6), anillo(1, 0.8, 0.8, 6)], 'pelo')
    nudos = [(-0.74, 13.4, -2.42, 1), (-1.9, 13.75, -3.6, 1.7), (-3.05, 11.9, -4.5, 1.8), (-3.1, 9.2, -4.3, 1.55), (-2.65, 7, -3.75, 1.15), (-2.3, 5.9, -3.3, 0.8)]
    for i in range(len(nudos) - 1):
        gajo(t, nudos[i][:3], nudos[i + 1][:3], nudos[i][3], nudos[i + 1][3], 'pelo', fase=i * 0.37)


def construir():
    t = Taller(PALETA)
    peana(t)
    busto(t)
    # la cabeza va apenas echada hacia atrás, para que la cara se vea desde arriba
    with t.con(mover=(0, 6.95, 0.1), girar=(-16, 0, 0)):
        with t.con(mover=(0, -7.1, -0.1)):
            cabeza(t)
            pelo(t)
    t.iluminar()
    return t


if __name__ == '__main__':
    t = construir()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        t.foto(os.path.join(carpeta, 'frente.png'), giro=0, cabeceo=10)
        t.foto(os.path.join(carpeta, 'tres.png'), giro=-32, cabeceo=12)
        t.foto(os.path.join(carpeta, 'juego.png'), giro=0, cabeceo=48)
        t.foto(os.path.join(carpeta, 'atras.png'), giro=180, cabeceo=30)
        t.foto(os.path.join(carpeta, 'cara.png'), giro=8, cabeceo=6, dist=30, centro=(0.3, 8.9, 0.6), tam=(560, 640))
    else:
        import tempfile
        raiz = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
        tmp = sys.argv[sys.argv.index('--tmp') + 1] if '--tmp' in sys.argv else tempfile.mkdtemp()
        retrato = os.path.join(tmp, 'retrato.png')
        t.foto(retrato, giro=-20, cabeceo=7, dist=34, centro=(-0.35, 9.2, 0.2), tam=(320, 320), muestras=96)
        prueba = dict(tam=256, muestras=4) if '--prueba' in sys.argv else {}
        textura = t.hornear(os.path.join(tmp, 'textura.png'), densas=('piel', 'oreja', 'iris', 'irisOsc', 'irisClaro', 'ceja', 'brillo'), **prueba)
        print('pieza:', t.exportar(os.path.join(raiz, 'src', 'art', 'tallas', 'lena.js'), textura, retrato, 'tools/tallas/lena.py'))
