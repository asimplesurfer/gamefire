// Las paredes del tablero 3D: una tira de papeles pintados, uno al lado del otro, que el
// renderer pega en las caras verticales. Cada papel mide una casilla de ancho y WALL_H
// casillas de alto, con el suelo abajo: así una ventana queda siempre a la misma altura
// aunque el edificio sea más bajo.

import { T, cara, papel, granoDePapel } from './tiles.js';
import { hash } from './relieve.js';

export const WALL_H = 1.75;
const HP = WALL_H * T;            // alto de un papel, en unidades de dibujo
const PAD = 2;                    // margen entre papeles, para que no se mezclen al achicar
const ly = wy => (WALL_H - wy) * T;   // de altura del mundo a coordenada del dibujo

const plano = (g, ox, oy, color, x0, y0, x1, y1) => { g.fillStyle = color; g.fillRect(ox + x0, oy + y0, x1 - x0, y1 - y0); };

function ladrillo(g, ox, oy, extra) {
  const fold = 15;
  cara(g, ox, oy, 'ladrillo', 1.0, [-PAD, 0, fold, 0, fold, HP, -PAD, HP], { dif: 0.9, ang: 270, filo: 0 });
  cara(g, ox, oy, 'ladrillo', 0.45, [fold, 0, T + PAD, 0, T + PAD, HP, fold, HP], { dif: 0.9, ang: 270, filo: 0 });
  for (let y = 11; y < HP; y += 11.8) {                     // hiladas: pliegues apenas marcados
    plano(g, ox, oy, 'rgba(30,10,6,.13)', -PAD, y, T + PAD, y + 0.8);
    plano(g, ox, oy, 'rgba(255,236,214,.08)', -PAD, y + 0.8, T + PAD, y + 1.5);
  }
  if (extra === 'ventana') {
    const t = ly(1.08), b = ly(0.46);
    plano(g, ox, oy, papel('ladrillo', -3.2), 10.5, t - 2, 29.5, b + 1.5);
    cara(g, ox, oy, 'luz', 1.5, [12.5, t, 27.5, t, 12.5, b], { filo: 0.6 });
    cara(g, ox, oy, 'luz', 0.3, [27.5, t, 27.5, b, 12.5, b], { filo: 0.6 });
    plano(g, ox, oy, papel('ladrillo', -3.2), 19.3, t, 20.7, b);
    plano(g, ox, oy, papel('ladrillo', -3.2), 12.5, (t + b) / 2 - 0.7, 27.5, (t + b) / 2 + 0.7);
    cara(g, ox, oy, 'crema', 0.6, [9, b + 1.5, 31, b + 1.5, 31, b + 4.5, 9, b + 4.5], { dif: 0 });
  } else if (extra === 'bajante') {
    cara(g, ox, oy, 'cobre', 1.5, [16, 0, 19.5, 0, 19.5, HP, 16, HP], { filo: 0, dif: 0 });
    cara(g, ox, oy, 'cobre', -0.6, [19.5, 0, 23, 0, 23, HP, 19.5, HP], { filo: 0, dif: 0 });
    for (const y of [ly(1.2), ly(0.35)]) {
      cara(g, ox, oy, 'oro', 1.4, [14.5, y, 19.5, y, 19.5, y + 4, 14.5, y + 4], { dif: 0 });
      cara(g, ox, oy, 'oro', -1, [19.5, y, 24.5, y, 24.5, y + 4, 19.5, y + 4], { dif: 0 });
    }
  }
}

function piedra(g, ox, oy, salt = 0) {
  plano(g, ox, oy, papel('piedra', -2), -PAD, 0, T + PAD, HP);
  const course = HP / 4;
  for (let r = 0; r < 4; r++) {
    const off = r % 2 ? 20 : 0;
    for (let c = -1; c < 2; c++) {
      const x0 = Math.max(-PAD, c * 40 + off), x1 = Math.min(T + PAD, c * 40 + off + 40);
      if (x1 <= x0) continue;
      const n = (hash(c + r * 3, salt, 62) - 0.5) * 0.9;
      cara(g, ox, oy, 'piedra', 0.9 + n, [x0 + 0.4, r * course + 0.4, x1 - 0.4, r * course + 0.4, x1 - 0.4, (r + 1) * course - 0.4, x0 + 0.4, (r + 1) * course - 0.4], { dif: 0.4, filo: 0.7 });
    }
  }
}

function aspillera(g, ox, oy) {
  piedra(g, ox, oy, 1);
  const t = ly(0.74), b = ly(0.46);
  plano(g, ox, oy, '#0d101b', 4, t, 36, b);
  cara(g, ox, oy, 'oro', 1.2, [2.5, t - 3, 37.5, t - 3, 37.5, t, 2.5, t], { dif: 0, filo: 0.7 });
  cara(g, ox, oy, 'oro', -1.4, [2.5, b, 37.5, b, 37.5, b + 3, 2.5, b + 3], { dif: 0, filo: 0.7 });
}

function puerta(g, ox, oy) {
  piedra(g, ox, oy, 2);
  const t = ly(1.12), cx = 20, cy = (t + HP) / 2;
  plano(g, ox, oy, papel('hierro', -3), 3, t - 2, 37, HP);
  cara(g, ox, oy, 'hierro', 1.8, [5, t, 35, t, cx, cy]);
  cara(g, ox, oy, 'hierro', 1.0, [5, t, cx, cy, 5, HP]);
  cara(g, ox, oy, 'hierro', -0.2, [35, t, 35, HP, cx, cy]);
  cara(g, ox, oy, 'hierro', -1.1, [5, HP, cx, cy, 35, HP]);
  const o = [];
  for (let i = 0; i < 8; i++) { const a = ((i * 45 - 112.5) * Math.PI) / 180; o.push(cx + 7 * Math.cos(a), cy + 7 * Math.sin(a)); }
  for (let i = 0; i < 8; i++) {
    const j = (i + 1) % 8;
    cara(g, ox, oy, 'oro', [1.8, 1.2, 0.4, -0.5, -1.4, -0.9, 0, 1][i], [cx, cy, o[i * 2], o[i * 2 + 1], o[j * 2], o[j * 2 + 1]], { dif: 0.2, filo: 0.6 });
  }
  plano(g, ox, oy, '#141829', cx - 1.6, cy - 1.6, cx + 1.6, cy + 1.6);
}

// Costado de la pasarela: una viga arriba y la celosía en cruz sobre el hueco oscuro.
function celosia(g, ox, oy) {
  const t = ly(1);
  plano(g, ox, oy, '#151a2b', -PAD, 0, T + PAD, HP);
  const tira = (x0, y0, x1, y1, w, tono) => {
    const dx = x1 - x0, dy = y1 - y0, l = Math.hypot(dx, dy), nx = (-dy / l) * w, ny = (dx / l) * w;
    cara(g, ox, oy, 'pasarela', tono, [x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny], { dif: 0.2, filo: 0.8 });
  };
  tira(40, t + 6, 0, HP, 1.9, -0.9);
  tira(0, t + 6, 40, HP, 1.9, 0.9);
  cara(g, ox, oy, 'pasarela', 0.4, [-PAD, t + 6, 2.2, t + 6, 2.2, HP, -PAD, HP], { dif: 0, filo: 0.6 });
  cara(g, ox, oy, 'pasarela', -1.2, [37.8, t + 6, T + PAD, t + 6, T + PAD, HP, 37.8, HP], { dif: 0, filo: 0.6 });
  cara(g, ox, oy, 'hierro', 1.6, [-PAD, t, T + PAD, t, T + PAD, t + 3, -PAD, t + 3], { dif: 0, filo: 0.5 });
  cara(g, ox, oy, 'hierro', -0.6, [-PAD, t + 3, T + PAD, t + 3, T + PAD, t + 6, -PAD, t + 6], { dif: 0, filo: 0.5 });
}

function madera(g, ox, oy) {
  for (let i = 0; i * 8 < HP; i++) {
    const n = (hash(i, 3, 63) - 0.5) * 0.6;
    cara(g, ox, oy, 'madera', (i % 2 ? 0.2 : 1) + n, [-PAD, i * 8, T + PAD, i * 8, T + PAD, i * 8 + 8, -PAD, i * 8 + 8], { dif: 0.2, filo: 0.6 });
  }
}

// Canto de la placa, por debajo de la calle: el papel del suelo doblado hacia abajo y,
// más abajo, el relleno plegado en acordeón.
function canto(g, ox, oy) {
  for (let i = 0; i < 4; i++) {
    cara(g, ox, oy, 'techo', i % 2 ? -2.4 : -1.2, [i * 10 - (i ? 0 : PAD), 0, i * 10 + 10 + (i === 3 ? PAD : 0), 0, i * 10 + 10 + (i === 3 ? PAD : 0), HP, i * 10 - (i ? 0 : PAD), HP], { dif: 1.2, ang: 270, filo: 0.5 });
  }
  cara(g, ox, oy, 'calle', -1.6, [-PAD, 0, T + PAD, 0, T + PAD, 6, -PAD, 6], { dif: 0, filo: 0.6 });
  plano(g, ox, oy, 'rgba(8,10,20,.4)', -PAD, 6, T + PAD, 8.5);
}

function hoja(g, ox, oy) { plano(g, ox, oy, '#f4f0e8', -PAD, 0, T + PAD, HP); }

const PAPELES_MURO = [
  ['ladrillo', (g, x, y) => ladrillo(g, x, y)],
  ['ventana', (g, x, y) => ladrillo(g, x, y, 'ventana')],
  ['bajante', (g, x, y) => ladrillo(g, x, y, 'bajante')],
  ['piedra', (g, x, y) => piedra(g, x, y)],
  ['aspillera', aspillera],
  ['puerta', puerta],
  ['celosia', celosia],
  ['madera', madera],
  ['canto', canto],
  ['hoja', hoja]
];

// Devuelve el lienzo y, por nombre, el rectángulo de cada papel en coordenadas de textura
// (u0, u1 de izquierda a derecha; v0 arriba, v1 abajo, o sea al nivel del suelo).
export function renderWalls(q = 2) {
  const step = T + PAD * 2;
  const c = document.createElement('canvas');
  c.width = Math.ceil(PAPELES_MURO.length * step * q);
  c.height = Math.ceil(HP * q);
  const g = c.getContext('2d');
  g.setTransform(q, 0, 0, q, 0, 0);
  const uv = {};
  PAPELES_MURO.forEach(([name, paint], i) => {
    const ox = i * step + PAD;
    g.save();
    g.beginPath(); g.rect(ox - PAD, 0, step, HP); g.clip();
    paint(g, ox, 0);
    g.restore();
    uv[name] = { u0: (ox * q + 0.5) / c.width, u1: ((ox + T) * q - 0.5) / c.width, v0: 0.5 / c.height, v1: (HP * q - 0.5) / c.height };
  });
  granoDePapel(g, PAPELES_MURO.length * step, HP, q);
  g.setTransform(1, 0, 0, 1, 0, 0);
  return { canvas: c, uv };
}
