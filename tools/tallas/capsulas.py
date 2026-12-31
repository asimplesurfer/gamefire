"""Las cápsulas de sueño, las cunas acostadas del dormitorio y quien duerme adentro.

Una cápsula se arma en el juego con tres piezas (godot/src/render/capsulas.gd): la carcasa,
abierta adelante y con su interior tallado; quien duerme, que es su misma pieza del tablero
(busto, casco y peana, de nave.py) con los ojos cerrados; y el vidrio, una malla aparte porque
va traslúcido (vidrio.gdshader). Así se ve de quién es cada cápsula sin leer el nombre.

    python3 tools/tallas/capsulas.py <look> --fotos <carpeta> [--borrador]
    python3 tools/tallas/capsulas.py <look> [<look>…]     # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/capsulas.py retratos [<quien>…]  # la foto de cada uno en su cápsula, para la ficha
    python3 tools/tallas/capsulas.py --lista

Las medidas van en décimas de casilla, con el piso en y = 0 y el frente en +z. Dónde va quien
duerme en cada cápsula lo dice PUESTO, que también sale en src/art/capsulas_puesto.js para que el tablero lo ponga igual.
"""
import json
import math
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
import nave as N  # noqa: E402
from figura import RAIZ, Taller, rrect  # noqa: E402
from nave import L, LIMPIAS, Forma, cascara  # noqa: E402

TAU = math.tau

PINTURAS = {
    'tibio': L('#d98a3a', rugoso=0.5), 'frio': L('#2c6f88', rugoso=0.4), 'hondo': L('#1b212a', rugoso=0.6),
    'acolchado': L('#56606c', rugoso=0.8), 'colcha': L('#78838f', rugoso=0.8), 
    'casco': L('#dfe5ea', rugoso=0.4),
}


# ---------- la cápsula de pie ----------

class Pastilla(Forma):
    """Un óvalo alargado y de puntas romas: la carcasa de una cápsula."""

    @staticmethod
    def perfil(s):
        return max(0.0, 1 - abs(s) ** 3.2) ** (1 / 3.2)


POD = Pastilla(c=(0, 5.3, 0), rx=2.85, ry=5.3, rz=2.3, n=2.3, mandibula=0.0)
OJO_POD = (68, 2.55, 9.55)            # la abertura del vidrio: media apertura, y de qué altura a qué altura
PIE_POD = (0, 1.4, 0.95)              # dónde apoya la punta de abajo: adelante del medio, porque se reclina
RECLINA = -16                         # echada hacia atrás, para que el vidrio se vea desde arriba

# Dónde va quien duerme: corrido, girado (en grados, sobre x) y a qué escala.
PUESTO = {
    'capsula': dict(mover=(0, 1.75, 0.0), girar=0, escala=0.64),
    'cuna': dict(mover=(0, 3.35, 3.55), girar=-90, escala=1.0),
}


def afinar(contorno, paso=0.3):
    """El mismo contorno con un punto cada `paso`: lo que se calca sobre una superficie
    curva necesita lados cortos, o los largos se hunden en ella."""
    pts = []
    for (x0, y0), (x1, y1) in zip(contorno, contorno[1:] + contorno[:1]):
        n = max(1, math.ceil(math.hypot(x1 - x0, y1 - y0) / paso))
        pts += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    return pts


def muelle(t, aro):
    """La base de una cápsula: el pie y el aro de las peanas (la misma huella) y, en vez de
    la cintura y la copa, un zócalo bajo donde encaja."""
    t.torno([(2.8, 0), (3, 0.2), (3, 1.2), (2.86, 1.48), (2.6, 1.6)], 48, 'perla', liso=True, bisel=0.06, angulo=20)
    t.torno([(2.5, 1.56), (2.66, 1.66), (2.66, 2.08), (2.5, 2.18)], 48, aro, liso=True, bisel=0.04, angulo=20)
    t.torno([(2.4, 2.12), (2.32, 2.34), (1.9, 2.5), (0, 2.5)], 48, 'perla', liso=True)
    # el zócalo: un aro que abraza la cápsula reclinada. Cada vuelta es el corte de la
    # cápsula a esa altura (corrido hacia atrás, como ella) y un poco más
    ca, ta = math.cos(math.radians(RECLINA)), math.tan(math.radians(RECLINA))

    def vuelta(y, m, n=28):
        r = POD.perfil(((y - PIE_POD[1]) / ca - POD.c[1]) / POD.ry)
        zc = PIE_POD[2] + ta * (y - PIE_POD[1]) - 0.08
        return [(math.sin(i / n * TAU) * (POD.rx * r + m), y, zc + math.cos(i / n * TAU) * (POD.rz * r / ca + m)) for i in range(n)]
    t.tramo([vuelta(y, m) for y, m in ((2.0, 0.12), (2.2, 0.24), (2.7, 0.24), (2.86, 0.12), (2.86, -0.4))], 'grafito', bisel=0.05)


def capsula(t, como):
    """Una cápsula de sueño criogénico, parada y reclinada sobre su muelle. como: 'tibia', en
    deshielo, con el interior encendido; 'fria', con alguien que duerme; 'vacia', apagada; o
    'blindada', con las persianas bajas (la de la sala de relevo en pleno asalto)."""
    blindada = como == 'blindada'
    muelle(t, 'ambar' if como == 'tibia' else 'grafito')
    luz = {'tibia': 'ambar', 'fria': 'luz', 'vacia': 'grafito', 'blindada': 'grafito'}[como]
    ap, y0, y1 = OJO_POD
    with t.con(mover=PIE_POD, girar=(RECLINA, 0, 0)):
        carcasa = cascara(t, POD, 'casco', ventana=OJO_POD, grosor=0.26)
        carcasa.data.materials.append(t.mat({'tibia': 'tibio', 'fria': 'frio'}.get(como, 'hondo')))      # adentro, del color de su luz
        carcasa.modifiers['grosor'].material_offset = carcasa.modifiers['grosor'].material_offset_rim = 1
        cascara(t, POD, 'grafito', ventana=OJO_POD, marco=True, k=1.03, grosor=0.24, bisel=0.05)
        if blindada:                              # las persianas: cada tabla monta sobre la de abajo
            n = round((y1 - y0) / 0.62)
            for j in range(n):
                ya, yb = y0 + (y1 - y0) * j / n, y0 + (y1 - y0) * (j + 1) / n
                t.malla([POD.contorno(ya - 0.05, 1.015, 20, -ap, ap), POD.contorno(yb + (0.2 if j == n - 1 else 0), 0.96, 20, -ap, ap)], 'grafito', cerrada=False, grosor=0.16, ref=POD.c, bisel=0.03)
        else:
            t.torno([(2.35, 1.2), (2.35, 1.6), (2.2, 1.75), (0, 1.75)], 32, 'grafito', ez=0.86, bisel=0.04)      # donde se para la peana
            # el respaldo: almohadones de lado a lado, y dos tiras de luz a los costados
            n = 6
            for j in range(n):
                ya, yb = 2.2 + 6.9 * j / n, 2.2 + 6.9 * (j + 0.84) / n
                t.malla([POD.contorno(ya + (yb - ya) * q, 0.84 + (0.05 if q in (0.0, 1.0) else 0.0), 14, 112, 248) for q in (0.0, 0.2, 0.8, 1.0)], 'acolchado' if como != 'tibia' else 'colcha',
                        cerrada=False, grosor=0.2, ref=POD.c, bisel=0.05)
            for espejo in (False, True):
                with t.con(espejo=espejo):
                    t.malla([POD.contorno(3.0 + 6.0 * j / 12, 0.89, 2, ap + 9, ap + 19) for j in range(13)], luz, cerrada=False, grosor=0.06, ref=(0, 6, 0), bisel=0.01)
        # la junta de la carcasa, y el tablero al pie con el testigo
        F.banda(t, POD, 9.86, 9.98, 'grafito', k=1.012, grosor=0.1, pasos=1, n=32, bisel=0.02)
        t.calco(POD.z, rrect(-0.74, 1.62, 0.74, 2.2, 0.14), 'gris', alto=0.09, bisel=0.03)
        for i in range(3):
            cx = -0.42 + 0.42 * i
            t.calco(POD.z, rrect(cx - 0.12, 1.8, cx + 0.12, 2.02, 0.05, 2), luz if como == 'tibia' or i == 0 else 'grafito', alto=0.15, anillos=2, bisel=0.02)


def vidrio_capsula(t):
    """El vidrio: la parte de la cápsula que falta en la carcasa, apenas más adentro."""
    ap, y0, y1 = OJO_POD
    nu, nv = 28, 24
    with t.con(mover=PIE_POD, girar=(RECLINA, 0, 0)):
        filas = [POD.contorno(y0 - 0.12 + (y1 - y0 + 0.24) * j / nv, 0.985, nu, -ap - 3, ap + 3) for j in range(nv + 1)]
        lamina(t, filas)


def lamina(t, filas):
    """Una hoja de vidrio: una sola cara, con u de lado a lado y v de abajo hacia arriba (el
    sombreador saca de ahí la escarcha de los bordes y el reflejo)."""
    import bmesh
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new('uv')
    V = [[bm.verts.new(t.P(p)) for p in fila] for fila in filas]
    nv, nu = len(V) - 1, len(V[0]) - 1
    for j in range(nv):
        for i in range(nu):
            c = bm.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
            for l, (a, b) in zip(c.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))):
                l[uv].uv = (a / nu, b / nv)
    t.obj(bm, 'vidrio', liso=True, ref=None)


# ---------- la cuna acostada ----------

LARGO, ANCHO = 19.0, 9.3               # la cuna entera: ocupa dos casillas, con la cabecera en -z


def vuelta_cuna(y, m, r, n=6):
    """Una vuelta de la cuna a la altura y, achicada m por lado y con las esquinas de radio r."""
    return [(x, y, z) for x, z in rrect(-ANCHO / 2 + m, -LARGO / 2 + m, ANCHO / 2 - m, LARGO / 2 - m, r, n)]


def cuna(t, con_alguien):
    """Una cuna del dormitorio: una bañera baja, acolchada, con la almohada en la cabecera, el
    calce donde apoya la peana y, a los pies, el equipo que la mantiene fría. Con alguien adentro
    tiene las luces encendidas y va cerrada con su vidrio; vacía queda apagada y sin tapa."""
    luz = 'luz' if con_alguien else 'grafito'
    fondo = 'frio' if con_alguien else 'hondo'
    t.tramo([vuelta_cuna(0, 0.75, 1.5), vuelta_cuna(0.7, 0.55, 1.6)], 'grafito', bisel=0.08)
    # la bañera: sube por afuera, dobla en el borde y baja por adentro hasta el fondo
    t.tramo([vuelta_cuna(0.7, 0.3, 1.8), vuelta_cuna(1.3, 0.0, 2.0), vuelta_cuna(3.0, 0.0, 2.0), vuelta_cuna(3.6, 0.3, 1.8), vuelta_cuna(3.6, 0.72, 1.5)], 'casco', tapas=False, bisel=0.12)
    t.tramo([vuelta_cuna(3.62, 0.62, 1.5), vuelta_cuna(3.78, 0.66, 1.5), vuelta_cuna(3.78, 0.92, 1.3), vuelta_cuna(3.4, 0.96, 1.3)], 'grafito', tapas=False, grosor=0.1, bisel=0.02)
    t.tramo([vuelta_cuna(3.5, 0.92, 1.3), vuelta_cuna(0.6, 1.0, 1.2), vuelta_cuna(0.3, 1.5, 0.8)], fondo, bisel=0.02, tapas=False)
    t.bloque([(x, y, z) for x in (-3.4, 3.4) for z in (-8.2, 8.2) for y in (0.1, 0.32)], fondo)
    # el acolchado: la almohada, y tres tramos hasta el calce
    t.bloque([(x, y, z) for x in (-3.3, 3.3) for z in (-8.2, -3.5) for y in (0.3, 0.75)] + [(x, 1.1, z) for x in (-2.8, 2.8) for z in (-7.7, -4.0)], 'colcha', bisel=0.2)
    for j in range(3):
        z0, z1 = -3.3 + 5.6 * j / 3, -3.3 + 5.6 * (j + 0.93) / 3
        t.bloque([(x, y, z) for x in (-3.3, 3.3) for z in (z0, z1) for y in (0.3, 0.55)] + [(x, 0.8, z) for x in (-2.8, 2.8) for z in (z0 + 0.2, z1 - 0.2)], 'acolchado', bisel=0.1)
    # el calce: media argolla donde encaja el pie de la peana
    n = 12
    arco = lambda r, z: [(math.sin(math.radians(-88 + 176 * i / n)) * r, 3.35 - math.cos(math.radians(-88 + 176 * i / n)) * r, z) for i in range(n + 1)]
    t.malla([arco(3.12, 2.5), arco(3.12, 3.5)], 'grafito', cerrada=False, grosor=-0.24, ref=(0, 3.35, 3), bisel=0.03)
    # el tope de los pies: contra él apoya la peana, y ahí termina el vidrio
    disco = [(math.sin(math.radians(a)) * 3.3, max(0.3, 3.35 + math.cos(math.radians(a)) * 3.3)) for a in range(0, 360, 15)]
    t.bloque([(x, y, z) for x, y in disco for z in (3.62, 3.86)], 'casco', bisel=0.06)
    # el equipo, a los pies: la tapa en pendiente, la rejilla y el tablero
    t.bloque([(x, y, z) for x in (-3.55, 3.55) for y, z in ((0.3, 3.75), (3.7, 3.75), (4.7, 4.3), (4.55, 7.6), (3.6, 8.5), (0.3, 8.5))], 'casco', bisel=0.16)
    t.bloque([(x, y, z) for x in (-3.6, 3.6) for y, z in ((3.3, 3.62), (3.3, 3.8), (4.35, 3.92), (4.35, 4.1))], 'grafito', bisel=0.05)
    for i in range(4):
        z = 4.75 + 0.42 * i
        t.bloque([(x, y, zz) for x in (-2.3, 2.3) for y in (4.5, 4.76) for zz in (z, z + 0.2)], 'grafito', bisel=0.03)
    t.bloque([(x, y, z) for x in (-1.7, 1.7) for y in (4.45, 4.8) for z in (6.62, 7.5)], 'gris', bisel=0.08)
    for i in range(3):
        cx = -0.95 + 0.95 * i
        t.bloque([(cx + dx, y, z) for dx in (-0.28, 0.28) for y in (4.7, 4.92) for z in (6.84, 7.28)], luz if i < 2 else 'grafito', bisel=0.04)
    # la línea de luz por afuera
    t.tramo([vuelta_cuna(2.1, -0.03, 2.0), vuelta_cuna(2.34, -0.03, 2.0)], luz, tapas=False, grosor=0.1, bisel=0.02)


def vidrio_cuna(t):
    """La tapa: una bóveda baja de vidrio, de la cabecera al equipo de los pies."""
    x1, z0, z1, alto = ANCHO / 2 - 0.78, -LARGO / 2 + 0.78, 4.1, 3.5
    nu, nv = 20, 26

    def en(i, j):
        a, b = -1 + 2 * i / nu, -1 + 2 * j / nv
        # el contorno, un rectángulo de esquinas redondas: cada lado se recorta según el otro
        rx = max(0.0, 1 - abs(b) ** 9) ** (1 / 9)
        rz = max(0.0, 1 - abs(a) ** 7) ** (1 / 7)
        h = max(0.0, 1 - abs(a) ** 2.6) ** (1 / 2.2) * max(0.0, 1 - abs(b) ** 5) ** (1 / 2.6)
        return (x1 * a * (0.84 + 0.16 * rx), 3.62 + alto * h, (z0 + z1) / 2 + (z1 - z0) / 2 * b * (0.94 + 0.06 * rz))
    lamina(t, [[en(i, nv - j) for i in range(nu + 1)] for j in range(nv + 1)])


# ---------- quien duerme ----------

def dormido(t, quien):
    """La pieza de siempre, con los ojos cerrados."""
    N.DORMIDOS = True
    N.NAVE[quien][0](t)
    N.DORMIDOS = False


QUIENES = ['clara', 'dante', 'robles', 'duarte', 'amparo', 'lucio']


def paleta(quien=None):
    p = dict(F.COMUNES, **LIMPIAS)
    p.update(PINTURAS)
    if quien:
        p.update(N.NAVE[quien][1])
        piel = p['piel']['color']
        p['parpado'] = L(mezclar(piel, '#8a4a3a', 0.16), rugoso=0.55)
    return p


def mezclar(a, b, k):
    x, y = ([int(c[i:i + 2], 16) for i in (1, 3, 5)] for c in (a, b))
    return '#%02x%02x%02x' % tuple(round(p + (q - p) * k) for p, q in zip(x, y))


# look -> (cómo se talla, píxeles de textura, dónde mira la cámara de las fotos, desde qué distancia)
CAPSULAS = {
    'capsula': (lambda t: capsula(t, 'tibia'), 512, (0, 5.5, 0), 50),
    'capsulaFria': (lambda t: capsula(t, 'blindada'), 512, (0, 5.5, 0), 50),
    'cunaFria': (lambda t: capsula(t, 'fria'), 512, (0, 5.5, 0), 50),
    'cunaVacia': (lambda t: capsula(t, 'vacia'), 512, (0, 5.5, 0), 50),
    'vidrioCapsula': (vidrio_capsula, 0, (0, 5.5, 0), 50),
    'camaFria': (lambda t: cuna(t, True), 512, (0, 2, 0), 72),
    'camaVacia': (lambda t: cuna(t, False), 512, (0, 2, 0), 72),
    'vidrioCama': (vidrio_cuna, 0, (0, 2, 0), 72),
}
for _q in QUIENES:
    CAPSULAS['dormido_' + _q] = (lambda t, q=_q: dormido(t, q), 512, (0, 5.2, 0), 50)


def poner_adentro(t, quien, cual):
    """Quien duerme, en su lugar (para las fotos: en el juego va aparte)."""
    p = PUESTO[cual]
    import contextlib
    afuera = t.con(mover=PIE_POD, girar=(RECLINA, 0, 0)) if cual == 'capsula' else contextlib.nullcontext()
    with afuera:
        with t.con(mover=p['mover'], girar=(p['girar'], 0, 0), escala=p['escala']):
            dormido(t, quien)


def hacer(look):
    fn, tam, centro, dist = CAPSULAS[look]
    quien = look[8:] if look.startswith('dormido_') else None
    adentro = sys.argv[sys.argv.index('--con') + 1] if '--con' in sys.argv else None
    t = Taller(paleta(quien or adentro))
    t.poda_exacta = True
    fn(t)
    if adentro:
        poner_adentro(t, adentro, 'cuna' if look.startswith('cama') else 'capsula')
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        b = dict(muestras=12, tam=(520, 520)) if '--borrador' in sys.argv else dict(tam=(900, 900))
        t.foto(os.path.join(carpeta, look + '.png'), giro=-26, cabeceo=36, dist=dist, centro=centro, **b)
        return
    tmp = tempfile.mkdtemp()
    if tam:
        textura = t.hornear(os.path.join(tmp, look + '.png'), tam=tam, muestras=32, densas=F.CARA + ('parpado', 'pelo'))
    else:                                              # el vidrio: sin pintura, y con las uv de lamina()
        from PIL import Image
        t.fundir()
        textura = os.path.join(tmp, look + '.png')
        Image.new('RGB', (4, 4), (255, 255, 255)).save(textura)
    foto = None
    if look in ('capsula', 'capsulaFria'):              # son piezas del tablero: llevan retrato
        foto = os.path.join(tmp, look + '-retrato.png')
        t.foto(foto, giro=-20, cabeceo=12, dist=46, centro=(0, 5.6, 0), tam=(320, 320), muestras=64)
    print('cápsulas:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, foto, 'tools/tallas/capsulas.py'), flush=True)


def retratos(quienes):
    """La foto de cada uno en su cápsula: chica (la mini ficha) y grande (la de detalle)."""
    from PIL import Image
    for quien in quienes:
        t = Taller(paleta(quien))
        t.poda_exacta = True
        capsula(t, 'tibia')
        poner_adentro(t, quien, 'capsula')
        t.iluminar()
        ruta = os.path.join(RAIZ, 'godot', 'art', 'retratos', 'grande', f'capsula_{quien}.webp')
        t.foto(ruta + '.png', giro=-17, cabeceo=12, dist=27, centro=(0.05, 7.3, 0.3), tam=(960, 960), muestras=40)
        im = Image.open(ruta + '.png')
        im.save(ruta, quality=88, method=6)
        im.resize((320, 320), Image.LANCZOS).save(ruta.replace('/grande', ''), quality=90, method=6)
        os.remove(ruta + '.png')
        print('retrato:', quien, os.path.getsize(ruta), flush=True)


def escribir_puesto():
    with open(os.path.join(RAIZ, 'src', 'art', 'capsulas_puesto.js'), 'w') as f:
        f.write('// Generado por tools/tallas/capsulas.py: dónde va quien duerme en cada cápsula (en casillas y grados).\n')
        c = PUESTO['capsula']
        f.write('export const PUESTO = %s;\n' % json.dumps({
            'capsula': {'pie': [round(v / 10, 4) for v in PIE_POD], 'reclina': RECLINA, 'mover': [round(v / 10, 4) for v in c['mover']], 'girar': c['girar'], 'escala': c['escala']},
            'cuna': {'pie': [0, 0, 0], 'reclina': 0, 'mover': [round(v / 10, 4) for v in PUESTO['cuna']['mover']], 'girar': PUESTO['cuna']['girar'], 'escala': PUESTO['cuna']['escala']}}))


if __name__ == '__main__':
    escribir_puesto()
    if sys.argv[1:2] == ['retratos']:
        retratos([a for a in sys.argv[2:] if a in QUIENES] or ['clara', 'dante', 'robles'])
        sys.exit()
    looks = [a for a in sys.argv[1:] if a in CAPSULAS]
    if '--lista' in sys.argv or not looks:
        print(' '.join(CAPSULAS))
    for look in looks:
        hacer(look)
