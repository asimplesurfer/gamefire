// El relieve del mapa: a qué altura queda el piso (o el techo) de cada casilla.
// Las alturas van en casillas: la calle está en 0, la pasarela en 1.

import { BUILDING_H, heightOf } from '../data/terrain.js';

export const BASE = 1.3;        // espesor de la placa por debajo de la calle

// número pseudoaleatorio estable por casilla
export function hash(x, y, salt = 0) {
  let h = (x * 374761393 + y * 668265263 + salt * 2147483647) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}

// Altura de cada casilla de las filas que quedan. Cada manzana de edificios pegados
// tiene una sola altura. Fuera del mapa (o en una fila caída) devuelve -BASE: el vacío.
export function heightMap(s, rows = s.h - s.fallen) {
  const w = s.w;
  const h = new Float32Array(w * rows).fill(0);
  const done = new Uint8Array(w * rows);
  for (let y = 0; y < rows; y++) for (let x = 0; x < w; x++) {
    const ch = s.tiles[y][x];
    if (ch !== '#') { h[y * w + x] = heightOf(ch); continue; }
    if (done[y * w + x]) continue;
    const top = BUILDING_H[Math.floor(hash(x, y, 77) * BUILDING_H.length)];
    const q = [[x, y]];
    done[y * w + x] = 1;
    for (let i = 0; i < q.length; i++) {
      const [cx, cy] = q[i];
      h[cy * w + cx] = top;
      for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
        const nx = cx + dx, ny = cy + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= rows || done[ny * w + nx] || s.tiles[ny][nx] !== '#') continue;
        done[ny * w + nx] = 1;
        q.push([nx, ny]);
      }
    }
  }
  const at = (x, y) => (x < 0 || y < 0 || x >= w || y >= rows ? -BASE : h[y * w + x]);
  return { at, w, rows };
}
