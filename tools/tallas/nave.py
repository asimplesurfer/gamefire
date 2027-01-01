"""Las piezas de la campaña de la nave: la tripulación de la Candelaria, en traje de
astronauta, y el enjambre que la aborda. Las cápsulas de sueño y quien duerme adentro están
en capsulas.py.

Son de la misma familia que el resto del elenco (busto sobre peana torneada, mismas
medidas), pero con otra terminación: pintura lisa que cubre del todo, sin veta ni cantos
gastados. Traje blanco y gris claro, y un solo color de acento por tripulante, que se
repite en el aro de la peana, en el marco del visor y en una marca sobre el casco para
reconocerlo desde arriba. El enjambre va en quitina oscura sobre peana de grafito.

    python3 tools/tallas/nave.py <look> --fotos <carpeta> [--borrador]   # vistas de prueba
    python3 tools/tallas/nave.py <look>                                  # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/nave.py --lista                                 # los looks que hay

Las armas no van talladas en la pieza (el juego las muestra como icono); con --armas se
tallan igual, para fotos de referencia.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
from figura import Cabeza, Taller, rrect, suave  # noqa: E402
import bmesh  # noqa: E402
from mathutils import Vector  # noqa: E402

TAU = math.tau


def L(c, **o):
    """Pintura limpia: cubre del todo, sin veta, sin desgaste y sin relieve."""
    return dict(dict(color=c, cubre=1.0, veta=0.0, gasto=0.0, relieve=0.0, rugoso=0.42), **o)


# Lo que comparten todas las piezas de la nave.
LIMPIAS = {
    'perla': L('#cdd4dd', rugoso=0.38),            # la peana de la tripulación
    'traje': L('#f2f4f6', rugoso=0.4),
    'gris': L('#c3cad3'),
    'grafito': L('#59626e', rugoso=0.45),
    'cofia': L('#39414d', rugoso=0.6),             # el gorro de tela bajo el casco
    'acero': L('#b9c1cb', rugoso=0.3),
    'luz': L('#6fe2ff', rugoso=0.25),              # lo que brilla: la punta de las lanzas, las lucecitas
    'ceja': L('#3b2f36'),
    'brillo': L('#fbf7ee', rugoso=0.3),
    'vidrio': L('#2f4f5c', rugoso=0.2),
    'lente': L('#3b3438', rugoso=0.22),            # las antiparras de Greta: vidrio ahumado
    'correa': L('#5e5152', rugoso=0.6),
    'hollin': L('#54403f', rugoso=0.6),
    'mecha': L('#75504a', rugoso=0.5),             # las facetas claras del pelo de Amparo
    # el enjambre
    'pizarra': L('#3a3f49', rugoso=0.5),           # su peana
    'brasa': L('#a23a5a'),                         # el aro de su peana
    'quitina': L('#2c2542', rugoso=0.34),
    'placa': L('#43396a', rugoso=0.3),
    'filo': L('#d8479a', rugoso=0.3),
    'ambar': L('#ffb648', rugoso=0.25),
}
CARA = F.CARA


# ---------- formas que siguen un huevo ----------

class Forma(Cabeza):
    """Un huevo liso (sin el relieve de la cara): el casco."""

    def relieve(self, x, y):
        return 0.0


CASCO = Forma(c=(0, 9.14, 0.14), rx=2.7, ry=2.56, rz=2.42, n=2.3, mandibula=0.05)


def punto(forma, x, ang, k=1.0):
    """El punto de la superficie que queda a x del medio, en la dirección ang del plano
    de perfil (0 = frente, 90 = arriba, 180 = atrás), con la forma agrandada k veces."""
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))

    def dentro(r):
        y, z = r * sa, r * ca
        s = y / (forma.ry * k)
        if abs(s) >= 1:
            return False
        ancho = forma.rx * (1 - forma.mandibula * suave(-0.15, -0.95, s)) * k
        return (abs(x) / ancho) ** forma.n + (abs(z) / (forma.rz * k)) ** forma.n <= forma.perfil(s) ** forma.n

    lo, hi = 0.0, 8.0
    for _ in range(40):
        m = (lo + hi) / 2
        if dentro(m):
            lo = m
        else:
            hi = m
    return (forma.c[0] + x, forma.c[1] + lo * sa, forma.c[2] + lo * ca)


def franja(t, forma, x0, x1, a0, a1, mat, k=1.02, grosor=0.14, paso=7.0, nx=2, bisel=0.03):
    """Una tira sobre el casco, de adelante hacia atrás, entre x0 y x1."""
    n = max(2, round(abs(a1 - a0) / paso))
    filas = [[punto(forma, x0 + (x1 - x0) * i / nx, a0 + (a1 - a0) * j / n, k) for i in range(nx + 1)] for j in range(n + 1)]
    return t.malla(filas, mat, cerrada=False, grosor=grosor, ref=forma.c, bisel=bisel)


def uve(t, forma, mat, ancho=1.62, a0=52, a1=106, cinta=20, k=1.02, grosor=0.14, n=8, bisel=0.03):
    """Una banda en V sobre el casco: la punta adelante, en el medio, y un brazo que se
    abre hacia atrás a cada lado. cinta: el grueso de la banda, en grados de perfil."""
    filas = [[punto(forma, ancho * i / n, a0 + (a1 - a0) * abs(i) / n + cinta * j / 2, k) for i in range(-n, n + 1)] for j in range(3)]
    return t.malla(filas, mat, cerrada=False, grosor=grosor, ref=forma.c, bisel=bisel)


def cascara(t, forma, mat, ventana=None, marco=False, nu=48, nv=34, k=1.0, grosor=0.24, bisel=0.05):
    """Una cáscara que sigue la forma entera. Con ventana=(media apertura en grados, y0,
    y1) queda abierta adelante, con las esquinas en chaflán; con marco=True se talla solo
    el aro que rodea esa ventana."""
    c = Vector(forma.c)
    G = [[c + (forma.huevo(i / nu, j / nv) - c) * k for i in range(nu)] for j in range(nv + 1)]
    bm = bmesh.new()
    V = [[bm.verts.new(t.P(tuple(p))) for p in fila] for fila in G]

    def region(m, j0, j1):
        def dentro(i, j):
            return j0 <= j < j1 and (i < m or i >= nu - m)

        def esquina(i, j):
            """De una casilla de esquina: (fila de afuera, fila de adentro, columna de afuera, columna de adentro)."""
            if not dentro(i, j) or j not in (j0, j1 - 1) or i not in (m - 1, nu - m):
                return None
            jo, ji = (j, j + 1) if j == j0 else (j + 1, j)
            io, ii = ((i + 1) % nu, i) if i == m - 1 else (i, (i + 1) % nu)
            return jo, ji, io, ii
        return dentro, esquina

    def cara(*idx):
        try:
            bm.faces.new([V[j][i] for j, i in idx])
        except ValueError:
            pass

    if ventana:
        ys = [forma.c[1] - forma.ry * math.cos(math.pi * j / nv) for j in range(nv + 1)]
        m = max(1, round(ventana[0] / (360 / nu)))
        j0 = min(range(nv + 1), key=lambda j: abs(ys[j] - ventana[1]))
        j1 = min(range(nv + 1), key=lambda j: abs(ys[j] - ventana[2]))
        hueco, esq_hueco = region(m, j0, j1)
        aro, esq_aro = region(m + 1, j0 - 1, j1 + 1)
    for j in range(nv):
        for i in range(nu):
            i1 = (i + 1) % nu
            cuad = ((j, i), (j, i1), (j + 1, i1), (j + 1, i))
            if not ventana:
                cara(*cuad)
                continue
            e = esq_hueco(i, j)
            if marco:
                if not aro(i, j):
                    continue
                ea = esq_aro(i, j)
                if ea:
                    jo, ji, io, ii = ea
                    cara((ji, ii), (jo, ii), (ji, io))
                elif not hueco(i, j):
                    cara(*cuad)
                elif e:
                    jo, ji, io, ii = e
                    cara((jo, io), (jo, ii), (ji, io))
            elif e:
                jo, ji, io, ii = e
                cara((jo, io), (jo, ii), (ji, io))
            elif not hueco(i, j):
                cara(*cuad)
    sueltos = [v for v in bm.verts if not v.link_faces]
    if sueltos:
        bmesh.ops.delete(bm, geom=sueltos, context='VERTS')
    return t.obj(bm, mat, grosor=grosor, ref=forma.c, bisel=bisel)


# ---------- el traje ----------

VENTANA = (54, 7.42, 10.28)          # media apertura del visor y de qué altura a qué altura
TUN_ANCHO = [(3.8, 2.6, 2.1), (4.25, 2.92, 2.3), (5.1, 2.5, 1.95), (6, 1.2, 1.05)]


def casco(t, marco='acento'):
    cascara(t, CASCO, 'traje', ventana=VENTANA)
    cascara(t, CASCO, marco, ventana=VENTANA, marco=True, k=1.035, grosor=0.2, bisel=0.04)
    # el borde de abajo, donde encaja en el aro del cuello
    t.torno([(1.2, 6.5), (1.9, 6.54), (2.02, 6.82), (1.9, 7.1), (1.2, 7.16)], 16, 'traje', ez=0.96, bisel=0.05)


def cofia(t, cab, mat='cofia', pie=7.15, frente=9.78):
    """El gorro de tela que rodea la cara por dentro del casco (o el pelo suelto, si mat lo
    dice). pie: hasta dónde baja a los costados; frente: hasta dónde baja adelante."""
    F.casquete(t, cab, [(pie, 1.07, 0), (8.2, 1.08, 0), (9.3, 1.08, 0), (10.35, 1.08, 0)], mat, n=20, a0=52, a1=308, grosor=0.2, bisel=0.05)
    F.banda(t, cab, frente, 10.75, mat, k=1.075, grosor=0.2, pasos=3)


def aro_cuello(t):
    t.torno([(1.3, 5.72), (2.08, 5.76), (2.3, 5.98), (2.3, 6.22), (2.08, 6.44), (1.3, 6.48), (0, 6.48)], 16, 'grafito', ez=0.95, bisel=0.06)


def panel(t, luces=('acento', 'luz', 'brillo'), x=0.92, y0=4.3, y1=5.28, tun=F.TUN):
    """La pechera: una placa gris con sus lucecitas."""
    z = F.sobre_torso(tun)
    t.calco(z, rrect(-x, y0, x, y1, 0.16), 'gris', alto=0.08, bisel=0.03)
    for i, mat in enumerate(luces):
        cx = -0.52 + 0.52 * i
        t.calco(z, rrect(cx - 0.15, y1 - 0.4, cx + 0.15, y1 - 0.14, 0.05, 2), mat, alto=0.15, anillos=2, bisel=0.02)


def hombreras(t, mat='traje', vivo='acento', r=1.0, x=2.25, y=5.0, ancho=0.2, alto=1.0):
    for espejo in (False, True):
        with t.con(espejo=espejo):
            with t.con(mover=(x, y, 0.05), girar=(0, 0, -24)):
                t.torno([(r, 0), (r * 1.04, 0.18 * alto), (r * 0.9, 0.52 * alto), (r * 0.55, 0.78 * alto), (0, 0.86 * alto)], 12, mat, ez=1.12, bisel=0.06)
                if vivo:
                    t.torno([(r * 1.02, -0.02), (r * 1.1, 0.02), (r * (1.1 if ancho < 0.3 else 1.07), ancho), (r * (1.02 if ancho < 0.3 else 0.94), ancho + 0.04)], 12, vivo, ez=1.12, bisel=0.03)


def mochila(t, vivo='acento'):
    """El soporte vital, a la espalda."""
    caja = lambda x, y0, y1, z0, z1: [(sx * x, y, z) for sx in (-1, 1) for y in (y0, y1) for z in (z0, z1)]
    t.bloque(caja(1.5, 3.95, 6.75, -1.5, -2.95), 'traje', bisel=0.16)
    t.bloque(caja(1.52, 4.75, 5.05, -2.2, -3.0), vivo, bisel=0.05)
    for sx in (-0.72, 0.72):
        t.bloque([(sx + dx, y, z) for dx in (-0.36, 0.36) for y in (5.45, 6.4) for z in (-2.6, -3.02)], 'gris', bisel=0.05)


def tupido(contorno, paso=0.1):
    """El mismo contorno con un punto cada tanto: un calco largo y fino necesita varios para
    copiar la curva de la cara (con las esquinas solas le queda una muesca en el medio)."""
    out = []
    for (x0, y0), (x1, y1) in zip(contorno, contorno[1:] + contorno[:1]):
        n = max(1, round(math.hypot(x1 - x0, y1 - y0) / paso))
        out += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    return out


# Las cejas de Greta: del ancho del ojo y finas, en ángulo hacia la nariz, como en su retrato.
CEJA_GRETA = tupido([(0.58, 8.84), (1.3, 9.0), (1.46, 9.08), (1.3, 9.12), (0.6, 8.99)])


DORMIDOS = False                      # la misma pieza con los ojos cerrados: así va adentro de su cápsula (capsulas.py)


def ojos_cerrados(t, cab, x, y, ceja):
    """El párpado bajo, apenas en relieve, y la línea de las pestañas."""
    (x0, x1), (y0, y1) = x, y
    a = y0 + (y1 - y0) * 0.34
    arco = [(x0 - 0.03 + (x1 - x0 + 0.06) * i / 10, a - 0.1 * math.sin(math.pi * i / 10) + 0.05 * i / 10) for i in range(11)]
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(cab.z, tupido(arco + [(x1 - 0.06, a + 0.3), ((x0 + x1) / 2, a + 0.42), (x0 + 0.08, a + 0.3)], 0.12), 'parpado', alto=0.035, bisel=0.02)
            t.calco(cab.z, tupido([(px, py - 0.05) for px, py in arco] + [(px, py + 0.05) for px, py in reversed(arco)], 0.1), 'ceja', alto=0.085, bisel=0.012)
            t.calco(cab.z, ceja, 'ceja', alto=0.09, bisel=0.03)


def cara(t, cab, ceja='calma', ojo=((0.6, 1.44), (7.84, 8.66)), nu=48, nv=30):
    """La cara de siempre (ojos grandes, una ceja, sin nariz ni boca), sin orejas: quedan
    dentro del casco. ceja es el nombre de una de las del elenco, o su contorno."""
    from elenco import CEJAS
    cab.tallar(t, nu=nu, nv=nv)
    if DORMIDOS:
        ojos_cerrados(t, cab, ojo[0], ojo[1], CEJAS[ceja] if isinstance(ceja, str) else ceja)
        return
    F.ojos(t, cab, x=ojo[0], y=ojo[1], ceja=CEJAS[ceja] if isinstance(ceja, str) else ceja, radio=0.15, parpado=0.36)


def mechon(t, cab, puntos):
    """El pelo que asoma bajo la cofia, calcado sobre la frente."""
    t.calco(cab.z, puntos, 'pelo', alto=0.1, bisel=0.03)


def antiparras_soldar(t):
    """Antiparras de soldar, levantadas sobre el casco: hexagonales, de vidrio ahumado, en
    su correa."""
    F.banda(t, CASCO, 10.44, 10.92, 'correa', k=1.03, grosor=0.14, pasos=2, bisel=0.03)
    z = lambda x, y: CASCO.z(x, y)
    # hexágono con un lado arriba y otro abajo, y una punta a cada costado
    seis = lambda cx, cy, r: [(cx + r * math.sin((i + 0.5) / 6 * TAU), cy + r * math.cos((i + 0.5) / 6 * TAU)) for i in range(6)]
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(z, seis(0.93, 10.7, 0.76), 'acento', alto=0.3, bisel=0.04)
            t.calco(z, seis(0.93, 10.7, 0.5), 'lente', alto=0.38, bisel=0.03)


def lamina_de_pelo(t, cab, base, tramos, techo=9.97, ancho=1.97, d=0.045, paso=0.06, filas=10):
    """El pelo como una sola lámina lisa que copia la cabeza, casi pintada sobre la frente.

    Va del techo (que ya queda bajo la cofia) hasta el filo de abajo: la altura base y,
    donde cuelga una punta o un mechón (tramos: líneas [(x, y), …] de izquierda a derecha),
    lo que baje más. Es una sola malla, así no hay juntas ni partes encimadas, y se separa
    de la piel a lo largo de la normal: en las sienes, donde la cabeza dobla, un calco común
    (que solo sube en z y tiene pocas vueltas) queda bajo la piel y deja la esquina pelada.
    """
    def filo(x):
        y = base
        for puntos in tramos:
            for (x0, y0), (x1, y1) in zip(puntos, puntos[1:]):
                if x0 <= x <= x1 and x0 < x1:
                    y = min(y, y0 + (y1 - y0) * (x - x0) / (x1 - x0))
        return y

    def z(x, y, e=0.01):
        zx = (cab.z(x + e, y) - cab.z(x - e, y)) / (2 * e)
        zy = (cab.z(x, y + e) - cab.z(x, y - e)) / (2 * e)
        return cab.z(x, y) + d * min(2.5, math.sqrt(1 + zx * zx + zy * zy))

    # una columna en cada quiebre del filo, y entre medio, cada paso
    xs = sorted({round(min(ancho, max(-ancho, x)), 4) for puntos in tramos for x, _ in puntos} | {-ancho, ancho})
    n = round(2 * ancho / paso)
    xs = sorted(xs + [x for x in (-ancho + 2 * ancho * i / n for i in range(1, n)) if all(abs(x - q) > paso * 0.35 for q in xs)])
    bm = bmesh.new()
    columnas = []
    for x in xs:
        y0 = filo(x)
        ys = [y0 + (techo - y0) * j / filas for j in range(filas + 1)]
        columnas.append([bm.verts.new(t.P((x, y, z(x, y)))) for y in ys])
    for a, b in zip(columnas, columnas[1:]):
        for j in range(filas):
            bm.faces.new((a[j], b[j], b[j + 1], a[j + 1]))
    return t.obj(bm, 'pelo', liso=True, grosor=d + 0.07, ref=(0, 9.3, cab.z(0, 9.3) - 1), bisel=0.01)


def flequillo_greta(t, cab):
    """El pelo de Greta: flequillo bajo en cinco puntas, la del medio larga hasta entre los
    ojos, y un mechón a cada lado de la cara (el de su izquierda, más largo)."""
    base = 9.42                                             # hasta dónde baja la franja
    # cada punta: de dónde a dónde cuelga y dónde termina
    puntas = [(-1.95, -1.08, (-1.5, 9.08)), (-1.08, -0.36, (-0.7, 9.14)), (-0.36, 0.34, (-0.02, 8.5)), (0.34, 1.1, (0.72, 9.12)), (1.1, 1.95, (1.5, 9.04))]
    tramos = [[(x0, base), punta, (x1, base)] for x0, x1, punta in puntas]
    tramos.append([(-1.97, 8.55), (-1.84, 7.85), (-1.66, 8.4), (-1.58, 8.9), (-1.5, base)])
    tramos.append([(1.5, base), (1.56, 8.9), (1.62, 8.3), (1.8, 7.6), (1.97, 8.45)])
    lamina_de_pelo(t, cab, base, tramos)


def melena_noemi(t, cab):
    """El pelo de Noemí: raya abierta con un mechón partido que cae entre los ojos, la
    frente despejada sobre cada ceja y la melena a los lados, hasta abajo del visor."""
    base = 9.62
    lamina_de_pelo(t, cab, base, [
        [(-0.92, base), (-0.62, 9.3), (-0.14, 8.36), (0.06, 8.82), (0.34, 8.5), (0.62, 9.24), (0.84, base)],
        [(-1.97, 7.46), (-1.8, 7.42), (-1.66, 7.8), (-1.4, 7.98), (-1.68, 8.62), (-1.56, 9.25), (-0.92, base)],
        [(0.84, base), (1.52, 9.28), (1.68, 8.7), (1.5, 7.66), (1.7, 7.9), (1.82, 7.42), (1.97, 7.46)],
    ], techo=10.3)


def ojos_noemi(t, cab):
    """Los ojos de Noemí: la forma de siempre, pero bien abiertos (más altos y con el párpado
    fino), la ceja cerca y el brillo del mismo lado en los dos, para que mire de frente."""
    x0, x1, y0, y1 = 0.56, 1.36, 7.86, 8.86
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(cab.z, rrect(x0, y0, x1, y1, 0.17), 'iris', alto=0.03)
            t.calco(cab.z, rrect(x0, y1 - 0.2, x1, y1, 0.09), 'irisOsc', alto=0.045)
            t.calco(cab.z, rrect(x0 + 0.09, y0 + 0.07, x1 - 0.09, y0 + 0.28, 0.09), 'irisClaro', alto=0.045)
            t.calco(cab.z, [(0.62, 9.06), (1.4, 9.02), (1.46, 9.1), (1.2, 9.24), (0.66, 9.2)], 'ceja', alto=0.09, bisel=0.03)
    for a in (x0, -x1):
        x = a + (x1 - x0) * 0.66
        t.calco(cab.z, rrect(x - 0.11, 8.45, x + 0.11, 8.67, 0.055, 2), 'brillo', alto=0.075, anillos=2)


def auriculares(t):
    """Un disco a cada lado del casco: aro de color, anillo blanco y el centro oscuro."""
    for espejo in (False, True):
        with t.con(espejo=espejo):
            with t.con(mover=(2.5, 8.75, 0.1), girar=(0, 0, -90)):
                t.torno([(1.02, 0), (1.06, 0.2), (0.86, 0.46), (0.66, 0.5), (0, 0.5)], 16, 'acento', bisel=0.05)
                t.torno([(0.7, 0.4), (0.7, 0.56), (0.56, 0.58), (0, 0.58)], 16, 'traje', bisel=0.02)
                t.torno([(0.52, 0.5), (0.52, 0.62), (0, 0.62)], 16, 'cofia', bisel=0.02)


def cuello_noemi(t):
    """El cuello alto y blanco del traje, con el frente oscuro, en lugar del aro común."""
    t.torno([(1.3, 5.6), (1.9, 5.62), (2.1, 5.8), (2.34, 6.34), (2.22, 6.46), (1.6, 6.4), (0, 6.4)], 16, 'traje', ez=0.95, bisel=0.06)
    t.torno([(1.4, 6.2), (2.02, 6.3), (2.04, 6.62), (1.8, 6.74), (0, 6.74)], 16, 'cofia', ez=0.95, bisel=0.04)
    # el frente oscuro: una tira que sigue el cono del cuello
    filas = [[(math.sin(math.radians(a)) * r * 1.02, y, math.cos(math.radians(a)) * r * 0.95 * 1.02) for a in (a0, a0 / 2, 0, -a0 / 2, -a0)] for y, r, a0 in ((5.7, 1.99, -20), (5.8, 2.11, -23), (6.3, 2.33, -31), (6.47, 2.24, -32))]
    t.malla(filas, 'cofia', cerrada=False, grosor=0.08, ref=(0, 6.2, 0), bisel=0.02)


def pechera_noemi(t):
    """La banda de color que baja de los hombros hasta la placa de la cruz, y la costura."""
    z = F.sobre_torso()
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(z, [(0.4, 4.72), (1.55, 5.32), (1.55, 5.66), (1.3, 5.66), (0.4, 5.1)], 'acento', alto=0.12, bisel=0.03)
    t.calco(z, rrect(-0.05, 3.86, 0.05, 4.4, 0.02, 2), 'acento', alto=0.06, anillos=2, bisel=0.01)
    t.calco(z, rrect(-0.66, 4.3, 0.66, 5.3, 0.2), 'gris', alto=0.2, bisel=0.04)
    # la cruz, de un solo contorno: dos barras encimadas a la misma altura se muerden
    g, l, cy = 0.13, 0.34, 4.8
    t.calco(z, [(-g, cy - l), (g, cy - l), (g, cy - g), (l, cy - g), (l, cy + g), (g, cy + g), (g, cy + l), (-g, cy + l), (-g, cy + g), (-l, cy + g), (-l, cy - g), (-g, cy - g)],
            'acento', alto=0.27, anillos=2, bisel=0.02)


def hollin(t, cab):
    """Las dos rayas de hollín en cada mejilla."""
    for espejo in (False, True):
        with t.con(espejo=espejo):
            for y in (7.79, 7.57):
                t.calco(cab.z, tupido([(0.9, y), (1.48, y + 0.07), (1.48, y + 0.2), (0.9, y + 0.13)]), 'hollin', alto=0.05, anillos=2, bisel=0.01)


# ---------- las armas ----------
# Solo se tallan con --armas (ver F.ARMAS): en el juego van como icono en la interfaz.

PIE = (2.82, 1.5, -0.25)        # donde se apoya en la peana lo que va parado al costado


def lanza_laser(t, alto=14.4):
    """Asta blanca fina, emisor gris y punta de luz."""
    x, y, z = PIE
    F.vara(t, (x, y, z), (x, alto, z), 0.14, 'traje', n=8)
    F.vara(t, (x, 5.6, z), (x, 7.3, z), 0.2, 'grafito', n=8)
    F.vara(t, (x, alto - 0.7, z), (x, alto, z), 0.25, 'grafito', n=8)
    F.vara(t, (x, alto - 0.45, z), (x, alto - 0.25, z), 0.29, 'acento', n=8, bisel=0.02)
    t.bloque([(x, alto - 0.05, z), (x + 0.3, alto + 0.6, z), (x - 0.3, alto + 0.6, z), (x, alto + 0.6, z + 0.3), (x, alto + 0.6, z - 0.3), (x, alto + 2.5, z)], 'luz', bisel=0.03)


def lanza_abordaje(t, alto=14.4):
    """Más larga y pesada: asta oscura, guarda roja y hoja ancha de acero con filo de luz."""
    x, y, z = PIE
    F.vara(t, (x, y, z), (x, alto, z), 0.2, 'grafito', n=8)
    F.vara(t, (x, 5.2, z), (x, 7.6, z), 0.26, 'acento', n=8)
    t.bloque([(x + sx * 0.72, alto + dy, z + sz * 0.2) for sx in (-1, 1) for dy in (-0.2, 0.2) for sz in (-1, 1)], 'acento', bisel=0.05)
    hoja = [(x - 0.55, alto + 0.2, z), (x + 0.55, alto + 0.2, z), (x - 0.62, alto + 2.1, z), (x + 0.62, alto + 2.1, z), (x, alto + 3.5, z),
            (x, alto + 0.2, z + 0.16), (x, alto + 0.2, z - 0.16), (x, alto + 2.1, z + 0.18), (x, alto + 2.1, z - 0.18)]
    t.bloque(hoja, 'acero', bisel=0.03)
    t.bloque([(x - 0.1, alto + 0.5, z + 0.19), (x + 0.1, alto + 0.5, z + 0.19), (x - 0.1, alto + 2.5, z + 0.2), (x + 0.1, alto + 2.5, z + 0.2),
              (x - 0.1, alto + 0.5, z - 0.19), (x + 0.1, alto + 0.5, z - 0.19), (x - 0.1, alto + 2.5, z - 0.2), (x + 0.1, alto + 2.5, z - 0.2)], 'luz', bisel=0.02)


def pistola(t):
    """Chica, enfundada al costado."""
    with t.con(mover=(2.42, 4.25, 0.75), girar=(0, 28, -8)):
        caja = lambda x0, x1, y0, y1, z0, z1: [(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
        t.bloque(caja(-0.2, 0.2, 0.25, 0.7, -0.3, 1.0), 'grafito', bisel=0.06)      # el cañón
        t.bloque(caja(-0.17, 0.17, -0.55, 0.3, -0.3, 0.12), 'grafito', bisel=0.06)  # la culata
        t.bloque(caja(-0.22, 0.22, 0.36, 0.6, 0.84, 1.06), 'luz', bisel=0.03)       # la boca
        t.bloque(caja(-0.23, 0.23, 0.38, 0.58, 0.1, 0.5), 'acento', bisel=0.02)


def soplete(t):
    """El soplete de plasma, cruzado a la espalda sobre la mochila: tanque, caño y boquilla."""
    a, b = (-2.0, 4.15, -3.2), (1.75, 8.0, -3.2)
    F.vara(t, a, b, 0.16, 'grafito', n=8)
    F.gajo(t, (-1.75, 4.4, -3.22), (-0.55, 5.65, -3.22), 0.5, 0.5, 'acento', n=8, bisel=0.08)   # el tanque
    with t.con(mover=b, girar=(0, 0, -44)):
        t.torno([(0.2, -0.1), (0.36, 0.1), (0.4, 0.7), (0.24, 1.1), (0.16, 1.15)], 8, 'acero', bisel=0.04)
        t.torno([(0.14, 1.1), (0.17, 1.3), (0.0, 1.75)], 6, 'luz', bisel=0.02)


def espada_corta(t):
    """A la espalda, cruzada: asoma la empuñadura sobre el hombro."""
    a, b = Vector((1.55, 4.1, -3.1)), Vector((-2.05, 8.75, -3.3))
    eje = (b - a).normalized()
    lado = eje.cross(Vector((0, 0, 1))).normalized()
    guarda = a + eje * (b - a).length * 0.68
    hoja = [tuple(a), tuple(guarda + lado * 0.36), tuple(guarda - lado * 0.36), tuple(a + eje * 0.7 + lado * 0.3), tuple(a + eje * 0.7 - lado * 0.3),
            tuple(guarda + Vector((0, 0, 0.1))), tuple(guarda - Vector((0, 0, 0.1)))]
    t.bloque(hoja, 'acero', bisel=0.03)
    t.bloque([tuple(guarda + lado * sx * 0.8 + eje * dy + Vector((0, 0, sz * 0.17))) for sx in (-1, 1) for dy in (-0.12, 0.16) for sz in (-1, 1)], 'acento', bisel=0.04)
    F.vara(t, tuple(guarda), tuple(b), 0.17, 'grafito', n=8)
    t.bloque([tuple(b + eje * dy + lado * sx * 0.28 + Vector((0, 0, sz * 0.24))) for sx in (-1, 1) for dy in (-0.2, 0.3) for sz in (-1, 1)], 'acento', bisel=0.07)


# ---------- la tripulación ----------

# ---------- el capitán, como en su lámina ----------

CEJA_QUIROGA = tupido([(0.4, 8.62), (0.52, 8.54), (1.36, 8.88), (1.62, 8.86), (1.4, 9.12), (0.98, 9.08), (0.42, 8.8)])


def pelo_quiroga(t, cab):
    """Canoso y corto, peinado hacia adelante: mechones en punta sobre la frente y una
    patilla a cada lado."""
    base = 9.8
    lamina_de_pelo(t, cab, base, [
        [(-1.97, 8.0), (-1.86, 7.86), (-1.74, 8.36), (-1.6, 8.62), (-1.62, 9.2), (-1.4, base)],
        [(-1.5, base), (-1.34, 9.24), (-1.0, 9.62), (-0.86, base)],
        [(-0.92, base), (-0.62, 9.0), (-0.24, 9.56), (-0.12, base)],
        [(-0.2, base), (0.16, 9.3), (0.4, 9.66), (0.5, base)],
        [(0.42, base), (1.14, 9.16), (1.16, 9.64), (1.2, base)],
        [(1.1, base), (1.56, 9.2), (1.68, 8.74), (1.86, 8.02), (1.97, 8.2)],
    ], techo=10.3)


def pecho_quiroga(t):
    """El peto: una placa plana, apoyada en el pecho e inclinada como él, con los dos galones;
    y a cada lado, la banda que baja del hombro."""
    z = F.sobre_torso()
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(z, tupido([(1.34, 5.5), (1.66, 5.42), (1.56, 4.7), (1.44, 3.98), (1.12, 3.98), (1.22, 4.7)], 0.2), 'acento', alto=0.1, bisel=0.03)
    # el plano de la placa: pasa por delante del torso y cae con la misma pendiente
    plano = lambda x, y: 2.26 - 0.54 * (y - 4.25)
    placa = [(-0.6, 5.36), (0.6, 5.36), (0.84, 5.14), (0.84, 4.54), (0.0, 4.12), (-0.84, 4.54), (-0.84, 5.14)]
    t.bloque([(x, y, plano(x, y) - h) for x, y in placa for h in (0.0, 0.5)], 'gris', bisel=0.06)
    for y in (4.62, 4.96):
        t.calco(plano, [(-0.56, y), (0, y - 0.24), (0.56, y), (0.56, y + 0.2), (0, y - 0.04), (-0.56, y + 0.2)], 'acento', alto=0.07, anillos=2, bisel=0.02)


def sienes_quiroga(t):
    """Un paño de color a cada lado del casco, detrás del visor."""
    c = CASCO.c
    for s in (-1, 1):
        filas = []
        for j in range(5):
            y, corre = 9.05 + 1.15 * j / 4, 10 * j / 4
            v = math.acos(max(-1, min(1, (c[1] - y) / CASCO.ry))) / math.pi
            fila = []
            for i in range(6):
                a = 72 + corre + 34 * i / 5
                p = CASCO.huevo((s * a % 360) / 360, v)
                fila.append(tuple(c[k] + (p[k] - c[k]) * 1.025 for k in range(3)))
            filas.append(fila)
        t.malla(filas, 'acento', cerrada=False, grosor=0.12, ref=c, bisel=0.03)


# ---------- Ibarra, Maidana y Nico, como en sus láminas ----------

CEJA_IBARRA = tupido([(0.34, 8.6), (0.48, 8.54), (1.36, 8.82), (1.66, 8.82), (1.44, 9.04), (0.96, 9.0), (0.36, 8.82)])
CEJA_MAIDANA = tupido([(0.36, 8.72), (0.5, 8.66), (1.26, 8.92), (1.58, 8.84), (1.36, 9.15), (0.96, 9.13), (0.38, 8.92)])
CEJA_NICO = tupido([(0.5, 9.1), (0.62, 9.02), (1.12, 9.0), (1.46, 8.86), (1.5, 8.93), (1.14, 9.14), (0.6, 9.18)])      # la punta de adentro arriba: preocupado


def onda(a, c, b, n=7):
    """Un borde curvo de a hasta b, que tira hacia c: el filo de un mechón ondulado."""
    return [tuple((1 - u) ** 2 * a[k] + 2 * u * (1 - u) * c[k] + u * u * b[k] for k in (0, 1)) for u in (i / n for i in range(n + 1))]


def pelo_ibarra(t, cab):
    """Castaño y ondulado, peinado hacia los lados desde una raya corrida: un mechón que cae
    sobre el ceño y otro sobre la sien. Los costados van cortos, con la patilla a la vista y la
    mejilla libre: con la melena hasta abajo del visor, a este tamaño, parecía una mujer."""
    raya = (0.56, 9.98)
    lamina_de_pelo(t, cab, 9.98, [
        # a su derecha: la patilla, el mechón de la sien y el del ceño
        [(-1.97, 8.1), (-1.86, 8.06), (-1.78, 8.5), (-1.7, 9.0)] + onda((-1.66, 9.1), (-1.52, 9.08), (-1.4, 8.98)) + onda((-1.4, 8.98), (-1.24, 9.5), (-0.84, 9.68)),
        onda((-0.96, 9.68), (-0.62, 9.34), (-0.28, 8.94)) + onda((-0.28, 8.94), (-0.02, 9.6), raya),
        # a su izquierda: cae desde la raya hacia afuera, y la otra patilla
        onda(raya, (0.9, 9.72), (1.46, 9.2)) + [(1.58, 9.3), (1.7, 9.0), (1.78, 8.5), (1.86, 8.06), (1.97, 8.1)],
    ], techo=10.3, paso=0.05)


def pelo_maidana(t, cab):
    """Rapado: la línea de la frente recta, con las entradas en ángulo y la patilla corta."""
    base = 9.74
    lamina_de_pelo(t, cab, base, [
        [(-1.97, 8.1), (-1.82, 8.16), (-1.76, 8.9), (-1.62, 9.3), (-1.36, 9.42), (-1.24, base)],
        [(1.24, base), (1.36, 9.42), (1.62, 9.3), (1.76, 8.9), (1.82, 8.16), (1.97, 8.1)],
    ], techo=10.3)


def pelo_nico(t, cab):
    """Rubio y revuelto: el flequillo en puntas grandes, y una más larga a cada lado."""
    base = 9.62
    lamina_de_pelo(t, cab, base, [
        [(-1.97, 8.3), (-1.82, 7.9), (-1.66, 8.5), (-1.56, 9.1), (-1.44, base)],
        [(-1.6, base), (-1.26, 8.98), (-0.94, base)],
        [(-0.98, base), (-0.56, 8.86), (-0.3, base)],
        [(-0.34, base), (0.12, 8.54), (0.38, 9.24), (0.46, base)],
        [(0.4, base), (0.84, 9.02), (1.06, base)],
        [(1.0, base), (1.44, 8.98), (1.56, 9.3), (1.68, 8.7), (1.86, 8.02), (1.97, 8.4)],
    ], techo=10.3)


def bandas_pecho(t, tun=F.TUN, k=1.0):
    """Las dos cintas de color que salen del cuello y se abren a los lados de la pechera."""
    z = F.sobre_torso(tun)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(z, tupido([(1.04 * k, 5.52), (1.34 * k, 5.46), (1.56 * k, 4.7), (1.78 * k, 3.98), (1.42 * k, 3.98), (1.22 * k, 4.7)], 0.2), 'acento', alto=0.1, bisel=0.03)


MACIZOS = ('maidana', 'robles', 'dante')      # los de complexión de tropa: torso ancho y hombreras grandes


def astronauta(t, quien):
    F.peana(t, 'perla', aro='acento', gema='acento')
    chico = quien == 'nico'
    with t.con(mover=(0, 3.9 * 0.07, 0) if chico else (0, 0, 0), escala=0.93 if chico else 1.0):
        macizo = quien in MACIZOS
        F.torso(t, 'traje', TUN_ANCHO if macizo else F.TUN)
        if quien == 'quiroga':
            pecho_quiroga(t)
        elif quien == 'noemi':
            pechera_noemi(t)
        elif quien == 'robles':             # las dos barras de teniente, como en el casco
            panel(t, luces=(), tun=TUN_ANCHO)
            z = F.sobre_torso(TUN_ANCHO)
            for x in (-0.3, 0.3):
                t.calco(z, rrect(x - 0.14, 4.46, x + 0.14, 5.12, 0.04, 2), 'acento', alto=0.15, anillos=2, bisel=0.02)
        else:
            panel(t, luces=('acento', 'acento' if quien == 'ibarra' else 'luz', 'brillo'), tun=TUN_ANCHO if macizo else F.TUN)
            if quien in ('ibarra', 'maidana', 'nico'):
                bandas_pecho(t, TUN_ANCHO if macizo else F.TUN, 1.12 if macizo else 1.0)
        if quien == 'maidana':              # las de la tropa, blancas y con el borde rojo bien ancho
            hombreras(t, r=1.28, x=2.5, y=4.95, ancho=0.46)
        elif macizo:
            hombreras(t, mat='acento', vivo='grafito', r=1.28, x=2.5, y=4.95)
        elif quien == 'ibarra':             # de espalda ancha
            hombreras(t, r=1.2, x=2.42, y=4.98, ancho=0.4)
        elif quien in ('quiroga', 'nico'):            # las de la armadura: grandes, blancas, con un borde ancho
            hombreras(t, r=1.06, x=2.27, y=4.97, ancho=0.32)
        else:
            hombreras(t)
        if quien == 'noemi':
            cuello_noemi(t)
        else:
            aro_cuello(t)
        mochila(t)
        if F.ARMAS:
            if quien == 'noemi':
                pistola(t)
            elif quien == 'greta':
                soplete(t)
            elif quien == 'nico':
                espada_corta(t)
        with F.con_cabeza(t):
            cab = Cabeza()
            if quien == 'nico':
                cara(t, cab, ceja=CEJA_NICO, ojo=((0.54, 1.5), (7.72, 8.74)))
                pelo_nico(t, cab)
            elif quien == 'quiroga':           # como en su lámina: canoso y de ceño bajo
                cara(t, cab, ceja=CEJA_QUIROGA, ojo=((0.6, 1.4), (7.92, 8.56)))
                pelo_quiroga(t, cab)
            elif quien == 'ibarra':
                cara(t, cab, ceja=CEJA_IBARRA, ojo=((0.58, 1.4), (7.92, 8.46)))
                pelo_ibarra(t, cab)
            elif quien == 'maidana':
                cara(t, cab, ceja=CEJA_MAIDANA, ojo=((0.6, 1.4), (7.9, 8.56)))
                pelo_maidana(t, cab)
            elif quien == 'robles':
                cara(t, cab, ceja='firme')
            elif quien == 'dante':             # el hermano mayor de Nico: su mismo pelo, más corto
                cara(t, cab, ceja='firme')
                mechon(t, cab, [(-1.4, 9.9), (-1.32, 9.52), (-0.85, 9.74), (-0.35, 9.44), (0.25, 9.72), (0.8, 9.5), (1.25, 9.74), (1.42, 9.56), (1.45, 9.9)])
            elif quien == 'greta':             # como en su lámina: seria, pelirroja y tiznada
                cara(t, cab, ceja=CEJA_GRETA, ojo=((0.6, 1.44), (8.04, 8.74)))
                flequillo_greta(t, cab)
                hollin(t, cab)
            elif quien == 'noemi':             # como en su lámina: melena castaña y cejas finas
                cab.tallar(t, nu=48, nv=30)
                ojos_noemi(t, cab)
                melena_noemi(t, cab)
            else:
                cara(t, cab)
                mechon(t, cab, [(-1.5, 9.9), (-1.6, 9.2), (-1.0, 9.55), (-0.2, 9.72), (0.6, 9.8), (1.5, 9.9)])
            if quien in ('noemi', 'ibarra', 'maidana'):               # sin gorro: el pelo llega hasta el casco
                cofia(t, cab, 'pelo', pie=7.6, frente=10.16)
            elif quien in ('quiroga', 'nico'):           # el pelo adelante, y el gorro oscuro detrás
                cofia(t, cab, frente=10.16)
            else:
                cofia(t, cab)
            with t.con(mover=(0, 9.14 * -0.05, 0) if chico else (0, 0, 0), escala=1.05 if chico else 1.0):
                casco(t)
                if quien == 'quiroga':          # la franja de mando: una ancha y dos más finas
                    franja(t, CASCO, -0.5, 0.5, 47, 152, 'acento')
                    for s in (-1, 1):
                        franja(t, CASCO, s * 0.98, s * 1.42, 52, 146, 'acento', nx=1)
                    sienes_quiroga(t)
                elif quien in ('ibarra', 'maidana'):
                    franja(t, CASCO, -0.46, 0.46, 52, 152, 'acento')
                    auriculares(t)
                elif quien == 'noemi':          # la cruz, sobre la frente: se ve de frente y desde arriba
                    franja(t, CASCO, -0.36, 0.36, 43, 101, 'acento')
                    franja(t, CASCO, -1.24, 1.24, 63.5, 80.5, 'acento', nx=6)
                    auriculares(t)
                elif quien == 'greta':
                    antiparras_soldar(t)
                elif quien == 'nico':           # una franja corrida a un lado y la antena
                    franja(t, CASCO, 0.56, 1.26, 52, 150, 'acento')
                    F.vara(t, (-2.2, 10.2, -0.6), (-2.68, 12.2, -0.9), 0.12, 'grafito', n=6, bisel=0.02)
                    with t.con(mover=(-2.7, 12.06, -0.9)):
                        t.torno([(0.0, 0), (0.24, 0.04), (0.34, 0.3), (0.24, 0.56), (0.0, 0.6)], 6, 'acento', bisel=0.03)
                    sienes_quiroga(t)
                elif quien == 'robles':         # dos franjas finas y parejas: los galones de teniente
                    for s in (-1, 1):
                        franja(t, CASCO, s * 0.3, s * 0.66, 47, 152, 'acento', nx=1)
                elif quien == 'dante':          # una banda en V, con la punta adelante
                    uve(t, CASCO, 'acento')
                elif quien == 'clara':          # la operadora de radio: una franja fina y una antena corta a cada lado
                    franja(t, CASCO, -0.2, 0.2, 47, 152, 'acento', nx=1)
                    for s in (-1, 1):
                        F.vara(t, (s * 2.3, 10.2, -0.6), (s * 2.62, 11.5, -0.85), 0.07, 'grafito', n=6, bisel=0.01)
                        with t.con(mover=(s * 2.62, 11.42, -0.85)):
                            t.torno([(0.0, 0), (0.19, 0.09), (0.19, 0.27), (0.0, 0.36)], 8, 'acento', bisel=0.03)
    if F.ARMAS:
        if quien in ('quiroga', 'ibarra'):
            lanza_laser(t)
        elif quien == 'maidana':
            lanza_abordaje(t)


def delantal(t):
    """El delantal de trabajo de Vera: el peto, su bolsillo y los dos tirantes."""
    z = F.sobre_torso()
    t.calco(z, rrect(-1.32, 3.96, 1.32, 5.12, 0.18), 'acento', alto=0.12, bisel=0.03)
    t.calco(z, rrect(-0.78, 4.06, 0.78, 4.66, 0.12), 'delantal', alto=0.22, bisel=0.03)
    t.calco(z, rrect(-0.78, 4.58, 0.78, 4.7, 0.03, 2), 'acento', alto=0.28, anillos=2, bisel=0.02)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(z, [(0.86, 5.02), (1.2, 5.02), (1.16, 5.62), (0.86, 5.62)], 'acento', alto=0.14, anillos=2, bisel=0.02)


def hoja_casco(t, x0, a0, x1, a1, ancho, mat='acento', n=8, k=1.02):
    """Una hoja pintada sobre el casco, de (x0, a0) a su punta en (x1, a1): x, a los costados;
    a, en grados de perfil (ver punto). ancho: su media anchura, en grados."""
    filas = []
    for j in range(n + 1):
        u = j / n
        w = ancho * math.sin(math.pi * u) ** 0.75 * (1.15 - 0.4 * u)
        filas.append([punto(CASCO, x0 + (x1 - x0) * u, a0 + (a1 - a0) * u + w * s, k) for s in (-1, 0, 1)])
    t.malla(filas, mat, cerrada=False, grosor=0.14, ref=CASCO.c, bisel=0.03)


def agronoma_casco(t):
    """Vera fuera de su sala: donde ya no hay plantas que hagan aire, con el casco puesto y la
    mochila, como los demás. Conserva el delantal, la vincha y las canas; sobre el casco, un
    brote pintado: el tallo por el medio y sus hojas."""
    F.peana(t, 'perla', aro='acento', gema='acento')
    F.torso(t, 'traje')
    delantal(t)
    hombreras(t)
    aro_cuello(t)
    mochila(t)
    with F.con_cabeza(t):
        cab = Cabeza()
        cara(t, cab, ojo=((0.6, 1.44), (7.86, 8.62)))
        cofia(t, cab, 'pelo', frente=9.86)
        F.banda(t, cab, 9.4, 9.84, 'acento', k=1.09, grosor=0.16, pasos=2, bisel=0.04)
        for x0, x1 in ((-1.15, -0.72), (0.5, 0.78)):      # las canas, que salen de la vincha para atrás
            pts = [[(x0 + (x1 - x0) * i, 9.86 + j * 0.2, cab.z(x0 + (x1 - x0) * i, 9.86 + j * 0.2) * 1.1 + 0.1) for i in (0, 1)] for j in range(3)]
            t.malla(pts, 'cana', cerrada=False, grosor=0.1, ref=cab.c, bisel=0.02)
        casco(t)
        franja(t, CASCO, -0.13, 0.13, 46, 142, 'acento', nx=1)
        for s in (-1, 1):
            hoja_casco(t, s * 0.12, 62, s * 1.5, 82, 11)
            hoja_casco(t, s * 0.12, 98, s * 1.5, 118, 11)


def agronoma(t):
    """Vera, la agrónoma, en la sala de agricultura: no pelea y no se pone el casco, porque
    vive entre las plantas. El mismo traje, con un delantal de trabajo y un brote en el
    bolsillo; el pelo, recogido arriba en un rodete, con una vincha de su color."""
    F.peana(t, 'perla', aro='acento', gema='acento')
    F.torso(t, 'traje')
    hombreras(t, vivo=None)
    # el cuello del traje, abierto y sin el aro del casco
    t.torno([(0.9, 5.5), (1.62, 5.6), (1.66, 5.86), (1.2, 6.3), (0.86, 6.34), (0.6, 6.1)], 14, 'gris', ez=0.95, bisel=0.06)
    t.torno([(0.66, 5.9), (0.6, 6.6), (0.56, 7.4)], 14, 'oreja', liso=True)
    delantal(t)
    # el brote que asoma del bolsillo
    F.vara(t, (0.34, 4.6, 2.3), (0.42, 5.3, 2.42), 0.05, 'hoja', n=5, bisel=0.01)
    for a, b in (((0.42, 5.24, 2.42), (0.92, 5.62, 2.6)), ((0.42, 5.2, 2.42), (0.02, 5.68, 2.62))):
        F.pua(t, a, b, 0.17, 'hoja', n=4, bisel=0.02)
    with F.con_cabeza(t):
        cab = Cabeza()
        cara(t, cab, ojo=((0.6, 1.44), (7.86, 8.62)))
        F.orejas(t)
        # el pelo tirante hacia atrás, y la vincha que lo sujeta
        F.casquete(t, cab, [(7.3, 1.05, -0.05), (8.3, 1.1, -0.06), (9.3, 1.12, -0.06), (10.3, 1.13, -0.04), (10.9, 1.14, 0)], 'pelo', n=22, a0=62, a1=298, grosor=0.26, bisel=0.06)
        F.casquete(t, cab, [(9.86, 1.05, 0), (10.35, 1.1, 0), (10.8, 1.17, -0.02), (11.1, 1.42, -0.06), (11.19, 1.6, -0.2)], 'pelo', n=20, tapa=11.62, bisel=0.06)
        F.banda(t, cab, 9.92, 10.4, 'acento', k=1.12, grosor=0.18, pasos=2, bisel=0.04)
        # las canas: dos mechas que salen de la frente
        for x0, x1 in ((-1.15, -0.72), (0.5, 0.78)):
            pts = [[(x0 + (x1 - x0) * i, 10.42 + j * 0.24, cab.z(x0 + (x1 - x0) * i, 10.42 + j * 0.24) * (1.14 + j * 0.035) + 0.14) for i in (0, 1)] for j in range(4)]
            t.malla(pts, 'cana', cerrada=False, grosor=0.1, ref=cab.c, bisel=0.02)
        # el rodete, arriba y atrás
        with t.con(mover=(0, 11.38, -0.75), girar=(-20, 0, 0)):
            t.torno([(0.95, -0.2), (1.02, 0.0), (0.95, 0.2)], 12, 'acento', bisel=0.04)
            t.torno([(0.7, 0.05), (1.22, 0.5), (1.3, 0.95), (0.98, 1.45), (0.42, 1.68), (0, 1.7)], 9, 'pelo', bisel=0.09)
            t.torno([(1.0, 0.78), (1.4, 0.9), (1.38, 1.1), (1.0, 1.2)], 9, 'cana', fase=12, bisel=0.05)


def tripulante(piel, acento, iris, ceja='#3b2f36', pelo='#3a2c26'):
    return dict(piel=L(piel, rugoso=0.55), acento=L(acento, rugoso=0.36), ceja=L(ceja), pelo=L(pelo, rugoso=0.5),
                iris=L(iris[0], rugoso=0.35), irisOsc=L(iris[1], rugoso=0.35), irisClaro=L(iris[2], rugoso=0.35))


# ---------- el enjambre ----------

def punto_de_luz(t, donde, r):
    """Un botón que mira hacia adelante (+z) en el sistema en que se lo talla."""
    with t.con(mover=donde, girar=(90, 0, 0)):
        t.torno([(0, -0.06), (r, -0.03), (r, 0.1), (r * 0.6, 0.16), (0, 0.18)], 6, 'ambar', bisel=0.02)


def peana_enjambre(t):
    F.peana(t, 'pizarra', aro='brasa', gema=None)


def cuchilla(t, codo, punta, cara_, ancho=0.95, grosor=0.14):
    """Una hoja plana y curva, de un codo a su punta, con el filo de luz del lado de abajo.
    cara_: hacia dónde mira el plano de la hoja."""
    codo, punta = Vector(codo), Vector(punta)
    eje = (punta - codo).normalized()
    w = eje.cross(Vector(cara_)).normalized()
    if w.y > 0:
        w = -w
    n = w.cross(eje).normalized()
    medio = codo.lerp(punta, 0.42) + w * ancho * 0.1
    lomo = lambda c, k: c - w * ancho * 0.42 * k
    corte = lambda c, k: c + w * ancho * 0.58 * k
    hoja = []
    for c, k in ((codo - eje * 0.25, 0.62), (medio, 1.0)):
        for d in (n * grosor, -n * grosor):
            hoja += [tuple(lomo(c, k) + d * 0.7), tuple(c + d), tuple(corte(c, k) + d * 0.35)]
    hoja.append(tuple(punta))
    t.bloque(hoja, 'placa', bisel=0.04)
    filo = []
    for c, k in ((codo - eje * 0.2, 0.62), (medio, 1.0)):
        for d in (n * grosor * 0.4, -n * grosor * 0.4):
            filo += [tuple(corte(c, k) - w * 0.1 + d), tuple(corte(c, k) + w * 0.16 + d * 0.3)]
    filo.append(tuple(punta + eje * 0.14))
    t.bloque(filo, 'filo', bisel=0.02)


def cortador(t):
    """Chico y bajo, de caparazón en gajos, con dos cuchillas levantadas como las de una
    mantis. No tiene cara: apenas una hilera de puntos de luz en la proa."""
    peana_enjambre(t)
    y0 = 3.75
    # el caparazón: gajos encimados que suben hacia adelante
    for zc, w, h, d in ((-1.75, 1.45, 1.4, 0.95), (-0.75, 2.0, 2.0, 1.0), (0.3, 2.3, 2.6, 1.05), (1.3, 2.0, 2.9, 0.9)):
        t.bloque([(-w, y0, zc - d), (w, y0, zc - d), (-w * 1.04, y0, zc + d), (w * 1.04, y0, zc + d),
                  (-w * 0.78, y0 + h * 0.62, zc - d * 0.9), (w * 0.78, y0 + h * 0.62, zc - d * 0.9), (-w * 0.82, y0 + h * 0.7, zc + d), (w * 0.82, y0 + h * 0.7, zc + d),
                  (-w * 0.3, y0 + h, zc - d * 0.7), (w * 0.3, y0 + h, zc - d * 0.7), (-w * 0.34, y0 + h * 1.08, zc + d * 1.05), (w * 0.34, y0 + h * 1.08, zc + d * 1.05)], 'quitina', bisel=0.09)
        # el canto de cada gajo, de otro tono
        t.bloque([(-w * 0.84, y0 + h * 0.66, zc + d * 1.0), (w * 0.84, y0 + h * 0.66, zc + d * 1.0), (-w * 0.36, y0 + h * 1.06, zc + d * 1.03), (w * 0.36, y0 + h * 1.06, zc + d * 1.03),
                  (-w * 0.8, y0 + h * 0.6, zc + d * 1.16), (w * 0.8, y0 + h * 0.6, zc + d * 1.16), (-w * 0.32, y0 + h * 0.98, zc + d * 1.2), (w * 0.32, y0 + h * 0.98, zc + d * 1.2)], 'placa', bisel=0.04)
    # la proa: una cuña baja con su hilera de puntos
    t.bloque([(-1.55, y0, 1.9), (1.55, y0, 1.9), (-1.05, y0, 3.2), (1.05, y0, 3.2), (-1.35, 5.2, 1.9), (1.35, 5.2, 1.9), (-0.85, 4.7, 3.15), (0.85, 4.7, 3.15)], 'placa', bisel=0.08)
    for x in (-0.6, -0.2, 0.2, 0.6):
        punto_de_luz(t, (x, 4.28, 3.17), 0.11)
    # la púa de la cola
    F.pua(t, (0, 4.6, -2.3), (0, 6.0, -3.5), 0.4, 'filo', bisel=0.04)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            # el brazo corto y grueso, el codo en alto, y la cuchilla que cae hacia adelante
            hombro, codo, punta = (1.75, 5.3, 1.3), (2.65, 8.1, 1.3), (1.2, 4.3, 4.4)
            F.gajo(t, hombro, codo, 0.62, 0.46, 'quitina', n=5, bisel=0.08)
            cuchilla(t, codo, punta, cara_=(0.72, 0.2, 0.66), ancho=1.15)
            # las patas: dos púas por lado que agarran la peana
            for zc in (-0.2, -1.5):
                F.pua(t, (1.95, 4.7, zc), (2.9, 2.6, zc - 0.2), 0.36, 'quitina', bisel=0.05)


def perforador(t):
    """El grande: caparazón acorazado y una cabeza de tres mandíbulas que se cierran en taladro."""
    peana_enjambre(t)
    k = 1.14                # más ancho y más alto que el resto: desborda un poco la peana
    with t.con(mover=(0, 3.7 * (1 - k), 0), escala=k):
        cuerpo_perforador(t)


def cuerpo_perforador(t):
    # el cuerpo: una campana facetada, con tres placas de coraza encimadas atrás
    t.torno([(2.75, 3.7), (3.05, 4.3), (3.0, 5.6), (2.6, 7.0), (1.9, 8.2), (0.9, 8.9), (0, 9.0)], 9, 'quitina', ez=1.0, fase=20, bisel=0.1)
    for y0, y1, r0, r1, a in ((4.0, 5.5, 3.22, 3.1, 62), (5.3, 6.9, 3.0, 2.62, 70), (6.7, 8.2, 2.5, 1.9, 80)):
        t.cinta([(y0, r0, r0, a, 360 - a), ((y0 + y1) / 2, (r0 + r1) / 2 + 0.12, (r0 + r1) / 2 + 0.12, a - 4, 364 - a), (y1, r1, r1, a, 360 - a)], 7, 'placa', grosor=0.3, bisel=0.07)
        t.cinta([(y1 - 0.12, r1 + 0.04, r1 + 0.04, a, 360 - a), (y1 + 0.2, r1 - 0.12, r1 - 0.12, a + 2, 358 - a)], 7, 'filo', grosor=0.16, bisel=0.03)
    # la cresta del lomo
    for k, (y, z, h) in enumerate(((8.6, -0.9, 1.0), (7.6, -1.9, 0.9), (6.2, -2.6, 0.8))):
        F.pua(t, (0, y, z), (0, y + h, z - 0.75), 0.42, 'filo', n=4, bisel=0.04)
    # la cabeza: cuello, tres mandíbulas y la brasa de adentro
    with t.con(mover=(0, 7.4, 0.7), girar=(30, 0, 0)):
        t.torno([(1.9, -0.4), (2.05, 0.2), (1.8, 0.9), (1.2, 1.1)], 9, 'quitina', bisel=0.08)
        t.torno([(1.86, 0.5), (2.0, 0.62), (2.0, 0.86), (1.86, 0.98)], 9, 'filo', bisel=0.03)
        t.torno([(0.0, 0.6), (0.85, 0.9), (0.6, 2.2), (0, 3.1)], 6, 'ambar', bisel=0.04)
        for g in (0, 120, 240):
            with t.con(girar=(0, g + 60, 0)):
                t.bloque([(-0.95, 0.75, 1.0), (0.95, 0.75, 1.0), (-0.75, 0.75, 1.75), (0.75, 0.75, 1.75), (0, 0.6, 2.05),
                          (-0.7, 2.4, 0.95), (0.7, 2.4, 0.95), (0, 2.3, 1.7), (-0.3, 3.7, 0.42), (0.3, 3.7, 0.42), (0, 3.6, 0.95), (0, 4.6, 0.14)], 'placa', bisel=0.07)
                t.bloque([(-0.12, 2.2, 1.6), (0.12, 2.2, 1.6), (0, 2.1, 1.86), (-0.1, 3.6, 0.9), (0.1, 3.6, 0.9), (0, 3.55, 1.1), (0, 4.7, 0.2)], 'filo', bisel=0.02)
        for g in (60, 180, 300):           # los puntos, entre mandíbula y mandíbula
            with t.con(girar=(0, g + 60, 0)):
                punto_de_luz(t, (0, 0.2, 1.98), 0.22)
                punto_de_luz(t, (0.42, -0.1, 1.9), 0.14)
                punto_de_luz(t, (-0.42, -0.1, 1.9), 0.14)
    # dos garras cortas adelante, apoyadas en la peana
    for espejo in (False, True):
        with t.con(espejo=espejo):
            F.gajo(t, (2.2, 5.4, 1.4), (2.75, 3.5, 2.3), 0.62, 0.5, 'quitina', n=5, bisel=0.08)
            F.pua(t, (2.7, 3.7, 2.2), (2.8, 2.75, 2.75), 0.4, 'filo', bisel=0.04)


def arco(w, h, z, y0, n=6, p=0.8):
    """Medio aro facetado, parado en y0: el corte de una placa del lomo."""
    pts = []
    for i in range(n + 1):
        a = math.pi * i / n
        pts.append((w * math.copysign(abs(math.cos(a)) ** p, math.cos(a)), y0 + h * math.sin(a) ** p, z))
    return pts


def roedor(t):
    """El más chico: bajo y alargado, sin cuchillas. Un lomo en gota de placas encimadas,
    seis patitas cortas y, adelante, una boca redonda con su corona de dientes: no pelea,
    roe las cápsulas."""
    peana_enjambre(t)
    k = 1.15
    with t.con(mover=(0, 3.8 * (1 - k), -0.1), escala=k):
        cuerpo_roedor(t)


def cuerpo_roedor(t):
    y0 = 3.78
    # el lomo: de la cola a los hombros, cada placa monta sobre la de atrás
    for zc, w, h, d in ((-2.0, 0.72, 0.78, 0.52), (-1.25, 1.05, 1.1, 0.58), (-0.4, 1.36, 1.42, 0.64), (0.55, 1.6, 1.72, 0.72)):
        t.bloque(arco(w, h, zc - d, y0) + arco(w * 0.86, h * 0.84, zc + d, y0), 'quitina', bisel=0.08)
        # el canto de atrás de cada placa, de otro tono
        t.bloque(arco(w * 1.035, h * 1.035, zc - d - 0.05, y0) + arco(w * 1.01, h * 1.01, zc - d + 0.26, y0), 'placa', bisel=0.04)
    # la cola
    F.pua(t, (0, 4.2, -2.3), (0, 4.55, -2.8), 0.3, 'quitina', bisel=0.05)
    F.pua(t, (0, 4.45, -2.62), (0, 4.75, -3.0), 0.14, 'filo', bisel=0.02)
    # la cabeza: un capuchón que mira hacia adelante y un poco hacia arriba, con la boca
    with t.con(mover=(0, 4.5, 1.3), girar=(68, 0, 0)):
        t.torno([(1.4, -0.5), (1.48, 0.3), (1.3, 0.92), (1.02, 1.14), (0.8, 1.0), (0.62, 0.5), (0, 0.4)], 8, 'quitina', ez=0.84, fase=22.5, bisel=0.08)
        t.torno([(1.3, 0.9), (1.36, 1.02), (1.1, 1.26), (0.96, 1.12)], 8, 'placa', ez=0.84, fase=22.5, bisel=0.03)
        for i in range(8):                 # la corona de dientes
            g = (i + 0.5) / 8 * TAU
            F.pua(t, (math.sin(g) * 0.84, 1.0, math.cos(g) * 0.84 * 0.84), (math.sin(g) * 0.4, 1.78, math.cos(g) * 0.4 * 0.84), 0.21, 'filo', bisel=0.03)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            # los dos puntos de luz: en las esquinas de arriba de la boca, mirando hacia afuera
            with t.con(mover=(0, 4.5, 1.3), girar=(68, 0, 0)):
                with t.con(mover=(0.82, 1.1, -0.69), girar=(-47, 140, 0)):
                    punto_de_luz(t, (0, 0, 0), 0.23)
            # las patitas: muslo corto y una púa que pisa la peana
            for zc, w in ((0.85, 1.5), (-0.15, 1.36), (-1.15, 1.02)):
                rodilla = (w + 0.4, 4.72, zc + 0.08)
                F.gajo(t, (w * 0.7, 4.4, zc), rodilla, 0.3, 0.24, 'quitina', n=4, bisel=0.05)
                F.pua(t, rodilla, (w + 0.46, 3.74, zc + 0.2), 0.22, 'placa', bisel=0.04)


def mosquito(t):
    """El que vuela: un cuerpo fino colgado de cuatro alas de hoja, con las patas largas
    apoyadas apenas en la peana y una aguja adelante. La panza es de ámbar: ahí junta lo que
    chupa."""
    peana_enjambre(t)

    def aro(y, z, rx, ry, n=8):
        return [(math.cos((i + 0.5) / n * TAU) * rx, y + math.sin((i + 0.5) / n * TAU) * ry, z) for i in range(n)]
    # el tórax, jorobado, y la cabeza
    t.tramo([aro(8.7, -0.95, 0.5, 0.45), aro(9.15, -0.5, 1.05, 1.0), aro(9.35, 0.35, 1.22, 1.2), aro(9.1, 1.15, 0.85, 0.85), aro(8.85, 1.5, 0.5, 0.5)], 'quitina', bisel=0.07)
    t.bloque(arco(0.95, 1.05, -0.7, 9.35, n=5) + arco(1.12, 1.3, 0.35, 9.4, n=5) + arco(0.6, 0.8, 1.15, 9.2, n=5), 'placa', bisel=0.06)
    t.tramo([aro(8.75, 1.45, 0.42, 0.42), aro(8.62, 1.85, 0.68, 0.62), aro(8.4, 2.4, 0.52, 0.46), aro(8.2, 2.7, 0.2, 0.2)], 'quitina', bisel=0.05)
    # la aguja, con sus dos estiletes
    F.pua(t, (0, 8.32, 2.5), (0, 6.35, 5.5), 0.2, 'filo', n=5, bisel=0.02)
    for x in (-0.24, 0.24):
        F.pua(t, (x, 8.2, 2.5), (x * 0.7, 7.2, 4.1), 0.11, 'placa', n=4, bisel=0.02)
    # el abdomen: tres gajos que cuelgan hacia atrás, con la panza encendida entre uno y otro
    t.tramo([aro(8.55, -0.8, 0.34, 0.34), aro(8.1, -1.5, 0.8, 0.74), aro(7.45, -2.4, 0.98, 0.9), aro(6.65, -3.3, 0.78, 0.7), aro(5.95, -4.0, 0.36, 0.34), aro(5.6, -4.4, 0.08, 0.08)], 'ambar', bisel=0.05)
    for (y0, z0, r0), (y1, z1, r1) in (((8.42, -1.0, 0.62), (8.0, -1.62, 0.96)), ((7.78, -1.95, 1.04), (7.3, -2.6, 1.1)), ((6.98, -2.95, 1.02), (6.4, -3.55, 0.8)), ((6.15, -3.8, 0.58), (5.5, -4.55, 0.12))):
        t.tramo([aro(y0, z0, r0, r0 * 0.94), aro(y1, z1, r1, r1 * 0.94)], 'quitina', bisel=0.05)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            punto_de_luz(t, (0.4, 8.75, 2.3), 0.2)
            # las alas: hojas largas y planas, echadas hacia atrás; las de atrás, más cortas
            for raiz, punta, ancho, cae in (((0.7, 10.2, 0.45), (5.0, 12.3, -2.6), 1.25, 0.1), ((0.75, 9.9, -0.35), (4.1, 10.2, -4.2), 1.0, -0.15)):
                a, b = Vector(raiz), Vector(punta)
                eje = (b - a).normalized()
                w = eje.cross(Vector((0.25, 1, 0.1))).normalized()
                if w.z < 0:
                    w = -w
                n = w.cross(eje).normalized() * 0.07
                borde = []
                for k, g in ((0.0, 0.16), (0.3, 0.6), (0.62, 0.86), (0.86, 0.7), (1.0, 0.22)):
                    c = a.lerp(b, k)
                    for d in (n, -n):
                        borde += [tuple(c + w * ancho * g * 0.55 + d), tuple(c - w * ancho * g * 0.45 + d)]
                t.bloque(borde, 'placa', bisel=0.02)
                nervio = []
                for k, g in ((0.0, 0.16), (0.3, 0.6), (0.62, 0.86), (0.86, 0.7), (1.0, 0.22)):
                    c = a.lerp(b, k) + w * ancho * g * 0.55
                    for d in (n * 1.7, -n * 1.7):
                        nervio += [tuple(c + w * 0.08 + d * 0.6), tuple(c - w * 0.12 + d)]
                t.bloque(nervio, 'filo', bisel=0.02)
            # las patas: finas, con la rodilla más alta que el cuerpo
            for zc, rod, pie in ((0.9, (2.3, 8.3, 2.0), (1.75, 3.9, 1.5)), (0.1, (2.75, 8.6, 0.1), (2.1, 3.9, 0.0)), (-0.5, (2.35, 8.3, -1.5), (1.7, 3.9, -1.35))):
                F.gajo(t, (0.6, 8.6, zc), rod, 0.2, 0.15, 'quitina', n=4, bisel=0.03)
                F.pua(t, rod, pie, 0.17, 'quitina', n=4, bisel=0.03)


# ---------- los tres del relevo que duermen junto a la bodega (capítulo 7) ----------

TUN_FINO = [(y, rx * 0.9, rz * 0.92) for y, rx, rz in F.TUN]


def tira_cruzada(t, x0, y0, x1, y1, ancho, mat, tun=F.TUN, alto=0.12):
    """Una correa derecha sobre el pecho, de (x0, y0) a (x1, y1)."""
    n = math.hypot(x1 - x0, y1 - y0)
    px, py = -(y1 - y0) / n * ancho / 2, (x1 - x0) / n * ancho / 2
    t.calco(F.sobre_torso(tun), tupido([(x0 - px, y0 - py), (x1 - px, y1 - py), (x1 + px, y1 + py), (x0 + px, y0 + py)], 0.22), mat, alto=alto, anillos=2, bisel=0.02)


def barba(t, cab, tope, mat='barba', a=104, abajo=6.72, k=1.045, n=40, filas=6):
    """Barba corta, pegada a la cara, de patilla a patilla. tope(grados): hasta dónde sube."""
    def en(y, g):
        s = max(-0.999, min(0.999, (y - cab.c[1]) / cab.ry))
        c, r = cab.perfil(s), math.radians(g)
        ancho = cab.rx * (1 - cab.mandibula * suave(-0.15, -0.95, s))
        return (cab.c[0] + ancho * c * cab._pot(math.sin(r)) * k, y, cab.c[2] + cab.rz * c * cab._pot(math.cos(r)) * k)

    grados = [-a + 2 * a * i / n for i in range(n + 1)]
    t.malla([[en(abajo + (tope(abs(g)) - abajo) * j / filas, g) for g in grados] for j in range(filas + 1)], mat, cerrada=False, grosor=0.14, ref=cab.c, bisel=0.03)


def linterna(t, a=60, x=0.0):
    """La linterna de casco, en su correa: un tambor corto que mira adelante y arriba."""
    F.banda(t, CASCO, 10.5, 10.86, 'correa', k=1.03, grosor=0.14, pasos=2, bisel=0.03)
    p = punto(CASCO, x, 40, 1.0)
    with t.con(mover=p, girar=(66, 0, 0)):
        t.torno([(0.54, -0.1), (0.58, 0.12), (0.49, 0.24), (0.49, 0.46), (0.6, 0.56), (0.58, 0.72), (0.44, 0.74), (0, 0.74)], 12, 'grafito', bisel=0.04)
        t.torno([(0.4, 0.66), (0.4, 0.79), (0, 0.82)], 12, 'foco', bisel=0.02)


def barba_duarte(t, cab):
    """El bigote al medio, y de ahí la barba, que sube por la mejilla hasta la patilla."""
    barba(t, cab, lambda g: 7.72 + 1.1 * suave(20, 58, g) + 0.07 * math.cos(g * 0.42))
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(cab.z, tupido([(0.0, 7.62), (0.5, 7.5), (0.92, 7.56), (0.62, 7.82), (0.2, 7.98), (0.0, 7.94)]), 'bigote', alto=0.24, bisel=0.03)


def contramaestre(t):
    """Duarte: ancho y macizo, de barba canosa y gorro de lana, con el arnés de cargar
    cruzado al pecho y la linterna de la bodega en el casco."""
    F.peana(t, 'perla', aro='acento', gema='acento')
    F.torso(t, 'traje', TUN_ANCHO)
    # el arnés: dos correas en cruz, la cintura y la argolla donde engancha
    for s in (-1, 1):
        tira_cruzada(t, s * 1.62, 5.42, -s * 1.4, 4.24, 0.5, 'arnes', TUN_ANCHO, alto=0.17 if s < 0 else 0.24)
    z = F.sobre_torso(TUN_ANCHO)
    hexa = lambda r: [(r * math.sin((i + 0.5) / 8 * TAU), 4.78 + r * math.cos((i + 0.5) / 8 * TAU)) for i in range(8)]
    t.calco(z, hexa(0.52), 'acero', alto=0.3, bisel=0.04)
    t.calco(z, hexa(0.3), 'arnes', alto=0.36, bisel=0.03)
    for s in (-1, 1):                          # las hebillas
        t.calco(z, rrect(s * 1.05 - 0.26, 5.02, s * 1.05 + 0.26, 5.3, 0.06, 2), 'acero', alto=0.28, anillos=2, bisel=0.02)
    hombreras(t, mat='acento', vivo='grafito', r=1.28, x=2.5, y=4.95)
    aro_cuello(t)
    mochila(t)
    with F.con_cabeza(t):
        cab = Cabeza()
        cara(t, cab, ceja=tupido([(0.52, 9.0), (1.36, 9.07), (1.5, 9.13), (1.32, 9.22), (0.54, 9.16)]), ojo=((0.62, 1.4), (8.16, 8.8)))
        barba_duarte(t, cab)
        cofia(t, cab, 'gorro', frente=9.62)
        F.banda(t, cab, 9.5, 9.92, 'vuelta', k=1.105, grosor=0.16, pasos=2, bisel=0.04)
        casco(t)
        for s in (-1, 1):
            franja(t, CASCO, s * 0.98, s * 1.66, 58, 150, 'acento')
        linterna(t)


def pelo_amparo(t, cab):
    """El flequillo de Amparo: recogido de cualquier manera, con dos mechas sueltas."""
    base = 9.66
    lamina_de_pelo(t, cab, base, [
        [(-1.97, 7.5), (-1.84, 7.46), (-1.7, 8.0), (-1.52, 8.7), (-1.62, 9.2), (-1.2, base)],
        [(-1.02, base), (-0.62, 9.2), (-0.42, 9.36), (-0.2, 8.72), (-0.06, 9.12), (0.2, base)],
        [(0.52, base), (0.9, 9.38), (1.26, base)],
        [(1.3, base), (1.62, 9.0), (1.72, 8.2), (1.84, 7.9), (1.97, 8.2)],
    ], techo=10.3)
    z = lambda x, y: cab.z(x, y) + 0.05
    for puntos in ([(-0.62, 9.42), (-0.3, 9.04), (-0.18, 9.6), (-0.4, 10.2), (-0.86, 10.2)], [(0.86, 9.5), (1.12, 9.72), (1.2, 10.2), (0.84, 10.2)]):
        t.calco(z, puntos, 'mecha', alto=0.05, bisel=0.015)


def tecnica(t):
    """Amparo: delgada, con el pelo recogido de cualquier manera, una bandolera de estuches y
    la lupa de trabajo rebatida a un costado del casco."""
    F.peana(t, 'perla', aro='acento', gema='acento')
    F.torso(t, 'traje', TUN_FINO)
    z = F.sobre_torso(TUN_FINO)
    tira_cruzada(t, 1.3, 5.4, -1.42, 4.02, 0.46, 'arnes', TUN_FINO, alto=0.12)
    for u in (0.2, 0.47, 0.74):                # los estuches de la bandolera
        cx, cy = 1.3 + (-1.42 - 1.3) * u, 5.4 + (4.02 - 5.4) * u
        g = math.atan2(4.02 - 5.4, -1.42 - 1.3)
        c, s = math.cos(g), math.sin(g)
        caja = lambda w, h: [(cx + x * c - y * s, cy + x * s + y * c) for x, y in rrect(-w, -h, w, h, 0.07, 2)]
        t.calco(z, caja(0.27, 0.36), 'acento', alto=0.34, anillos=2, bisel=0.03)
        t.calco(z, caja(0.27, 0.09), 'grafito', alto=0.4, anillos=2, bisel=0.02)
    hombreras(t, r=0.92, x=2.08)
    aro_cuello(t)
    mochila(t)
    with F.con_cabeza(t):
        cab = Cabeza()
        cara(t, cab, ceja=tupido([(0.56, 9.02), (1.1, 9.14), (1.44, 9.08), (1.48, 9.15), (1.12, 9.25), (0.58, 9.13)]), ojo=((0.58, 1.42), (7.88, 8.76)))
        pelo_amparo(t, cab)
        cofia(t, cab, 'pelo', pie=7.6, frente=10.16)
        casco(t)
        franja(t, CASCO, -2.1, 2.1, 86, 100, 'acento', nx=14)
        # la lupa, rebatida: el brazo y el aro con su lente
        a = punto(CASCO, 2.2, 78, 1.0)
        b = punto(CASCO, 1.32, 58, 1.1)
        F.vara(t, a, b, 0.12, 'grafito', n=6, bisel=0.02)
        with t.con(mover=a):
            t.torno([(0.0, -0.3), (0.3, -0.24), (0.3, 0.24), (0.0, 0.3)], 10, 'acento', bisel=0.03)
        with t.con(mover=punto(CASCO, 1.1, 52, 1.03), girar=(42, 24, 0)):
            t.torno([(0.44, 0.0), (0.66, 0.02), (0.68, 0.24), (0.5, 0.3), (0.44, 0.2)], 14, 'acento', bisel=0.03)
            t.torno([(0.5, 0.06), (0.5, 0.16), (0, 0.22)], 14, 'lente', bisel=0.02)


def pelo_lucio(t, cab):
    """El peinado de Lucio, con sus sienes grises, y el bigote fino."""
    # peinado hacia atrás: la frente despejada, con el pico al medio
    base = 9.86
    lamina_de_pelo(t, cab, base, [
        [(-0.7, base), (0.0, 9.62), (0.7, base)],
        [(-1.97, 8.36), (-1.78, 8.3), (-1.66, 8.9), (-1.6, 9.4), (-1.3, base)],
        [(1.3, base), (1.6, 9.4), (1.66, 8.9), (1.78, 8.3), (1.97, 8.36)],
    ], techo=10.3)
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(lambda x, y: cab.z(x, y) + 0.06, tupido([(1.66, 9.3), (1.72, 8.8), (1.8, 8.4), (1.92, 8.44), (1.94, 9.72), (1.74, 9.74)], 0.16), 'cana', alto=0.05, bisel=0.015)      # las sienes
            t.calco(cab.z, tupido([(0.05, 7.72), (0.56, 7.66), (0.66, 7.7), (0.4, 7.83), (0.05, 7.87)]), 'bigote', alto=0.07, anillos=2, bisel=0.015)


def reemplazo(t):
    """Lucio, el capitán de reemplazo: prolijo, de sienes grises y bigote fino, con el cuello
    alto del uniforme. Lleva los galones al revés que Quiroga (las puntas arriba) y tres
    franjas iguales sobre el casco."""
    F.peana(t, 'perla', aro='acento', gema='acento')
    F.torso(t, 'traje')
    panel(t, luces=())
    z = F.sobre_torso()
    for y in (4.62, 4.94):
        t.calco(z, [(-0.62, y - 0.16), (0, y), (0.62, y - 0.16), (0.62, y + 0.02), (0, y + 0.18), (-0.62, y + 0.02)], 'acento', alto=0.15, anillos=2, bisel=0.02)
    hombreras(t, mat='traje', vivo='acento')
    for espejo in (False, True):               # las charreteras: dos barras sobre cada hombro
        with t.con(espejo=espejo):
            with t.con(mover=(2.25, 5.0, 0.05), girar=(0, 0, -24)):
                for x in (-0.24, 0.24):
                    t.bloque([(x + dx, y, zz) for dx in (-0.13, 0.13) for y, zz in ((0.72, 0.62), (0.72, -0.62), (0.94, 0.42), (0.94, -0.42))], 'acento', bisel=0.03)
    aro_cuello(t)
    t.torno([(1.4, 6.28), (2.12, 6.34), (2.16, 6.52), (2.0, 6.62), (0, 6.62)], 16, 'acento', ez=0.95, bisel=0.04)
    mochila(t)
    with F.con_cabeza(t):
        cab = Cabeza()
        cara(t, cab, ceja=tupido([(0.5, 8.94), (1.36, 9.06), (1.52, 9.14), (1.34, 9.18), (0.5, 9.07)]), ojo=((0.62, 1.42), (8.08, 8.74)))
        pelo_lucio(t, cab)
        cofia(t, cab, 'pelo', pie=7.6, frente=10.16)
        casco(t)
        for x in (-0.86, 0.0, 0.86):
            franja(t, CASCO, x - 0.19, x + 0.19, 49, 150, 'acento', nx=1)


# ---------- cada pieza ----------

VERA = dict(tripulante('#8f5f40', '#6fa84a', ('#7a8a3c', '#434d1e', '#b7c67a'), ceja='#2f2729', pelo='#453b3f'),
            oreja=L('#7a4e34', rugoso=0.55), cana=L('#9c97a0', rugoso=0.5), delantal=L('#5b8c3d', rugoso=0.5), hoja=L('#8fce5a', rugoso=0.45))

NAVE = {
    'quiroga': (lambda t: astronauta(t, 'quiroga'), tripulante('#e3b084', '#eccf3a', ('#587292', '#2f4056', '#9fb4ca'), ceja='#85848f', pelo='#9698a3')),
    'ibarra': (lambda t: astronauta(t, 'ibarra'), tripulante('#b57c57', '#14a098', ('#1c8479', '#123f3e', '#63c4b8'), ceja='#2e1d1c', pelo='#573733')),
    'noemi': (lambda t: astronauta(t, 'noemi'), tripulante('#f0c6a6', '#4fc39c', ('#2f9c7a', '#1d5a49', '#7fdcb8'), ceja='#3f2a28', pelo='#5b3b37')),
    'greta': (lambda t: astronauta(t, 'greta'), tripulante('#ecc09a', '#f28a2e', ('#c07a34', '#7a4a1c', '#e6b46e'), ceja='#7c3324', pelo='#cc5236')),
    'maidana': (lambda t: astronauta(t, 'maidana'), tripulante('#9a624a', '#d3353a', ('#54505a', '#26232a', '#8d8794'), ceja='#1d1516', pelo='#33292c')),
    'nico': (lambda t: astronauta(t, 'nico'), tripulante('#efc39c', '#f4c12c', ('#2f78c4', '#1c4274', '#8cc0ee'), ceja='#7d5230', pelo='#dca24c')),
    'robles': (lambda t: astronauta(t, 'robles'), tripulante('#9c6a45', '#8aa23c', ('#4e3a2b', '#261b15', '#8c6f58'), ceja='#2a2020')),
    'dante': (lambda t: astronauta(t, 'dante'), tripulante('#e6bb90', '#4a7fd0', ('#4f86c4', '#2b4c74', '#a6c8ea'), ceja='#6a4a30', pelo='#b98a45')),
    'clara': (lambda t: astronauta(t, 'clara'), tripulante('#d6a37a', '#a274e6', ('#7a5fc4', '#3e2f6c', '#bcaae8'), ceja='#2a2230', pelo='#2e2636')),
    'duarte': (contramaestre, dict(tripulante('#a87850', '#a5552b', ('#5a5a48', '#26241c', '#969878'), ceja='#9a9591'),
                                   barba=L('#87827f', rugoso=0.65), bigote=L('#aba6a2', rugoso=0.6), gorro=L('#4a5058', rugoso=0.65), vuelta=L('#5d646d', rugoso=0.65),
                                   arnes=L('#4b413c', rugoso=0.6), foco=L('#ffe9b0', rugoso=0.2))),
    'amparo': (tecnica, dict(tripulante('#edc6a4', '#27bdd2', ('#5f8a52', '#2f4a2a', '#a4c795'), ceja='#6f3f28', pelo='#8f4a2c'),
                             mecha=L('#ad6540', rugoso=0.5), arnes=L('#4b4f59', rugoso=0.6))),
    'lucio': (reemplazo, dict(tripulante('#d9ae88', '#8a2747', ('#566270', '#2b333d', '#96a3b0'), ceja='#3a3234', pelo='#3d3537'),
                              cana=L('#a5a2a6', rugoso=0.5), bigote=L('#4a4144', rugoso=0.5))),
    'vera': (agronoma, VERA),
    'veraCasco': (agronoma_casco, VERA),
    'cortador': (cortador, {}),
    'perforador': (perforador, {}),
    'roedor': (roedor, {}),
    'mosquito': (mosquito, {}),
}
# Los que no tienen cara: el retrato toma el cuerpo entero. Para cada uno, hacia dónde
# mira la cámara, desde qué distancia, y qué pinturas merecen más textura.
ENTEROS = {
    'cortador': dict(centro=(0, 6.1, 0.7), dist=34, densas=('ambar', 'filo')),
    'perforador': dict(centro=(0, 8.2, 0.4), dist=44, densas=('ambar', 'filo')),
    'roedor': dict(centro=(0, 4.3, 0.3), dist=24, densas=('ambar', 'filo')),
    'mosquito': dict(centro=(0, 7.9, 0.2), dist=40, densas=('ambar', 'filo')),
}


def construir(look):
    armar, pinturas = NAVE[look]
    t = Taller(dict(F.COMUNES, **dict(LIMPIAS, **pinturas)))
    t.poda_exacta = True        # la antena de Nico tiene las dos puntas metidas en otra cosa
    armar(t)
    return t


if __name__ == '__main__':
    if '--lista' in sys.argv or len(sys.argv) < 2 or sys.argv[1] not in NAVE:
        print(' '.join(NAVE))
    else:
        look = sys.argv[1]
        if look in ENTEROS:
            cuadro = dict(ENTEROS[look])
            densas = cuadro.pop('densas')
            F.principal(look, lambda: construir(look), densas=densas, hornear=dict(tam=512, muestras=48),
                        retrato=dict(dict(giro=-24, cabeceo=14), **cuadro))
        else:
            # la tripulación se ve de cerca, en la ficha de detalle: el doble de textura
            F.principal(look, lambda: construir(look), hornear=dict(tam=1024, muestras=128 if look == 'nico' else 32))    # la cara de Nico deja ver el fondo del casco, que con pocas muestras sale granulado
