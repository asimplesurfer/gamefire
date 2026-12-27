// La geometría del tablero: cada casilla es una caja de papel con su altura. La cara de
// arriba lleva el plano pintado por tiles.js; las paredes, los papeles de muros.js; y lo
// que tiene volumen propio (el caño del acueducto con sus válvulas, la palanca, los
// postes de la salida, las chimeneas, los tanques, la chatarra, los escalones) se arma
// acá con caras lisas teñidas.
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
export const lit = (nx, ny, nz) => 0.72 + 0.3 * (nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]);
export const rgb = hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);

const COBRE = rgb('#d98f58'), ORO = rgb('#e6bd7e'), NOCHE = rgb('#10151f'), HIERRO = rgb('#565e6a');
const ROJO = rgb('#dc503c'), AGUA = rgb('#6fb9d8'), VERDE = rgb('#8fe0b4'), CENIZA = rgb('#8a8f96'), MOSTAZA = rgb('#d9b043');
const CHAPA = { oxido: rgb('#b25a38'), petroleo: rgb('#35808a'), ceniza: rgb('#8a8f96'), mostaza: rgb('#d9b043'), casco: rgb('#5b6d74'), crema: rgb('#efe6d2'), magenta: rgb('#cf5289') };
const RESTOS = ['oxido', 'petroleo', 'ceniza', 'mostaza', 'oxido', 'casco', 'crema', 'magenta'];

export class Buf {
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
export function swatch(uvw, salt = 0) {
  const r = uvw.hoja, du = (r.u1 - r.u0) * 0.4, dv = (r.v1 - r.v0) * 0.3;
  const f = n => n - Math.floor(n);                           // parte fraccionaria, también de los negativos
  const u = r.u0 + (r.u1 - r.u0) * (0.08 + 0.4 * f(salt * 0.37)), v = r.v0 + (r.v1 - r.v0) * (0.08 + 0.5 * f(salt * 0.61));
  return [[u, v], [u + du, v], [u + du, v + dv], [u, v + dv]];
}

export function flat(buf, pts, normal, color, uvw, k = 1) {
  const s = lit(...normal) * k;
  buf.quad(pts, swatch(uvw, pts[0][0] + pts[0][2] * 3 + pts[0][1] * 7), [color[0] * s, color[1] * s, color[2] * s, 1]);
}

export function box(buf, x0, y0, z0, x1, y1, z1, color, uvw, faces = 'TSWEN') {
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

// Prisma de ocho caras parado (chimeneas, tanques, volantes), con su tapa.
function prismY(buf, cx, cz, r, y0, y1, color, uvw, cap = color) {
  const ring = [];
  for (let i = 0; i < 8; i++) { const a = ((i * 45 + 22.5) * Math.PI) / 180; ring.push([Math.cos(a), Math.sin(a)]); }
  for (let i = 0; i < 8; i++) {
    const a = ring[i], b = ring[(i + 1) % 8], n = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2], l = Math.hypot(n[0], n[1]);
    flat(buf, [[cx + a[0] * r, y1, cz + a[1] * r], [cx + b[0] * r, y1, cz + b[1] * r], [cx + b[0] * r, y0, cz + b[1] * r], [cx + a[0] * r, y0, cz + a[1] * r]], [n[0] / l, 0, n[1] / l], color, uvw);
  }
  if (!cap) return;
  const k = lit(0, 1, 0), c = [cap[0] * k, cap[1] * k, cap[2] * k, 1], uv = swatch(uvw, cx + cz);
  for (let i = 0; i < 8; i++) {
    const a = ring[i], b = ring[(i + 1) % 8];
    buf.tri([[cx, y1, cz], [cx + a[0] * r, y1, cz + a[1] * r], [cx + b[0] * r, y1, cz + b[1] * r]], uv, c);
  }
}

// Un recorte de papel parado: pirámide de base torcida con la punta corrida.
function shard(buf, cx, y0, cz, r, alto, giro, lados, color, uvw) {
  const base = [];
  for (let i = 0; i < lados; i++) { const a = giro + (i * Math.PI * 2) / lados; base.push([cx + Math.cos(a) * r * (i % 2 ? 0.7 : 1.1), y0, cz + Math.sin(a) * r]); }
  const apex = [cx + Math.cos(giro * 3) * r * 0.35, y0 + alto, cz + Math.sin(giro * 3) * r * 0.35];
  const uv = swatch(uvw, cx * 3 + cz);
  for (let i = 0; i < lados; i++) {
    const a = base[i], b = base[(i + 1) % lados];
    const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], v = [apex[0] - a[0], apex[1] - a[1], apex[2] - a[2]];
    let n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
    const l = Math.hypot(...n) || 1;
    n = n.map(c => c / l);
    if (n[0] * ((a[0] + b[0]) / 2 - cx) + n[2] * ((a[2] + b[2]) / 2 - cz) < 0) n = n.map(c => -c);
    const k = lit(...n);
    buf.tri([apex, a, b], uv, [color[0] * k, color[1] * k, color[2] * k, 1]);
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

function wallPaper(ch, s, H, x, y, dx, dy, start) {
  const near = walkable(s, x + dx, y + dy), bajo = start < 0.05;
  const h = hash(x * 4 + dx, y * 4 + dy, 64);
  if (ch === '#') {
    if (H.post(x, y)) return bajo && h < 0.28 ? 'blindado_luz' : 'blindado';
    const color = H.color(x, y);
    if (!bajo) return `${color}_liso`;
    if (h < 0.26) return `${color}_ventana`;
    if (h < 0.4) return `${color}_tubo`;
    if (h < 0.5) return `${color}_pinta`;
    if (h < 0.6 && near) return `${color}_puerta`;
    return `${color}_liso`;
  }
  if (ch === 'c') return 'chatarra';
  if (ch === 's') return 'aspillera';
  if (ch === 'D') return near ? 'puerta' : 'blindado';
  if (ch === 'w' || ch === 'e' || ch === 'L') return 'celosia';
  if (ch === 'g') return 'galeria';
  if (ch === 'a' || ch === 'o') return !bajo || !near ? 'zocalo' : h < 0.3 ? 'zocalo_reloj' : h < 0.5 ? 'zocalo_valvula' : 'zocalo';
  return 'blindado';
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
function cell(tops, walls, s, H, x, y, uvw, props, closed) {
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
      const start = Math.max(nh, 0), r = uvw[wallPaper(ch, s, H, x, y, dx, dy, start)];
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
      box(walls, x0, Math.max(level, 0), z0, x1, top, z1, CENIZA, uvw, closed ? 'SWEN' : 'SWE');
    }
  }

  if (ch === 'a' || ch === 'o') {                           // el caño, sus bridas, las válvulas y la boca
    const cy = h + 0.25, cx = x + 0.5;
    const pipe = c => c === 'a' || c === 'o';
    const end = closed || !pipe(tileAt(s, x, y + 1)) || y + 1 >= H.rows;
    pipeZ(walls, cx, cy, 0.25, y, y + 1, COBRE, uvw, end);
    pipeZ(walls, cx, cy, 0.315, y, y + 0.13, ORO, uvw, true);
    if (end) pipeZ(walls, cx, cy, 0.33, y + 0.84, y + 1.001, ORO, uvw, true);
    if (ch === 'a' && !end && hash(x, y, 81) < 0.34) {       // volante rojo sobre el lomo del caño
      const cz = y + 0.58;
      box(walls, cx - 0.09, cy + 0.2, cz - 0.09, cx + 0.09, cy + 0.3, cz + 0.09, ORO, uvw);
      box(walls, cx - 0.025, cy + 0.3, cz - 0.025, cx + 0.025, cy + 0.42, cz + 0.025, HIERRO, uvw, 'SWEN');
      prismY(walls, cx, cz, 0.19, cy + 0.42, cy + 0.47, ROJO, uvw);
      prismY(walls, cx, cz, 0.06, cy + 0.47, cy + 0.5, NOCHE, uvw);
    }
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
    box(walls, cx - 0.3, h, cz - 0.18, cx + 0.3, h + 0.07, cz + 0.18, HIERRO, uvw);
    box(walls, cx - 0.24, h + 0.07, cz - 0.13, cx + 0.24, h + 0.2, cz + 0.13, ORO, uvw);
    const kx = cx + dir * 0.27, ky = h + 0.8;
    walls.quad([[cx - 0.035, h + 0.18, cz + 0.01], [cx + 0.035, h + 0.18, cz + 0.01], [kx + 0.035, ky, cz + 0.01], [kx - 0.035, ky, cz + 0.01]], swatch(uvw, 5), [...HIERRO, 1]);
    octahedron(walls, kx, ky, cz, 0.13, s.leverPulled ? AGUA : ROJO, uvw);
  }

  if (ch === 'E') {                                         // postes de hierro con su farol verde, en los extremos del portal
    for (const side of [-1, 1]) {
      if (!closed && tileAt(s, x + side, y) === 'E') continue;
      const px = side < 0 ? x + 0.05 : x + 0.79, top = 1.2;
      box(walls, px - 0.04, 0, y + 0.38, px + 0.2, 0.12, y + 0.62, HIERRO, uvw);
      box(walls, px, 0.12, y + 0.42, px + 0.16, top, y + 0.58, CENIZA, uvw);
      box(walls, px - 0.02, 0.5, y + 0.4, px + 0.18, 0.62, y + 0.6, MOSTAZA, uvw, 'SWEN');
      box(walls, px - 0.03, top, y + 0.39, px + 0.19, top + 0.05, y + 0.61, HIERRO, uvw);
      octahedron(walls, px + 0.08, top + 0.2, y + 0.5, 0.13, VERDE, uvw);
    }
  }

  if ((ch === 'E' || ch === 'e') && !closed) {               // el puente de servicio, más allá de la salida
    const largo = 9, mio = c => c === 'E' || c === 'e';
    for (const [dx, dy] of [[0, -1], [-1, 0], [1, 0]]) {
      const ox = x + dx, oy = y + dy;
      if (ox >= 0 && ox < s.w && oy >= 0) continue;           // solo hacia afuera del mapa
      const x0 = dx < 0 ? x - largo : dx > 0 ? x + 1 : x, x1 = dx > 0 ? x + 1 + largo : dx < 0 ? x : x + 1;
      const z0 = dy < 0 ? y - largo : y, z1 = dy < 0 ? y : y + 1;
      box(walls, x0, h - 0.2, z0, x1, h, z1, CENIZA, uvw, dy ? 'TWE' : 'TSN');
      for (let i = 1; i < largo; i++) {                      // juntas de los paños
        const e = 0.008;
        if (dy) box(walls, x, h, y - i - 0.03, x + 1, h + e, y - i + 0.03, HIERRO, uvw, 'T');
        else { const jx = dx < 0 ? x - i : x + 1 + i; box(walls, jx - 0.03, h, y, jx + 0.03, h + e, y + 1, HIERRO, uvw, 'T'); }
      }
      for (const lado of [-1, 1]) {                          // cordón amarillo donde no sigue el puente
        const vx = dy ? x + lado : x, vy = dy ? y : y + lado;
        if (vx >= 0 && vx < s.w && vy >= 0 && vy < H.rows && mio(s.tiles[vy][vx])) continue;
        if (dy) { const a = lado < 0 ? x : x + 0.9; box(walls, a, h, z0, a + 0.1, h + 0.1, z1, MOSTAZA, uvw, 'TWE'); }
        else { const a = lado < 0 ? y : y + 0.9; box(walls, x0, h, a, x1, h + 0.1, a + 0.1, MOSTAZA, uvw, 'TSN'); }
      }
    }
  }

  if (ch === 'c') {                                         // chatarra: recortes parados de todos los papeles
    for (let i = 0; i < 7; i++) {
      const r = 0.12 + hash(x, y, 140 + i) * 0.16, m = 0.14 + r * 0.5;
      const cx = x + m + hash(x, y, 150 + i) * (1 - 2 * m), cz = y + m + hash(x, y, 160 + i) * (1 - 2 * m);
      const color = CHAPA[RESTOS[Math.floor(hash(x, y, 170 + i) * RESTOS.length)]];
      shard(walls, cx, h - 0.02, cz, r, 0.16 + hash(x, y, 180 + i) * 0.42, hash(x, y, 190 + i) * 6.3, hash(x, y, 200 + i) < 0.45 ? 3 : 4, color, uvw);
    }
  }

  const prop = props.get(y * s.w + x);
  const cx = x + 0.5, cz = y + 0.5;
  if (prop === 'chimenea') {                                // chimenea de escape, con el aro de latón
    box(walls, cx - 0.2, h, cz - 0.2, cx + 0.2, h + 0.06, cz + 0.2, HIERRO, uvw);
    prismY(walls, cx, cz, 0.14, h + 0.06, h + 0.78, CHAPA.oxido, uvw, NOCHE);
    prismY(walls, cx, cz, 0.17, h + 0.36, h + 0.41, HIERRO, uvw, null);
    prismY(walls, cx, cz, 0.18, h + 0.7, h + 0.782, ORO, uvw, null);
  } else if (prop === 'tanque') {                           // tanque de agua sobre cuatro patas
    const color = CHAPA[hash(x, y, 17) < 0.5 ? 'petroleo' : 'oxido'];
    for (const [ax, az] of [[-0.24, -0.24], [0.18, -0.24], [-0.24, 0.18], [0.18, 0.18]]) box(walls, cx + ax, h, cz + az, cx + ax + 0.06, h + 0.16, cz + az + 0.06, HIERRO, uvw, 'SWEN');
    prismY(walls, cx, cz, 0.36, h + 0.16, h + 0.66, color, uvw);
    prismY(walls, cx, cz, 0.375, h + 0.36, h + 0.41, ORO, uvw, null);
    prismY(walls, cx, cz, 0.11, h + 0.66, h + 0.72, ORO, uvw);
  }
}

/* ---------- el mapa y las piezas sueltas ---------- */

const porCasilla = (s, list) => new Map(list.map(([x, y, kind]) => [y * s.w + x, kind]));

// Todo lo que queda en pie. uvw son los rectángulos de muros.js; propList, lo que
// renderMap devolvió para poner sobre los techos.
export function buildTerrain(s, rows, uvw, propList) {
  const H = heightMap(s, rows), tops = new Buf(), walls = new Buf(), props = porCasilla(s, propList);
  for (let y = 0; y < rows; y++) for (let x = 0; x < s.w; x++) cell(tops, walls, s, H, x, y, uvw, props, false);
  return { H, tops: new Float32Array(tops.a), walls: new Float32Array(walls.a) };
}

// Una casilla como pieza suelta, cerrada por los cuatro costados, para verla caer.
export function buildPiece(s, H, x, y, uvw, propList) {
  const tops = new Buf(), walls = new Buf();
  cell(tops, walls, s, H, x, y, uvw, porCasilla(s, propList), true);
  return { tops: tops.a, walls: walls.a, center: [x + 0.5, Math.max(0, H.at(x, y)) / 2 - BASE / 2, y + 0.5] };
}
