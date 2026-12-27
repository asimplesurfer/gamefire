// Las paredes del tablero 3D: una plancha de papeles pintados que el renderer pega en
// las caras verticales. Cada papel mide una casilla de ancho y WALL_H casillas de alto,
// con el suelo abajo: así una ventana queda siempre a la misma altura aunque la caja sea
// más baja.
//
// Hay tres familias: contenedores (chapa acanalada en cuatro colores, con ventanas,
// puertas, pintadas y bajantes), la chapa blindada de los puestos de guardia, y la
// maquinaria (el zócalo del acueducto con sus relojes y válvulas, el costado de la
// pasarela y el canto de la placa con su franja de peligro).

import { T, cara, papel, granoDePapel, remache, volante } from './tiles.js';
import { hash, COLORES } from './relieve.js';

export const WALL_H = 1.75;
const HP = WALL_H * T;            // alto de un papel, en unidades de dibujo
const PAD = 2;                    // margen entre papeles, para que no se mezclen al achicar
const POR_FILA = 18;
const ly = wy => (WALL_H - wy) * T;   // de altura del mundo a coordenada del dibujo
const FULL = [-PAD, 0, T + PAD, 0, T + PAD, HP, -PAD, HP];

const plano = (g, ox, oy, color, x0, y0, x1, y1) => { g.fillStyle = color; g.fillRect(ox + x0, oy + y0, x1 - x0, y1 - y0); };
const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];
const disco = (g, X, Y, r, color) => { g.fillStyle = color; g.beginPath(); g.arc(X, Y, r, 0, 7); g.fill(); };

// Reloj de presión: aro de latón, esfera crema y aguja roja.
function reloj(g, X, Y, r) {
  disco(g, X + 0.9, Y + 1.2, r + 1.4, 'rgba(0,0,0,.4)');
  disco(g, X, Y, r + 1.4, papel('oro', -1));
  disco(g, X - 0.3, Y - 0.4, r + 0.9, papel('oro', 1.3));
  disco(g, X, Y, r, papel('crema', 1.2));
  g.strokeStyle = papel('rojo', 0.4); g.lineWidth = 1; g.lineCap = 'round';
  g.beginPath(); g.moveTo(X, Y); g.lineTo(X + r * 0.72, Y - r * 0.5); g.stroke();
  disco(g, X, Y, 0.8, '#141829');
}

/* ---------- el Borde ---------- */

const LONA = { oxido: 'crema', petroleo: 'mostaza', ceniza: 'magenta', mostaza: 'petroleo' };

function contenedor(g, ox, oy, nombre, extra, salt) {
  cara(g, ox, oy, nombre, 0.2, FULL, { dif: 1.3, ang: 270, filo: 0 });
  for (let x = 1.5; x < T; x += 5) {                        // acanalado
    plano(g, ox, oy, 'rgba(0,0,0,.2)', x, 0, x + 1.3, HP);
    plano(g, ox, oy, 'rgba(255,255,255,.08)', x + 1.3, 0, x + 2.3, HP);
  }
  for (const wy of [0.92, 0.07]) {                           // travesaños: un contenedor arriba del otro
    const y = ly(wy);
    cara(g, ox, oy, nombre, 1.4, caja(-PAD, y - 3.2, T + PAD, y), { dif: 0, filo: 0.8 });
    plano(g, ox, oy, 'rgba(0,0,0,.42)', -PAD, y, T + PAD, y + 1.4);
  }
  for (let i = 0; i < 3; i++) {                              // chorreaduras de óxido
    const x = 3 + hash(i, salt, 65) * 33, y0 = ly(hash(i, salt, 68) < 0.5 ? 0.92 : 1.7) + 1.4;
    plano(g, ox, oy, 'rgba(92,36,16,.34)', x, y0, x + 1.4 + hash(i, salt, 67) * 2.2, y0 + 7 + hash(i, salt, 66) * 16);
  }
  const mugre = g.createLinearGradient(0, oy + ly(0.3), 0, oy + HP);
  mugre.addColorStop(0, 'rgba(8,8,10,0)'); mugre.addColorStop(1, 'rgba(8,8,10,.4)');
  plano(g, ox, oy, mugre, -PAD, ly(0.3), T + PAD, HP);

  if (extra === 'ventana') {
    const t = ly(0.7), b = ly(0.32);
    plano(g, ox, oy, papel('hierro', -2), 10.5, t - 1.5, 29.5, b + 1.5);
    cara(g, ox, oy, 'luz', 1.5, [12.5, t, 27.5, t, 12.5, b], { filo: 0.6 });
    cara(g, ox, oy, 'luz', 0.3, [27.5, t, 27.5, b, 12.5, b], { filo: 0.6 });
    plano(g, ox, oy, papel('hierro', -2), 19.4, t, 20.6, b);
    plano(g, ox + 1, oy + 2, 'rgba(0,0,0,.3)', 6, t - 7, 34, t - 1.5);
    cara(g, ox, oy, LONA[nombre], 0.9, [9, t - 8, 31, t - 8, 35, t - 2, 5, t - 2], { dif: 0.5 });   // toldito de lona
  } else if (extra === 'puerta') {
    const t = ly(0.8);
    plano(g, ox, oy, 'rgba(0,0,0,.5)', 10, t - 1.5, 30, HP);
    cara(g, ox, oy, 'hierro', 1.5, caja(11.5, t, 28.5, HP), { dif: 0.9, ang: 270, filo: 0.6 });
    plano(g, ox, oy, papel('oro', 0.8), 25, ly(0.4), 27, ly(0.3));
    cara(g, ox, oy, 'crema', 0.4, caja(14, t + 4, 22, t + 9), { dif: 0, filo: 0.6 });
    for (const [rx, ry] of [[13.5, t + 2], [26.5, t + 2]]) remache(g, ox + rx, oy + ry, 0.8);
  } else if (extra === 'pinta') {                            // la marca de la Amarra: el hexágono y el cabo
    const cx = 20, cy = ly(0.5), r = 9.5;
    g.save();
    g.lineJoin = 'round'; g.lineCap = 'round';
    g.beginPath();
    for (let i = 0; i < 6; i++) { const a = i * 1.0472 + 0.5236, X = ox + cx + Math.cos(a) * r, Y = oy + cy + Math.sin(a) * r; if (i) g.lineTo(X, Y); else g.moveTo(X, Y); }
    g.closePath();
    g.strokeStyle = papel('magenta', 1.3); g.lineWidth = 2.4; g.stroke();
    g.beginPath(); g.moveTo(ox + cx - 13, oy + cy + 8); g.quadraticCurveTo(ox + cx - 2, oy + cy - 13, ox + cx + 13, oy + cy - 5);
    g.strokeStyle = papel('crema', 1.4); g.lineWidth = 2; g.stroke();
    g.restore();
    plano(g, ox, oy, papel('magenta', 1.3), cx - 6, cy + r - 2, cx - 4.6, cy + r + 6);
    plano(g, ox, oy, papel('magenta', 1.3), cx + 4, cy + r - 3, cx + 5.2, cy + r + 2.5);
  } else if (extra === 'tubo') {                             // bajante de cobre con válvula y reloj
    plano(g, ox, oy, 'rgba(0,0,0,.3)', 22, 0, 24, HP);
    cara(g, ox, oy, 'cobre', 1.5, caja(15, 0, 18.5, HP), { filo: 0, dif: 0 });
    cara(g, ox, oy, 'cobre', -0.6, caja(18.5, 0, 22, HP), { filo: 0, dif: 0 });
    for (const y of [ly(1.2), ly(0.22)]) {
      cara(g, ox, oy, 'oro', 1.4, caja(13.5, y, 18.5, y + 4), { dif: 0 });
      cara(g, ox, oy, 'oro', -1, caja(18.5, y, 23.5, y + 4), { dif: 0 });
    }
    volante(g, ox, oy, 18.5, ly(0.66), 5.5, 'rojo');
    plano(g, ox, oy, papel('cobre', 0), 22, ly(0.42) - 0.8, 28, ly(0.42) + 0.8);
    reloj(g, ox + 30.5, oy + ly(0.42), 4);
  }
}

// Costado de un montón de chatarra.
function chatarra(g, ox, oy) {
  cara(g, ox, oy, 'hierro', 0.2, FULL, { dif: 1, ang: 270, filo: 0 });
  const tinta = ['oxido', 'petroleo', 'ceniza', 'mostaza', 'oxido', 'casco', 'crema'];
  for (let i = 0; i < 16; i++) {
    const cx = hash(i, 5, 70) * T, cy = ly(0.44) + hash(i, 5, 71) * (HP - ly(0.44)), r = 3 + hash(i, 5, 72) * 5, a = hash(i, 5, 73) * 6.3, pts = [];
    const lados = 3 + Math.floor(hash(i, 5, 74) * 2);
    for (let k = 0; k < lados; k++) { const an = a + (k * 6.283) / lados; pts.push(cx + Math.cos(an) * r * (k % 2 ? 0.75 : 1.2), cy + Math.sin(an) * r); }
    cara(g, ox, oy, tinta[Math.floor(hash(i, 5, 75) * tinta.length)], (hash(i, 5, 76) - 0.5) * 2, pts, { dif: 0.7, filo: 0.9 });
  }
}

/* ---------- los puestos de guardia ---------- */

// Muro blindado de `alto` casillas: planchas remachadas, una franja de pintura vieja
// arriba y el óxido que baja de los remaches.
function blindado(g, ox, oy, alto, extra) {
  cara(g, ox, oy, 'blindaje', 0.1, FULL, { dif: 1.2, ang: 270, filo: 0 });
  const top = ly(alto);
  for (const x of [-PAD, 19.6]) { plano(g, ox, oy, 'rgba(0,0,0,.42)', x, top, x + 0.9, HP); plano(g, ox, oy, 'rgba(255,255,255,.08)', x + 0.9, top, x + 1.7, HP); }
  const mid = ly(alto * 0.5);
  plano(g, ox, oy, 'rgba(0,0,0,.36)', -PAD, mid, T + PAD, mid + 0.9);
  plano(g, ox, oy, 'rgba(255,255,255,.07)', -PAD, mid + 0.9, T + PAD, mid + 1.6);
  for (const rx of [3.5, 16, 23.5, 36.5]) for (const ry of [top + 9.5, mid - 3, mid + 4.5, HP - 4]) remache(g, ox + rx, oy + ry, 0.95);
  cara(g, ox, oy, 'blindaje', 1.6, caja(-PAD, top, T + PAD, top + 2.6), { dif: 0, filo: 0.6 });
  g.save();                                                  // franja pintada, descascarada
  g.globalAlpha = 0.8;
  for (let x = -PAD; x < T + PAD; x += 6) if (hash(Math.round(x), Math.round(alto * 10), 62) > 0.24) plano(g, ox, oy, papel('crema', -0.8), x, top + 3.4, x + 6, top + 6.2);
  g.restore();
  for (let i = 0; i < 2; i++) {
    const x = 4 + hash(i, Math.round(alto * 10), 63) * 30;
    plano(g, ox, oy, 'rgba(110,50,24,.3)', x, mid + 5, x + 1.8, mid + 12 + hash(i, 3, 61) * 10);
  }
  const mugre = g.createLinearGradient(0, oy + ly(0.25), 0, oy + HP);
  mugre.addColorStop(0, 'rgba(8,8,10,0)'); mugre.addColorStop(1, 'rgba(8,8,10,.38)');
  plano(g, ox, oy, mugre, -PAD, ly(0.25), T + PAD, HP);
  if (extra === 'luz') {                                     // tronera chica, enrejada, con luz adentro
    const t = ly(Math.min(alto - 0.4, 0.78)), b = t + 9;
    plano(g, ox, oy, papel('hierro', -2.2), 11.5, t - 1.5, 28.5, b + 1.5);
    cara(g, ox, oy, 'luz', 0.6, caja(13, t, 27, b), { dif: 0.8, ang: 270, filo: 0.4 });
    for (const x of [16.6, 20, 23.4]) plano(g, ox, oy, papel('hierro', -2.2), x - 0.6, t, x + 0.6, b);
  }
}

function aspillera(g, ox, oy) {
  blindado(g, ox, oy, 0.95);
  const t = ly(0.72), b = ly(0.44);
  plano(g, ox, oy, '#0b1018', 4, t, 36, b);
  cara(g, ox, oy, 'ceniza', 1.4, caja(2.5, t - 2.6, 37.5, t), { dif: 0, filo: 0.7 });
  cara(g, ox, oy, 'ceniza', -1.4, caja(2.5, b, 37.5, b + 2.6), { dif: 0, filo: 0.7 });
}

function puerta(g, ox, oy) {
  blindado(g, ox, oy, 1.25);
  const t = ly(1.0), cx = 20, cy = (t + HP) / 2;
  plano(g, ox, oy, papel('hierro', -2.2), 3, t - 2, 37, HP);
  cara(g, ox, oy, 'ceniza', 1.1, [5, t, 35, t, cx, cy]);
  cara(g, ox, oy, 'ceniza', 0.3, [5, t, cx, cy, 5, HP]);
  cara(g, ox, oy, 'ceniza', -0.7, [35, t, 35, HP, cx, cy]);
  cara(g, ox, oy, 'ceniza', -1.6, [5, HP, cx, cy, 35, HP]);
  for (const [rx, ry] of [[8, t + 3.5], [32, t + 3.5], [8, HP - 4], [32, HP - 4]]) remache(g, ox + rx, oy + ry, 1);
  volante(g, ox, oy, cx, cy, 7);
  plano(g, ox, oy, papel('rojo', 1.4), 18, t - 5.6, 22, t - 3.2);   // luz de cerrojo
}

// Costado de la pasarela: la viga con su franja de peligro arriba y la celosía de hierro
// sobre el hueco.
function celosia(g, ox, oy) {
  const t = ly(1);
  plano(g, ox, oy, '#0c1017', -PAD, 0, T + PAD, HP);
  const tira = (x0, y0, x1, y1, w, tono) => {
    const dx = x1 - x0, dy = y1 - y0, l = Math.hypot(dx, dy), nx = (-dy / l) * w, ny = (dx / l) * w;
    cara(g, ox, oy, 'ceniza', tono, [x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny], { dif: 0.2, filo: 0.8 });
  };
  tira(40, t + 6, 0, HP, 1.8, -2);
  tira(0, t + 6, 40, HP, 1.8, -0.6);
  cara(g, ox, oy, 'ceniza', -0.4, caja(-PAD, t + 6, 2.2, HP), { dif: 0, filo: 0.6 });
  cara(g, ox, oy, 'ceniza', -2, caja(37.8, t + 6, T + PAD, HP), { dif: 0, filo: 0.6 });
  g.save();
  g.beginPath(); g.rect(ox - PAD, oy + t, T + PAD * 2, 6); g.clip();
  plano(g, ox, oy, papel('mostaza', 0.2), -PAD, t, T + PAD, t + 6);
  g.fillStyle = papel('hierro', -1.5);
  for (let x = -20; x < T + 10; x += 10) { g.beginPath(); g.moveTo(ox + x, oy + t + 6); g.lineTo(ox + x + 5, oy + t + 6); g.lineTo(ox + x + 11, oy + t); g.lineTo(ox + x + 6, oy + t); g.closePath(); g.fill(); }
  g.restore();
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, t + 6, T + PAD, t + 7.4);
  for (const rx of [5, 20, 35]) remache(g, ox + rx, oy + HP - 5, 0.9);
}

// Escalón del piso de un puesto.
function galeria(g, ox, oy) {
  cara(g, ox, oy, 'blindaje', -1, FULL, { dif: 0.9, ang: 270, filo: 0 });
  for (const rx of [5, 20, 35]) remache(g, ox + rx, oy + ly(0.2), 0.9);
}

/* ---------- la maquinaria ---------- */

// Zócalo del acueducto: planchas de hierro remachadas y un cañito de cobre a lo largo.
function zocalo(g, ox, oy, extra) {
  cara(g, ox, oy, 'hierro', 1.1, FULL, { dif: 1.5, ang: 270, filo: 0 });
  const top = ly(0.7), y = ly(0.28);
  plano(g, ox, oy, 'rgba(0,0,0,.45)', 19.5, top, 20.4, HP);
  plano(g, ox, oy, 'rgba(255,255,255,.07)', 20.4, top, 21.1, HP);
  cara(g, ox, oy, 'hierro', 2, caja(-PAD, top, T + PAD, top + 2.6), { dif: 0, filo: 0.6 });
  for (const rx of [3, 10, 16.5, 23.5, 30, 37]) { remache(g, ox + rx, oy + top + 6, 0.9); remache(g, ox + rx, oy + HP - 3.5, 0.9); }
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, y + 2.2, T + PAD, y + 3.8);
  cara(g, ox, oy, 'cobre', 1.4, caja(-PAD, y - 2, T + PAD, y), { dif: 0, filo: 0.4 });
  cara(g, ox, oy, 'cobre', -0.8, caja(-PAD, y, T + PAD, y + 2.2), { dif: 0, filo: 0 });
  if (extra === 'reloj') {
    cara(g, ox, oy, 'oro', 0.8, caja(26.5, y - 3, 29.5, y + 3.2), { dif: 0.4 });
    plano(g, ox, oy, papel('cobre', 0.4), 27.3, ly(0.5), 28.7, y - 3);
    reloj(g, ox + 28, oy + ly(0.52), 4.6);
  } else if (extra === 'valvula') {
    cara(g, ox, oy, 'oro', 0.8, caja(8.5, y - 3, 11.5, y + 3.2), { dif: 0.4 });
    volante(g, ox, oy, 10, y - 0.2, 5.2, 'rojo');
  }
}

// Canto de la placa, por debajo de la cubierta: el borde, la franja de peligro y las
// costillas del casco con un caño que corre por debajo.
function canto(g, ox, oy) {
  cara(g, ox, oy, 'hierro', -0.5, FULL, { dif: 2.4, ang: 270, filo: 0 });
  for (const x of [-PAD, 12, 25.5]) cara(g, ox, oy, 'hierro', 0.8, caja(x, 14, x + 3.2, HP), { dif: 1.6, ang: 270, filo: 0.5 });
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, 37.5, T + PAD, 39.5);
  cara(g, ox, oy, 'cobre', 0.2, caja(-PAD, 32, T + PAD, 34.6), { dif: 0, filo: 0.4 });
  cara(g, ox, oy, 'cobre', -1.6, caja(-PAD, 34.6, T + PAD, 37.5), { dif: 0, filo: 0 });
  g.save();
  g.beginPath(); g.rect(ox - PAD, oy + 4, T + PAD * 2, 8); g.clip();
  plano(g, ox, oy, papel('mostaza', 0.3), -PAD, 4, T + PAD, 12);
  g.fillStyle = papel('hierro', -1.5);
  for (let x = -20; x < T + 10; x += 10) { g.beginPath(); g.moveTo(ox + x, oy + 12); g.lineTo(ox + x + 5, oy + 12); g.lineTo(ox + x + 13, oy + 4); g.lineTo(ox + x + 8, oy + 4); g.closePath(); g.fill(); }
  g.restore();
  cara(g, ox, oy, 'casco', 1.4, caja(-PAD, 0, T + PAD, 4), { dif: 0, filo: 0.6 });
  plano(g, ox, oy, 'rgba(0,0,0,.45)', -PAD, 12, T + PAD, 14);
}

function hoja(g, ox, oy) { plano(g, ox, oy, '#f4f0e8', -PAD, 0, T + PAD, HP); }

export const EXTRAS = ['liso', 'ventana', 'puerta', 'pinta', 'tubo'];
const PAPELES_MURO = [];
[...new Set(COLORES)].forEach((c, i) => {
  for (const e of EXTRAS) PAPELES_MURO.push([`${c}_${e}`, (g, x, y) => contenedor(g, x, y, c, e, i * 7 + EXTRAS.indexOf(e))]);
});
PAPELES_MURO.push(
  ['blindado', (g, x, y) => blindado(g, x, y, 1.25)],
  ['blindado_luz', (g, x, y) => blindado(g, x, y, 1.25, 'luz')],
  ['aspillera', aspillera],
  ['puerta', puerta],
  ['celosia', celosia],
  ['galeria', galeria],
  ['zocalo', (g, x, y) => zocalo(g, x, y)],
  ['zocalo_reloj', (g, x, y) => zocalo(g, x, y, 'reloj')],
  ['zocalo_valvula', (g, x, y) => zocalo(g, x, y, 'valvula')],
  ['chatarra', chatarra],
  ['canto', canto],
  ['hoja', hoja]
);

// Devuelve el lienzo y, por nombre, el rectángulo de cada papel en coordenadas de textura
// (u0, u1 de izquierda a derecha; v0 arriba, v1 abajo, o sea al nivel del suelo).
export function renderWalls(q = 2) {
  const stepX = T + PAD * 2, stepY = HP + PAD * 2;
  const cols = Math.min(POR_FILA, PAPELES_MURO.length), filas = Math.ceil(PAPELES_MURO.length / cols);
  const c = document.createElement('canvas');
  c.width = Math.ceil(cols * stepX * q);
  c.height = Math.ceil(filas * stepY * q);
  const g = c.getContext('2d');
  g.setTransform(q, 0, 0, q, 0, 0);
  const uv = {};
  PAPELES_MURO.forEach(([name, paint], i) => {
    const ox = (i % cols) * stepX + PAD, oy = Math.floor(i / cols) * stepY + PAD;
    g.save();
    g.beginPath(); g.rect(ox - PAD, oy - PAD, stepX, stepY); g.clip();
    plano(g, ox, oy, '#20252c', -PAD, -PAD, T + PAD, HP + PAD);
    paint(g, ox, oy);
    g.restore();
    uv[name] = { u0: (ox * q + 0.5) / c.width, u1: ((ox + T) * q - 0.5) / c.width, v0: (oy * q + 0.5) / c.height, v1: ((oy + HP) * q - 0.5) / c.height };
  });
  granoDePapel(g, cols * stepX, filas * stepY, q);
  g.setTransform(1, 0, 0, 1, 0, 0);
  return { canvas: c, uv };
}
