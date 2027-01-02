// Las paredes del tablero 3D: una plancha de papeles pintados que el renderer pega en
// las caras verticales. Cada papel mide una casilla de ancho y WALL_H casillas de alto,
// con el suelo abajo: así una ventana queda siempre a la misma altura aunque la caja sea
// más baja.
//
// Hay tres familias: contenedores (chapa acanalada en tres tonos de óxido, con ventanas,
// puertas, pintadas y bajantes), la chapa blindada de los puestos de guardia, y la
// maquinaria (el zócalo del acueducto con sus relojes y válvulas, el costado de la
// pasarela y el canto de la placa).

import { T, cara, papel, granoDePapel, remache, volante } from './tiles.js';
import { hash, COLORES } from './relieve.js';
import { escarcha, ruido } from './helada.js';
import { COLOR_DE_SALA } from './salas.js';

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
    cara(g, ox, oy, 'arena', 1.7, [9, t - 8, 31, t - 8, 35, t - 2, 5, t - 2], { dif: 0.5 });   // toldito de lona
  } else if (extra === 'puerta') {
    const t = ly(0.8);
    plano(g, ox, oy, 'rgba(0,0,0,.5)', 10, t - 1.5, 30, HP);
    cara(g, ox, oy, 'hierro', 1.5, caja(11.5, t, 28.5, HP), { dif: 0.9, ang: 270, filo: 0.6 });
    plano(g, ox, oy, papel('oro', 0.8), 25, ly(0.4), 27, ly(0.3));
    cara(g, ox, oy, 'crema', 0.4, caja(14, t + 4, 22, t + 9), { dif: 0, filo: 0.6 });
    for (const [rx, ry] of [[13.5, t + 2], [26.5, t + 2]]) remache(g, ox + rx, oy + ry, 0.8);
  } else if (extra === 'pinta') {                            // la marca de la Amarra, a brocha: el hexágono y el cabo
    const cx = 20, cy = ly(0.5), r = 9.5;
    g.save();
    g.lineJoin = 'round'; g.lineCap = 'round';
    g.globalAlpha = 0.7;
    g.strokeStyle = papel('crema', 0);
    g.beginPath();
    for (let i = 0; i < 6; i++) { const a = i * 1.0472 + 0.5236, X = ox + cx + Math.cos(a) * r, Y = oy + cy + Math.sin(a) * r; if (i) g.lineTo(X, Y); else g.moveTo(X, Y); }
    g.closePath();
    g.lineWidth = 2.2; g.stroke();
    g.beginPath(); g.moveTo(ox + cx - 13, oy + cy + 8); g.quadraticCurveTo(ox + cx - 2, oy + cy - 13, ox + cx + 13, oy + cy - 5);
    g.lineWidth = 1.8; g.stroke();
    g.restore();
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
  const tinta = ['oxido', 'teja', 'arena', 'teja', 'ceniza', 'hierro'];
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

// Costado de la pasarela: la viga arriba y la celosía de hierro sobre el hueco.
function celosia(g, ox, oy) {
  const t = ly(1);
  plano(g, ox, oy, '#0c1017', -PAD, 0, T + PAD, HP);
  const tira = (x0, y0, x1, y1, w, tono) => {
    const dx = x1 - x0, dy = y1 - y0, l = Math.hypot(dx, dy), nx = (-dy / l) * w, ny = (dx / l) * w;
    cara(g, ox, oy, 'casco', tono, [x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny], { dif: 0.2, filo: 0.8 });
  };
  tira(40, t + 6, 0, HP, 1.8, -1.6);
  tira(0, t + 6, 40, HP, 1.8, -0.2);
  cara(g, ox, oy, 'casco', 0, caja(-PAD, t + 6, 2.2, HP), { dif: 0, filo: 0.6 });
  cara(g, ox, oy, 'casco', -1.6, caja(37.8, t + 6, T + PAD, HP), { dif: 0, filo: 0.6 });
  cara(g, ox, oy, 'casco', 1.2, caja(-PAD, t, T + PAD, t + 3), { dif: 0, filo: 0.5 });
  cara(g, ox, oy, 'casco', -0.4, caja(-PAD, t + 3, T + PAD, t + 6), { dif: 0, filo: 0.5 });
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, t + 6, T + PAD, t + 7.4);
  for (const rx of [5, 20, 35]) remache(g, ox + rx, oy + t + 3, 0.9);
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

// Canto de la placa, por debajo de la cubierta: el borde remachado y las costillas del
// casco, con un caño que corre por debajo.
function canto(g, ox, oy) {
  cara(g, ox, oy, 'hierro', -0.5, FULL, { dif: 2.4, ang: 270, filo: 0 });
  for (const x of [-PAD, 12, 25.5]) cara(g, ox, oy, 'hierro', 0.8, caja(x, 12, x + 3.2, HP), { dif: 1.6, ang: 270, filo: 0.5 });
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, 37.5, T + PAD, 39.5);
  cara(g, ox, oy, 'cobre', -0.6, caja(-PAD, 32, T + PAD, 34.6), { dif: 0, filo: 0.4 });
  cara(g, ox, oy, 'cobre', -2, caja(-PAD, 34.6, T + PAD, 37.5), { dif: 0, filo: 0 });
  cara(g, ox, oy, 'casco', 0.2, caja(-PAD, 0, T + PAD, 10), { dif: 0.6, ang: 270, filo: 0.6 });
  for (const rx of [4, 14, 26, 36]) remache(g, ox + rx, oy + 5, 0.9);
  plano(g, ox, oy, 'rgba(0,0,0,.45)', -PAD, 10, T + PAD, 12);
}

function hoja(g, ox, oy) { plano(g, ox, oy, '#f4f0e8', -PAD, 0, T + PAD, HP); }

/* ---------- la nave ---------- */

// Una tira de luz cian a una altura del mundo, con su halo.
function tiraDeLuz(g, ox, oy, wy, x0 = -PAD, x1 = T + PAD) {
  const y = ly(wy);
  const halo = g.createLinearGradient(0, oy + y - 5, 0, oy + y + 6);
  halo.addColorStop(0, 'rgba(63,198,221,0)'); halo.addColorStop(0.5, 'rgba(63,198,221,.22)'); halo.addColorStop(1, 'rgba(63,198,221,0)');
  plano(g, ox, oy, halo, x0, y - 5, x1, y + 6);
  plano(g, ox, oy, papel('cian', 0.4), x0, y - 0.9, x1, y + 0.9);
  plano(g, ox, oy, papel('cian', 2), x0, y - 0.9, x1, y - 0.2);
}

// Mamparo del casco: paneles blancos, zócalo de grafito y una tira de luz corrida. La
// tira queda justo por encima de las pasarelas (altura 1).
function mamparo(g, ox, oy, extra) {
  cara(g, ox, oy, 'perla', 0.1, FULL, { dif: 0.9, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(24,36,54,.16)', T - 0.7, 0, T, HP);        // junta entre paneles
  plano(g, ox, oy, 'rgba(255,255,255,.4)', 0, 0, 0.7, HP);
  const y1 = ly(0.62);
  plano(g, ox, oy, 'rgba(24,36,54,.14)', -PAD, y1, T + PAD, y1 + 0.7);
  plano(g, ox, oy, 'rgba(255,255,255,.3)', -PAD, y1 + 0.7, T + PAD, y1 + 1.3);
  tiraDeLuz(g, ox, oy, 1.22);
  const z = ly(0.16);                                               // zócalo
  cara(g, ox, oy, 'grafito', 1.2, caja(-PAD, z, T + PAD, HP), { dif: 0.6, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,255,255,.14)', -PAD, z, T + PAD, z + 0.6);
  if (extra === 'panel') {                                          // un tablero de estado
    const t = ly(1.02), b = ly(0.74);
    g.beginPath(); g.roundRect(ox + 9, oy + t, 22, b - t, 2);
    g.fillStyle = papel('grafito', 0.2); g.fill();
    g.strokeStyle = 'rgba(24,36,54,.3)'; g.lineWidth = 0.7; g.stroke();
    for (let i = 0; i < 3; i++) plano(g, ox, oy, papel('cian', i === 1 ? 1.2 : -0.6), 12, t + 2.4 + i * 2.6, 12 + [14, 9, 16][i], t + 3.6 + i * 2.6);
  } else if (extra === 'reja') {                                    // una reja de ventilación
    const t = ly(0.52), b = ly(0.26);
    g.beginPath(); g.roundRect(ox + 8, oy + t, 24, b - t, 2);
    g.fillStyle = papel('perla', -1.4); g.fill();
    g.strokeStyle = 'rgba(24,36,54,.22)'; g.lineWidth = 0.7; g.stroke();
    for (let ry = t + 2; ry < b - 1.6; ry += 2.6) plano(g, ox, oy, papel('grafito', 1), 10.5, ry, 29.5, ry + 1.2);
  }
}

// Costado de una pasarela (de 0 a 1): el canto blanco, la luz por debajo y las costillas.
function costadoPasarela(g, ox, oy) {
  cara(g, ox, oy, 'bruma', -0.2, FULL, { dif: 1.1, ang: 270, filo: 0 });
  for (const x of [6, 20, 34]) {
    plano(g, ox, oy, 'rgba(24,36,54,.26)', x - 1.4, ly(0.8), x + 1.4, HP);
    plano(g, ox, oy, 'rgba(255,255,255,.18)', x - 1.4, ly(0.8), x - 0.8, HP);
  }
  cara(g, ox, oy, 'perla', 0.5, caja(-PAD, ly(1), T + PAD, ly(0.86)), { dif: 0.2, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(24,36,54,.3)', -PAD, ly(0.86), T + PAD, ly(0.86) + 0.8);
  tiraDeLuz(g, ox, oy, 0.78);
  const z = ly(0.1);
  cara(g, ox, oy, 'grafito', 1.2, caja(-PAD, z, T + PAD, HP), { dif: 0.4, ang: 270, filo: 0 });
}

// Costado de la repisa, del pasillo y de la escalera (de 0 a 0,5).
function costadoRepisa(g, ox, oy) {
  cara(g, ox, oy, 'bruma', 0.5, FULL, { dif: 0.9, ang: 270, filo: 0 });
  cara(g, ox, oy, 'perla', 0.2, caja(-PAD, ly(0.5), T + PAD, ly(0.4)), { dif: 0.2, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(24,36,54,.3)', -PAD, ly(0.4), T + PAD, ly(0.4) + 0.8);
  tiraDeLuz(g, ox, oy, 0.33);
  const z = ly(0.08);
  cara(g, ox, oy, 'grafito', 1.2, caja(-PAD, z, T + PAD, HP), { dif: 0.4, ang: 270, filo: 0 });
}

// Costado de un bloque de maquinaria (de 0 a 0,75).
function costadoMaquina(g, ox, oy) {
  cara(g, ox, oy, 'grafito', 1, FULL, { dif: 1.2, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,255,255,.12)', -PAD, ly(0.75), T + PAD, ly(0.75) + 0.8);
  for (let ry = ly(0.62); ry < ly(0.36); ry += 2.8) plano(g, ox, oy, papel('grafito', -1.8), 7, ry, 33, ry + 1.3);
  tiraDeLuz(g, ox, oy, 0.2, 6, 34);
}

// Plancha soldada sobre una abertura: el cordón de soldadura, todavía tibio, y los bulones.
function parcheSoldado(g, ox, oy) {
  cara(g, ox, oy, 'bruma', 0.2, FULL, { dif: 0.9, ang: 270, filo: 0 });
  const t = ly(1.5), b = ly(0.08);
  g.beginPath(); g.roundRect(ox + 2.5, oy + t, T - 5, b - t, 2);
  g.fillStyle = papel('bruma', 0.9); g.fill();
  g.strokeStyle = papel('ambar', 0.3); g.lineWidth = 2.2; g.stroke();
  g.strokeStyle = papel('ambar', 2); g.lineWidth = 0.8; g.setLineDash([2.2, 1.6]); g.stroke(); g.setLineDash([]);
  g.strokeStyle = 'rgba(24,36,54,.28)'; g.lineWidth = 1.2;
  g.beginPath(); g.moveTo(ox + 7, oy + t + 5); g.lineTo(ox + T - 7, oy + b - 5); g.moveTo(ox + T - 7, oy + t + 5); g.lineTo(ox + 7, oy + b - 5); g.stroke();
  for (const [bx, by] of [[7, t + 5], [T - 7, t + 5], [7, b - 5], [T - 7, b - 5]]) remache(g, ox + bx, oy + by, 1.3);
}

// La boca de un conducto de aire en un mamparo: el marco, la garganta oscura y las lamas,
// dos de ellas vencidas hacia afuera por lo que salió. Soldada: una plancha con su cordón.
function bocaConducto(g, ox, oy, soldada) {
  mamparo(g, ox, oy);
  const t = ly(1.38), b = ly(0.66), x0 = 5.5, x1 = T - 5.5;
  g.beginPath(); g.roundRect(ox + x0 - 2.5, oy + t - 2.5, x1 - x0 + 5, b - t + 5, 3.5);
  g.fillStyle = papel('grafito', 0.7); g.fill();
  g.strokeStyle = 'rgba(255,255,255,.2)'; g.lineWidth = 0.7; g.stroke();
  if (soldada) {
    g.beginPath(); g.roundRect(ox + x0 - 0.5, oy + t - 0.5, x1 - x0 + 1, b - t + 1, 2);
    g.fillStyle = papel('bruma', 0.9); g.fill();
    g.strokeStyle = papel('ambar', 0.3); g.lineWidth = 2.2; g.stroke();
    g.strokeStyle = papel('ambar', 2); g.lineWidth = 0.8; g.setLineDash([2.2, 1.6]); g.stroke(); g.setLineDash([]);
    g.strokeStyle = 'rgba(24,36,54,.28)'; g.lineWidth = 1.2;
    g.beginPath(); g.moveTo(ox + x0 + 4, oy + t + 4); g.lineTo(ox + x1 - 4, oy + b - 4); g.moveTo(ox + x1 - 4, oy + t + 4); g.lineTo(ox + x0 + 4, oy + b - 4); g.stroke();
    for (const [bx, by] of [[x0 + 3.5, t + 3.5], [x1 - 3.5, t + 3.5], [x0 + 3.5, b - 3.5], [x1 - 3.5, b - 3.5]]) remache(g, ox + bx, oy + by, 1.2);
    return;
  }
  const garganta = g.createLinearGradient(0, oy + t, 0, oy + b);
  garganta.addColorStop(0, '#04060a'); garganta.addColorStop(1, '#161c27');
  g.beginPath(); g.roundRect(ox + x0, oy + t, x1 - x0, b - t, 2);
  g.fillStyle = garganta; g.fill();
  const paso = (b - t - 7) / 4;
  for (let i = 0; i < 5; i++) {
    const y = t + 3.5 + i * paso;
    if (i === 1 || i === 2) {                                         // vencida: quedó colgando de un extremo
      const cae = i === 1 ? 7 : 5.5, largo = i === 1 ? 0.52 : 0.66;
      g.strokeStyle = papel('bruma', -0.4); g.lineWidth = 1.7; g.lineCap = 'round';
      g.beginPath();
      if (i === 1) { g.moveTo(ox + x0 + 1, oy + y); g.lineTo(ox + x0 + (x1 - x0) * largo, oy + y + cae); }
      else { g.moveTo(ox + x1 - 1, oy + y); g.lineTo(ox + x1 - (x1 - x0) * largo, oy + y + cae); }
      g.stroke(); g.lineCap = 'butt';
    } else {
      plano(g, ox, oy, papel('bruma', -0.2), x0 + 1, y - 0.85, x1 - 1, y + 0.85);
      plano(g, ox, oy, 'rgba(255,255,255,.3)', x0 + 1, y - 0.85, x1 - 1, y - 0.4);
    }
  }
  plano(g, ox, oy, 'rgba(236,160,60,.28)', T / 2 - 7.5, t - 7.6, T / 2 + 7.5, t - 3.6);     // el testigo: abierto
  plano(g, ox, oy, papel('ambar', 1), T / 2 - 6, t - 6.3, T / 2 + 6, t - 4.9);
}

// El casco roto visto de canto, en los costados de una abertura: las capas de la chapa
// (la piel clara, el aislante, la estructura), costillas torcidas y cables colgando.
function rotura(g, ox, oy) {
  cara(g, ox, oy, 'grafito', 0.1, FULL, { dif: 1.4, ang: 270, filo: 0 });
  for (const [x, w, t] of [[-PAD, 4.5, 'perla'], [T - 3, 3 + PAD, 'perla'], [3.5, 3, 'ambar'], [T - 6.5, 3, 'ambar']]) {
    for (let y = 0, i = 0; y < HP; i++) {                              // cada capa, a jirones
      const h = 5 + hash(i, x | 0, 61) * 9, sale = hash(i, x | 0, 62) * 2.4;
      plano(g, ox, oy, papel(t, t === 'ambar' ? -2.2 - hash(i, 3, 63) : -1.6 - hash(i, 5, 64) * 0.8), x - (x < 20 ? 0 : sale), y, x + w + (x < 20 ? sale : 0), y + h - 0.8);
      y += h;
    }
  }
  for (const [x0, y0, x1, y1] of [[9, 0, 14, HP], [24, 0, 21, HP], [31, 8, 27, HP]]) {    // costillas torcidas
    g.strokeStyle = papel('grafito', 1.9); g.lineWidth = 2.6; g.lineCap = 'butt';
    g.beginPath(); g.moveTo(ox + x0, oy + y0); g.lineTo(ox + x1, oy + y1); g.stroke();
    g.strokeStyle = 'rgba(255,255,255,.14)'; g.lineWidth = 0.6;
    g.beginPath(); g.moveTo(ox + x0 - 1.2, oy + y0); g.lineTo(ox + x1 - 1.2, oy + y1); g.stroke();
  }
  g.lineCap = 'round';
  for (const [x, y, l, c] of [[17, 6, 20, 'cian'], [19.5, 4, 27, 'rojo'], [28, 20, 16, 'cian']]) {   // cables
    g.strokeStyle = papel(c, -1.2); g.lineWidth = 1;
    g.beginPath(); g.moveTo(ox + x, oy + y); g.quadraticCurveTo(ox + x + 5, oy + y + l * 0.7, ox + x + 1.5, oy + y + l); g.stroke();
  }
  const hollin = g.createLinearGradient(0, oy, 0, oy + HP);
  hollin.addColorStop(0, 'rgba(10,8,8,.1)'); hollin.addColorStop(1, 'rgba(10,8,8,.45)');
  plano(g, ox, oy, hollin, -PAD, 0, T + PAD, HP);
}

// El mamparo de al lado de una abertura: el mismo panel, tiznado, con la luz cortada de
// ese lado y grietas que salen del borde roto. lado: -1, la abertura a la izquierda.
function mamparoRoto(g, ox, oy, lado) {
  mamparo(g, ox, oy);
  const bx = lado < 0 ? 0 : T, dir = -lado;
  const hollin = g.createRadialGradient(ox + bx, oy + ly(0.9), 2, ox + bx, oy + ly(0.9), 46);
  hollin.addColorStop(0, 'rgba(20,16,14,.7)'); hollin.addColorStop(0.5, 'rgba(20,16,14,.32)'); hollin.addColorStop(1, 'rgba(20,16,14,0)');
  plano(g, ox, oy, hollin, -PAD, 0, T + PAD, HP);
  const y = ly(1.22);                                                 // la tira de luz, muerta de ese lado
  plano(g, ox, oy, papel('grafito', 0.6), lado < 0 ? -PAD : T - 17, y - 1.2, lado < 0 ? 17 : T + PAD, y + 1.2);
  g.lineCap = 'round'; g.lineJoin = 'round';
  for (let i = 0; i < 4; i++) {                                       // grietas
    let px = bx, py = ly(1.45 - i * 0.36);
    g.beginPath(); g.moveTo(ox + px, oy + py);
    for (let k = 0; k < 4; k++) {
      px += dir * (3 + hash(i, k, 71) * 5); py += (hash(i, k, 72) - 0.5) * 9;
      g.lineTo(ox + px, oy + py);
    }
    g.strokeStyle = 'rgba(12,14,20,.7)'; g.lineWidth = 1.1 - i * 0.12; g.stroke();
    g.strokeStyle = 'rgba(255,255,255,.3)'; g.lineWidth = 0.4; g.translate(0.7, 0.7); g.stroke(); g.translate(-0.7, -0.7);
  }
  for (let i = 0; i < 5; i++) {                                       // el borde, mellado
    const y0 = (HP / 5) * i, d = 2 + hash(i, lado + 3, 73) * 5;
    g.fillStyle = papel('grafito', -0.4);
    g.beginPath(); g.moveTo(ox + bx, oy + y0); g.lineTo(ox + bx, oy + y0 + HP / 5); g.lineTo(ox + bx + dir * d, oy + y0 + HP / 10); g.closePath(); g.fill();
  }
}

// El casco por fuera: planchas de grafito con sus juntas y, cada tanto, una luz de posición.
function cascoExterior(g, ox, oy, extra) {
  cara(g, ox, oy, 'grafito', 2, FULL, { dif: 0.9, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(0,0,0,.28)', T - 0.8, 0, T, HP);
  plano(g, ox, oy, 'rgba(255,255,255,.07)', 0, 0, 0.7, HP);
  for (const wy of [1.18, 0.6]) {
    plano(g, ox, oy, 'rgba(0,0,0,.26)', -PAD, ly(wy), T + PAD, ly(wy) + 0.8);
    plano(g, ox, oy, 'rgba(255,255,255,.07)', -PAD, ly(wy) + 0.8, T + PAD, ly(wy) + 1.4);
  }
  plano(g, ox, oy, 'rgba(255,255,255,.1)', -PAD, 0, T + PAD, 0.8);
  if (extra === 'luz') {
    plano(g, ox, oy, 'rgba(63,198,221,.2)', 13, ly(0.98), 27, ly(0.8));
    plano(g, ox, oy, papel('cian', 0.8), 15, ly(0.92), 25, ly(0.86));
  }
}

// El canto de la nave por debajo del piso: casco oscuro, liso, con una sola línea de luz.
function cantoNave(g, ox, oy) {
  cara(g, ox, oy, 'grafito', 0.6, FULL, { dif: 2.2, ang: 270, filo: 0 });
  cara(g, ox, oy, 'bruma', -0.6, caja(-PAD, 0, T + PAD, 5), { dif: 0.3, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, 5, T + PAD, 6.2);
  plano(g, ox, oy, papel('cian', -0.8), -PAD, 10, T + PAD, 11);
  plano(g, ox, oy, 'rgba(255,255,255,.05)', T - 0.7, 6, T, HP);
}

/* ---------- el dormitorio de la nave ---------- */

// Una tira de luz de sueño: fría, baja y angosta.
function luzDeSuenio(g, ox, oy, wy, color = 'cian', x0 = -PAD, x1 = T + PAD) {
  const y = ly(wy), rgb = color === 'ambar' ? '240,160,62' : '63,198,221';
  const halo = g.createLinearGradient(0, oy + y - 6, 0, oy + y + 7);
  halo.addColorStop(0, `rgba(${rgb},0)`); halo.addColorStop(0.5, `rgba(${rgb},.3)`); halo.addColorStop(1, `rgba(${rgb},0)`);
  plano(g, ox, oy, halo, x0, y - 6, x1, y + 7);
  plano(g, ox, oy, papel(color, 0.6), x0, y - 0.9, x1, y + 0.9);
  plano(g, ox, oy, papel(color, 2), x0, y - 0.9, x1, y - 0.2);
}

// Mamparo del dormitorio: aislante acolchado de pizarra, en dos paños por casilla, con la
// luz de sueño al ras del piso y escarcha que baja desde arriba.
function mamparoDormitorio(g, ox, oy, extra) {
  cara(g, ox, oy, 'pizarra', 0.4, FULL, { dif: 1.1, ang: 270, filo: 0 });
  for (const x of [0, 20]) {                                         // los paños
    plano(g, ox, oy, 'rgba(8,12,20,.5)', x, 0, x + 0.9, HP);
    plano(g, ox, oy, 'rgba(200,222,240,.1)', x + 0.9, 0, x + 1.6, HP);
  }
  for (const wy of [1.34, 1.02, 0.7, 0.4]) {                         // las costuras del acolchado
    plano(g, ox, oy, 'rgba(8,12,20,.36)', -PAD, ly(wy), T + PAD, ly(wy) + 0.8);
    plano(g, ox, oy, 'rgba(200,222,240,.08)', -PAD, ly(wy) + 0.8, T + PAD, ly(wy) + 1.4);
  }
  const helada = g.createLinearGradient(0, oy, 0, oy + ly(0.86));
  helada.addColorStop(0, 'rgba(214,236,246,.36)'); helada.addColorStop(1, 'rgba(214,236,246,0)');
  plano(g, ox, oy, helada, -PAD, 0, T + PAD, ly(0.86));
  for (let i = 0; i < 16; i++) {                                     // cristales, más arriba que abajo
    const cx = hash(i, 3, 201) * T, cy = Math.pow(hash(i, 5, 202), 1.8) * ly(0.8), r = 1 + hash(i, 7, 203) * 2.2, giro = hash(i, 9, 204) * 6.3;
    g.globalAlpha = 0.3 + hash(i, 11, 205) * 0.4;
    g.fillStyle = papel('escarcha', hash(i, 13, 206) * 2);
    g.beginPath();
    for (let k = 0; k < 3; k++) { const a = giro + k * 2.1; if (k) g.lineTo(ox + cx + Math.cos(a) * r, oy + cy + Math.sin(a) * r * 0.8); else g.moveTo(ox + cx + Math.cos(a) * r, oy + cy + Math.sin(a) * r * 0.8); }
    g.fill();
  }
  g.globalAlpha = 1;
  const z = ly(0.2);                                                 // el zócalo, con la luz de sueño
  cara(g, ox, oy, 'grafito', 0.6, caja(-PAD, z, T + PAD, HP), { dif: 0.5, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(200,222,240,.12)', -PAD, z, T + PAD, z + 0.6);
  luzDeSuenio(g, ox, oy, 0.1);
  if (extra === 'monitor') {                                         // el monitor de quien duerme enfrente
    const t = ly(1.0), b = ly(0.62);
    g.beginPath(); g.roundRect(ox + 8, oy + t, 24, b - t, 2);
    g.fillStyle = '#0a1620'; g.fill();
    g.strokeStyle = 'rgba(63,198,221,.3)'; g.lineWidth = 2; g.stroke();
    g.strokeStyle = papel('cian', 1.2); g.lineWidth = 0.9; g.lineJoin = 'round';
    g.beginPath(); g.moveTo(ox + 10, oy + (t + b) / 2);
    for (const [px, py] of [[15, 0], [17, -4], [19, 5], [21, -2], [23, 0], [30, 0]]) g.lineTo(ox + px, oy + (t + b) / 2 + py);
    g.stroke();
  } else if (extra === 'taquilla') {                                 // una taquilla, con su chapa de nombre
    const t = ly(1.26), b = ly(0.24);
    g.beginPath(); g.roundRect(ox + 7, oy + t, 26, b - t, 2);
    g.fillStyle = papel('pizarra', -1.2); g.fill();
    g.strokeStyle = 'rgba(200,222,240,.16)'; g.lineWidth = 0.7; g.stroke();
    for (let i = 0; i < 3; i++) plano(g, ox, oy, 'rgba(8,12,20,.6)', 11, t + 4 + i * 2.8, 29, t + 5.2 + i * 2.8);
    plano(g, ox, oy, papel('bruma', 0.4), 12, t + 16, 24, t + 19.5);
    plano(g, ox, oy, papel('grafito', 2), 28.5, t + 24, 30, t + 32);
  }
}

// La boca de un conducto en un mamparo del dormitorio. Abierta, la garganta respira rojo.
function bocaDormitorio(g, ox, oy, soldada) {
  mamparoDormitorio(g, ox, oy);
  const t = ly(1.38), b = ly(0.62), x0 = 5.5, x1 = T - 5.5;
  if (!soldada) {                                                    // el resplandor de alarma alrededor
    const aura = g.createRadialGradient(ox + T / 2, oy + (t + b) / 2, 4, ox + T / 2, oy + (t + b) / 2, 30);
    aura.addColorStop(0, 'rgba(238,84,62,.4)'); aura.addColorStop(1, 'rgba(238,84,62,0)');
    plano(g, ox, oy, aura, -PAD, 0, T + PAD, HP);
  }
  g.beginPath(); g.roundRect(ox + x0 - 2.5, oy + t - 2.5, x1 - x0 + 5, b - t + 5, 3.5);
  g.fillStyle = papel('grafito', 1.6); g.fill();
  g.strokeStyle = 'rgba(200,222,240,.24)'; g.lineWidth = 0.7; g.stroke();
  if (soldada) {
    g.beginPath(); g.roundRect(ox + x0 - 0.5, oy + t - 0.5, x1 - x0 + 1, b - t + 1, 2);
    g.fillStyle = papel('bruma', -1.2); g.fill();
    g.strokeStyle = papel('ambar', 0.3); g.lineWidth = 2.2; g.stroke();
    g.strokeStyle = papel('ambar', 2); g.lineWidth = 0.8; g.setLineDash([2.2, 1.6]); g.stroke(); g.setLineDash([]);
    g.strokeStyle = 'rgba(8,12,20,.4)'; g.lineWidth = 1.2;
    g.beginPath(); g.moveTo(ox + x0 + 4, oy + t + 4); g.lineTo(ox + x1 - 4, oy + b - 4); g.moveTo(ox + x1 - 4, oy + t + 4); g.lineTo(ox + x0 + 4, oy + b - 4); g.stroke();
    for (const [bx, by] of [[x0 + 3.5, t + 3.5], [x1 - 3.5, t + 3.5], [x0 + 3.5, b - 3.5], [x1 - 3.5, b - 3.5]]) remache(g, ox + bx, oy + by, 1.2);
    return;
  }
  const garganta = g.createLinearGradient(0, oy + t, 0, oy + b);
  garganta.addColorStop(0, '#16060a'); garganta.addColorStop(1, '#7a1f1c');
  plano(g, ox, oy, garganta, x0, t, x1, b);
  for (let i = 0; i < 6; i++) {                                       // las lamas: las de abajo, vencidas
    const y0 = t + 2 + i * (b - t - 3) / 6, caida = i >= 4 ? (i - 3) * 2.2 : 0;
    g.fillStyle = papel('grafito', 2);
    g.beginPath(); g.moveTo(ox + x0, oy + y0); g.lineTo(ox + x1, oy + y0 + caida); g.lineTo(ox + x1, oy + y0 + caida + 1.6); g.lineTo(ox + x0, oy + y0 + 1.6); g.closePath(); g.fill();
    g.fillStyle = 'rgba(255,150,130,.3)';
    g.beginPath(); g.moveTo(ox + x0, oy + y0 + 1.6); g.lineTo(ox + x1, oy + y0 + caida + 1.6); g.lineTo(ox + x1, oy + y0 + caida + 2.2); g.lineTo(ox + x0, oy + y0 + 2.2); g.closePath(); g.fill();
  }
}

// Costado de la tarima de deshielo (de 0 a 0,4): un zócalo de grafito con la luz tibia arriba.
function costadoTarima(g, ox, oy) {
  cara(g, ox, oy, 'grafito', 1.4, FULL, { dif: 0.9, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(200,222,240,.18)', -PAD, ly(0.4), T + PAD, ly(0.4) + 0.8);
  luzDeSuenio(g, ox, oy, 0.3, 'ambar');
  for (const x of [10, 30]) plano(g, ox, oy, 'rgba(8,12,20,.45)', x - 0.6, ly(0.22), x + 0.6, HP);
  cara(g, ox, oy, 'grafito', -0.6, caja(-PAD, ly(0.05), T + PAD, HP), { dif: 0.3, ang: 270, filo: 0 });
}

// Costado de la consola de deshielo (de 0 a 0,75): la pantalla tibia que mira a cada cápsula.
function costadoConsola(g, ox, oy) {
  cara(g, ox, oy, 'grafito', 1.2, FULL, { dif: 1.2, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(200,222,240,.16)', -PAD, ly(0.75), T + PAD, ly(0.75) + 0.8);
  const t = ly(0.66), b = ly(0.3);
  g.beginPath(); g.roundRect(ox + 7, oy + t, 26, b - t, 2);
  g.fillStyle = '#3a2410'; g.fill();
  g.strokeStyle = 'rgba(240,160,62,.34)'; g.lineWidth = 2.4; g.stroke();
  for (let i = 0; i < 4; i++) plano(g, ox, oy, papel('ambar', i === 1 ? 1.8 : 0.6), 10, t + 2.4 + i * 3, 10 + [18, 12, 20, 9][i], t + 3.7 + i * 3);
  luzDeSuenio(g, ox, oy, 0.14, 'ambar', 6, 34);
}

/* ---------- la cubierta central ---------- */

// La hoja de una compuerta (de 0 a 0.7): grafito, en dos paños rehundidos que se
// encuentran en el medio, con el testigo arriba y la franja de aviso al pie.
function hojaCompuerta(g, ox, oy) {
  cara(g, ox, oy, 'grafito', 2.5, FULL, { dif: 0.9, ang: 270, filo: 0 });
  const t = ly(0.7);
  plano(g, ox, oy, 'rgba(255,255,255,.2)', -PAD, t, T + PAD, t + 0.8);
  for (const x of [2.6, 21.2]) {
    g.beginPath(); g.roundRect(ox + x, oy + ly(0.6), 16.2, ly(0.17) - ly(0.6), 1.6);
    g.fillStyle = papel('grafito', 1.4); g.fill();
    g.strokeStyle = 'rgba(0,0,0,.45)'; g.lineWidth = 0.7; g.stroke();
    plano(g, ox, oy, 'rgba(255,255,255,.08)', x + 1, ly(0.6) + 0.8, x + 15.2, ly(0.6) + 1.4);
  }
  plano(g, ox, oy, 'rgba(0,0,0,.6)', 19.4, t, 20.6, HP);
  plano(g, ox, oy, 'rgba(255,255,255,.12)', 20.6, t, 21.1, HP);
  const y = ly(0.44);                                                  // el testigo: cerrada
  plano(g, ox, oy, 'rgba(238,159,56,.28)', 4.6, y - 2.2, 16.8, y + 2.6);
  plano(g, ox, oy, papel('ambar', 1.2), 6.4, y - 0.7, 15, y + 0.7);
  plano(g, ox, oy, 'rgba(238,159,56,.28)', 23.2, y - 2.2, 35.4, y + 2.6);
  plano(g, ox, oy, papel('ambar', 1.2), 25, y - 0.7, 33.6, y + 0.7);
  const z = ly(0.11);                                                  // la franja de aviso
  plano(g, ox, oy, papel('mostaza', 0.2), -PAD, z, T + PAD, HP);
  g.save(); g.beginPath(); g.rect(ox - PAD, oy + z, T + 2 * PAD, HP - z); g.clip();
  g.fillStyle = papel('grafito', 0.8);
  for (let x = -12; x < T + 8; x += 8) { g.beginPath(); g.moveTo(ox + x, oy + HP); g.lineTo(ox + x + 4, oy + HP); g.lineTo(ox + x + 8.4, oy + z); g.lineTo(ox + x + 4.4, oy + z); g.fill(); }
  g.restore();
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, z - 0.7, T + PAD, z);
}

// El costado de la mesa del comedor (de 0 a 0.36): el canto del tablero de nogal y, debajo,
// la sombra y el pie.
function costadoMesa(g, ox, oy) {
  plano(g, ox, oy, '#0a0c10', -PAD, 0, T + PAD, HP);
  const t = ly(0.36);
  cara(g, ox, oy, 'nogal', 2.4, caja(-PAD, t, T + PAD, t + 3.6), { dif: 0.4, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,236,200,.22)', -PAD, t, T + PAD, t + 0.6);
  plano(g, ox, oy, 'rgba(0,0,0,.6)', -PAD, t + 3.6, T + PAD, t + 5);
  cara(g, ox, oy, 'grafito', 2.6, caja(16.4, t + 5, 23.6, HP), { dif: 0.9, ang: 180, filo: 0 });
  plano(g, ox, oy, papel('grafito', 3.4), 11.5, HP - 2.2, 28.5, HP);
}

// El costado de un puesto (de 0 a 0.62): el mueble con sus rejas y una tira de luz.
function costadoPuesto(g, ox, oy, color) {
  cara(g, ox, oy, 'grafito', 1.5, FULL, { dif: 1.1, ang: 270, filo: 0 });
  const t = ly(0.62);
  plano(g, ox, oy, 'rgba(200,222,240,.22)', -PAD, t, T + PAD, t + 0.8);
  g.beginPath(); g.roundRect(ox + 6, oy + ly(0.5), 28, ly(0.2) - ly(0.5), 1.6);
  g.fillStyle = papel('grafito', 0.3); g.fill();
  g.strokeStyle = 'rgba(200,222,240,.1)'; g.lineWidth = 0.6; g.stroke();
  for (let i = 0; i < 4; i++) plano(g, ox, oy, 'rgba(0,0,0,.55)', 9, ly(0.46) + i * 2.6, 31, ly(0.46) + i * 2.6 + 1.1);
  luzDeSuenio(g, ox, oy, 0.1, color, 6, 34);
}

/* ---------- la sala de agricultura ---------- */

// El costado de lo que va sobre tierra (un cantero, el pie del árbol): bordillo claro, con
// el canto en luz y la mancha de humedad y musgo al ras del piso.
function costadoCantero(g, ox, oy, alto) {
  cara(g, ox, oy, 'perla', -1.1, FULL, { dif: 0.5, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,255,255,.4)', -PAD, ly(alto), T + PAD, ly(alto) + 0.7);
  plano(g, ox, oy, 'rgba(70,100,48,.45)', -PAD, HP - 1.6, T + PAD, HP);
  if (alto < 0.2) return;
  for (let i = 0; i < 9; i++) plano(g, ox, oy, 'rgba(84,120,56,.55)', i * 4.6, HP - 2 - ((i * 7) % 5), i * 4.6 + 3, HP);
}

/* ---------- la garganta ---------- */

// La pared del túnel: lo que el perforador empujó a los costados. Capas de cubierta
// aplastadas unas sobre otras, inclinadas, con el surco de cada anillo a lo alto.
function paredTunel(g, ox, oy, extra) {
  cara(g, ox, oy, 'teja', -2.2, FULL, { dif: 1, ang: 270, filo: 0 });
  const n = extra ? 7 : 3;
  for (let i = 0; i < 11; i++) {                                      // las capas, onduladas; casan de una casilla a la otra
    const y0 = (HP / 11) * i, alto = 2 + hash(i, 1, 81) * 4.4, c = [['oxido', -1.7], ['ceniza', -2.4], ['teja', -1.2], ['hierro', 0.4]][i % 4];
    g.beginPath();
    for (let k = 0; k <= 10; k++) { const x = -PAD + (k / 10) * (T + 2 * PAD), y = y0 + Math.sin((x / T) * Math.PI * 2 + i) * 1.8; if (k) g.lineTo(ox + x, oy + y); else g.moveTo(ox + x, oy + y); }
    for (let k = 10; k >= 0; k--) { const x = -PAD + (k / 10) * (T + 2 * PAD); g.lineTo(ox + x, oy + y0 + alto + Math.sin((x / T) * Math.PI * 2 + i) * 1.8 + Math.sin((x / T) * Math.PI * 4 + i * 2)); }
    g.closePath(); g.fillStyle = papel(c[0], c[1]); g.globalAlpha = 0.75; g.fill(); g.globalAlpha = 1;
  }
  for (const x of [6.5, 20, 33.5]) {                                  // los surcos
    plano(g, ox, oy, 'rgba(8,5,6,.5)', x - 3, 0, x + 3, HP);
    plano(g, ox, oy, 'rgba(8,5,6,.4)', x - 1.4, 0, x + 1.4, HP);
    plano(g, ox, oy, 'rgba(214,150,112,.2)', x + 3, 0, x + 4, HP);
  }
  for (let i = 0; i < 40; i++) {
    g.fillStyle = hash(i, n, 82) < 0.6 ? 'rgba(10,8,9,.6)' : papel('teja', 0.2);
    g.beginPath(); g.arc(ox + hash(i, n, 83) * T, oy + hash(i, n, 84) * HP, 0.4 + hash(i, n, 85) * 1.2, 0, 7); g.fill();
  }
  if (extra === 'plancha') {                                          // una plancha de cubierta, clavada de canto
    const pts = [7, ly(1.2), 31, ly(1.34), 34, ly(0.72), 28, ly(0.5), 9, ly(0.62)];
    cara(g, ox + 1.4, oy + 2, 'hierro', -2.6, pts, { dif: 0, filo: 0 });
    cara(g, ox, oy, 'grafito', 2.4, pts, { dif: 1, ang: 270, filo: 0.7 });
    for (const [x, wy] of [[11, 1.1], [27, 1.18], [29.5, 0.7], [12.5, 0.72]]) remache(g, ox + x, oy + ly(wy), 1);
  } else if (extra === 'cables') {                                    // un mazo de cables arrancado, colgando
    g.lineCap = 'round';
    for (const [x, l, c, d] of [[12, 34, 'cian', 5], [15, 46, 'mostaza', -4], [18.5, 28, 'rojo', 6], [26, 40, 'ceniza', 3]]) {
      g.strokeStyle = 'rgba(4,3,4,.7)'; g.lineWidth = 2.6; g.beginPath(); g.moveTo(ox + x, oy); g.quadraticCurveTo(ox + x + d, oy + l * 0.6, ox + x + d * 0.4, oy + l); g.stroke();
      g.strokeStyle = papel(c, -1.8); g.lineWidth = 1.2; g.stroke();
      g.fillStyle = papel('cobre', 1.4); g.fillRect(ox + x + d * 0.4 - 0.7, oy + l, 1.4, 2.6);
    }
    g.lineCap = 'butt';
  }
  const abajo = g.createLinearGradient(0, oy + ly(0.7), 0, oy + HP);
  abajo.addColorStop(0, 'rgba(6,4,6,0)'); abajo.addColorStop(1, 'rgba(6,4,6,.6)');
  plano(g, ox, oy, abajo, -PAD, ly(0.7), T + PAD, HP);
}

// La nave por donde el perforador todavía no pasó, cortada de canto: lo que se ve en el
// frente del túnel. La cubierta de arriba con su aislante, un entrepiso, los caños y los
// mazos de cables cortados, y la cubierta de abajo.
function corteMacizo(g, ox, oy, n) {
  plano(g, ox, oy, '#0c0d12', -PAD, 0, T + PAD, HP);
  for (const x of n ? [-1, 24] : [9, 33]) {                           // las cuadernas, con sus agujeros
    cara(g, ox, oy, 'hierro', -1.6, caja(x, ly(1.44), x + 5.4, HP), { dif: 0.8, ang: 180, filo: 0 });
    plano(g, ox, oy, 'rgba(255,255,255,.1)', x, ly(1.44), x + 0.9, HP);
    for (const wy of [1.14, 0.62, 0.3]) disco(g, ox + x + 2.8, oy + ly(wy), 1.5, '#08090c');
  }
  cara(g, ox, oy, 'mostaza', -3, caja(-PAD, ly(1.4), T + PAD, ly(1.3)), { dif: 0.8, ang: 270, filo: 0 });       // el aislante
  for (let i = 0; i < 16; i++) plano(g, ox, oy, 'rgba(10,6,2,.45)', i * 2.7 + hash(i, n, 86) * 1.6, ly(1.39), i * 2.7 + 1 + hash(i, n, 86) * 1.6, ly(1.3 + hash(i, n, 87) * 0.06));
  cara(g, ox, oy, 'grafito', 2.6, caja(-PAD, 0, T + PAD, ly(1.4)), { dif: 0.6, ang: 270, filo: 0 });             // las cubiertas
  cara(g, ox, oy, 'hierro', -0.4, caja(-PAD, ly(0.86), T + PAD, ly(0.76)), { dif: 0.5, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,255,255,.16)', -PAD, ly(0.86), T + PAD, ly(0.86) + 0.7);
  plano(g, ox, oy, 'rgba(0,0,0,.5)', -PAD, ly(0.76), T + PAD, ly(0.73));
  cara(g, ox, oy, 'grafito', 1.4, caja(-PAD, ly(0.1), T + PAD, HP), { dif: 0.5, ang: 270, filo: 0 });
  for (const [x, wy, r, c] of n ? [[13, 1.1, 5.2, 'ceniza'], [35, 1.08, 3, 'cobre'], [17, 0.42, 4, 'hierro'], [35.5, 0.42, 4.6, 'ceniza']] : [[23, 1.08, 5.6, 'hierro'], [3.6, 0.46, 3.4, 'ceniza'], [22.5, 0.4, 5.2, 'ceniza']]) {
    disco(g, ox + x + 0.8, oy + ly(wy) + 1.2, r + 0.8, 'rgba(0,0,0,.6)');
    disco(g, ox + x, oy + ly(wy), r, papel(c, -0.6));                  // un caño, cortado
    disco(g, ox + x - 0.3, oy + ly(wy) - 0.5, r - 0.5, papel(c, 0.9));
    disco(g, ox + x, oy + ly(wy), r * 0.68, '#07080b');
  }
  for (const [cx, wy] of n ? [[21, 1.18], [6.6, 0.56]] : [[3.6, 1.16], [17, 1.2], [29.6, 0.52]]) {       // los cables
    for (let i = 0; i < 7; i++) disco(g, ox + cx + (hash(i, n + 2, 88) - 0.5) * 6, oy + ly(wy) + (hash(i, n + 2, 89) - 0.5) * 6, 1.05, papel(['cian', 'rojo', 'ceniza', 'cobre'][i % 4], -1.4));
  }
  for (let i = 0; i < 5; i++) {                                       // los mordiscos
    const x = hash(i, n, 90) * T, y = hash(i, n, 91) * HP * 0.8;
    g.strokeStyle = 'rgba(6,4,6,.42)'; g.lineWidth = 2.4; g.beginPath(); g.moveTo(ox + x, oy + y); g.lineTo(ox + x + 5, oy + y + 17); g.stroke();
    g.strokeStyle = 'rgba(214,190,160,.16)'; g.lineWidth = 0.7; g.beginPath(); g.moveTo(ox + x + 1.7, oy + y); g.lineTo(ox + x + 6.7, oy + y + 17); g.stroke();
  }
  const abajo = g.createLinearGradient(0, oy + ly(0.6), 0, oy + HP);
  abajo.addColorStop(0, 'rgba(6,4,6,0)'); abajo.addColorStop(1, 'rgba(6,4,6,.55)');
  plano(g, ox, oy, abajo, -PAD, ly(0.6), T + PAD, HP);
}

// Y vista desde arriba: el entrepiso técnico, chapa oscura entre dos cubiertas. De este
// papel se usa solo el cuadrado de arriba (una casilla).
function techoMacizo(g, ox, oy, cual) {
  cara(g, ox, oy, 'grafito', 1.5, FULL, { dif: 0.5, ang: 225, filo: 0 });
  plano(g, ox, oy, 'rgba(3,4,8,.55)', -PAD, 38.8, T + PAD, 40.6);
  plano(g, ox, oy, 'rgba(3,4,8,.55)', 38.8, 0, 40.6, HP);
  plano(g, ox, oy, 'rgba(200,216,236,.09)', -PAD, 0, T + PAD, 0.8);
  plano(g, ox, oy, 'rgba(200,216,236,.09)', 0, 0, 0.8, HP);
  if (cual === 'reja') {
    g.beginPath(); g.roundRect(ox + 6, oy + 9, 28, 22, 1.6); g.fillStyle = '#0a0c11'; g.fill();
    for (let i = 0; i < 6; i++) plano(g, ox, oy, papel('hierro', -0.6), 7.6, 11 + i * 3.4, 32.4, 11 + i * 3.4 + 1.5);
  } else if (cual === 'registro') {
    cara(g, ox, oy, 'grafito', 2.8, caja(7.5, 7.5, 32.5, 32.5), { dif: 0.5, ang: 225, filo: 0.6 });
    plano(g, ox, oy, 'rgba(3,4,8,.5)', 18, 12.4, 28, 14.2);
    for (const [x, y] of [[10.4, 10.4], [29.6, 10.4], [10.4, 29.6], [29.6, 29.6]]) remache(g, ox + x, oy + y, 0.9);
  } else {
    for (const [x, y] of [[4, 4], [35, 4], [4, 35], [35, 35]]) remache(g, ox + x, oy + y, 0.8);
    for (let i = 0; i < 5; i++) plano(g, ox, oy, 'rgba(200,216,236,.05)', 8 + hash(i, 5, 92) * 22, 8 + hash(i, 5, 93) * 24, 11 + hash(i, 5, 92) * 24, 8.6 + hash(i, 5, 93) * 24);
  }
}

// El mamparo de la antesala de la bodega: acero nervado, de los que aguantan un golpe, con
// un riel arriba, una lámpara de sodio cada tanto y la banda mostaza a media altura.
function mamparoCarga(g, ox, oy, extra) {
  cara(g, ox, oy, 'hierro', 0.9, FULL, { dif: 1.1, ang: 270, filo: 0 });
  for (let i = 0; i < 4; i++) {                                       // los nervios
    const x = i * 10;
    plano(g, ox, oy, 'rgba(6,8,12,.5)', x, ly(1.5), x + 1.6, ly(0.22));
    plano(g, ox, oy, 'rgba(255,255,255,.08)', x + 1.6, ly(1.5), x + 2.6, ly(0.22));
    plano(g, ox, oy, 'rgba(255,255,255,.03)', x + 2.6, ly(1.5), x + 6, ly(0.22));
  }
  plano(g, ox, oy, papel('mostaza', -1), -PAD, ly(0.66), T + PAD, ly(0.56));
  plano(g, ox, oy, 'rgba(0,0,0,.4)', -PAD, ly(0.56), T + PAD, ly(0.545));
  for (const x of [0, 10, 20, 30]) plano(g, ox, oy, 'rgba(6,8,12,.4)', x, ly(0.66), x + 1.6, ly(0.56));
  cara(g, ox, oy, 'grafito', 1.5, caja(-PAD, ly(1.5), T + PAD, ly(1.36)), { dif: 0.6, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,255,255,.12)', -PAD, ly(1.5), T + PAD, ly(1.5) + 0.8);
  cara(g, ox, oy, 'grafito', 0.8, caja(-PAD, ly(0.22), T + PAD, HP), { dif: 0.6, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(255,255,255,.1)', -PAD, ly(0.22), T + PAD, ly(0.22) + 0.7);
  if (extra === 'luz') {
    const cx = ox + 20, cy = oy + ly(1.12), halo = g.createRadialGradient(cx, cy, 1, cx, cy, 24);
    halo.addColorStop(0, 'rgba(255,190,96,.62)'); halo.addColorStop(0.5, 'rgba(255,170,70,.2)'); halo.addColorStop(1, 'rgba(255,170,70,0)');
    plano(g, ox, oy, halo, -PAD, 0, T + PAD, HP);
    cara(g, ox, oy, 'grafito', -0.4, caja(13, ly(1.22), 27, ly(1.02)), { dif: 0.3, filo: 0 });
    plano(g, ox, oy, papel('ambar', 1.4), 14.6, ly(1.19), 25.4, ly(1.05));
    plano(g, ox, oy, '#fff3d6', 14.6, ly(1.16), 25.4, ly(1.12));
  } else if (extra === 'reja') {
    g.beginPath(); g.roundRect(ox + 8, oy + ly(1.26), 24, ly(0.84) - ly(1.26), 1.6); g.fillStyle = '#0d1015'; g.fill();
    for (let i = 0; i < 5; i++) plano(g, ox, oy, papel('hierro', 1.8), 9.4, ly(1.22) + i * 3.6, 30.6, ly(1.22) + i * 3.6 + 1.7);
  } else if (extra === 'tablero') {
    cara(g, ox, oy, 'blindaje', -0.6, caja(10, ly(1.24), 30, ly(0.74)), { dif: 0.6, ang: 270, filo: 0.8 });
    plano(g, ox, oy, 'rgba(6,8,12,.6)', 19.6, ly(1.24), 20.4, ly(0.74));
    for (const [x, c] of [[13, 'rojo'], [16, 'ambar'], [23, 'menta'], [26, 'menta']]) plano(g, ox, oy, papel(c, 1), x, ly(1.17), x + 1.8, ly(1.13));
    plano(g, ox, oy, papel('mostaza', 0.6), 12.4, ly(0.92), 17.4, ly(0.82));
  }
}

// La compuerta de servicio (0.7 de alto): dos hojas de grafito y la luz verde de paso.
function compuertaCarga(g, ox, oy) {
  hojaCompuerta(g, ox, oy);
  const y = ly(0.44);
  plano(g, ox, oy, papel('grafito', 1.4), 4, y - 2.8, 36, y + 2.8);
  plano(g, ox, oy, 'rgba(67,197,145,.3)', 4.6, y - 2.2, 35.4, y + 2.6);
  plano(g, ox, oy, papel('menta', 1.2), 6.4, y - 0.7, 33.6, y + 0.7);
}

/* ---------- la cubierta helada ---------- */

// La escarcha sobre un mamparo: cuelga del riel de arriba y sube desde el piso. n: cuál de las
// tres; casan entre sí porque en los costados todas terminan igual.
function escarchaDePared(g, ox, oy, n, k = 0) {
  const borde = u => Math.min(1, Math.min(u, 1 - u) / 0.24);
  const campo = (u, v) => {                                           // v: casillas desde arriba (0) hasta el piso (WALL_H)
    const wy = WALL_H - v, cuelga = 0.12 + 0.62 * ruido(u * 7, n * 3.7, 701) ** 3 * borde(u);
    return -0.13 + k * borde(u) + 0.4 * Math.max(0, 1 - Math.abs(wy - 1.4) / 0.12) + 0.32 * Math.max(0, 1 - Math.max(0, 1.36 - wy) / cuelga) * (wy < 1.42 ? 1 : 0) + 0.4 * Math.max(0, 1 - wy / 0.4);
  };
  g.drawImage(escarcha(`pared ${n}`, 1, WALL_H, 0, 0, 720, campo, 1), ox, oy, T, HP);
  g.drawImage(escarcha(`pared ${n}`, 1, WALL_H, 0, 0, 720, campo, 1), 0, 0, 80 * PAD / T, 80 * WALL_H, ox + T, oy, PAD, HP);
}

// El mamparo de la cubierta de carga, sin calefacción: placas de aislante en pizarra, abombadas y
// prensadas con flejes, y el caño del circuito que dejó de andar. tibio: con la calefacción encendida,
// el hielo se fue, el tubo da luz de verdad y por el caño vuelve a pasar calor.
function mamparoHelado(g, ox, oy, extra, tibio = false) {
  cara(g, ox, oy, 'pizarra', 0.9, FULL, { dif: 1.3, ang: 270, filo: 0 });
  for (const [a, b] of [[1.36, 0.96], [0.93, 0.5], [0.47, 0.13]]) {   // las placas
    cara(g, ox, oy, 'pizarra', 1.7, caja(1.4, ly(a), T - 1.4, ly(b)), { dif: 1.2, ang: 270, filo: 0 });
    plano(g, ox, oy, 'rgba(204,226,242,.2)', 1.4, ly(a), T - 1.4, ly(a) + 0.9);
    plano(g, ox, oy, 'rgba(4,7,13,.5)', 1.4, ly(b) - 1, T - 1.4, ly(b));
    plano(g, ox, oy, 'rgba(4,7,13,.34)', T - 2.4, ly(a), T - 1.4, ly(b));
  }
  for (const x of [9, 29.6]) { plano(g, ox, oy, papel('bruma', -2), x, ly(1.38), x + 1.7, ly(0.12)); plano(g, ox, oy, 'rgba(214,232,244,.2)', x, ly(1.38), x + 0.5, ly(0.12)); }      // los flejes
  cara(g, ox, oy, 'grafito', 1.4, caja(-PAD, ly(1.5), T + PAD, ly(1.37)), { dif: 0.6, ang: 270, filo: 0 });
  plano(g, ox, oy, 'rgba(204,226,242,.2)', -PAD, ly(1.5), T + PAD, ly(1.5) + 0.8);
  cara(g, ox, oy, 'grafito', 0.6, caja(-PAD, ly(0.12), T + PAD, HP), { dif: 0.5, ang: 270, filo: 0 });
  if (extra === 'luz') {                                              // un tubo de emergencia, de los que quedaron
    const cx = ox + 20, cy = oy + ly(1.14), halo = g.createRadialGradient(cx, cy, 1, cx, cy, 26);
    const [a, b] = tibio ? ['255,206,140', '246,164,84'] : ['150,214,244', '120,190,232'];
    halo.addColorStop(0, `rgba(${a},.6)`); halo.addColorStop(0.5, `rgba(${b},.2)`); halo.addColorStop(1, `rgba(${b},0)`);
    plano(g, ox, oy, halo, -PAD, 0, T + PAD, HP);
    cara(g, ox, oy, 'grafito', -0.4, caja(8, ly(1.2), 32, ly(1.08)), { dif: 0.3, filo: 0 });
    plano(g, ox, oy, tibio ? '#ffcf8f' : '#a9def4', 9.6, ly(1.175), 30.4, ly(1.105)); plano(g, ox, oy, tibio ? '#fff3dc' : '#eefaff', 9.6, ly(1.155), 30.4, ly(1.125));
  } else if (extra === 'cano') {                                      // el caño del circuito, con su llave
    for (const [wy, r] of [[1.02, 3], [0.84, 2.1]]) {
      plano(g, ox, oy, 'rgba(4,7,13,.5)', -PAD, ly(wy) + r * 0.6, T + PAD, ly(wy) + r + 1.8);
      cara(g, ox, oy, 'cobre', tibio ? 0.6 : -2.2, caja(-PAD, ly(wy) - r, T + PAD, ly(wy) + r), { dif: 1.4, ang: 270, filo: 0 });
      plano(g, ox, oy, 'rgba(236,240,244,.24)', -PAD, ly(wy) - r + 0.8, T + PAD, ly(wy) - r + 1.8);
    }
    for (const x of [4, 34]) cara(g, ox, oy, 'grafito', 1, caja(x, ly(1.12), x + 3, ly(0.76)), { dif: 0.4, ang: 270, filo: 0 });
    disco(g, ox + 20.6, oy + ly(1.02) + 0.8, 5.6, 'rgba(0,0,0,.4)'); disco(g, ox + 20, oy + ly(1.02), 5.2, papel('rojo', -2.2)); disco(g, ox + 20, oy + ly(1.02), 3.4, papel('grafito', 1.4)); disco(g, ox + 20, oy + ly(1.02), 1.3, papel('bruma', 1));
  }
  if (tibio) goteras(g, ox, oy, extra === 'luz' ? 1 : extra === 'cano' ? 2 : 0);
  else escarchaDePared(g, ox, oy, extra === 'luz' ? 1 : extra === 'cano' ? 2 : 0, extra === 'cano' ? 0.04 : 0);
}

// El agua que baja por la pared cuando se derrite: chorreaduras desde el riel, y mojado el pie.
function goteras(g, ox, oy, n) {
  for (let i = 0; i < 7; i++) {
    const x = 2 + hash(i, n, 731) * 35, w = 0.7 + hash(i, n, 732) * 1.5, hasta = 1.3 - 0.2 - hash(i, n, 733) * 0.95;
    const gr = g.createLinearGradient(0, oy + ly(1.37), 0, oy + ly(hasta));
    gr.addColorStop(0, 'rgba(6,9,14,.46)'); gr.addColorStop(0.8, 'rgba(6,9,14,.3)'); gr.addColorStop(1, 'rgba(6,9,14,0)');
    plano(g, ox, oy, gr, x, ly(1.37), x + w, ly(hasta));
    plano(g, ox, oy, 'rgba(255,226,186,.16)', x + w, ly(1.34), x + w + 0.35, ly(hasta + 0.12));
  }
  const pie = g.createLinearGradient(0, oy + ly(0.34), 0, oy + HP);
  pie.addColorStop(0, 'rgba(6,9,14,0)'); pie.addColorStop(1, 'rgba(6,9,14,.42)');
  plano(g, ox, oy, pie, -PAD, ly(0.34), T + PAD, HP);
}

// La pared del fondo del depósito, la que el enjambre no pudo tirar: el mismo mamparo, con la
// chapa hundida a embestidas y rayada hasta el metal. Son cinco, para que no se repita el dibujo.
//   hoyos   [x, altura, ancho, alto] de cada hundimiento (la mitad)
//   surcos  [x, altura, largo, cuánto se tuerce, grueso]
const GOLPES = [
  { hoyos: [[17, 0.74, 15, 0.3]], surcos: [[27, 1.2, 25, -0.3, 0.8], [30.4, 1.27, 21, -0.36, 0.65]] },
  { hoyos: [], surcos: [[9, 0.92, 15, 0.7, 0.7], [12.6, 0.98, 21, 0.62, 0.85], [17, 0.95, 12, 0.66, 0.55], [30, 0.44, 9, -0.2, 0.5]] },
  { hoyos: [[26, 0.52, 12, 0.2], [8, 1.08, 7, 0.12]], surcos: [[13, 0.62, 13, 0.24, 0.6]] },
  { hoyos: [[21, 0.9, 17, 0.26]], surcos: [[6, 0.6, 12, 1.1, 0.7], [7.4, 0.68, 17, 1.02, 0.8]] },
  { hoyos: [[11, 0.36, 9, 0.15]], surcos: [[31, 1.05, 30, -0.55, 0.9], [27, 1.12, 18, -0.5, 0.6], [35, 0.98, 16, -0.62, 0.55]] }
];
function mamparoGolpeado(g, ox, oy, cual, tibio = false) {
  mamparoHelado(g, ox, oy, undefined, tibio);
  for (const [x, wy, rx, alto] of GOLPES[cual].hoyos) {               // la chapa hundida: la luz viene de arriba, así que se oscurece el borde de arriba y brilla el de abajo
    const ry = ly(wy - alto) - ly(wy);
    g.save();
    g.translate(ox + x, oy + ly(wy)); g.scale(1, ry / rx);
    const s = g.createLinearGradient(0, -rx, 0, rx);
    s.addColorStop(0, 'rgba(4,7,13,.74)'); s.addColorStop(0.5, 'rgba(4,7,13,.3)'); s.addColorStop(0.8, 'rgba(180,206,224,.1)'); s.addColorStop(1, 'rgba(206,226,240,.52)');
    for (const [k, a] of [[1, 0.34], [0.9, 0.42], [0.76, 0.5]]) {     // tres veces, cada una más chica: el borde se funde sin quedar negro
      g.globalAlpha = a; g.fillStyle = s;
      g.beginPath();
      for (let i = 0; i <= 22; i++) {                                  // el contorno, irregular
        const an = i / 22 * Math.PI * 2, r = rx * k * (1 + 0.09 * Math.sin(an * 3 + cual * 2 + x) + 0.06 * Math.sin(an * 5 + wy * 9));
        g.lineTo(Math.cos(an) * r, Math.sin(an) * r);
      }
      g.fill();
    }
    g.globalAlpha = 1; g.lineWidth = 0.55;
    for (const [an, l] of [[0.5, 0.62], [2.3, 0.7], [3.6, 0.5], [5.4, 0.56]]) {      // los pliegues de la chapa, hacia el centro
      const c = Math.cos(an + cual), n = Math.sin(an + cual);
      g.strokeStyle = 'rgba(4,7,13,.42)'; g.beginPath(); g.moveTo(c * rx * l * 0.35, n * rx * l * 0.35); g.lineTo(c * rx * 1.12, n * rx * 1.12); g.stroke();
      g.strokeStyle = 'rgba(206,226,240,.26)'; g.beginPath(); g.moveTo(c * rx * l * 0.4 + 0.5, n * rx * l * 0.4 + 0.5); g.lineTo(c * rx * 1.08 + 0.5, n * rx * 1.08 + 0.5); g.stroke();
    }
    g.restore();
  }
  for (const [x, wy, l, cae, w] of GOLPES[cual].surcos) {             // los rayones: se afinan en las puntas y dejan ver el metal
    const x0 = ox + x, y0 = oy + ly(wy), x1 = x0 + l * cae, y1 = y0 + l, comba = cae * 1.6;
    const surco = (d, k, color) => {
      g.fillStyle = color; g.beginPath(); g.moveTo(x0 + d, y0);
      g.quadraticCurveTo((x0 + x1) / 2 + comba + d + w * k, (y0 + y1) / 2, x1 + d, y1);
      g.quadraticCurveTo((x0 + x1) / 2 + comba + d - w * k, (y0 + y1) / 2, x0 + d, y0); g.fill();
    };
    surco(0.75, 1.7, 'rgba(212,230,242,.62)');
    surco(0, 1.5, 'rgba(5,8,14,.82)');
  }
}

// La compuerta por donde se bajó: cerrada, con la luz en ámbar.
function compuertaHelada(g, ox, oy) {
  hojaCompuerta(g, ox, oy);
  const y = ly(0.44);
  plano(g, ox, oy, papel('grafito', 1.4), 4, y - 2.8, 36, y + 2.8);
  plano(g, ox, oy, papel('ambar', 0.8), 6.4, y - 0.7, 33.6, y + 0.7);
  escarchaDePared(g, ox, oy, 3, -0.02);
}

// Una grieta sellada, en la pared que sea: la plancha soldada, con el cordón en ámbar.
function plancha(g, ox, oy, pared) {
  pared(g, ox, oy);
  const t = ly(1.42), b = ly(0.06);
  cara(g, ox + 1.2, oy + 1.6, 'hierro', -3, caja(8, t, T - 8, b), { dif: 0, filo: 0 });
  cara(g, ox, oy, 'ceniza', -1.2, caja(8, t, T - 8, b), { dif: 1, ang: 270, filo: 0 });
  g.strokeStyle = papel('ambar', -0.8); g.lineWidth = 2.2; g.strokeRect(ox + 8, oy + t, T - 16, b - t);
  g.strokeStyle = papel('ambar', 1.4); g.lineWidth = 0.8; g.setLineDash([2.2, 1.6]); g.strokeRect(ox + 8, oy + t, T - 16, b - t); g.setLineDash([]);
  for (const [x, y] of [[12, t + 4.5], [T - 12, t + 4.5], [12, b - 4.5], [T - 12, b - 4.5], [12, (t + b) / 2], [T - 12, (t + b) / 2]]) remache(g, ox + x, oy + y, 1.2);
}

/* ---------- la nave en corte ---------- */

// El mamparo de una sala: el de la nave, con la franja de su color a la altura de los ojos.
function mamparoDeSala(g, ox, oy, id, extra) {
  mamparo(g, ox, oy, extra);
  const t = ly(1.1), b = ly(1.04);
  plano(g, ox, oy, COLOR_DE_SALA[id], -PAD, t, T + PAD, b);
  plano(g, ox, oy, 'rgba(255,255,255,.28)', -PAD, t, T + PAD, t + 0.6);
  plano(g, ox, oy, 'rgba(10,16,26,.24)', -PAD, b, T + PAD, b + 0.7);
}

// La puerta que se cerró al irse la sala: una sola hoja, con la barra que la traba.
function puertaSellada(g, ox, oy) {
  cara(g, ox, oy, 'bruma', -0.9, FULL, { dif: 1, ang: 270, filo: 0 });
  for (const wy of [1.28, 0.9, 0.34]) { plano(g, ox, oy, 'rgba(6,10,18,.4)', -PAD, ly(wy), T + PAD, ly(wy) + 1); plano(g, ox, oy, 'rgba(255,255,255,.2)', -PAD, ly(wy) + 1, T + PAD, ly(wy) + 1.6); }
  const y = ly(0.62);
  cara(g, ox, oy, 'grafito', 1.2, caja(-PAD, y - 4.4, T + PAD, y + 4.4), { dif: 0.5, ang: 270, filo: 0 });
  g.save(); g.beginPath(); g.rect(ox - PAD, oy + y - 2.6, T + PAD * 2, 5.2); g.clip();
  plano(g, ox, oy, '#14171d', -PAD, y - 2.6, T + PAD, y + 2.6);
  g.fillStyle = papel('mostaza', 0.6);
  for (let i = -1; i < 5; i++) { g.beginPath(); g.moveTo(ox + i * 10, oy + y + 2.6); g.lineTo(ox + i * 10 + 5, oy + y + 2.6); g.lineTo(ox + i * 10 + 10, oy + y - 2.6); g.lineTo(ox + i * 10 + 5, oy + y - 2.6); g.fill(); }
  g.restore();
  cara(g, ox, oy, 'grafito', 0.8, caja(-PAD, ly(0.12), T + PAD, HP), { dif: 0.4, ang: 270, filo: 0 });
}

// El ventanal del puente, desde adentro: el vacío, con el marco y el antepecho.
function ventanal(g, ox, oy) {
  mamparo(g, ox, oy);
  const t = ly(1.34), b = ly(0.46), v = g.createLinearGradient(0, oy + t, 0, oy + b);
  cara(g, ox, oy, 'grafito', 1.4, caja(-PAD, t - 2.4, T + PAD, b + 2.4), { dif: 0.4, ang: 270, filo: 0 });
  v.addColorStop(0, '#070b16'); v.addColorStop(1, '#1b2038');
  plano(g, ox, oy, v, 1.6, t, T - 1.6, b);
  for (let i = 0; i < 16; i++) disco(g, ox + 3 + hash(i, 1, 901) * 34, oy + t + 2 + hash(i, 2, 902) * (b - t - 4), 0.3 + hash(i, 3, 903) * 0.5, `rgba(226,236,255,${0.4 + hash(i, 4, 904) * 0.6})`);
  plano(g, ox, oy, 'rgba(160,210,240,.1)', 1.6, t, 12, b);
}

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
  ['hoja', hoja],
  ['nave_casco', (g, x, y) => mamparo(g, x, y)],
  ['nave_casco_panel', (g, x, y) => mamparo(g, x, y, 'panel')],
  ['nave_casco_reja', (g, x, y) => mamparo(g, x, y, 'reja')],
  ['nave_pasarela', costadoPasarela],
  ['nave_repisa', costadoRepisa],
  ['nave_maquina', costadoMaquina],
  ['nave_parche', parcheSoldado],
  ['nave_rotura', rotura],
  ['nave_exterior', cascoExterior],
  ['nave_exterior_luz', (g, x, y) => cascoExterior(g, x, y, 'luz')],
  ['nave_casco_grieta_izq', (g, x, y) => mamparoRoto(g, x, y, -1)],
  ['nave_casco_grieta_der', (g, x, y) => mamparoRoto(g, x, y, 1)],
  ['nave_canto', cantoNave],
  ['nave_conducto', (g, x, y) => bocaConducto(g, x, y, false)],
  ['nave_conducto_soldado', (g, x, y) => bocaConducto(g, x, y, true)],
  ['dorm_mamparo', (g, x, y) => mamparoDormitorio(g, x, y)],
  ['dorm_mamparo_monitor', (g, x, y) => mamparoDormitorio(g, x, y, 'monitor')],
  ['dorm_mamparo_taquilla', (g, x, y) => mamparoDormitorio(g, x, y, 'taquilla')],
  ['dorm_conducto', (g, x, y) => bocaDormitorio(g, x, y, false)],
  ['dorm_conducto_soldado', (g, x, y) => bocaDormitorio(g, x, y, true)],
  ['dorm_tarima', costadoTarima],
  ['dorm_consola', costadoConsola],
  ['central_compuerta', hojaCompuerta],
  ['central_mesa', costadoMesa],
  ['central_consola', (g, x, y) => costadoPuesto(g, x, y, 'ambar')],
  ['central_terminal', (g, x, y) => costadoPuesto(g, x, y, 'cian')],
  ['huerta_cantero', (g, x, y) => costadoCantero(g, x, y, 0.1)],
  ['huerta_arbol', (g, x, y) => costadoCantero(g, x, y, 0.34)],
  ['tunel_pared', (g, x, y) => paredTunel(g, x, y)],
  ['tunel_pared_plancha', (g, x, y) => paredTunel(g, x, y, 'plancha')],
  ['tunel_pared_cables', (g, x, y) => paredTunel(g, x, y, 'cables')],
  ['tunel_sellada', (g, x, y) => plancha(g, x, y, paredTunel)],
  ['carga_mamparo', (g, x, y) => mamparoCarga(g, x, y)],
  ['carga_mamparo_luz', (g, x, y) => mamparoCarga(g, x, y, 'luz')],
  ['carga_mamparo_reja', (g, x, y) => mamparoCarga(g, x, y, 'reja')],
  ['carga_mamparo_tablero', (g, x, y) => mamparoCarga(g, x, y, 'tablero')],
  ['carga_sellada', (g, x, y) => plancha(g, x, y, mamparoCarga)],
  ['carga_compuerta', compuertaCarga],
  ['helada_mamparo', (g, x, y) => mamparoHelado(g, x, y)],
  ['helada_mamparo_luz', (g, x, y) => mamparoHelado(g, x, y, 'luz')],
  ['helada_mamparo_cano', (g, x, y) => mamparoHelado(g, x, y, 'cano')],
  ['helada_compuerta', compuertaHelada],
  ['macizo_corte', (g, x, y) => corteMacizo(g, x, y, 0)],
  ['macizo_corte_b', (g, x, y) => corteMacizo(g, x, y, 1)],
  ['macizo_techo', (g, x, y) => techoMacizo(g, x, y)],
  ['macizo_techo_reja', (g, x, y) => techoMacizo(g, x, y, 'reja')],
  ['macizo_techo_registro', (g, x, y) => techoMacizo(g, x, y, 'registro')],
  ['helada_golpeado_0', (g, x, y) => mamparoGolpeado(g, x, y, 0)],
  ['helada_golpeado_1', (g, x, y) => mamparoGolpeado(g, x, y, 1)],
  ['helada_golpeado_2', (g, x, y) => mamparoGolpeado(g, x, y, 2)],
  ['helada_golpeado_3', (g, x, y) => mamparoGolpeado(g, x, y, 3)],
  ['helada_golpeado_4', (g, x, y) => mamparoGolpeado(g, x, y, 4)],
  ...Object.keys(COLOR_DE_SALA).flatMap(id => [[`peso_${id}`, (g, x, y) => mamparoDeSala(g, x, y, id)], [`peso_${id}_panel`, (g, x, y) => mamparoDeSala(g, x, y, id, 'panel')]]),
  ['peso_sellada', puertaSellada],
  ['peso_ventanal', ventanal],
  // los del depósito de la cubierta helada con la calefacción encendida: el mismo nombre, con _tibio
  ['helada_mamparo_tibio', (g, x, y) => mamparoHelado(g, x, y, undefined, true)],
  ['helada_mamparo_luz_tibio', (g, x, y) => mamparoHelado(g, x, y, 'luz', true)],
  ['helada_mamparo_cano_tibio', (g, x, y) => mamparoHelado(g, x, y, 'cano', true)],
  ...[0, 1, 2, 3, 4].map(i => [`helada_golpeado_${i}_tibio`, (g, x, y) => mamparoGolpeado(g, x, y, i, true)])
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
