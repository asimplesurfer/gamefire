"""El casco de la nave por fuera (capítulo 6): la isla de chapa donde se pelea, la grieta de la
bodega abierta y soldada, y el boquete de una sala perdida.

A diferencia de las demás piezas, aquí la luz va horneada: afuera hay un solo sol, bajo y sin
aire que lo ablande, y las sombras largas del casco son siempre las mismas. La forma sale del
mapa (src/data/casco.map.js): si cambia el mapa, se vuelve a hacer.

    python3 tools/tallas/casco.py casco grietaCasco grietaSoldada chapaCasco boquete
    python3 tools/tallas/casco.py casco --textura <png>      con lo que ya se horneó (tarda diez minutos)
    python3 tools/tallas/casco.py casco --fotos <carpeta> [--borrador]
"""
import math
import os
import random
import re
import sys
import tempfile

import numpy as np

import taller as T  # primero: trae bpy
import bmesh  # noqa: E402, I001
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402
from mathutils.geometry import tessellate_polygon  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TAU = math.tau

# de dónde llega el sol: bajo, desde el suroeste. godot/src/render/casco.gd usa el mismo
# (SOL) para la sombra de las piezas
SOL = Vector((-0.66, 0.6, 0.42)).normalized()

PINTURAS = {
    # la chapa: grises azulados, unos tonos apenas distintos de una placa a otra
    'chapaA': dict(color='#8a919b'), 'chapaB': dict(color='#777f8b'), 'chapaC': dict(color='#979ca4'), 'chapaD': dict(color='#646c79'),
    'chapaE': dict(color='#4d5563'), 'banda': dict(color='#7a4a3a', sucio=0.8),
    'junta': dict(color='#3a414d', sucio=0.3),
    'oscura': dict(color='#4a525f'), 'claro': dict(color='#c3c9d0'), 'ambar': dict(color='#c98a2c'),
    'negro': dict(color='#16191f', sucio=0.2),
    'costilla': dict(color='#5b6370'), 'canio': dict(color='#8a6a4a'), 'canioFrio': dict(color='#6f8796'),
    'quemado': dict(color='#2b2a2e', sucio=0.5), 'filo': dict(color='#b9bec6'),
    'escarcha': dict(color='#dfe9f1', sucio=0.12), 'tierra': dict(color='#4e4038', sucio=0.6), 'helada': dict(color='#93a89a', sucio=0.35),
    'helada2': dict(color='#b7c2a8', sucio=0.3), 'corteza': dict(color='#6a5b50', sucio=0.5),
    'escarcha2': dict(color='#aebac6', sucio=0.4),
    'aislante': dict(color='#a0672a', sucio=0.4), 'soldado': dict(color='#aeb4bc'), 'carne': dict(color='#5a3a52', sucio=0.4), 'carne2': dict(color='#7a4a63', sucio=0.4),
    'luzTibia': dict(color='#ffcf8a', brilla=2.2), 'luzFria': dict(color='#8fd0ff', brilla=1.6), 'luzRoja': dict(color='#ff4a3a', brilla=1.8), 'brasa': dict(color='#ff9a4a', brilla=1.0)
}


class Chapista(T.Taller):
    """El mismo taller, con chapa pintada en lugar de madera y el sol horneado."""

    def mat(self, nombre):
        if nombre in self.mats:
            return self.mats[nombre]
        d = self.paleta[nombre]
        m = bpy.data.materials.new(nombre)
        try:
            m.use_nodes = True
        except Exception:
            pass
        nt = m.node_tree
        nt.nodes.clear()
        N, L = nt.nodes.new, nt.links.new
        out, bsdf, tc = N('ShaderNodeOutputMaterial'), N('ShaderNodeBsdfPrincipled'), N('ShaderNodeTexCoord')
        L(bsdf.outputs[0], out.inputs[0])

        def ruido(escala, tam, a, b, detalle=5):
            mp = N('ShaderNodeMapping')
            mp.inputs['Scale'].default_value = escala
            L(tc.outputs['Object'], mp.inputs[0])
            nz = N('ShaderNodeTexNoise')
            nz.inputs['Scale'].default_value = tam
            nz.inputs['Detail'].default_value = detalle
            L(mp.outputs[0], nz.inputs[0])
            r = N('ShaderNodeValToRGB')
            r.color_ramp.elements[0].position, r.color_ramp.elements[1].position = a, b
            L(nz.outputs[0], r.inputs[0])
            return r.outputs[0]

        def mezcla(a, b, f, k=1.0, tipo='MIX'):
            n = N('ShaderNodeMix')
            n.data_type, n.blend_type = 'RGBA', tipo
            if hasattr(f, 'links'):
                mu = N('ShaderNodeMath')
                mu.operation = 'MULTIPLY'
                mu.inputs[1].default_value = k
                L(f, mu.inputs[0])
                L(mu.outputs[0], n.inputs[0])
            else:
                n.inputs[0].default_value = f
            for dato, i in ((a, 6), (b, 7)):
                if hasattr(dato, 'links'):
                    L(dato, n.inputs[i])
                else:
                    n.inputs[i].default_value = dato
            return n.outputs[2]

        base = T.color(d['color'])
        sucio = d.get('sucio', 0.42)
        oscuro = tuple(c * 0.45 for c in base[:3]) + (1,)
        claro = tuple(min(1, c * 1.5 + 0.03) for c in base[:3]) + (1,)
        c = mezcla(base, oscuro, ruido((1, 1, 1), 0.09, 0.42, 0.72), sucio)             # manchas anchas
        c = mezcla(c, claro, ruido((0.25, 2.2, 1), 0.5, 0.6, 0.78), 0.16)               # rayones finos
        c = mezcla(c, oscuro, ruido((1, 1, 1), 1.6, 0.62, 0.7, 2), sucio * 0.5)          # picaduras
        ao = N('ShaderNodeAmbientOcclusion')
        ao.inside, ao.samples = True, 6
        ao.inputs['Distance'].default_value = 0.16
        rr = N('ShaderNodeValToRGB')
        rr.color_ramp.elements[0].position, rr.color_ramp.elements[1].position = 0.55, 0.95
        L(ao.outputs['AO'], rr.inputs[0])
        inv = N('ShaderNodeInvert')
        L(rr.outputs[0], inv.inputs[1])
        L(c, bsdf.inputs['Base Color'])
        bsdf.inputs['Roughness'].default_value = 0.8
        if d.get('brilla'):
            bsdf.inputs['Emission Color'].default_value = base
            bsdf.inputs['Emission Strength'].default_value = d['brilla']
        self.mats[nombre] = m
        return m

    def iluminar(self):
        super().iluminar()
        for o in list(self.soles):
            bpy.data.objects.remove(o)
        self.soles = []
        self.piso.hide_render = True
        sol = bpy.data.lights.new('sol', 'SUN')
        sol.energy, sol.angle, sol.color = 6.3, math.radians(0.6), (1.0, 0.94, 0.84)
        ob = bpy.data.objects.new('sol', sol)
        d = Vector((SOL.x, -SOL.z, SOL.y))
        ob.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
        self.sc.collection.objects.link(ob)
        self.cielo.inputs[0].default_value = (0.78, 0.5, 0.95, 1)     # lo que devuelve el planeta: poco, y morado
        self.cielo.inputs[1].default_value = 0.13

    def hornear(self, ruta_png, tam=1024, muestras=32, **_):
        ob = self.fundir()
        print('caras que no se ven:', self.podar(rayos=24), flush=True)
        me = ob.data
        if not me.uv_layers:
            me.uv_layers.new(name='uv')
        self._activar(ob)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=3.0 / tam)
        bpy.ops.object.mode_set(mode='OBJECT')
        if '--textura' in sys.argv:                            # ya horneada: solo se vuelve a armar la malla
            return sys.argv[sys.argv.index('--textura') + 1]
        nodos = []
        for m in me.materials:
            n = m.node_tree.nodes.new('ShaderNodeTexImage')
            m.node_tree.nodes.active = n
            nodos.append(n)
        sc = self.sc
        sc.cycles.samples = muestras
        b = sc.render.bake
        b.margin = 4
        b.use_pass_color = b.use_pass_direct = b.use_pass_indirect = True
        capas = []
        for tipo in ('DIFFUSE', 'EMIT'):
            img = bpy.data.images.new(tipo, tam, tam, alpha=False)
            for n in nodos:
                n.image = img
            if tipo == 'EMIT':
                sc.cycles.samples = 1
            bpy.ops.object.bake(type=tipo)
            img.filepath_raw = ruta_png.replace('.png', f'-{tipo}.png')
            img.file_format = 'PNG'
            img.save()
            capas.append(img.filepath_raw)
        from PIL import Image, ImageChops
        Image.MAX_IMAGE_PIXELS = None
        ImageChops.add(Image.open(capas[0]).convert('RGB'), Image.open(capas[1]).convert('RGB')).save(ruta_png)
        return ruta_png


# ---------- el mapa ----------

def filas_del_mapa():
    txt = open(os.path.join(RAIZ, 'src', 'data', 'casco.map.js'), encoding='utf-8').read()
    cuerpo = txt[txt.index('rows: ['):txt.index(']', txt.index('rows: ['))]
    return re.findall(r"'([^']+)'", cuerpo)


FILAS = filas_del_mapa()
ANCHO, ALTO = len(FILAS[0]), len(FILAS)
FRANJA = 17                                  # la fila de la franja pintada


def casillas(cual):
    """Las casillas (x, y) con esa letra."""
    return [(x, y) for y, f in enumerate(FILAS) for x, c in enumerate(f) if c == cual]


def en(x, y):
    return FILAS[y][x] if 0 <= x < ANCHO and 0 <= y < ALTO else '/'


def gaussian_filter(a, sigma):
    n = max(1, int(sigma * 3 + 0.5))
    k = np.exp(-0.5 * (np.arange(-n, n + 1) / sigma) ** 2)
    k /= k.sum()
    for eje in (0, 1):
        a = np.apply_along_axis(lambda v: np.convolve(np.pad(v, n, mode='edge'), k, 'valid'), eje, a)
    return a


def curvas(a, nivel):
    """Los contornos cerrados de a > nivel (cuadros marchantes): listas de puntos (columna, fila)."""
    h, w = a.shape
    sig = {}
    cruce = lambda p, q: (p[0] + (q[0] - p[0]) * (nivel - a[p[1], p[0]]) / (a[q[1], q[0]] - a[p[1], p[0]]), p[1] + (q[1] - p[1]) * (nivel - a[p[1], p[0]]) / (a[q[1], q[0]] - a[p[1], p[0]]))
    alto = a > nivel
    mixto = alto[:-1, :-1].astype(int) + alto[1:, :-1] + alto[:-1, 1:] + alto[1:, 1:]
    for y, x in zip(*np.nonzero((mixto > 0) & (mixto < 4))):
        x, y = int(x), int(y)
        esq = [(x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1)]
        v = [alto[c[1], c[0]] for c in esq]
        entra = [i for i in range(4) if v[i] and not v[(i + 1) % 4]]
        sale = [i for i in range(4) if not v[i] and v[(i + 1) % 4]]
        lado = lambda i: tuple(sorted((esq[i], esq[(i + 1) % 4])))
        if len(entra) == 2 and entra[0] > sale[0]:
            sale = sale[::-1]
        for i, j in zip(entra, sale):
            sig[lado(i)] = lado(j)
    out = []
    while sig:
        ini, act = next(iter(sig.items()))
        del sig[ini]
        linea = [cruce(*ini)]
        while act != ini and act in sig:
            linea.append(cruce(*act))
            act = sig.pop(act)
        if act == ini:
            out.append(np.array(linea + [linea[0]]))
    return out


class Campo:
    """Una zona del mapa con el borde redondeado: en(x, z) > 0.5 adentro. Las medidas, en casillas."""
    Q, M = 10, 3

    def __init__(self, cuales, suave, ruido=0.0, semilla=1, umbral=0.5, escala=0.8, mas=()):
        q, m = self.Q, self.M
        a = np.zeros(((ALTO + 2 * m) * q, (ANCHO + 2 * m) * q))
        for y in range(ALTO):
            for x in range(ANCHO):
                if cuales(en(x, y)) or (x, y) in mas:
                    a[(y + m) * q:(y + m + 1) * q, (x + m) * q:(x + m + 1) * q] = 1
        a = gaussian_filter(a, suave * q)
        if ruido:
            r = np.random.default_rng(semilla).standard_normal(a.shape)
            n = gaussian_filter(r, escala * q * 0.35)
            n2 = gaussian_filter(np.random.default_rng(semilla + 9).standard_normal(a.shape), q * 0.09)
            a = a + ruido * (n / n.std() * 0.7 + n2 / n2.std() * 0.3)
        self.a, self.umbral = a, umbral

    def valor(self, x, z):
        q, m = self.Q, self.M
        i = min(max(int((z + m) * q), 0), self.a.shape[0] - 1)
        j = min(max(int((x + m) * q), 0), self.a.shape[1] - 1)
        return self.a[i, j]

    def dentro(self, x, z, margen=0.0):
        return self.valor(x, z) > self.umbral + margen

    def bordes(self, paso=0.25, minimo=2.0):
        """Los contornos cerrados, en casillas, en sentido antihorario mirando desde arriba con z hacia abajo."""
        q, m = self.Q, self.M
        out = []
        for linea in curvas(self.a, self.umbral):
            if len(linea) < 8 or np.hypot(*(linea[0] - linea[-1])) > 1e-6:
                continue
            p = linea[:-1] / q - m + 0.5 / q
            largo = np.hypot(*np.diff(np.vstack([p, p[:1]]), axis=0).T)
            total = largo.sum()
            if total < minimo:
                continue
            ac = np.concatenate([[0], np.cumsum(largo)])
            n = max(8, round(total / paso))
            t = np.linspace(0, total, n, endpoint=False)
            cerr = np.vstack([p, p[:1]])
            pts = np.stack([np.interp(t, ac, cerr[:, k]) for k in (0, 1)], 1)
            area = 0.5 * np.sum(pts[:, 0] * np.roll(pts[:, 1], -1) - np.roll(pts[:, 0], -1) * pts[:, 1])
            out.append((abs(area), pts if area > 0 else pts[::-1]))
        out.sort(key=lambda e: -e[0])
        return [p for _, p in out]


class Juntos(Campo):
    """Varias zonas en una."""

    def __init__(self, *campos):
        self.a = np.maximum.reduce([c.a / c.umbral for c in campos]) * 0.5
        self.umbral = 0.5


class Chapa(Campo):
    """Lo que queda de la nave (entero) sin lo que falta (surco): la zanja abre el borde y termina en el hueco."""

    def __init__(self, entero, surco):
        self.a = np.minimum(entero.a / entero.umbral, (1 - surco.a) / (1 - surco.umbral)) * 0.5
        self.umbral = 0.5


def hacia_afuera(p):
    """La normal de cada punto de un contorno, hacia afuera."""
    d = np.roll(p, -1, 0) - np.roll(p, 1, 0)
    n = np.stack([d[:, 1], -d[:, 0]], 1)
    return n / np.maximum(np.hypot(n[:, 0], n[:, 1]), 1e-6)[:, None]


def faldon(t, p, perfil, mat, **o):
    """Una banda cerrada que sigue el contorno p (en casillas). perfil: [(cuánto hacia afuera, altura en
    décimas)]; cada valor puede ser una lista, uno por punto."""
    n = hacia_afuera(p)
    filas = []
    for lejos, y in perfil:
        q = p + n * np.broadcast_to(np.asarray(lejos, float), len(p))[:, None]
        h = np.broadcast_to(np.asarray(y, float), len(p))
        filas.append([(a * 10, b, c * 10) for (a, c), b in zip(q, h)])
    return t.malla(filas, mat, **o)


def losa(t, borde, huecos, y, mat):
    """Una superficie plana con huecos."""
    lazos = [[Vector((x * 10, z * 10, 0)) for x, z in c] for c in [borde] + huecos]
    tri = tessellate_polygon(lazos)
    pts = [p for l in lazos for p in l]
    bm = bmesh.new()
    vs = [bm.verts.new(t.P((p.x, y, p.y))) for p in pts]
    for a in tri:
        try:
            bm.faces.new([vs[i] for i in a])
        except ValueError:
            pass
    return t.obj(bm, mat, ref=(pts[0].x, y - 50, pts[0].y))


def caja(t, x0, y0, z0, x1, y1, z1, mat, bisel=0.12, **o):
    return t.bloque([(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], mat, bisel=bisel, **o)


def cilindro(t, a, b, r, mat, n=10, r2=None, bisel=0.06):
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    u = d.orthogonal().normalized()
    w = d.cross(u)
    aro = lambda c, rr: [tuple(c + u * math.cos(i / n * TAU) * rr + w * math.sin(i / n * TAU) * rr) for i in range(n)]
    return t.tramo([aro(a, r), aro(b, r if r2 is None else r2)], mat, bisel=bisel)


def manguera(t, pts, r, mat, n=6, punta=1.0):
    pts = [Vector(p) for p in pts]
    aros = []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = d.cross(Vector((0, 1, 0))).normalized()
        w = d.cross(u)
        g = r * (1 + (punta - 1) * i / (len(pts) - 1))
        aros.append([tuple(p + u * math.cos(k / n * TAU) * g + w * math.sin(k / n * TAU) * g) for k in range(n)])
    return t.tramo(aros, mat)


# ---------- el casco ----------

def casco(t):
    r = random.Random('casco')
    entero = Campo(lambda c: c != '/', 0.62, umbral=0.34)
    zanja = Campo(lambda c: c == '-', 0.2, ruido=0.05, semilla=4, umbral=0.44)
    hueco = Campo(lambda c: c == 'í', 0.22, ruido=0.055, semilla=7, umbral=0.5)
    # la zanja y el hueco juntos, y por donde el perforador entró: ahí la zanja se abre al vacío
    boca = {(x + k, y) for x, y in casillas('-') for k in (0, 1, 2) if en(x + 1, y) == '/'}
    surco = Juntos(zanja, hueco, Campo(lambda c: False, 0.2, umbral=0.46, mas=boca))
    borde = entero.bordes(0.3)[0]
    zanjas, huecos = zanja.bordes(0.22), hueco.bordes(0.22)
    pisos = Chapa(entero, surco).bordes(0.22)
    # donde la zanja llega al borde de la nave, el costado empieza más abajo
    abre = np.array([surco.dentro(*(q - d * 0.3)) for q, d in zip(borde, hacia_afuera(borde))])
    alto = lambda h: np.where(abre, min(h, -4.0), h)

    # el fondo de las juntas, y el costado de la nave, que se va para abajo y para adentro
    losa(t, pisos[0], pisos[1:], -0.9, 'junta')
    losa(t, borde, huecos, -4.2, 'negro')
    sigue = lambda q: surco.dentro(q[0], q[1], 0.12)
    faldon(t, borde, [(0, alto(-0.9)), (0.03, alto(-0.3)), (0.1, alto(-0.2)), (0.17, alto(-0.5)), (0.2, alto(-1.6))], 'chapaB')
    faldon(t, borde, [(0.2, alto(-1.6)), (0.06, alto(-2.0)), (0.06, -4.6), (0.22, -5.0)], 'oscura')
    faldon(t, borde, [(0.22, -5.0), (0.3, -6.0), (0.24, -11), (0.0, -19), (-0.45, -30), (-0.9, -40)], 'chapaD')
    n = hacia_afuera(borde)
    for i in range(0, len(borde), 4):                          # cuadernas del costado
        p, d = borde[i], n[i]
        if abre[i]:
            continue
        g = math.degrees(math.atan2(d[0], d[1]))
        with t.con(mover=(p[0] * 10, 0, p[1] * 10), girar=(0, g, 0)):
            caja(t, -0.5, -4.8, 0.4, 0.5, -1.8, 1.9, 'costilla')
            if i % 12 == 0:
                caja(t, -0.45, -1.2, 1.7, 0.45, -0.7, 2.25, 'luzFria', bisel=0.05)
            elif i % 8 == 0:
                caja(t, -1.6, -13, 2.0, 1.6, -7.5, 2.9, 'oscura', bisel=0.2)

    # las placas: rectángulos de una a cuatro casillas, con la junta justo entre casilla y casilla
    libre = {(x, y) for y in range(ALTO) for x in range(ANCHO) if en(x, y) not in '/í-('}
    orden = sorted(libre, key=lambda c: (c[1], c[0]))
    r.shuffle(orden)
    for x, y in orden:
        if (x, y) not in libre:
            continue
        formas = [(2, 2), (2, 1), (1, 2), (3, 1), (1, 1), (1, 1)] if en(x, y) == '_' else [(1, 1)]
        r.shuffle(formas)
        for w, h in formas:
            celdas = [(x + i, y + j) for i in range(w) for j in range(h)]
            if all(c in libre and en(*c) == en(x, y) for c in celdas):
                break
        else:
            celdas, w, h = [(x, y)], 1, 1
        libre.difference_update(celdas)
        g, m = 0.035, 7 * max(w, h)
        pts = []
        for i in range(m + 1):
            for j in range(m + 1):
                px, pz = x + g + (w - 2 * g) * i / m, y + g + (h - 2 * g) * j / m
                if entero.dentro(px, pz, 0.03) and not zanja.dentro(px, pz, -0.12) and not hueco.dentro(px, pz, -0.1):
                    pts.append((px * 10, pz * 10))
        if len(pts) < 5:
            continue
        alto = r.choice([-0.02, -0.12, 0.04, -0.2, -0.06])
        mat = r.choices(['chapaA', 'chapaB', 'chapaC', 'chapaD', 'chapaE'], [5, 5, 3, 3, 1.4])[0]
        if en(x, y) == '_' and h == 1 and y == FRANJA:          # la franja pintada que cruza la nave, ya gastada
            mat = 'banda' if r.random() < 0.8 else mat
        t.bloque([(a, yy, b) for a, b in pts for yy in (-1.2, alto)], mat, bisel=0.13)
        x0, z0, x1, z1 = min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts)
        if (x1 - x0) < 9 * w - 0.6 or (z1 - z0) < 9 * h - 0.6 or len(pts) < (m + 1) ** 2:
            continue
        q = r.random()
        if q < 0.5:                                            # remaches en las esquinas
            for a in (x0 + 0.7, x1 - 0.7):
                for b in (z0 + 0.7, z1 - 0.7):
                    cilindro(t, (a, alto - 0.1, b), (a, alto + 0.1, b), 0.2, 'filo' if q < 0.2 else 'oscura', n=6, bisel=0)
        if en(x, y) != '_':
            continue
        if q > 0.86:                                           # una rejilla hundida
            cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
            caja(t, cx - 2.8, alto - 0.2, cz - 2.0, cx + 2.8, alto + 0.12, cz + 2.0, 'oscura', bisel=0.08)
            for k in range(5):
                caja(t, cx - 2.3, alto, cz - 1.6 + k * 0.72, cx + 2.3, alto + 0.26, cz - 1.28 + k * 0.72, 'chapaD', bisel=0.05)
        elif q > 0.72:                                         # una tapa de servicio
            cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
            caja(t, cx - 2.4, alto - 0.2, cz - 2.4, cx + 2.4, alto + 0.16, cz + 2.4, 'chapaC', bisel=0.16)
            caja(t, cx - 0.9, alto, cz + 1.3, cx + 0.9, alto + 0.34, cz + 1.7, 'oscura', bisel=0.05)
        elif q > 0.62 and w + h > 2:                           # un pasamanos bajo, sobre la junta
            cx = x0 + 0.5
            for b in (z0 + 2, z1 - 2):
                caja(t, cx - 0.14, alto, b - 0.14, cx + 0.14, alto + 0.75, b + 0.14, 'ambar', bisel=0.03)
            cilindro(t, (cx, alto + 0.72, z0 + 1.6), (cx, alto + 0.72, z1 - 1.6), 0.15, 'ambar', n=6, bisel=0)

    for p in zanjas:
        _zanja(t, r, zanja, p, sigue)
    for p in huecos:
        _huerta(t, r, hueco, p, sigue)
    _mangueras(t, r)
    _sobresalen(t, r)
    _esclusa(t)
    _antena(t)


def _labio(t, r, p, alto, sale, semilla, mats=('chapaD', 'chapaB', 'quemado'), sigue=None):
    """La chapa rota de un borde: hojas de distinto largo, dobladas hacia afuera y hacia arriba,
    con el filo irregular. El contorno es de un hueco: hacia afuera de él es hacia la chapa. sigue: dónde
    no hay chapa que doblar, porque el hueco sigue del otro lado."""
    g = random.Random(semilla)
    n = hacia_afuera(p)
    m = len(p)
    i = 0
    while i < m:
        largo = min(g.randint(2, 6), m - i)
        if largo < 2:
            break
        ab = g.uniform(0.35, 1.0)
        if sigue and any(sigue(p[(i + k) % m] + n[(i + k) % m] * 0.15) for k in range(largo + 1)):
            i += 1
            continue
        filas = [[], [], []]
        for k in range(largo + 1):
            q, d = p[(i + k) % m], n[(i + k) % m]
            f = 0.72 + 0.28 * math.sin(math.pi * k / largo)
            y, x = alto * ab * f * g.uniform(0.75, 1.15), sale * f * g.uniform(0.75, 1.15)
            for fila, (lejos, h) in zip(filas, ((0.015, -0.25), (x * 0.5, y * 0.85), (x, y * g.uniform(0.75, 1.1)))):
                c = q + d * lejos
                fila.append((c[0] * 10, h, c[1] * 10))
        t.malla(filas, g.choice(mats), cerrada=False, grosor=0.16, ref=(p[:, 0].mean() * 10, 30, p[:, 1].mean() * 10))
        i += largo


def _zanja(t, r, campo, p, sigue):
    """El surco del perforador mayor: la chapa levantada a los lados, y abajo costillas, caños y aislante."""
    losa(t, p, [], -3.9, 'negro')
    abierta = np.array([sigue(q + d * 0.15) for q, d in zip(p, hacia_afuera(p))])
    h = lambda y: np.where(abierta, -4.3, y)
    faldon(t, p, [(0.0, h(-0.4)), (0.03, h(-1.4)), (0.0, h(-1.9))], 'filo')
    faldon(t, p, [(0.0, h(-1.9)), (0.07, h(-2.4)), (0.04, h(-4.0))], 'aislante')
    _labio(t, r, p, 1.1, 0.24, 11, sigue=sigue)
    for y in range(ALTO):
        for x in range(ANCHO):
            if en(x, y) != '-':
                continue
            # el piso de la casilla: rejas y vigas sobre las que se puede estar
            for k in range(3):
                z = y * 10 + 1.8 + k * 3.2
                a = [px for px in np.arange(x - 0.4, x + 1.41, 0.1) if campo.dentro(px, z / 10, 0.03)]
                if len(a) > 4:
                    caja(t, a[0] * 10, -3.9, z - 0.55, a[-1] * 10, -3.4 - 0.16 * (k % 2), z + 0.55, 'costilla' if k != 1 else 'oscura', bisel=0.1)
            if r.random() < 0.5:
                a = r.uniform(2, 8)
                caja(t, x * 10 + a - 1.6, -3.5, y * 10 + 3, x * 10 + a + 1.6, -3.2, y * 10 + 5.6, r.choice(['chapaD', 'quemado', 'oscura']), bisel=0.1)
    # los caños que quedaron al aire, de punta a punta
    y0 = min(y for _, y in casillas('-')) * 10
    todo = np.arange(0, ANCHO * 10, 2)
    for z0, mat, rr in ((y0 + 9.0, 'canio', 0.42), (y0 + 2.6, 'canioFrio', 0.34), (y0 + 17.4, 'canio', 0.36), (y0 + 25.0, 'canioFrio', 0.3)):
        for tramo in np.split(todo, range(10, len(todo), 10)):
            pts = [(float(x), -3.0 + 0.25 * math.sin(x * 0.3 + z0), z0 + 0.8 * math.sin(x * 0.11 + z0)) for x in tramo]
            pts = [q for q in pts if campo.dentro(q[0] / 10, q[2] / 10, 0.06)]
            if len(pts) > 2:
                manguera(t, pts, rr, mat)


def _planta(t, r, x, y, z, alto, mat):
    """Una planta helada: un tallo y unas hojas duras."""
    k = r.uniform(-0.8, 0.8)
    cilindro(t, (x, y, z), (x + k, y + alto, z + r.uniform(-0.6, 0.6)), 0.16, mat, n=4, r2=0.07, bisel=0)
    for i in range(5):
        a, h = r.uniform(0, TAU), y + alto * r.uniform(0.25, 1.0)
        l = r.uniform(1.0, 2.1)
        d = Vector((math.cos(a), 0, math.sin(a)))
        c = Vector((x + k * (h - y) / alto, h, z))
        w = Vector((-d.z, 0, d.x)) * 0.42
        m = c + d * l * 0.55 + Vector((0, 0.5, 0))
        t.tramo([[tuple(c), tuple(c + Vector((0, 0.1, 0))), tuple(c + Vector((0, 0.05, 0)))], [tuple(m - w), tuple(m + Vector((0, 0.16, 0))), tuple(m + w)],
                 [tuple(c + d * l), tuple(c + d * l + Vector((0, 0.04, 0))), tuple(c + d * l + Vector((0.02, 0, 0)))]], mat)


def _huerta(t, r, campo, p, sigue):
    """La sala de agricultura, abierta al vacío: los canteros y el árbol, helados en el fondo."""
    piso = -17.0
    # por donde entró el perforador, la pared empieza al fondo de su zanja
    abierta = np.array([sigue(q + d * 0.15) for q, d in zip(p, hacia_afuera(p))])
    h = lambda y: np.where(abierta, min(y, -3.9), y)
    faldon(t, p, [(0.0, h(-0.4)), (0.04, h(-1.2)), (0.0, h(-1.7))], 'filo')
    faldon(t, p, [(0.0, h(-1.7)), (0.1, h(-2.0)), (0.1, h(-3.4)), (0.0, h(-3.7))], 'aislante')
    faldon(t, p, [(0.0, h(-3.7)), (0.02, -4.4), (0.3, -4.6), (0.3, piso)], 'chapaD')
    _labio(t, r, p, 1.7, 0.3, 23, sigue=sigue)
    x0, z0, x1, z1 = p[:, 0].min(), p[:, 1].min(), p[:, 0].max(), p[:, 1].max()
    cx, cz = (x0 + x1) * 5, (z0 + z1) * 5
    caja(t, x0 * 10 - 6, piso - 0.6, z0 * 10 - 6, x1 * 10 + 6, piso, z1 * 10 + 6, 'oscura')
    n = hacia_afuera(p)
    for i in range(0, len(p), 7):                              # las cubiertas cortadas: vigas que asoman
        q, d = p[i], n[i]
        with t.con(mover=(q[0] * 10, 0, q[1] * 10), girar=(0, math.degrees(math.atan2(-d[0], -d[1])), 0)):
            caja(t, -0.5, -5.2, -3.4, 0.5, -4.4, r.uniform(0.6, 3.4), 'costilla')
            if i % 2:
                caja(t, -2.4, -10.6, -3.4, 2.4, -10.0, r.uniform(-1, 1.6), 'chapaD')
    for fila, z in enumerate((-10, -3.2, 3.6, 10.4)):          # los canteros
        for x in (-13, -1.5, 10):
            caja(t, cx + x - 4.6, piso, cz + z - 2.2, cx + x + 4.6, piso + 1.5, cz + z + 2.2, 'claro', bisel=0.2)
            caja(t, cx + x - 4.1, piso + 1.2, cz + z - 1.7, cx + x + 4.1, piso + 1.8, cz + z + 1.7, 'tierra', bisel=0.3)
            for k in range(7):
                _planta(t, r, cx + x - 3.6 + k * 1.2 + r.uniform(-0.3, 0.3), piso + 1.6, cz + z + r.uniform(-1.1, 1.1), r.uniform(2.4, 4.6), r.choice(['helada', 'helada2', 'escarcha', 'escarcha']))
    # el árbol, caído contra el borde y blanco de escarcha
    pts = [(cx - 9, piso + 1, cz + 7), (cx - 5, piso + 4.4, cz + 3.4), (cx + 0, piso + 8.0, cz - 0.6), (cx + 5.5, piso + 11.0, cz - 5.0)]
    for a, b, ra, rb in zip(pts, pts[1:], (1.7, 1.45, 1.15), (1.45, 1.15, 0.8)):
        cilindro(t, a, b, ra, 'corteza', n=8, r2=rb, bisel=0)
    for k in range(20):
        f = r.uniform(0.3, 1.0) * 3
        i = min(int(f), 2)
        a = Vector(pts[i]).lerp(Vector(pts[i + 1]), f - i)
        b = a + Vector((r.uniform(-6, 6), r.uniform(-1.5, 3.4), r.uniform(-6, 5)))
        cilindro(t, a, b, 0.42, 'corteza', n=5, r2=0.12, bisel=0)
        for _ in range(3):
            c = a.lerp(b, r.uniform(0.5, 1))
            cilindro(t, c, c + Vector((r.uniform(-2.2, 2.2), r.uniform(-0.6, 1.6), r.uniform(-2.2, 2.2))), 0.16, 'escarcha', n=4, r2=0.05, bisel=0)
    # escarcha pegada al borde
    for i in range(0, len(p), 2):
        q, d = p[i], n[i]
        s = r.uniform(0.3, 0.75)
        c = q + d * r.uniform(0.28, 0.5)
        if entero_aca(c):
            t.bloque([(c[0] * 10 + math.cos(a) * s * r.uniform(0.7, 1.4), yy, c[1] * 10 + math.sin(a) * s * r.uniform(0.7, 1.4)) for a in np.arange(0, TAU, 0.8) for yy in (-0.3, 0.05)], 'escarcha2', bisel=0)


def entero_aca(c):
    return en(int(math.floor(c[0])), int(math.floor(c[1]))) in '_-'


def _mangueras(t, r):
    """Conductos que cruzan la chapa por las juntas."""
    for pts, mat, rr in (
        ([(74, 0.25, 30.4), (74, 0.25, 40), (90.4, 0.25, 40.4), (90.2, 0.25, 79.6)], 'canioFrio', 0.32),
        ([(220.2, 0.25, 30.2), (220.2, 0.25, 59.6), (236, 0.25, 60), (240.2, 0.25, 62), (240.2, 0.25, 89)], 'canio', 0.3),
        ([(190, 0.25, 160.2), (226, 0.25, 160), (230.2, 0.25, 156), (230.2, 0.25, 142.5), (230.6, -1.6, 138.6)], 'canioFrio', 0.32),
        ([(80, 0.25, 199.8), (110, 0.25, 200.2), (179.6, 0.25, 200)], 'canio', 0.26),
        ([(156, 0.25, 30.2), (156, 0.25, 40), (150.2, 0.25, 42), (150.2, 0.25, 50)], 'canio', 0.26)):
        fino = []
        for a, b in zip(pts, pts[1:]):
            for k in range(6):
                fino.append(tuple(Vector(a).lerp(Vector(b), k / 6)))
        manguera(t, fino + [pts[-1]], rr, mat)
        for q in fino[2::5]:
            caja(t, q[0] - 0.55, -0.1, q[2] - 0.55, q[0] + 0.55, 0.42, q[2] + 0.55, 'oscura', bisel=0.08)


# ---------- lo que sobresale ----------

def _tobera(t, x, z, k):
    """Una tobera de popa: mira al norte. x, z: el centro de su casilla de atrás, en casillas."""
    c = (x * 10, 2.6, z * 10)
    for r0, r1, a, b, mat in ((3.2, 3.6, 4, -1, 'oscura'), (3.6, 4.5, -1, -7, 'chapaD'), (4.5, 5.2, -7, -13, 'chapaB')):
        cilindro(t, (c[0], c[1], c[2] + a), (c[0], c[1], c[2] + b), r0 * k, mat, n=18, r2=r1 * k, bisel=0.2)
    for zz in (-3, -8.5, -12.6):
        cilindro(t, (c[0], c[1], c[2] + zz), (c[0], c[1], c[2] + zz - 0.7), (4.7 + 0.12 * -zz * 0.5) * k, 'costilla', n=18, bisel=0.1)
    cilindro(t, (c[0], c[1], c[2] - 13.05), (c[0], c[1], c[2] - 13.1), 4.6 * k, 'negro', n=18, bisel=0)
    cilindro(t, (c[0], c[1], c[2] - 13.1), (c[0], c[1], c[2] - 13.2), 2.5 * k, 'luzFria', n=18, bisel=0)


def _motor(t, xs, z0):
    """El cuerpo de un motor: ocupa las tres casillas de la fila z0; la tobera sale por la de arriba."""
    a, b = min(xs) * 10, max(xs) * 10 + 10
    t.placa([(a + 0.6, -1), (b - 0.6, -1), (b - 0.6, 4.2), (b - 3.4, 7.2), (a + 3.4, 7.2), (a + 0.6, 4.2)], z0 * 10 + 0.7, z0 * 10 + 9.4, 'chapaB', bisel=0.35)
    caja(t, a + 4, 6.8, z0 * 10 + 1.8, b - 4, 8.0, z0 * 10 + 8.2, 'chapaC', bisel=0.3)
    for k in range(5):
        x = a + 6.2 + k * (b - a - 12.4) / 4
        caja(t, x - 0.5, 7.9, z0 * 10 + 2.6, x + 0.5, 8.5, z0 * 10 + 7.4, 'oscura', bisel=0.1)
    for x in (a + 2.2, b - 2.2):
        cilindro(t, (x, 5.4, z0 * 10 + 1), (x, 5.4, z0 * 10 + 9.2), 0.8, 'canio', n=8)
    caja(t, a + 1.2, 0.6, z0 * 10 + 9.2, b - 1.2, 2.4, z0 * 10 + 9.9, 'oscura', bisel=0.15)
    _tobera(t, (a + b) / 20, z0 + 0.1, 0.95)


def _tanque(t, x, y):
    c = (x * 10 + 5, y * 10 + 5)
    for dz in (-2.1, 2.1):
        for a, b, r0, r1 in ((-4.4, -3.4, 1.0, 1.9), (-3.4, 3.4, 1.9, 1.9), (3.4, 4.4, 1.9, 1.0)):
            cilindro(t, (c[0] + a, 2.3, c[1] + dz), (c[0] + b, 2.3, c[1] + dz), r0, 'chapaC', n=12, r2=r1, bisel=0.05)
        for a in (-2.6, 2.6):
            cilindro(t, (c[0] + a - 0.3, 2.3, c[1] + dz), (c[0] + a + 0.3, 2.3, c[1] + dz), 2.05, 'ambar', n=12)
    caja(t, c[0] - 4, -0.4, c[1] - 3.6, c[0] + 4, 0.9, c[1] + 3.6, 'oscura')
    manguera(t, [(c[0] - 4.2, 2.3, c[1] - 2), (c[0] - 4.7, 2.6, c[1]), (c[0] - 4.2, 2.3, c[1] + 2)], 0.3, 'canio')


def _radiador(t, x, y):
    c = (x * 10 + 5, y * 10 + 5)
    caja(t, c[0] - 4.2, -0.4, c[1] - 4.2, c[0] + 4.2, 1.3, c[1] + 4.2, 'oscura', bisel=0.25)
    for k in range(8):
        a = c[0] - 3.5 + k
        caja(t, a - 0.2, 1.0, c[1] - 3.6, a + 0.2, 5.6, c[1] + 3.6, 'claro' if k % 7 else 'chapaB', bisel=0.06)
    for dz in (-3, 3):
        cilindro(t, (c[0] - 4.1, 4.4, c[1] + dz), (c[0] + 4.1, 4.4, c[1] + dz), 0.32, 'canioFrio', n=6)


def _respiradero(t, x, y):
    c = (x * 10 + 5, y * 10 + 5)
    ocho = lambda rr: [(math.sin((i + 0.5) / 8 * TAU) * rr, math.cos((i + 0.5) / 8 * TAU) * rr) for i in range(8)]
    aro = lambda rr, h: [(c[0] + a, h, c[1] + b) for a, b in ocho(rr)]
    t.tramo([aro(4.6, -0.4), aro(4.6, 1.0), aro(3.6, 2.2), aro(3.4, 5.4)], 'chapaB', bisel=0.15)
    t.tramo([aro(4.2, 5.2), aro(4.2, 6.2), aro(3.2, 6.9)], 'chapaC', bisel=0.12)
    t.tramo([aro(2.6, 6.8), aro(2.5, 7.0)], 'negro')
    for i in range(8):
        a = (i + 0.5) / 8 * TAU
        caja(t, c[0] + math.sin(a) * 3.9 - 0.35, 0.8, c[1] + math.cos(a) * 3.9 - 0.35, c[0] + math.sin(a) * 3.9 + 0.35, 4.6, c[1] + math.cos(a) * 3.9 + 0.35, 'oscura', bisel=0.08)


def _caseta(t, x, y):
    a, b = x * 10, y * 10
    t.placa([(a + 0.7, -0.6), (a + 9.3, -0.6), (a + 9.3, 5.2), (a + 7.6, 6.6), (a + 2.4, 6.6), (a + 0.7, 5.2)], b + 0.9, b + 9.1, 'chapaC', bisel=0.3)
    caja(t, a + 2.2, 1.0, b + 8.9, a + 7.8, 4.4, b + 9.5, 'oscura', bisel=0.15)
    caja(t, a + 2.8, 3.2, b + 9.4, a + 7.2, 3.6, b + 9.6, 'luzFria', bisel=0.03)
    cilindro(t, (a + 5, 6.4, b + 5), (a + 5, 8.0, b + 5), 1.7, 'chapaB', n=12, r2=1.2)


def _sobresalen(t, r):
    hechos = set()
    for x, y in casillas('é'):                                 # tres en fila: arriba, un motor; abajo, la caseta de la esclusa
        if en(x - 1, y) != 'é' or en(x + 1, y) != 'é':
            continue
        hechos |= {(x - 1, y), (x, y), (x + 1, y)}
        if y < ALTO // 2:
            hechos.add((x, y - 1))
            _motor(t, [x - 1, x, x + 1], y)
    formas = [_radiador, _tanque, _respiradero, _caseta]
    i = 0
    for y in range(ALTO):
        for x in range(ANCHO):
            if en(x, y) == 'é' and (x, y) not in hechos:
                formas[i % 4](t, x, y)
                i += 1


def _esclusa(t):
    """Tres casillas de plataforma y, detrás, la caseta con la puerta abierta y la luz de adentro."""
    puerta = casillas('á')
    a, b, z = puerta[0][0] * 10, puerta[-1][0] * 10 + 10, puerta[0][1] * 10
    medio = (a + b) / 2
    caja(t, a + 0.6, -0.1, z + 0.5, b - 0.6, 0.12, z + 1.0, 'ambar', bisel=0.03)
    for x in (a + 0.6, b - 1.1):
        caja(t, x, -0.1, z + 0.5, x + 0.5, 0.12, z + 9.6, 'ambar', bisel=0.03)
    for x in (a + 10, a + 20):
        for k in range(3):
            caja(t, x - 0.35, 0, z + 2.4 + k * 2.4, x + 0.35, 0.2, z + 3.6 + k * 2.4, 'luzTibia', bisel=0.03)
    # la caseta: dos hombros y un dintel; en el medio, la puerta
    for x0, x1 in ((a + 0.4, a + 6.2), (b - 6.2, b - 0.4)):
        t.placa([(x0, -0.6), (x1, -0.6), (x1, 8.4), (x0 + (0 if x0 > medio else 1.6), 8.4), (x0, 6.8)] if x0 < medio else [(x0, -0.6), (x1, -0.6), (x1, 6.8), (x1 - 1.6, 8.4), (x0, 8.4)], z + 10.4, z + 19.4, 'chapaB', bisel=0.3)
    caja(t, a + 6, 6.4, z + 10.8, b - 6, 9.2, z + 19.2, 'chapaC', bisel=0.35)
    caja(t, a + 6.2, -0.4, z + 15.4, b - 6.2, 6.6, z + 16.2, 'claro', bisel=0.1)
    caja(t, a + 6.2, -0.5, z + 10.2, b - 6.2, 0.0, z + 15.6, 'chapaD', bisel=0.1)
    caja(t, a + 8, 5.7, z + 11.6, b - 8, 6.3, z + 14.8, 'luzTibia', bisel=0.05)
    for x in (a + 6.4, b - 7.0):
        caja(t, x, 0.4, z + 10.1, x + 0.6, 6.0, z + 10.7, 'luzTibia', bisel=0.05)
    for x in (a + 3.2, b - 3.2):
        cilindro(t, (x, 8.2, z + 15), (x, 9.6, z + 15), 0.9, 'oscura', n=10)
        cilindro(t, (x, 9.5, z + 15), (x, 10.2, z + 15), 0.6, 'luzRoja', n=10)


def _antena(t):
    x, z = (c * 10 + 5 for c in casillas('ó')[0])
    caja(t, x - 4, -0.6, z - 4, x + 4, 1.4, z + 4, 'oscura', bisel=0.3)
    cilindro(t, (x, 1.2, z), (x, 4.2, z), 2.2, 'chapaB', n=12, r2=1.4)
    cilindro(t, (x, 4, z), (x, 17.5, z), 0.55, 'claro', n=8, r2=0.4)
    for a in range(3):
        g = a / 3 * TAU + 0.5
        cilindro(t, (x + math.sin(g) * 3.4, 1.2, z + math.cos(g) * 3.4), (x, 11.5, z), 0.16, 'filo', n=5, bisel=0)
    # el plato, hacia popa y un poco arriba
    with t.con(mover=(x, 13.2, z - 0.6), girar=(-72, 0, 0)):
        perfil = [(0.01, 0.0), (1.8, 0.25), (3.6, 1.1), (4.8, 2.2), (4.95, 2.1), (3.7, 0.9), (1.8, 0.0), (0.01, -0.3)]
        t.torno(perfil, 20, 'claro')
        cilindro(t, (0, 0.2, 0), (0, 3.4, 0), 0.16, 'oscura', n=6, bisel=0)
        cilindro(t, (0, 3.2, 0), (0, 4.0, 0), 0.42, 'ambar', n=8)
    cilindro(t, (x, 17.4, z), (x, 18.2, z), 0.6, 'luzRoja', n=8)


# ---------- lo que cambia durante la partida ----------

def _fisura(semilla, largo=3.9, ancho=0.62):
    """El contorno de una grieta a lo largo de x, en décimas de casilla: ancha en el medio y quebrada."""
    g = random.Random(semilla)
    arriba, abajo = [], []
    eje = 0.0
    n = 11
    for i in range(n + 1):
        x = -largo + 2 * largo * i / n
        eje += g.uniform(-0.6, 0.6)
        eje *= 0.8
        w = ancho * (math.sin(math.pi * (i + 0.25) / (n + 0.5)) ** 0.7) * g.uniform(0.7, 1.3)
        arriba.append((x, eje - w))
        abajo.append((x + g.uniform(-0.15, 0.15), eje + w))
    return np.array(arriba + abajo[::-1])


def _placa_con_hueco(t, p, alto, mat):
    """La placa de una casilla (centrada en 0) con el hueco p."""
    m = 4.65
    borde = np.array([(-m, -m), (0, -m), (m, -m), (m, 0), (m, m), (0, m), (-m, m), (-m, 0)]) / 10
    losa(t, borde, [p / 10], alto, mat)
    faldon(t, borde, [(0, -1.0), (0, alto - 0.12), (-0.012, alto)], mat)


def grieta(t):
    """Una de las tres grietas de la bodega, abierta: la chapa partida, y adentro la luz del taller."""
    p = _fisura('grieta')
    _placa_con_hueco(t, p, 0.06, 'chapaB')
    q = p / 10
    faldon(t, q, [(0, 0.06), (0.0, -0.6), (0.005, -3.2)], 'aislante')
    losa(t, q, [], -2.9, 'brasa')
    _labio(t, random.Random(3), q, 0.8, 0.1, 5)
    for i, (x, z, g) in enumerate(((-2.6, 2.4, 18), (2.2, -2.7, -24), (0.4, 2.9, 8))):       # grietas menores
        with t.con(mover=(x, 0.07, z), girar=(0, g, 0)):
            t.bloque([(-1.3, 0, 0), (0, 0, 0.1), (1.5, 0, 0), (0.2, 0, -0.12), (0, 0.03, 0)], 'negro', bisel=0)


def chapa_entera(t):
    """La misma placa antes de partirse: es la que se ve donde todavía no se abrió la tercera grieta."""
    m = 4.65
    caja(t, -m, -1.0, -m, m, 0.0, m, 'chapaB', bisel=0.13)
    for a in (-m + 0.7, m - 0.7):
        for b in (-m + 0.7, m - 0.7):
            cilindro(t, (a, -0.1, b), (a, 0.1, b), 0.2, 'oscura', n=6, bisel=0)


def grieta_soldada(t):
    p = _fisura('grieta')
    m = 4.65
    caja(t, -m, -1.0, -m, m, 0.06, m, 'chapaB', bisel=0.13)
    t.bloque([(x * k + (0.4 if x > 0 else -0.4), y, z * 1.0) for x, z in ((-3.9, -1.5), (3.9, -1.9), (4.0, 1.4), (-3.6, 1.9)) for k, y in ((0.95, 0.0), (0.93, 0.42))], 'chapaC', bisel=0.1)
    borde = [(-3.9, -1.5), (3.9, -1.9), (4.0, 1.4), (-3.6, 1.9)]
    for a, b in zip(borde, borde[1:] + borde[:1]):               # el cordón, a golpes de soplete
        a, b = Vector((a[0] * 1.02, 0, a[1] * 1.04)), Vector((b[0] * 1.02, 0, b[1] * 1.04))
        n = int((b - a).length / 0.42)
        for i in range(n):
            c = a.lerp(b, (i + 0.5) / n)
            with t.con(mover=(c.x, 0.05, c.z), girar=(0, i * 40, 0)):
                t.torno([(0.01, 0.0), (0.34, 0.02), (0.28, 0.24), (0.01, 0.34)], 6, 'soldado' if i % 3 else 'quemado')
    for x in (-2.6, 0, 2.6):
        cilindro(t, (x, 0.4, 0), (x, 0.6, 0), 0.3, 'filo', n=6, bisel=0)


def boquete(t):
    """Por donde sale el enjambre de una sala que se perdió: la chapa abierta desde adentro y lo que creció en el borde."""
    g = random.Random('boquete')
    n = 34
    p = np.array([((1.02 + 0.1 * math.sin(3 * a + 1) + 0.07 * math.sin(5 * a) + g.uniform(-0.05, 0.05)) * math.cos(a) * 1.1, (0.9 + 0.09 * math.sin(2 * a) + g.uniform(-0.05, 0.05)) * math.sin(a)) for a in np.linspace(0, TAU, n, endpoint=False)])
    losa(t, p, [], 0.12, 'negro')
    faldon(t, p, [(-0.02, 0.12), (0.03, 0.7), (0.16, 0.7), (0.3, 0.1), (0.32, -0.4)], 'quemado')
    _labio(t, g, p * 1.02, 2.6, 0.34, 31)
    nn = hacia_afuera(p)
    for i in range(0, n, 3):                                    # el nido: cordones que trepan por el borde
        q, d = p[i], nn[i]
        e = g.uniform(0.35, 0.75)
        pts = [q - d * 0.34, q - d * 0.05, q + d * 0.18, q + d * e]
        lado = np.array([-d[1], d[0]])
        pts = [(a + lado * g.uniform(-0.1, 0.1)) * 10 for a in pts]
        manguera(t, [(a[0], h, a[1]) for a, h in zip(pts, (0.2, 1.7, 1.8, -0.1))], g.uniform(1.1, 1.7), g.choice(['carne', 'carne2']), n=9, punta=0.3)
    for i in range(16):
        a = g.uniform(0, TAU)
        c = (math.cos(a) * g.uniform(6, 10.5), math.sin(a) * g.uniform(5, 8.5))
        with t.con(mover=(c[0], 0.0, c[1])):
            rr = g.uniform(0.9, 2.0)
            t.torno([(0.01, 0), (rr, 0.2), (rr * 0.8, rr * 0.7), (0.01, rr)], 8, g.choice(['carne', 'carne2']))
    for a in (0.7, 2.9, 4.6):
        cilindro(t, (math.cos(a) * 4.4, 0.2, math.sin(a) * 3.6), (math.cos(a) * 4.4, 0.5, math.sin(a) * 3.6), 0.45, 'luzRoja', n=8, bisel=0)


# look: qué lo arma, cuánta textura, y desde dónde se lo fotografía
CASCO = {
    'casco': (casco, 4096, (150, 0, 120), 690),
    'grietaCasco': (grieta, 512, (0, 0, 0), 34),
    'grietaSoldada': (grieta_soldada, 512, (0, 0, 0), 34),
    'chapaCasco': (chapa_entera, 512, (0, 0, 0), 34),
    'boquete': (boquete, 768, (0, 0, 0), 88)
}


def hacer(look):
    arma, tam, centro, dist = CASCO[look]
    t = Chapista(PINTURAS)
    t.poda_exacta = True
    t.suelo = -100.0
    arma(t)
    print(look, len(t.objs), 'partes', flush=True)
    t.iluminar()
    if '--fotos' in sys.argv:
        carpeta = sys.argv[sys.argv.index('--fotos') + 1]
        os.makedirs(carpeta, exist_ok=True)
        borrador = '--borrador' in sys.argv
        t.foto(os.path.join(carpeta, look + '.png'), giro=0, cabeceo=50, dist=dist, centro=centro, fov=30, muestras=6 if borrador else 24, tam=(1100, 800) if look == 'casco' else (500, 500))
        if look == 'casco':
            for nombre, c, d in (('borde', (235, 0, 125), 120), ('huerta', (42, -4, 155), 190), ('popa', (150, 0, 45), 300), ('zanja', (125, 0, 115), 190), ('esclusa', (145, 0, 200), 170)):
                t.foto(os.path.join(carpeta, 'casco-' + nombre + '.png'), giro=0, cabeceo=50, dist=d, centro=c, fov=30, muestras=6 if borrador else 16, tam=(1100, 800))
        return
    tmp = tempfile.mkdtemp()
    tam = int(sys.argv[sys.argv.index('--tam') + 1]) if '--tam' in sys.argv else tam
    textura = t.hornear(os.path.join(tmp, look + '.png'), tam=tam, muestras=24)
    print('casco:', look, t.exportar(os.path.join(RAIZ, 'src', 'art', 'tallas', look + '.js'), textura, None, 'tools/tallas/casco.py', calidad=88), flush=True)


if __name__ == '__main__':
    looks = [a for a in sys.argv[1:] if a in CASCO]
    if not looks:
        print(' '.join(CASCO))
    for look in looks:
        hacer(look)
