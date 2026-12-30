"""Taller de piezas en Blender: las fichas 3D del tablero, talladas "en madera".

Cada pieza se arma con tacos facetados y partes torneadas, se bisela, se le da un
material de madera pintada (la veta es del taco entero y asoma bajo la pintura, sobre
todo en los cantos), se le hornea en una textura la pintura con la luz del cielo (la
sombra de los huecos) y se exporta como un módulo de JavaScript que el juego carga tal
cual. La luz que viene de un lado la pone el juego, así la pieza puede mirar para
cualquier parte.

Las medidas van en décimas de casilla, con y hacia arriba y el frente en +z, igual que
en el juego. Necesita el módulo bpy (pip install bpy).
"""
import base64
import contextlib
import io
import math
import os
import struct

import bpy  # primero: es el que trae bmesh y mathutils
import bmesh  # noqa: E402, I001
from mathutils import Matrix, Vector  # noqa: E402

TAU = math.tau


def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def color(h):
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (1, 3, 5)) + (1.0,)


def suave(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def rrect(x0, y0, x1, y1, r, n=3):
    """Rectángulo de puntas redondeadas, en sentido antihorario. El radio no pasa de casi la
    mitad del lado más corto: si no, el contorno se cruza y la malla queda doblada."""
    r = min(r, 0.46 * min(abs(x1 - x0), abs(y1 - y0)))
    pts = []
    for cx, cy, a0 in ((x1 - r, y0 + r, -90), (x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90), (x0 + r, y0 + r, 180)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    return pts


class Taller:
    MADERA = ('#d9a56e', '#8a5a36')          # el taco: madera clara y sus hebras

    def __init__(self, paleta):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.sc = bpy.context.scene
        self.pila = [Matrix.Identity(4)]
        self.objs = []
        self.paleta = paleta
        self.mats = {}

    # ---------- dónde se talla ----------

    @contextlib.contextmanager
    def con(self, mover=(0, 0, 0), girar=(0, 0, 0), espejo=False, escala=1.0):
        m = Matrix.Translation(mover)
        m = m @ Matrix.Rotation(math.radians(girar[1]), 4, 'Y') @ Matrix.Rotation(math.radians(girar[0]), 4, 'X') @ Matrix.Rotation(math.radians(girar[2]), 4, 'Z')
        if escala != 1.0:
            m = m @ Matrix.Scale(escala, 4)
        if espejo:
            m = m @ Matrix.Scale(-1, 4, (1, 0, 0))
        self.pila.append(self.pila[-1] @ m)
        try:
            yield
        finally:
            self.pila.pop()

    def P(self, p):
        v = self.pila[-1] @ Vector((p[0], p[1], p[2]))
        return Vector((v.x, -v.z, v.y))

    # ---------- materiales ----------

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

        def mezcla(a, b, f, tipo='MIX'):
            n = N('ShaderNodeMix')
            n.data_type = 'RGBA'
            n.blend_type = tipo
            for dato, i in ((f, 0), (a, 6), (b, 7)):
                if hasattr(dato, 'links'):
                    L(dato, n.inputs[i])
                elif i == 0:
                    n.inputs[0].default_value = dato
                else:
                    n.inputs[i].default_value = dato
            return n.outputs[2]

        def rampa(entrada, puntos):
            n = N('ShaderNodeValToRGB')
            cr = n.color_ramp
            while len(cr.elements) < len(puntos):
                cr.elements.new(0.5)
            for e, (pos, v) in zip(cr.elements, puntos):
                e.position = pos
                e.color = (v, v, v, 1)
            L(entrada, n.inputs[0])
            return n.outputs[0]

        out, bsdf, tc = N('ShaderNodeOutputMaterial'), N('ShaderNodeBsdfPrincipled'), N('ShaderNodeTexCoord')
        L(bsdf.outputs[0], out.inputs[0])
        # la veta: anillos finos alrededor de un eje vertical que pasa por fuera de la pieza,
        # hebras estiradas a lo largo y manchas anchas de tono
        mp = N('ShaderNodeMapping')
        mp.inputs['Location'].default_value = (8.5, -4.5, 0)
        L(tc.outputs['Object'], mp.inputs[0])
        wv = N('ShaderNodeTexWave')
        wv.wave_type, wv.rings_direction, wv.wave_profile = 'RINGS', 'Z', 'SAW'
        wv.inputs['Scale'].default_value = 1.35
        wv.inputs['Distortion'].default_value = 3.5
        wv.inputs['Detail'].default_value = 2
        wv.inputs['Detail Scale'].default_value = 0.35
        L(mp.outputs[0], wv.inputs[0])
        anillos = rampa(wv.outputs['Fac'] if 'Fac' in wv.outputs else wv.outputs[1], [(0, 0), (0.5, 0.06), (0.8, 0.3), (0.94, 1), (1, 0.45)])

        def ruido(escala, tam, puntos):
            m2 = N('ShaderNodeMapping')
            m2.inputs['Scale'].default_value = escala
            L(tc.outputs['Object'], m2.inputs[0])
            nz = N('ShaderNodeTexNoise')
            nz.inputs['Scale'].default_value = tam
            nz.inputs['Detail'].default_value = 3
            L(m2.outputs[0], nz.inputs[0])
            return rampa(nz.outputs[0], puntos)

        hebras = ruido((11, 11, 0.4), 2, [(0.45, 0), (0.75, 1)])
        manchas = ruido((1, 1, 0.12), 0.7, [(0.3, 0), (0.75, 1)])
        veta = mezcla(mezcla(mezcla((0, 0, 0, 1), anillos, 0.6), hebras, 0.22, 'ADD'), manchas, 0.18, 'ADD')
        claro, oscuro = color(self.MADERA[0]), color(self.MADERA[1])
        madera = mezcla(claro, oscuro, mezcla((0, 0, 0, 1), veta, 0.85))
        # la pintura tapa, pero la veta se le nota y en los cantos se gasta
        pintada = mezcla(madera, color(d['color']), d.get('cubre', 0.8))
        pintada = mezcla(pintada, tuple(d.get('hebra', (0.5, 0.36, 0.27))) + (1,), mezcla((0, 0, 0, 1), veta, d.get('veta', 0.5)), 'MULTIPLY')
        ao = N('ShaderNodeAmbientOcclusion')
        ao.inside, ao.samples = True, 8
        ao.inputs['Distance'].default_value = 0.08
        canto = rampa(ao.outputs['AO'], [(0.3, 0), (0.85, 1)])
        final = mezcla(pintada, mezcla(madera, (1, 1, 1, 1), 0.1), mezcla((0, 0, 0, 1), canto, d.get('gasto', 0.4)))
        L(final, bsdf.inputs['Base Color'])
        bsdf.inputs['Roughness'].default_value = d.get('rugoso', 0.55)
        bp = N('ShaderNodeBump')
        bp.inputs['Strength'].default_value = d.get('relieve', 0.1)     # 0: pintura lisa, sin el relieve de la veta
        bp.inputs['Distance'].default_value = 0.03
        L(veta, bp.inputs['Height'])
        L(bp.outputs[0], bsdf.inputs['Normal'])
        self.mats[nombre] = m
        return m

    # ---------- objetos ----------

    def obj(self, bm, mat, liso=False, bisel=0.0, grosor=0.0, ref=None, angulo=28, sub=0):
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if ref is not None:
            r = self.P(ref)
            if sum(f.normal.dot(f.calc_center_median() - r) * f.calc_area() for f in bm.faces) < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces)
        me = bpy.data.meshes.new(mat)
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(mat, me)
        self.sc.collection.objects.link(ob)
        me.materials.append(self.mat(mat))
        me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
        if grosor:
            m = ob.modifiers.new('grosor', 'SOLIDIFY')
            m.thickness, m.offset = grosor, -1
        if sub:
            m = ob.modifiers.new('sub', 'SUBSURF')
            m.levels = m.render_levels = sub
        if bisel:
            m = ob.modifiers.new('bisel', 'BEVEL')
            m.width, m.segments, m.limit_method, m.angle_limit = bisel, 2, 'ANGLE', math.radians(angulo)
        if not liso:
            m = ob.modifiers.new('normales', 'WEIGHTED_NORMAL')
            m.weight, m.keep_sharp = 80, False
        self.objs.append(ob)
        return ob

    def bloque(self, pts, mat, bisel=0.07, **o):
        """Taco: el casco convexo de unos puntos."""
        bm = bmesh.new()
        vs = [bm.verts.new(self.P(p)) for p in pts]
        r = bmesh.ops.convex_hull(bm, input=vs)
        sobra = list({g for g in r['geom_interior'] + r['geom_unused'] if isinstance(g, bmesh.types.BMVert)})
        if sobra:
            bmesh.ops.delete(bm, geom=sobra, context='VERTS')
        bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(2), verts=bm.verts, edges=bm.edges)
        return self.obj(bm, mat, bisel=bisel, **o)

    def placa(self, poly, z0, z1, mat, **o):
        return self.bloque([(x, y, z0) for x, y in poly] + [(x, y, z1) for x, y in poly], mat, **o)

    def tramo(self, anillos, mat, tapas=True, **o):
        """Une anillos de puntos (todos con la misma cantidad)."""
        bm = bmesh.new()
        R = [[bm.verts.new(self.P(p)) for p in a] for a in anillos]
        m = len(R[0])
        for k in range(len(R) - 1):
            for i in range(m):
                try:
                    bm.faces.new((R[k][i], R[k][(i + 1) % m], R[k + 1][(i + 1) % m], R[k + 1][i]))
                except ValueError:
                    pass
        if tapas:
            for a in (R[0], R[-1]):
                try:
                    bm.faces.new(a)
                except ValueError:
                    pass
        return self.obj(bm, mat, **o)

    def torno(self, perfil, n, mat, ex=1, ez=1, fase=0, **o):
        """Gira un perfil [(r, y), …] alrededor del eje y."""
        bm = bmesh.new()
        R = []
        for r, y in perfil:
            if r < 1e-6:
                R.append([bm.verts.new(self.P((0, y, 0)))])
            else:
                R.append([bm.verts.new(self.P((math.sin(math.radians(fase) + i / n * TAU) * r * ex, y, math.cos(math.radians(fase) + i / n * TAU) * r * ez))) for i in range(n)])
        for a, b in zip(R, R[1:]):
            for i in range(n):
                j = (i + 1) % n
                if len(a) == 1 and len(b) == 1:
                    continue
                if len(a) == 1:
                    bm.faces.new((a[0], b[i], b[j]))
                elif len(b) == 1:
                    bm.faces.new((a[i], a[j], b[0]))
                else:
                    bm.faces.new((a[i], a[j], b[j], b[i]))
        return self.obj(bm, mat, **o)

    def malla(self, pts, mat, cerrada=True, **o):
        """Una grilla de puntos pts[fila][columna]."""
        bm = bmesh.new()
        G = [[bm.verts.new(self.P(p)) for p in fila] for fila in pts]
        cols = len(G[0])
        for v in range(len(G) - 1):
            for u in range(cols if cerrada else cols - 1):
                u1 = (u + 1) % cols
                try:
                    bm.faces.new((G[v][u], G[v][u1], G[v + 1][u1], G[v + 1][u]))
                except ValueError:
                    pass
        return self.obj(bm, mat, **o)

    def mechon(self, est, mat, centro=(0, 0, 0), fondo=0.5, **o):
        """Lonja facetada que sigue [(x, y, z, ancho, grosor), …] y termina en punta."""
        anillos = []
        c = Vector(centro)
        for k, e in enumerate(est):
            p = Vector(e[:3])
            t = (Vector(est[min(len(est) - 1, k + 1)][:3]) - Vector(est[max(0, k - 1)][:3])).normalized()
            f = p - c
            f = (f - t * f.dot(t)).normalized()
            lado, w, g = t.cross(f), e[3] / 2, e[4]
            anillos.append([p - lado * w, p + f * g, p + lado * w, p - f * g * fondo])
        return self.tramo(anillos, mat, **o)

    def cinta(self, niveles, m, mat, grosor=0.4, **o):
        """Banda que rodea el eje y sin cerrarse: niveles [(y, rx, rz, a0, a1), …]."""
        bm = bmesh.new()
        R = [[bm.verts.new(self.P((math.sin(math.radians(a0 + (a1 - a0) * i / m)) * rx, y, math.cos(math.radians(a0 + (a1 - a0) * i / m)) * rz))) for i in range(m + 1)] for y, rx, rz, a0, a1 in niveles]
        for a, b in zip(R, R[1:]):
            for i in range(m):
                bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
        medio = (0, (niveles[0][0] + niveles[-1][0]) / 2, 0)
        return self.obj(bm, mat, grosor=grosor, ref=medio, **o)

    def calco(self, sup, contorno, mat, alto=0.04, anillos=3, **o):
        """Incrustación que copia una superficie sup(x, y) -> z y sobresale un poco."""
        bm = bmesh.new()
        cx = sum(p[0] for p in contorno) / len(contorno)
        cy = sum(p[1] for p in contorno) / len(contorno)
        giros = [(a[0] - cx) * (b[1] - cy) - (b[0] - cx) * (a[1] - cy) for a, b in zip(contorno, contorno[1:] + contorno[:1])]
        if min(giros) < 1e-6 and max(giros) > -1e-6:
            # desde el medio no se ve todo el borde (un galón, una cruz, un flequillo): achicarlo
            # hacia el centro lo cruzaría, y la malla quedaría doblada
            self._relleno(bm, sup, contorno, alto)
            return self.obj(bm, mat, liso=True, grosor=alto + 0.07, ref=(cx, cy, sup(cx, cy) - 1), bisel=o.pop('bisel', 0.014), **o)
        V = lambda x, y: bm.verts.new(self.P((x, y, sup(x, y) + alto)))
        R = [[V(cx + (x - cx) * (1 - k / anillos), cy + (y - cy) * (1 - k / anillos)) for x, y in contorno] for k in range(anillos)]
        c, m = V(cx, cy), len(contorno)
        for a, b in zip(R, R[1:]):
            for i in range(m):
                bm.faces.new((a[i], a[(i + 1) % m], b[(i + 1) % m], b[i]))
        for i in range(m):
            bm.faces.new((R[-1][i], R[-1][(i + 1) % m], c))
        return self.obj(bm, mat, liso=True, grosor=alto + 0.07, ref=(cx, cy, sup(cx, cy) - 1), bisel=o.pop('bisel', 0.014), **o)

    def _relleno(self, bm, sup, contorno, alto, paso=0.16):
        """La cara de un calco de cualquier forma: triángulos parejos por dentro del contorno,
        separados de la superficie a lo largo de su normal."""
        from mathutils.geometry import delaunay_2d_cdt, intersect_point_line

        borde = []
        for a, b in zip(contorno, contorno[1:] + contorno[:1]):
            a, b = Vector(a), Vector(b)
            n = max(1, round((b - a).length / paso))
            borde += [a.lerp(b, i / n) for i in range(n)]
        pares = list(zip(borde, borde[1:] + borde[:1]))
        x0, x1 = min(p.x for p in borde), max(p.x for p in borde)
        y0, y1 = min(p.y for p in borde), max(p.y for p in borde)

        def lejos(p):
            for a, b in pares:
                q, k = intersect_point_line(p, a, b)
                if (p - q.to_2d() if 0 <= k <= 1 else p - (a if k < 0 else b)).length < paso * 0.5:
                    return False
            return True

        sueltos = [Vector((x0 + paso * (i + 0.5 * (j % 2)), y0 + paso * j)) for j in range(int((y1 - y0) / paso) + 2) for i in range(int((x1 - x0) / paso) + 2)]
        verts, _, caras, *_ = delaunay_2d_cdt(borde + [p for p in sueltos if lejos(p)], [], [list(range(len(borde)))], 1, 1e-5)
        e = 0.01
        V = []
        for p in verts:
            zx = (sup(p.x + e, p.y) - sup(p.x - e, p.y)) / (2 * e)
            zy = (sup(p.x, p.y + e) - sup(p.x, p.y - e)) / (2 * e)
            V.append(bm.verts.new(self.P((p.x, p.y, sup(p.x, p.y) + alto * min(2.5, math.sqrt(1 + zx * zx + zy * zy))))))
        for c in caras:
            bm.faces.new([V[i] for i in c])
        bmesh.ops.delete(bm, geom=[v for v in V if not v.link_faces], context='VERTS')

    def melena(self, centro, radios, valles, puntas, mat, inclin=(24, 6), lomo=1.13, grosor=0.6, pol0=10, K=3, bisel=0.08):
        """Casco de mechones que bajan desde la coronilla, cada uno un taco con su lomo,
        encimados como tejas, que termina en punta.

        valles: [(azimut, hasta), …] en grados, dando la vuelta (0 = frente); puntas:
        dónde termina el mechón que va de cada valle al siguiente.
        """
        tau, rho = math.radians(inclin[0]), math.radians(inclin[1])
        c = Vector(centro)

        def S(az, pol, k=1.0):
            a, p = math.radians(az), math.radians(pol)
            x, y, z = math.sin(p) * math.sin(a), math.cos(p), math.sin(p) * math.cos(a)
            y, z = y * math.cos(tau) + z * math.sin(tau), -y * math.sin(tau) + z * math.cos(tau)
            x, y = x * math.cos(rho) - y * math.sin(rho), x * math.sin(rho) + y * math.cos(rho)
            return Vector((centro[0] + x * radios[0] * k, centro[1] + y * radios[1] * k, centro[2] + z * radios[2] * k))

        def dentro(p, g):
            d = Vector(p) - c
            return c + d * max(0.2, 1 - g / d.length)

        n = len(valles)
        fila = lambda az, fin, k: [S(az, pol0 + (fin - pol0) * i / K, k) for i in range(K + 1)]
        for g in range(n):
            (a0, f0), (a1, f1) = valles[g], valles[(g + 1) % n]
            if a1 < a0:
                a1 += 360
            A, Bv, R = fila(a0, f0, 1), fila(a1, f1, 1), fila((a0 + a1) / 2, (f0 + f1) / 2 + 5, lomo)
            T = Vector(puntas[g])
            pts = A + Bv + R + [T, dentro(T, grosor * 0.8), dentro(A[K], grosor), dentro(Bv[K], grosor), dentro(R[K], grosor * 1.4), dentro(R[0], 1.2)]
            self.bloque([tuple(p) for p in pts], mat, bisel=bisel)

    # ---------- luz, fotos, horneado ----------

    def iluminar(self):
        sc = self.sc
        sc.render.engine = 'CYCLES'
        sc.cycles.device = 'CPU'
        sc.view_settings.view_transform = 'Standard'
        try:
            sc.view_settings.look = 'None'
        except Exception:
            pass
        w = bpy.data.worlds.new('cielo')
        sc.world = w
        try:
            w.use_nodes = True
        except Exception:
            pass
        bg = w.node_tree.nodes.get('Background') or w.node_tree.nodes.new('ShaderNodeBackground')
        if not bg.outputs[0].links:
            salida = w.node_tree.nodes.get('World Output') or w.node_tree.nodes.new('ShaderNodeOutputWorld')
            w.node_tree.links.new(bg.outputs[0], salida.inputs[0])
        bg.inputs[0].default_value = (0.86, 0.9, 1, 1)
        bg.inputs[1].default_value = 0.65
        self.cielo, self.soles = bg, []
        for nombre, d, fuerza, ang, tinte in (('clave', (-0.5, 0.62, 0.66), 2.2, 28, (1, 0.96, 0.9)), ('relleno', (0.8, 0.3, -0.35), 0.5, 60, (0.85, 0.9, 1))):
            l = bpy.data.lights.new(nombre, 'SUN')
            l.energy, l.angle, l.color = fuerza, math.radians(ang), tinte
            o = bpy.data.objects.new(nombre, l)
            o.rotation_euler = Vector((d[0], -d[2], d[1])).to_track_quat('Z', 'Y').to_euler()
            sc.collection.objects.link(o)
            self.soles.append(o)
        # el piso, para que la peana tenga su sombra de apoyo
        bm = bmesh.new()
        bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=40)
        me = bpy.data.meshes.new('piso')
        bm.to_mesh(me)
        bm.free()
        piso = bpy.data.objects.new('piso', me)
        piso.location.z = self.suelo
        m = bpy.data.materials.new('piso')
        try:
            m.use_nodes = True
        except Exception:
            pass
        m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.2, 0.22, 0.25, 1)
        me.materials.append(m)
        sc.collection.objects.link(piso)
        self.piso = piso

    def foto(self, ruta, giro=0, cabeceo=10, dist=62, centro=(0, 7.4, 0), tam=(440, 640), muestras=40, fov=20):
        sc = self.sc
        cam = bpy.data.objects.get('camara')
        if not cam:
            cam = bpy.data.objects.new('camara', bpy.data.cameras.new('camara'))
            sc.collection.objects.link(cam)
            sc.camera = cam
        a, b = math.radians(giro), math.radians(cabeceo)
        ojo = Vector((centro[0] + math.sin(a) * math.cos(b) * dist, centro[1] + math.sin(b) * dist, centro[2] + math.cos(a) * math.cos(b) * dist))
        loc, tgt = Vector((ojo.x, -ojo.z, ojo.y)), Vector((centro[0], -centro[2], centro[1]))
        cam.location = loc
        cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        cam.data.angle = math.radians(fov)
        cam.data.clip_end = max(500, dist * 2)
        self.piso.hide_render = True
        sc.render.film_transparent = True
        sc.render.resolution_x, sc.render.resolution_y = tam
        sc.cycles.samples = muestras
        try:
            sc.cycles.use_denoising = True
        except Exception:
            pass
        sc.render.image_settings.file_format = 'PNG'
        sc.render.filepath = ruta
        bpy.ops.render.render(write_still=True)
        self.piso.hide_render = False

    def fundir(self):
        """Aplica los modificadores y junta todo en una sola malla."""
        dg = bpy.context.evaluated_depsgraph_get()
        for ob in self.objs:
            me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
            ob.modifiers.clear()
            ob.data = me
        with bpy.context.temp_override(active_object=self.objs[0], object=self.objs[0], selected_editable_objects=self.objs, selected_objects=self.objs):
            bpy.ops.object.join()
        self.pieza = self.objs[0]
        self.objs = [self.pieza]
        return self.pieza

    # Con True, podar saca solo las caras tapadas. Sin eso se lleva también las que tienen
    # todos los vértices en caras tapadas: un asta fina con las dos puntas metidas en otra
    # cosa desaparece entera. Las piezas de antes se hornearon sin esto y quedan como están.
    poda_exacta = False
    # A qué altura queda el piso: lo de más abajo no se ve. Casi todas las piezas están
    # paradas en 0; las que van montadas en algo, o levantadas, lo dicen.
    suelo = 0.0

    def podar(self, rayos=40):
        """Saca las caras que no se ven desde ningún lado (las que quedaron adentro de otro
        taco o contra el piso): no gastan textura ni triángulos."""
        from mathutils.bvhtree import BVHTree

        ob = self.pieza
        me = ob.data
        arbol = BVHTree.FromPolygons([v.co for v in me.vertices], [p.vertices for p in me.polygons])
        aureo = math.pi * (3 - math.sqrt(5))
        fuera = []
        for p in me.polygons:
            n = p.normal
            cs = [me.vertices[i].co for i in p.vertices]
            if max(c.z for c in cs) < self.suelo + 0.02:   # apoyada en el piso
                fuera.append(p.index)
                continue
            t = n.orthogonal().normalized()
            b = n.cross(t)
            # también bien contra las puntas y los filos: si de una cara asoma apenas una esquina, sacarla
            # dejaría un agujero
            puntos = [p.center] + [p.center.lerp(c, k) for k in (0.7, 0.97) for c in cs] + [p.center.lerp((a + b) / 2, 0.97) for a, b in zip(cs, cs[1:] + cs[:1])]
            visto = False
            for k, o in enumerate(puntos):
                o = o + n * 0.01
                for i in range(rayos):
                    y = 1 - (i + 0.5) / rayos              # reparte los rayos por la media esfera
                    r, a = math.sqrt(1 - y * y), i * aureo + k
                    if arbol.ray_cast(o, n * y + t * (math.cos(a) * r) + b * (math.sin(a) * r))[0] is None:
                        visto = True
                        break
                if visto:
                    break
            if not visto:
                fuera.append(p.index)
        if self.poda_exacta:
            bm = bmesh.new()
            bm.from_mesh(me)
            bm.faces.ensure_lookup_table()
            bmesh.ops.delete(bm, geom=[bm.faces[i] for i in fuera], context='FACES')
            bm.to_mesh(me)
            bm.free()
            return len(fuera)
        for p in me.polygons:
            p.select = False
        for e in me.edges:
            e.select = False
        for v in me.vertices:
            v.select = False
        for i in fuera:
            me.polygons[i].select = True
        self._activar(ob)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_mode(type='FACE')
        bpy.ops.mesh.delete(type='FACE')
        bpy.ops.object.mode_set(mode='OBJECT')
        return len(fuera)

    def _activar(self, ob):
        vl = bpy.context.view_layer
        for o in vl.objects:
            o.select_set(False)
        ob.select_set(True)
        vl.objects.active = ob

    def hornear(self, ruta_png, tam=1024, muestras=64, densas=(), factor=1.8, sombra=0.6):
        """Desenvuelve la pieza y le hornea en una textura la pintura con la luz pareja del
        cielo: quedan la veta, el desgaste y la sombra de los huecos.

        densas: materiales que merecen más textura (la cara). sombra: cuánto pesa la sombra
        de los huecos (1 = la del cielo tal cual; menos, más pareja).
        """
        ob = self.fundir()
        print('caras que no se ven:', self.podar())
        me = ob.data
        if not me.uv_layers:
            me.uv_layers.new(name='uv')
        self._activar(ob)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.003)
        if densas:
            bm = bmesh.from_edit_mesh(me)
            uv = bm.loops.layers.uv.verify()
            cuales = {i for i, m in enumerate(me.materials) if m.name in densas}
            for f in bm.faces:
                if f.material_index in cuales:
                    for l in f.loops:
                        l[uv].uv *= factor
            bmesh.update_edit_mesh(me)
            bpy.ops.uv.pack_islands(margin=0.003, rotate=True)
        bpy.ops.object.mode_set(mode='OBJECT')

        nodos = []
        for m in me.materials:
            n = m.node_tree.nodes.new('ShaderNodeTexImage')
            m.node_tree.nodes.active = n
            nodos.append(n)
        sc = self.sc
        for o in self.soles + [self.piso]:               # solo el cielo, parejo y sin piso: la
            o.hide_render = True                         # luz con dirección la pone el juego
        self.cielo.inputs[0].default_value = (1, 1, 1, 1)
        self.cielo.inputs[1].default_value = 1
        sc.cycles.samples = muestras
        b = sc.render.bake
        b.margin = 6
        capas = []
        for nombre, con_luz in (('luz', True), ('pintura', False)):
            img = bpy.data.images.new(nombre, tam, tam, alpha=False)
            for n in nodos:
                n.image = img
            b.use_pass_color = True
            b.use_pass_direct = b.use_pass_indirect = con_luz
            bpy.ops.object.bake(type='DIFFUSE')
            img.filepath_raw = ruta_png.replace('.png', f'-{nombre}.png')
            img.file_format = 'PNG'
            img.save()
            capas.append(img.filepath_raw)
        from PIL import Image
        Image.blend(Image.open(capas[1]).convert('RGB'), Image.open(capas[0]).convert('RGB'), sombra).save(ruta_png)
        return ruta_png

    def exportar(self, ruta_js, textura_png, retrato_png, origen, escala=0.1, calidad=90):
        """Escribe el módulo que carga el juego: la malla empaquetada, la textura y el retrato
        (sin él, si retrato_png es None: lo que no es un personaje no lo necesita)."""
        from PIL import Image

        me = self.pieza.data
        me.calc_loop_triangles()
        uv, nor = me.uv_layers.active.data, me.corner_normals
        verts, idx, mapa = [], [], {}
        for t in me.loop_triangles:
            for l, vi in zip(t.loops, t.vertices):
                (u, v), n = uv[l].uv, nor[l].vector
                k = (vi, round(u, 5), round(v, 5), round(n.x, 2), round(n.y, 2), round(n.z, 2))
                i = mapa.get(k)
                if i is None:
                    co = me.vertices[vi].co
                    i = mapa[k] = len(verts)
                    verts.append((co.x * escala, co.z * escala, -co.y * escala, min(1, max(0, u)), min(1, max(0, 1 - v)), n.x, n.z, -n.y))
                idx.append(i)
        grande = len(verts) > 65535                      # no entra en índices de 16 bits
        lo = [min(v[k] for v in verts) for k in range(3)]
        hi = [max(v[k] for v in verts) for k in range(3)]
        pos = [round((v[k] - lo[k]) / (hi[k] - lo[k]) * 65535) - 32768 for v in verts for k in range(3)]
        uvs = [round(v[k] * 65535) for v in verts for k in (3, 4)]
        nors = [c for v in verts for c in (round(v[5] * 127), round(v[6] * 127), round(v[7] * 127), 0)]
        datos = struct.pack(f'<{len(pos)}h', *pos) + struct.pack(f'<{len(uvs)}H', *uvs) + struct.pack(f'<{len(nors)}b', *nors) + (b'\0' * (-len(verts) * 14 % 4) + struct.pack(f'<{len(idx)}I', *idx) if grande else struct.pack(f'<{len(idx)}H', *idx))

        def webp(ruta, **o):
            buf = io.BytesIO()
            Image.open(ruta).save(buf, 'WEBP', quality=calidad, method=6, **o)
            return 'data:image/webp;base64,' + base64.b64encode(buf.getvalue()).decode()

        with open(ruta_js, 'w') as f:
            f.write(f'// Generado por {origen}: no editar a mano.\n')
            f.write('// malla: posiciones (int16 dentro de la caja, en casillas), uv (uint16), normales (int8 x 4) e índices (uint16).\n')
            f.write(f'export const malla = {{ vertices: {len(verts)}, indices: {len(idx)}, {'largos: true, ' if grande else ''}caja: [{[round(x, 5) for x in lo]}, {[round(x, 5) for x in hi]}], datos: \'{base64.b64encode(datos).decode()}\' }};\n')
            f.write(f"export const textura = '{webp(textura_png)}';\n")
            if retrato_png:
                f.write(f"export const retrato = '{webp(retrato_png)}';\n")
        return len(verts), len(idx) // 3

