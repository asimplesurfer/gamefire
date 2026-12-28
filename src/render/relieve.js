// El relieve del mapa: a qué altura queda el piso (o el techo) de cada casilla, y de qué
// está hecho cada edificio. Todo el capítulo es un distrito pobre del Borde: los
// edificios son contenedores apilados, cada uno con su color y su alto, salvo los que
// envuelven un puesto de guardia, que son de chapa blindada.
// Las alturas van en casillas: la calle está en 0, la pasarela en 1.

import { heightOf, WALKABLE } from '../data/terrain.js';

export const BASE = 1.3;        // espesor de la placa por debajo de la calle
const PUESTO_H = 1.25;
const PUESTO = new Set(['g', 's', 'D', 'd']);
export const COLORES = ['oxido', 'teja', 'oxido', 'arena', 'teja', 'oxido'];   // una sola familia, tres tonos
const ALTOS = [1.1, 1.3, 1.5, 1.7];

// número pseudoaleatorio estable por casilla
export function hash(x, y, salt = 0) {
  let h = (x * 374761393 + y * 668265263 + salt * 2147483647) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}

// Devuelve, para las filas que quedan: at(x, y) la altura (-BASE fuera del mapa o en una
// fila caída), post(x, y) si el edificio es la cáscara blindada de un puesto de guardia
// y color(x, y) el papel del contenedor cuando no lo es.
export function heightMap(s, rows = s.h - s.fallen) {
  const w = s.w, n = w * rows;
  const h = new Float32Array(n), post = new Uint8Array(n), color = new Uint8Array(n);
  const tile = (x, y) => (x < 0 || y < 0 || x >= w || y >= rows ? ' ' : s.tiles[y][x]);

  for (let y = 0; y < rows; y++) for (let x = 0; x < w; x++) {
    const ch = s.tiles[y][x], i = y * w + x;
    if (ch === 'B') { h[i] = -BASE; continue; }            // una abertura del casco: hueco, se ve a través
    if (ch !== '#') { h[i] = heightOf(ch); continue; }
    for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if (PUESTO.has(tile(x + dx, y + dy))) post[i] = 1;
    if (post[i]) { h[i] = PUESTO_H; continue; }
    const cx = x >> 1;                                       // un contenedor ocupa dos casillas a lo ancho
    color[i] = Math.floor(hash(cx, y, 78) * COLORES.length);
    const top = ALTOS[Math.floor(hash(cx, y, 77) * ALTOS.length)];
    h[i] = WALKABLE.has(tile(x, y - 1)) ? Math.min(top, 1.1) : top;   // que no tape a quien está detrás
  }
  const inside = (x, y) => x >= 0 && y >= 0 && x < w && y < rows;
  return {
    w, rows,
    at: (x, y) => (inside(x, y) ? h[y * w + x] : -BASE),
    post: (x, y) => inside(x, y) && post[y * w + x] === 1,
    color: (x, y) => COLORES[inside(x, y) ? color[y * w + x] : 0]
  };
}
