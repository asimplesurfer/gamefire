"""Achica las capturas que saca tools/guion/fondos.gd y las deja en docs/guion/fondos/.
    python3 tools/guion/fondos.py <carpeta con los .png>
"""
import glob
import os
import sys
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DESTINO = os.path.join(RAIZ, 'docs', 'guion', 'fondos')
os.makedirs(DESTINO, exist_ok=True)
total = 0
fotos = sorted(glob.glob(os.path.join(sys.argv[1], '*.png')))
for foto in fotos:
    salida = os.path.join(DESTINO, os.path.basename(foto)[:-4] + '.webp')
    Image.open(foto).convert('RGB').resize((1440, 810), Image.LANCZOS).save(salida, 'WEBP', quality=74, method=6)
    total += os.path.getsize(salida)
# qué fondos hay, para que el simulador sepa de cuáles tiene la sala vacía
hay = sorted(f[:-5] for f in os.listdir(DESTINO) if f.endswith('.webp'))
with open(os.path.join(DESTINO, 'lista.js'), 'w') as f:
    f.write('// Lo escribe tools/guion/fondos.py.\nexport const FONDOS = new Set(' + repr(hay).replace("', '", "','") + ');\n')
print(f'{len(fotos)} fondos, {total // 1024} KB')
