// La geometría del tablero: cada casilla es una caja de papel con su altura. La cara de
// arriba lleva el plano pintado por tiles.js; las paredes, los papeles de muros.js; y lo
// que tiene volumen propio (el caño del acueducto, la palanca, los postes de la salida,
// las chimeneas, los escalones) se arma acá con caras lisas teñidas.
//
// Un vértice son 9 números: posición (x, y, z), textura (u, v) y color (r, g, b, a).
// x crece hacia el este, z hacia el sur (la fila del mapa) e y hacia arriba.

import { walkable, tileAt } from '../core/game.js';
import { heightMap, BASE, hash } from './relieve.js';
import { WALL_H } from './muros.js';
import { stairDir } from './tiles.js';

export const STRIDE = 9;
const SHADE = { S: 0.72, W: 0.95, E: 0.6, N: 0.86 };
const SIDES = [['S', 0, 1], ['W', -1, 0], ['E', 1, 0], ['N', 0, -1]];
const LIGHT = (() => { const v = [-0.5, 0.75, -0.4], l = Math.hypot(...v); return v.map(n => n / l); })();
const lit = (nx, ny, nz) => 0.72 + 0.3 * (nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]);
const rgb = hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);

const COBRE = rgb('#dc9a64'), ORO = rgb('#e2b67e'), PIEDRA = rgb('#9a958d'), NOCHE = rgb('#1a2034'), HIERRO = rgb('#6b7380');
const ROJO = rgb('#d9523f'), AGUA = rgb('#5fb3d0');

class Buf {
  constructor() { this.a = []; }
  // cuatro esquinas en orden (arriba-izq, arriba-der, abajo-der, abajo-izq) con su textura y su color
  quad(p, uv, c) {
    for (const i of [0, 1, 2, 0, 2, 3]) {
      const col = Array.isArray(c[0]) ? c[i] : c;
      this.a.push(p[i][0], p[i][1], p[i][2], uv[i][0], uv[i][1], col[0], col[1], col[2], col[3] ?? 1);
    }
  }
  tri(p, uv, c) { for (let i = 0; i < 3; i++) this.a.push(p[i][0], p[i][1], p[i][2], uv[i][0], uv[i][1], c[0], c[1], c[2], c[3] ?? 1); }
  get count() { return this.a.length / STRIDE; }
}

/* ---------- piezas lisas ---------- */

// Un pedacito de la hoja en blanco: así las piezas lisas también llevan el grano del papel.
function swatch(uvw, salt = 0) {
  const r = uvw.hoja, du = (r.u1 - r.u0) * 0.4, dv = (r.v1 - r.v0) * 0.3;
  const u = r.u0 + (r.u1 - r.u0) * (0.08 + 0.4 * ((salt * 0.37) % 1)), v = r.v0 + (r.v1 - r.v0) * (0.08 + 0.5 * ((salt * 0.61) % 1));
  return [[u, v], [u + du, v], [u + du, v + dv], [u, v + dv]];
}

function flat(buf, pts, normal, color, uvw, k = 1) {
  const s = lit(...normal) * k;
  buf.quad(pts, swatch(uvw, pts[0][0] + pts[0][2] * 3 + pts[0][1] * 7), [color[0] * s, color[1] * s, color[2] * s, 1]);
}

function box(buf, x0, y0, z0, x1, y1, z1, color, uvw, faces = 'TSWEN') {
  if (faces.includes('T')) flat(buf, [[x0, y1, z0], [x1, y1, z0], [x1, y1, z1], [x0, y1, z1]], [0, 1, 0], color, uvw);
  if (faces.includes('S')) flat(buf, [[x0, y1, z1], [x1, y1, z1], [x1, y0, z1], [x0, y0, z1]], [0, 0, 1], color, uvw);
  if (faces.includes('W')) flat(buf, [[x0, y1, z0], [x0, y1, z1], [x0, y0, z1], [x0, y0, z0]], [-1, 0, 0], color, uvw);
  if (faces.includes('E')) flat(buf, [[x1, y1, z1], [x1, y1, z0], [x1, y0, z0], [x1, y0, z1]], [1, 0, 0], color, uvw);
  if (faces.includes('N')) flat(buf, [[x1, y1, z0], [x0, y1, z0], [x0, y0, z0], [x1, y0, z0]], [0, 0, -1], color, uvw);
}

// Prisma de ocho caras a lo largo de z (el caño) con tapa opcional hacia el sur.
function pipeZ(buf, cx, cy, r, z0, z1, color, uvw, cap = false) {
  const ring = [];
  for (let i = 0; i < 8; i++) { const a = ((i * 45 + 22.5) * Math.PI) / 180; ring.push([Math.cos(a), Math.sin(a)]); }
  for (let i = 0; i < 8; i++) {
    const a = ring[i], b = ring[(i + 1) % 8], n = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0], l = Math.hypot(n[0], n[1]);
    flat(buf, [[cx + a[0] * r, cy + a[1] * r, z0], [cx + a[0] * r, cy + a[1] * r, z1], [cx + b[0] * r, cy + b[1] * r, z1], [cx + b[0] * r, cy + b[1] * r, z0]], [n[0] / l, n[1] / l, 0], color, uvw);
  }
  if (cap) {
    const s = lit(0, 0, 1) * 0.9, c = [color[0] * s, color[1] * s, color[2] * s, 1], uv = swatch(uvw, cx);
    for (let i = 0; i < 8; i++) {
      const a = ring[i], b = ring[(i + 1) % 8];
      buf.tri([[cx, cy, z1], [cx + a[0] * r, cy + a[1] * r, z1], [cx + b[0] * r, cy + b[1] * r, z1]], uv, c);
    }
  }
}

function octahedron(buf, cx, cy, cz, r, color, uvw) {
  const top = [cx, cy + r, cz], bot = [cx, cy - r, cz];
  const eq = [[cx - r, cy, cz], [cx, cy, cz + r], [cx + r, cy, cz], [cx, cy, cz - r]];
  const uv = swatch(uvw, cx + cz);
  for (let i = 0; i < 4; i++) {
    const a = eq[i], b = eq[(i + 1) % 4];
    for (const [apex, sy] of [[top, 1], [bot, -1]]) {
      const n = [(a[0] + b[0]) / 2 - cx, sy * r * 0.6, (a[2] + b[2]) / 2 - cz], l = Math.hypot(...n), s = lit(n[0] / l, n[1] / l, n[2] / l);
      buf.tri([apex, a, b], uv, [color[0] * s, color[1] * s, color[2] * s, 1]);
    }
  }
}

/* ---------- una casilla ---------- */

function wallPaper(ch, side, s, x, y, dx, dy, start) {
  const near = walkable(s, x + dx, y + dy);
  if (ch === '#') {
    if (start > 0.3) return 'ladrillo';
    const h = hash(x * 4 + dx, y * 4 + dy, 64);
    return h < 0.36 ? 'ventana' : h < 0.52 ? 'bajante' : 'ladrillo';
  }
  if (ch === 's') return near ? 'aspillera' : 'piedra';
  if (ch === 'D') return near ? 'puerta' : 'piedra';
  if (ch === 'w' || ch === 'e' || ch === 'L') return 'celosia';
  if (ch === 'g') return 'madera';
  return 'piedra';
}

function corners(side, x, y) {
  if (side === 'S') return [[x, y + 1], [x + 1, y + 1]];
  if (side === 'W') return [[x, y], [x, y + 1]];
  if (side === 'E') return [[x + 1, y + 1], [x + 1, y]];
  return [[x + 1, y], [x, y]];
}

function wall(buf, side, x, y, y0, y1, r, vmap, kTop, kBot) {
  const [L, R] = corners(side, x, y), k = SHADE[side];
  buf.quad(
    [[L[0], y1, L[1]], [R[0], y1, R[1]], [R[0], y0, R[1]], [L[0], y0, L[1]]],
    [[r.u0, vmap(y1)], [r.u1, vmap(y1)], [r.u1, vmap(y0)], [r.u0, vmap(y0)]],
    [[k * kTop, k * kTop, k * kTop, 1], [k * kTop, k * kTop, k * kTop, 1], [k * kBot, k * kBot, k * kBot, 1], [k * kBot, k * kBot, k * kBot, 1]]
  );
}

// closed: la casilla se arma como pieza suelta, con sus cuatro costados hasta el fondo.
function cell(tops, walls, s, H, x, y, uvw, chimneys, closed) {
  const ch = s.tiles[y][x], h = H.at(x, y);
  const u0 = x / s.w, u1 = (x + 1) / s.w, v0 = y / s.h, v1 = (y + 1) / s.h;
  const white = [1, 1, 1, 1];
  const stairs = ch === 't';
  const level = stairs ? h - 0.5 : h;       // la escalera arranca desde abajo

  if (!stairs) tops.quad([[x, h, y], [x + 1, h, y], [x + 1, h, y + 1], [x, h, y + 1]], [[u0, v0], [u1, v0], [u1, v1], [u0, v1]], white);

  for (const [side, dx, dy] of SIDES) {
    const nh = closed ? -BASE : H.at(x + dx, y + dy);
    if (nh >= level - 0.001) continue;
    if (nh < 0) {
      const r = uvw.canto;
      wall(walls, side, x, y, Math.max(nh, -BASE), Math.min(level, 0), r, yy => r.v0 + (-yy / BASE) * (r.v1 - r.v0), 0.95, 0.6);
    }
    if (level > 0) {
      const start = Math.max(nh, 0), r = uvw[wallPaper(ch, side, s, x, y, dx, dy, start)];
      wall(walls, side, x, y, start, level, r, yy => r.v0 + (1 - Math.min(1, yy / WALL_H)) * (r.v1 - r.v0), 1, start < 0.05 ? 0.84 : 0.94);
    }
  }

  if (stairs) {                                              // cuatro escalones hacia la casilla alta
    const [dx, dy] = stairDir(s, x, y, H);
    for (let i = 0; i < 4; i++) {
      const a = i / 4, b = (i + 1) / 4, top = level + (i + 1) * 0.25;
      let x0 = x, x1 = x + 1, z0 = y, z1 = y + 1;
      if (dy < 0) { z0 = y + 1 - b; z1 = y + 1 - a; } else if (dy > 0) { z0 = y + a; z1 = y + b; } else if (dx < 0) { x0 = x + 1 - b; x1 = x + 1 - a; } else { x0 = x + a; x1 = x + b; }
      const U = v => u0 + (v - x) * (u1 - u0), V = v => v0 + (v - y) * (v1 - v0);
      tops.quad([[x0, top, z0], [x1, top, z0], [x1, top, z1], [x0, top, z1]], [[U(x0), V(z0)], [U(x1), V(z0)], [U(x1), V(z1)], [U(x0), V(z1)]], white);
      box(walls, x0, Math.max(level, 0), z0, x1, top, z1, PIEDRA, uvw, closed ? 'SWEN' : 'SWE');
    }
  }

  if (ch === 'a' || ch === 'o') {                           // el caño, sus bridas y la boca
    const cy = h + 0.25, cx = x + 0.5;
    const pipe = c => c === 'a' || c === 'o';
    const end = closed || !pipe(tileAt(s, x, y + 1)) || y + 1 >= H.rows;
    pipeZ(walls, cx, cy, 0.25, y, y + 1, COBRE, uvw, end);
    pipeZ(walls, cx, cy, 0.315, y, y + 0.13, ORO, uvw, true);
    if (end) pipeZ(walls, cx, cy, 0.33, y + 0.84, y + 1.001, ORO, uvw, true);
    if (ch === 'o') {
      const east = closed || walkable(s, x + 1, y) || !walkable(s, x - 1, y);
      const a = east ? x + 0.5 : x - 0.1, b = east ? x + 1.1 : x + 0.5;
      box(walls, a, cy - 0.17, y + 0.33, b, cy + 0.15, y + 0.67, COBRE, uvw, 'TSWE');
      const m0 = east ? b - 0.1 : a - 0.03, m1 = east ? b + 0.03 : a + 0.1;
      box(walls, m0, cy - 0.22, y + 0.28, m1, cy + 0.2, y + 0.72, ORO, uvw, 'TSWE');
      const mx = east ? m1 + 0.002 : m0 - 0.002, dark = s.leverPulled ? AGUA : NOCHE;
      walls.quad([[mx, cy + 0.13, y + 0.66], [mx, cy + 0.13, y + 0.34], [mx, cy - 0.15, y + 0.34], [mx, cy - 0.15, y + 0.66]], swatch(uvw, 3), [...dark, 1]);
    }
  }

  if (ch === 'L') {                                         // la palanca
    const cx = x + 0.5, cz = y + 0.6, dir = s.leverPulled ? 1 : -1;
    box(walls, cx - 0.26, h, cz - 0.15, cx + 0.26, h + 0.17, cz + 0.15, ORO, uvw);
    const kx = cx + dir * 0.27, ky = h + 0.78;
    walls.quad([[cx - 0.035, h + 0.15, cz + 0.01], [cx + 0.035, h + 0.15, cz + 0.01], [kx + 0.035, ky, cz + 0.01], [kx - 0.035, ky, cz + 0.01]], swatch(uvw, 5), [...HIERRO, 1]);
    octahedron(walls, kx, ky, cz, 0.13, s.leverPulled ? AGUA : ROJO, uvw);
  }

  if (ch === 'E') {                                         // postes en los extremos del portal
    for (const side of [-1, 1]) {
      if (!closed && tileAt(s, x + side, y) === 'E') continue;
      const px = side < 0 ? x + 0.03 : x + 0.81, top = 1.15;
      box(walls, px, 0, y + 0.42, px + 0.16, top, y + 0.58, ORO, uvw);
      const c = [px + 0.08, top + 0.16, y + 0.5], b = [[px - 0.02, top, y + 0.4], [px + 0.18, top, y + 0.4], [px + 0.18, top, y + 0.6], [px - 0.02, top, y + 0.6]];
      const uv = swatch(uvw, 9);
      [[3, 2, [0, 0.5, 0.86]], [0, 3, [-0.86, 0.5, 0]], [2, 1, [0.86, 0.5, 0]]].forEach(([i, j, n]) => {
        const k = lit(...n);
        walls.tri([c, b[i], b[j]], uv, [ORO[0] * k, ORO[1] * k, ORO[2] * k, 1]);
      });
    }
  }

  if (chimneys.has(y * s.w + x)) {                          // chimenea de papel dorado
    const cx = x + 0.5, cz = y + 0.5;
    box(walls, cx - 0.17, h, cz - 0.17, cx + 0.17, h + 0.34, cz + 0.17, ORO, uvw);
    walls.quad([[cx - 0.1, h + 0.342, cz - 0.1], [cx + 0.1, h + 0.342, cz - 0.1], [cx + 0.1, h + 0.342, cz + 0.1], [cx - 0.1, h + 0.342, cz + 0.1]], swatch(uvw, 7), [...NOCHE, 1]);
  }
}

/* ---------- el mapa y las piezas sueltas ---------- */

// Todo lo que queda en pie. uvw son los rectángulos de muros.js; chimneys, las casillas
// con chimenea que devolvió renderMap.
export function buildTerrain(s, rows, uvw, chimneyList) {
  const H = heightMap(s, rows), tops = new Buf(), walls = new Buf();
  const chimneys = new Set(chimneyList.map(([x, y]) => y * s.w + x));
  for (let y = 0; y < rows; y++) for (let x = 0; x < s.w; x++) cell(tops, walls, s, H, x, y, uvw, chimneys, false);
  return { H, tops: new Float32Array(tops.a), walls: new Float32Array(walls.a) };
}

// Una casilla como pieza suelta, cerrada por los cuatro costados, para verla caer.
export function buildPiece(s, H, x, y, uvw, chimneyList) {
  const tops = new Buf(), walls = new Buf();
  const chimneys = new Set(chimneyList.map(([cx, cy]) => cy * s.w + cx));
  cell(tops, walls, s, H, x, y, uvw, chimneys, true);
  return { tops: tops.a, walls: walls.a, center: [x + 0.5, Math.max(0, H.at(x, y)) / 2 - BASE / 2, y + 0.5] };
}
