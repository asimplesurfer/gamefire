// Las figuras del mapa: cada miniatura de origami (un SVG) se pinta una vez en una hoja
// común, de la que el renderer recorta. De acá salen también los bustos de la ficha y de
// los diálogos (el retrato de origami de quien tenga lámina propia) y las piezas 3D de
// quienes ya tienen la suya tallada.

import { svgOrigami } from '../art/origami.js';
import { ELENCO } from '../art/elenco.js';
import { TALLAS } from '../art/tallas.js';
import { RETRATOS } from '../art/retratos.js';
import { cargarTalla } from './pieza.js';

const CW = 320, CH = 512;                 // casillero de cada figura en la hoja
const PIE = [226, 528];                   // dónde apoyan los pies, en la caja de la figura
const BUSTO = [112, 28, 244, 244];        // recorte de la cabeza
const BUST_PX = 160;

function imagen(src) {
  return new Promise((res, rej) => {
    const img = new Image();
    img.onload = () => res(img);
    img.onerror = () => rej(new Error('No se pudo dibujar una figura.'));
    img.src = src;
  });
}
const raster = svg => imagen('data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg));

// Devuelve { atlas, frames, bust(look), tallas }.
//   frames[look] = { u0, v0, u1, v1, w, h, ax }: recorte en la hoja, tamaño en casillas
//   (tal como se ve en pantalla) y en qué fracción del ancho quedan los pies.
export async function buildSprites() {
  const looks = Object.keys(ELENCO);
  const atlas = document.createElement('canvas');
  atlas.width = 4096; atlas.height = CH;
  if (looks.length * CW > atlas.width) throw new Error('La hoja de figuras quedó chica.');
  const g = atlas.getContext('2d');
  const frames = {}, busts = {};

  await Promise.all(looks.map(async (look, i) => {
    const fig = ELENCO[look], [bx, by, bw] = fig.caja, pie = fig.pie || PIE;
    const cropH = pie[1] + 3 - by, k = Math.min((CW - 4) / bw, (CH - 4) / cropH);
    const w = bw * k, h = cropH * k, x = i * CW + 2;
    const [img, head] = await Promise.all([
      raster(svgOrigami({ ...fig, caja: [bx, by, bw, cropH] }, { ancho: Math.round(w * 2), suelo: false })),
      raster(svgOrigami({ ...fig, caja: fig.busto || BUSTO }, { ancho: BUST_PX, suelo: false }))
    ]);
    g.drawImage(img, x, 0, w, h);
    const unit = fig.alto / 550;          // casillas por unidad de la figura
    frames[look] = { u0: x / atlas.width, v0: 0, u1: (x + w) / atlas.width, v1: h / atlas.height, w: bw * unit, h: cropH * unit, ax: (pie[0] - bx) / bw };
    busts[look] = head;
  }));

  // quien tiene pieza tallada usa su retrato en vez del busto de papel
  const tallas = {};
  await Promise.all(Object.entries(TALLAS).map(async ([look, mod]) => { tallas[look] = await cargarTalla(mod); busts[look] = tallas[look].retrato; }));
  // y quien tiene lámina de origami, la cara de su lámina antes que cualquier otro busto
  const caras = {};
  await Promise.all(Object.entries(RETRATOS).map(async ([look, mod]) => { busts[look] = await imagen(mod.retrato); caras[look] = mod.cara; }));

  // Un busto nuevo cada vez: quien lo pide lo cuelga en la página.
  const bust = look => {
    const c = document.createElement('canvas');
    c.width = c.height = BUST_PX;
    const img = busts[look] || busts.civilA, r = busts[look] && caras[look];
    if (r) c.getContext('2d').drawImage(img, r[0], r[1], r[2], r[2], 0, 0, BUST_PX, BUST_PX);
    else c.getContext('2d').drawImage(img, 0, 0, BUST_PX, BUST_PX);
    return c;
  };
  return { atlas, frames, bust, tallas };
}
