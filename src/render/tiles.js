// El mapa en papel plegado, visto desde arriba. Cada casilla se arma con caras planas
// (polígonos) de un papel de color: la cara que mira a la luz, arriba a la izquierda, va
// más clara, y cada pliegue lleva un filo. Lo más alto proyecta una sombra recortada
// sobre lo más bajo.
//
// La ciudad es una nave y este capítulo pasa en un distrito pobre del Borde: cubierta de
// casco remendada, contenedores apilados que hacen de casas, chatarra. Los colores son
// los de la chapa vieja (óxido, petróleo, mostaza, ceniza) sobre acero oscuro. Los
// puestos de guardia son de chapa blindada, y la maquinaria que mantiene todo andando,
// caños, válvulas y bridas, es de cobre y latón.
//
// renderMap pinta el estado entero en un lienzo. Sirve para dos cosas: tal cual, es el
// plano que muestra el editor; con { relieve: true } es la textura de las caras de arriba
// del tablero 3D, y entonces deja afuera lo que ahí tiene volumen propio (paredes, caño,
// palanca, postes, chimeneas).

import { tileAt, walkable } from '../core/game.js';
import { WALLS } from '../data/terrain.js';
import { PAPELES, tono } from '../art/origami.js';
import { hash, heightMap } from './relieve.js';

export { hash };

export const T = 40;

// Papeles del mapa, del pliegue en sombra (-3) a la cara iluminada (2).
const MAPA = {
  ...PAPELES,
  // el Borde
  casco: ['#2c373d', '#38454c', '#45545b', '#53646b', '#63757b', '#75878c'],
  estriada: ['#30302f', '#3d3c3b', '#4b4a48', '#5b5957', '#6c6a67', '#7e7b78'],
  oxido: ['#56251a', '#703222', '#8b422b', '#a65536', '#bf6c48', '#d48860'],
  petroleo: ['#12363d', '#1a474f', '#245a62', '#317078', '#45878d', '#60a0a3'],
  mostaza: ['#7a5a14', '#97731e', '#b48d2a', '#cea73c', '#e0be58', '#eed47c'],
  ceniza: ['#474b52', '#585c64', '#6a6f77', '#7d828a', '#91969c', '#a6aaaf'],
  magenta: ['#6f1c47', '#8f275b', '#b03670', '#cb4f88', '#de70a1', '#ec95ba'],
  blindaje: ['#2a3443', '#384558', '#49586e', '#5c6d85', '#72849b', '#8b9cb1'],
  // la maquinaria
  cobre: ['#5c2f17', '#7a401f', '#9b552a', '#bb6f3a', '#d48c55', '#e8aa78'],
  verdin: ['#2f6258', '#3d7a6d', '#4e9282', '#63a896', '#7cbcaa', '#98cebd'],
  hierro: ['#181b20', '#22262d', '#2e333b', '#3b414b', '#49505b', '#58606c'],
  luz: ['#b9842f', '#d39c3b', '#e8b64f', '#f6cf6c', '#fde295', '#fff2c4'],
  rojo: ['#6e1f17', '#8d2a1f', '#ad382a', '#c94a38', '#de6450', '#ee8672'],
  agua: ['#1c5876', '#286f90', '#3888a9', '#50a1bf', '#72bbd2', '#98d3e3']
};
export const papel = (nombre, t = 0) => tono(nombre, t, MAPA);

const LUZ = [-0.6, -0.8];
const SOMBRA = 'rgba(10,14,22,.34)';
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

export function plano(g, ox, oy, color, pts) {
  g.beginPath();
  for (let i = 0; i < pts.length; i += 2) { if (i) g.lineTo(ox + pts[i], oy + pts[i + 1]); else g.moveTo(ox + pts[i], oy + pts[i + 1]); }
  g.closePath();
  g.fillStyle = color;
  g.fill();
}

const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];

export function remache(g, X, Y, r = 0.9) {
  g.fillStyle = 'rgba(0,0,0,.42)'; g.beginPath(); g.arc(X + 0.3, Y + 0.4, r, 0, 7); g.fill();
  g.fillStyle = 'rgba(255,255,255,.24)'; g.beginPath(); g.arc(X - 0.2, Y - 0.25, r * 0.55, 0, 7); g.fill();
}

function octo(cx, cy, r) {
  const out = [];
  for (let i = 0; i < 8; i++) { const a = ((i * 45 - 112.5) * Math.PI) / 180; out.push(cx + r * Math.cos(a), cy + r * Math.sin(a)); }
  return out;
}

// Volante de válvula: un molinete de ocho caras con el eje oscuro.
export function volante(g, ox, oy, cx, cy, r, nombre = 'oro') {
  plano(g, ox + 1.2, oy + 1.8, 'rgba(8,10,20,.42)', octo(cx, cy, r + 0.5));
  const o = octo(cx, cy, r);
  for (let i = 0; i < 8; i++) {
    const j = (i + 1) % 8;
    cara(g, ox, oy, nombre, [1.6, 1.0, 0.2, -0.7, -1.6, -1.1, -0.2, 0.8][i], [cx, cy, o[i * 2], o[i * 2 + 1], o[j * 2], o[j * 2 + 1]], { dif: 0.2, filo: 0.6 });
  }
  plano(g, ox, oy, '#141829', octo(cx, cy, r * 0.28));
}

/* ---------- suelos del Borde ---------- */

// Juntas de la cubierta: las planchas miden dos casillas y van trabadas, como ladrillos.
function juntas(g, px, py, x, y, k = 1) {
  g.fillStyle = `rgba(6,10,14,${0.36 * k})`; g.fillRect(px, py + T - 1, T, 1);
  g.fillStyle = `rgba(255,255,255,${0.08 * k})`; g.fillRect(px, py, T, 0.8);
  const fuerte = (x + (y & 1)) % 2 === 0;
  g.fillStyle = `rgba(6,10,14,${(fuerte ? 0.36 : 0.1) * k})`; g.fillRect(px, py, 1, T);
  if (fuerte) { g.fillStyle = `rgba(255,255,255,${0.07 * k})`; g.fillRect(px + 1, py, 0.8, T); }
}

// Un remiendo soldado: chapa de otro color, torcida, con sus cuatro remaches.
function parche(g, px, py, x, y, nombre) {
  const k = 0.55 + hash(x, y, 20) * 0.5, cx = 20 + (hash(x, y, 18) - 0.5) * 14 * (1.05 - k) * 2, cy = 20 + (hash(x, y, 19) - 0.5) * 14 * (1.05 - k) * 2;
  const a = hash(x, y, 21) * 6, b = hash(x, y, 22) * 6, c = hash(x, y, 23) * 6, d = hash(x, y, 24) * 6;
  const pts = [7 + a, 8 + b, 31 - c, 6 + d, 33 - a, 30 - d, 9 + c, 33 - b].map((v, i) => (i % 2 ? cy : cx) + (v - 20) * k);
  plano(g, px + 1, py + 1.4, 'rgba(6,10,14,.4)', pts);
  cara(g, px, py, nombre, -0.5 + (hash(x, y, 25) - 0.5) * 0.8, pts, { dif: 0.5, filo: 0.9 });
  for (let i = 0; i < 8; i += 2) remache(g, px + pts[i] + (pts[i] < cx ? 2.2 : -2.2), py + pts[i + 1] + (pts[i + 1] < cy ? 2.2 : -2.2), 0.75);
}

// Pintura de peligro gastada: tiras amarillas en diagonal.
function franja(g, px, py, x, y) {
  const vertical = hash(x, y, 26) < 0.5, o = 6 + hash(x, y, 27) * 22;
  g.save();
  g.beginPath(); g.rect(px + (vertical ? o : 0), py + (vertical ? 0 : o), vertical ? 7 : T, vertical ? T : 7); g.clip();
  g.globalAlpha = 0.5 + hash(x, y, 28) * 0.3;
  for (let i = -1; i < 7; i++) {
    const t = i * 8 + hash(x, y, 29) * 4;
    plano(g, px, py, papel('mostaza', 0.6), vertical ? [o, t, o + 7, t + 4, o + 7, t + 8, o, t + 4] : [t, o, t + 4, o + 7, t + 8, o + 7, t + 4, o]);
  }
  g.restore();
}

// Papelitos, latas y recortes tirados.
function basura(g, px, py, x, y, n) {
  const tinta = ['crema', 'magenta', 'mostaza', 'ceniza', 'oxido', 'petroleo', 'crema'];
  for (let i = 0; i < n; i++) {
    const cx = 5 + hash(x, y, 30 + i) * 30, cy = 5 + hash(x, y, 34 + i) * 30, r = 1.6 + hash(x, y, 38 + i) * 2.2, a = hash(x, y, 42 + i) * 6.3;
    const pts = [];
    const lados = hash(x, y, 46 + i) < 0.5 ? 3 : 4;
    for (let k = 0; k < lados; k++) { const an = a + (k * 6.283) / lados; pts.push(cx + Math.cos(an) * r * (k % 2 ? 0.7 : 1.15), cy + Math.sin(an) * r); }
    plano(g, px + 0.7, py + 0.9, 'rgba(6,10,14,.4)', pts);
    cara(g, px, py, tinta[Math.floor(hash(x, y, 50 + i) * tinta.length)], 0.6, pts, { dif: 0.6, filo: 0.8 });
  }
}

function mancha(g, px, py, x, y, color = 'rgba(8,10,12,.2)') {
  const cx = 10 + hash(x, y, 55) * 20, cy = 10 + hash(x, y, 56) * 20, pts = [];
  for (let k = 0; k < 7; k++) { const an = (k * 6.283) / 7, r = 4 + hash(x + k, y, 57) * 7; pts.push(cx + Math.cos(an) * r * 1.3, cy + Math.sin(an) * r); }
  plano(g, px, py, color, pts);
}

// Rejilla: marco de hierro, lamas y, abajo, un caño de cobre que apenas se ve.
function rejilla(g, px, py, x0, y0, x1, y1) {
  plano(g, px, py, papel('hierro', -1.6), caja(x0, y0, x1, y1));
  plano(g, px, py, '#07090d', caja(x0 + 1.5, y0 + 1.5, x1 - 1.5, y1 - 1.5));
  const my = (y0 + y1) / 2;
  plano(g, px, py, papel('cobre', -1.2), caja(x0 + 1.5, my - 2.6, x1 - 1.5, my + 2.6));
  plano(g, px, py, papel('cobre', 0.2), caja(x0 + 1.5, my - 2.6, x1 - 1.5, my - 1));
  for (let lx = x0 + 3; lx < x1 - 2.5; lx += 3.6) {
    plano(g, px, py, papel('hierro', 0.9), caja(lx, y0 + 1.5, lx + 1.1, y1 - 1.5));
    plano(g, px, py, papel('hierro', -0.8), caja(lx + 1.1, y0 + 1.5, lx + 2, y1 - 1.5));
  }
  g.strokeStyle = 'rgba(255,255,255,.14)'; g.lineWidth = 0.6;
  g.strokeRect(px + x0 + 0.3, py + y0 + 0.3, x1 - x0 - 0.6, y1 - y0 - 0.6);
}

// Zanja que cruza la calle de lado a lado con un caño de cobre a la vista; a tramos la
// tapa una plancha.
const CANALETA = 8;
function canaleta(g, px, py, x, y) {
  plano(g, px, py, papel('hierro', -1.8), caja(0, 14.5, T, 26.5));
  plano(g, px, py, '#07090d', caja(0, 15.8, T, 25.2));
  plano(g, px, py, papel('cobre', 1.3), caja(0, 17.4, T, 19.4));
  plano(g, px, py, papel('cobre', 0), caja(0, 19.4, T, 21.6));
  plano(g, px, py, papel('cobre', -1.6), caja(0, 21.6, T, 23.6));
  if (x % 2 === 0) {                                         // brida
    plano(g, px, py, papel('oro', 1.4), caja(17, 16.4, 23, 18.6));
    plano(g, px, py, papel('oro', 0.2), caja(17, 18.6, 23, 22));
    plano(g, px, py, papel('oro', -1.6), caja(17, 22, 23, 24.6));
  }
  plano(g, px, py, 'rgba(255,255,255,.12)', caja(0, 26.5, T, 27.2));
  if (hash(x, y, 95) < 0.38) {                               // plancha que la tapa
    const a = 3 + hash(x, y, 96) * 5, b = T - 3 - hash(x, y, 97) * 5;
    plano(g, px + 0.8, py + 1.2, 'rgba(4,6,10,.45)', caja(a, 12.5, b, 28.5));
    cara(g, px, py, hash(x, y, 98) < 0.3 ? 'oxido' : 'casco', 0.9, caja(a, 12.5, b, 28.5), { dif: 0.5, filo: 0.8 });
    for (const [rx, ry] of [[a + 2.5, 15], [b - 2.5, 15], [a + 2.5, 26], [b - 2.5, 26]]) remache(g, px + rx, py + ry, 0.8);
  }
}

// Número de sector pintado con plantilla, ya medio borrado.
function sello(g, px, py, x, y) {
  g.save();
  g.globalAlpha = 0.5;
  g.strokeStyle = g.fillStyle = papel('crema', 0);
  g.lineWidth = 2;
  g.setLineDash([9, 3]);
  g.beginPath();
  for (let i = 0; i < 6; i++) { const a = (i * 60 + 30) * Math.PI / 180, X = px + 20 + Math.cos(a) * 15, Y = py + 20 + Math.sin(a) * 15; if (i) g.lineTo(X, Y); else g.moveTo(X, Y); }
  g.closePath(); g.stroke();
  g.setLineDash([]);
  g.font = '700 13px "DM Sans", Arial, sans-serif';
  g.textAlign = 'center'; g.textBaseline = 'middle';
  g.fillText(String(11 + Math.floor(hash(x, y, 91) * 78)), px + 20, py + 21);
  g.restore();
  mancha(g, px, py, x + 3, y + 5, 'rgba(69,84,91,.55)');     // la pintura que ya saltó
}

// Línea de seguridad, gastada, a lo largo de lo que no se pisa.
function linea(g, px, py, x, y, lado) {
  const a = lado < 0 ? 5 : T - 8;
  g.save();
  g.globalAlpha = 0.62;
  for (let i = 0; i < 4; i++) {
    if (hash(x, y, 110 + i) < 0.22) continue;               // tramos que ya se borraron
    const y0 = i * 10 + (i ? 0.8 : 0), y1 = i * 10 + 10 - (i < 3 ? 0.8 : 0);
    plano(g, px, py, papel('mostaza', 0.3 + (hash(x, y, 114 + i) - 0.5) * 1.4), caja(a, y0, a + 3, y1));
  }
  g.restore();
}

// Cubierta del Borde: planchas de casco con remaches, remiendos, pintura vieja y basura.
function cubierta(g, px, py, x, y, s) {
  const n = (hash(x, y, 1) - 0.5) * 0.7, k = hash(x, y, 2);
  cara(g, px, py, 'casco', n - 0.2, caja(0, 0, T, T), { dif: 0.45, filo: 0 });
  if (hash(x, y, 5) < 0.3) mancha(g, px, py, x, y);
  if (hash(x, y, 6) < 0.2) mancha(g, px, py, x + 7, y + 3, 'rgba(150,72,38,.2)');
  if (hash(x, y, 7) < 0.1) mancha(g, px, py, x + 2, y + 9, 'rgba(110,170,172,.16)');       // charco
  const zanja = y % CANALETA === 5;
  if (zanja) canaleta(g, px, py, x, y);
  else if (k < 0.07) parche(g, px, py, x, y, 'oxido');
  else if (k < 0.11) parche(g, px, py, x, y, 'petroleo');
  else if (k < 0.15) parche(g, px, py, x, y, 'ceniza');
  else if (k < 0.2) franja(g, px, py, x, y);
  else if (k < 0.235) sello(g, px, py, x, y);
  else if (k < 0.27) rejilla(g, px, py, 9, 12, 31, 28);
  const pisable = dx => { const c = tileAt(s, x + dx, y); return c === ' ' || walkable(s, x + dx, y); };
  if (!pisable(-1)) linea(g, px, py, x, y, -1);
  if (!pisable(1)) linea(g, px, py, x, y, 1);
  juntas(g, px, py, x, y);
  for (const [rx, ry] of [[3.5, 3.5], [36.5, 3.5], [3.5, 36.5], [36.5, 36.5]]) remache(g, px + rx, py + ry, 0.8);
  const l = hash(x, y, 4);
  if (l < 0.3) basura(g, px, py, x, y, l < 0.06 ? 4 : l < 0.16 ? 2 : 1);
}

// Tapa de registro: un disco de ocho lados con aro de latón.
function registro(g, px, py) {
  plano(g, px + 1, py + 1.4, 'rgba(4,6,10,.45)', octo(20, 20, 11.5));
  plano(g, px, py, papel('oro', -1.4), octo(20, 20, 11));
  volante(g, px, py, 20, 20, 9.4, 'hierro');
  for (let i = 0; i < 8; i++) { const a = (i * 45) * Math.PI / 180; remache(g, px + 20 + Math.cos(a) * 10.2, py + 20 + Math.sin(a) * 10.2, 0.6); }
}

// Chapa estriada del callejón de servicio.
function estriada(g, px, py, x, y, s) {
  const n = (hash(x, y, 3) - 0.5) * 0.7;
  cara(g, px, py, 'estriada', 0.5 + n, caja(0, 0, T, T), { dif: 0.45, filo: 0 });
  g.lineWidth = 1; g.lineCap = 'round';
  for (const [col, off] of [['rgba(0,0,0,.3)', 0.7], ['rgba(255,255,255,.13)', 0]]) {
    g.strokeStyle = col; g.beginPath();
    for (let j = 0; j < 5; j++) for (let i = 0; i < 5; i++) {
      const cx = px + 4 + i * 8 + off, cy = py + 4 + j * 8 + off, d = (i + j) % 2 ? 1 : -1;
      g.moveTo(cx - 2, cy - 2 * d); g.lineTo(cx + 2, cy + 2 * d);
    }
    g.stroke();
  }
  const k = hash(x, y, 6);
  if (y % CANALETA === 5) canaleta(g, px, py, x, y);
  else if (k < 0.07) registro(g, px, py);
  else if (k < 0.13) rejilla(g, px, py, 7, 11, 33, 29);
  else if (k < 0.2) parche(g, px, py, x, y, hash(x, y, 9) < 0.5 ? 'oxido' : 'ceniza');
  else if (k < 0.38) mancha(g, px, py, x, y, 'rgba(150,72,38,.26)');
  else if (k < 0.5) mancha(g, px, py, x, y, 'rgba(4,6,8,.3)');
  if (hash(x, y, 7) < 0.12) mancha(g, px, py, x + 2, y + 9, 'rgba(110,170,172,.16)');
  const pisable = dx => { const c = tileAt(s, x + dx, y); return c === ' ' || walkable(s, x + dx, y); };
  if (!pisable(-1)) linea(g, px, py, x, y, -1);
  if (!pisable(1)) linea(g, px, py, x, y, 1);
  juntas(g, px, py, x, y, 0.8);
  if (hash(x, y, 4) < 0.26) basura(g, px, py, x, y, hash(x, y, 4) < 0.07 ? 3 : 1);
}

/* ---------- pasarela, salidas y puestos ---------- */

// Franja de peligro: amarillo y negro en diagonal, ya gastada.
function peligro(g, px, py, x0, y0, x1, y1, salt = 0) {
  g.save();
  g.beginPath(); g.rect(px + x0, py + y0, x1 - x0, y1 - y0); g.clip();
  plano(g, px, py, papel('mostaza', 0.2), caja(x0, y0, x1, y1));
  g.fillStyle = papel('hierro', -1.2);
  const w = Math.max(x1 - x0, y1 - y0) + 12;
  for (let d = -12; d < w; d += 8) {
    g.beginPath();
    g.moveTo(px + x0 + d, py + y1); g.lineTo(px + x0 + d + 4, py + y1); g.lineTo(px + x0 + d + 4 + (y1 - y0), py + y0); g.lineTo(px + x0 + d + (y1 - y0), py + y0);
    g.closePath(); g.fill();
  }
  if (hash(px, py, 40 + salt) < 0.5) plano(g, px, py, 'rgba(120,56,28,.35)', caja(x0, y0, x0 + (x1 - x0) * 0.4, y1));
  g.restore();
}

// Pasarela de servicio: chapa perforada en dos paños, con el cordón pintado hacia el vacío.
function pasarela(g, px, py, x, y, s) {
  const n = (hash(x, y, 8) - 0.5) * 0.5;
  plano(g, px, py, papel('hierro', -1.6), caja(0, 0, T, T));
  cara(g, px, py, 'ceniza', 0.2 + n, caja(0.8, 0.8, T - 0.8, 19.4), { dif: 0.3, filo: 0.5 });
  cara(g, px, py, 'ceniza', -0.25 + n, caja(0.8, 20.6, T - 0.8, T - 0.8), { dif: 0.3, filo: 0.5 });
  for (const [hy, off] of [[5, 0], [12, 3.5], [25, 0], [32, 3.5]]) {
    for (let hx = 6.5 + off; hx < T - 7; hx += 7) {
      plano(g, px, py, 'rgba(8,10,14,.55)', caja(hx, hy, hx + 2.4, hy + 2.4));
      plano(g, px, py, 'rgba(255,255,255,.14)', caja(hx, hy + 2.4, hx + 2.4, hy + 3));
    }
  }
  if (hash(x, y, 15) < 0.34) mancha(g, px, py, x, y, 'rgba(140,64,30,.3)');
  const mine = ch => ch === 'w' || ch === 'e' || ch === 'L' || ch === 't';
  for (const side of [-1, 1]) {
    if (mine(tileAt(s, x + side, y))) continue;
    const a = side < 0 ? 0 : T - 4.5;
    peligro(g, px, py, a, 0, a + 4.5, T, x + y);
    if (y % 3 === 1) {                                      // farolito
      const lx = side < 0 ? 7 : T - 11;
      plano(g, px, py, papel('hierro', -1.5), caja(lx - 1, 16, lx + 5, 24));
      cara(g, px, py, 'luz', 1, caja(lx, 17, lx + 4, 23), { dif: 0.6, filo: 0.4 });
    }
  }
  if (hash(x, y, 4) < 0.14) basura(g, px, py, x, y, 1);
}

// Flecha de papel plegada por el medio, apuntando a la salida.
function flecha(g, px, py, nombre, cy = 20, t = 1.4) {
  plano(g, px + 1.6, py + 2.2, 'rgba(10,14,22,.3)', [20, cy - 14, 32, cy, 25, cy, 25, cy + 13, 15, cy + 13, 15, cy, 8, cy]);
  cara(g, px, py, nombre, t, [20, cy - 14, 20, cy + 13, 15, cy + 13, 15, cy, 8, cy], { dif: 0.2 });
  cara(g, px, py, nombre, t - 1.8, [20, cy - 14, 32, cy, 25, cy, 25, cy + 13, 20, cy + 13], { dif: 0.2 });
}

// Cartel de salida pintado en el piso: un paño verde con la flecha.
function cartel(g, px, py, x, y, x0 = 0, y0 = 0, x1 = T, y1 = T) {
  const c = T / 2;
  cara(g, px, py, 'verdin', 0.4, [x0, y0, x1, y0, c, c]);
  cara(g, px, py, 'verdin', -0.2, [x0, y0, c, c, x0, y1]);
  cara(g, px, py, 'verdin', -0.8, [x1, y0, x1, y1, c, c]);
  cara(g, px, py, 'verdin', -1.4, [x0, y1, c, c, x1, y1]);
  if (hash(x, y, 16) < 0.6) mancha(g, px, py, x, y, 'rgba(10,14,16,.22)');
  flecha(g, px, py, 'crema', 21, 1.2);
}

// Salida: el cartel, y la franja de peligro en el umbral.
function salida(g, px, py, x, y, s, relieve) {
  cartel(g, px, py, x, y);
  if (tileAt(s, x, y + 1) !== 'E' && tileAt(s, x, y + 1) !== ' ') peligro(g, px, py, 0, T - 4.5, T, T, x);
  for (const side of relieve ? [] : [-1, 1]) {              // postes en los extremos del portal
    if (tileAt(s, x + side, y) === 'E') continue;
    const a = side < 0 ? 0 : T - 6;
    cara(g, px, py, 'ceniza', 1.6, caja(a, 0, a + 3, T), { filo: 0.6, dif: 0 });
    cara(g, px, py, 'ceniza', -1.4, caja(a + 3, 0, a + 6, T), { filo: 0.6, dif: 0 });
  }
}

// Piso de un puesto de guardia: chapa oscura, a la sombra.
function galeria(g, px, py, x, y) {
  const n = (hash(x, y, 14) - 0.5) * 0.4;
  plano(g, px, py, papel('hierro', -2.5), caja(0, 0, T, T));
  cara(g, px, py, 'blindaje', -1.6 + n, caja(0.8, 0.8, T - 0.8, T - 0.8), { dif: 0.3, filo: 0.5 });
  for (const [rx, ry] of [[4, 4], [36, 4], [4, 36], [36, 36]]) remache(g, px + rx, py + ry, 0.9);
}

function palanca(g, px, py, pulled, relieve) {
  plano(g, px + 2, py + 3, 'rgba(10,14,22,.32)', [7, 24, 33, 24, 33, 36, 7, 36]);
  if (relieve) return;
  cara(g, px, py, 'oro', 1.3, [10, 22, 30, 22, 33, 29, 7, 29]);
  cara(g, px, py, 'oro', -1.2, [7, 29, 33, 29, 33, 36, 7, 36]);
  plano(g, px, py, '#141829', [14, 24.5, 26, 24.5, 27, 27, 13, 27]);
  const dir = pulled ? 1 : -1, kx = 20 + dir * 10, ky = 9;
  cara(g, px, py, 'hierro', 1.9, [19, 26, 21.4, 26, kx + 1.2, ky, kx - 1.2, ky], { dif: 0 });
  const p = pulled ? 'agua' : 'rojo';
  plano(g, px + 1.4, py + 2, 'rgba(10,14,22,.3)', [kx, ky - 6, kx + 6, ky, kx, ky + 6, kx - 6, ky]);
  cara(g, px, py, p, 1.6, [kx, ky - 6, kx, ky, kx - 6, ky]);
  cara(g, px, py, p, 0.4, [kx, ky - 6, kx + 6, ky, kx, ky]);
  cara(g, px, py, p, -0.3, [kx - 6, ky, kx, ky, kx, ky + 6]);
  cara(g, px, py, p, -1.4, [kx, ky, kx + 6, ky, kx, ky + 6]);
}

/* ---------- edificios ---------- */

const masa = ch => WALLS.has(ch);                              // lo que forma parte de un edificio

// Tapa de una caja vista desde arriba: plana, con chaflán hacia cada lado que da a algo
// más bajo. bottom recorta la tapa cuando debajo va la fachada. Devuelve el rectángulo
// plano que queda libre para los adornos.
function tapa(g, px, py, x, y, H, bottom = T, nombre = 'ceniza', B = 5, t0 = 0) {
  const mine = H.at(x, y);
  const open = (dx, dy) => H.at(x + dx, y + dy) < mine - 0.15;
  const N = open(0, -1), W = open(-1, 0), E = open(1, 0), S = bottom === T && open(0, 1);
  const l = W ? B : 0, r = E ? T - B : T, t = N ? Math.min(B, bottom - 4) : 0, b = S ? T - B : bottom;
  const n = t0 + (hash(x, y, 9) - 0.5) * 0.3;
  cara(g, px, py, nombre, 0.1 + n, [l, t, r, t, r, b, l, b], { dif: 0.4, filo: 0.4 });
  if (N) cara(g, px, py, nombre, 1.7 + t0, [0, 0, T, 0, r, t, l, t], { dif: 0.4, ang: 270 });
  if (W) cara(g, px, py, nombre, 1.1 + t0, [0, 0, l, t, l, b, 0, bottom], { dif: 0.4, ang: 180 });
  if (E) cara(g, px, py, nombre, -1.3 + t0, [T, 0, T, bottom, r, b, r, t], { dif: 0.4, ang: 180 });
  if (S) cara(g, px, py, nombre, -1.9 + t0, [0, T, l, b, r, b, T, T], { dif: 0.4, ang: 270 });
  return [l, t, r, b];
}

// Techo de contenedor: chapa acanalada del color del contenedor, y encima lo que haya.
// Devuelve 'chimenea' o 'tanque' cuando lo que hay tiene volumen propio.
function techoBorde(g, px, py, x, y, H, relieve, bottom = T) {
  const color = H.color(x, y);
  const [l, t, r, b] = tapa(g, px, py, x, y, H, bottom, color, 4, -0.5);
  g.save();
  g.beginPath(); g.rect(px + l, py + t, r - l, b - t); g.clip();
  for (let ly = 2; ly < T; ly += 4) {                        // acanalado
    plano(g, px, py, 'rgba(0,0,0,.16)', caja(0, ly, T, ly + 1));
    plano(g, px, py, 'rgba(255,255,255,.07)', caja(0, ly + 1, T, ly + 1.8));
  }
  if (hash(x, y, 15) < 0.4) mancha(g, px, py, x, y, 'rgba(120,52,26,.34)');
  if (hash(x, y, 16) < 0.3) mancha(g, px, py, x + 5, y + 9, 'rgba(6,8,10,.26)');
  g.restore();
  if (bottom < T || b - t < 26 || r - l < 26) return null;
  const h = hash(x, y, 10);
  if (h < 0.1) {                                            // chimenea de escape
    plano(g, px + SX * 0.8, py + SY * 0.8, SOMBRA, octo(20, 20, 7.5));
    if (relieve) { plano(g, px, py, papel('hierro', -2), octo(20, 20, 6)); return 'chimenea'; }
    volante(g, px, py, 20, 20, 7, 'oxido');
    plano(g, px, py, '#07090d', octo(20, 20, 3.6));
    return 'chimenea';
  }
  if (h < 0.17) {                                           // tanque de agua
    plano(g, px + SX * 0.9, py + SY * 0.9, SOMBRA, octo(20, 20, 13.5));
    if (relieve) { plano(g, px, py, papel('hierro', -2), octo(20, 20, 11)); return 'tanque'; }
    volante(g, px, py, 20, 20, 12.5, hash(x, y, 17) < 0.5 ? 'petroleo' : 'oxido');
    return 'tanque';
  }
  if (h < 0.27) {                                           // escotilla con su volante
    plano(g, px + 1.4, py + 2, SOMBRA, caja(9, 9, 31, 31));
    cara(g, px, py, 'hierro', 1.4, caja(9, 9, 31, 31), { dif: 0.5 });
    for (const [rx, ry] of [[11.5, 11.5], [28.5, 11.5], [11.5, 28.5], [28.5, 28.5]]) remache(g, px + rx, py + ry, 0.8);
    volante(g, px, py, 20, 20, 5.5);
  } else if (h < 0.42) {                                    // lona atada: un papel de otro color, plegado
    const lona = ['crema', 'mostaza', 'crema', 'petroleo', 'ceniza', 'magenta'][Math.floor(hash(x, y, 33) * 6)];
    const a = hash(x, y, 19) * 5, c = hash(x, y, 20) * 5;
    plano(g, px + 1.5, py + 2, SOMBRA, [7 + a, 8, 33, 10 + c, 31 - a, 32, 8, 30 - c]);
    cara(g, px, py, lona, 0.5, [7 + a, 8, 33, 10 + c, 8, 30 - c], { dif: 0.5 });
    cara(g, px, py, lona, -0.7, [33, 10 + c, 31 - a, 32, 8, 30 - c], { dif: 0.5 });
    for (const [rx, ry] of [[7 + a, 8], [33, 10 + c], [31 - a, 32], [8, 30 - c]]) plano(g, px, py, papel('hierro', -1), caja(rx - 1, ry - 1, rx + 1, ry + 1));
  } else if (h < 0.52) {                                    // caño de cobre que cruza la azotea
    plano(g, px + 1, py + SY * 0.6, SOMBRA, caja(0, 15, T, 25));
    cara(g, px, py, 'cobre', 1.4, caja(0, 15, T, 19), { filo: 0.6, dif: 0 });
    cara(g, px, py, 'cobre', 0, caja(0, 19, T, 22), { filo: 0, dif: 0 });
    cara(g, px, py, 'cobre', -1.6, caja(0, 22, T, 25), { filo: 0.6, dif: 0 });
    cara(g, px, py, 'oro', 1.2, caja(16, 13.5, 23, 20), { dif: 0 });
    cara(g, px, py, 'oro', -1, caja(16, 20, 23, 26.5), { dif: 0 });
  } else if (h < 0.6) {                                     // extractor: caja con hélice
    plano(g, px + SX * 0.6, py + SY * 0.6, SOMBRA, caja(9, 9, 31, 31));
    cara(g, px, py, 'ceniza', 0.9, caja(9, 9, 31, 31), { dif: 0.5 });
    plano(g, px, py, '#0a0d12', octo(20, 20, 8.5));
    for (let i = 0; i < 4; i++) {
      const an = i * 1.5708 + hash(x, y, 31) * 1.5;
      cara(g, px, py, 'ceniza', i % 2 ? 1.6 : 0.4, [20, 20, 20 + Math.cos(an) * 7.5, 20 + Math.sin(an) * 7.5, 20 + Math.cos(an + 0.8) * 7.5, 20 + Math.sin(an + 0.8) * 7.5], { filo: 0.6 });
    }
  } else if (h < 0.68) parche(g, px, py, x, y, 'oxido');
  return null;
}

// Azotea de un puesto de guardia: planchas blindadas con remaches y, donde termina, la
// franja clara que marca que eso no es de los vecinos.
function techoBlindado(g, px, py, x, y, H, bottom = T) {
  const [l, t, r, b] = tapa(g, px, py, x, y, H, bottom, 'blindaje', 5, 0.5);
  const crema = papel('crema', -0.4);
  g.save();
  g.globalAlpha = 0.72;
  const tramo = (x0, y0, x1, y1, i) => { if (hash(x, y, 92 + i) > 0.16) plano(g, px, py, crema, caja(x0, y0, x1, y1)); };
  if (t > 0) { tramo(l + 2, t + 2.5, 20, t + 5, 0); tramo(20, t + 2.5, r - 2, t + 5, 1); }
  if (l > 0) { tramo(l + 2.5, t + 2, l + 5, 20, 2); tramo(l + 2.5, 20, l + 5, b - 2, 3); }
  if (r < T) { tramo(r - 5, t + 2, r - 2.5, 20, 4); tramo(r - 5, 20, r - 2.5, b - 2, 5); }
  if (b < bottom) { tramo(l + 2, b - 5, 20, b - 2.5, 6); tramo(20, b - 5, r - 2, b - 2.5, 7); }
  g.restore();
  for (const ry of [t + 9, b - 9]) for (const rx of [l + 9, r - 9]) if (b - t > 24 && r - l > 24) remache(g, px + rx, py + ry, 1);
  if (hash(x, y, 15) < 0.4) { g.save(); g.beginPath(); g.rect(px + l, py + t, r - l, b - t); g.clip(); mancha(g, px, py, x, y, 'rgba(120,52,26,.26)'); g.restore(); }
  if (bottom < T || b - t < 28 || r - l < 28) return;
  const h = hash(x, y, 10);
  if (h < 0.2) {                                            // escotilla
    plano(g, px + 1.4, py + 2, SOMBRA, caja(11, 11, 29, 29));
    cara(g, px, py, 'hierro', 1.6, caja(11, 11, 29, 29), { dif: 0.5 });
    volante(g, px, py, 20, 20, 5.2);
  } else if (h < 0.32) rejilla(g, px, py, 11, 13, 29, 27);
}

// Pared vista de frente, para el plano del editor: se dibuja cuando debajo hay suelo.
function fachada(g, px, py, x, y, H) {
  const top = 13;
  if (H.post(x, y)) {
    cara(g, px, py, 'blindaje', -0.6, caja(0, top, T, T), { dif: 0.7, ang: 270 });
    plano(g, px, py, papel('crema', -0.6), caja(0, top + 4, T, top + 7));
    plano(g, px, py, 'rgba(0,0,0,.4)', caja(19.5, top + 7, 20.5, T));
    for (const rx of [4, 15, 25, 36]) { remache(g, px + rx, py + top + 11, 0.9); remache(g, px + rx, py + T - 5, 0.9); }
    plano(g, px, py, 'rgba(10,12,24,.3)', caja(0, top, T, top + 2.6));
    plano(g, px, py, 'rgba(10,12,24,.22)', caja(0, T - 3, T, T));
    techoBlindado(g, px, py, x, y, H, top);
    return;
  }
  const color = H.color(x, y);
  cara(g, px, py, color, -0.9, caja(0, top, T, T), { dif: 0.6, ang: 270 });
  for (let lx = 2; lx < T; lx += 5) plano(g, px, py, 'rgba(0,0,0,.18)', caja(lx, top, lx + 1.2, T));
  const h = hash(x, y, 12);
  if (h < 0.4) {                                            // ventana con luz
    plano(g, px, py, papel('hierro', -2), caja(12, 18, 28, 35));
    cara(g, px, py, 'luz', 1.3, [14, 20, 26, 20, 14, 33], { filo: 0.6 });
    cara(g, px, py, 'luz', 0.1, [26, 20, 26, 33, 14, 33], { filo: 0.6 });
  } else if (h < 0.62) {                                    // bajante de cobre
    cara(g, px, py, 'cobre', 1.2, caja(16, top, 19.5, T), { filo: 0, dif: 0 });
    cara(g, px, py, 'cobre', -0.9, caja(19.5, top, 23, T), { filo: 0, dif: 0 });
    cara(g, px, py, 'oro', 1, caja(14.5, 24, 19.5, 28), { dif: 0 });
    cara(g, px, py, 'oro', -1.2, caja(19.5, 24, 24.5, 28), { dif: 0 });
  }
  plano(g, px, py, 'rgba(10,12,24,.3)', caja(0, top, T, top + 2.6));   // sombra del alero
  plano(g, px, py, 'rgba(10,12,24,.22)', caja(0, T - 3, T, T));
  techoBorde(g, px, py, x, y, H, false, top);
}

// Aspillera: muro blindado con la ranura por donde tiran los arqueros.
function aspillera(g, px, py, x, y, s) {
  const horizontal = walkable(s, x - 1, y) || walkable(s, x + 1, y) || !(walkable(s, x, y - 1) || walkable(s, x, y + 1));
  const n = (hash(x, y, 13) - 0.5) * 0.3;
  if (horizontal) {
    cara(g, px, py, 'blindaje', 0.9 + n, caja(0, 0, T, 14), { dif: 0.4, ang: 270 });
    cara(g, px, py, 'blindaje', -0.7 + n, caja(0, 26, T, T), { dif: 0.4, ang: 270 });
    plano(g, px, py, '#0b1018', caja(0, 14, T, 26));
    cara(g, px, py, 'ceniza', 1.2, caja(2, 12, 38, 15), { dif: 0, filo: 0.7 });
    cara(g, px, py, 'ceniza', -1.8, caja(2, 25, 38, 28), { dif: 0, filo: 0.7 });
    for (const rx of [5, 35]) { remache(g, px + rx, py + 6, 1); remache(g, px + rx, py + 34, 1); }
  } else {
    cara(g, px, py, 'blindaje', 0.9 + n, caja(0, 0, 14, T), { dif: 0.4, ang: 180 });
    cara(g, px, py, 'blindaje', -0.7 + n, caja(26, 0, T, T), { dif: 0.4, ang: 180 });
    plano(g, px, py, '#0b1018', caja(14, 0, 26, T));
    cara(g, px, py, 'ceniza', 1.2, caja(12, 2, 15, 38), { dif: 0, filo: 0.7 });
    cara(g, px, py, 'ceniza', -1.8, caja(25, 2, 28, 38), { dif: 0, filo: 0.7 });
    for (const ry of [5, 35]) { remache(g, px + 6, py + ry, 1); remache(g, px + 34, py + ry, 1); }
  }
}

// Puerta: una compuerta blindada con el volante de latón en el medio.
function puerta(g, px, py, x, y, s, open) {
  const pasoEO = walkable(s, x - 1, y) || walkable(s, x + 1, y) || !(walkable(s, x, y - 1) || walkable(s, x, y + 1));
  if (open) {
    cara(g, px, py, 'hierro', -1.8, caja(0, 0, T, T), { filo: 0 });
    cara(g, px, py, 'blindaje', -2.2, pasoEO ? caja(0, 8, T, 32) : caja(8, 0, 32, T), { filo: 0.5 });
    if (pasoEO) {
      cara(g, px, py, 'blindaje', 1.3, caja(0, 0, T, 5), { dif: 0 }); cara(g, px, py, 'ceniza', 0.6, caja(0, 5, T, 8), { dif: 0 });
      cara(g, px, py, 'ceniza', -1.2, caja(0, 32, T, 35), { dif: 0 }); cara(g, px, py, 'blindaje', -0.6, caja(0, 35, T, T), { dif: 0 });
    } else {
      cara(g, px, py, 'blindaje', 1.3, caja(0, 0, 5, T), { dif: 0 }); cara(g, px, py, 'ceniza', 0.6, caja(5, 0, 8, T), { dif: 0 });
      cara(g, px, py, 'ceniza', -1.2, caja(32, 0, 35, T), { dif: 0 }); cara(g, px, py, 'blindaje', -0.6, caja(35, 0, T, T), { dif: 0 });
    }
    return;
  }
  const c = T / 2;
  plano(g, px, py, papel('hierro', -2), caja(0, 0, T, T));
  cara(g, px, py, 'blindaje', 1.5, [2, 2, 38, 2, c, c]);
  cara(g, px, py, 'blindaje', 0.7, [2, 2, c, c, 2, 38]);
  cara(g, px, py, 'blindaje', -0.5, [38, 2, 38, 38, c, c]);
  cara(g, px, py, 'blindaje', -1.4, [2, 38, c, c, 38, 38]);
  volante(g, px, py, c, c, 8);
}

// Montón de chatarra: recortes de todos los papeles, encimados.
function chatarra(g, px, py, x, y, H) {
  tapa(g, px, py, x, y, H, T, 'hierro', 6, 0.6);
  const tinta = ['oxido', 'petroleo', 'ceniza', 'mostaza', 'oxido', 'casco', 'crema', 'magenta'];
  for (let i = 0; i < 11; i++) {
    const cx = 6 + hash(x, y, 60 + i) * 28, cy = 6 + hash(x, y, 72 + i) * 28, r = 3.5 + hash(x, y, 84 + i) * 5, a = hash(x, y, 96 + i) * 6.3;
    const lados = 3 + Math.floor(hash(x, y, 108 + i) * 2), pts = [];
    for (let k = 0; k < lados; k++) { const an = a + (k * 6.283) / lados; pts.push(cx + Math.cos(an) * r * (k % 2 ? 0.75 : 1.2), cy + Math.sin(an) * r); }
    plano(g, px + 1.2, py + 1.6, 'rgba(4,6,10,.45)', pts);
    cara(g, px, py, tinta[Math.floor(hash(x, y, 120 + i) * (i < 8 ? 6 : 8))], (hash(x, y, 132 + i) - 0.5) * 2, pts, { dif: 0.7, filo: 0.9 });
  }
}

/* ---------- acueducto ---------- */

function acueducto(g, px, py, x, y, ch, s, H, relieve) {
  const n = (hash(x, y, 5) - 0.5) * 0.4;
  if (relieve) {                                            // solo el zócalo: el caño va con volumen
    tapa(g, px, py, x, y, H, T, 'hierro', 5, 1);
    plano(g, px, py, 'rgba(4,6,12,.5)', caja(13, 0, 36, T));
    for (const ry of [5, 35]) { remache(g, px + 4, py + ry, 0.9); remache(g, px + 9, py + ry, 0.9); }
    return;
  }
  cara(g, px, py, 'hierro', 0.4 + n, caja(0, 0, T, T), { filo: 0.4 });
  plano(g, px, py, 'rgba(4,6,12,.4)', caja(28, 0, 35, T));                          // sombra del caño
  // el caño: un prisma de cuatro caras a lo largo
  const tiras = [[8, 13.5, 1.7], [13.5, 20, 0.7], [20, 26, -0.5], [26, 31, -1.7]];
  for (const [a, b, t] of tiras) cara(g, px, py, 'cobre', t, caja(a, 0, b, T), { filo: 0.35, dif: 0.25, ang: 270 });
  if (hash(x, y, 6) < 0.5) {                                 // verdín: un triangulito de papel verde
    const vy = 12 + hash(x, y, 7) * 14, vx = hash(x, y, 8) < 0.5 ? 13.5 : 20;
    cara(g, px, py, 'verdin', vx < 15 ? 0.6 : -0.4, [vx, vy, vx + 5.5, vy + 3, vx, vy + 10], { filo: 0.5 });
  }
  const up = tileAt(s, x, y - 1), down = tileAt(s, x, y + 1);
  const pipe = c => c === 'a' || c === 'o';
  // brida de latón entre tramo y tramo
  cara(g, px, py, 'oro', 1.5, caja(5, 0, 13.5, 6), { dif: 0, filo: 0.7 });
  cara(g, px, py, 'oro', 0.5, caja(13.5, 0, 20, 6), { dif: 0, filo: 0.7 });
  cara(g, px, py, 'oro', -0.8, caja(20, 0, 26, 6), { dif: 0, filo: 0.7 });
  cara(g, px, py, 'oro', -2, caja(26, 0, 34, 6), { dif: 0, filo: 0.7 });
  if (!pipe(up) && up !== ' ') plano(g, px, py, papel('hierro', -1.9), caja(0, 0, T, 1.5));
  if (hash(x, y, 81) < 0.34 && pipe(down)) volante(g, px, py, 19.5, 23, 6, 'rojo');
  if (ch === 'o') {                                         // aliviadero: boca hacia la avenida
    const east = walkable(s, x + 1, y) || !walkable(s, x - 1, y);
    const fx = v => (east ? v : T - v);
    plano(g, px, py + 3, 'rgba(4,6,12,.38)', [fx(24), 12, fx(T), 9, fx(T), 31, fx(24), 28]);
    cara(g, px, py, 'cobre', 1.5, [fx(22), 13, fx(35), 11, fx(35), 17, fx(22), 18], { dif: 0.2 });
    cara(g, px, py, 'cobre', 0.3, [fx(22), 18, fx(35), 17, fx(35), 23, fx(22), 23], { dif: 0.2 });
    cara(g, px, py, 'cobre', -1.4, [fx(22), 23, fx(35), 23, fx(35), 29, fx(22), 27], { dif: 0.2 });
    cara(g, px, py, 'oro', 1.4, [fx(34), 9, fx(T), 9, fx(T), 20, fx(34), 20], { dif: 0 });
    cara(g, px, py, 'oro', -1.5, [fx(34), 20, fx(T), 20, fx(T), 31, fx(34), 31], { dif: 0 });
    plano(g, px, py, s.leverPulled ? papel('agua', 1) : '#0b1018', [fx(37), 13, fx(T), 13, fx(T), 27, fx(37), 27]);
  }
  if (!pipe(down)) {                                        // remate con la tapa de la válvula
    cara(g, px, py, 'hierro', 1.2, caja(0, 31, T, T), { filo: 0.5 });
    cara(g, px, py, 'oro', 1.2, caja(6, 24, 20, 33), { dif: 0.2 });
    cara(g, px, py, 'oro', -0.9, caja(20, 24, 34, 33), { dif: 0.2 });
    cara(g, px, py, 'oro', -2.2, caja(6, 33, 34, 36), { dif: 0, filo: 0 });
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

// Escalones de chapa con el canto pintado de amarillo.
function escalera(g, px, py, x, y, s, H) {
  const [dx, dy] = stairDir(s, x, y, H);
  for (let i = 0; i < 4; i++) {
    // i = 0 es el escalón más bajo, el más alejado de la casilla alta
    const a = dx > 0 || dy > 0 ? i * 10 : 30 - i * 10;
    cara(g, px, py, 'ceniza', -0.4 + i * 0.5, dx ? caja(a, 0, a + 10, T) : caja(0, a, T, a + 10), { filo: 0.8, dif: 0.25 });
    const e = dx > 0 || dy > 0 ? a : a + 8;                  // el canto que mira hacia abajo
    plano(g, px, py, papel('mostaza', 0.4), dx ? caja(e, 0, e + 2, T) : caja(0, e, T, e + 2));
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
// y grietas (marca las filas que caen al final del turno). Devuelve lo que va con volumen
// sobre los techos, como [x, y, 'chimenea' | 'tanque'].
export function renderMap(g, s, q = 1, o = {}) {
  const relieve = !!o.relieve;
  g.setTransform(1, 0, 0, 1, 0, 0);
  g.clearRect(0, 0, s.w * T * q, s.h * T * q);
  g.setTransform(q, 0, 0, q, 0, 0);
  const rows = s.h - s.fallen;
  const H = heightMap(s, rows);
  const props = [];
  for (let y = 0; y < rows; y++) {
    for (let x = 0; x < s.w; x++) {
      const ch = s.tiles[y][x], px = x * T, py = y * T;
      if (ch === '.') cubierta(g, px, py, x, y, s);
      else if (ch === 'r') { cara(g, px, py, 'casco', -0.4, caja(0, 0, T, T), { filo: 0 }); rejilla(g, px, py, 2, 2, T - 2, T - 2); }
      else if (ch === 'p') estriada(g, px, py, x, y, s);
      else if (ch === 'w') pasarela(g, px, py, x, y, s);
      else if (ch === 'e') { pasarela(g, px, py, x, y, s); cartel(g, px, py, x, y, 6, 3, T - 6, T - 3); }
      else if (ch === 'L') { pasarela(g, px, py, x, y, s); palanca(g, px, py, s.leverPulled, relieve); }
      else if (ch === 'E') salida(g, px, py, x, y, s, relieve);
      else if (ch === 'g') galeria(g, px, py, x, y);
      else if (ch === 't') escalera(g, px, py, x, y, s, H);
      else if (ch === 's') { if (relieve) tapa(g, px, py, x, y, H, T, 'blindaje', 6, 0.5); else aspillera(g, px, py, x, y, s); }
      else if (ch === 'D') { if (relieve) tapa(g, px, py, x, y, H, T, 'blindaje', 6, 0.3); else puerta(g, px, py, x, y, s, false); }
      else if (ch === 'd') puerta(g, px, py, x, y, s, true);
      else if (ch === 'a' || ch === 'o') acueducto(g, px, py, x, y, ch, s, H, relieve);
      else if (ch === 'c') chatarra(g, px, py, x, y, H);
      else {
        const below = tileAt(s, x, y + 1);
        if (!relieve && walkable(s, x, y + 1) && below !== 'g' && !masa(below)) fachada(g, px, py, x, y, H);
        else if (H.post(x, y)) techoBlindado(g, px, py, x, y, H);
        else { const kind = techoBorde(g, px, py, x, y, H, relieve); if (kind) props.push([x, y, kind]); }
      }
      sombras(g, px, py, x, y, H);
    }
  }
  if (o.grietas) for (let y = Math.max(0, rows - s.fallPerTurn); y < rows; y++) for (let x = 0; x < s.w; x++) drawCracks(g, x, y);
  granoDePapel(g, s.w * T, rows * T, q);
  g.setTransform(1, 0, 0, 1, 0, 0);
  return props;
}

// Una casilla suelta, con vecinos razonables, para la paleta del editor.
export function previewTile(ch, size = 44) {
  const around = {
    '#': ['###', '###', '...'], c: ['...', '.c.', '...'],
    s: ['###', '.sg', '###'], D: ['###', '.Dg', '###'], d: ['###', '.dg', '###'],
    w: ['ww.', 'ww.', 'ww.'], e: ['ww.', 'we.', 'ww.'], L: ['ww.', 'wL.', 'ww.'], t: ['ww.', 'wt.', 'ww.'],
    a: ['.a.', '.a.', '.#.'], o: ['.a.', '.o.', '.a.'], g: ['###', '.g.', '###']
  }[ch] || ['...', `.${ch}.`, '...'];
  const s = { w: 3, h: 3, fallen: 0, fallPerTurn: 1, tiles: around, leverPulled: false };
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
