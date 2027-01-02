"""Las insignias de los logros (godot/art/logros/<id>.webp): una por logro, modelada en 3D, con su
propia silueta. Son broches de metal y esmalte, del mismo material que las insignias de las
habilidades (tools/arte/insignias.mjs), para colgar en el plano de los logros (src/ui/plano_logros.gd).

    python3 tools/arte/logros.py                       todas (necesita el módulo bpy, de Blender)
    python3 tools/arte/logros.py nemesis menteFria     solo esas
    python3 tools/arte/logros.py --borrador …          chicas y con grano, para mirarlas mientras se hacen

Deja dos imágenes por logro: <id>.webp y <id>_falta.webp, el hueco negro con su forma que se ve
mientras no se consiguió. Las medidas van en un cuadro de −50 a 50, con y hacia abajo, como en las
insignias; z es cuánto sobresale del fondo.
"""
import math, os, re, sys
from pathlib import Path
import bpy
from mathutils import Matrix, Vector
from PIL import Image, ImageChops, ImageFilter

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / 'godot/art/logros'
TMP = Path(os.environ.get('TMPDIR', '/tmp')) / 'logros'
BORRADOR = '--borrador' in sys.argv
LADO = 320 if BORRADOR else 640
ESCALA = 1 / 50


# ---------- las formas: listas de contornos; cada contorno, una lista de puntos ----------

def P(d):
    """Un trazo de SVG (M, L, C y Z, en mayúscula)."""
    out, actual, x, y = [], [], 0.0, 0.0
    fichas = re.findall(r'[MLCZ]|-?\d*\.?\d+', d)
    i = 0
    orden = ''
    while i < len(fichas):
        if fichas[i].isalpha():
            orden = fichas[i]; i += 1
            if orden == 'Z':
                out.append(actual); actual = []
                continue
        n = {'M': 2, 'L': 2, 'C': 6}[orden]
        v = [float(t) for t in fichas[i:i + n]]; i += n
        if orden == 'C':
            for k in range(1, 15):
                t = k / 14; a = 1 - t
                actual.append((a**3 * x + 3 * a * a * t * v[0] + 3 * a * t * t * v[2] + t**3 * v[4], a**3 * y + 3 * a * a * t * v[1] + 3 * a * t * t * v[3] + t**3 * v[5]))
        else:
            if orden == 'M' and actual: out.append(actual); actual = []
            actual.append((v[0], v[1]))
        x, y = v[-2], v[-1]
    if actual: out.append(actual)
    return out

def disco(x, y, r, n=64): return [[(x + r * math.cos(i * math.tau / n), y + r * math.sin(i * math.tau / n)) for i in range(n)]]
def anillo(x, y, r, d): return disco(x, y, r, 96) + disco(x, y, d, 96)
def caja(x, y, w, h, r=0.0):
    if r <= 0: return [[(x, y), (x + w, y), (x + w, y + h), (x, y + h)]]
    pts = []
    for cx, cy, a in [(x + w - r, y + r, -90), (x + w - r, y + h - r, 0), (x + r, y + h - r, 90), (x + r, y + r, 180)]:
        pts += [(cx + r * math.cos(math.radians(a + k * 9)), cy + r * math.sin(math.radians(a + k * 9))) for k in range(11)]
    return [pts]
def estrella(x, y, r, d, n, giro=-90.0):
    return [[(x + (r if k % 2 == 0 else d) * math.cos(math.radians(giro + k * 180 / n)), y + (r if k % 2 == 0 else d) * math.sin(math.radians(giro + k * 180 / n))) for k in range(2 * n)]]
def mov(f, x=0.0, y=0.0, k=1.0, g=0.0, espejo=False):
    c, s = math.cos(math.radians(g)) * k, math.sin(math.radians(g)) * k
    return [[(x + (-px if espejo else px) * c - py * s, y + (-px if espejo else px) * s + py * c) for px, py in cont] for cont in f]
def rueda(x, y, r, d, dientes, ancho=0.5):
    pts = []
    for i in range(dientes):
        a = i * math.tau / dientes
        paso = math.tau / dientes
        for da, rr in [(-ancho / 2 - 0.1, d), (-ancho / 2, r), (ancho / 2, r), (ancho / 2 + 0.1, d)]:
            ang = a + da * paso
            pts.append((x + rr * math.cos(ang), y + rr * math.sin(ang)))
    return [pts]


# ---------- los materiales ----------

MATS = {}
def material(nombre, color, metal=0.0, aspero=0.4, barniz=0.0, luz=0.0, martillado=0.0):
    if nombre in MATS: return MATS[nombre]
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    rgb = [((int(color[i:i + 2], 16) / 255) ** 2.2) for i in (1, 3, 5)] + [1]
    b.inputs['Base Color'].default_value = rgb
    b.inputs['Metallic'].default_value = metal
    b.inputs['Roughness'].default_value = aspero
    b.inputs['Coat Weight'].default_value = barniz
    b.inputs['Coat Roughness'].default_value = 0.08
    if luz:
        b.inputs['Emission Color'].default_value = rgb
        b.inputs['Emission Strength'].default_value = luz
    if martillado:
        r = nt.nodes.new('ShaderNodeTexNoise'); r.inputs['Scale'].default_value = 9; r.inputs['Detail'].default_value = 3
        g = nt.nodes.new('ShaderNodeBump'); g.inputs['Strength'].default_value = martillado; g.inputs['Distance'].default_value = 0.03
        co = nt.nodes.new('ShaderNodeTexCoord')
        nt.links.new(co.outputs['Object'], r.inputs['Vector'])
        nt.links.new(r.outputs['Fac'], g.inputs['Height']); nt.links.new(g.outputs['Normal'], b.inputs['Normal'])
    MATS[nombre] = m
    return m

def M(n):
    """Por nombre: acero, oscuro, oro, cobre, negro, vidrio; o un esmalte, con su color (#rrggbb)."""
    if n.startswith('#'): return material(n, n, 0.0, 0.32, 0.9)
    return {
        'acero': lambda: material('acero', '#c9d2de', 1, 0.27, martillado=0.12),
        'plomo': lambda: material('plomo', '#8b95a5', 1, 0.36, martillado=0.16),
        'oscuro': lambda: material('oscuro', '#3a424f', 1, 0.42, martillado=0.2),
        'oro': lambda: material('oro', '#e6b55c', 1, 0.27, martillado=0.12),
        'cobre': lambda: material('cobre', '#c4784a', 1, 0.33, martillado=0.14),
        'negro': lambda: material('negro', '#0b0e14', 0.2, 0.5),
        'vidrio': lambda: material('vidrio', '#0a1422', 0.1, 0.08, 1.0),
        'blanco': lambda: material('blanco', '#e9edf3', 0.0, 0.36, 0.6),
        'brasa': lambda: material('brasa', '#ff5a10', 0, 0.45, luz=0.9),
        'hielo': lambda: material('hielo', '#bfe8ff', 0.15, 0.18, 1.0, luz=0.08)}[n]()


# ---------- lo que se arma ----------

def capa(forma, z, alto, mat, bisel=0.9, crece=0.0):
    """Una chapa recortada con esa forma, apoyada en z, con el canto redondeado. crece: cuánto más
    grande que la forma (para el fondo que la recorta)."""
    c = bpy.data.curves.new('capa', 'CURVE')
    c.dimensions = '2D'; c.fill_mode = 'BOTH'
    bisel = min(bisel, alto / 2)
    c.extrude = max(0.0, alto / 2 - bisel) * ESCALA
    c.bevel_depth = bisel * ESCALA; c.bevel_resolution = 4
    c.offset = (crece - bisel) * ESCALA
    for cont in forma:
        s = c.splines.new('POLY'); s.points.add(len(cont) - 1)
        for p, (x, y) in zip(s.points, cont): p.co = (x * ESCALA, -y * ESCALA, 0, 1)
        s.use_cyclic_u = True
    o = bpy.data.objects.new('capa', c)
    o.location.z = (z + alto / 2) * ESCALA
    c.materials.append(M(mat))
    bpy.context.collection.objects.link(o)
    return o

def hilo(pts, z, r, mat, cerrado=False):
    """Un alambre que pasa por esos puntos."""
    c = bpy.data.curves.new('hilo', 'CURVE'); c.dimensions = '3D'; c.bevel_depth = r * ESCALA; c.bevel_resolution = 5; c.use_fill_caps = True
    s = c.splines.new('POLY'); s.points.add(len(pts) - 1)
    for p, (x, y) in zip(s.points, pts): p.co = (x * ESCALA, -y * ESCALA, 0, 1)
    s.use_cyclic_u = cerrado
    o = bpy.data.objects.new('hilo', c); o.location.z = z * ESCALA; c.materials.append(M(mat))
    bpy.context.collection.objects.link(o)
    return o

def bola(x, y, z, rx, ry, rz, mat, giro=0.0):
    """Un casquete: una esfera aplastada."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, location=(x * ESCALA, -y * ESCALA, z * ESCALA), rotation=(0, 0, math.radians(-giro)))
    o = bpy.context.object; o.scale = (rx * ESCALA, ry * ESCALA, rz * ESCALA)
    bpy.ops.object.shade_smooth()
    o.data.materials.append(M(mat))
    return o

def remaches(pts, z, r, mat='acero'):
    for x, y in pts: bola(x, y, z, r, r, r * 0.8, mat)

def casco(x, y, z, k, color, mira=0.0, cuello=True, escarcha=False):
    """El casco de alguien de la tripulación, de caras planas como en los retratos, con el visor a
    oscuras. mira: cuánto gira la cabeza, en grados (a la derecha, más)."""
    antes = set(bpy.data.objects)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, rotation=(math.radians(90), 0, math.radians(15)))
    o = bpy.context.object
    bpy.ops.object.transform_apply(rotation=True)
    o.scale = (21 * ESCALA, 22 * ESCALA, 17 * ESCALA); o.data.materials.append(M('blanco'))
    b = o.modifiers.new('b', 'BEVEL'); b.width = 0.012; b.segments = 2; b.limit_method = 'ANGLE'; b.angle_limit = 0.05
    ocho = lambda w, n, t, c: [[(-w + c, -n), (w - c, -n), (w, -n + c), (w, t - c), (w - c, t), (-w + c, t), (-w, t - c), (-w, -n + c)]]
    capa(ocho(15.5, 11, 15, 6), 4, 13, color, 1.6)
    capa(ocho(12.4, 8, 12, 5), 8, 10.2, 'negro', 0.8)
    capa([[(-9, -6.6), (1.5, -6.6), (-7.5, 10.4), (-9.5, 8.4), (-11, 6.6), (-11, -4.4)]], 17.6, 1, '#1c2b45', 0.3)      # el reflejo
    capa([[(5, -6.6), (8, -6.6), (-1, 10.6), (-4, 10.6)]], 17.6, 1, '#1c2b45', 0.3)
    capa(P('M-3.6 -24 L3.6 -24 L4.4 -12 L-4.4 -12 Z'), 2, 12.5, color, 1.0)
    for lado in (-1, 1): capa(disco(lado * 19.5, 3, 4.6, 8), -3, 10, color, 1.4)
    if escarcha:
        for g in range(6):
            r = mov([[(0, 0), (0, -8)]], 0, 2, 1, g * 60)[0]; hilo(r, 19, 0.75, 'hielo')
            for l in (-1, 1): hilo(mov([[(0, -4.6), (l * 2.5, -7)]], 0, 2, 1, g * 60)[0], 19, 0.6, 'hielo')
    if cuello:
        capa(P('M-14 15 L14 15 L21 27 L16 30 L-16 30 L-21 27 Z'), -7, 11, 'blanco', 1.6)
        capa(P('M-13 21.5 L13 21.5 L16.5 27 L-16.5 27 Z'), 2, 4, color, 1.0)
    bpy.context.view_layer.update()
    T = Matrix.Translation((x * ESCALA, -y * ESCALA, z * ESCALA)) @ Matrix.Rotation(math.radians(mira), 4, 'Y') @ Matrix.Scale(k, 4)
    for o in set(bpy.data.objects) - antes: o.matrix_world = T @ o.matrix_world


def a_la_deriva(x, y, z, k, g):
    """Un traje que flota, visto de lejos."""
    f = lambda d: mov(P(d), x, y, k, g)
    for d in ('M-3 -1 L-8 -5 L-6.6 -7 L-1 -3 Z', 'M3 -1 L8.4 -1.4 L8.2 1 L3 1.6 Z', 'M-2.6 5 L-5 12.5 L-2.4 13 L0 6 Z', 'M0 5 L3.8 11.5 L6 10 L3 4 Z'): capa(f(d), z, 3, 'blanco', 0.9)
    capa(mov(caja(-3.6, -3.2, 7.2, 9.4, 2), x, y, k, g), z, 4, 'blanco', 1.1)
    capa(mov(disco(0, -6.6, 4.2, 12), x, y, k, g), z, 5, 'blanco', 1.3)
    capa(mov(disco(0.5, -6.4, 2.5, 10), x, y, k, g), z + 3.4, 2.4, 'negro', 0.4)


def cosechaCompleta():
    # un cajón de la bodega, colmado: las seis cosas que se cosechan
    espiga = P('M0 -24 C4 -19 4 -14 0 -9 C-4 -14 -4 -19 0 -24 Z')
    for x, y, g, k in [(-30, -12, -26, 1.0), (-22, -21, -13, 1.15), (-13, -25, -3, 1.1)]:
        hilo([(x * 0.55, 6), (x, y)], 3, 1.1, 'oro')
        for h in range(4):
            for lado in (-1, 1):
                a = math.radians(g - 90)
                px, py = x + math.cos(a) * h * 5.2 * k, y + math.sin(a) * h * 5.2 * k
                capa(mov(P('M0 0 C5 -3 6 -8 4 -12 C0 -9 -1 -4 0 0 Z'), px, py, 0.95 * k, g, lado < 0), 3, 4, 'oro', 1.3)
        capa(mov(P('M0 0 C4 -4 4 -9 0 -14 C-4 -9 -4 -4 0 0 Z'), x + math.cos(math.radians(g - 90)) * 19 * k, y + math.sin(math.radians(g - 90)) * 19 * k, 0.9 * k, g), 3, 4, 'oro', 1.3)
    for k, (x, y, g) in enumerate([(7, -23, -16), (15, -27, 2), (23, -22, 20)]):       # espinaca
        h = mov(P('M0 14 C-12 6 -11 -10 0 -19 C11 -10 12 6 0 14 Z'), x, y, 0.95, g)
        capa(h, 2 + k % 2 * 1.6, 4, '#2f9a58', 1.6)
        hilo([mov([[(0, 13)]], x, y, 0.95, g)[0][0], mov([[(0, -14)]], x, y, 0.95, g)[0][0]], 6.4 + k % 2 * 1.6, 0.7, 'oro')
    for x, y, g in [(31, -6, 32), (36, -1, 46)]:                                       # zanahorias
        capa(mov(P('M-5 -2 C-5 -8 5 -8 5 -2 L1 20 L-1 20 Z'), x, y - 3, 1.0, 180 + g), 4, 6, '#d86f26', 2.4)
    bola(-27, -1, 6, 11.5, 10.5, 8, '#b8362a'); capa(estrella(-27, -9, 6, 2, 5), 12, 1.6, '#2f9a58', 0.5)      # tomate
    for dx in (-9, 9, 0): bola(-5 + dx, -3, 7 if dx else 8.4, 8.5 if dx else 7.5, 13, 9, '#cf7a22')              # calabaza
    capa(P('M-7 -14 L-3 -14 L-2 -22 L-6 -21 Z'), 11, 4, '#2f9a58', 1)
    bola(18, 0, 7, 11, 9, 8, '#b98a5a'); bola(29, 3, 5, 9, 7.5, 7, '#a97a4c')                                   # papas
    # el cajón
    capa(P('M-43 6 L43 6 L38 45 L-38 45 Z'), 0, 8, 'oscuro', 1.4)
    for i, (y0, y1) in enumerate([(7.5, 18.5), (20.5, 31.5), (33.5, 44)]):
        a, b = 43 - (y0 - 6) * 5 / 39, 43 - (y1 - 6) * 5 / 39
        capa([[(-a + 1, y0), (a - 1, y0), (b - 1, y1), (-b + 1, y1)]], 6, 7, '#9a6a34', 1.5)
    for x in (-34, 29): capa([[(x, 6), (x + 5.5, 6), (x + 5.2, 45), (x + 0.6, 45)]], 9, 6, 'acero', 1.2)
    remaches([(x + 2.8, y) for x in (-34, 29) for y in (13, 26, 39)], 15, 1.6, 'oro')
    capa(disco(0, 26, 10.5), 10, 5.4, 'acero', 1.4); capa(disco(0, 26, 8.2), 12, 4.6, '#1f6a45', 1.0)
    capa(P('M-4.6 26 L-1.4 29.4 L5 22.6 L6.8 24.4 L-1.4 33 L-6.4 27.8 Z'), 15, 3, 'oro', 0.8)


def unSoloChoque():
    # la garganta del perforador mayor, abierta de un golpe
    capa(estrella(0, 0, 50, 27, 11, -84), 0, 4, 'oro', 1.4)
    capa(estrella(0, 0, 44, 25, 11, -84), 2.6, 3.4, '#8d1f1c', 1.0)
    bola(0, 0, 3, 35, 35, 11, 'oscuro')
    for i in range(3):                                                                 # las tres placas de la boca
        a = -90 + i * 120
        h = [[(33 * math.cos(math.radians(t)), 33 * math.sin(math.radians(t))) for t in range(a - 51, a + 52, 6)] + [(13 * math.cos(math.radians(t)), 13 * math.sin(math.radians(t))) for t in range(a + 44, a - 45, -11)]]
        capa(h, 8, 8, '#6b3f86', 2.6)
        capa([[(28 * math.cos(math.radians(t)), 28 * math.sin(math.radians(t))) for t in range(a - 40, a + 41, 8)] + [(23 * math.cos(math.radians(t)), 23 * math.sin(math.radians(t))) for t in range(a + 38, a - 39, -8)]], 14, 3.4, 'plomo', 1.2)
        for t in (-32, 0, 32):                                                         # los dientes, hacia adentro
            capa(mov(P('M-4.6 0 L4.6 0 L0 13.5 Z'), 18.5 * math.cos(math.radians(a + t)), 18.5 * math.sin(math.radians(a + t)), 0.92, a + t + 90), 13, 5, 'acero', 1.3)
    bola(0, 0, 8, 11.5, 11.5, 5, 'brasa')
    # la grieta: lo cruza entero
    r = P('M33 -46 L24 -31 L27 -25 L15 -15 L16 -8 L6 -2 L8 4 L-4 9 L-5 18 L-16 24 L-17 32 L-31 46 L-22 31 L-22 22 L-10 15 L-10 6 L1 0 L0 -7 L10 -12 L9 -20 L20 -28 L18 -34 Z')
    ramas = [P('M14 -12 L26 -7 L31 1 L24 -4 L13 -7 Z'), P('M-7 12 L-19 8 L-27 11 L-20 4 L-6 7 Z'), P('M2 2 L9 13 L8 23 L4 14 L-3 6 Z')]
    for f in [r] + ramas: capa(f, 12, 9.4, 'negro', 0.6, 1.5); capa(f, 20, 2.4, 'brasa', 0.7, -0.1)


def todosArriba():
    # las seis cápsulas abiertas alrededor de la campana que los despierta
    quienes = ['clara', 'robles', 'lucio', 'duarte', 'amparo', 'dante']
    petalo = P('M-7.5 -15 L7.5 -15 L15.5 -37 C16.5 -46 9 -52 0 -52 C-9 -52 -16.5 -46 -15.5 -37 Z')
    adentro = P('M-4.8 -18.5 L4.8 -18.5 L11.6 -37 C12.4 -43.6 7 -48.4 0 -48.4 C-7 -48.4 -12.4 -43.6 -11.6 -37 Z')
    capa(disco(0, 0, 30, 96), 0, 5, 'oscuro', 1.6)
    for i, quien in enumerate(quienes):
        g = i * 60
        capa(mov(petalo, 0, 0, 1, g), 2, 10, 'acero' if i % 2 == 0 else 'plomo', 2.6)
        capa(mov(adentro, 0, 0, 1, g), 9.4, 3.4, '#123a46', 0.8)
        capa(mov(P('M-3.6 -19.6 L3.6 -19.6 L5.8 -26 L-5.8 -26 Z'), 0, 0, 1, g), 12, 2.2, GENTE[quien], 0.7)
        x, y = 36.5 * math.sin(math.radians(g)), -36.5 * math.cos(math.radians(g))
        casco(x, y, 15, 0.53, GENTE[quien], mira=-x * 0.5, cuello=False)
    # la campana
    capa(disco(0, 0, 17.5, 96), 8, 7, 'oscuro', 1.8)
    capa(anillo(0, 0, 19, 16), 9, 7, 'oro', 1.4)
    bola(0, 0, 15, 13.4, 13.4, 9, 'oro'); bola(0, 0, 22.4, 4, 4, 3, 'cobre')
    remaches([(17.5 * math.cos(math.radians(a)), 17.5 * math.sin(math.radians(a))) for a in range(0, 360, 60)], 16, 1.1)


def cincoBajoCero():
    # cinco cristales de hielo, cada uno con alguien adentro
    for quien, g, l, w, z in [('duarte', -60, 55, 13, 0), ('lucio', 60, 55, 13, 0), ('robles', -31, 69, 14, 3), ('amparo', 31, 69, 14, 3), ('dante', 0, 84, 15.5, 7)]:
        E = lambda f: mov(f, 0, 38, 1, g)
        capa(E([[(-w * 0.5, 0), (w * 0.5, 0), (w, -l + w * 1.5), (w * 0.2, -l), (-w * 0.35, -l + 2), (-w, -l + w * 1.3)]]), z, 9, 'acero', 2.2)
        capa(E([[(-w * 0.42, -4), (w * 0.42, -4), (w * 0.84, -l + w * 1.55), (w * 0.15, -l + 4), (-w * 0.3, -l + 5), (-w * 0.84, -l + w * 1.4)]]), z + 6, 5, 'hielo', 1.8)
        capa(E([[(-w * 0.34, -6), (-w * 0.05, -6), (-w * 0.25, -l + w * 1.3), (-w * 0.32, -l + 7), (-w * 0.72, -l + w * 1.5)]]), z + 10.4, 1, '#8fc9ea', 0.4)
        x, y = E([[(0, -l + w * 1.95)]])[0][0]
        casco(x, y, z + 13, w / 27, GENTE[quien], mira=g * 0.35, cuello=False)
        for a, b in [((w * 0.55, -l + w * 3.4), (w * 0.1, -l + w * 4.3)), ((w * 0.5, -l + w * 3.9), (w * 0.28, -l + w * 4.35))]: hilo(E([[a, b]])[0], z + 11.2, 0.45, 'blanco')
    # la base, con el copo
    capa(P('M-27 36 L-17 24 L17 24 L27 36 L17 51 L-17 51 Z'), 9, 11, 'plomo', 2.6)
    capa(P('M-21.5 36.4 L-14 28 L14 28 L21.5 36.4 L14 47 L-14 47 Z'), 18, 3, '#17406a', 0.9)
    for g in range(6):
        hilo(mov([[(0, 0), (0, -8)]], 0, 37.5, 1, g * 60)[0], 21.6, 0.95, 'blanco')
        for l in (-1, 1): hilo(mov([[(0, -4.4), (l * 2.7, -7)]], 0, 37.5, 1, g * 60)[0], 21.6, 0.75, 'blanco')
    remaches([(-22.5, 36.2), (22.5, 36.2), (-15, 26.2), (15, 26.2), (-15, 49), (15, 49)], 19.5, 1.3, 'oro')


def menteFria():
    # un copo de hielo; en el centro, su casco; alrededor, los diez que quedaron a la deriva
    brazo = P('M-3.4 0 L-3.4 -18 L-13 -26 L-10 -30 L-3.4 -25 L-3.4 -32 L-10 -38 L-7 -41.5 L-3 -38.5 L0 -50 L3 -38.5 L7 -41.5 L10 -38 L3.4 -32 L3.4 -25 L10 -30 L13 -26 L3.4 -18 L3.4 0 Z')
    for i in range(6):
        b = mov(brazo, 0, 0, 1, i * 60)
        capa(b, 0, 5, 'acero', 1.4, 2.0)
        capa(b, 4, 4.4, 'hielo', 1.3, -0.2)
    capa(anillo(0, 0, 33.5, 29.5), 5, 4, 'plomo', 1.3)
    for i in range(10):
        a = math.radians(-90 + 18 + i * 36)
        a_la_deriva(33 * math.cos(a), 33 * math.sin(a), 8, 0.62, [20, 75, 140, -60, 200, 110, -25, 250, 40, -110][i])
    capa(disco(0, 0, 26, 6), 4, 7, 'acero', 1.8); capa(disco(0, 0, 23, 6), 8, 4.6, '#16406b', 1.2)
    casco(0, -1, 13, 0.8, '#d9a92f', escarcha=True, cuello=False)


def nemesis():
    # dos cascos frente a frente, con las hojas cruzadas detrás y el escudo partido al medio
    hoja = P('M0 -44 L5 -35 L5 24 L-5 24 L-5 -35 Z')
    E = lambda f, l: mov(f, 0, 4, 1.12, l * 42)
    for l in (-1, 1):
        capa(E(hoja, l), 0, 4.4, 'acero', 1.9)
        capa(E(P('M-1 -36 L1 -36 L1 22 L-1 22 Z'), l), 3.4, 2, 'plomo', 0.6)
        col = 'oro' if l < 0 else 'acero'
        capa(E(P('M-11 24 L11 24 L9 29 L-9 29 Z'), l), 1, 7, col, 1.5)
        capa(E(P('M-2.8 29 L2.8 29 L2.8 41 L-2.8 41 Z'), l), 1, 6, 'oscuro', 1.6)
        q = E([[(0, 43)]], l)[0][0]; bola(q[0], q[1], 4, 4.6, 4.6, 4.6, col)
    esc = P('M0 -36 L-33 -27 L-33 4 C-33 24 -17 38 0 47 C17 38 33 24 33 4 L33 -27 Z')
    capa(esc, 4, 5, 'oro', 1.8)
    capa(P('M-2.6 -31 L-29.5 -23.5 L-29.5 4 C-29.5 21 -16 33.5 -4 40.5 L2 24 L-5 20 L3 2 L-4 -2 L4 -18 L-3 -21 Z'), 7.4, 3.4, '#a97a1c', 1.0)
    capa(P('M2.6 -31 L29.5 -23.5 L29.5 4 C29.5 21 16 33.5 4 40.5 L0.5 41 L6.5 23 L-0.5 19 L7.5 1 L0.5 -3 L8.5 -19 L1.5 -22 Z'), 7.4, 3.4, '#0f6f70', 1.0)
    casco(-17, -4, 12, 0.78, '#d9a92f', mira=46)
    casco(17, -4, 12, 0.78, '#1b958d', mira=-46)


def nuevoOficio():
    # tres que aprendieron el oficio de otro: la rueda, sus tres cascos, y las herramientas que heredaron
    for lado in (-1, 1):
        g = lado * 41
        T = lambda f: mov(f, lado * 2, 6, 1.14, g)
        capa(T(caja(-3.6, -44, 7.2, 90, 2)), 0, 6, 'plomo', 1.8)
        capa(T(caja(-5.4, 34, 10.8, 15, 3)), -0.5, 8, '#c9601f' if lado > 0 else '#5b3fa0', 2)
        if lado > 0:                                                                   # el soplete, encendido
            capa(T(P('M-5.5 -40 L5.5 -40 L3.4 -50 L-3.4 -50 Z')), 0, 8, 'cobre', 1.8)
            capa(T(P('M0 -68 C7 -60 7 -55 4 -50 L-4 -50 C-7 -55 -7 -60 0 -68 Z')), 1, 6, 'brasa', 2.2)
        else:                                                                          # el proyector
            capa(T(caja(-8, -56, 16, 16, 3.4)), 0, 9, 'oscuro', 2)
            capa(T(disco(0, -48, 6)), 7, 4, 'acero', 1.4); p = T([[(0, -48)]])[0][0]; bola(p[0], p[1], 9.5, 4.2, 4.2, 3.4, '#8d63ff')
    capa(rueda(0, 4, 43, 36.5, 14) + disco(0, 4, 27, 96), 4, 7, 'oro', 1.7)
    capa(anillo(0, 4, 34.5, 30), 9, 3.4, 'cobre', 1.1)
    capa(disco(0, 4, 29.5, 96), 5, 4, '#1b2350', 1.0)
    remaches([(32.2 * math.cos(math.radians(a)), 4 + 32.2 * math.sin(math.radians(a))) for a in range(0, 360, 30)], 12, 1.5)
    casco(-15, -4, 9, 0.56, '#3f9fd0', mira=-16)
    casco(15, -4, 9, 0.56, '#5b9a34', mira=16)
    casco(0, 4, 17, 0.74, '#e0ab28')
    # el botiquín, abajo
    capa(P('M-13 29 L13 29 L16 35 L13 50 L-13 50 L-16 35 Z'), 9, 9, 'acero', 2)
    capa(P('M-10.5 31.5 L10.5 31.5 L13 36 L10.5 47.5 L-10.5 47.5 L-13 36 Z'), 15.4, 4, 'blanco', 1.0)
    capa(P('M-2.5 33 L2.5 33 L2.5 37 L6.5 37 L6.5 42 L2.5 42 L2.5 46 L-2.5 46 L-2.5 42 L-6.5 42 L-6.5 37 L-2.5 37 Z'), 18, 3, '#1f9a68', 0.8)


# los colores de cada uno, para los cascos
GENTE = {'quiroga': '#d9a92f', 'ibarra': '#1b958d', 'noemi': '#3fa884', 'greta': '#cf6f28', 'maidana': '#b8382f', 'nico': '#e6c92e', 'clara': '#7c58c4', 'dante': '#4a72c4', 'robles': '#6b8536', 'duarte': '#a5643a', 'amparo': '#3aa3bf', 'lucio': '#a8486a', 'vera': '#5f9a3c'}

def arco(x, y, r, a0, a1, n=24): return [(x + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), y + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]

def bicho(x, y, z, k, g, mat='#4a2c60', patas=True):
    """Uno del enjambre, visto de arriba: el caparazón, las patas y los ojos."""
    f = lambda d: mov(P(d), x, y, k, g)
    if patas:
        for l in (-1, 1):
            for a, b in ((-5, -9), (0, 0), (5, 9)):
                hilo(mov([[(l * 5, a), (l * 12, a + b * 0.4 - 2), (l * 15, a + b + 3)]], x, y, k, g)[0], z + 1, 1.1 * k, 'oscuro')
    for l in (-1, 1): capa(f(f'M{l * 2} -11 L{l * 7} -18 L{l * 3.5} -16 L{l * 0.6} -11 Z'), z, 4 * k, 'acero', 0.8 * k)
    capa(mov(disco(0, -7, 6.4, 10), x, y, k, g), z, 6 * k, 'oscuro', 2 * k)
    capa(f('M0 -8 C9 -7 10 6 0 14 C-10 6 -9 -7 0 -8 Z'), z, 8 * k, mat, 2.8 * k)
    capa(f('M-0.6 -6 L0.6 -6 L0.4 12 L-0.4 12 Z'), z + 7 * k, 1.4 * k, 'negro', 0.3 * k)
    for l in (-1, 1): p = mov([[(l * 2.8, -10)]], x, y, k, g)[0][0]; bola(p[0], p[1], z + 5.4 * k, 1.5 * k, 1.5 * k, 1.4 * k, 'brasa')

def laurel(x, y, r, a0, a1, n, z, mat='oro', k=1.0):
    """Una rama de laurel que sigue un arco."""
    hilo(arco(x, y, r, a0, a1), z, 1.1 * k, mat)
    s = 1 if a1 > a0 else -1
    for i in range(n):
        a = a0 + (a1 - a0) * (i + 0.6) / n
        for lado in (-1, 1):
            px, py = x + r * math.cos(math.radians(a)), y + r * math.sin(math.radians(a))
            capa(mov(P('M0 0 C4.4 -3 4.6 -9 0 -13.5 C-4.6 -9 -4.4 -3 0 0 Z'), px, py, k, a + 90 * s + 90 + lado * 32), z - 1 + (lado > 0), 3.2, mat, 1.2)


def bajoElArbol():
    # el árbol de la sala verde, y el perforador mayor que pasa por debajo con lo que encuentra
    for g, k in [(-32, 1.0), (32, 1.0), (-11, 0.9), (12, 0.92)]:                       # las raíces
        capa(mov(P('M-3.5 0 L3.5 0 L1.2 21 L-1.6 20 Z'), 0, 12, k, -g), 0, 5, '#7a4f2a', 1.6)
    capa(P('M-6 -14 L6 -14 L8 14 L-8 14 Z'), 1, 8, '#9a6a34', 2.4)
    copa = lambda x, y, r, n, giro: [[(x + (r + (1.9 if i % 6 in (2, 3, 4) else -1.9 if i % 6 == 0 else 0)) * math.cos(math.radians(giro + i * 360 / (6 * n))), y + 0.86 * (r + (1.9 if i % 6 in (2, 3, 4) else -1.9 if i % 6 == 0 else 0)) * math.sin(math.radians(giro + i * 360 / (6 * n)))) for i in range(6 * n)]]
    for x, y, r, n, c, z in [(0, -23, 39, 15, 'oro', 2), (0, -23, 36.5, 15, '#123f2b', 4), (-15, -19, 19, 9, '#1a5638', 7), (15, -18, 19, 9, '#1a5638', 7), (-1, -32, 20, 9, '#236b47', 9), (-17, -28, 12, 7, '#2c7d54', 11), (16, -27, 12, 7, '#2c7d54', 11), (0, -18, 13, 7, '#2c7d54', 13)]:
        capa(copa(x, y, r, n, x * 3), z, 4.2, c, 1.5)
    for x, y, g, z in [(-17, -28, -30, 15), (16, -27, 30, 15), (0, -18, 0, 17), (-3, -42, -8, 13), (-27, -14, -60, 11), (28, -13, 60, 11)]:      # hojas sueltas
        capa(mov(P('M0 9 C-6 4 -6 -5 0 -10 C6 -5 6 4 0 9 Z'), x, y, 0.72, g), z, 2.6, 'oro', 0.9)
        hilo(mov([[(0, 6), (0, -7)]], x, y, 0.72, g)[0], z + 2.5, 0.4, '#123f2b')
    # el cuerpo, anillo por anillo, de un costado al otro
    eje = lambda t: (-50 + 100 * t, 31 - 9 * math.sin(math.pi * t))
    for i in range(13):
        x, y = eje((i + 0.2) / 13.6); dx, dy = eje((i + 0.3) / 13.6)[0] - x, eje((i + 0.3) / 13.6)[1] - y
        g = math.degrees(math.atan2(dy, dx))
        bola(x, y, 9, 6.4, 12.6 - abs(i - 6) * 0.15, 9, '#6b3f86' if i % 2 else '#553069', giro=g)
        capa(mov([[(-1.1, -12.8), (1.1, -12.8), (1.1, 12.8), (-1.1, 12.8)]], x + 3.6, y, 1, g), 10, 5.6, 'plomo', 0.8)
    bola(45, 31, 11, 11, 13, 9, 'oscuro')
    for a in (150, 185, 220, 255, 290, 325, 0, 35, 70, 105): capa(mov(P('M-2.6 0 L2.6 0 L0 8.5 Z'), 45 + 9.6 * math.cos(math.radians(a)), 31 + 11 * math.sin(math.radians(a)), 1, a + 90), 17, 3.6, 'acero', 1)
    bola(45, 31, 17, 4.4, 5.4, 3, 'brasa')
    for x, y, g in [(-34, 42, -62), (-12, 39, 30), (10, 40, 160), (29, 44, 80)]:       # los que aplastó
        capa(estrella(x, y, 8.6, 4.8, 8, g), 1, 2.4, '#7fb02a', 0.9)
        bicho(x, y, 3, 0.52, g, '#3b2250')


def niUnaColumna():
    # las columnas, enteras, delante de la boca que no pudo con ellas
    bola(0, 3, 0, 35, 35, 9, 'oscuro')
    for i in range(16):
        a = i * 22.5
        capa(mov(P('M-4.8 0 L4.8 0 L0 15 Z'), 31 * math.cos(math.radians(a)), 3 + 31 * math.sin(math.radians(a)), 1, a + 90), 4, 5, 'acero', 1.4)
    capa(anillo(0, 3, 38, 30.5), 2, 7, '#6b3f86', 2.2)
    bola(0, 3, 6, 11, 11, 5, 'brasa')
    for x in (-31, 0, 31):
        capa(caja(x - 7.4, -33, 14.8, 66, 1), 9, 9, 'acero', 2.4)
        for d in (-3.9, 0, 3.9): capa(caja(x + d - 0.8, -28, 1.6, 56, 0.7), 16.6, 1.8, 'plomo', 0.5)
        for y, w in ((-38.5, 11.5), (-33, 9.4), (29, 9.4), (34, 11.5)): capa(caja(x - w, y, 2 * w, 5, 1), 9, 11, 'oro', 1.3)
    capa(P('M-46 -50 L46 -50 L49 -44.5 L46 -39 L-46 -39 L-49 -44.5 Z'), 8, 10, 'plomo', 1.8)
    capa(P('M-49 39.5 L49 39.5 L50 50 L-50 50 Z'), 8, 11, 'plomo', 1.8)
    remaches([(x, -44.5) for x in (-40, -20, 20, 40)] + [(x, 45) for x in (-42, -22, 22, 42)], 18, 1.7, 'oro')
    capa(estrella(0, -44.5, 7, 3, 5), 17, 3, 'oro', 0.9)


def elAprendiz():
    # el casco de Nico y su espada, con los primeros laureles
    laurel(0, 4, 37, 102, 226, 7, 2, k=1.06); laurel(0, 4, 37, 78, -46, 7, 2, k=1.06)
    capa(P('M0 -50 L6.2 -38 L6.2 24 L-6.2 24 L-6.2 -38 Z'), 3, 5.4, 'acero', 2.4)
    capa(P('M-1.1 -40 L1.1 -40 L1.1 24 L-1.1 24 Z'), 7.4, 1.8, 'plomo', 0.6)
    capa(P('M-17 28 L17 28 L20 32 L15 34.5 L-15 34.5 L-20 32 Z'), 4, 8, 'oro', 1.8)
    capa(caja(-3.2, 34, 6.4, 10, 1.4), 4, 7, GENTE['nico'], 1.8)
    bola(0, 46.5, 8, 4.8, 4.8, 4.8, 'oro')
    casco(0, 0, 14, 1.0, GENTE['nico'], cuello=False)


def piesDePlomo():
    # una bota de plomo sobre el hielo, y lo que sigue durmiendo abajo
    capa(P('M-50 13 L-38 9 L42 9 L50 14 L44 27 L34 24 L28 43 L19 27 L10 33 L3 50 L-6 31 L-15 28 L-24 45 L-30 26 L-42 29 Z'), 0, 8, 'acero', 2.2)
    capa(P('M-46 14.5 L-37 11.5 L41 11.5 L46 15 L42 23 L33 21 L28 36 L20 23.5 L9 29 L3 43 L-4 27.5 L-15 24.5 L-24 38 L-29 22.5 L-40 25 Z'), 6, 5, 'hielo', 1.8)
    bicho(2, 25, 9.4, 0.62, 74, '#2f5f86')
    for x0, y0, x1, y1 in [(-34, 15, -22, 21), (31, 14, 38, 19), (-12, 14, -18, 24), (22, 14, 18, 22)]: hilo([(x0, y0), (x1, y1)], 11.4, 0.5, 'blanco')
    # la caña, el empeine y la puntera; la suela, gruesa, con sus tacos
    capa(P('M-27 -49 L8 -49 L8 -24 C10 -17 18 -14 29 -12 C38 -10 42 -5 42 2 L-29 2 C-31 -12 -25 -24 -27 -49 Z'), 5, 14, 'plomo', 4.5)
    capa(P('M-31 1 L45 1 L45 9.5 L16 9.5 L13 7 L-9 7 L-12 9.5 L-31 9.5 Z'), 4, 17, 'oscuro', 2)
    capa(P('M21 -12.6 C34 -11 41.5 -7 41.5 1 L20 1 C17 -4 18 -9 21 -12.6 Z'), 12, 9, 'acero', 2.6)
    capa(P('M-29.5 -50 L10.5 -50 L10.5 -41 L-29.5 -41 Z'), 6, 15, 'cobre', 2)
    for y, x1 in ((-33, 9), (-20, 12)):
        capa([[(-28.4, y), (x1, y), (x1 + 1.5, y + 6.4), (-29.4, y + 6.4)]], 13, 8, '#5a3c26', 1.5)
        capa(caja(-8, y - 1.2, 9.4, 8.8, 1.4) + caja(-5.6, y + 1.2, 4.6, 4, 0.6), 19, 4, 'oro', 0.9)
    remaches([(-23, -45.5), (-9.5, -45.5), (4, -45.5), (25, -5), (33, -4), (29, -9)], 21, 1.7, 'acero')


def noMolestar():
    # el cartel que se cuelga del picaporte, escarchado, y uno que duerme bajo el hielo
    borde = 'M-25 -50 L25 -50 C29 -50 31 -48 31 -44 L31 44 C31 48 29 50 25 50 L-25 50 C-29 50 -31 48 -31 44 L-31 -23 L-12.5 -23 C-7 -14 9 -14 14 -25 C19 -38 5 -49 -7 -42 C-13 -38.5 -15 -34 -15 -31 L-31 -31 L-31 -44 C-31 -48 -29 -50 -25 -50 Z'
    capa(P(borde), 2, 9, 'cobre', 2.4)
    capa(caja(-26, -8.5, 52, 53.5, 5), 10, 4, 'oro', 1.4)
    capa(caja(-23, -5.5, 46, 47.5, 3.4), 11, 5, '#16233c', 0.8)
    # la luna, y quien duerme debajo del hielo
    capa(P('M15 -3 C7 -2 4 5 7.4 11 C10.4 16 17 16.6 20.6 12.6 C14.6 13.4 10.8 9 12 4 C12.5 1.2 13.6 -1.4 15 -3 Z'), 15, 3.4, 'oro', 1.1)
    capa(P('M-20.6 24 L-13 19 L-4 21.4 L4 18.6 L12.6 21.8 L20.6 20 L20.6 39.6 L-20.6 39.6 Z'), 14, 4, 'hielo', 1.4)
    bicho(-3, 25.5, 15, 1.02, 90, '#2f5f86')
    for x0, y0, x1, y1 in [(-18, 27, -12, 37), (14, 24, 18, 34), (10, 35, 15, 38.4)]: hilo([(x0, y0), (x1, y1)], 18.4, 0.5, 'blanco')
    # la escarcha: lo que cuelga del borde de abajo y lo que trepa por los costados
    for x, l, g in [(-26, 9, 3.4), (-18.5, 16, 4.2), (-10.5, 7, 3), (-3, 12, 3.8), (5.5, 6, 2.8), (12.5, 14, 4), (20, 8, 3.2), (26.5, 11, 3.4)]:
        capa([[(x - g, 46), (x + g, 46), (x + 0.5, 50 + l)]], 4, 7, 'hielo', 1.3)
    capa(P('M-31.6 49 L-31.6 33 L-27 39 L-22 41.6 L-12 45 L-2 43.6 L9 46 L19 42.6 L26.4 40 L31.6 31 L31.6 49 Z'), 8, 5, 'hielo', 1.5)
    capa(P('M31.6 -50.6 L31.6 -33 L27.4 -39 L23.6 -43.4 L16 -46 L7 -50.6 Z'), 8, 4, 'hielo', 1.4)
    remaches([(-26.5, -45.5), (24.5, -18), (-26.5, -14.5), (24.5, -30)], 11, 1.7, 'oro')


def cargaViva():
    # una jaula de carga, colgada de su gancho, con las patas asomando por todos lados
    for x in (-27, 27):
        for i in range(4):
            a, b = (x * (1 - i / 4.6), -19 - i * 6), (x * (1 - (i + 0.8) / 4.6), -19 - (i + 0.8) * 6)
            g = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
            capa(mov(caja(-4.6, -2.6, 9.2, 5.2, 2.6) + caja(-2.6, -0.9, 5.2, 1.8, 0.9), (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 1, g), 2 + i % 2 * 1.6, 2.6, 'acero', 0.9)
    capa(anillo(0, -43, 7.6, 3.8), 3, 6, 'oro', 1.8)
    for x, y, g, l in [(-38, -8, 200, 1), (-39, 9, 176, 1), (-38, 27, 158, 1), (38, -6, -18, -1), (39, 11, 6, -1), (38, 28, 24, -1), (-15, 42, 112, 1), (13, 42, 70, -1)]:
        capa(mov(P('M-5 -3.4 L8 -3 L13 -7 L19 2 L11.6 -0.4 L8 3 L-5 3.4 Z'), x, y, 1, g, False), 1, 5, '#4a2c60', 1.5)
    capa(P('M-36 -20 L36 -20 L40 -16 L40 38 L36 42 L-36 42 L-40 38 L-40 -16 Z'), 2, 12, 'plomo', 2.4)
    capa(P('M-33 -15 L33 -15 L35 -13 L35 35 L33 37 L-33 37 L-35 35 L-35 -13 Z'), 12, 3, 'oscuro', 1)
    for x in (-37.4, 32.2): capa(caja(x, -17, 5.2, 56, 1), 12, 5, '#c98a1e', 1.2)
    for x in (-37.4, 32.2):
        for y in range(-14, 36, 9): capa([[(x + 0.5, y + 4.6), (x + 4.7, y), (x + 4.7, y + 3.6), (x + 0.5, y + 8.2)]], 16.4, 1, 'negro', 0.2)
    # la ventana, con los ojos
    capa(caja(-26, -7, 52, 36, 7) + caja(-21.5, -2.5, 43, 27, 4.5), 13, 6, 'acero', 1.8)
    capa(caja(-22, -3, 44, 28, 4.5), 12, 3, 'vidrio', 0.6)
    bicho(-10, 12, 13, 0.82, 198); bicho(11, 9, 13, 0.86, 164); bicho(1, 20, 14.4, 0.66, 182, '#5d2f4e')
    remaches([(x, y) for x in (-23.8, 23.8) for y in (-4.8, 26.8)], 19, 1.5, 'oro')
    capa([[(-20, -1), (-9, -1), (-18, 22), (-20, 22)]], 21.5, 0.7, '#31455f', 0.2)


def hermanos():
    # dos chapas de identidad de la misma cadena: cada una tira para su lado
    for l in (-1, 1):
        ps = [(l * 1.5, -47), (l * 11, -41), (l * 17, -31), (l * 19, -20), (l * 20, -12)]
        for i in range(4):
            for k in (0.0, 0.34, 0.67):
                x, y = ps[i][0] + (ps[i + 1][0] - ps[i][0]) * k, ps[i][1] + (ps[i + 1][1] - ps[i][1]) * k
                bola(x, y, 6, 2.5, 2.5, 2.5, 'acero')
    capa(anillo(0, -47, 4.4, 2.0), 5, 4, 'oro', 1.1)
    chapa = caja(-17.5, -29, 35, 58, 15)
    for l, quien, mat in ((-1, 'nico', 'acero'), (1, 'dante', 'plomo')):
        E = lambda f: mov(f, l * 24, 17, 1, -l * 11)
        capa(E(chapa + disco(0, -23.4, 2.9, 24)), 4 if l < 0 else 1, 6, mat, 2)
        capa(E(caja(-14.2, -17, 28.4, 42.6, 11)), 9 if l < 0 else 6, 2.6, GENTE[quien], 1)
        p = E([[(0, 2)]])[0][0]
        casco(p[0], p[1], 15, 0.56, GENTE[quien], mira=l * 32, cuello=False)
        for w, y in ((9, 18.4), (6, 21.6)): capa(E(caja(-w, y, 2 * w, 1.5, 0.7)), 11 if l < 0 else 8, 1.6, 'acero', 0.4)
    # el corte entre los dos
    capa(P('M1.6 -24 L-2.4 -7 L2 -3 L-2 14 L2.4 18 L-1.4 46 L4.8 15.4 L0.6 11.4 L4.8 -5 L0.8 -9 Z'), 13, 4, 'brasa', 0.9)


def capitanDeNadie():
    # la silla de mando, con el casco del capitán encima y nadie alrededor
    for g in (-62, 62, -24, 24): capa(mov(P('M-3.6 0 L3.6 0 L2.6 25 L-2.6 25 Z'), 0, 31, 0.92, g), 0, 5, 'plomo', 1.6)
    for x in (-21, 21, -9.5, 9.5): bola(x * 1.0, 42.5 if abs(x) > 15 else 51, 3, 3.6, 3.6, 3.6, 'oscuro')
    capa(caja(-5, 20, 10, 17, 2), 2, 9, 'acero', 2.4)
    capa(P('M-20 -46 L-12 -50 L12 -50 L20 -46 L24 -4 L21 17 L-21 17 L-24 -4 Z'), 1, 8, 'oscuro', 2.4)      # el respaldo
    capa(P('M-16.5 -43 L-10.5 -46 L10.5 -46 L16.5 -43 L20 -4 L17.5 13 L-17.5 13 L-20 -4 Z'), 7, 5, '#5a2320', 2)
    for y in (-36, -27, -18): capa(caja(-14.5 - (y + 36) * 0.08, y, 29 + (y + 36) * 0.16, 1.2, 0.5), 11, 1.8, 'negro', 0.3)
    for l in (-1, 1):                                                                  # los brazos
        capa(mov(P('M22 -3 L37 -6 L40 -3 L40 3 L36 5 L34 22 L24 22 Z'), espejo=l < 0), 4, 12, 'plomo', 2.4)
        capa(mov(P('M24 -6.4 L38 -8.6 L41.5 -5 L40 -0.6 L25 0.4 Z'), espejo=l < 0), 13, 6, 'oro', 1.6)
    capa(P('M-27 13 L27 13 L30 20 L26 27 L-26 27 L-30 20 Z'), 8, 11, 'plomo', 2.8)
    capa(P('M-23 11.5 L23 11.5 L25.5 17.5 L-25.5 17.5 Z'), 14, 7, '#6e2c27', 2.4)
    casco(0, -3.5, 22, 0.84, GENTE['quiroga'], cuello=False)
    capa(estrella(0, -46, 6.4, 2.8, 5), 8, 5, 'oro', 1.1)


def nadieLoSigue():
    # la tripulación entera detrás del capitán; del otro lado de la grieta, uno solo que mira para afuera
    capa(P('M-46 34 L16 34 L10 50 L-40 50 Z'), 0, 8, 'plomo', 2.2)
    capa(P('M-41 37 L12 37 L8 46.5 L-37 46.5 Z'), 6, 4, '#1b2350', 1)
    laurel(-15, 4, 37, 118, 262, 8, 0, k=1.0); laurel(-15, 4, 37, 62, -82, 8, 0, k=1.0)
    capa(disco(-15, 4, 34, 96), 1, 5, 'oro', 1.6); capa(disco(-15, 4, 31, 96), 4, 3.6, '#1b2350', 0.9)
    for x, y, z, k, quien, mira in [
        (-36, -14, 9, 0.44, 'duarte', 18), (-22, -22, 9, 0.44, 'robles', 8), (-7, -22, 9, 0.44, 'amparo', -8), (7, -14, 9, 0.44, 'lucio', -18),
        (-42, 3, 15, 0.5, 'dante', 20), (-26, -5, 15, 0.52, 'greta', 8), (-4, -5, 15, 0.52, 'maidana', -8), (12, 3, 15, 0.5, 'clara', -20),
        (-34, 20, 21, 0.56, 'nico', 16), (4, 20, 21, 0.56, 'noemi', -16)]:
        casco(x, y, z, k, GENTE[quien], mira=mira, cuello=False)
    casco(-15, 15, 30, 0.9, GENTE['quiroga'])
    remaches([(x, 42) for x in (-34, -26, -4, 4)], 9, 1.8, 'oro')
    # el otro, con su pedazo de piso
    capa(P('M26 34 L49 34 L46 50 L20 50 Z'), 0, 8, 'plomo', 2.2); capa(P('M27.6 37 L45 37 L43 46.5 L24 46.5 Z'), 6, 4, '#0f3d3c', 1)
    casco(38, 17, 12, 0.7, GENTE['ibarra'], mira=52)


# ---------- los de pasar cada capítulo ----------

def popaCerrada():
    # la compuerta de popa, trabada con su volante, y el cordón de soldadura alrededor
    capa(disco(0, 0, 49, 8), 0, 7, 'plomo', 2.2)
    capa(disco(0, 0, 43, 8), 6, 4, 'oscuro', 1.4)
    for i in range(40): bola(40.5 * math.cos(math.radians(i * 9)) * (1 / max(abs(math.cos(math.radians((i * 9) % 45 - 22.5))), 0.92)) * 0.94, 40.5 * math.sin(math.radians(i * 9)) * (1 / max(abs(math.cos(math.radians((i * 9) % 45 - 22.5))), 0.92)) * 0.94, 9.6, 2.5, 2.1, 1.5, 'cobre', giro=i * 9)
    capa(disco(0, 0, 34, 96), 9, 7, 'acero', 2.6)
    for g in range(0, 360, 90): capa(mov(caja(27, -5.5, 19, 11, 2), 0, 0, 1, g + 45), 12, 6, '#c9601f', 1.6)
    capa(anillo(0, 0, 24, 17.5), 17, 6, 'oro', 2.4)
    for g in range(0, 360, 60): capa(mov(caja(-2.1, -20, 4.2, 20, 1), 0, 0, 1, g), 16, 4.6, 'oro', 1.4)
    bola(0, 0, 19, 7, 7, 5, 'oro')


def buenosDias():
    # el sol que asoma por encima de una cápsula recién abierta
    for i in range(9):
        capa(mov(P('M-3.6 -33 L3.6 -33 L1.6 -50 L-1.6 -50 Z'), 0, 10, 1.06, -84 + i * 21), 0, 5, 'oro', 1.5)
    capa([arco(0, 10, 31, 180, 360, 40)], 1, 7, 'oro', 2.4)
    capa([arco(0, 10, 26, 180, 360, 40)], 7, 3, '#f0a53a', 1)
    casco(0, 1, 15, 0.86, GENTE['clara'], cuello=False)
    capa(P('M-46 9 C-46 4 -42 2 -37 2 L-22 2 C-20 12 -11 19 0 19 C11 19 20 12 22 2 L37 2 C42 2 46 4 46 9 L42 33 C40 41 35 44 28 44 L-28 44 C-35 44 -40 41 -42 33 Z'), 8, 13, 'acero', 3.2)
    capa(P('M-36 24 L36 24 L34.5 32 C33 36.5 30 38 26 38 L-26 38 C-30 38 -33 36.5 -34.5 32 Z'), 19, 3.4, '#123a46', 1)
    hilo([(-28, 31), (-13, 31), (-9, 27), (-4, 35.5), (1, 26.5), (5, 31), (28, 31)], 22.6, 0.95, '#7ff0c8')
    remaches([(-38, 12), (38, 12)], 20, 2.2, 'oro')


def adiosAlArbol():
    # lo que quedó del árbol: el tocón, con sus anillos, y un brote
    for d in ('M-29 30 C-38 34 -44 40 -49 46 L-33 46 C-29 44 -24 42 -20 42 Z', 'M29 30 C38 34 44 40 49 46 L33 46 C29 44 24 42 20 42 Z', 'M-8 36 L9 36 L13 50 L-10 50 Z'): capa(P(d), 0, 9, '#6e4526', 2.4)
    capa(P('M-31 2 L31 2 C29 16 30 28 35 42 L-35 42 C-30 28 -29 16 -31 2 Z'), 2, 12, '#7f532e', 3)
    for x in (-22, -12, 11, 21): hilo([(x, 14), (x * 1.06, 26), (x * 1.16, 38)], 14, 0.8, '#4d2f18')
    O = lambda k: [[(x * k, 2 + (y - 2) * k * 0.42) for x, y in disco(0, 2, 33, 72)[0]]]
    capa(O(1), 11, 5, '#5b3a20', 1.6); capa(O(0.9), 14, 4, '#d9ae72', 1.2)
    for k in (0.7, 0.5, 0.3): hilo(O(k)[0], 17.9, 0.7, '#9a6a34', cerrado=True)
    hilo([(4, 1), (3, -12), (0, -25), (1, -34)], 19, 1.9, '#3f8f4f')
    for x, y, g, k, e in [(1, -30, -58, 1.15, False), (1, -28, 56, 1.3, False), (3, -13, 64, 0.8, False)]:
        capa(mov(P('M0 0 C-9 -5 -9 -17 0 -25 C9 -17 9 -5 0 0 Z'), x, y, k, g), 18, 4.4, '#3fae5f', 1.6)
        hilo(mov([[(0, -2), (0, -21)]], x, y, k, g)[0], 22.2, 0.6, 'oro')


def finDelTunel():
    # la boca del túnel, los rieles y la luz al fondo
    boca = lambda r, b: [[(-r, b)] + arco(0, -6, r, 180, 360, 40) + [(r, b)]]
    capa(boca(48, 46), 0, 8, 'plomo', 2.4)
    for i in range(9):                                                                 # las dovelas
        a = 180 + i * 20 + 1.6
        capa([arco(0, -6, 46, a, a + 16.8, 8) + arco(0, -6, 35.5, a + 16.8, a, 8)], 7, 6, 'acero' if i != 4 else 'oro', 1.6)
    for l in (-1, 1):
        for y in (-3, 14, 31): capa([[(l * 35.5, y), (l * 46, y), (l * 46, y + 14.6), (l * 35.5, y + 14.6)]], 7, 6, 'acero', 1.6)
    capa(boca(34, 46), 8, 2, 'negro', 0.5)
    capa(boca(24, 20), 9, 1.4, '#20160f', 0.4); capa(boca(16, 10), 10, 1.4, '#6b3413', 0.4)
    capa(boca(10.5, 8), 11, 1.6, 'brasa', 0.5); capa([[(x * 0.62, y * 0.62 + 2.6) for x, y in boca(10.5, 8)[0]]], 12.2, 1.6, '#ffe2a6', 0.5)
    for y, w in ((18, 11), (25, 15.5), (33.5, 21), (42.5, 27)): capa([[(-w, y), (w, y), (w * 1.08, y + 3.4), (-w * 1.08, y + 3.4)]], 10, 3, '#6e4526', 0.9)
    for l in (-1, 1): capa([[(l * 3.6, 8), (l * 5.2, 8), (l * 23, 46), (l * 17.5, 46)]], 12, 3.6, 'oro', 0.9)


def todosALaMesa():
    # un plato servido, con sus cubiertos
    capa(P('M-46 -36 L-46 -18 C-46 -12 -43 -10 -41 -9 L-42 42 C-42 45 -36 45 -36 42 L-37 -9 C-35 -10 -32 -12 -32 -18 L-32 -36 L-34.6 -36 L-35.4 -20 L-37.6 -20 L-37.8 -36 L-40.2 -36 L-40.4 -20 L-42.6 -20 L-43.4 -36 Z'), 1, 6, 'acero', 1.4)
    capa(P('M36 -38 C43 -32 46 -18 44 -2 L41.4 4 L42 42 C42 45 36 45 36 42 Z'), 1, 6, 'acero', 1.8)
    capa(disco(0, 2, 32, 96), 0, 6, 'acero', 2); capa(disco(0, 2, 28.6, 96), 4, 5, 'blanco', 1.8)
    capa(anillo(0, 2, 25, 23.6), 8.4, 1.4, 'oro', 0.5)
    capa(disco(0, 2, 19.5, 96), 8, 5, '#c4662a', 2)
    for x, y, r, c in [(-7, -3, 6, '#b98a5a'), (6, 7, 6.6, '#b98a5a'), (8, -6, 4.6, '#d86f26'), (-5, 11, 4.4, '#d86f26')]: bola(x, y, 12, r, r * 0.86, 4.4, c)
    for x, y, g in [(1, 0, 20), (-13, 6, -50), (13, 1, 75)]: capa(mov(P('M0 5 C-4 2 -4 -3 0 -6 C4 -3 4 2 0 5 Z'), x, y, 0.95, g), 14, 2.6, '#2f9a58', 0.9)
    for x, b in ((-10, 0), (0, -4), (10, 0)):                                          # el humo
        hilo([(x + 1.9 * math.sin(t / 5), -30 + b - t / 2) for t in range(0, 33)], 4, 1.5, 'plomo')


def nadieSuelta():
    # un mosquetón, y el cable que pasa por adentro con su nudo
    suave = lambda f, a, b: [(a + (b - a) * i / 24, f(a + (b - a) * i / 24)) for i in range(25)]
    hilo(suave(lambda x: 28 + 4.6 * math.sin((x + 50) / 9.6), -47, 9), 5, 3.7, '#d8742c')
    capa(P('M-14 -48 L10 -48 C22 -48 28 -40 28 -30 L28 22 C28 38 16 47 2 47 C-14 47 -24 38 -24 24 L-24 -34 C-24 -43 -20 -48 -14 -48 Z') + P('M-9 -38 L8 -38 C14.6 -38 18 -34 18 -28 L18 21 C18 31 11 37 2 37 C-8 37 -14 31 -14 22 L-14 -32 C-14 -36 -12 -38 -9 -38 Z'), 6, 10, 'acero', 3.2)
    capa(caja(16.6, -24, 13, 34, 4), 7, 12, 'oro', 3); 
    for y in range(-19, 8, 5): capa(caja(18, y, 10.2, 1.7, 0.7), 18, 1.7, 'cobre', 0.5)
    hilo(suave(lambda x: 28.4 - 3.8 * math.sin((x - 9) / 8.4), 9, 47), 17.5, 3.7, '#d8742c')
    for x in (-6, 1.2, 8.4): hilo([(x + 3.4 * math.cos(math.radians(a)) + (a + 90) / 46, 26 + 9.6 * math.sin(math.radians(a))) for a in range(-90, 91, 9)], 18, 3.3, '#e98a3c')
    remaches([(-19, -24), (-19, 18)], 15.4, 1.9, 'oro')


def deVueltaArriba():
    # el montacargas, que sube, con el hielo todavía colgando
    for x in (-37, 37):
        capa(caja(x - 3, -48, 6, 82, 1.5), 0, 7, 'oscuro', 1.6)
        for y in range(-43, 30, 9): capa(caja(x - 4.6, y, 9.2, 3, 0.9), 5, 4, 'plomo', 0.8)
    capa(caja(-43, -50, 86, 8, 2), 4, 9, 'plomo', 2)
    capa(P('M0 -40 L25 -13 L11.5 -13 L11.5 15 L-11.5 15 L-11.5 -13 L-25 -13 Z'), 5, 10, 'oro', 2.8)
    capa(P('M0 -33 L16.5 -15.5 L8 -15.5 L8 11.5 L-8 11.5 L-8 -15.5 L-16.5 -15.5 Z'), 14, 3, '#1f6a8a', 1)
    for x, l in [(-38, 15), (-29, 9), (-20, 20), (-9, 12), (1, 17), (12, 9), (21, 19), (31, 11), (39, 14)]:
        capa([[(x - 4.4, 31), (x + 4.4, 31), (x + 0.6, 31 + l), (x - 0.6, 31 + l)]], 3, 7, 'hielo', 1.6)
    capa(caja(-46, 17, 92, 17, 2.6), 4, 13, 'acero', 2.8)
    for x in range(-40, 38, 13): capa([[(x + 5, 21), (x + 11, 21), (x + 6, 30), (x, 30)]], 16, 2.4, '#d9a92f', 0.6)


def patasArriba():
    # una mesa patas arriba y una taza en el aire, dentro de una flecha que da la vuelta
    capa(anillo(0, 0, 47, 40.5), 1, 5, 'acero', 1.8)
    for g in (52, 232):
        capa(mov(P('M-7 -52 L10 -44 L-7 -35.5 Z'), 0, 0, 1, g), 5, 5, 'oro', 1.4)
        for k in range(1, 6): capa(mov(caja(-3.2, -46.2, 6.4, 5, 1.2), 0, 0, 1, g - 4 - k * 9), 6, 2.4, 'oro', 0.8)
    # el tablero, apoyado en lo que era el techo, y las patas para arriba
    capa(caja(-31, 17, 62, 10, 2.6), 6, 14, '#8a5a2c', 2.4)
    capa(caja(-26, 11.5, 52, 6, 1.6), 8, 9, 'plomo', 1.6)
    for x in (-24, 17.5):
        capa(caja(x, -14, 6.5, 27, 1.8), 9, 8, 'acero', 1.8)
        capa(caja(x - 1.6, -18.5, 9.7, 5.4, 2), 9, 9.4, 'oscuro', 1.6)
    capa(caja(-17, -3, 34, 4.2, 1.4), 10, 4, 'plomo', 1.1)
    # la taza, que se cayó y derrama
    capa(mov(anillo(8.6, 0, 6.2, 3.4), -1, -21, 1, 152), 14, 4, 'hielo', 1.2)
    capa(mov(P('M-8 -8 L8 -8 L6.4 8 C5.6 10 -5.6 10 -6.4 8 Z'), -1, -21, 1, 152), 13, 8, 'hielo', 2)
    for x, y, r in ((6, -7.5, 2.7), (3.4, -1.2, 2.0), (8.6, 1.6, 1.5)): bola(x, y, 18, r, r * 1.25, r, 'brasa')
    remaches([(-27, 22), (27, 22)], 20, 1.7, 'oro')


def luzEncendida():
    # una baliza, encendida
    for i in range(12):
        if i == 6: continue
        largo = 50 if i % 2 == 0 else 43
        capa(mov([[(-2.6, -28), (2.6, -28), (0.9, -largo), (-0.9, -largo)]], 0, -6, 1, i * 30), 0, 4, 'oro', 1.2)
    capa(disco(0, -6, 26, 12), 0, 6, 'oscuro', 2)
    capa(anillo(0, -6, 26, 21.5), 4, 6, 'acero', 1.8)
    bola(0, -6, 5, 20, 20, 9, 'brasa'); bola(0, -6, 11.4, 10, 10, 4, '#ffd98a')
    for x in (-12, 0, 12): capa(caja(x - 1.5, -26, 3, 40, 1), 13, 3.4, 'plomo', 0.9)
    capa(caja(-23, -32, 46, 7, 2.4), 9, 9, 'acero', 2.4); capa(caja(-23, 13, 46, 7, 2.4), 9, 9, 'acero', 2.4)
    capa(P('M-17 20 L17 20 L26 44 L-26 44 Z'), 4, 11, 'plomo', 2.6)
    capa(caja(-33, 42, 66, 8, 2), 3, 14, 'oscuro', 2.4)
    capa(caja(-10, 26, 20, 9, 2), 14, 3.4, 'negro', 0.8); bola(-4, 30.5, 17, 1.9, 1.9, 1.4, '#7ff0c8'); bola(4, 30.5, 17, 1.9, 1.9, 1.4, 'brasa')


# ---------- más, de un capítulo ----------

def boquete():
    # una plancha del casco, reventada, y dos chapas cruzadas que la aguantan
    n = 22
    borde = [(1 + (24 + [0, 3, -2, 2, -3, 1, 4, -1, 2, -4, 0][i % 11]) * math.cos(i * math.tau / n), 1 + (22 + [2, -2, 3, 0, -3, 2, -1, 3, -2, 1, 0][i % 11]) * math.sin(i * math.tau / n)) for i in range(n)]
    capa(caja(-47, -45, 94, 90, 7), 0, 6, 'negro', 1)
    capa(caja(-47, -45, 94, 90, 7) + [borde], 2, 9, 'plomo', 2.2)
    for x, y, r in [(-9, -6, 1), (4, 8, 0.8), (10, -9, 1.2), (-5, 12, 0.7), (0, -14, 0.8)]: bola(x, y, 6.4, r, r, r * 0.6, 'blanco')
    for i in range(0, n, 2):                                                           # el filo, doblado hacia adentro
        a, b, c = borde[i], borde[(i + 1) % n], borde[(i + 2) % n]
        m = (b[0] * 0.86 + 0.14, b[1] * 0.86 + 0.14)
        capa([[a, b, c, ((c[0] + m[0]) / 2, (c[1] + m[1]) / 2), ((a[0] + m[0]) / 2, (a[1] + m[1]) / 2)]], 8, 4, 'acero', 1.2)
    hilo([(x * 1.07, y * 1.07) for x, y in borde], 11.4, 0.9, 'brasa', cerrado=True)
    for a, b in [((-24, -13), (-40, -24)), ((22, 17), (38, 30)), ((20, -18), (30, -33))]:
        m = ((a[0] + b[0]) / 2 + 2.6, (a[1] + b[1]) / 2 - 2); hilo([a, m, b], 11, 0.8, 'negro')
    for g, z, c in [(34, 13, 'cobre'), (-38, 16, 'acero')]:
        capa(mov(caja(-45, -6.4, 90, 12.8, 1.6), 1, 1, 1, g), z, 4.6, c, 1.5)
        remaches([mov([[(x, y)]], 1, 1, 1, g)[0][0] for x in (-40, 40) for y in (-3, 3)], z + 4.4, 1.5, 'oro')
    remaches([(x, y) for x in (-41.5, 41.5) for y in (-39.5, 39.5)], 11, 2.1, 'acero')


def tierraQuemada():
    # un cantero en llamas, y lo que era trigo
    for x, y, k, g, z in [(-22, 12, 1.0, -8, 0), (22, 12, 1.0, 8, 0), (0, 12, 1.34, 0, 2)]:
        f = P('M0 0 C-15 -4 -19 -17 -11 -28 C-10 -23 -7 -21 -5 -22 C-8 -33 -2 -42 5 -47 C3 -38 8 -34 12 -28 C18 -19 15 -4 0 0 Z')
        capa(mov(f, x, y, k, g), z, 6, '#c2340f', 2.2)
        capa(mov(f, x, y, k * 0.7, g), z + 5, 4, 'brasa', 1.6)
        capa(mov(f, x, y, k * 0.38, g), z + 8, 3, '#ffc24a', 1.2)
    for x, y, g in [(-30, -16, -10), (-11, -27, -3), (11, -24, 6), (30, -15, 12)]:    # las espigas, carbonizadas
        b = (x * 0.92, 14); hilo([b, (x, y)], 13, 1.3, 'negro')
        for h in range(3):
            for lado in (-1, 1): capa(mov(P('M0 0 C5 -3 6 -8 4 -12 C0 -9 -1 -4 0 0 Z'), x + math.sin(math.radians(g)) * h * 5, y - math.cos(math.radians(g)) * h * 5, 0.84, g, lado < 0), 12, 4, 'oscuro', 1.1)
    capa(P('M-47 12 L47 12 L42 44 L-42 44 Z'), 9, 13, 'oscuro', 2.6)
    capa(P('M-44 10 L44 10 L46 16 L-46 16 Z'), 16, 7, '#3a2417', 1.6)
    for x in (-27, 0, 27):
        capa(P('M-9 22 L9 22 L8 37 L-8 37 Z') if x == 0 else mov(P('M-9 22 L9 22 L8 37 L-8 37 Z'), x, 0), 21, 2.4, '#4a2a18', 0.9)
        hilo([(x - 4, 24), (x + 1, 28), (x - 2, 31), (x + 3, 35.5)], 23.6, 0.9, 'brasa')


def licenciaDeConducir():
    # el carné, con la foto, y el volante del carro
    capa(caja(-49, -27, 88, 60, 6), 0, 6, 'acero', 1.8)
    capa(caja(-46, -24, 82, 54, 4), 5, 3, '#1c4f63', 1)
    capa(caja(-46, -24, 82, 10, 3), 7, 2, 'oro', 0.7)
    capa(caja(-18, -33.5, 26, 9, 3) + caja(-12, -30.8, 14, 3.4, 1.6), 3, 6, 'plomo', 1.4)
    capa(caja(-42, -10, 34, 36, 2.4), 7, 3, 'blanco', 0.9); capa(caja(-40, -8, 30, 32, 1.6), 9, 1.6, '#3a5a78', 0.5)
    casco(-25, 9.5, 14, 0.58, GENTE['greta'], cuello=False)
    for y, w in ((-7, 36), (0, 28), (7, 33)): capa(caja(-3, y, w, 2.6, 1.2), 7.6, 1.6, 'blanco', 0.5)
    capa(anillo(27, 24, 23, 17), 12, 7, 'negro', 2.8)
    capa(P('M10 21 L44 21 L44 27 L33 29 L30 41.5 L24 41.5 L21 29 L10 27 Z'), 11, 6, 'plomo', 2)
    capa(disco(27, 25, 6.8, 48), 16, 4, 'oro', 1.6); capa(estrella(27, 25, 4.2, 1.9, 5), 19.4, 1.8, '#7a2320', 0.5)


def coartadaPerfecta():
    # los cuatro registros, en abanico, y un ojo que no vio nada
    for i, (g, c) in enumerate(zip((-33, -11, 11, 33), ('blanco', '#d8cdb0', 'blanco', '#d8cdb0'))):
        E = lambda f: mov(f, 0, 44, 0.92, g)
        capa(E(P('M-15 -89 L9 -89 L15 -83 L15 -30 L-15 -30 Z')), i * 2.4, 4, c, 0.9)
        capa(E(P('M9 -89 L15 -83 L9 -83 Z')), i * 2.4 + 3, 1.8, 'plomo', 0.4)
        for y, w in ((-80, 15), (-74.5, 21), (-69, 21), (-63.5, 12)): capa(E(caja(-11, y, w, 1.7, 0.7)), i * 2.4 + 3.6, 1, 'oscuro', 0.3)
        capa(E(caja(-11, -57, 8, 5, 0.8)), i * 2.4 + 3.6, 1.2, '#8d1f1c', 0.4)
    capa(P('M-43 18 C-30 -3 -14 -9 0 -9 C14 -9 30 -3 43 18 C30 37 14 43 0 43 C-14 43 -30 37 -43 18 Z'), 12, 9, 'oro', 3)
    capa(P('M-35 18 C-25 3 -12 -2 0 -2 C12 -2 25 3 35 18 C25 31 12 36 0 36 C-12 36 -25 31 -35 18 Z'), 19, 4, GENTE['ibarra'], 1.5)
    hilo([(-33, 18)] + [(x, 18 + 11.5 * (1 - (x / 33) ** 2)) for x in range(-29, 30, 4)] + [(33, 18)], 23.6, 1.7, 'negro')
    for x in (-22, -11, 0, 11, 22):
        y = 18 + 11.5 * (1 - (x / 33) ** 2); hilo([(x, y), (x * 1.24, y + 8.6)], 23.4, 1.3, 'negro')


def llevameAMi():
    # la operadora, en el centro del blanco, con el señuelo encima
    for i in range(12):                                                                # los dientes que se cierran
        capa(mov(P('M-7 0 L7 0 L0 15 Z'), 45 * math.cos(math.radians(i * 30)), 45 * math.sin(math.radians(i * 30)), 1, i * 30 + 90), 7, 6, 'acero', 1.8)
    capa(anillo(0, 0, 50, 41), 0, 10, '#6b3f86', 3)
    capa(disco(0, 0, 42, 96), 0, 4, 'negro', 1)
    capa(disco(0, 0, 30, 96), 3, 4, '#a3142c', 1.2); capa(disco(0, 0, 23.5, 96), 6, 3, 'blanco', 1); capa(disco(0, 0, 17, 96), 8, 3, '#a3142c', 1)
    for x, y, r in [(-21, 13, 7), (-13, 20, 8.6), (0, 22.5, 9.4), (13, 20, 8.6), (21, 13, 7), (-24, 3, 4.6), (24, 3, 4.6)]: bola(x, y, 12, r, r * 0.86, r * 0.7, '#9fe04a')
    casco(0, -1, 17, 0.94, GENTE['clara'], cuello=False)
    for x, y, r in [(-19, -19, 3.2), (20, -20, 2.6), (-27, -9, 2), (27, -11, 2.4), (9, -27, 2)]: bola(x, y, 14, r, r, r * 0.8, '#9fe04a')


def yoyo():
    # un yoyó: el que va y viene por el cable es alguien de la tripulación
    pts = [(25 + 16 * math.cos(math.radians(a)) * (1 - a / 1400), -34 + 12 * math.sin(math.radians(a))) for a in range(-200, 181, 12)]
    capa(anillo(-33, -37, 11, 6.4), 3, 6, 'oro', 2)
    hilo([(-26, -30), (-16, -22), (-4, -19), (4, -24)] + pts[2:-3] + [(6, -24), (1, -14)], 5, 1.5, '#d8742c')
    capa(disco(2, 13, 37, 96), 1, 7, 'acero', 3)
    capa(disco(2, 13, 33, 96), 7, 5, '#b8382f', 2)
    capa(anillo(2, 13, 28, 25.4), 11, 2.4, 'oro', 0.9)
    for g in range(5): capa(mov(P('M-3.4 -23.6 C0 -25 2 -25 5 -23 L3 -19 C1 -20 0 -20 -2 -19.6 Z'), 2, 13, 1, g * 72), 11, 2, 'oro', 0.6)
    capa(disco(2, 13, 18, 96), 10, 4, '#3a1512', 1.4)
    casco(2, 12, 18, 0.72, GENTE['nico'], cuello=False)


def mudanza():
    # las ocho cajas, apiladas
    tipos = {'r': ('#c98a1e', P('M0 -5 C4 -2 4 2 0 6 C-4 2 -4 -2 0 -5 Z')), 'b': ('blanco', P('M-1.7 -5 L1.7 -5 L1.7 -1.7 L5 -1.7 L5 1.7 L1.7 1.7 L1.7 5 L-1.7 5 L-1.7 1.7 L-5 1.7 L-5 -1.7 L-1.7 -1.7 Z')),
             'c': ('#1f6a8a', P('M1.6 -6 L-4 1 L-0.6 1 L-1.6 6 L4 -1 L0.6 -1 Z')), 'p': ('plomo', rueda(0, 0, 5.6, 4, 7) + disco(0, 0, 1.9, 20))}
    filas = [(-36, 27, 'rbcp', 0), (-24.4, 4.4, 'cpr', 5), (-12, -18.2, 'b', 3)]
    pone = [(x0 + i * 24, y, t, z) for x0, y, ts, z in filas for i, t in enumerate(ts)]
    for k, (x, y, t, z) in enumerate(pone):
        g = [2, -2, 1, -1, -2, 2, 0, 6][k]
        E = lambda f: mov(f, x, y, 1, g)
        capa(E(caja(-11.4, -11, 22.8, 22, 1.8)), z, 13, 'oscuro', 1.8)
        capa(E(caja(-9.2, -8.8, 18.4, 17.6, 1)), z + 11.6, 3, '#8a5a2c', 1)
        capa(E(caja(-11.4, -2.2, 22.8, 4.4, 0.6)), z + 12.4, 3.2, 'acero', 0.9)
        capa(E(disco(0, 0, 8, 40)), z + 14, 2.6, 'negro' if t == 'b' else 'acero', 0.9)
        capa(E(mov(tipos[t][1], 0, 0, 1.06)), z + 16.2, 2.2, '#1f9a68' if t == 'b' else ('#b8860b' if t == 'r' else tipos[t][0] if t != 'p' else 'oscuro'), 0.6)
    for x, y in [(-48, 38.4), (48, 38.4)]: bola(x * 0.98, y, 2, 2, 2, 2, 'oscuro')
    capa(caja(-50, 38.4, 100, 6.6, 2), 0, 15, 'plomo', 2)


# ---------- más, de toda la campaña ----------

def elQueLasHace():
    # el martillo de la sentencia, sobre la esclusa por la que se fueron dos
    capa(disco(-4, -6, 43, 96), 0, 8, 'plomo', 2.6)
    capa(anillo(-4, -6, 38, 33), 7, 5, '#c98a1e', 1.6)
    for i in range(12): capa(mov([[(-2, -37.6), (2.6, -37.6), (0.6, -33.4), (-4, -33.4)]], -4, -6, 1, i * 30), 11.4, 1.2, 'negro', 0.3)
    capa(disco(-4, -6, 32.6, 96), 7, 2, 'negro', 0.5)
    for x, y, r in [(-24, 4, 0.9), (-14, 14, 0.7), (11, -24, 1), (17, -7, 0.8), (-5, -33, 0.8), (-28, -14, 0.7)]: bola(x, y, 9, r, r, 0.6, 'blanco')
    a_la_deriva(-13, -16, 10, 1.15, -34); a_la_deriva(9, -4, 9, 0.66, 70)
    g = -42; E = lambda f: mov(f, 22, 24, 1, g)
    capa(E(caja(-3.6, 2, 7.2, 42, 2.4)), 13, 7, '#7f532e', 2.4)
    capa(E(caja(-22, -12, 44, 20, 3)), 12, 14, '#9a6a34', 4)
    for x in (-19.5, 13.5): capa(E(caja(x, -13, 6, 22, 1.6)), 12, 16, 'oro', 2.4)
    capa(E(disco(0, -2, 5)), 25, 2.4, 'oro', 0.9)


def delCalabozoAlTimon():
    # el timón, y en el medio la reja que ya no lo sujeta
    for i in range(8):
        E = lambda f: mov(f, 0, 0, 1, i * 45)
        capa(E(P('M-2.6 -36 L2.6 -36 L4 -45 C4 -51 -4 -51 -4 -45 Z')), 3, 8, 'oro' if i == 0 else '#9a6a34', 2.4)
        capa(E(caja(-2.2, -37, 4.4, 20, 1)), 2, 6, '#7f532e', 1.6)
    capa(anillo(0, 0, 38, 28.5), 3, 9, '#9a6a34', 2.8)
    capa(anillo(0, 0, 34.6, 32), 11, 2.6, 'oro', 0.9)
    remaches([(33.4 * math.cos(math.radians(a + 22.5)), 33.4 * math.sin(math.radians(a + 22.5))) for a in range(0, 360, 45)], 13, 1.9, 'acero')
    capa(disco(0, 0, 25, 96), 4, 7, 'oscuro', 2); capa(disco(0, 0, 22, 96), 10, 2, '#0f2b2c', 0.8)
    casco(0, 0, 13, 0.8, GENTE['ibarra'], cuello=False)
    for x, y0, y1 in [(-13.5, -18, 18), (13.5, -18, 18)]: capa(caja(x - 1.8, y0, 3.6, y1 - y0, 1.2), 25, 4, 'acero', 1.3)
    capa([[(-1.8, -22.5), (1.8, -22.5), (2, -13.5), (0.4, -11), (-0.6, -13), (-2, -11.5)]], 25, 4, 'acero', 1)
    capa([[(-1.8, 22.5), (1.8, 22.5), (2, 15), (0.6, 16.6), (-0.6, 13.6), (-2, 15.6)]], 25, 4, 'acero', 1)
    capa(anillo(0, 0, 25, 21.6), 23, 4, 'plomo', 1.4)


def bocaCerrada():
    # un globo de diálogo, con el cierre hasta el final
    g = P('M-36 -40 L36 -40 C44 -40 48 -35 48 -28 L48 13 C48 20 44 25 36 25 L-6 25 L-25 46 L-23 25 L-36 25 C-44 25 -48 20 -48 13 L-48 -28 C-48 -35 -44 -40 -36 -40 Z')
    capa(g, 0, 9, 'oro', 2.8)
    capa(P('M-35 -35 L35 -35 C40.6 -35 43 -32 43 -27 L43 12 C43 17 40.6 20 35 20 L-8 20 L-18 31 L-17.4 20 L-35 20 C-40.6 20 -43 17 -43 12 L-43 -27 C-43 -32 -40.6 -35 -35 -35 Z'), 7.4, 4, '#1b2f52', 1.3)
    capa(caja(-41, -13.5, 82, 12, 2), 10, 3, 'negro', 0.9)
    for i in range(16):                                                                # los dientes del cierre
        x = -38 + i * 4.6
        capa(caja(x - 1.5, -12.4 if i % 2 else -8.4, 3, 5.8, 0.8), 12, 3.4, 'acero', 0.9)
    capa(caja(27, -14, 11, 13, 3), 13, 6.4, 'oro', 2)
    capa(mov(caja(-3.8, 0, 7.6, 21, 3.6) + caja(-1.5, 12.6, 3, 5.4, 1.4), 32.5, -6, 1, -12), 18, 3.6, 'oro', 1.3)
    capa(caja(-41.5, -14, 5, 13, 1.4), 12, 5, 'plomo', 1.4)
    for x in (-15, -1, 13): bola(x, 8.5, 11, 3, 3, 1.8, '#4d6c9c')


def huelgaDeHambre():
    # una lata de raciones que nadie abrió, con cadena y candado
    O = lambda y, rx, ry: [[(rx * math.cos(i * math.tau / 72), y + ry * math.sin(i * math.tau / 72)) for i in range(72)]]
    capa([arco(0, -32, 33, 180, 180, 1) + [(x, 38 + 9.5 * math.sqrt(max(0, 1 - (x / 33) ** 2))) for x in range(-33, 34, 3)] + [(33, -32)]], 1, 12, 'acero', 2.6)
    capa([[(-31, -19)] + [(x, -19 + 8 * math.sqrt(max(0, 1 - (x / 31) ** 2))) for x in range(-30, 31, 3)] + [(31, -19), (31, 31)] + [(x, 31 + 8 * math.sqrt(max(0, 1 - (x / 31) ** 2))) for x in range(30, -31, -3)] + [(-31, 31)]], 11, 3.4, '#a8481f', 1.2)
    capa(O(-34, 33.5, 10.5), 6, 9, 'plomo', 2.2); capa(O(-34, 29, 8), 13, 2.8, 'acero', 1)
    for k in (0.72, 0.44): hilo(O(-34, 29 * k, 8 * k)[0], 15.8, 0.7, 'oscuro', cerrado=True)
    for y in (-22, 42): hilo([(x, y + 9 * math.sqrt(max(0, 1 - (x / 32) ** 2))) for x in range(-32, 33, 2)], 12.6, 1.1, 'plomo')
    for l in (-1, 1):                                                                  # una espiga en la etiqueta
        for h in range(3): capa(mov(P('M0 0 C5 -3 6 -8 4 -12 C0 -9 -1 -4 0 0 Z'), l * 20, 9 - h * 5, 0.66, 0, l < 0), 14, 2, 'oro', 0.7)
    for i in range(13):                                                                # la cadena
        x = -42 + i * 7; y = 13 + 7.5 * math.sqrt(max(0, 1 - (x / 46) ** 2))
        capa(mov(caja(-4.8, -2.9, 9.6, 5.8, 2.9) + caja(-2.6, -1, 5.2, 2, 1), x, y, 1, -x * 0.35), 15 + i % 2 * 1.5, 3, 'oscuro', 1)
    capa(P('M-8 20 L-8 13 C-8 2 8 2 8 13 L8 20 L4.4 20 L4.4 13 C4.4 7 -4.4 7 -4.4 13 L-4.4 20 Z'), 18, 5, 'acero', 1.5)
    capa(caja(-13, 18, 26, 21, 3.4), 17, 9, 'oro', 2.6)
    capa(disco(0, 26, 2.9) + [], 25, 2, 'negro', 0.5); capa(P('M-1.5 27 L1.5 27 L2.4 34 L-2.4 34 Z'), 25, 2, 'negro', 0.4)


def ultimoGrumete():
    # la puerta de la bóveda, abierta apenas, y un solo casco delante
    capa(disco(0, -2, 48, 96), 0, 7, 'oscuro', 2.4)
    capa(anillo(0, -2, 44, 37), 6, 5, 'plomo', 1.8)
    remaches([(40.5 * math.cos(math.radians(a)), -2 + 40.5 * math.sin(math.radians(a))) for a in range(0, 360, 24)], 11, 1.9, 'acero')
    capa(disco(0, -2, 36.5, 96), 6, 2, 'brasa', 0.6)
    for l in (-1, 1):                                                                  # las dos hojas, corridas
        hoja = [[(l * (7 + 29 * 0), -36)] + [(l * (8 + 28 * math.cos(math.radians(a))) if 8 + 28 * math.cos(math.radians(a)) > 8 else l * 8, -2 + 34.5 * math.sin(math.radians(a))) for a in range(-88, 89, 8)] + [(l * 7, 32)]]
        capa(hoja, 8, 9, 'acero', 2.4)
        capa([[(l * 11, -28)] + [(l * (11 + 20 * math.cos(math.radians(a))), -2 + 26 * math.sin(math.radians(a))) for a in range(-88, 89, 8)] + [(l * 11, 24)]], 16, 3, 'plomo', 1.1)
        for y in (-20, -2, 16): capa(caja(13 if l > 0 else -27, y - 2.6, 14, 5.2, 1.4), 18, 4, 'oro', 1.3)
    capa(P('M-7 -36 L7 -36 L17 47 L-17 47 Z'), 9, 1.6, '#ffb25a', 0.5)
    capa(P('M-26 40 L26 40 L31 50 L-31 50 Z'), 8, 11, 'oscuro', 2.4)
    casco(0, 15, 24, 0.94, GENTE['nico'])


def listaCompleta():
    # la lista de a bordo, con los trece
    capa(caja(-35, -42, 70, 92, 5), 0, 7, '#7f532e', 2.4)
    capa(caja(-31, -35, 62, 81, 2), 6, 3, 'blanco', 0.9)
    capa(P('M-18 -46 L-10 -46 C-9 -53 9 -53 10 -46 L18 -46 L20 -34 L-20 -34 Z') + disco(0, -46.4, 2.4, 24), 7, 8, 'oro', 2.2)
    quienes = ['ibarra', 'quiroga', 'noemi', 'greta', 'maidana', 'clara', 'nico', 'dante', 'robles', 'vera', 'duarte', 'amparo', 'lucio']
    k = 0
    for fila, n in enumerate((3, 2, 3, 2, 3)):
        for i in range(n):
            x, y = (i - (n - 1) / 2) * 19.4, -22 + fila * 15.2
            casco(x, y, 13, 0.37, GENTE[quienes[k]], cuello=False); k += 1
    g = 24; E = lambda f: mov(f, 36, 22, 1, g)                                         # el lápiz
    capa(E(caja(-3.6, -36, 7.2, 50, 1)), 14, 7, '#d9a92f', 2); capa(E(P('M-3.6 14 L3.6 14 L0 25 Z')), 14, 6, '#e8cfa0', 1.6)
    capa(E(P('M-1.3 21 L1.3 21 L0 25.6 Z')), 16, 4, 'negro', 0.6); capa(E(caja(-3.8, -42, 7.6, 7, 2)), 13.6, 8, '#b8382f', 2)


INSIGNIAS = {f.__name__: f for f in (popaCerrada, buenosDias, adiosAlArbol, finDelTunel, todosALaMesa, nadieSuelta, deVueltaArriba, patasArriba, luzEncendida,
    boquete, tierraQuemada, licenciaDeConducir, coartadaPerfecta, llevameAMi, yoyo, mudanza, elQueLasHace, delCalabozoAlTimon, bocaCerrada, huelgaDeHambre, ultimoGrumete, listaCompleta,
    cosechaCompleta, unSoloChoque, bajoElArbol, niUnaColumna, elAprendiz, piesDePlomo, noMolestar, cargaViva, todosArriba, cincoBajoCero, menteFria, nemesis, hermanos, capitanDeNadie, nadieLoSigue, nuevoOficio)}
VISTA = {'coartadaPerfecta': 117, 'elQueLasHace': 120, 'luzEncendida': 116, 'mudanza': 112, 'huelgaDeHambre': 110, 'listaCompleta': 112,
    'nuevoOficio': 122, 'todosArriba': 110, 'cincoBajoCero': 112, 'cosechaCompleta': 112, 'unSoloChoque': 106, 'menteFria': 106, 'nemesis': 108, 'bajoElArbol': 118, 'niUnaColumna': 106, 'elAprendiz': 108, 'piesDePlomo': 106, 'noMolestar': 124, 'cargaViva': 108, 'hermanos': 106, 'capitanDeNadie': 112, 'nadieLoSigue': 120}      # cuánto entra en la imagen


CENTRO = {'noMolestar': 7, 'luzEncendida': -3, 'elQueLasHace': 2, 'coartadaPerfecta': -3, 'cosechaCompleta': -3, 'bajoElArbol': -4, 'nadieLoSigue': 1, 'capitanDeNadie': 2}


# ---------- la luz y la cámara ----------

def estudio(ancho, alto=None):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear()
    e = bpy.context.scene
    e.render.engine = 'CYCLES'; e.cycles.device = 'CPU'
    e.cycles.samples = 24 if BORRADOR else 96
    e.cycles.use_denoising = True
    e.render.film_transparent = True
    e.view_settings.view_transform = 'AgX'; e.view_settings.look = 'AgX - Medium High Contrast'
    e.render.image_settings.file_format = 'PNG'; e.render.image_settings.color_mode = 'RGBA'
    w = bpy.data.worlds.new('w'); e.world = w; w.use_nodes = True
    nt = w.node_tree; fondo = nt.nodes['Background']
    co = nt.nodes.new('ShaderNodeTexCoord'); sep = nt.nodes.new('ShaderNodeSeparateXYZ'); rampa = nt.nodes.new('ShaderNodeValToRGB')
    suma = nt.nodes.new('ShaderNodeMath'); suma.operation = 'MULTIPLY_ADD'; suma.inputs[1].default_value = 0.5; suma.inputs[2].default_value = 0.5
    nt.links.new(co.outputs['Generated'], sep.inputs[0]); nt.links.new(sep.outputs['Y'], suma.inputs[0]); nt.links.new(suma.outputs[0], rampa.inputs[0]); nt.links.new(rampa.outputs[0], fondo.inputs[0])
    for p, c in zip([0.0, 0.42, 0.5, 0.62, 1.0], [(0.01, 0.014, 0.03), (0.05, 0.06, 0.1), (0.26, 0.29, 0.36), (0.55, 0.6, 0.68), (0.9, 0.95, 1.0)]):
        el = rampa.color_ramp.elements.new(p) if p not in (0.0, 1.0) else rampa.color_ramp.elements[0 if p == 0.0 else -1]
        el.color = (*c, 1)
    fondo.inputs[1].default_value = 0.75
    def luz(x, y, z, lado, w, color):
        l = bpy.data.lights.new('l', 'AREA'); l.energy = w; l.size = lado; l.color = color
        o = bpy.data.objects.new('l', l); o.location = (x, y, z)
        o.rotation_euler = (Vector((0, 0, 0)) - Vector((x, y, z))).to_track_quat('-Z', 'Y').to_euler()
        bpy.context.collection.objects.link(o)
    luz(-2.6, 3.0, 3.6, 1.6, 150, (1, 0.96, 0.9))
    luz(3.4, -1.2, 2.4, 1.2, 42, (0.62, 0.78, 1))
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = ancho * ESCALA
    o = bpy.data.objects.new('c', cam); o.location = (0, 0, 8); bpy.context.collection.objects.link(o); e.camera = o
    return e


def hueco(im):
    """La forma vacía: negra, con la sombra del borde adentro y un filo de luz abajo."""
    a = im.getchannel('A').point(lambda v: 255 if v > 96 else v * 2)
    lado = im.width; k = lado / 640
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    filo = ImageChops.offset(a, 0, round(3 * k)).filter(ImageFilter.GaussianBlur(1.2 * k))
    out.paste((150, 170, 196, 255), (0, 0), filo.point(lambda v: int(v * 0.42)))
    out.paste((4, 6, 10, 255), (0, 0), a)
    adentro = ImageChops.subtract(a, ImageChops.offset(a, round(-2 * k), round(-7 * k)).filter(ImageFilter.GaussianBlur(7 * k)))
    out.paste((34, 41, 54, 255), (0, 0), ImageChops.multiply(a, adentro).point(lambda v: int(v * 0.5)))
    return out


RECETA = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.9\nmipmaps/generate=true\n'

def guardar(im, nombre, calidad):
    destino = TMP if BORRADOR else SALIDA
    destino.mkdir(parents=True, exist_ok=True)
    im.save(destino / f'{nombre}.webp', quality=calidad, method=6)
    receta = destino / f'{nombre}.webp.import'
    if not BORRADOR and not receta.exists(): receta.write_text(RECETA)


def sacar(nombre):
    e = estudio(VISTA.get(nombre, 108))
    e.render.resolution_x = e.render.resolution_y = LADO
    INSIGNIAS[nombre]()
    e.camera.location.y = CENTRO.get(nombre, 0) * -ESCALA
    TMP.mkdir(parents=True, exist_ok=True)
    e.render.filepath = str(TMP / f'{nombre}.png')
    bpy.ops.render.render(write_still=True)
    im = Image.open(TMP / f'{nombre}.png').convert('RGBA')
    guardar(im, nombre, 92)
    guardar(hueco(im), f'{nombre}_falta', 90)
    print(nombre, 'listo', flush=True)


if __name__ == '__main__':
    pedidas = [a for a in sys.argv[1:] if not a.startswith('--')]
    for n in pedidas or INSIGNIAS: sacar(n)
