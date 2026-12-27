// El mapa en papel plegado, visto desde arriba. Cada casilla se arma con caras planas
// (polígonos) de un papel de color: la cara que mira a la luz, arriba a la izquierda, va
// más clara, y cada pliegue lleva un filo. Lo más alto proyecta una sombra recortada
// sobre lo más bajo.
//
// renderMap pinta el estado entero en un lienzo. Sirve para dos cosas: tal cual, es el
// plano que muestra el editor; con { relieve: true } es la textura de las caras de arriba
// del tablero 3D, y entonces deja afuera lo que ahí tiene volumen propio (paredes, caño,
// palanca, postes).

import { tileAt, walkable } from '../core/game.js';
import { WALLS } from '../data/terrain.js';
import { PAPELES, tono } from '../art/origami.js';
import { hash, heightMap } from './relieve.js';

export { hash };

export const T = 40;

// Papeles del mapa, del pliegue en sombra (-3) a la cara iluminada (2).
const MAPA = {
  ...PAPELES,
  calle: ['#6d655d', '#827970', '#968c82', '#a69c91', '#b5ab9f', '#c3b9ad'],
  chapa: ['#4d5964', '#5d6a76', '#6d7b88', '#7d8b98', '#8c9aa6', '#9aa8b3'],
  techo: ['#1b2130', '#252c3e', '#30394e', '#3c4660', '#4a5673', '#5a6787'],
  ladrillo: ['#693629', '#824434', '#9a5441', '#b06650', '#c37a62', '#d38f77'],
  cobre: ['#653619', '#824823', '#a25d30', '#c07843', '#d6935e', '#e7ae7d'],
  verdin: ['#2f6258', '#3d7a6d', '#4e9282', '#63a896', '#7cbcaa', '#98cebd'],
  pasarela: ['#5c4a2c', '#735e38', '#8b7346', '#a28856', '#b89d68', '#cbb17c'],
  madera: ['#33261f', '#402f26', '#4e3a2e', '#5d4638', '#6c5343', '#7b604e'],
  piedra: ['#45423f', '#55514d', '#65615c', '#75706a', '#858079', '#959088'],
  hierro: ['#1e2126', '#292d34', '#353a43', '#424853', '#505763', '#5f6773'],
  luz: ['#b9842f', '#d39c3b', '#e8b64f', '#f6cf6c', '#fde295', '#fff2c4'],
  rojo: ['#6e1f17', '#8d2a1f', '#ad382a', '#c94a38', '#de6450', '#ee8672'],
  agua: ['#1c5876', '#286f90', '#3888a9', '#50a1bf', '#72bbd2', '#98d3e3']
};
export const papel = (nombre, t = 0) => tono(nombre, t, MAPA);

const LUZ = [-0.6, -0.8];
const SOMBRA = 'rgba(16,19,34,.3)';
const SX = 8, SY = 6;            // sombra corta de los adornos
const KX = 0.36 * T, KY = 0.3 * T;   // cuánto corre la sombra por cada casilla de altura

/* ---------- caras de papel ---------- */

// Una cara: polígono con un degradé leve hacia la luz, sellado contra las vecinas, y con
// filo claro u oscuro en cada borde según hacia dónde mire. pts es [x0, y0, x1, y1, …]
// relativo a (ox, oy). Opciones: dif (tonos de punta a punta), ang (hacia dónde aclara,
// en grados), filo (0 = sin filo, 1 = normal).
export function cara(g, ox, oy, nombre, t, pts, o = {}) {
  const dif = o.dif ?? 0.3, ang = ((o.ang ?? 235) * Math.PI) / 180;
  const dx = Math.cos(ang), dy = Math.sin(ang);
  let a = Infinity, b = -Infinity;
  g.beginPath();
  for (let i = 0; i < pts.length; i += 2) {
    const X = ox + pts[i], Y = oy + pts[i + 1];
    if (i) g.lineTo(X, Y); else g.moveTo(X, Y);
    const p = X * dx + Y * dy;
    if (p < a) a = p;
    if (p > b) b = p;
  }
  g.closePath();
  let fill = papel(nombre, t);
  if (dif && b - a > 0.5) {
    const gr = g.createLinearGradient(dx * a, dy * a, dx * b, dy * b);
    gr.addColorStop(0, papel(nombre, t - dif / 2));
    gr.addColorStop(1, papel(nombre, t + dif / 2));
    fill = gr;
  }
  g.fillStyle = fill;
  g.fill();
  g.strokeStyle = fill; g.lineWidth = 0.5; g.lineJoin = 'round';
  g.stroke();
  const k = o.filo ?? 1;
  if (k) filos(g, ox, oy, pts, k);
}

function filos(g, ox, oy, pts, k) {
  const n = pts.length / 2;
  let area = 0;
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; area += pts[i * 2] * pts[j * 2 + 1] - pts[j * 2] * pts[i * 2 + 1]; }
  const giro = area > 0 ? 1 : -1;
  for (const lit of [true, false]) {
    g.beginPath();
    let any = false;
    for (let i = 0; i < n; i++) {
      const j = (i + 1) % n;
      const x0 = pts[i * 2], y0 = pts[i * 2 + 1], x1 = pts[j * 2], y1 = pts[j * 2 + 1], l = Math.hypot(x1 - x0, y1 - y0);
      if (l < 1.5) continue;
      const d = ((y1 - y0) * giro * LUZ[0] - (x1 - x0) * giro * LUZ[1]) / l;   // normal hacia afuera · luz
      if (lit ? d > 0.25 : d < -0.25) { g.moveTo(ox + x0, oy + y0); g.lineTo(ox + x1, oy + y1); any = true; }
    }
    if (!any) continue;
    g.strokeStyle = lit ? `rgba(255,255,255,${0.2 * k})` : `rgba(0,0,0,${0.28 * k})`;
    g.lineWidth = 0.6; g.lineCap = 'round';
    g.stroke();
  }
}

function plano(g, ox, oy, color, pts) {
  g.beginPath();
  for (let i = 0; i < pts.length; i += 2) { if (i) g.lineTo(ox + pts[i], oy + pts[i + 1]); else g.moveTo(ox + pts[i], oy + pts[i + 1]); }
  g.closePath();
  g.fillStyle = color;
  g.fill();
}

/* ---------- suelos ---------- */

// Calle: una hoja plegada en diagonal, alternando el sentido como un teselado.
function calle(g, px, py, x, y) {
  const n = (hash(x, y, 1) - 0.5) * 0.5, m = (hash(x, y, 2) - 0.5) * 0.3;
  if ((x + y) % 2 === 0) {
    cara(g, px, py, 'calle', 0.3 + n, [0, 0, T, 0, 0, T], { filo: 0.55 });
    cara(g, px, py, 'calle', -0.3 + n + m, [T, 0, T, T, 0, T], { filo: 0.55 });
  } else {
    cara(g, px, py, 'calle', 0.05 + n, [0, 0, T, 0, T, T], { filo: 0.55 });
    cara(g, px, py, 'calle', -0.05 + n + m, [0, 0, T, T, 0, T], { filo: 0.55 });
  }
}

function vias(g, px, py) {
  for (const sy of [3, 16.3, 29.6]) {                       // durmientes
    cara(g, px, py, 'madera', 0.6, [5, sy, 35, sy, 35, sy + 4, 5, sy + 4], { filo: 0.7 });
    cara(g, px, py, 'madera', -1.2, [5, sy + 4, 35, sy + 4, 35, sy + 6.5, 5, sy + 6.5], { filo: 0 });
  }
  for (const rx of [10, 27]) {                              // rieles: un pliegue en V invertida
    plano(g, px, py, 'rgba(16,19,34,.3)', [rx + 3.5, 0, rx + 5.5, 0, rx + 5.5, T, rx + 3.5, T]);
    cara(g, px, py, 'hierro', 1.9, [rx, 0, rx + 2, 0, rx + 2, T, rx, T], { filo: 0, dif: 0 });
    cara(g, px, py, 'hierro', -0.6, [rx + 2, 0, rx + 4, 0, rx + 4, T, rx + 2, T], { filo: 0, dif: 0 });
  }
}

// Chapa del callejón: plegada en cruz, como una punta de diamante muy chata.
function chapa(g, px, py, x, y) {
  const n = (hash(x, y, 3) - 0.5) * 0.4, c = T / 2;
  cara(g, px, py, 'chapa', 0.5 + n, [0, 0, T, 0, c, c], { filo: 0.5 });
  cara(g, px, py, 'chapa', 0.15 + n, [0, 0, c, c, 0, T], { filo: 0.5 });
  cara(g, px, py, 'chapa', -0.25 + n, [T, 0, T, T, c, c], { filo: 0.5 });
  cara(g, px, py, 'chapa', -0.6 + n, [0, T, c, c, T, T], { filo: 0.5 });
}

// Pasarela: papel plegado en acordeón, con un larguero de hierro del lado de afuera.
function pasarela(g, px, py, x, y, s) {
  for (let i = 0; i < 5; i++) {
    const y0 = i * 8;
    cara(g, px, py, 'pasarela', i % 2 ? -0.75 : 0.7, [0, y0, T, y0, T, y0 + 8, 0, y0 + 8], { filo: 0.6, dif: 0.25, ang: i % 2 ? 90 : 270 });
  }
  const mine = ch => ch === 'w' || ch === 'e' || ch === 'L';
  for (const side of [-1, 1]) {
    if (mine(tileAt(s, x + side, y))) continue;
    const a = side < 0 ? 0 : T - 5;
    cara(g, px, py, 'hierro', 1.3, [a, 0, a + 2.5, 0, a + 2.5, T, a, T], { filo: 0, dif: 0 });
    cara(g, px, py, 'hierro', -0.9, [a + 2.5, 0, a + 5, 0, a + 5, T, a + 2.5, T], { filo: 0, dif: 0 });
  }
}

// Flecha de papel plegada por el medio, apuntando a la salida.
function flecha(g, px, py, nombre, cy = 20) {
  plano(g, px + 1.6, py + 2.2, 'rgba(16,19,34,.3)', [20, cy - 14, 32, cy, 25, cy, 25, cy + 13, 15, cy + 13, 15, cy, 8, cy]);
  cara(g, px, py, nombre, 1.4, [20, cy - 14, 20, cy + 13, 15, cy + 13, 15, cy, 8, cy], { dif: 0.2 });
  cara(g, px, py, nombre, -0.4, [20, cy - 14, 32, cy, 25, cy, 25, cy + 13, 20, cy + 13], { dif: 0.2 });
}

function salida(g, px, py, x, y, s, relieve) {
  const c = T / 2;
  cara(g, px, py, 'luz', 1.6, [0, 0, T, 0, c, c]);
  cara(g, px, py, 'luz', 0.9, [0, 0, c, c, 0, T]);
  cara(g, px, py, 'luz', 0.3, [T, 0, T, T, c, c]);
  cara(g, px, py, 'luz', -0.4, [0, T, c, c, T, T]);
  flecha(g, px, py, 'navy', 21);
  for (const side of relieve ? [] : [-1, 1]) {              // postes en los extremos del portal
    if (tileAt(s, x + side, y) === 'E') continue;
    const a = side < 0 ? 0 : T - 6;
    cara(g, px, py, 'oro', 1.4, [a, 0, a + 3, 0, a + 3, T, a, T], { filo: 0.6, dif: 0 });
    cara(g, px, py, 'oro', -1.4, [a + 3, 0, a + 6, 0, a + 6, T, a + 3, T], { filo: 0.6, dif: 0 });
  }
}

function galeria(g, px, py, x, y) {
  for (let i = 0; i < 4; i++) {
    const n = (hash(x * 4 + i, y, 14) - 0.5) * 0.6;
    cara(g, px, py, 'madera', (i % 2 ? -0.5 : 0.3) + n, [i * 10, 0, i * 10 + 10, 0, i * 10 + 10, T, i * 10, T], { filo: 0.5 });
  }
}

function palanca(g, px, py, pulled, relieve) {
  plano(g, px + 2, py + 3, 'rgba(16,19,34,.32)', [7, 24, 33, 24, 33, 36, 7, 36]);
  if (relieve) return;
  cara(g, px, py, 'oro', 1.3, [10, 22, 30, 22, 33, 29, 7, 29]);
  cara(g, px, py, 'oro', -1.2, [7, 29, 33, 29, 33, 36, 7, 36]);
  plano(g, px, py, '#141829', [14, 24.5, 26, 24.5, 27, 27, 13, 27]);
  const dir = pulled ? 1 : -1, kx = 20 + dir * 10, ky = 9;
  cara(g, px, py, 'hierro', 1.9, [19, 26, 21.4, 26, kx + 1.2, ky, kx - 1.2, ky], { dif: 0 });
  const p = pulled ? 'agua' : 'rojo';
  plano(g, px + 1.4, py + 2, 'rgba(16,19,34,.3)', [kx, ky - 6, kx + 6, ky, kx, ky + 6, kx - 6, ky]);
  cara(g, px, py, p, 1.6, [kx, ky - 6, kx, ky, kx - 6, ky]);
  cara(g, px, py, p, 0.4, [kx, ky - 6, kx + 6, ky, kx, ky]);
  cara(g, px, py, p, -0.3, [kx - 6, ky, kx, ky, kx, ky + 6]);
  cara(g, px, py, p, -1.4, [kx, ky, kx + 6, ky, kx, ky + 6]);
}

/* ---------- edificios ---------- */

const masa = ch => WALLS.has(ch);                              // lo que forma parte de un edificio

// Tapa de una caja vista desde arriba: plana, con chaflán hacia cada lado que da a algo
// más bajo. bottom recorta la tapa cuando debajo va la fachada. Devuelve true si no
// tiene ningún chaflán (está en el interior de la manzana).
function tapa(g, px, py, x, y, H, bottom = T, nombre = 'techo', B = 9) {
  const mine = H.at(x, y);
  const open = (dx, dy) => H.at(x + dx, y + dy) < mine - 0.15;
  const N = open(0, -1), W = open(-1, 0), E = open(1, 0), S = bottom === T && open(0, 1);
  const l = W ? B : 0, r = E ? T - B : T, t = N ? Math.min(B, bottom - 4) : 0, b = S ? T - B : bottom;
  const n = (hash(x, y, 9) - 0.5) * 0.35;
  if ((x + y) % 2 === 0) {
    cara(g, px, py, nombre, 0.25 + n, [l, t, r, t, l, b], { filo: 0.5 });
    cara(g, px, py, nombre, -0.2 + n, [r, t, r, b, l, b], { filo: 0.5 });
  } else {
    cara(g, px, py, nombre, 0.1 + n, [l, t, r, t, r, b], { filo: 0.5 });
    cara(g, px, py, nombre, -0.05 + n, [l, t, r, b, l, b], { filo: 0.5 });
  }
  if (N) cara(g, px, py, nombre, 1.9, [0, 0, T, 0, r, t, l, t], { dif: 0.5, ang: 270 });
  if (W) cara(g, px, py, nombre, 1.2, [0, 0, l, t, l, b, 0, bottom], { dif: 0.5, ang: 180 });
  if (E) cara(g, px, py, nombre, -1.4, [T, 0, T, bottom, r, b, r, t], { dif: 0.5, ang: 180 });
  if (S) cara(g, px, py, nombre, -2.1, [0, T, l, b, r, b, T, T], { dif: 0.5, ang: 270 });
  return !N && !W && !E && !S && bottom === T;
}

// Detalle de azotea, solo en casillas del interior. Devuelve 'chimney' si puso una.
function azotea(g, px, py, x, y, relieve) {
  const h = hash(x, y, 10);
  if (h < 0.1) {                                            // chimenea: caja de papel dorado
    plano(g, px + SX * 0.7, py + SY * 0.7, SOMBRA, [13, 12, 27, 12, 27, 30, 13, 30]);
    if (relieve) { plano(g, px, py, papel('techo', -2.4), [13, 13, 27, 13, 27, 27, 13, 27]); return 'chimney'; }
    cara(g, px, py, 'oro', -1.6, [13, 24, 27, 24, 27, 30, 13, 30]);
    cara(g, px, py, 'oro', 1.4, [13, 10, 27, 10, 27, 24, 13, 24]);
    plano(g, px, py, '#141829', [16, 13, 24, 13, 24, 21, 16, 21]);
    plano(g, px, py, 'rgba(255,255,255,.12)', [16, 19, 24, 19, 24, 21, 16, 21]);
    return 'chimney';
  }
  if (h < 0.19) {                                           // claraboya: cuatro vidrios encendidos en su marco
    plano(g, px, py, papel('techo', -2.8), [8, 9, 32, 9, 32, 31, 8, 31]);
    cara(g, px, py, 'luz', 1.5, [10, 11, 19.5, 11, 19.5, 19.5, 10, 19.5]);
    cara(g, px, py, 'luz', 0.6, [20.5, 11, 30, 11, 30, 19.5, 20.5, 19.5]);
    cara(g, px, py, 'luz', 0.1, [10, 20.5, 19.5, 20.5, 19.5, 29, 10, 29]);
    cara(g, px, py, 'luz', -0.9, [20.5, 20.5, 30, 20.5, 30, 29, 20.5, 29]);
  } else if (h < 0.25) {                                    // caño de cobre que cruza la azotea
    plano(g, px + 1, py + SY * 0.6, SOMBRA, [0, 15, T, 15, T, 25, 0, 25]);
    cara(g, px, py, 'cobre', 1.4, [0, 15, T, 15, T, 19, 0, 19], { filo: 0.6, dif: 0 });
    cara(g, px, py, 'cobre', 0, [0, 19, T, 19, T, 22, 0, 22], { filo: 0, dif: 0 });
    cara(g, px, py, 'cobre', -1.6, [0, 22, T, 22, T, 25, 0, 25], { filo: 0.6, dif: 0 });
    cara(g, px, py, 'oro', 1.2, [16, 13.5, 23, 13.5, 23, 20, 16, 20], { dif: 0 });
    cara(g, px, py, 'oro', -1, [16, 20, 23, 20, 23, 26.5, 16, 26.5], { dif: 0 });
  }
  return null;
}

// Pared vista de frente: se dibuja cuando debajo hay suelo.
function fachada(g, px, py, x, y, H) {
  const top = 13;
  const fold = 12 + Math.floor(hash(x, y, 11) * 16);
  cara(g, px, py, 'ladrillo', 0.35, [0, top, fold, top, fold, T, 0, T], { dif: 0.5, ang: 270 });
  cara(g, px, py, 'ladrillo', -0.35, [fold, top, T, top, T, T, fold, T], { dif: 0.5, ang: 270 });
  const h = hash(x, y, 12);
  if (h < 0.42) {                                           // ventana con luz
    plano(g, px, py, papel('ladrillo', -3), [12, 18, 28, 18, 28, 35, 12, 35]);
    cara(g, px, py, 'luz', 1.3, [14, 20, 26, 20, 14, 33], { filo: 0.6 });
    cara(g, px, py, 'luz', 0.1, [26, 20, 26, 33, 14, 33], { filo: 0.6 });
    plano(g, px, py, papel('ladrillo', -3), [19.3, 20, 20.7, 20, 20.7, 33, 19.3, 33]);
  } else if (h < 0.7) {                                     // bajante de cobre
    cara(g, px, py, 'cobre', 1.2, [16, top, 19.5, top, 19.5, T, 16, T], { filo: 0, dif: 0 });
    cara(g, px, py, 'cobre', -0.9, [19.5, top, 23, top, 23, T, 19.5, T], { filo: 0, dif: 0 });
    cara(g, px, py, 'oro', 1, [14.5, 24, 19.5, 24, 19.5, 28, 14.5, 28], { dif: 0 });
    cara(g, px, py, 'oro', -1.2, [19.5, 24, 24.5, 24, 24.5, 28, 19.5, 28], { dif: 0 });
  }
  plano(g, px, py, 'rgba(10,12,24,.3)', [0, top, T, top, T, top + 2.6, 0, top + 2.6]);   // sombra del alero
  plano(g, px, py, 'rgba(10,12,24,.22)', [0, T - 3, T, T - 3, T, T, 0, T]);
  tapa(g, px, py, x, y, H, top);
}

// Aspillera: un murete de piedra con la ranura por donde tiran los arqueros.
function aspillera(g, px, py, x, y, s) {
  const horizontal = walkable(s, x - 1, y) || walkable(s, x + 1, y) || !(walkable(s, x, y - 1) || walkable(s, x, y + 1));
  const n = (hash(x, y, 13) - 0.5) * 0.4;
  if (horizontal) {
    cara(g, px, py, 'piedra', 0.9 + n, [0, 0, T, 0, T, 14, 0, 14], { dif: 0.4, ang: 270 });
    cara(g, px, py, 'piedra', -0.7 + n, [0, 26, T, 26, T, T, 0, T], { dif: 0.4, ang: 270 });
    plano(g, px, py, '#10131f', [0, 14, T, 14, T, 26, 0, 26]);
    cara(g, px, py, 'oro', 0.9, [2, 12, 38, 12, 38, 15, 2, 15], { dif: 0, filo: 0.7 });
    cara(g, px, py, 'oro', -1.8, [2, 25, 38, 25, 38, 28, 2, 28], { dif: 0, filo: 0.7 });
  } else {
    cara(g, px, py, 'piedra', 0.9 + n, [0, 0, 14, 0, 14, T, 0, T], { dif: 0.4, ang: 180 });
    cara(g, px, py, 'piedra', -0.7 + n, [26, 0, T, 0, T, T, 26, T], { dif: 0.4, ang: 180 });
    plano(g, px, py, '#10131f', [14, 0, 26, 0, 26, T, 14, T]);
    cara(g, px, py, 'oro', 0.9, [12, 2, 15, 2, 15, 38, 12, 38], { dif: 0, filo: 0.7 });
    cara(g, px, py, 'oro', -1.8, [25, 2, 28, 2, 28, 38, 25, 38], { dif: 0, filo: 0.7 });
  }
}

// Puerta: un sobre de papel de hierro con el volante de latón en el medio.
function puerta(g, px, py, x, y, s, open) {
  const pasoEO = walkable(s, x - 1, y) || walkable(s, x + 1, y) || !(walkable(s, x, y - 1) || walkable(s, x, y + 1));
  if (open) {
    cara(g, px, py, 'hierro', -1.8, [0, 0, T, 0, T, T, 0, T], { filo: 0 });
    cara(g, px, py, 'chapa', -1.6, pasoEO ? [0, 8, T, 8, T, 32, 0, 32] : [8, 0, 32, 0, 32, T, 8, T], { filo: 0.5 });
    if (pasoEO) {
      cara(g, px, py, 'hierro', 1.3, [0, 0, T, 0, T, 5, 0, 5], { dif: 0 }); cara(g, px, py, 'oro', 0.6, [0, 5, T, 5, T, 8, 0, 8], { dif: 0 });
      cara(g, px, py, 'oro', -1.2, [0, 32, T, 32, T, 35, 0, 35], { dif: 0 }); cara(g, px, py, 'hierro', -0.6, [0, 35, T, 35, T, T, 0, T], { dif: 0 });
    } else {
      cara(g, px, py, 'hierro', 1.3, [0, 0, 5, 0, 5, T, 0, T], { dif: 0 }); cara(g, px, py, 'oro', 0.6, [5, 0, 8, 0, 8, T, 5, T], { dif: 0 });
      cara(g, px, py, 'oro', -1.2, [32, 0, 35, 0, 35, T, 32, T], { dif: 0 }); cara(g, px, py, 'hierro', -0.6, [35, 0, T, 0, T, T, 35, T], { dif: 0 });
    }
    return;
  }
  const c = T / 2;
  plano(g, px, py, papel('hierro', -3), [0, 0, T, 0, T, T, 0, T]);
  cara(g, px, py, 'hierro', 1.5, [2, 2, 38, 2, c, c]);
  cara(g, px, py, 'hierro', 0.7, [2, 2, c, c, 2, 38]);
  cara(g, px, py, 'hierro', -0.5, [38, 2, 38, 38, c, c]);
  cara(g, px, py, 'hierro', -1.4, [2, 38, c, c, 38, 38]);
  // volante: un molinete de ocho caras
  plano(g, px + 1.2, py + 1.8, 'rgba(8,10,20,.45)', octo(c, c, 8.5));
  const o = octo(c, c, 8);
  for (let i = 0; i < 8; i++) {
    const j = (i + 1) % 8;
    cara(g, px, py, 'oro', [1.6, 1.0, 0.2, -0.7, -1.6, -1.1, -0.2, 0.8][i], [c, c, o[i * 2], o[i * 2 + 1], o[j * 2], o[j * 2 + 1]], { dif: 0.2, filo: 0.6 });
  }
  plano(g, px, py, '#141829', octo(c, c, 2.2));
}

function octo(cx, cy, r) {
  const out = [];
  for (let i = 0; i < 8; i++) { const a = ((i * 45 - 112.5) * Math.PI) / 180; out.push(cx + r * Math.cos(a), cy + r * Math.sin(a)); }
  return out;
}

/* ---------- acueducto ---------- */

function acueducto(g, px, py, x, y, ch, s, H, relieve) {
  const n = (hash(x, y, 5) - 0.5) * 0.4;
  if (relieve) {                                            // solo el muro: el caño va con volumen
    tapa(g, px, py, x, y, H, T, 'piedra', 5);
    plano(g, px, py, 'rgba(8,10,20,.42)', [13, 0, 36, 0, 36, T, 13, T]);
    return;
  }
  cara(g, px, py, 'piedra', -1.9 + n, [0, 0, T, 0, T, T, 0, T], { filo: 0.4 });
  plano(g, px, py, 'rgba(8,10,20,.35)', [28, 0, 35, 0, 35, T, 28, T]);              // sombra del caño
  // el caño: un prisma de cuatro caras a lo largo
  const tiras = [[8, 13.5, 1.7], [13.5, 20, 0.7], [20, 26, -0.5], [26, 31, -1.7]];
  for (const [a, b, t] of tiras) cara(g, px, py, 'cobre', t, [a, 0, b, 0, b, T, a, T], { filo: 0.35, dif: 0.25, ang: 270 });
  if (hash(x, y, 6) < 0.5) {                                 // verdín: un triangulito de papel verde
    const vy = 12 + hash(x, y, 7) * 14, vx = hash(x, y, 8) < 0.5 ? 13.5 : 20;
    cara(g, px, py, 'verdin', vx < 15 ? 0.6 : -0.4, [vx, vy, vx + 5.5, vy + 3, vx, vy + 10], { filo: 0.5 });
  }
  const up = tileAt(s, x, y - 1), down = tileAt(s, x, y + 1);
  const pipe = c => c === 'a' || c === 'o';
  // brida de latón entre tramo y tramo
  cara(g, px, py, 'oro', 1.5, [5, 0, 13.5, 0, 13.5, 6, 5, 6], { dif: 0, filo: 0.7 });
  cara(g, px, py, 'oro', 0.5, [13.5, 0, 20, 0, 20, 6, 13.5, 6], { dif: 0, filo: 0.7 });
  cara(g, px, py, 'oro', -0.8, [20, 0, 26, 0, 26, 6, 20, 6], { dif: 0, filo: 0.7 });
  cara(g, px, py, 'oro', -2, [26, 0, 34, 0, 34, 6, 26, 6], { dif: 0, filo: 0.7 });
  if (!pipe(up) && up !== ' ') plano(g, px, py, papel('piedra', -1.9), [0, 0, T, 0, T, 1.5, 0, 1.5]);
  if (ch === 'o') {                                         // aliviadero: boca hacia la avenida
    const east = walkable(s, x + 1, y) || !walkable(s, x - 1, y);
    const fx = v => (east ? v : T - v);
    plano(g, px, py + 3, 'rgba(8,10,20,.35)', [fx(24), 12, fx(T), 9, fx(T), 31, fx(24), 28]);
    cara(g, px, py, 'cobre', 1.5, [fx(22), 13, fx(35), 11, fx(35), 17, fx(22), 18], { dif: 0.2 });
    cara(g, px, py, 'cobre', 0.3, [fx(22), 18, fx(35), 17, fx(35), 23, fx(22), 23], { dif: 0.2 });
    cara(g, px, py, 'cobre', -1.4, [fx(22), 23, fx(35), 23, fx(35), 29, fx(22), 27], { dif: 0.2 });
    cara(g, px, py, 'oro', 1.4, [fx(34), 9, fx(T), 9, fx(T), 20, fx(34), 20], { dif: 0 });
    cara(g, px, py, 'oro', -1.5, [fx(34), 20, fx(T), 20, fx(T), 31, fx(34), 31], { dif: 0 });
    plano(g, px, py, s.leverPulled ? papel('agua', 1) : '#10131f', [fx(37), 13, fx(T), 13, fx(T), 27, fx(37), 27]);
  }
  if (!pipe(down)) {                                        // remate con la tapa de la válvula
    cara(g, px, py, 'piedra', -1.2, [0, 31, T, 31, T, T, 0, T], { filo: 0.5 });
    cara(g, px, py, 'oro', 1.2, [6, 24, 20, 24, 20, 33, 6, 33], { dif: 0.2 });
    cara(g, px, py, 'oro', -0.9, [20, 24, 34, 24, 34, 33, 20, 33], { dif: 0.2 });
    cara(g, px, py, 'oro', -2.2, [6, 33, 34, 33, 34, 36, 6, 36], { dif: 0, filo: 0 });
  }
}

/* ---------- escalera ---------- */

// Cuatro escalones que suben hacia la casilla vecina más alta.
export function stairDir(s, x, y, H) {
  let best = [0, -1], top = -Infinity;
  for (const d of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
    const h = H.at(x + d[0], y + d[1]);
    if (walkable(s, x + d[0], y + d[1]) && h > top) { top = h; best = d; }
  }
  return best;
}

function escalera(g, px, py, x, y, s, H) {
  const [dx, dy] = stairDir(s, x, y, H);
  for (let i = 0; i < 4; i++) {
    // i = 0 es el escalón más bajo, el más alejado de la casilla alta
    const a = dx > 0 || dy > 0 ? i * 10 : 30 - i * 10;
    const pts = dx ? [a, 0, a + 10, 0, a + 10, T, a, T] : [0, a, T, a, T, a + 10, 0, a + 10];
    cara(g, px, py, 'piedra', 0.2 + i * 0.5, pts, { filo: 0.8, dif: 0.25 });
  }
}

/* ---------- sombras ---------- */

// Sombra recortada de lo más alto sobre una casilla. La luz viene de arriba a la
// izquierda: cada borde corre su sombra hacia la derecha y hacia abajo, más lejos cuanto
// más alto es el desnivel. Se unen las de la casilla de la izquierda, la de arriba y la
// de la esquina en un solo trazo, para que no se oscurezcan dos veces.
function sombras(g, px, py, x, y, H) {
  const h = H.at(x, y);
  const lim = d => [Math.min(T, d * KX), Math.min(T, d * KY)];
  const dW = H.at(x - 1, y) - h, dN = H.at(x, y - 1) - h, dNW = H.at(x - 1, y - 1) - h;
  if (dW < 0.15 && dN < 0.15 && dNW < 0.15) return;
  g.beginPath();
  const poly = pts => { for (let i = 0; i < pts.length; i += 2) { if (i) g.lineTo(px + pts[i], py + pts[i + 1]); else g.moveTo(px + pts[i], py + pts[i + 1]); } g.closePath(); };
  if (dW >= 0.15) { const [a, b] = lim(dW); poly([0, 0, a, b, a, T, 0, T]); }
  if (dN >= 0.15) { const [a, b] = lim(dN); poly([0, 0, T, 0, T, b, a, b]); }
  if (dNW >= 0.15) { const [a, b] = lim(dNW); poly([0, 0, a, 0, a, b, 0, b]); }
  g.fillStyle = SOMBRA;
  g.fill('nonzero');
}

/* ---------- grano del papel ---------- */

let grano = null;
function texturas() {
  if (grano) return grano;
  const fino = document.createElement('canvas');
  fino.width = fino.height = 256;
  let seed = 20240519;
  const rnd = () => ((seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff);
  let g = fino.getContext('2d');
  let img = g.createImageData(256, 256);
  for (let i = 0; i < img.data.length; i += 4) {
    const v = 128 + (rnd() + rnd() - 1) * 46;
    img.data[i] = img.data[i + 1] = img.data[i + 2] = v; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
  const nube = document.createElement('canvas');
  nube.width = nube.height = 48;
  g = nube.getContext('2d');
  img = g.createImageData(48, 48);
  for (let i = 0; i < img.data.length; i += 4) {
    const v = 128 + (rnd() - 0.5) * 70;
    img.data[i] = img.data[i + 1] = img.data[i + 2] = v; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
  grano = { fino, nube };
  return grano;
}

// Fibra fina y manchas suaves sobre un rectángulo ya pintado (todo opaco).
export function granoDePapel(g, w, h, q) {
  const { fino, nube } = texturas();
  g.save();
  g.setTransform(1, 0, 0, 1, 0, 0);
  g.beginPath(); g.rect(0, 0, w * q, h * q); g.clip();
  g.globalCompositeOperation = 'soft-light';
  g.globalAlpha = 0.55;
  g.fillStyle = g.createPattern(fino, 'repeat');
  g.fillRect(0, 0, w * q, h * q);
  g.globalAlpha = 0.5;
  g.imageSmoothingEnabled = true;
  g.imageSmoothingQuality = 'high';
  const cell = 48 * 7 * q;                                   // cada punto de la nube ocupa 7 px lógicos
  for (let y = 0; y < h * q; y += cell) for (let x = 0; x < w * q; x += cell) g.drawImage(nube, x, y, cell, cell);
  g.restore();
}

/* ---------- el mapa entero ---------- */

// Pinta el mapa a q píxeles por unidad. Opciones: relieve (textura para el tablero 3D)
// y grietas (marca las filas que caen al final del turno). Devuelve dónde hay
// chimeneas, en casillas, para el vapor.
export function renderMap(g, s, q = 1, o = {}) {
  const relieve = !!o.relieve;
  g.setTransform(1, 0, 0, 1, 0, 0);
  g.clearRect(0, 0, s.w * T * q, s.h * T * q);
  g.setTransform(q, 0, 0, q, 0, 0);
  const rows = s.h - s.fallen;
  const H = heightMap(s, rows);
  const chimneys = [];
  for (let y = 0; y < rows; y++) {
    for (let x = 0; x < s.w; x++) {
      const ch = s.tiles[y][x], px = x * T, py = y * T;
      if (ch === '.') calle(g, px, py, x, y);
      else if (ch === 'r') { calle(g, px, py, x, y); vias(g, px, py); }
      else if (ch === 'p') chapa(g, px, py, x, y);
      else if (ch === 'w') pasarela(g, px, py, x, y, s);
      else if (ch === 'e') { pasarela(g, px, py, x, y, s); flecha(g, px, py, 'crema'); }
      else if (ch === 'L') { pasarela(g, px, py, x, y, s); palanca(g, px, py, s.leverPulled, relieve); }
      else if (ch === 'E') salida(g, px, py, x, y, s, relieve);
      else if (ch === 'g') galeria(g, px, py, x, y);
      else if (ch === 't') escalera(g, px, py, x, y, s, H);
      else if (ch === 's') { if (relieve) tapa(g, px, py, x, y, H, T, 'piedra', 6); else aspillera(g, px, py, x, y, s); }
      else if (ch === 'D') { if (relieve) tapa(g, px, py, x, y, H, T, 'hierro', 6); else puerta(g, px, py, x, y, s, false); }
      else if (ch === 'd') puerta(g, px, py, x, y, s, true);
      else if (ch === 'a' || ch === 'o') acueducto(g, px, py, x, y, ch, s, H, relieve);
      else {
        const below = tileAt(s, x, y + 1);
        if (!relieve && walkable(s, x, y + 1) && below !== 'g' && !masa(below)) fachada(g, px, py, x, y, H);
        else if (tapa(g, px, py, x, y, H) && azotea(g, px, py, x, y, relieve) === 'chimney') chimneys.push([x, y]);
      }
      sombras(g, px, py, x, y, H);
    }
  }
  if (o.grietas) for (let y = Math.max(0, rows - s.fallPerTurn); y < rows; y++) for (let x = 0; x < s.w; x++) drawCracks(g, x, y);
  granoDePapel(g, s.w * T, rows * T, q);
  g.setTransform(1, 0, 0, 1, 0, 0);
  return chimneys;
}

// Una casilla suelta, con vecinos razonables, para la paleta del editor.
export function previewTile(ch, size = 44) {
  const side = { w: 'w', e: 'w', L: 'w', a: 'a', o: 'a', E: 'E', t: 'w' }[ch];
  const wallish = WALLS.has(ch);
  const mid = wallish && ch !== '#' ? ['.', ch, 'g'] : ch === '#' ? ['#', '#', '#'] : [side === 'w' ? 'w' : '.', ch, '.'];
  const top = ch === '#' ? ['#', '#', '#'] : wallish ? ['#', '#', '#'] : side === 'a' ? ['.', 'a', '.'] : side === 'w' ? ['w', 'w', '.'] : ['.', '.', '.'];
  const bottom = ch === '#' ? ['.', '.', '.'] : wallish ? ['#', '#', '#'] : side === 'a' ? ['.', ch === 'o' ? 'a' : '#', '.'] : top;
  const s = { w: 3, h: 3, fallen: 0, fallPerTurn: 1, tiles: [top, mid, bottom], leverPulled: false };
  const q = Math.max(1, Math.ceil((size * 2) / T));
  const full = document.createElement('canvas');
  full.width = full.height = 3 * T * q;
  renderMap(full.getContext('2d'), s, q);
  const c = document.createElement('canvas');
  c.width = c.height = size * 2;
  const cg = c.getContext('2d');
  cg.imageSmoothingQuality = 'high';
  cg.drawImage(full, T * q, T * q, T * q, T * q, 0, 0, size * 2, size * 2);
  return c;
}

// Rasgaduras de las filas que caen al final del turno: el papel se abre en zigzag.
export function drawCracks(g, x, y) {
  const px = x * T, py = y * T;
  const line = (salt, vertical) => {
    const pts = [];
    let a = 8 + hash(x, y, salt) * 24;
    for (let b = 0; b <= T; b += 5) {
      pts.push(vertical ? [px + a, py + b] : [px + b, py + a]);
      a = Math.max(4, Math.min(T - 4, a + (hash(x + b, y, salt + 1) - 0.5) * 9));
    }
    const path = (ox, oy) => { g.beginPath(); pts.forEach(([X, Y], i) => (i ? g.lineTo(X + ox, Y + oy) : g.moveTo(X + ox, Y + oy))); };
    g.lineJoin = 'miter'; g.lineCap = 'butt';
    path(0.9, 1.1); g.strokeStyle = 'rgba(255,238,214,.5)'; g.lineWidth = 1; g.stroke();
    path(0, 0); g.strokeStyle = 'rgba(14,10,18,.85)'; g.lineWidth = 1.5; g.stroke();
  };
  line(20, hash(x, y, 26) < 0.5);
  if (hash(x, y, 27) < 0.35) line(30, hash(x, y, 26) >= 0.5);
}
