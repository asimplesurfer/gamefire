"""Cayo, el líder de la Amarra: busto de madera pintada sobre la peana de siempre.

Pelo castaño en puntas, vincha roja anudada atrás con las cintas al viento, bufanda
cruda y capa granate con su hebilla. Sale del retrato de assets/cayo-origami.webp.

    python3 tools/tallas/cayo.py --fotos <carpeta> [--borrador]   # vistas de prueba
    python3 tools/tallas/cayo.py                                  # hornea y escribe src/art/tallas/cayo.js
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figura as F  # noqa: E402  (carga Blender)
from figura import Cabeza, Taller, rrect  # noqa: E402

PELO = '#46302a'
PALETA = dict(
    F.COMUNES,
    abrigo=F.pintura('#3a2a27', cubre=0.92),
    capa=F.pintura('#7c2a26', cubre=0.96, veta=0.35, gasto=0.12),
    bufanda=F.pintura('#e2d5ba', cubre=0.84, veta=0.4),
    vincha=F.pintura('#a5352e', cubre=0.96, veta=0.35, gasto=0.08),
    pelo=dict(color=PELO, cubre=1, veta=0.4, gasto=0.08, hebra=(0.56, 0.52, 0.5)),
    ceja=dict(color='#2f2320', cubre=0.96, veta=0.15, gasto=0.08),
    **F.ojo('#7d5334', '#3a2820', '#b08a62'),
)


def busto(t):
    z = F.sobre_torso()
    F.torso(t, 'abrigo')
    # la correa y la hebilla, por la abertura de la capa
    t.calco(z, [(-0.3, 3.95), (0.3, 3.95), (0.3, 5.55), (-0.3, 5.55)], 'cuero', alto=0.07, bisel=0.03)
    t.calco(z, [(0, 4.3), (0.68, 4.92), (0, 5.54), (-0.68, 4.92)], 'oro', alto=0.13, bisel=0.04)
    t.calco(z, [(0, 4.62), (0.34, 4.92), (0, 5.22), (-0.34, 4.92)], 'abrigo', alto=0.2, bisel=0.02)
    # la capa granate, abierta adelante
    F.manto(t, 'capa', [(3.66, 3.02, 2.56, 24), (4.2, 3.26, 2.78, 22), (5, 2.9, 2.46, 16), (5.6, 2.36, 2.06, 11), (5.95, 1.95, 1.75, 7)])
    # la bufanda: una sola vuelta gruesa y facetada al cuello, sin nada encima
    with t.con(mover=(0, 5.42, 0), girar=(3, 0, -4)):
        t.torno([(1.1, 0.05), (2.62, 0.0), (3.05, 0.42), (2.96, 0.98), (2.3, 1.42), (1.25, 1.45), (0.6, 1.36), (0, 1.36)], 9, 'bufanda', ez=0.93, fase=14, bisel=0.12)
    F.cuello(t)


def cabeza(t):
    cab = Cabeza()
    cab.tallar(t)
    # mirada seria: ojos más rasgados que los de Lena y las cejas bajas, en ángulo
    F.ojos(t, cab, x=(0.56, 1.5), y=(7.8, 8.66), radio=0.15, parpado=0.34,
           ceja=[(0.24, 8.7), (1.4, 9.02), (1.82, 9.22), (1.9, 9.46), (1.4, 9.32), (0.26, 8.98)])
    F.orejas(t)
    # la vincha: tapa toda la frente, de las cejas al pelo
    F.banda(t, cab, 9.42, 10.95, 'vincha', k=1.045, grosor=0.2, pasos=4)
    return cab


def pelo(t):
    t.melena(
        centro=(0, 9.9, -0.35), radios=(2.78, 2.62, 2.72), mat='pelo', lomo=1.16, grosor=0.6,
        valles=[(-165, 100), (-130, 104), (-95, 103), (-62, 96), (-36, 80), (-12, 72), (12, 72), (36, 80), (62, 96), (95, 103), (130, 104), (165, 100)],
        puntas=[(-2.9, 7.2, -3.2), (-4.0, 8.5, -1.6), (-3.6, 7.6, 0.5), (-2.75, 8.75, 1.75), (-1.25, 9.95, 2.5), (0.15, 10.15, 2.62),
                (1.4, 9.9, 2.48), (2.8, 8.65, 1.7), (3.7, 7.8, 0.4), (4.0, 8.7, -1.7), (2.8, 7.1, -3.3), (0.1, 6.8, -3.75)])
    # las puntas paradas: el pelo revuelto de arriba y de atrás
    for base, punta, r, giro in (
            ((0.9, 12.3, 0.7), (2.4, 13.75, 1.5), 0.95, 0.0),
            ((-0.8, 12.4, 0.4), (-2.1, 13.9, 0.9), 0.9, 0.3),
            ((0.2, 12.5, -0.9), (0.7, 14.2, -1.9), 0.95, 0.6),
            ((2.2, 11.6, -0.5), (4.15, 12.5, -0.9), 0.9, 0.2),
            ((-2.3, 11.5, -0.7), (-4.2, 12.2, -1.3), 0.9, 0.5),
            ((1.5, 11.0, -2.3), (2.7, 11.6, -4.1), 0.85, 0.1),
            ((-1.3, 10.9, -2.5), (-2.3, 11.0, -4.3), 0.85, 0.4),
            ((0.2, 9.4, -2.9), (0.3, 8.7, -4.5), 0.8, 0.7),
            ((-2.5, 10.7, 1.2), (-3.9, 10.5, 2.0), 0.62, 0.2),
            ((2.5, 10.7, 1.2), (3.9, 10.7, 1.9), 0.62, 0.5),
            ((-0.2, 11.9, 1.7), (-0.9, 11.6, 3.05), 0.6, 0.3),
            ((1.3, 11.7, 1.7), (2.2, 11.1, 2.9), 0.6, 0.6)):
        F.pua(t, base, punta, r, 'pelo', giro=giro)
    # el nudo de la vincha y sus dos cintas, hacia atrás y a un costado
    t.bloque([(-2.2, 10.05, -2.0), (-2.75, 10.1, -2.35), (-2.5, 9.55, -2.5), (-2.05, 9.6, -2.1), (-2.6, 9.8, -1.85), (-2.85, 9.75, -2.6)], 'vincha', bisel=0.06)
    centro = (0, 9.5, -0.3)
    t.mechon([(-2.55, 9.85, -2.3, 0.8, 0.16), (-3.7, 9.5, -2.9, 1.25, 0.17), (-4.75, 8.6, -3.4, 1.2, 0.16), (-5.5, 7.3, -3.7, 0.35, 0.1)], 'vincha', centro=centro, bisel=0.04)
    t.mechon([(-2.5, 9.7, -2.45, 0.8, 0.16), (-3.35, 8.8, -3.3, 1.2, 0.17), (-3.9, 7.5, -3.95, 1.1, 0.16), (-4.1, 6.2, -4.25, 0.35, 0.1)], 'vincha', centro=centro, bisel=0.04)


def construir():
    t = Taller(PALETA)
    F.peana(t)
    busto(t)
    with F.con_cabeza(t):
        cabeza(t)
        pelo(t)
    return t


if __name__ == '__main__':
    F.principal('cayo', construir)
