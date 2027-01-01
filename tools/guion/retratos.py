"""Los retratos del simulador de diálogos (docs/guion/retratos/), a partir de los del juego
(godot/art/retratos/): los chicos, para las listas, y los grandes, para la escena. Hay que correrlo si cambia un retrato o se suma un personaje:
    python3 tools/guion/retratos.py
"""
import os
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ORIGEN = os.path.join(RAIZ, 'godot', 'art', 'retratos')
DESTINO = os.path.join(RAIZ, 'docs', 'guion', 'retratos')
QUIENES = ['quiroga', 'ibarra', 'noemi', 'greta', 'maidana', 'nico', 'robles', 'dante', 'clara', 'vera', 'duarte', 'amparo', 'lucio']
LADO = 144
# en la escena se ven enteros; quien no tiene lámina propia usa el busto grande de su pieza
GRANDES = QUIENES + ['noemi-alegre', 'veraCasco']
ALTO = 760

os.makedirs(DESTINO, exist_ok=True)
for quien in QUIENES:
    im = Image.open(os.path.join(ORIGEN, quien + '.webp')).convert('RGBA')
    ancho, alto = im.size
    lado = min(ancho, alto)
    # cuadrado, desde arriba: en una lámina alta la cara queda en la parte de arriba
    im = im.crop(((ancho - lado) // 2, 0, (ancho - lado) // 2 + lado, lado)).resize((LADO, LADO), Image.LANCZOS)
    im.save(os.path.join(DESTINO, quien + '.webp'), 'WEBP', quality=86, method=6)
    print(quien, os.path.getsize(os.path.join(DESTINO, quien + '.webp')), 'bytes')

os.makedirs(os.path.join(DESTINO, 'grande'), exist_ok=True)
for quien in GRANDES:
    busto = os.path.join(ORIGEN, 'grande', quien + '.webp')
    im = Image.open(busto if os.path.exists(busto) else os.path.join(ORIGEN, quien + '.webp')).convert('RGBA')
    im = im.resize((round(im.width * ALTO / im.height), ALTO), Image.LANCZOS)
    im.save(os.path.join(DESTINO, 'grande', quien + '.webp'), 'WEBP', quality=82, method=6)
    print('grande', quien, im.size, os.path.getsize(os.path.join(DESTINO, 'grande', quien + '.webp')), 'bytes')
