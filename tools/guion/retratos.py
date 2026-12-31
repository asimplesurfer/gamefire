"""Los retratos chicos del visor del guion (docs/guion/retratos/), a partir de los del juego
(godot/art/retratos/). Hay que correrlo si cambia un retrato o se suma un personaje:
    python3 tools/guion/retratos.py
"""
import os
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ORIGEN = os.path.join(RAIZ, 'godot', 'art', 'retratos')
DESTINO = os.path.join(RAIZ, 'docs', 'guion', 'retratos')
QUIENES = ['quiroga', 'ibarra', 'noemi', 'greta', 'maidana', 'nico', 'robles', 'dante', 'clara', 'vera', 'duarte', 'amparo', 'lucio']
LADO = 144

os.makedirs(DESTINO, exist_ok=True)
for quien in QUIENES:
    im = Image.open(os.path.join(ORIGEN, quien + '.webp')).convert('RGBA')
    ancho, alto = im.size
    lado = min(ancho, alto)
    # cuadrado, desde arriba: en una lámina alta la cara queda en la parte de arriba
    im = im.crop(((ancho - lado) // 2, 0, (ancho - lado) // 2 + lado, lado)).resize((LADO, LADO), Image.LANCZOS)
    im.save(os.path.join(DESTINO, quien + '.webp'), 'WEBP', quality=86, method=6)
    print(quien, os.path.getsize(os.path.join(DESTINO, quien + '.webp')), 'bytes')
