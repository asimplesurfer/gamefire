"""Lo que comparten las piezas del elenco: la peana, el torso, la cabeza con su cara, las
bandas y casquetes que siguen la forma de la cabeza, y el final de cada script (fotos de
prueba, o el horneado y el módulo que carga el juego).

Lena tiene su propio script (lena.py), anterior a este; las medidas son las mismas, así
que las piezas quedan de la misma familia.

Las medidas van en décimas de casilla, con y hacia arriba y el frente en +z.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import TAU, Taller, rrect, suave  # noqa: E402  (carga Blender)
from mathutils import Vector  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# Regla del juego: las piezas no llevan el arma tallada; el arma se muestra como un icono
# en la interfaz, al lado de la vida. Con --armas se tallan igual (lanzas, arcos,
# herramientas…), para sacar fotos de referencia. Los escudos y lo demás que cargan quedan.
ARMAS = '--armas' in sys.argv

# Pinturas que usa cualquier pieza. Todo sale del mismo taco: cada color es una pintura
# más o menos cubritiva sobre la misma madera.
COMUNES = {
    'nogal': dict(color='#a8632f', cubre=0.88, veta=0.6, gasto=0.3),
    'ebano': dict(color='#2c2423', cubre=0.97, veta=0.45, gasto=0.1),
    'pino': dict(color='#c99a62', cubre=0.6, veta=0.6, gasto=0.25),
    'oro': dict(color='#e39a35', cubre=0.9, veta=0.35, gasto=0.4, rugoso=0.42),
    'acero': dict(color='#aab2bb', cubre=0.92, veta=0.3, gasto=0.3, rugoso=0.4, hebra=(0.5, 0.5, 0.52)),
    'hierro': dict(color='#5f6672', cubre=0.92, veta=0.3, gasto=0.3, rugoso=0.45, hebra=(0.5, 0.5, 0.52)),
    'cuero': dict(color='#7c5235', cubre=0.9, veta=0.45, gasto=0.3),
    'lino': dict(color='#e3d5b8', cubre=0.84, veta=0.4, gasto=0.3),
    'piel': dict(color='#d3a268', cubre=0.82, veta=0.18, gasto=0.1),
    'oreja': dict(color='#b47f4d', cubre=0.85, veta=0.2, gasto=0.1),
    'ceja': dict(color='#3b2f36', cubre=0.96, veta=0.15, gasto=0.08),
    'brillo': dict(color='#f4e8cc', cubre=0.97, veta=0.05, gasto=0, rugoso=0.3),
}
CARA = ('piel', 'oreja', 'iris', 'irisOsc', 'irisClaro', 'ceja', 'brillo')     # lo que merece más textura


def pintura(c, **o):
    return dict(dict(color=c, cubre=0.9, veta=0.45, gasto=0.3), **o)


def ojo(c, osc, claro):
    """Las tres pinturas de un iris."""
    o = dict(cubre=0.96, veta=0.12, gasto=0.05, rugoso=0.35)
    return {'iris': dict(o, color=c), 'irisOsc': dict(o, color=osc), 'irisClaro': dict(o, color=claro)}


def anillo(y, rx, rz, n=10, f=0.5):
    return [(math.sin((i + f) / n * TAU) * rx, y, math.cos((i + f) / n * TAU) * rz) for i in range(n)]


# ---------- la peana ----------

def peana(t, madera='nogal', aro='oro', gema='oro'):
    """Igual para todas las piezas: pie ancho, aro, cintura y copa. La madera y el aro
    dicen de qué lado juega la pieza."""
    t.torno([(2.8, 0), (3, 0.2), (3, 1.2), (2.86, 1.48), (2.6, 1.6)], 48, madera, liso=True, bisel=0.06, angulo=20)
    t.torno([(2.5, 1.56), (2.66, 1.66), (2.66, 2.08), (2.5, 2.18)], 48, aro, liso=True, bisel=0.04, angulo=20)
    t.torno([(2.4, 2.12), (2.18, 2.3), (1.88, 2.6), (1.78, 2.9), (1.88, 3.16), (2.15, 3.4), (2.42, 3.54), (2.52, 3.68), (2.5, 3.84), (2.36, 3.9), (0, 3.9)], 48, madera, liso=True)
    if gema:
        t.bloque([(0, 3.3, 2.06), (0, 2.5, 2.03), (-0.42, 2.9, 1.8), (0.42, 2.9, 1.8), (0, 2.9, 2.22), (0, 2.9, 1.3)], gema, bisel=0.03)


# ---------- el torso ----------

TUN = [(3.8, 2.5, 2.05), (4.25, 2.72, 2.22), (5.1, 2.1, 1.75), (6, 1.05, 1)]


def sobre_torso(tun=TUN):
    """La superficie del frente del torso, z(x, y), para calcarle cosas encima."""
    def z(x, y):
        i = 0
        while i < len(tun) - 2 and y > tun[i + 1][0]:
            i += 1
        a, b = tun[i], tun[i + 1]
        k = (y - a[0]) / (b[0] - a[0])
        rx, rz = a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k
        return rz * math.sqrt(max(0.05, 1 - (x / rx) ** 2)) * 0.975
    return z


def torso(t, mat, tun=TUN):
    t.tramo([anillo(y, rx, rz) for y, rx, rz in tun], mat, bisel=0.05)


def cuello(t, mat='oreja'):
    t.tramo([anillo(5.95, 0.52, 0.52, 12), anillo(7.4, 0.44, 0.44, 12)], mat, tapas=False, liso=True)


MANTO = [(3.66, 2.98, 2.52, 29), (4.15, 3.2, 2.72, 27), (5, 2.8, 2.38, 20), (5.55, 2.2, 1.95, 13), (5.85, 1.8, 1.65, 7)]


def manto(t, mat, niveles=MANTO, canto=None, m=9, grosor=0.5):
    """Capa facetada que cae sobre la copa de la peana, abierta adelante."""
    t.cinta([(y, rx, rz, a, 360 - a) for y, rx, rz, a in niveles], m, mat, grosor=grosor, bisel=0.08)
    if canto:
        t.cinta([(y, rx + 0.07, rz + 0.07, a - 1.5, a + 7.5) for y, rx, rz, a in niveles], 1, canto, grosor=grosor + 0.1, bisel=0.03)
        t.cinta([(y, rx + 0.07, rz + 0.07, 360 - a - 7.5, 360 - a + 1.5) for y, rx, rz, a in niveles], 1, canto, grosor=grosor + 0.1, bisel=0.03)


# ---------- la cabeza ----------

class Cabeza:
    """Un huevo de base casi cuadrada, con la mandíbula afinada y un relieve suave en la
    cara (mejillas, cuencas y frente; sin nariz ni boca)."""

    def __init__(self, c=(0, 9.05, 0.2), rx=2.25, ry=2.15, rz=1.98, n=2.5, mandibula=0.14):
        self.c, self.rx, self.ry, self.rz, self.n, self.mandibula = c, rx, ry, rz, n, mandibula

    @staticmethod
    def perfil(s):
        return max(0.0, 1 - s ** 2.5) ** (1 / 2.5) if s >= 0 else max(0.0, 1 - (-s) ** 2.1) ** (1 / 2.3)

    def relieve(self, x, y):
        ax, cy = abs(x), self.c[1]
        camp = lambda px, py, cx0, cy0, sx, sy: math.exp(-(((px - cx0) / sx) ** 2 + ((py - cy0) / sy) ** 2))
        d = 0.08 * camp(ax, y, 1.35, cy - 1.35, 0.6, 0.5)
        d -= 0.07 * camp(ax, y, 1.02, cy - 0.75, 0.62, 0.6)
        d += 0.03 * camp(x, y, 0, cy + 0.1, 1.6, 0.35)
        return d

    def z(self, x, y):
        """El frente de la cara, para calcarle los ojos y las cejas."""
        c = self.perfil((y - self.c[1]) / self.ry)
        q = c ** self.n - (abs(x) / self.rx) ** self.n
        return self.c[2] + self.rz * max(1e-4, q) ** (1 / self.n) + self.relieve(x, y)

    def _pot(self, v):
        return math.copysign(abs(v) ** (2 / self.n), v)

    def huevo(self, u, v):
        s = -math.cos(math.pi * v)
        c, a = self.perfil(s), u * TAU
        ancho = self.rx * (1 - self.mandibula * suave(-0.15, -0.95, s))
        return Vector((self.c[0] + ancho * c * self._pot(math.sin(a)), self.c[1] + self.ry * s, self.c[2] + self.rz * c * self._pot(math.cos(a))))

    def contorno(self, y, k=1.0, n=28, a0=-180.0, a1=180.0, dz=0.0):
        """La vuelta de la cabeza a la altura y, agrandada k veces: por donde pasa una
        vincha, el ala de un casco o el borde de una capucha. De a0 a a1 grados (0 = frente)."""
        s = max(-0.999, min(0.999, (y - self.c[1]) / self.ry))
        c = self.perfil(s)
        ancho = self.rx * (1 - self.mandibula * suave(-0.15, -0.95, s))
        cerrada = a1 - a0 >= 360
        pts = []
        for i in range(n if cerrada else n + 1):
            a = math.radians(a0 + (a1 - a0) * i / n)
            pts.append((self.c[0] + ancho * c * self._pot(math.sin(a)) * k, y, self.c[2] + dz + self.rz * c * self._pot(math.cos(a)) * k))
        return pts

    def tallar(self, t, mat='piel', nu=72, nv=44):
        pts = []
        centro = Vector(self.c)
        for j in range(nv + 1):
            fila = []
            for i in range(nu):
                u, v = i / nu, j / nv
                p = self.huevo(u, v)
                if 0 < j < nv:
                    d = 0.004
                    n = (self.huevo(u + d, v) - self.huevo(u - d, v)).cross(self.huevo(u, v + d) - self.huevo(u, v - d)).normalized()
                    if n.dot(p - centro) < 0:
                        n = -n
                    p = p + n * self.relieve(p.x, p.y) * suave(0.15, 0.6, n.z)
                fila.append(tuple(p))
            pts.append(fila)
        t.malla(pts, mat, liso=True)


def ojos(t, cab, x=(0.6, 1.46), y=(7.74, 8.76), ceja=None, parpado=0.42, brillo=True, radio=0.16):
    """Los dos ojos, en capas: iris, sombra del párpado, reflejo de abajo y brillo; y una
    sola ceja gruesa encima de cada uno. Las alturas son absolutas (la cara de siempre
    tiene el centro en y = 9.05)."""
    x0, x1 = x
    y0, y1 = y
    alto = y1 - y0
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(cab.z, rrect(x0, y0, x1, y1, radio), 'iris', alto=0.03)
            t.calco(cab.z, rrect(x0, y1 - alto * parpado, x1, y1, radio * 0.75), 'irisOsc', alto=0.045)
            t.calco(cab.z, rrect(x0 + 0.08, y0 + 0.06, x1 - 0.08, y0 + 0.06 + alto * 0.22, radio * 0.6), 'irisClaro', alto=0.045)
            if brillo:
                t.calco(cab.z, rrect(x1 - 0.36, y1 - alto * 0.36, x1 - 0.14, y1 - alto * 0.36 + 0.22, 0.06, 2), 'brillo', alto=0.065, anillos=2)
            if ceja:
                t.calco(cab.z, ceja, 'ceja', alto=0.09, bisel=0.03)


CEJA_SUAVE = [(0.36, 8.56 + 0.34), (1.52, 8.78 + 0.34), (1.8, 8.9 + 0.34), (1.9, 9.2 + 0.3), (1.52, 9.1 + 0.34), (0.4, 8.86 + 0.34)]


def orejas(t, cab=None, punta=False):
    for espejo in (False, True):
        with t.con(espejo=espejo):
            if punta:
                t.bloque([(-1.9, 9.15, 0.62), (-1.9, 8.05, 0.5), (-1.9, 8.25, -0.35), (-1.9, 9.1, -0.4), (-3.2, 9.15, -0.28), (-2.5, 8.42, 0.14), (-2.45, 9.1, 0.28)], 'piel', bisel=0.06)
                t.bloque([(-2.02, 8.95, 0.5), (-2.02, 8.35, 0.44), (-2.9, 9.02, -0.05), (-2.45, 8.55, 0.25), (-2.2, 8.7, 0.1)], 'oreja', bisel=0.03)
            else:
                t.bloque([(-1.9, 9.1, 0.5), (-1.9, 8.15, 0.42), (-1.9, 8.3, -0.3), (-1.9, 9.05, -0.35), (-2.55, 9.0, -0.12), (-2.5, 8.4, 0.12), (-2.42, 8.95, 0.3)], 'piel', bisel=0.08)
                t.bloque([(-2.02, 8.9, 0.42), (-2.02, 8.4, 0.36), (-2.44, 8.86, 0.02), (-2.36, 8.52, 0.2)], 'oreja', bisel=0.03)


# ---------- lo que va sobre la cabeza ----------

def banda(t, cab, y0, y1, mat, k=1.05, n=28, a0=-180.0, a1=180.0, grosor=0.16, pasos=2, **o):
    """Una tira que rodea la cabeza entre dos alturas (vincha, correa de antiparras)."""
    filas = [cab.contorno(y0 + (y1 - y0) * i / pasos, k, n, a0, a1) for i in range(pasos + 1)]
    return t.malla(filas, mat, cerrada=a1 - a0 >= 360, grosor=grosor, ref=cab.c, bisel=o.pop('bisel', 0.04), **o)


def casquete(t, cab, niveles, mat, n=20, a0=-180.0, a1=180.0, tapa=None, grosor=0.0, fase=0.0, **o):
    """Una cáscara que sigue la cabeza: niveles [(y, k, dz), …] de abajo hacia arriba. Con
    tapa=(y) se cierra en una punta. Sirve para gorras, cascos, capuchas y pañuelos."""
    cerrada = a1 - a0 >= 360
    filas = [cab.contorno(y, k, n, a0 + fase, a1 + fase, dz) for y, k, dz in niveles]
    if tapa is not None and cerrada:
        anillos = filas + [[(cab.c[0], tapa, cab.c[2] + niveles[-1][2])] * n]
        return t.tramo(anillos, mat, tapas=True, bisel=o.pop('bisel', 0.08), **o)
    return t.malla(filas, mat, cerrada=cerrada, grosor=grosor or 0.2, ref=cab.c, bisel=o.pop('bisel', 0.06), **o)


def pua(t, base, punta, r, mat, n=4, giro=0.0, chato=0.7, bisel=0.08):
    """Un mechón parado: una cuña facetada desde un pie ancho hasta su punta."""
    a, b = Vector(base), Vector(punta)
    eje = (b - a).normalized()
    u = eje.cross(Vector((0.31, 0.22, 0.93))).normalized()
    v = eje.cross(u)
    pts = [tuple(b), tuple(a - eje * r * 0.6)]
    for i in range(n):
        g = (i + giro) / n * TAU
        pts.append(tuple(a + u * math.cos(g) * r + v * math.sin(g) * r * chato))
    medio = a.lerp(b, 0.45)
    for i in range(n):
        g = (i + giro + 0.5) / n * TAU
        pts.append(tuple(medio + u * math.cos(g) * r * 0.62 + v * math.sin(g) * r * 0.62 * chato))
    t.bloque(pts, mat, bisel=bisel)


def gajo(t, a, b, ra, rb, mat, fase=0.0, n=5, bisel=0.12):
    """Un huso facetado entre dos puntos (coletas, atados, mangos)."""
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


def vara(t, a, b, r, mat, n=6, bisel=0.03):
    """Un palo recto entre dos puntos (astas, arcos, mangos)."""
    a, b = Vector(a), Vector(b)
    eje = (b - a).normalized()
    u = eje.cross(Vector((0.3, 0.2, 1))).normalized()
    v = eje.cross(u)
    aro = lambda c: [tuple(c + u * math.cos(i / n * TAU) * r + v * math.sin(i / n * TAU) * r) for i in range(n)]
    t.tramo([aro(a), aro(b)], mat, bisel=bisel)


# ---------- armar la cabeza inclinada ----------

def con_cabeza(t, escala=1.0):
    """La cabeza va apenas echada hacia atrás, para que la cara se vea desde arriba."""
    import contextlib

    @contextlib.contextmanager
    def ctx():
        with t.con(mover=(0, 6.95, 0.1), girar=(-16, 0, 0)):
            with t.con(mover=(0, -7.1, -0.1)):
                yield
    return ctx()


# ---------- el final de cada script ----------

def principal(nombre, construir, densas=CARA, retrato=None, juego=None, hornear=None):
    """--fotos <carpeta> saca vistas de prueba; sin eso, hornea y escribe el módulo del juego.

    --borrador las saca chicas y rápidas; --prueba hornea en borrador; --grande saca solo el
    retrato, a 960 píxeles, para la ficha de detalle (godot/art/retratos/grande).
    """
    t = construir()
    t.iluminar()
    args = sys.argv
    if '--fotos' in args:
        carpeta = args[args.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=12, tam=(330, 480)) if '--borrador' in args else {}
        vistas = dict(frente=dict(giro=0, cabeceo=10), tres=dict(giro=-32, cabeceo=12), juego=dict(giro=0, cabeceo=48), atras=dict(giro=180, cabeceo=30), lado=dict(giro=90, cabeceo=12))
        cuales = args[args.index('--vistas') + 1].split(',') if '--vistas' in args else ['frente', 'tres', 'juego', 'atras']
        for v in cuales:
            t.foto(os.path.join(carpeta, f'{nombre}-{v}.png'), **dict(vistas[v], **(juego or {})), **b)
        if '--cara' in args:
            t.foto(os.path.join(carpeta, f'{nombre}-cara.png'), giro=8, cabeceo=6, dist=30, centro=(0.3, 8.9, 0.6), tam=(560, 640))
        return t
    if '--grande' in args:
        # el mismo retrato, para verlo a media pantalla en la ficha de detalle
        ruta = os.path.join(RAIZ, 'godot', 'art', 'retratos', 'grande', nombre + '.webp')
        os.makedirs(os.path.dirname(ruta), exist_ok=True)
        t.foto(ruta + '.png', **dict(dict(giro=-20, cabeceo=7, dist=34, centro=(-0.35, 9.2, 0.2)), **dict(retrato or {}, tam=(960, 960), muestras=40)))
        from PIL import Image
        Image.open(ruta + '.png').save(ruta, quality=88, method=6)
        os.remove(ruta + '.png')
        print('retrato grande:', ruta, os.path.getsize(ruta))
        return t
    import tempfile
    tmp = args[args.index('--tmp') + 1] if '--tmp' in args else tempfile.mkdtemp()
    os.makedirs(tmp, exist_ok=True)
    foto = os.path.join(tmp, f'{nombre}-retrato.png')
    t.foto(foto, **dict(dict(giro=-20, cabeceo=7, dist=34, centro=(-0.35, 9.2, 0.2), tam=(320, 320), muestras=96), **(retrato or {})))
    horno = dict(tam=256, muestras=4) if '--prueba' in args else (hornear or {})
    textura = t.hornear(os.path.join(tmp, f'{nombre}-textura.png'), densas=densas, **horno)
    print('pieza:', nombre, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', nombre + '.js'), textura, foto, f'tools/tallas/{os.path.basename(sys.argv[0])}'))
    return t
