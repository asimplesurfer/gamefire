// Exporta las miniaturas de origami a assets/origami/: un SVG por personaje y, si
// Playwright está instalado, también un PNG con fondo transparente.
//   node tools/arte/exportar.mjs [escala]      (escala 2 = 700 x 1100 px)

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
import { svgOrigami } from '../../src/art/origami.js';
import { lena } from '../../src/art/lena.js';

const FIGURAS = { lena };
const escala = Number(process.argv[2] || 2);
const salida = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../assets/origami');
fs.mkdirSync(salida, { recursive: true });

let chromium = null;
try { ({ chromium } = createRequire(import.meta.url)('playwright')); } catch { console.log('Sin Playwright: solo SVG.'); }
const navegador = chromium && await chromium.launch();

for (const [nombre, figura] of Object.entries(FIGURAS)) {
  const [, , w, h] = figura.caja;
  const svg = svgOrigami(figura, { ancho: w * escala, id: nombre });
  fs.writeFileSync(path.join(salida, nombre + '.svg'), svg);
  if (navegador) {
    const pagina = await navegador.newPage({ viewport: { width: w * escala, height: h * escala }, deviceScaleFactor: 1 });
    await pagina.setContent(`<body style="margin:0;background:transparent">${svg}</body>`);
    await pagina.screenshot({ path: path.join(salida, nombre + '.png'), omitBackground: true });
    await pagina.close();
  }
  console.log(nombre, figura.capas.reduce((n, c) => n + c.caras.length, 0), 'caras');
}
if (navegador) await navegador.close();
