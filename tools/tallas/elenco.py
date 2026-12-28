"""El resto del elenco del capítulo 1, en piezas de madera pintada: Pía, Urraca, los
vecinos, los milicianos y la Guardia. Más sencillas que Lena y Cayo, de la misma familia.

La peana dice de qué lado juega cada una, como en el ajedrez: nogal con aro dorado los
tuyos, pino claro los vecinos, ébano con aro de acero la Guardia.

    python3 tools/tallas/elenco.py <look> --fotos <carpeta> [--borrador]   # vistas de prueba
    python3 tools/tallas/elenco.py <look>                                  # hornea y escribe src/art/tallas/<look>.js
    python3 tools/tallas/elenco.py --lista                                 # los looks que hay
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
from figura import Cabeza, Taller  # noqa: E402

P = F.pintura
ROJO_GUARDIA, LINO_GUARDIA = '#963531', '#e2d3b6'


# ---------- ropa ----------

def cuellito(t, mat):
    # cerrado por arriba hasta el cuello: desde arriba no queda un hueco oscuro bajo el mentón
    t.torno([(1.0, 5.72), (1.62, 5.68), (1.88, 5.95), (1.78, 6.3), (1.3, 6.46), (0.6, 6.4), (0, 6.4)], 10, mat, ez=0.92, fase=18, bisel=0.07)


def pechera(t, mat, x=1.0, y0=4.2, y1=5.55, alto=0.07):
    z = F.sobre_torso()
    t.calco(z, [(-x, y0), (x, y0), (x * 0.72, y1), (-x * 0.72, y1)], mat, alto=alto, bisel=0.03)


def tira(t, mat, alto=0.1):
    """Una correa en diagonal sobre el pecho."""
    z = F.sobre_torso()
    t.calco(z, [(-1.5, 5.45), (-1.05, 5.6), (1.35, 4.05), (0.95, 3.95)], mat, alto=alto, bisel=0.03)


# ---------- pelo ----------

def pelo_corto(t, mat, flequillo=10.0):
    t.melena(
        centro=(0, 9.85, -0.3), radios=(2.62, 2.5, 2.58), mat=mat, lomo=1.1, grosor=0.5,
        valles=[(-160, 104), (-118, 106), (-78, 100), (-44, 84), (-15, 74), (15, 74), (44, 84), (78, 100), (118, 106), (160, 104)],
        puntas=[(-2.5, 7.9, -2.4), (-3.0, 8.3, -0.6), (-2.75, 8.6, 1.3), (-1.55, flequillo - 0.15, 2.4), (0.1, flequillo, 2.55),
                (1.6, flequillo - 0.2, 2.38), (2.75, 8.5, 1.3), (3.0, 8.2, -0.6), (2.5, 7.8, -2.4), (0, 7.5, -3.0)])


def pelo_largo(t, mat, flequillo=10.0):
    t.melena(
        centro=(0, 9.85, -0.3), radios=(2.66, 2.52, 2.62), mat=mat, lomo=1.1, grosor=0.5,
        valles=[(-160, 112), (-118, 114), (-78, 108), (-44, 86), (-15, 76), (15, 76), (44, 86), (78, 108), (118, 114), (160, 112)],
        puntas=[(-2.4, 6.4, -2.7), (-3.1, 6.7, -0.7), (-2.85, 7.2, 1.3), (-1.55, flequillo - 0.15, 2.4), (0.1, flequillo, 2.55),
                (1.6, flequillo - 0.2, 2.38), (2.85, 7.1, 1.3), (3.1, 6.6, -0.7), (2.4, 6.3, -2.7), (0, 6.0, -3.2)])


def nuca(t, mat):
    """El pelo que asoma por debajo de un sombrero, a los lados y atrás."""
    with t.con(mover=(0, 0, 0.15)):
        t.cinta([(7.9, 2.3, 2.15, 78, 282), (8.9, 2.5, 2.3, 72, 288), (9.9, 2.52, 2.3, 64, 296)], 8, mat, grosor=0.32, bisel=0.08)


# ---------- sombreros ----------

def gorra(t, mat, visera=None):
    with t.con(mover=(0, 9.72, 0.15), girar=(-6, 0, 0)):
        t.torno([(2.5, 0), (2.64, 0.35), (2.52, 0.95), (1.9, 1.5), (0.9, 1.78), (0, 1.82)], 10, mat, ez=0.92, fase=18, bisel=0.1)
        t.bloque([(-1.7, 0.02, 1.9), (1.7, 0.02, 1.9), (-1.25, -0.14, 3.2), (1.25, -0.14, 3.2), (-1.6, 0.32, 2.0), (1.6, 0.32, 2.0), (0, -0.06, 3.4)], visera or mat, bisel=0.06)


def boina(t, mat):
    with t.con(mover=(0.25, 9.8, 0.1), girar=(-8, 0, -12)):
        t.torno([(2.4, 0), (2.95, 0.3), (2.9, 0.8), (2.0, 1.3), (0.8, 1.5), (0, 1.52)], 10, mat, ez=0.92, fase=18, bisel=0.12)
        t.bloque([(-0.2, 1.4, -0.2), (0.2, 1.4, -0.2), (0, 1.4, 0.2), (0, 1.85, 0)], mat, bisel=0.05)


def casco(t, penacho='penacho'):
    """El morrión de la Guardia: copa en punta, ala ancha y penacho."""
    with t.con(mover=(0, 9.75, 0.15), girar=(-6, 0, 0)):
        t.torno([(2.5, 0.1), (2.52, 0.7), (2.05, 1.6), (1.25, 2.3), (0.4, 2.78), (0, 2.84)], 12, 'acero', ez=0.93, bisel=0.08)
        t.torno([(2.4, 0.28), (3.35, -0.3), (3.45, -0.1), (2.5, 0.55)], 12, 'acero', ez=0.95, bisel=0.05)
        t.bloque([(0, 2.5, 0.35), (0.28, 3.0, -0.2), (-0.28, 3.0, -0.2), (0, 4.0, -0.75), (0, 3.2, -1.5), (0, 2.6, -1.05)], penacho, bisel=0.06)


def capucha(t, mat, pico=True):
    """Cubre todo el pelo y rodea la cara."""
    with t.con(mover=(0, 0, 0.15)):
        t.cinta([(7.3, 2.25, 2.05, 40, 320), (8.3, 2.66, 2.4, 35, 325), (9.3, 2.78, 2.5, 30, 330), (10.2, 2.7, 2.42, 20, 340)], 9, mat, grosor=0.34, bisel=0.08)
        with t.con(mover=(0, 10.1, 0)):
            t.torno([(2.74, 0), (2.62, 0.6), (2.0, 1.25), (0.95, 1.62), (0, 1.7)], 11, mat, ez=0.9, fase=16, bisel=0.1)
    if pico:
        t.bloque([(-0.7, 11.2, -1.4), (0.7, 11.2, -1.4), (0, 11.9, -1.0), (0, 10.3, -2.4), (0, 10.9, -3.4)], mat, bisel=0.1)


def antiparras(t, cab):
    """Antiparras de latón subidas a la frente."""
    F.banda(t, cab, 9.72, 10.18, 'cuero', k=1.045, grosor=0.16)
    ocho = lambda cx, cy, r: [(cx + r * math.sin((i + 0.5) / 8 * F.TAU), cy + r * math.cos((i + 0.5) / 8 * F.TAU)) for i in range(8)]
    for espejo in (False, True):
        with t.con(espejo=espejo):
            t.calco(cab.z, ocho(0.92, 9.96, 0.58), 'oro', alto=0.28, bisel=0.04)
            t.calco(cab.z, ocho(0.92, 9.96, 0.36), 'vidrio', alto=0.36, bisel=0.03)


# ---------- lo que llevan ----------
# Las armas (lanza, arco, herramienta) solo se tallan con --armas: ver F.ARMAS.

PIE = (2.82, 1.5, -0.25)        # donde se apoya en la peana lo que va parado al costado


def lanza(t, alto=15.4):
    x, y, z = PIE
    F.vara(t, (x, y, z), (x, alto, z), 0.17, 'nogal', n=6)
    t.bloque([(x, alto - 0.1, z), (x + 0.42, alto + 0.55, z), (x - 0.42, alto + 0.55, z), (x, alto + 0.55, z + 0.2), (x, alto + 0.55, z - 0.2), (x, alto + 1.9, z)], 'acero', bisel=0.04)
    t.bloque([(x, alto - 0.45, z), (x, alto - 1.0, z + 0.1), (x - 1.15, alto - 0.75, z - 0.25), (x - 0.9, alto - 1.5, z - 0.35), (x, alto - 1.3, z)], 'penacho', bisel=0.05)


def escudo(t, mat='escudo'):
    t.bloque([(-2.75, 5.75, 1.75), (-0.55, 5.85, 2.85), (-0.35, 4.6, 3.05), (-1.35, 3.25, 2.95), (-2.65, 4.35, 2.1), (-1.6, 4.9, 3.2)], mat, bisel=0.08)
    t.bloque([(-1.95, 5.2, 2.95), (-1.25, 5.25, 3.25), (-1.2, 4.55, 3.3), (-1.9, 4.5, 3.0), (-1.55, 4.9, 3.5)], 'oro', bisel=0.06)


def arco(t, y1=10.6, comba=1.0):
    x, y0, z = PIE
    n = 6
    pts = []
    for i in range(n + 1):
        k = i / n
        pts.append((x + comba * (1 - (2 * k - 1) ** 2), y0 + (y1 - y0) * k, z))
    for a, b in zip(pts, pts[1:]):
        F.vara(t, a, b, 0.15, 'nogal', n=5, bisel=0.02)
    F.vara(t, pts[0], pts[-1], 0.05, 'lino', n=4, bisel=0)


def carcaj(t):
    F.gajo(t, (-1.3, 4.3, -2.35), (-2.1, 7.3, -2.55), 0.62, 0.7, 'cuero', n=6, bisel=0.08)
    for dx, dz, m in ((-0.25, 0.1, 'lino'), (0.2, -0.15, 'penacho'), (0.05, 0.25, 'lino')):
        t.bloque([(-2.15 + dx, 7.2, -2.55 + dz), (-2.4 + dx, 8.2, -2.6 + dz), (-2.1 + dx, 8.25, -2.45 + dz), (-2.3 + dx, 8.2, -2.85 + dz)], m, bisel=0.03)


def atado(t):
    """El atado de ropa que cargan los vecinos a la espalda."""
    F.gajo(t, (-1.2, 4.6, -2.6), (1.2, 5.6, -2.7), 1.25, 1.2, 'lino', n=6, bisel=0.14)
    t.bloque([(1.3, 5.7, -2.5), (1.9, 6.4, -2.6), (1.55, 6.35, -2.2), (1.6, 6.3, -3.0)], 'lino', bisel=0.06)


def herramienta(t, cabeza):
    """Mango cruzado a la espalda con su cabeza de hierro: martillo o llave."""
    a, b = (-1.7, 4.0, -2.45), (1.5, 7.5, -2.7)
    F.vara(t, a, b, 0.17, 'nogal', n=6)
    with t.con(mover=b, girar=(0, 0, -42)):
        if cabeza == 'martillo':
            t.bloque([(-0.95, -0.35, -0.4), (0.95, -0.35, -0.4), (-0.95, 0.4, -0.4), (0.95, 0.4, -0.4), (-0.95, -0.35, 0.4), (0.95, -0.35, 0.4), (-0.95, 0.4, 0.4), (0.95, 0.4, 0.4)], 'hierro', bisel=0.08)
        else:
            for s in (-1, 1):
                t.bloque([(s * 0.25, -0.2, -0.22), (s * 0.75, -0.2, -0.22), (s * 0.8, 1.05, -0.22), (s * 0.4, 1.05, -0.22), (s * 0.25, -0.2, 0.22), (s * 0.75, -0.2, 0.22), (s * 0.8, 1.05, 0.22), (s * 0.4, 1.05, 0.22)], 'hierro', bisel=0.05)
            t.bloque([(-0.75, -0.45, -0.24), (0.75, -0.45, -0.24), (-0.75, 0.1, -0.24), (0.75, 0.1, -0.24), (-0.75, -0.45, 0.24), (0.75, -0.45, 0.24), (-0.75, 0.1, 0.24), (0.75, 0.1, 0.24)], 'hierro', bisel=0.05)


# ---------- las caras ----------

CEJAS = {
    'calma': [(0.42, 9.0), (1.76, 9.06), (1.8, 9.2), (1.45, 9.27), (0.95, 9.25), (0.42, 9.18)],
    'firme': [(0.3, 8.8), (1.5, 9.02), (1.82, 9.18), (1.86, 9.38), (1.42, 9.3), (0.32, 9.04)],
}


def cara(t, nu=44, nv=28, ceja='calma', ojo=((0.6, 1.44), (7.84, 8.66))):
    cab = Cabeza()
    cab.tallar(t, nu=nu, nv=nv)
    F.ojos(t, cab, x=ojo[0], y=ojo[1], ceja=CEJAS[ceja], radio=0.15, parpado=0.36)
    F.orejas(t)
    return cab


# ---------- cada pieza ----------

def pia(t):
    F.peana(t)
    # más chica que el resto: es la hermana menor
    with t.con(mover=(0, 3.9 * 0.12, 0), escala=0.88):
        F.torso(t, 'tela')
        pechera(t, 'sobre', x=0.85)
        tira(t, 'cuero')
        t.bloque([(1.0, 4.75, 2.55), (2.0, 4.6, 2.2), (2.1, 3.85, 2.35), (1.1, 3.95, 2.75), (1.6, 4.3, 2.85)], 'cuero', bisel=0.08)   # el morral
        cuellito(t, 'sobre')
        F.cuello(t)
        with F.con_cabeza(t):
            cara(t, nu=56, nv=34, ojo=((0.58, 1.46), (7.76, 8.7)))
            pelo_corto(t, 'pelo', flequillo=9.7)
            for espejo in (False, True):          # dos coletas cortas, atadas con cinta
                with t.con(espejo=espejo):
                    F.gajo(t, (2.5, 9.6, -0.6), (3.9, 8.4, -1.0), 0.75, 0.55, 'pelo', n=5)
                    t.bloque([(2.45, 9.95, -0.35), (2.9, 9.75, -0.3), (2.85, 9.35, -0.9), (2.4, 9.5, -0.95), (2.75, 9.9, -0.85), (2.5, 9.4, -0.3)], 'oro', bisel=0.05)


def urraca(t):
    F.peana(t)
    F.torso(t, 'tela')
    pechera(t, 'sobre', x=0.6, y1=5.3)
    F.manto(t, 'capucha', canto='ribete')
    cuellito(t, 'ribete')
    F.cuello(t)
    with F.con_cabeza(t):
        cara(t, nu=56, nv=34, ceja='firme')
        capucha(t, 'capucha')
        # un par de mechones negros que se escapan de la capucha
        F.pua(t, (-0.7, 10.6, 2.0), (-1.5, 9.5, 2.5), 0.5, 'pelo', giro=0.2)
        F.pua(t, (0.5, 10.7, 2.05), (0.2, 9.6, 2.6), 0.5, 'pelo', giro=0.5)


def vecino(t, sombrero, pelo=None, atado_=True, canas=False):
    F.peana(t, 'pino', aro='nogal', gema=None)
    F.torso(t, 'tela')
    pechera(t, 'sobre')
    cuellito(t, 'cuello')
    F.cuello(t)
    if atado_:
        atado(t)
    with F.con_cabeza(t):
        cab = cara(t)
        if sombrero == 'panuelo':
            capucha(t, 'sombrero', pico=False)
            t.bloque([(-0.5, 6.95, 2.05), (0.5, 6.95, 2.05), (0.35, 6.45, 2.3), (-0.35, 6.45, 2.3), (0, 6.75, 2.5)], 'sombrero', bisel=0.08)   # el nudo bajo el mentón
        elif sombrero == 'gorra':
            nuca(t, 'pelo')
            gorra(t, 'sombrero')
        return cab


def miliciano(t, que):
    F.peana(t, 'pino', aro='nogal', gema=None)
    F.torso(t, 'tela')
    pechera(t, 'sobre', x=1.25, y1=5.7)          # el delantal de cuero
    cuellito(t, 'cuello')
    F.cuello(t)
    if F.ARMAS:
        herramienta(t, 'llave' if que == 'A' else 'martillo')
    with F.con_cabeza(t):
        cab = cara(t)
        if que == 'A':
            pelo_corto(t, 'pelo', flequillo=10.45)
            antiparras(t, cab)
        else:
            pelo_largo(t, 'pelo', flequillo=10.5)
            F.banda(t, cab, 9.5, 10.5, 'vincha', k=1.045, grosor=0.2, pasos=3)


def guardia(t, que):
    F.peana(t, 'ebano', aro='acero', gema='penacho')
    F.torso(t, 'tela')
    pechera(t, 'sobre', x=1.05)
    z = F.sobre_torso()
    t.calco(z, [(-0.16, 4.3), (0.16, 4.3), (0.16, 5.45), (-0.16, 5.45)], 'oro', alto=0.15, bisel=0.03)
    cuellito(t, 'sobre')
    F.cuello(t)
    if que == 'lancero':
        if F.ARMAS:
            lanza(t)
        escudo(t)
    else:
        if F.ARMAS:
            arco(t, y1=12.6 if que == 'arqueroGaleria' else 10.4, comba=1.25 if que == 'arqueroGaleria' else 0.95)
        carcaj(t)
    with F.con_cabeza(t):
        cara(t, ceja='firme')
        if que == 'lancero':
            nuca(t, 'pelo')
            casco(t)
        elif que == 'arquero':
            nuca(t, 'pelo')
            boina(t, 'sombrero')
        else:
            capucha(t, 'sombrero')


GUARDIA = dict(tela=P(ROJO_GUARDIA, gasto=0.15), sobre=P(LINO_GUARDIA), escudo=P('#a83a35', gasto=0.2), penacho=P('#c8473d', cubre=0.95, gasto=0.1))

ELENCO = {
    'pia': (pia, dict(tela=P('#c9a84e'), sobre=P('#efe6cf'), pelo=dict(color='#dcae52', cubre=1, veta=0.4, gasto=0.08, hebra=(0.6, 0.55, 0.45)), **F.ojo('#5a7a9a', '#34465c', '#9bb4cc'))),
    'urraca': (urraca, dict(tela=P('#2b2c3a'), sobre=P('#e9e6df'), capucha=P('#2e3352', cubre=0.95, gasto=0.15), ribete=P('#3f8a8a', gasto=0.15),
                            pelo=dict(color='#22222c', cubre=1, veta=0.3, gasto=0.06, hebra=(0.5, 0.5, 0.55)), **F.ojo('#3f8a8a', '#1f4a4c', '#8cc4c0'))),
    'civilA': (lambda t: vecino(t, 'panuelo'), dict(tela=P('#7d6a8a'), sobre=P('#b9a6b8'), cuello=P('#cdbfae'), sombrero=P('#b9603f', gasto=0.15), **F.ojo('#6a4c3a', '#33241f', '#a07c60'))),
    'civilB': (lambda t: vecino(t, 'gorra'), dict(tela=P('#6f7a5a'), sobre=P('#a8a888'), cuello=P('#bfb59a'), sombrero=P('#4a4038'),
                                                  pelo=dict(color='#3b3028', cubre=1, veta=0.4, gasto=0.08), **F.ojo('#5a4634', '#2c211b', '#927458'))),
    'civilC': (lambda t: vecino(t, 'gorra', atado_=False), dict(tela=P('#8a6a4a'), sobre=P('#b89a72'), cuello=P('#a0443a', gasto=0.15), sombrero=P('#6a5a44'),
                                                               pelo=dict(color='#b4b0a8', cubre=1, veta=0.35, gasto=0.08, hebra=(0.55, 0.55, 0.55)), **F.ojo('#4a5a6a', '#2a343e', '#8c9cac'))),
    'miliA': (lambda t: miliciano(t, 'A'), dict(tela=P('#7f8791'), sobre=P('#73503a'), cuello=P('#9aa0a6'), vidrio=P('#3f6d7d', cubre=0.96, gasto=0.05, rugoso=0.3),
                                                pelo=dict(color='#3a2a20', cubre=1, veta=0.4, gasto=0.08), **F.ojo('#5a4634', '#2c211b', '#927458'))),
    'miliB': (lambda t: miliciano(t, 'B'), dict(tela=P('#a98f6a'), sobre=P('#644636'), cuello=P('#c9b592'), vincha=P('#3f7f86', cubre=0.95, gasto=0.1),
                                                pelo=dict(color='#8a3d28', cubre=1, veta=0.4, gasto=0.08, hebra=(0.58, 0.5, 0.46)), **F.ojo('#3f6a5a', '#213a32', '#86b09e'))),
    'lancero': (lambda t: guardia(t, 'lancero'), dict(GUARDIA, pelo=dict(color='#2a2420', cubre=1, veta=0.3, gasto=0.06), **F.ojo('#4a3a30', '#241c18', '#84705e'))),
    'arquero': (lambda t: guardia(t, 'arquero'), dict(GUARDIA, sombrero=P('#7a2a28', gasto=0.12), pelo=dict(color='#4a3324', cubre=1, veta=0.4, gasto=0.08), **F.ojo('#5a4030', '#2c1f18', '#927258'))),
    'arqueroGaleria': (lambda t: guardia(t, 'arqueroGaleria'), dict(GUARDIA, tela=P('#6f2a33', gasto=0.15), sombrero=P('#5a2229', gasto=0.12),
                                                                    pelo=dict(color='#2a2420', cubre=1, veta=0.3, gasto=0.06), **F.ojo('#4a3a30', '#241c18', '#84705e'))),
}


def construir(look):
    armar, pinturas = ELENCO[look]
    t = Taller(dict(F.COMUNES, **pinturas))
    armar(t)
    return t


if __name__ == '__main__':
    if '--lista' in sys.argv or len(sys.argv) < 2 or sys.argv[1] not in ELENCO:
        print(' '.join(ELENCO))
    else:
        look = sys.argv[1]
        heroe = look in ('pia', 'urraca')
        F.principal(look, lambda: construir(look), hornear=None if heroe else dict(tam=512, muestras=48))
