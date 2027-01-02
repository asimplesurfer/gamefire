"""Lo que va atornillado a la nave que gira («La sacudida»): las agarraderas, las manivelas y las
compuertas de los pozos, el timón, los muebles de las cinco salas, la carga suelta y la costra donde
se prenden los bichos del casco.

Al revés que las demás tallas, acá no se hornea ninguna textura: la nave gira y la luz cambia de
lado, así que cada modelo sale con sus materiales de color liso y la sombra de los huecos guardada
en el color de los vértices. Escribe los .glb directamente en godot/art/sacudida/.

Las medidas van en décimas de casilla, con el piso (o la pared, o el techo) en y = 0; al exportar
se achican a 1 unidad = 1 casilla. Miran hacia +z, y los muebles que ocupan más de una casilla se
extienden hacia +x desde el centro de la primera. Nada va suelto: todo tiene su perno o su correa.

El amarillo es solo de las agarraderas, y el rojo, de lo que mueve una compuerta.

    python3 tools/tallas/sacudida.py                  # todos
    python3 tools/tallas/sacudida.py <modelo> [<modelo>…]
    python3 tools/tallas/sacudida.py --lista
"""
import contextlib
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import Taller, color  # noqa: E402  (carga Blender)
import bpy  # noqa: E402
import bmesh  # noqa: E402
from mathutils import Matrix, Vector, noise  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

TAU = math.tau
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SALIDA = os.path.join(RAIZ, 'godot', 'art', 'sacudida')


def M(c, rugoso=0.55, metal=0.0, emite=None, fuerza=0.0):
    return dict(color=c, rugoso=rugoso, metal=metal, emite=emite, fuerza=fuerza)


# El juego no tiene cielo que reflejar: con mucho metal todo saldría negro.
PINTURAS = {
    'acero': M('#7f8b98', 0.5, 0.2), 'aceroClaro': M('#b2bcc6', 0.42, 0.2), 'grafito': M('#424b57', 0.6, 0.12), 'oscuro': M('#2a3038', 0.7, 0.08),
    'goma': M('#1e2126', 0.85), 'crema': M('#c2c6c4', 0.6), 'pintura': M('#5d6e7f', 0.55, 0.1),
    'ambar': M('#e8b23a', 0.6), 'ambarGris': M('#8f7740', 0.7), 'ambarSucio': M('#6f6142', 0.95), 'tiznado': M('#4b5159', 0.75, 0.1),
    'crudo': M('#8f8c87', 0.55, 0.2), 'soldadura': M('#5f5049', 0.55, 0.25), 'recocido': M('#4d4c55', 0.5, 0.2),
    'rojo': M('#b2483a', 0.5), 'rojoGris': M('#8a4a42', 0.65),
    'tela': M('#4b6178', 0.95), 'telaClara': M('#8f9dab', 0.95), 'sabana': M('#b9c1c6', 0.95), 'acolchado': M('#39424e', 0.9),
    'lona': M('#5c6355', 0.95), 'correa': M('#83857f', 0.95), 'cobre': M('#76604f', 0.5, 0.2), 'madera': M('#75624f', 0.8),
    'verde': M('#566d63', 0.55, 0.08), 'azul': M('#415a72', 0.5, 0.08),
    'vidrio': M('#22343f', 0.15, 0.1), 'pantalla': M('#0b2231', 0.3, 0, '#1d5f86', 0.55), 'trazo': M('#6fb2d0', 0.4, 0, '#7cc4e6', 0.55), 'luz': M('#7d8c9b', 0.4, 0, '#c6dcf2', 0.8),
    'costra': M('#2b2138', 0.7), 'quitina': M('#3f2f4f', 0.5), 'veta': M('#432040', 0.75),
}


class Astillero(Taller):
    """El taller, pero guardando las piezas ya biseladas y con sus normales: el final las junta en
    una sola malla por objeto (el cuerpo y, si hay, lo que el juego mueve)."""

    def __init__(self):
        super().__init__(PINTURAS)
        self.grupos = {}
        self.sitio = {}
        self.actual = 'cuerpo'

    def mat(self, nombre):
        if nombre in self.mats:
            return self.mats[nombre]
        d = PINTURAS[nombre]
        m = bpy.data.materials.new(nombre)
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
        b.inputs['Base Color'].default_value = color(d['color'])
        b.inputs['Roughness'].default_value = d['rugoso']
        b.inputs['Metallic'].default_value = d['metal']
        if d['emite']:
            b.inputs['Emission Color'].default_value = color(d['emite'])
            b.inputs['Emission Strength'].default_value = d['fuerza']
        m.use_backface_culling = True
        self.mats[nombre] = m
        return m

    def movil(self, nombre, sitio, cabeceo=0):
        """Desde acá, lo que se talla va en otro objeto, con el origen en `sitio`."""
        self.actual = nombre
        self.sitio[nombre] = (sitio, cabeceo)

    def obj(self, bm, mat, bisel=0.0, angulo=30, filo=50, abierta=False, pasos=1, ref=None, **_):
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        if not abierta:
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.normal_update()
        if ref is not None:
            r = self.P(ref)
            if sum(f.normal.dot(f.calc_center_median() - r) * f.calc_area() for f in bm.faces) < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces)
        if bisel:
            cantos = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(angulo)]
            bmesh.ops.bevel(bm, geom=cantos, offset=bisel, offset_type='OFFSET', segments=pasos, profile=0.5, affect='EDGES', clamp_overlap=True)
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-3)
        bm.normal_update()
        bm.verts.index_update()
        # las normales: en cada vértice manda la cara grande, y los filos vivos la cortan
        normales = {}
        for v in bm.verts:
            quedan = set(v.link_faces)
            while quedan:
                isla, pila = set(), [quedan.pop()]
                while pila:
                    f = pila.pop()
                    isla.add(f)
                    for e in f.edges:
                        if v in e.verts and len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(filo):
                            for g in e.link_faces:
                                if g in quedan:
                                    quedan.discard(g)
                                    pila.append(g)
                n = sum((f.normal * f.calc_area() for f in isla), Vector())
                n = n.normalized() if n.length > 1e-9 else v.normal.copy()
                for f in isla:
                    normales[(f, v)] = n
        caras = [([v.index for v in f.verts], [normales[(f, v)] for v in f.verts]) for f in bm.faces if f.calc_area() > 1e-7]
        self.grupos.setdefault(self.actual, []).append(([v.co.copy() for v in bm.verts], caras, mat, abierta))
        bm.free()

    # ---------- el final ----------

    def juntar(self, nombre, piso=True, alcance=5.0, fondo=0.42, rayos=40):
        """Una sola malla: saca las caras que quedaron enteras adentro de otra pieza y guarda en cada
        vértice cuánto cielo ve."""
        partes = self.grupos[nombre]
        V, C = [], []
        for vs, caras, mat, abierta in partes:
            o = len(V)
            V += vs
            C += [([o + i for i in idx], ns, mat, abierta) for idx, ns in caras]
        arbol = BVHTree.FromPolygons(V, [c[0] for c in C], all_triangles=False, epsilon=0.0)
        solido = BVHTree.FromPolygons(V, [c[0] for c in C if not c[3]], all_triangles=False, epsilon=0.0)
        rumbo = Vector((0.137, 0.291, 0.947)).normalized()

        def adentro(p):
            dentro = 0
            for s in (1, -1):                       # dos rayos opuestos: tienen que coincidir
                cuenta, q = 0, p.copy()
                for _ in range(60):
                    lugar, n, _i, _d = solido.ray_cast(q, rumbo * s)
                    if lugar is None:
                        break
                    cuenta += 1 if n.dot(rumbo * s) > 0 else -1
                    q = lugar + rumbo * s * 1e-3
                dentro += cuenta > 0
            return dentro == 2

        def tapada(c):
            ps = [V[i] for i in c[0]]
            n = (ps[1] - ps[0]).cross(ps[-1] - ps[0])
            n = sum(c[1], Vector()).normalized() if n.length < 1e-9 else n.normalized()
            medio = sum(ps, Vector()) / len(ps)
            pasos = 1 + int(max((p - medio).length for p in ps) / 0.7)
            for q in [medio] + [a.lerp(b, j / pasos).lerp(medio, max(0.04, i / pasos)) for i in range(pasos) for a, b in zip(ps, ps[1:] + ps[:1]) for j in range(pasos)]:
                if not adentro(q + n * 0.012):
                    return False
            return True

        C = [c for c in C if c[3] or not tapada(c)]
        r = random.Random(7)
        cielo = []
        for i in range(rayos):                      # un hemisferio parejo, cargado hacia la normal
            a, z = i * 2.39996 + r.random() * 0.2, math.sqrt(1 - (i + 0.5) / rayos)
            s = math.sqrt(1 - z * z)
            cielo.append((math.cos(a) * s, math.sin(a) * s, z))
        memoria, minimo = {}, {}

        def cuanto(p, n):
            if piso and p.z < 0.05 and n.z < -0.9:  # el revés, contra la chapa: se ve si el juego esconde esa cara de la sala
                return 0.6
            p = p + n * 0.06
            if adentro(p):
                return 0.35
            u = n.orthogonal().normalized()
            w = n.cross(u)
            tapa = 0.0
            for x, y, z in cielo:
                d = u * x + w * y + n * z
                lugar, _n, _i, dist = arbol.ray_cast(p, d, alcance)
                if piso and d.z < -1e-3:
                    hasta = max(0.0, p.z) / -d.z
                    if hasta < alcance and (lugar is None or hasta < dist):
                        lugar, dist = p, hasta
                if lugar is not None:
                    tapa += 1 - dist / alcance
            return 1 - tapa / rayos

        def clave(i, n):
            return i, round(n.x, 2), round(n.y, 2), round(n.z, 2)

        # una cara grande con las puntas metidas abajo de otra pieza no puede quedar negra entera:
        # el medio, que sí ve el cielo, le pone un mínimo a las puntas
        for idx, ns, _m, _a in C:
            ps = [V[i] for i in idx]
            medio = sum(ps, Vector()) / len(ps)
            if sum(((a - medio).cross(b - medio)).length for a, b in zip(ps, ps[1:] + ps[:1])) / 2 > 1.5:
                n = sum(ns, Vector()).normalized()
                v = 0.8 * sum(cuanto(q, n) for q in [medio] + [p.lerp(medio, 0.5) for p in ps]) / (len(ps) + 1)
                for i, n in zip(idx, ns):
                    minimo[clave(i, n)] = max(v, minimo.get(clave(i, n), 0))

        def luz(i, n):
            k = clave(i, n)
            if k not in memoria:
                memoria[k] = max(cuanto(V[i], n), minimo.get(k, 0))
            return fondo + (1 - fondo) * min(1.0, memoria[k] * 1.12)

        usados = sorted({i for c in C for i in c[0]})
        nuevo = {v: i for i, v in enumerate(usados)}
        me = bpy.data.meshes.new(nombre)
        me.from_pydata([V[i] * 0.1 for i in usados], [], [[nuevo[i] for i in c[0]] for c in C])
        mats = list(dict.fromkeys(c[2] for c in C))
        for m in mats:
            me.materials.append(self.mat(m))
        me.polygons.foreach_set('material_index', [mats.index(c[2]) for c in C])
        me.polygons.foreach_set('use_smooth', [True] * len(C))
        brilla = {m for m in mats if PINTURAS[m]['emite']}
        col = me.color_attributes.new('sombra', 'FLOAT_COLOR', 'CORNER')
        k = 0
        for c in C:
            for i, n in zip(c[0], c[1]):
                v = 1.0 if c[2] in brilla else luz(i, n)
                col.data[k].color = (v, v, v, 1)
                k += 1
        me.normals_split_custom_set([tuple(n) for c in C for n in c[1]])
        me.update()
        ob = bpy.data.objects.new(nombre, me)
        self.sc.collection.objects.link(ob)
        if nombre in self.sitio:
            (x, y, z), cab = self.sitio[nombre]
            ob.location = (x * 0.1, -z * 0.1, y * 0.1)
            ob.rotation_euler = (math.radians(cab), 0, 0)
        return sum(len(c[0]) - 2 for c in C), mats, [ob.matrix_basis @ v.co for v in me.vertices]

    def guardar(self, modelo, piso=True):
        tri, mats, pts = 0, [], []
        bpy.context.view_layer.update()
        for g in self.grupos:
            a, b, c = self.juntar(g, piso and g == 'cuerpo')
            tri, mats, pts = tri + a, mats + [m for m in b if m not in mats], pts + c
        os.makedirs(SALIDA, exist_ok=True)
        ruta = os.path.join(SALIDA, modelo + '.glb')
        bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', export_yup=True, export_normals=True, export_tangents=False, export_texcoords=False, export_materials='EXPORT', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_animations=False, export_skins=False, export_morph=False, export_cameras=False, export_lights=False)
        lim = [(min(v), max(v)) for v in ((p.x for p in pts), (p.z for p in pts), (-p.y for p in pts)) for v in [list(v)]]
        print('sacudida: %-17s %5d tri  x %.2f…%.2f  y %.2f…%.2f  z %.2f…%.2f  %d KB  [%s] {%s}' % ((modelo, tri) + sum(lim, ()) + (os.path.getsize(ruta) // 1024, ' '.join(self.grupos), ' '.join(mats))), flush=True)


# ---------- con qué se arma ----------

def caja(t, x0, y0, z0, x1, y1, z1, mat, b=0.12, **o):
    t.bloque([(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], mat, bisel=b, **o)


def taco(t, pts, mat, b=0.12, **o):
    t.bloque(pts, mat, bisel=b, **o)


@contextlib.contextmanager
def hacia(t, lugar, eje):
    """Talla con el origen en `lugar` y el eje y apuntando a `eje`."""
    t.pila.append(t.pila[-1] @ Matrix.Translation(lugar) @ Vector((0, 1, 0)).rotation_difference(Vector(eje)).to_matrix().to_4x4())
    try:
        yield
    finally:
        t.pila.pop()


def chapa(t, poly, y0, y1, mat, b=0.08):
    """Una chapa acostada: el contorno (x, z), de y0 a y1."""
    taco(t, [(x, y, z) for x, z in poly for y in (y0, y1)], mat, b)


def ochava(x, z, c, cx=0, cz=0):
    """Un rectángulo con las esquinas cortadas."""
    return [(cx + sx * a, cz + sz * b) for sx in (-1, 1) for sz in (-1, 1) for a, b in ((x - c, z), (x, z - c))]


def perfil_x(t, poly, x0, x1, mat, b=0.12, **o):
    """Un perfil (z, y) de cualquier forma, corrido a lo largo de x."""
    bm = bmesh.new()
    A, B = ([bm.verts.new(t.P((x, y, z))) for z, y in poly] for x in (x0, x1))
    bm.faces.new(A)
    bm.faces.new(B[::-1])
    for i in range(len(poly)):
        j = (i + 1) % len(poly)
        bm.faces.new((A[i], B[i], B[j], A[j]))
    t.obj(bm, mat, bisel=b, **o)


def curva(pts, n=4, cerrada=False):
    """Una curva suave que pasa por los puntos."""
    P = [Vector(p) for p in pts]
    m = len(P)
    at = (lambda i: P[i % m]) if cerrada else (lambda i: P[max(0, min(m - 1, i))])
    out = []
    for i in range(m if cerrada else m - 1):
        a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
        for k in range(n):
            u = k / n
            out.append(0.5 * ((2 * b) + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return out if cerrada else out + [P[-1]]


def codos(pts, radio, n=4):
    """Una línea quebrada con las esquinas dobladas en arco, como un caño de verdad."""
    P = [Vector(p) for p in pts]
    out = [P[0]]
    for a, b, c in zip(P, P[1:], P[2:]):
        u, v = (a - b).normalized(), (c - b).normalized()
        medio = math.acos(max(-1, min(1, u.dot(v)))) / 2
        d = radio / math.tan(medio)
        centro = b + (u + v).normalized() * (radio / math.sin(medio))
        p, q = b + u * d - centro, b + v * d - centro
        for k in range(n + 1):
            out.append(centro + p.slerp(q, k / n) * radio)     # slerp devuelve un vector de largo 1
    return out + [P[-1]]


def _rumbo(C, k, cerrado=False):
    """Hacia dónde va un camino en su punto k: en una esquina, la bisectriz."""
    m = len(C)
    v = Vector()
    if k > 0 or cerrado:
        v += (C[k] - C[k - 1]).normalized()
    if k < m - 1 or cerrado:
        v += (C[(k + 1) % m] - C[k]).normalized()
    return v.normalized()


def tubo(t, camino, r, mat, n=8, tapas=True, cerrado=False, chaflan=0.0, **o):
    """Un caño que sigue un camino. El radio puede ser un número, uno por punto, o r(k, i)."""
    C = [Vector(p) for p in camino]
    if chaflan and not cerrado:                     # las puntas, apenas matadas
        C = [C[0], C[0].lerp(C[1], min(0.45, chaflan / (C[1] - C[0]).length))] + C[1:-1] + [C[-1].lerp(C[-2], min(0.45, chaflan / (C[-1] - C[-2]).length)), C[-1]]
    m = len(C)
    radio = r if callable(r) else (lambda k, i: r[k] if isinstance(r, (list, tuple)) else r)
    punta = lambda k: chaflan if chaflan and not cerrado and k in (0, m - 1) else 0.0
    tang = [_rumbo(C, k, cerrado) for k in range(m)]
    u = tang[0].cross(Vector((0.31, 0.22, 0.93)))
    u = (u if u.length > 0.1 else tang[0].orthogonal()).normalized()
    anillos = []
    for k in range(m):
        u = (u - tang[k] * u.dot(tang[k])).normalized()
        v = tang[k].cross(u)
        ancho = 1.0
        if 0 < k < m - 1 or cerrado:                # en la esquina, el corte al sesgo no adelgaza el caño
            e = (C[(k + 1) % m] - C[k]).normalized()
            ancho = 1 / max(0.5, e.dot(tang[k]))
            lado = (C[(k + 1) % m] - C[k]).normalized() - (C[k] - C[k - 1]).normalized()
            lado = lado.normalized() if lado.length > 1e-4 else None
        else:
            lado = None
        fila = []
        for i in range(n):
            d = u * math.cos(i / n * TAU) + v * math.sin(i / n * TAU)
            d = d * (radio(k, i) - punta(k))
            if lado is not None:
                d = d + lado * d.dot(lado) * (ancho - 1)
            fila.append(tuple(C[k] + d))
        anillos.append(fila)
    if cerrado:                                     # que el último anillo enganche con el primero, girado lo que haga falta
        dist = lambda g: sum((Vector(anillos[-1][i]) - Vector(anillos[0][(i + g) % n])).length for i in range(n))
        g = min(range(n), key=dist)
        anillos.append([anillos[0][(i + g) % n] for i in range(n)])
    t.tramo(anillos, mat, tapas=tapas and not cerrado, **o)


def barra(t, a, b, r, mat, n=8, chaflan=0.0, **o):
    tubo(t, [a, b], r, mat, n=n, chaflan=chaflan, **o)


def aro(t, c, radio, r, mat, n=24, m=8, eje='y', **o):
    """Un aro (un toro) alrededor de un eje."""
    f = {'y': lambda s, q: (s, 0, q), 'z': lambda s, q: (s, q, 0), 'x': lambda s, q: (0, s, q)}[eje]
    tubo(t, [Vector(c) + Vector(f(math.sin(i / n * TAU) * radio, math.cos(i / n * TAU) * radio)) for i in range(n)], r, mat, n=m, cerrado=True, **o)


def correa(t, camino, lado, ancho, grosor, mat):
    """Una cinta plana: el ancho va siempre en la dirección `lado`."""
    C, L = [Vector(p) for p in camino], Vector(lado).normalized()
    filas = []
    for k, p in enumerate(C):
        tg = _rumbo(C, k, (C[0] - C[-1]).length < 1e-6 and 0 < k < len(C) - 1)
        l = (L - tg * L.dot(tg)).normalized()
        n = tg.cross(l)
        filas.append([tuple(p + l * (sl * ancho / 2) + n * (sn * grosor / 2)) for sl, sn in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    t.tramo(filas, mat, filo=40)


def perno(t, x, y, z, r=0.24, h=0.2, mat='aceroClaro', giro=0.0, fino=False):
    with t.con(mover=(x, y, z), girar=(0, giro, 0)):
        t.torno(([(r, -0.06), (r, h * 0.65), (r * 0.78, h), (0, h)] if fino else [(r, -0.06), (r, h), (0, h)]), 6, mat, filo=40)


def pernos(t, lugares, y, **o):
    for i, (x, z) in enumerate(lugares):
        perno(t, x, y, z, giro=(i * 37) % 60, **o)


def escuadra(t, x, z, giro=0, ancho=1.5, mat='grafito'):
    """La pata que atornilla un mueble al piso: una lengüeta con su perno. Sale hacia +z."""
    with t.con(mover=(x, 0, z), girar=(0, giro, 0)):
        taco(t, [(sx * ancho / 2, y, 0) for sx in (-1, 1) for y in (0, 0.9)] + [(sx * ancho / 2, y, 0.25) for sx in (-1, 1) for y in (0, 0.9)], mat, 0.06)
        caja(t, -ancho / 2, 0, -0.2, ancho / 2, 0.24, 1.0, mat, 0.06)
        perno(t, 0, 0.24, 0.58, 0.27, 0.2)


def franjas(t, x0, x1, z0, z1, y, paso, mat, sesgo=None, alto=0.035):
    """Rayas de seguridad, al sesgo, apenas más altas que la chapa."""
    s = (z1 - z0) if sesgo is None else sesgo
    n = int((x1 - x0 - abs(s)) / paso)
    o = (x1 - x0 - abs(s) - (n - 0.5) * paso) / 2
    for i in range(n):
        x = x0 + o + i * paso + max(0, -s)
        chapa(t, [(x, z1), (x + paso / 2, z1), (x + s, z0), (x + s + paso / 2, z0)], y - 0.05, y + alto, mat, 0)


def manija(t, x, y, z, largo, mat='aceroClaro', sale=0.42, r=0.13):
    """Un tirador de cajón, sobre una cara que mira a +z."""
    tubo(t, codos([(x - largo / 2, y, z - 0.1), (x - largo / 2, y, z + sale), (x + largo / 2, y, z + sale), (x + largo / 2, y, z - 0.1)], 0.18, 1), r, mat, n=6, tapas=False)


# ---------- las agarraderas ----------

ALTO_PUNO = 2.58


def puno(t, x0, x1, n=6, mat='ambar'):
    """El puño de goma: acanalado, con un tope negro en cada punta. A lo largo de x."""
    with t.con(mover=(0, ALTO_PUNO, 0), girar=(0, 0, -90)):
        paso = (x1 - x0) / n
        perfil = [(0.5, x0)]
        for i in range(n):
            a, b = x0 + i * paso, x0 + (i + 1) * paso
            perfil += [(0.58, a + 0.05), (0.75, a + 0.14), (0.75, b - 0.14), (0.58, b - 0.05)]
        t.torno(perfil + [(0.5, x1)], 12, mat, filo=60)
        for s, x in ((-1, x0), (1, x1)):
            t.torno([(0.44, x + s * 0.28), (0.76, x + s * 0.28), (0.86, x + s * 0.18), (0.86, x - s * 0.02), (0.76, x - s * 0.1), (0.5, x - s * 0.1)], 12, 'goma')


def brida(t, x, z=0, libres=(), y=0.28):
    with t.con(mover=(x, y, z)):
        t.torno([(1.24, -0.06), (1.24, 0.26), (1.1, 0.4), (0.72, 0.4), (0.68, 0.86), (0.58, 0.98), (0.4, 0.98)], 14, 'acero')
        for i in range(4):
            if i not in libres:
                g = math.radians(45 + i * 90)
                perno(t, math.cos(g) * 0.94, 0.38, math.sin(g) * 0.94, 0.25, 0.26, fino=True, giro=i * 13)


def agarradera(t):
    """La barra de la que se cuelga la gente cuando la nave gira."""
    chapa(t, ochava(4.75, 1.72, 0.55), 0, 0.28, 'grafito', 0.1)
    for z0, z1 in ((1.3, 1.62), (-1.62, -1.3)):
        franjas(t, -4.1, 4.1, z0, z1, 0.28, 0.72, 'ambarGris')
    for x in (-3.1, 3.1):
        brida(t, x)
    tubo(t, codos([(-3.1, 0.5, 0), (-3.1, ALTO_PUNO, 0), (3.1, ALTO_PUNO, 0), (3.1, 0.5, 0)], 0.8, 4), 0.47, 'aceroClaro', n=12, tapas=False)
    puno(t, -2.05, 2.05)


def a_lo_largo(camino, desde, hasta, n):
    """n + 1 puntos parejos del camino, entre dos largos medidos desde el principio."""
    largos = [0.0]
    for a, b in zip(camino, camino[1:]):
        largos.append(largos[-1] + (b - a).length)
    out = []
    for i in range(n + 1):
        s = desde + (hasta - desde) * i / n
        k = next((k for k in range(1, len(largos)) if largos[k] >= s), len(largos) - 1)
        out.append(camino[k - 1].lerp(camino[k], (s - largos[k - 1]) / (largos[k] - largos[k - 1])))
    return out


def agarradera_rota(t):
    """La misma, arrancada a mordiscos: la brida de la derecha quedó colgando de la barra."""
    chapa(t, [(-4.75, -1.17), (-4.2, -1.72), (4.2, -1.72), (4.75, -1.17), (4.75, 0.3), (3.6, 1.72), (-4.2, 1.72), (-4.75, 1.17)], 0, 0.28, 'tiznado', 0.1)
    taco(t, [(4.75, 0.02, 0.25), (3.55, 0.02, 1.72), (4.75, 0.28, 0.25), (3.55, 0.28, 1.72), (4.95, 0.95, 1.4), (4.5, 0.95, 1.9), (5.0, 1.12, 1.32), (4.45, 1.12, 1.9)], 'tiznado', 0.05)   # la punta levantada
    franjas(t, -4.1, 0.6, 1.3, 1.62, 0.28, 0.72, 'ambarSucio')
    franjas(t, -4.1, 4.1, -1.62, -1.3, 0.28, 0.72, 'ambarSucio')
    brida(t, -3.1, libres=(0,))
    with t.con(mover=(3.1, 0.28, 0)):               # donde estaba la otra: la marca, los agujeros y un perno partido
        t.torno([(1.3, -0.04), (1.22, 0.05), (0, 0.05)], 14, 'oscuro')
        for i in range(4):
            g = math.radians(45 + i * 90)
            with t.con(mover=(math.cos(g) * 0.94, 0.04, math.sin(g) * 0.94)):
                t.torno([(0.17, 0), (0.17, 0.5), (0, 0.38)] if i == 2 else [(0.26, 0), (0.26, 0.05), (0, 0.05)], 6, 'aceroClaro' if i == 2 else 'goma', filo=40)
    for x, z, l in ((-1.0, 0.25, 2.2), (-0.3, 0.3, 2.7), (0.4, 0.2, 2.0)):   # los dientes, en la chapa
        with t.con(mover=(x, 0.28, z), girar=(0, 64, 0)):
            taco(t, [(-l / 2, 0, 0), (l / 2, 0, 0), (0, 0, 0.09), (0, 0, -0.09), (0.2, 0.05, 0)], 'acero', 0)
    camino = curva([(-3.1, 0.5, 0), (-3.1, 1.7, 0.05), (-2.55, 2.55, 0.2), (-1.0, 2.62, 0.5), (0.35, 2.1, 0.95), (1.6, 2.7, 1.2), (2.7, 3.15, 1.35), (3.55, 2.75, 1.6), (4.0, 1.75, 1.9)], 3)
    tubo(t, camino, 0.45, 'tiznado', n=10, tapas=False)
    with hacia(t, camino[-1], camino[-2] - camino[-1]):   # la brida suelta, torcida con la barra
        t.torno([(0, -0.3), (1.24, -0.3), (1.24, 0.02), (1.1, 0.16), (0.72, 0.16), (0.66, 0.62), (0.4, 0.66)], 14, 'tiznado')
        perno(t, 0.68, 0.14, -0.68, 0.25, 0.24)
        perno(t, -0.68, 0.14, 0.68, 0.25, 0.24)
    # lo que queda del puño: las mismas canaletas, comidas hacia el medio
    for s0, s1, falta, sector in ((2.75, 4.75, 1, 1.1), (6.35, 7.75, -1, 3.6)):
        anillos = round((s1 - s0) / 0.683) * 4
        m = anillos + 1

        def radio(k, i, m=m, falta=falta, sector=sector):
            j = k if falta > 0 else m - 1 - k       # 0: la punta sana; m - 1: la mordida
            if j in (0, m - 1):
                return 0.47
            r = 0.75 if k % 4 in (1, 2) else 0.58
            hondo = max(0.0, math.cos(i / 10 * TAU - sector)) * max(0.0, (j - m * 0.3) / (m * 0.7))
            return max(0.42, r - 0.5 * hondo)
        tubo(t, a_lo_largo(camino, s0, s1, anillos), radio, 'ambarSucio', n=10, filo=60)
    with hacia(t, a_lo_largo(camino, 2.72, 3.0, 1)[0], camino[8] - camino[6]):
        t.torno([(0.44, -0.28), (0.76, -0.28), (0.86, -0.18), (0.86, 0.02), (0.76, 0.1), (0.5, 0.1)], 12, 'goma')


def cordon(t, c, radio, r, mat, n=16, semilla='s', ex=1.0):
    """Un cordón de soldadura: un aro a los bultos."""
    az = random.Random(semilla)
    gordo = [r * (1.18 if k % 2 else 0.86) * az.uniform(0.92, 1.1) for k in range(n)]
    tubo(t, [Vector(c) + Vector((math.sin(k / n * TAU) * radio * ex, az.uniform(-0.04, 0.04), math.cos(k / n * TAU) * radio)) for k in range(n)], lambda k, i: gordo[k % n], mat, n=6, cerrado=True)


def agarradera_nueva(t):
    """La que suelda la ingeniera: un caño cortado y un recorte de chapa. El puño es el mismo."""
    chapa(t, [(-4.5, -1.15), (-4.1, -1.5), (1.2, -1.35), (4.35, -1.55), (4.6, -0.5), (4.3, 1.35), (0.4, 1.5), (-4.2, 1.3)], 0, 0.3, 'crudo', 0.07)
    for x in (-3.05, 3.05):
        with t.con(mover=(x, 0.3, 0)):              # la marca del calor, y el cordón
            t.torno([(1.12, -0.02), (1.0, 0.03), (0, 0.03)], 14, 'recocido')
        cordon(t, (x, 0.4, 0), 0.58, 0.21, 'soldadura', n=18, semilla='pie%s' % x)
    for x, z, g in ((-4.3, 0.2, 90), (4.45, 0.35, 100), (-1.6, 1.38, 4), (1.9, -1.4, 2)):   # los puntos que la pegan al piso
        with t.con(mover=(x, 0.2, z), girar=(0, g, 0)):
            tubo(t, [(-0.7 + k * 0.2, 0, 0) for k in range(8)], [0.08, 0.2, 0.14, 0.2, 0.15, 0.2, 0.15, 0.08], 'soldadura', n=6)
    tubo(t, [(-3.05, 0.3, 0), (-3.05, 1.95, 0), (-2.45, ALTO_PUNO, 0), (2.45, ALTO_PUNO, 0), (3.05, 1.95, 0), (3.05, 0.3, 0)], 0.5, 'crudo', n=12, tapas=False, filo=35)
    for s in (-1, 1):                               # las esquinas, cortadas al sesgo y soldadas
        with t.con(mover=(s * 3.05, 1.95, 0), girar=(0, 0, s * 22)):
            cordon(t, (0, 0, 0), 0.5, 0.11, 'soldadura', n=14, semilla='a%d' % s, ex=1.04)
    puno(t, -2.05, 2.05)


# ---------- lo que abre los pozos ----------

def manivela(t):
    """La caja que mueve una compuerta. La rueda (`rueda`) gira alrededor de su eje y."""
    chapa(t, ochava(3.3, 2.3, 0.5), 0, 0.28, 'grafito', 0.09)
    pernos(t, [(sx * 2.85, sz * 1.8) for sx in (-1, 1) for sz in (-1, 1)], 0.28, r=0.27, h=0.24, fino=True)
    taco(t, [(sx * x, y, sz * z) for sx in (-1, 1) for sz in (-1, 1) for x, y, z in ((2.5, 0.2, 1.5), (2.5, 1.9, 1.5), (2.05, 2.5, 1.15))], 'acero', 0.14)
    caja(t, -1.9, 0.62, 1.3, 1.9, 1.72, 1.62, 'grafito', 0.07)                          # la tapa de adelante, con su indicador
    caja(t, -1.5, 0.92, 1.55, 0.5, 1.42, 1.68, 'oscuro', 0.03)
    caja(t, -1.4, 1.0, 1.6, -0.6, 1.34, 1.74, 'rojo', 0.03)
    with t.con(mover=(1.2, 1.17, 1.6), girar=(90, 0, 0)):
        t.torno([(0.36, 0), (0.36, 0.14), (0.26, 0.2), (0, 0.2)], 10, 'aceroClaro')
    for s in (-1, 1):                               # los caños que llevan el mando a la compuerta
        tubo(t, codos([(s * 2.3, 1.1, -0.4), (s * 2.95, 1.1, -0.4), (s * 2.95, 0.2, -0.4)], 0.4, 3), 0.24, 'oscuro', n=8, tapas=False)
    t.torno([(1.25, 2.4), (1.25, 2.72), (1.05, 2.9), (0.62, 2.95), (0.56, 3.9), (0, 3.9)], 14, 'aceroClaro')
    t.movil('rueda', (0, 3.75, 0))
    aro(t, (0, 0.28, 0), 2.42, 0.38, 'rojo', n=26, m=8)
    t.torno([(0, -0.1), (0.72, -0.1), (0.82, 0.02), (0.82, 0.5), (0.62, 0.7), (0, 0.74)], 12, 'rojo')
    t.torno([(0.42, 0.66), (0.42, 0.95), (0.3, 1.04), (0, 1.04)], 6, 'aceroClaro', filo=40)
    for i in range(3):
        g = math.radians(30 + i * 120)
        u = Vector((math.sin(g), 0, math.cos(g)))
        tubo(t, [u * 0.6 + Vector((0, 0.2, 0)), u * 2.3 + Vector((0, 0.28, 0))], [0.34, 0.25], 'rojo', n=8, tapas=False)
    with t.con(mover=(math.sin(math.radians(90)) * 2.42, 0.5, 0)):   # el pomo
        t.torno([(0.26, 0), (0.26, 0.3), (0.3, 0.34), (0.44, 0.42), (0.5, 0.8), (0.44, 1.3), (0.28, 1.46), (0, 1.5)], 10, 'goma')


def compuerta_hoja(t):
    """Una hoja de la compuerta: 35 × 30 × 1,6, con la bisagra en x = 0. Dos, una girada media
    vuelta, cierran un pozo de siete por tres."""
    L, Z = 35.0, 15.0
    caja(t, 0.5, 0.35, -Z + 0.35, L - 0.35, 1.05, Z - 0.35, 'acero', 0.1)
    for z0, z1 in ((-Z, -Z + 0.6), (Z - 0.6, Z)):                                          # el burlete
        caja(t, 0.5, 0.3, z0, L, 1.1, z1, 'goma', 0.14)
    caja(t, L - 0.6, 0.3, -Z, L, 1.1, Z, 'goma', 0.14)
    for s in (-1, 1):                                                                     # el bastidor
        caja(t, 0.5, 0.15, s * (Z - 1.55) - 1.0, L - 0.55, 1.45, s * (Z - 1.55) + 1.0, 'grafito', 0.14)
    for x0, x1 in ((0.5, 2.6), (L - 2.9, L - 0.55)):
        caja(t, x0, 0.15, -Z + 2.4, x1, 1.45, Z - 2.4, 'grafito', 0.14)
    for x in (9.0, 15.4, 27.6):                                                            # las nervaduras, de las dos caras
        taco(t, [(x + dx, y, s * (Z - 2.4)) for s in (-1, 1) for dx, y in ((-0.8, 0.8), (0.8, 0.8), (-0.45, 1.6), (0.45, 1.6))], 'acero', 0.1)
        taco(t, [(x + dx, y, s * (Z - 2.4)) for s in (-1, 1) for dx, y in ((-0.8, 0.5), (0.8, 0.5), (-0.5, 0.0), (0.5, 0.0))], 'acero', 0.08)
    for s in (-1, 1):
        taco(t, [(x, y, s * 6.2 + dz) for x in (2.4, L - 2.8) for dz, y in ((-0.7, 0.8), (0.7, 0.8), (-0.4, 1.42), (0.4, 1.42))], 'acero', 0.08)
    with t.con(mover=(21.5, 0, 0)):                                                       # la mirilla
        t.torno([(1.9, 0.0), (2.75, 0.0), (2.95, 0.2), (2.95, 1.4), (2.75, 1.6), (1.9, 1.6)], 20, 'aceroClaro')
        t.torno([(0, 1.32), (1.95, 1.32), (1.95, 0.28), (0, 0.28)], 20, 'vidrio')
        for i in range(8):
            g = (i + 0.5) / 8 * TAU
            perno(t, math.cos(g) * 2.42, 1.58, math.sin(g) * 2.42, 0.2, 0.08, 'oscuro')
    with t.con(mover=(L - 1.72, 0, 0), girar=(0, 90, 0)):                                  # el aviso, del lado que cierra
        franjas(t, -Z + 2.6, Z - 2.6, -0.55, 0.55, 1.45, 2.0, 'rojoGris')
    for z in (-10.5, 0, 10.5):                                                            # las bisagras
        barra(t, (0.72, 0.8, z - 1.7), (0.72, 0.8, z + 1.7), 0.72, 'aceroClaro', n=10, chaflan=0.12)
        caja(t, 0.9, 1.3, z - 1.3, 3.4, 1.58, z + 1.3, 'aceroClaro', 0.07)
        pernos(t, [(2.6, z - 0.75), (2.6, z + 0.75)], 1.58, r=0.26, h=0.1, mat='oscuro')


def marco_pozo(t):
    """El reborde de un pozo de 70 × 30, por fuera del hueco, con una luz chica cerca de cada
    esquina y una escalerilla en cada lado corto."""
    X, Z, W, H = 35.0, 15.0, 1.2, 1.4
    perfil = [(0, 0), (0, H - 0.3), (0.3, H), (W - 0.42, H), (W, H - 0.42), (W, 0)]     # (hacia afuera, alto)
    filas = []
    for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1)):                                   # las esquinas, redondeadas por fuera
        giro = {(-1, -1): 180, (1, -1): 270, (1, 1): 0, (-1, 1): 90}[(sx, sz)]
        for k in range(5):
            a = math.radians(giro + k * 22.5)
            filas.append([(sx * X + math.cos(a) * o, y, sz * Z + math.sin(a) * o) for o, y in perfil])
    t.tramo(filas + [filas[0]], 'acero', tapas=False, filo=50)
    for sx in (-1, 1):
        for sz in (-1, 1):
            with t.con(mover=(sx * 32.6, H, sz * (Z + 0.55))):
                chapa(t, ochava(1.5, 0.42, 0.2), -0.1, 0.1, 'oscuro', 0.04)
                chapa(t, ochava(1.15, 0.24, 0.12), 0, 0.17, 'luz', 0.04)
            with t.con(mover=(sx * 32.6, H / 2, sz * Z), girar=(90 if sz < 0 else -90, 0, 0)):   # y otra mirando al pozo
                chapa(t, ochava(1.15, 0.22, 0.1), -0.1, 0.07, 'luz', 0.03)
    for s in (-1, 1):                                                                     # los tramos del reborde, abulonados
        for x in (-22, -11, 0, 11, 22):
            perno(t, x, H - 0.02, s * (Z + 0.55), 0.28, 0.16, 'aceroClaro', giro=x)
        with t.con(espejo=s < 0):                                                         # la escalerilla
            for z in (-3.3, 3.3):
                caja(t, X - 0.35, -10.0, z - 0.45, X + 0.25, 0.3, z + 0.45, 'grafito', 0.08)
            for y in (-1.6, -4.1, -6.6, -9.1):
                tubo(t, codos([(X - 0.1, y, -3.3), (X - 1.3, y, -3.3), (X - 1.3, y, 3.3), (X - 0.1, y, 3.3)], 0.5, 2), 0.3, 'aceroClaro', n=8, tapas=False)


# ---------- el timón ----------

def timon(t):
    """El puesto de quien pilotea. La pieza va parada en el medio, sobre y = 0,3; el yugo
    (`yugo`) gira alrededor de su eje z."""
    t.torno([(4.5, 0), (4.5, 0.42), (4.25, 0.72), (3.55, 0.72), (3.35, 0.3), (0, 0.3)], 24, 'grafito')
    for i in range(12):                             # el piso antideslizante del borde
        g = (i + 0.5) * 30
        if 60 < g < 120 or 240 < g < 300:
            continue
        with t.con(girar=(0, g, 0)):
            taco(t, [(sx * w, y, z) for sx in (-1, 1) for y in (0.6, 0.79) for w, z in ((0.62, 3.68), (0.7, 4.14))], 'acero', 0)
    for g in (36, 144, 216, 324):
        with t.con(girar=(0, g, 0)):
            caja(t, -0.6, 0, 4.2, 0.6, 0.3, 4.98, 'grafito', 0.07)
            perno(t, 0, 0.3, 4.72, 0.24, 0.2)
    # la columna, adelante
    taco(t, [(sx * 1.25, y, z) for sx in (-1, 1) for y, z in ((0.5, 3.35), (0.5, 4.6), (1.1, 3.35), (1.1, 4.6))], 'acero', 0.14)
    taco(t, [(sx * x, y, z) for sx in (-1, 1) for x, y, z in ((0.85, 1.0, 3.5), (0.85, 1.0, 4.5), (0.55, 3.5, 3.95), (0.55, 3.5, 4.75), (0.55, 4.3, 4.1), (0.55, 4.3, 4.6))], 'acero', 0.14)
    for s in (-1, 1):                               # los pedales, a los lados de la columna
        with t.con(mover=(s * 2.05, 0.7, 3.5), girar=(-32, 0, 0)):
            caja(t, -0.55, 0, -0.75, 0.55, 0.22, 0.75, 'goma', 0.06)
            caja(t, -0.2, -0.5, -0.1, 0.2, 0.05, 0.4, 'aceroClaro', 0.05)
    # el arnés: un arco acolchado, atrás, y las dos correas que bajan por los costados
    arco = [(-2.75, 0.4, -3.45), (-2.75, 7.0, -3.75), (-1.55, 8.6, -3.8), (1.55, 8.6, -3.8), (2.75, 7.0, -3.75), (2.75, 0.4, -3.45)]
    tubo(t, codos(arco, 0.9, 3), 0.36, 'aceroClaro', n=8, tapas=False)
    acol = codos([(-2.75, 5.2, -3.66), (-2.75, 7.0, -3.72), (-1.55, 8.6, -3.76), (1.55, 8.6, -3.76), (2.75, 7.0, -3.72), (2.75, 5.2, -3.66)], 0.9, 3)
    acol = [acol[0], acol[0].lerp(acol[1], 0.18)] + acol[1:-1] + [acol[-1].lerp(acol[-2], 0.18), acol[-1]]
    tubo(t, acol, lambda k, i: 0.5 if k in (0, len(acol) - 1) else 0.74, 'acolchado', n=8)
    perfil = [(-1.5, 2.2), (1.5, 2.2), (1.7, 2.6), (1.7, 6.4), (1.4, 6.9), (-1.4, 6.9), (-1.7, 6.4), (-1.7, 2.6)]
    taco(t, [(x, y, z) for x, y in perfil for z in (-3.95, -3.45)], 'acolchado', 0.16)    # el respaldo
    barra(t, (-2.75, 3.0, -3.72), (2.75, 3.0, -3.72), 0.22, 'aceroClaro', n=6, tapas=False)
    barra(t, (-2.75, 6.1, -3.72), (2.75, 6.1, -3.72), 0.22, 'aceroClaro', n=6, tapas=False)
    for s in (-1, 1):
        caja(t, s * 2.75 - 0.6, 0.5, -4.1, s * 2.75 + 0.6, 1.3, -2.95, 'acero', 0.1)
        camino = curva([(s * 2.6, 7.3, -3.15), (s * 3.3, 6.5, -1.8), (s * 3.55, 4.6, -0.3), (s * 3.75, 2.4, 0.9), (s * 3.95, 0.6, 1.5)], 3)
        correa(t, camino, (0, 0.55, 1), 0.85, 0.16, 'correa')
        h = camino[7]
        with t.con(mover=tuple(h), girar=(0, s * 90, 0)):                                 # la hebilla
            with t.con(girar=(0, 0, s * 24 + 180)):
                caja(t, -0.6, -0.5, -0.18, 0.6, 0.5, 0.2, 'aceroClaro', 0.06)
        caja(t, s * 3.95 - 0.35, 0.5, 1.0, s * 3.95 + 0.35, 1.0, 2.0, 'aceroClaro', 0.08)
    # el yugo
    t.movil('yugo', (0, 4.05, 3.95), 18)
    with t.con(girar=(90, 0, 0)):
        t.torno([(0, -0.55), (0.62, -0.55), (0.75, -0.42), (0.75, 0.3), (0.6, 0.45), (0, 0.45)], 12, 'grafito')
        t.torno([(0.38, -0.5), (0.38, -0.66), (0, -0.66)], 10, 'aceroClaro')
    for s in (-1, 1):
        brazo = codos([(s * 0.5, -0.1, -0.05), (s * 1.7, -0.45, -0.1), (s * 2.35, 0.3, -0.25), (s * 2.1, 1.35, -0.35)], 0.45, 2)
        tubo(t, brazo, 0.27, 'aceroClaro', n=8)
        with t.con(mover=(s * 2.23, 0.82, -0.3), girar=(-6, 0, s * 13)):
            t.torno([(0.3, -0.72), (0.43, -0.62), (0.37, -0.2), (0.43, 0.15), (0.42, 0.62), (0.3, 0.8), (0, 0.84)], 8, 'goma')


# ---------- los muebles ----------

def mesa(t):
    """La mesa del comedor: tres casillas, un banco de cada lado, y todo sobre las mismas patas."""
    for x in (0, 10, 20):
        chapa(t, ochava(1.5, 4.75, 0.4, x), 0, 0.3, 'grafito', 0.08)
        pernos(t, [(x + sx * 1.05, sz * 2.05) for sx in (-1, 1) for sz in (-1, 1)], 0.3, r=0.28)
        taco(t, [(x + sx * a, y, sz * b) for sx in (-1, 1) for sz in (-1, 1) for a, y, b in ((0.75, 0.2, 1.1), (0.5, 1.4, 0.7), (0.5, 5.4, 0.7), (0.8, 6.2, 1.9))], 'acero', 0.12)
        for s in (-1, 1):
            caja(t, x - 0.5, 0.2, s * 3.75 - 0.45, x + 0.5, 2.8, s * 3.75 + 0.45, 'acero', 0.1)
    caja(t, -4.6, 6.1, -2.3, 24.6, 6.75, 2.3, 'crema', 0.15)
    for s in (-1, 1):                               # el reborde
        caja(t, -4.7, 6.0, s * 2.3 - 0.17, 24.7, 7.0, s * 2.3 + 0.17, 'grafito', 0.1)
        caja(t, 10 + s * 14.55 - 0.17, 6.0, -2.3, 10 + s * 14.55 + 0.17, 7.0, 2.3, 'grafito', 0.1)
    for i in range(4):                              # las bandejas, encastradas, y los vasos en su hueco
        for s in (-1, 1):
            x = -1.3 + i * 7.1 + (0.45 if s > 0 else 0)
            chapa(t, ochava(1.35, 0.72, 0.2, x, s * 1.15), 6.7, 6.9, 'acero', 0)
            chapa(t, ochava(1.1, 0.5, 0.15, x, s * 1.15), 6.8, 6.92, 'grafito', 0)
            with t.con(mover=(x + 2.1, 6.75, s * 1.2)):
                t.torno([(0.54, -0.05), (0.54, 0.3), (0.42, 0.34), (0.4, 0.85), (0, 0.85)], 8, 'grafito')
    for s in (-1, 1):
        z = s * 3.75
        caja(t, -4.5, 2.6, z - 1.0, 24.5, 3.1, z + 1.0, 'grafito', 0.1)
        for i in range(4):
            x = -4.3 + i * 7.2
            caja(t, x, 3.0, z - 0.92, x + 7.0, 3.9, z + 0.92, 'tela', 0.22)
            caja(t, x + 3.2, 2.9, z - 0.98, x + 3.8, 3.97, z + 0.98, 'correa', 0)            # el cinturón de cada lugar
            caja(t, x + 3.0, 3.9, z - 0.4, x + 4.0, 4.08, z + 0.4, 'aceroClaro', 0)


def cocina(t):
    """La cocina: la plancha con su baranda y una olla trabada, el horno y la pileta."""
    caja(t, -4.5, 0, -4.2, 14.5, 0.9, 3.7, 'oscuro', 0.08)
    caja(t, -4.7, 0.8, -4.5, 14.7, 7.3, 4.0, 'acero', 0.16)
    caja(t, -4.8, 7.2, -4.6, 14.8, 7.9, 4.5, 'aceroClaro', 0.18)
    taco(t, [(x, y, z) for x in (-4.7, 14.7) for y, z in ((7.8, -4.6), (7.8, -3.5), (10.7, -4.6), (10.3, -3.9), (10.7, -4.0))], 'acero', 0.14)
    with t.con(mover=(0, 7.9, 0.45)):               # la plancha
        caja(t, -4.0, -0.1, -3.3, 4.2, 0.16, 3.4, 'oscuro', 0.07)
        for x, z, r in ((-1.9, -0.1, 1.5), (2.2, 1.35, 1.3), (2.2, -1.75, 1.1)):
            aro(t, (x, 0.18, z), r, 0.13, 'grafito', n=16, m=5)
            if x > 0:
                with t.con(mover=(x, 0.14, z)):
                    t.torno([(r * 0.55, 0), (r * 0.5, 0.1), (0, 0.1)], 12, 'grafito')
        tubo(t, codos([(-3.9, 0, 3.3), (-3.9, 0.95, 3.3), (4.1, 0.95, 3.3), (4.1, 0, 3.3)], 0.35, 2), 0.15, 'aceroClaro', n=6, tapas=False)
        with t.con(mover=(-1.9, 0.2, -0.1)):        # la olla, con la barra que la sujeta
            t.torno([(0, 0), (1.35, 0), (1.45, 0.12), (1.45, 1.55), (1.55, 1.62), (1.5, 1.78), (0.5, 2.05), (0.3, 2.05), (0.3, 2.35), (0, 2.4)], 16, 'aceroClaro')
            tubo(t, codos([(-1.95, -0.1, 0), (-1.95, 2.2, 0), (1.95, 2.2, 0), (1.95, -0.1, 0)], 0.35, 2), 0.14, 'grafito', n=6, tapas=False)
    with t.con(mover=(10.3, 7.9, 0.4)):             # la pileta
        taco(t, [(sx * 3.3, y, sz * 2.7) for sx in (-1, 1) for sz in (-1, 1) for y in (-0.1, 0.14)], 'acero', 0.08)
        caja(t, -2.9, 0, -2.3, 2.9, 0.17, 2.3, 'oscuro', 0.02)
        with t.con(mover=(0, 0.17, 0)):
            t.torno([(0.5, -0.02), (0.45, 0.05), (0, 0.05)], 10, 'aceroClaro')
        tubo(t, codos([(0, 0, -3.1), (0, 2.3, -3.1), (0, 2.3, -0.9), (0, 1.5, -0.9)], 0.6, 3), 0.25, 'aceroClaro', n=8)
        with t.con(mover=(1.4, 0, -3.1)):
            t.torno([(0.35, 0), (0.35, 0.6), (0.25, 0.7), (0, 0.7)], 8, 'grafito')
    caja(t, -4.0, 1.5, 3.85, 4.2, 5.7, 4.3, 'grafito', 0.14)                              # el horno
    caja(t, -3.1, 2.2, 4.2, 3.3, 4.5, 4.38, 'vidrio', 0.06)
    manija(t, 0.1, 5.15, 4.28, 6.4, r=0.16)
    for i in range(4):
        with t.con(mover=(-3.1 + i * 2.1, 6.45, 3.95), girar=(90, 0, 0)):
            t.torno([(0.42, 0), (0.42, 0.34), (0.3, 0.45), (0, 0.45)], 10, 'oscuro')
    for i, (y0, y1) in enumerate(((1.5, 3.9), (4.2, 5.5), (5.8, 6.9))):
        caja(t, 5.0, y0, 3.85, 14.1, y1, 4.25, 'pintura', 0.1)
        manija(t, 9.55, (y0 + y1) / 2, 4.22, 3.0)
        caja(t, 13.0, (y0 + y1) / 2 - 0.35, 4.15, 13.7, (y0 + y1) / 2 + 0.35, 4.45, 'aceroClaro', 0.05)
    for x in (-3.2, 5.0, 13.2):
        escuadra(t, x, 3.6)


def alacena(t):
    """La alacena: cuatro puertas y una barra que traba cada par."""
    caja(t, -4.5, 0, -3.7, 14.5, 0.8, 3.2, 'oscuro', 0.08)
    caja(t, -4.7, 0.7, -4.0, 14.7, 10.7, 3.4, 'grafito', 0.18)
    caja(t, -4.8, 10.5, -4.1, 14.8, 11.0, 3.8, 'acero', 0.12)
    for y0, y1 in ((1.0, 5.4), (5.8, 10.2)):
        for i in range(2):
            x0 = -4.4 + i * 9.5
            caja(t, x0, y0, 3.2, x0 + 9.3, y1, 3.85, 'pintura', 0.16)
            if y0 > 3:                              # las de arriba dejan ver lo que hay
                caja(t, x0 + 0.9, y1 - 1.35, 3.75, x0 + 8.4, y1 - 0.55, 3.95, 'vidrio', 0)
            else:
                for k in range(3):
                    caja(t, x0 + 1.4, y0 + 0.5 + k * 0.5, 3.75, x0 + 7.9, y0 + 0.74 + k * 0.5, 3.95, 'oscuro', 0.04)
            for k in (0.9, 3.5):
                caja(t, (x0 - 0.05) if i == 0 else (x0 + 8.95), y0 + k - 0.4, 3.6, (x0 + 0.35) if i == 0 else (x0 + 9.35), y0 + k + 0.4, 4.05, 'aceroClaro', 0.06)
        y = y0 + 2.35                               # la traba: una barra que cruza las dos puertas
        caja(t, -1.6, y - 0.28, 4.15, 11.6, y + 0.28, 4.5, 'aceroClaro', 0.08)
        for x in (-0.6, 10.6):
            caja(t, x - 0.5, y - 0.62, 3.75, x + 0.5, y + 0.62, 4.68, 'acero', 0.08)
        with t.con(mover=(5.0, y, 3.8), girar=(90, 0, 0)):
            t.torno([(0.9, 0), (0.9, 0.72), (0.74, 0.92), (0, 0.92)], 12, 'acero')
        with t.con(mover=(5.0, y, 4.72), girar=(0, 0, -28)):
            caja(t, -0.24, -0.3, 0, 0.24, 1.9, 0.3, 'goma', 0.08)
    for x in (-3.2, 5.0, 13.2):
        escuadra(t, x, 3.1)


def red_de(t, x0, x1, y0, y1, z, paso, mat='correa', r=0.13, n=4):
    """Una red tendida en un plano que mira a +z: sogas en diagonal, hasta el borde."""
    ancho, alto = x1 - x0, y1 - y0
    for s in (1, -1):
        c = -alto + paso / 2
        while c < ancho:
            a, b = max(0.0, c), min(ancho, c + alto)
            pa, pb = (a, a - c), (b, b - c)
            if b - a > 0.3:
                f = (lambda p: (x0 + p[0], y0 + p[1], z)) if s > 0 else (lambda p: (x1 - p[0], y0 + p[1], z + 0.12))
                barra(t, f(pa), f(pb), r, mat, n=n, tapas=False)
            c += paso


def estante(t):
    """La estantería de la carga: tres pisos llenos, y la red que los sujeta por delante."""
    for x in (-4.45, 14.45):
        for z in (-3.6, 3.6):
            caja(t, x - 0.35, 0, z - 0.35, x + 0.35, 11.0, z + 0.35, 'grafito', 0.07)
            caja(t, x - (0.45 if x < 0 else 1.3), 0, z - 0.8, x + (1.3 if x < 0 else 0.45), 0.24, z + 0.8, 'grafito', 0.06)
            perno(t, x + (0.85 if x < 0 else -0.85), 0.24, z, 0.24)
        barra(t, (x, 1.0, -3.6), (x, 5.6, 3.6), 0.16, 'acero', n=5, tapas=False)
        barra(t, (x, 10.4, -3.6), (x, 5.8, 3.6), 0.16, 'acero', n=5, tapas=False)
    for y in (0.7, 4.1, 7.5, 10.6):
        caja(t, -4.7, y, -3.8, 14.7, y + 0.42, 3.8, 'acero', 0.1)
    r = random.Random('estante')
    tonos = ('azul', 'crema', 'madera', 'pintura', 'lona', 'cobre')
    k = 0
    for y, anchos in ((1.1, (5.6, 7.2, 5.0)), (4.5, (4.0, 5.2, 4.4, 4.2)), (7.9, (6.8, 4.0, 7.0))):
        x = -3.9
        for a in anchos:
            h = r.uniform(2.0, 2.7)
            if k in (4, 8):                         # un tambor acostado
                with t.con(mover=(x + a / 2, y + 1.25, 0), girar=(90, 0, 0)):
                    t.torno([(0, -3.0), (1.1, -3.0), (1.25, -2.85), (1.25, 2.85), (1.1, 3.0), (0.9, 2.85), (0, 2.85)], 14, 'aceroClaro')
                caja(t, x + a / 2 - 1.7, y - 0.05, -2.4, x + a / 2 + 1.7, y + 0.5, 2.4, 'grafito', 0.08)
            else:
                caja(t, x, y, -2.9, x + a - 0.35, y + h, 3.0, tonos[k % 6], 0.16)
                caja(t, x + 0.7, y + h * 0.36, 2.9, x + a - 1.05, y + h * 0.7, 3.08, 'oscuro' if k % 2 else 'sabana', 0.03)
            x += a
            k += 1
    red_de(t, -4.3, 14.3, 0.9, 10.7, 3.95, 3.2, r=0.11)
    for y in (0.95, 10.75):
        barra(t, (-4.6, y, 4.0), (14.6, y, 4.0), 0.17, 'correa', n=5)
    for x in (-4.45, 14.45):
        barra(t, (x, 0.95, 4.0), (x, 10.75, 4.0), 0.17, 'correa', n=5)
        for y in (0.95, 4.2, 7.5, 10.75):           # los ganchos
            caja(t, x - 0.28, y - 0.28, 3.7, x + 0.28, y + 0.28, 4.25, 'aceroClaro', 0.06)


def bidon(t):
    """Dos bidones, abrazados a un poste."""
    chapa(t, ochava(4.7, 2.9, 0.6), 0, 0.32, 'grafito', 0.09)
    pernos(t, [(sx * 4.15, sz * 2.3) for sx in (-1, 1) for sz in (-1, 1)], 0.32, r=0.3, h=0.24)
    for s, m in ((-1, 'azul'), (1, 'cobre')):
        with t.con(mover=(s * 2.28, 0.3, 0.2)):
            t.torno([(2.05, 0), (2.15, 0.14), (2.05, 0.3), (2.05, 2.7), (2.17, 2.86), (2.17, 3.02), (2.05, 3.18), (2.05, 5.4), (2.17, 5.56), (2.17, 5.72), (2.05, 5.88), (2.05, 8.1), (2.15, 8.24), (2.1, 8.42), (1.9, 8.42), (1.84, 8.16), (0, 8.16)], 18, m)
            with t.con(mover=(0.85 * s, 8.16, 0.7)):
                t.torno([(0.5, -0.05), (0.5, 0.2), (0.34, 0.3), (0, 0.3)], 8, 'aceroClaro', filo=40)
            with t.con(mover=(-0.9 * s, 8.16, -0.6)):
                t.torno([(0.3, -0.05), (0.3, 0.18), (0, 0.18)], 8, 'aceroClaro')
    caja(t, -0.5, 0.2, -2.75, 0.5, 8.9, -1.9, 'grafito', 0.1)                              # el poste
    y = 4.45                                        # la abrazadera: una cinta que los rodea a los dos
    pts = []
    for s, a0 in ((1, 0), (-1, 180)):
        for k in range(9):
            g = math.radians(a0 + 180 - k * 22.5)
            pts.append((s * 2.28 + math.sin(g) * 2.2, y, 0.2 - math.cos(g) * 2.2))
    filas = [[(x + nx * o, yy, z + nz * o) for o, yy in ((-0.12, y - 0.5), (0.1, y - 0.5), (0.1, y + 0.5), (-0.12, y + 0.5))] for (x, _, z), (nx, nz) in ((p, _hacia_afuera(p)) for p in pts)]
    t.tramo(filas + [filas[0]], 'aceroClaro', tapas=False, filo=50)
    caja(t, -0.75, y - 0.75, 1.0, 0.75, y + 0.75, 2.65, 'acero', 0.12)                  # el tensor, adelante
    barra(t, (-1.35, y, 2.75), (1.35, y, 2.75), 0.2, 'goma', n=8, chaflan=0.06)
    caja(t, -0.28, y - 0.28, 2.3, 0.28, y + 0.28, 2.85, 'aceroClaro', 0.05)
    caja(t, -0.9, y - 0.6, -2.5, 0.9, y + 0.6, -1.4, 'acero', 0.1)


def _hacia_afuera(p):
    s = 1 if p[0] > 0 else -1
    v = Vector((p[0] - s * 2.28, p[2] - 0.2))
    v = v.normalized() if v.length > 1e-3 and abs(p[0]) > 2.2 else Vector((0, 1 if p[2] > 0.2 else -1))
    return v.x, v.y


def red(t):
    """Carga cubierta con una lona y una red tensada hasta los ganchos del piso."""
    chapa(t, ochava(9.6, 4.6, 0.6, 5), 0, 0.3, 'grafito', 0.09)
    bultos = ((-0.4, -0.2, 3.1, 2.9, 6.9), (5.6, 0.3, 2.9, 2.7, 5.1), (11.0, -0.1, 2.4, 2.9, 6.0))       # x, z, medio ancho, medio fondo, alto

    def alto(x, z):
        h = 0.0
        for cx, cz, a, b, y in bultos:
            d = max(0.0, abs(x - cx) - a) ** 2 + max(0.0, abs(z - cz) - b) ** 2
            h = max(h, y - 1.7 * math.sqrt(d) - 0.5 * d)
        borde = min((x + 4.2) / 0.9, (14.2 - x) / 0.9, (4.2 - abs(z)) / 0.9)
        return max(0.28, min(h, 0.28 + 7 * max(0.0, borde)) + 0.12 * noise.noise(Vector((x * 0.5, z * 0.6, 3))))

    xs = [-4.2, -3.75, -3.3, -1.6, 0.6, 2.5, 3.2, 4.0, 6.4, 8.3, 8.9, 10.2, 12.0, 13.2, 13.75, 14.2]
    zs = [4.2, 3.7, 3.1, 1.6, 0.0, -1.6, -3.1, -3.7, -4.2]
    t.malla([[(x, alto(x, z), z) for x in xs] for z in zs], 'lona', cerrada=False, abierta=True, filo=60, ref=(5, 0, 0))
    # la red: las sogas corren por las mismas líneas que la malla de la lona, así no se hunden en ella
    for x in (-3.3, -1.6, 0.6, 2.5, 4.0, 6.4, 8.3, 10.2, 12.0, 13.2):
        tubo(t, [(x, 0.5, 4.5)] + [(x, alto(x, z) + 0.13, z + (0.12 if z > 3 else -0.12 if z < -3 else 0)) for z in zs] + [(x, 0.5, -4.5)], 0.16, 'correa', n=4, tapas=False)
        for s in (-1, 1):
            caja(t, x - 0.3, 0.2, s * 4.35 - 0.25, x + 0.3, 0.72, s * 4.35 + 0.25, 'aceroClaro', 0)
    for z in (-3.1, -1.6, 0.0, 1.6, 3.1):
        tubo(t, [(-4.5, 0.5, z)] + [(x + (-0.12 if x < -3 else 0.12 if x > 13 else 0), alto(x, z) + 0.15, z) for x in xs] + [(14.5, 0.5, z)], 0.16, 'correa', n=4, tapas=False)
        for x in (-4.4, 14.4):
            caja(t, x - 0.25, 0.2, z - 0.3, x + 0.25, 0.72, z + 0.3, 'aceroClaro', 0)


def banco(t):
    """El banco de trabajo: la morsa, los cajones y las herramientas trabadas en el tablero."""
    for x in (-4.1, 14.1):
        for z in (-3.5, 3.5):
            caja(t, x - 0.4, 0, z - 0.4, x + 0.4, 6.3, z + 0.4, 'grafito', 0.08)
            caja(t, x - 0.75, 0, z - 0.9, x + 0.75, 0.24, z + 0.9, 'grafito', 0.06)
            perno(t, x, 0.24, z + (0.66 if z > 0 else -0.66), 0.22)
    caja(t, -4.1, 1.2, -3.3, 14.1, 1.6, 3.3, 'grafito', 0.08)
    caja(t, -4.8, 6.2, -4.3, 14.8, 7.0, 4.4, 'madera', 0.16)
    caja(t, -4.85, 6.05, 4.2, 14.85, 6.95, 4.55, 'grafito', 0.08)
    caja(t, 6.0, 1.5, -3.4, 13.7, 6.2, 3.5, 'pintura', 0.12)                               # la cajonera
    for y0, y1 in ((1.8, 3.5), (3.7, 4.8), (5.0, 5.95)):
        caja(t, 6.3, y0, 3.35, 13.4, y1, 3.8, 'acero', 0.08)
        manija(t, 9.85, (y0 + y1) / 2, 3.78, 3.2)
    caja(t, -3.4, 1.5, -2.6, 2.2, 4.3, 2.8, 'oscuro', 0.14)                                # una caja de herramientas, con su correa
    caja(t, -1.0, 1.4, -2.7, -0.3, 4.4, 2.92, 'correa', 0.04)
    caja(t, -4.6, 6.9, -4.3, 14.6, 10.9, -3.8, 'pintura', 0.12)                            # el tablero
    for i, (x, l, m) in enumerate(((-3.0, 2.8, 'aceroClaro'), (-1.6, 2.4, 'aceroClaro'), (-0.3, 2.0, 'aceroClaro'))):    # llaves
        y = 10.3
        caja(t, x - 0.2, y - l, -3.85, x + 0.2, y, -3.55, m, 0.05)
        taco(t, [(x + dx, y - l + dy, z) for z in (-3.85, -3.5) for dx, dy in ((-0.5, 0.1), (0.5, 0.1), (-0.4, -0.45), (0.4, -0.45), (0, 0.45))], m, 0.05)
    with t.con(mover=(2.4, 9.3, -3.6)):             # un martillo
        caja(t, -0.17, -2.0, -0.2, 0.17, 0.9, 0.15, 'madera', 0.05)
        caja(t, -0.95, 0.5, -0.25, 0.8, 1.15, 0.3, 'grafito', 0.1)
    with t.con(mover=(5.2, 9.1, -3.8), girar=(90, 0, 0)):   # un rollo de cable
        t.torno([(0.5, 0), (1.35, 0), (1.35, 0.7), (1.15, 0.8), (0.6, 0.8), (0.5, 0.3), (0, 0.3)], 14, 'cobre')
    for i in range(3):
        caja(t, 8.0 + i * 2.15, 7.6, -3.9, 9.8 + i * 2.15, 9.0, -2.9, ('acero', 'azul', 'acero')[i], 0.1)
    caja(t, -4.4, 9.55, -3.6, 1.2, 9.8, -3.38, 'goma', 0.04)
    with t.con(mover=(-1.2, 7.0, 2.2)):             # la morsa
        t.torno([(1.5, -0.05), (1.5, 0.25), (1.25, 0.4), (0.9, 0.45), (0.8, 0.8), (0, 0.8)], 12, 'azul')
        caja(t, -1.0, 0.7, -2.3, 1.0, 1.75, 1.0, 'azul', 0.14)
        taco(t, [(sx * 1.35, y, z) for sx in (-1, 1) for y, z in ((1.5, -1.1), (1.5, 0.0), (2.75, -0.7), (2.75, 0.0))], 'azul', 0.1)
        caja(t, -1.35, 0.85, 1.25, 1.35, 2.75, 2.1, 'azul', 0.12)
        for z0, z1 in ((-0.05, 0.14), (1.1, 1.3)):
            caja(t, -1.45, 2.05, z0, 1.45, 2.85, z1, 'aceroClaro', 0.04)
        caja(t, -0.55, 0.95, 0.8, 0.55, 1.5, 1.6, 'grafito', 0.05)
        barra(t, (0, 1.3, 2.0), (0, 1.3, 3.1), 0.32, 'aceroClaro', n=8, chaflan=0.08)
        barra(t, (-1.1, 0.9, 2.85), (1.1, 1.7, 2.85), 0.14, 'aceroClaro', n=6)
        for s in (-1, 1):
            caja(t, s * 1.1 - 0.2, 1.3 + s * 0.4 - 0.2, 2.65, s * 1.1 + 0.2, 1.3 + s * 0.4 + 0.2, 3.05, 'aceroClaro', 0.06)


def torno(t):
    """Un torno de banco chico, sobre su gabinete."""
    for x0, x1 in ((-4.5, -1.3), (1.9, 4.5)):
        caja(t, x0, 0, -2.6, x1, 4.6, 2.6, 'verde', 0.16)
        caja(t, x0 + 0.5, 0.9, 2.45, x1 - 0.5, 3.9, 2.75, 'grafito', 0.08)
        escuadra(t, (x0 + x1) / 2, 2.5)
        escuadra(t, (x0 + x1) / 2, -2.5, 180)
    caja(t, -4.7, 4.3, -3.1, 4.7, 4.8, 3.1, 'grafito', 0.12)                               # la bandeja
    taco(t, [(x, y, z) for x in (-4.4, 4.5) for y, z in ((4.7, -1.5), (4.7, 1.5), (5.5, -1.1), (5.5, 1.1))], 'acero', 0.1)
    for z in (-0.7, 0.7):                           # las guías
        caja(t, -1.2, 5.45, z - 0.25, 4.4, 5.75, z + 0.25, 'aceroClaro', 0.06)
    taco(t, [(x, y, z) for x in (-4.5, -1.5) for y, z in ((5.3, -1.9), (5.3, 1.9), (8.3, -1.9), (8.3, 1.3), (7.6, 1.9))], 'verde', 0.2)   # el cabezal
    with t.con(mover=(0, 7.0, 0), girar=(0, 0, -90)):
        t.torno([(0.9, -1.6), (0.9, -1.15), (1.35, -1.05), (1.45, -0.9), (1.45, -0.2), (1.3, -0.05), (0.5, 0.0), (0.42, 0.05), (0.42, 2.0), (0, 2.0)], 16, 'aceroClaro')
    for i in range(3):                              # las mordazas
        with t.con(mover=(0.1, 7.0, 0), girar=(i * 120 + 20, 0, 0)):
            caja(t, -0.25, 0.4, -0.22, 0.3, 1.15, 0.22, 'grafito', 0.05)
    taco(t, [(x, y, z) for x in (3.0, 4.4) for y, z in ((5.6, -1.1), (5.6, 1.1), (6.4, -0.8), (6.4, 0.8), (7.7, -0.7), (7.7, 0.7))], 'verde', 0.14)   # la contrapunta
    with t.con(mover=(2.1, 7.0, 0), girar=(0, 0, -90)):
        t.torno([(0, -0.15), (0.2, 0.1), (0.42, 0.5), (0.42, 1.1), (0, 1.1)], 10, 'aceroClaro')
    caja(t, 0.4, 5.6, -1.5, 2.2, 6.0, 2.5, 'acero', 0.08)                                  # el carro
    caja(t, 0.7, 5.9, 0.3, 1.9, 6.6, 1.5, 'grafito', 0.08)
    caja(t, 1.05, 6.5, -0.3, 1.45, 6.85, 1.2, 'aceroClaro', 0.04)
    for x, y, r in ((1.3, 5.1, 0.85), (-3.0, 6.3, 0.7)):   # las perillas
        z = 2.85 if x > 0 else 1.9
        aro(t, (x, y, z + 0.5), r, 0.14, 'aceroClaro', n=14, m=6, eje='z')
        barra(t, (x - r, y, z + 0.45), (x + r, y, z + 0.45), 0.12, 'aceroClaro', n=5, tapas=False)
        barra(t, (x, y, z - 0.6), (x, y, z + 0.65), 0.2, 'grafito', n=8, chaflan=0.05)
    caja(t, -4.3, 7.0, 1.3, -3.9, 7.4, 2.0, 'goma', 0.05)
    taco(t, [(x, y, z) for x in (-4.4, 4.4) for y, z in ((4.7, -3.0), (4.7, -2.7), (8.9, -2.6), (8.9, -2.35))], 'verde', 0.1)   # la chapa de las salpicaduras


def panel(t):
    """Un tramo de cañerías, bajo, con sus relojes."""
    chapa(t, ochava(9.7, 4.4, 0.5, 5), 0, 0.35, 'grafito', 0.1)
    pernos(t, [(x, sz * 3.9) for x in (-4.1, 5.0, 14.1) for sz in (-1, 1)], 0.35, r=0.28, h=0.22)
    for z, y, r, m in ((-2.9, 2.6, 0.95, 'acero'), (-0.9, 1.9, 0.62, 'cobre'), (0.5, 1.6, 0.42, 'aceroClaro')):
        tubo(t, codos([(-3.3, 0.2, z), (-3.3, y, z), (13.3, y, z), (13.3, 0.2, z)], r * 1.25, 2), r, m, n=10 if r > 0.5 else 8, tapas=False)
        for x in (-3.3, 13.3):
            with t.con(mover=(x, 0.3, z)):
                t.torno([(r + 0.45, 0), (r + 0.45, 0.25), (r + 0.3, 0.35), (r, 0.35)], 12, 'grafito' if r > 0.9 else 'acero')
    for x in (0.0, 9.8):                            # las uniones y las abrazaderas
        with t.con(mover=(x + 0.9, 2.6, -2.9), girar=(0, 0, 90)):
            t.torno([(0.9, -0.55), (1.3, -0.5), (1.3, -0.06), (1.22, 0), (1.3, 0.06), (1.3, 0.5), (0.9, 0.55)], 12, 'grafito')
        caja(t, x - 0.35, 0.3, -4.0, x + 0.35, 1.9, 1.15, 'grafito', 0.1)
    with t.con(mover=(3.6, 2.6, -2.9)):             # una llave de paso
        t.torno([(1.35, -1.2), (1.35, 0.6), (1.1, 0.95), (0.4, 1.05), (0.34, 2.1), (0, 2.1)], 12, 'azul')
        aro(t, (0, 2.0, 0), 1.25, 0.2, 'azul', n=16, m=6)
        for k in range(3):
            g = k * TAU / 3
            barra(t, (0, 2.0, 0), (math.sin(g) * 1.2, 2.0, math.cos(g) * 1.2), 0.15, 'azul', n=5, tapas=False)
    # los relojes, en una caja inclinada hacia la cámara
    perfil_x(t, [(1.5, 0.3), (4.0, 0.3), (4.0, 1.1), (2.2, 3.7), (1.5, 3.7)], 1.2, 12.0, 'acero', 0.16)
    a = math.degrees(math.atan2(1.8, 2.6))
    r = 1.05
    for i, x in enumerate((2.9, 5.6, 8.3)):
        with t.con(mover=(x, 2.4, 3.1), girar=(90 - a, 0, 0)):
            t.torno([(r + 0.25, -0.1), (r + 0.25, 0.24), (r + 0.1, 0.36), (r, 0.36), (r, 0.22)], 16, 'oscuro')
            t.torno([(r + 0.03, 0.2), (r + 0.03, 0.23), (0, 0.23)], 16, 'crema')
            with t.con(girar=(0, (35, -50, 110)[i], 0)):
                taco(t, [(-0.13, 0.2, 0.3), (0.13, 0.2, 0.3), (0, 0.2, -0.85), (-0.13, 0.3, 0.3), (0.13, 0.3, 0.3), (0, 0.3, -0.85)], 'oscuro', 0)
    with t.con(mover=(10.6, 2.4, 3.1), girar=(90 - a, 0, 0)):
        for k in range(3):
            caja(t, -0.55, -0.1, -0.95 + k * 0.75, 0.55, 0.2, -0.5 + k * 0.75, ('pantalla', 'oscuro', 'oscuro')[k], 0.05)


def litera(t):
    """Una litera fija: el colchón, la manta y tres cinturones."""
    caja(t, -4.7, 0.3, -4.2, 14.7, 2.9, 3.9, 'grafito', 0.16)                              # el cajón de abajo
    for x0, x1 in ((-4.1, 4.8), (5.2, 14.1)):
        caja(t, x0, 0.8, 3.75, x1, 2.5, 4.1, 'pintura', 0.1)
        manija(t, (x0 + x1) / 2, 1.75, 4.08, 2.4)
    for x in (-3.9, 5.0, 13.9):
        escuadra(t, x, 3.8, ancho=1.3)
    caja(t, -4.8, 2.8, -4.4, 14.8, 3.4, 4.3, 'acero', 0.14)
    caja(t, -4.5, 3.3, -4.0, 14.5, 4.7, 3.9, 'sabana', 0.42, pasos=2)                      # el colchón
    caja(t, 1.5, 3.25, -4.12, 14.55, 5.0, 4.02, 'tela', 0.4, pasos=2)                     # la manta, metida abajo
    caja(t, 0.2, 3.25, -4.15, 2.3, 5.1, 4.05, 'telaClara', 0.35)                          # el doblez
    caja(t, -4.2, 4.4, -2.7, -0.8, 5.9, 2.7, 'sabana', 0.62, pasos=2)                     # la almohada
    for x in (3.6, 7.7, 11.8):                      # los cinturones
        caja(t, x - 0.45, 3.0, -4.24, x + 0.45, 5.12, 4.14, 'correa', 0.1)
        caja(t, x - 0.75, 4.95, 1.0, x + 0.75, 5.28, 2.3, 'aceroClaro', 0.08)
        caja(t, x - 0.6, 2.9, 4.05, x + 0.6, 3.6, 4.45, 'aceroClaro', 0.07)
    taco(t, [(x, y, z) for x in (-5.0, -4.5) for y, z in ((0.1, -4.3), (0.1, 4.2), (8.0, -4.3), (7.0, 4.2), (8.0, 2.2))], 'acero', 0.14)    # la cabecera
    taco(t, [(x, y, z) for x in (14.5, 14.95) for y, z in ((0.1, -4.3), (0.1, 4.2), (6.2, -4.3), (6.0, 4.2))], 'acero', 0.14)
    tubo(t, codos([(4.4, 3.2, -4.15), (4.4, 6.2, -4.15), (12.6, 6.2, -4.15), (12.6, 3.2, -4.15)], 0.7, 3), 0.25, 'aceroClaro', n=8, tapas=False)   # la baranda del fondo
    caja(t, -4.55, 6.6, -2.2, -4.25, 7.3, 1.2, 'luz', 0.08)                                # la luz de leer


def baul(t):
    """El baúl de un tripulante: chapa, tapa chata, dos trabas, y seis pernos al piso."""
    caja(t, -4.3, 0.3, -3.1, 4.3, 4.1, 3.1, 'pintura', 0.16)
    taco(t, [(sx * x, y, sz * z) for sx in (-1, 1) for sz in (-1, 1) for x, y, z in ((4.42, 4.15, 3.22), (4.42, 4.95, 3.22), (4.1, 5.35, 2.9))], 'acero', 0.1)
    caja(t, -3.3, 5.2, -2.2, 3.3, 5.6, 2.2, 'pintura', 0.12)                               # el panel de la tapa
    for x in (-2.4, 0, 2.4):
        caja(t, x - 0.3, 5.5, -1.7, x + 0.3, 5.78, 1.7, 'grafito', 0.07)
    for x in (-2.6, 2.6):                           # las trabas
        caja(t, x - 0.7, 3.2, 3.0, x + 0.7, 4.95, 3.55, 'aceroClaro', 0.09)
        caja(t, x - 0.4, 3.0, 3.4, x + 0.4, 4.1, 3.78, 'oscuro', 0.06)
    for sx in (-1, 1):                              # las cantoneras de abajo y las manijas
        for sz in (-1, 1):
            caja(t, sx * 3.95 - 0.5, 0, sz * 2.75 - 0.5, sx * 3.95 + 0.5, 1.3, sz * 2.75 + 0.5, 'grafito', 0.1)
        with t.con(mover=(sx * 4.3, 2.8, 0), girar=(0, sx * 90, 0)):
            tubo(t, codos([(-1.2, 0, -0.1), (-1.2, 0, 0.38), (1.2, 0, 0.38), (1.2, 0, -0.1)], 0.2, 1), 0.15, 'aceroClaro', n=6, tapas=False)
    caja(t, -0.95, 2.0, 3.0, 0.95, 3.0, 3.2, 'crema', 0.05)
    for x in (-2.6, 0.0, 2.6):
        escuadra(t, x, 3.05, ancho=1.3)
        escuadra(t, x, -3.05, 180, ancho=1.3)


def consola(t):
    """La consola del puente: tres puestos, con las pantallas inclinadas hacia la cámara."""
    perfil_x(t, [(-3.6, 0), (2.4, 0), (2.4, 0.9), (-3.6, 0.9)], -4.5, 24.5, 'oscuro', 0.1)
    cuerpo = [(-3.9, 0.8), (1.8, 0.8), (2.4, 4.6), (4.3, 5.3), (4.3, 6.0), (0.9, 6.7), (-0.9, 9.9), (-2.4, 9.9), (-3.9, 7.6)]
    perfil_x(t, cuerpo, -4.6, 24.6, 'grafito', 0.2)
    for x in (-4.7, 4.95, 15.05, 24.7):              # las costillas que separan los puestos
        perfil_x(t, [(-4.1, 0.0), (2.1, 0.0), (2.75, 4.5), (4.6, 5.2), (4.6, 6.2), (1.15, 6.95), (-0.75, 10.3), (-2.5, 10.3), (-4.1, 7.8)], x - 0.3, x + 0.3, 'acero', 0.1)
    inc = math.degrees(math.atan2(1.8, 3.2))
    for i, (x0, x1) in enumerate(((-4.1, 4.4), (5.5, 14.5), (15.6, 24.1))):
        c, w = (x0 + x1) / 2, (x1 - x0) / 2
        with t.con(mover=(c, 8.3, 0.0), girar=(-inc, 0, 0)):   # la pantalla, con su marco
            caja(t, -w + 0.2, -1.45, -0.3, w - 0.2, 1.5, 0.24, 'oscuro', 0.1)
            partes = ((-w + 0.6, w - 0.6),) if i == 1 else ((-w + 0.6, 0.7), (1.1, w - 0.6)) if i == 0 else ((-w + 0.6, -0.9), (-0.5, w - 0.6))
            for a, b in partes:
                caja(t, a, -1.1, 0.1, b, 1.15, 0.31, 'pantalla', 0)
            if i == 1:                              # el horizonte y la órbita
                correa(t, [(-3.4 + k * 0.62, -0.75 + 1.35 * math.sin((k + 0.5) / 12 * math.pi), 0.32) for k in range(12)], (0, 1, 0), 0.1, 0.06, 'trazo')
                caja(t, -w + 1.0, -0.72, 0.2, w - 1.0, -0.64, 0.35, 'trazo', 0)
            for a, b in partes if i != 1 else ():
                for k in range(4):                  # renglones
                    largo = (b - a - 0.7) * (0.9, 0.55, 0.75, 0.4)[(k + i) % 4]
                    caja(t, a + 0.35, 0.66 - k * 0.48, 0.2, a + 0.35 + largo, 0.78 - k * 0.48, 0.35, 'trazo', 0)
        with t.con(mover=(c, 6.35, 2.6), girar=(11.6, 0, 0)):   # el tablero de mandos
            caja(t, -w + 0.4, -0.2, -1.2, w - 0.4, 0.14, 1.25, 'acero', 0.07)
            for f in range(2):
                for k in range(5):
                    caja(t, -w + 0.9 + k * 0.95, 0.1, -0.85 + f * 0.95, -w + 1.6 + k * 0.95, 0.3, -0.25 + f * 0.95, 'crema' if (k + f + i) % 4 == 0 else 'oscuro', 0)
            with t.con(mover=(w - 1.9, 0.1, 0)):    # una palanca
                caja(t, -0.9, 0, -0.9, 0.9, 0.14, 0.9, 'oscuro', 0.05)
                barra(t, (0, 0, 0), (0, 1.0, 0.25), 0.16, 'aceroClaro', n=6, tapas=False)
                with t.con(mover=(0, 1.0, 0.25)):
                    t.torno([(0.15, -0.2), (0.36, 0.0), (0.36, 0.3), (0.2, 0.5), (0, 0.52)], 8, 'goma')
        caja(t, x0 + 1.0, 1.5, 1.7, x1 - 1.0, 3.9, 2.35, 'pintura', 0.1)                    # la tapa de servicio
        escuadra(t, c - 2.6, 2.3, ancho=1.3)
        escuadra(t, c + 2.6, 2.3, ancho=1.3)


def lampara(t):
    """Un artefacto de luz con su rejilla: de techo, de pared o de piso."""
    chapa(t, ochava(4.0, 4.0, 1.3), 0, 0.35, 'grafito', 0.1)
    pernos(t, [(sx * 3.05, sz * 3.05) for sx in (-1, 1) for sz in (-1, 1)], 0.35, r=0.28, h=0.24)
    t.torno([(3.3, 0.3), (3.3, 0.9), (2.9, 1.5), (2.75, 1.6), (0, 1.6)], 20, 'acero')
    t.torno([(2.35, 1.5), (2.4, 3.0), (2.2, 3.9), (1.6, 4.5), (0, 4.8)], 16, 'luz')
    aro(t, (0, 2.9, 0), 2.78, 0.2, 'aceroClaro', n=20, m=6)
    for i in range(5):                              # cinco varillas hasta un casquete: nunca dos en cruz
        g = math.radians(18 + i * 72)
        u = Vector((math.sin(g), 0, math.cos(g)))
        tubo(t, curva([u * d + Vector((0, y, 0)) for d, y in ((2.75, 1.2), (2.8, 2.9), (2.55, 4.1), (1.85, 4.95), (1.0, 5.3))], 2), 0.19, 'aceroClaro', n=6, tapas=False)
    t.torno([(0, 4.95), (1.3, 4.95), (1.45, 5.1), (1.45, 5.3), (1.25, 5.5), (0, 5.6)], 14, 'aceroClaro')


# ---------- la carga suelta ----------

def zuncho(t, x, lado, y0, y1, r, mat='correa', ancho=0.9):
    """Una correa que da toda la vuelta a un cajón, con su hebilla arriba."""
    k = lado - r
    vuelta = [(x, y0, k), (x, y0 + r, lado), (x, y1 - r, lado), (x, y1, k), (x, y1, -k), (x, y1 - r, -lado), (x, y0 + r, -lado), (x, y0, -k)]
    correa(t, vuelta + [vuelta[0]], (1, 0, 0), ancho, 0.2, mat)
    caja(t, x - ancho * 0.8, y1 - 0.15, 0.7, x + ancho * 0.8, y1 + 0.2, 1.9, 'aceroClaro', 0.07)


def bulto_a(t):
    """Un contenedor duro, de los que ruedan por la sala. Tiene una esquina hundida."""
    def golpe(x, y, z):
        return (x - 0.7, y - 0.65, z - 0.45) if x > 0 and y > 3 and z > 0 else (x, y, z)
    taco(t, [golpe(sx * 3.68, y, sz * 3.68) for sx in (-1, 1) for sz in (-1, 1) for y in (0.2, 6.75)], 'pintura', 0.22)
    for g in range(4):                              # los paneles en relieve
        with t.con(girar=(0, g * 90, 0)):
            for x0, x1 in ((-2.5, -0.35), (0.35, 2.5)):
                hundido = (g == 0 and x0 > 0) or (g == 1 and x0 < 0)
                caja(t, x0, 1.3, 3.3, x1, 4.4 if hundido else 5.6, 3.82 if not hundido else 3.74, 'acero', 0.1)
    for sx in (-1, 1):
        for sz in (-1, 1):
            for y0, y1, y2 in ((0, 1.25, 0.0), (7.0, 5.75, 7.0)):
                roto = sx > 0 and sz > 0 and y2 > 5
                pts = [(sx * x, y, sz * z) for x, z in ((3.9, 3.55), (3.55, 3.9), (3.9, 2.7), (2.7, 3.9), (2.7, 2.7)) for y in (y0, y1)]
                with t.con(mover=(-0.42, -0.42, -0.25) if roto else (0, 0, 0), girar=(3, 4, -5) if roto else (0, 0, 0)):
                    taco(t, pts, 'grafito', 0.1)
    for x in (-1.45, 1.45):
        zuncho(t, x, 3.92, 0.1, 6.86, 0.35)
    for x, y, g, l in ((-2.0, 2.3, 38, 2.0), (2.35, 3.4, 62, 1.3)):                        # los rayones
        with t.con(mover=(x, y, 3.82), girar=(0, 0, g)):
            taco(t, [(-l / 2, 0, -0.1), (l / 2, 0, -0.1), (0, 0.06, -0.1), (0.2, -0.05, -0.1), (0, 0, 0.03)], 'aceroClaro', 0)


def bulto_b(t):
    """Un cajón de chapa y listones, con la tapa floja de un lado y sus correas."""
    taco(t, [(sx * 3.5, y, sz * 3.5) for sx in (-1, 1) for sz in (-1, 1) for y in (0.3, 5.6)], 'lona', 0.16)
    with t.con(mover=(0, 5.9, 0), girar=(1.5, 0, -2.0)):   # la tapa, apenas torcida
        caja(t, -3.8, -0.45, -3.75, 3.8, 0.45, 3.75, 'acero', 0.18)
        for x in (-2.2, 2.2):
            caja(t, x - 0.5, 0.35, -3.5, x + 0.5, 0.68, 3.5, 'grafito', 0.08)
        for z in (-3.0, 3.0):
            for x in (-3.2, 3.2):
                perno(t, x, 0.45, z, 0.24, 0.12)
    for sx in (-1, 1):                              # los cantos, las patas y los listones
        for sz in (-1, 1):
            taco(t, [(sx * x, y, sz * z) for y in (0, 5.5) for x, z in ((3.9, 3.6), (3.6, 3.9), (3.9, 2.7), (2.7, 3.9), (2.7, 2.7))], 'grafito', 0.1)
    for g in range(4):
        with t.con(girar=(0, g * 90, 0)):
            caja(t, -3.0, 0.5, 3.4, 3.0, 1.35, 3.82, 'grafito', 0.1)
            caja(t, -3.0, 4.5, 3.4, 3.0, 5.3, 3.82, 'grafito', 0.1)
            if g != 1:
                caja(t, -1.75, 2.0, 3.45, 1.75, 3.9, 3.66, ('crema', 'grafito', 'grafito', 'grafito')[g], 0.06)
            if g == 0:
                for k in range(3):
                    caja(t, -1.35, 3.4 - k * 0.5, 3.6, (1.2, 0.3, 0.8)[k], 3.58 - k * 0.5, 3.7, 'oscuro', 0)
    with t.con(girar=(0, 90, 0)):                   # una abolladura, en la cara que quedó sin placa
        t.bloque([(math.sin(i / 7 * TAU) * (1.5 + 0.35 * (i % 2)), 2.9 + math.cos(i / 7 * TAU) * (0.9 + 0.2 * (i % 3)), 3.58) for i in range(7)] + [(0.2, 2.8, 3.52)], 'tiznado')
    with t.con(girar=(0, 90, 0)):
        for x in (-1.9, 1.9):
            zuncho(t, x, 3.96, 0.25, 6.72, 0.5, ancho=0.8)


# ---------- el racimo ----------

def racimo_base(t):
    """La costra con la que se prenden al casco: una loma de carne seca, tapada de cascarones que se
    enciman, y las raíces que muerden la chapa. Encima van los bichos, que pone el juego."""
    r = random.Random('racimo')

    def borde(a):
        return 9.7 + 1.1 * math.sin(a * 2 + 0.7) + 1.0 * math.sin(a * 3 + 2.1) + 0.5 * math.sin(a * 7)

    def alto(x, z):
        u = math.hypot(x, z) / borde(math.atan2(x, z))
        return 4.7 * max(0.0, 1 - u ** 2.1) * (1 + 0.55 * noise.noise(Vector((x * 0.2, z * 0.2, 4.2)))) - 0.5 * min(1.0, u) ** 4

    def normal(x, z, e=0.5):
        return Vector((alto(x - e, z) - alto(x + e, z), 2 * e, alto(x, z - e) - alto(x, z + e))).normalized()

    filas = [[(math.sin(i / 24 * TAU) * borde(i / 24 * TAU) * u, 0, math.cos(i / 24 * TAU) * borde(i / 24 * TAU) * u) for i in range(24)] for u in (0.02, 0.3, 0.55, 0.76, 0.91, 1.0)]
    t.malla([[(x, alto(x, z), z) for x, _, z in f] for f in filas], 'veta', abierta=True, ref=(0, -9, 0), filo=70)
    lugares = [(0.3, -0.4, 2.9)]
    for cuantos, d, w in ((6, 0.4, 2.85), (11, 0.69, 2.5), (17, 0.93, 1.9)):                 # los cascarones, del medio al borde
        for i in range(cuantos):
            a = (i + r.uniform(-0.25, 0.25) + d) / cuantos * TAU
            b = borde(a) * (d + r.uniform(-0.05, 0.05))
            lugares.append((math.sin(a) * b, math.cos(a) * b, w * r.uniform(0.78, 1.2)))
    for k, (x, z, w) in enumerate(lugares):
        afuera = Vector((x, 0, z)).normalized() * -0.16                                     # cada uno pisa al de más abajo
        n = (normal(x, z) + afuera + Vector((r.uniform(-0.16, 0.16), 0, r.uniform(-0.16, 0.16)))).normalized()
        lados, g0 = r.choice((6, 7)), r.random() * TAU
        canto = [(math.cos(g0 + i / lados * TAU) * w * q, math.sin(g0 + i / lados * TAU) * w * q) for i in range(lados) for q in [r.uniform(0.82, 1.16)]]
        sube, dx, dz = 0.25 + w * r.uniform(0.12, 0.3), r.uniform(-0.25, 0.25) * w, r.uniform(-0.25, 0.25) * w
        with hacia(t, Vector((x, alto(x, z), z)), n):
            t.bloque([(p, -0.5, q) for p, q in canto] + [(p * 0.93, 0.18, q * 0.93) for p, q in canto] + [(p * 0.5 + dx, sube, q * 0.5 + dz) for p, q in canto], 'quitina' if k % 3 == 0 else 'costra', bisel=0, filo=33)
    for i in range(12):                             # las raíces: salen de abajo de los cascarones y se aplastan contra el casco
        a = (i + r.uniform(-0.3, 0.3)) / 12 * TAU
        desde, largo = borde(a) * 0.72, r.choice((1.4, 2.0, 2.8, 3.6))
        tuerce, g = r.uniform(-0.16, 0.16), r.uniform(0.55, 1.05)
        pts = []
        for k in range(6):
            u = k / 5
            b, d = a + tuerce * u * u + 0.035 * math.sin(k * 2.3 + i), desde + (borde(a) * 0.28 + largo) * u
            x, z = math.sin(b) * d, math.cos(b) * d
            pts.append((x, max(0.0, alto(x, z)) + 0.08 + g * 0.5 * min(u * 3, 1.3 - u) - (0.9 if k == 0 else 0), z))
        tubo(t, pts, [g, g * 1.05, g * 0.85, g * 0.72, g * 0.45, g * 0.14], 'costra' if i % 3 else 'quitina', n=5, filo=75)
        if i % 2 == 0:                              # una rama
            p = Vector(pts[3])
            b = a + (0.5 if tuerce < 0 else -0.5)
            q = p + Vector((math.sin(b), 0, math.cos(b))) * r.uniform(1.4, 2.4)
            medio = p.lerp(q, 0.55) + Vector((0, 0.15, 0))
            tubo(t, [p, medio, (q.x, 0.05, q.z)], [g * 0.5, g * 0.38, g * 0.1], 'costra', n=4, filo=95)


MODELOS = (agarradera, agarradera_rota, agarradera_nueva, manivela, compuerta_hoja, marco_pozo, timon, mesa, cocina, alacena, estante, bidon, red, banco, torno, panel, litera, baul, consola, lampara, bulto_a, bulto_b, racimo_base)
SUELTOS = ('bulto_a', 'bulto_b', 'compuerta_hoja', 'marco_pozo')      # no tienen piso debajo que les haga sombra


if __name__ == '__main__':
    todos = {f.__name__: f for f in MODELOS}
    if '--lista' in sys.argv:
        print(' '.join(todos))
        sys.exit()
    for n in [a for a in sys.argv[1:] if a in todos] or todos:
        taller = Astillero()
        todos[n](taller)
        taller.guardar(n, n not in SUELTOS)
