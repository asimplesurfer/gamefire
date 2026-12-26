// Baldosas del mapa, dibujadas por código a 40 px: ladrillo, cobre, latón y chapa remachada.
// renderMap pinta el estado actual entero en un lienzo; el renderer lo reutiliza cada cuadro.

import { tileAt, walkable } from '../core/game.js';

export const T = 40;

const C = {
  joint: '#3f3832', sett: ['#74695f', '#6d6259', '#7b7066', '#685e55'], settHi: '#8a7f73', settLo: '#544b44',
  plate: '#515860', plateHi: '#69727c', plateLo: '#3a4047', rivet: '#8d97a2',
  iron: '#31363d', ironHi: '#59616b', ironLo: '#1e2126',
  brass: '#b58b34', brassHi: '#ecd286', brassLo: '#7a5c1f',
  copper: ['#4f2717', '#7c4026', '#a85a34', '#cf8b5c', '#b5673c', '#8a4829', '#5e2f1c'], verdigris: '#5fa08f',
  roof: '#434b57', roofHi: '#5a6472', roofLo: '#2f353e', rim: '#6b7684', rimLo: '#1f2329',
  brick: ['#7a4a3a', '#6c4033', '#845241'], mortar: '#3a241d',
  stone: '#5d5852', stoneHi: '#77716a', stoneLo: '#3e3a36',
  wood: ['#4d3a2d', '#584333', '#463428'],
  glow: '#ffcf6b', glowHi: '#fff1c2', cream: '#efe6cf', red: '#c8442e', dark: '#15130f'
};

// número pseudoaleatorio estable por casilla
export function hash(x, y, salt = 0) {
  let h = (x * 374761393 + y * 668265263 + salt * 2147483647) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}

const isWall = ch => ch === '#' || ch === 'o' || ch === 's' || ch === 'D' || ch === 'd';

function rivet(g, x, y) { g.fillStyle = C.ironLo; g.fillRect(x, y + 1, 2, 2); g.fillStyle = C.rivet; g.fillRect(x, y, 2, 2); }

function setts(g, px, py, x, y) {
  g.fillStyle = C.joint; g.fillRect(px, py, T, T);
  for (let r = 0; r < 5; r++) {
    const off = r % 2 ? -5 : 0;
    for (let c = -1; c < 5; c++) {
      const bx = px + off + c * 10, by = py + r * 8;
      const x0 = Math.max(px, bx), x1 = Math.min(px + T, bx + 9);
      if (x1 <= x0) continue;
      g.fillStyle = C.sett[Math.floor(hash(x * 5 + c, y * 5 + r, 1) * C.sett.length)];
      g.fillRect(x0, by, x1 - x0, 7);
      g.fillStyle = C.settHi; g.fillRect(x0, by, x1 - x0, 1);
      g.fillStyle = C.settLo; g.fillRect(x0, by + 6, x1 - x0, 1);
    }
  }
  const h = hash(x, y, 2);
  if (h < 0.06) {                     // rejilla de desagüe de latón
    g.fillStyle = C.ironLo; g.fillRect(px + 13, py + 13, 14, 14);
    g.fillStyle = C.brassLo; g.fillRect(px + 14, py + 14, 12, 12);
    g.fillStyle = C.dark; for (let i = 0; i < 4; i++) g.fillRect(px + 15, py + 15 + i * 3, 10, 1);
    g.fillStyle = C.brassHi; g.fillRect(px + 14, py + 14, 12, 1);
  } else if (h < 0.11) {              // mancha de aceite
    g.fillStyle = 'rgba(20,16,12,.28)'; g.fillRect(px + 9, py + 16, 18, 9); g.fillRect(px + 13, py + 13, 11, 15);
  }
}

function rails(g, px, py) {
  g.fillStyle = '#3b2f27';
  for (let i = 0; i < 4; i++) { g.fillRect(px + 5, py + 3 + i * 10, 30, 4); }
  for (const rx of [10, 27]) {
    g.fillStyle = C.ironLo; g.fillRect(px + rx, py, 4, T);
    g.fillStyle = C.ironHi; g.fillRect(px + rx + 1, py, 1, T);
    g.fillStyle = '#9aa3ad'; g.fillRect(px + rx + 2, py, 1, T);
  }
}

function plating(g, px, py, x, y) {
  g.fillStyle = C.plate; g.fillRect(px, py, T, T);
  for (let j = 0; j < 2; j++) for (let i = 0; i < 2; i++) {
    const bx = px + i * 20, by = py + j * 20;
    g.fillStyle = hash(x * 2 + i, y * 2 + j, 3) < 0.5 ? '#555c65' : '#4d545c'; g.fillRect(bx, by, 20, 20);
    g.fillStyle = C.plateHi; g.fillRect(bx, by, 20, 1); g.fillRect(bx, by, 1, 20);
    g.fillStyle = C.plateLo; g.fillRect(bx, by + 19, 20, 1); g.fillRect(bx + 19, by, 1, 20);
    rivet(g, bx + 3, by + 3); rivet(g, bx + 15, by + 3); rivet(g, bx + 3, by + 15); rivet(g, bx + 15, by + 15);
  }
  if (hash(x, y, 4) < 0.1) {          // chapa antideslizante
    g.fillStyle = C.plateLo;
    for (let i = 0; i < 5; i++) for (let j = 0; j < 5; j++) g.fillRect(px + 7 + i * 6 + (j % 2) * 3, py + 7 + j * 6, 3, 1);
  }
}

function grating(g, px, py, x) {
  g.fillStyle = '#1d1915'; g.fillRect(px, py, T, T);
  for (let r = 0; r < 8; r++) {
    const by = py + r * 5;
    g.fillStyle = '#5c4619'; g.fillRect(px, by, T, 3);
    g.fillStyle = '#7d6228'; g.fillRect(px, by, T, 2);
    g.fillStyle = '#9c7d36'; g.fillRect(px, by, T, 1);
  }
  g.fillStyle = '#1d1915'; for (let c = 0; c < 4; c++) g.fillRect(px + 9 + c * 10, py, 1, T);
  const beam = bx => {
    g.fillStyle = C.iron; g.fillRect(px + bx, py, 4, T);
    g.fillStyle = C.ironHi; g.fillRect(px + bx, py, 1, T);
    g.fillStyle = C.ironLo; g.fillRect(px + bx + 3, py, 1, T);
    rivet(g, px + bx + 1, py + 8); rivet(g, px + bx + 1, py + 28);
  };
  if (x === 0) beam(0); else beam(T - 4);
}

function chevrons(g, px, py, color) {
  g.fillStyle = color;
  for (const oy of [9, 21]) for (let i = 0; i < 9; i++) {
    g.fillRect(px + 20 - i - 1, py + oy + i, 2, 3); g.fillRect(px + 19 + i, py + oy + i, 2, 3);
  }
}

function aqueduct(g, px, py, x, y, ch, s, last) {
  // mampostería de fondo
  g.fillStyle = C.stoneLo; g.fillRect(px, py, T, T);
  for (let r = 0; r < 4; r++) for (let c = 0; c < 2; c++) {
    g.fillStyle = hash(x * 2 + c, y * 4 + r, 5) < 0.5 ? '#4a4540' : '#433e3a';
    g.fillRect(px + c * 20 + (r % 2 ? 0 : 0), py + r * 10, 19, 9);
  }
  // tubo de cobre
  const w = [2, 3, 5, 3, 4, 3, 2];
  let cx = px + 9;
  C.copper.forEach((col, i) => { g.fillStyle = col; g.fillRect(cx, py, w[i], T); cx += w[i]; });
  if (hash(x, y, 6) < 0.55) {         // verdín
    const vx = px + 11 + Math.floor(hash(x, y, 7) * 16), len = 8 + Math.floor(hash(x, y, 8) * 18);
    g.fillStyle = C.verdigris; g.fillRect(vx, py + 8, 1, len); g.fillRect(vx + 1, py + 10, 1, len - 6);
  }
  // brida de latón
  g.fillStyle = C.brassLo; g.fillRect(px + 6, py, 28, 6);
  g.fillStyle = C.brass; g.fillRect(px + 6, py, 28, 4);
  g.fillStyle = C.brassHi; g.fillRect(px + 6, py, 28, 1); g.fillRect(px + 13, py + 1, 4, 2);
  for (const rx of [8, 15, 23, 30]) rivet(g, px + rx, py + 2);
  if (ch === 'o') {                   // aliviadero: boca hacia la avenida
    g.fillStyle = C.copper[1]; g.fillRect(px + 22, py + 13, 18, 16);
    g.fillStyle = C.copper[2]; g.fillRect(px + 22, py + 14, 18, 9);
    g.fillStyle = C.copper[3]; g.fillRect(px + 22, py + 15, 18, 3);
    g.fillStyle = C.brassLo; g.fillRect(px + 33, py + 10, 7, 22);
    g.fillStyle = C.brass; g.fillRect(px + 33, py + 10, 6, 20);
    g.fillStyle = C.brassHi; g.fillRect(px + 33, py + 10, 6, 2);
    g.fillStyle = C.dark; g.fillRect(px + 37, py + 14, 3, 13);
    if (s.leverPulled) { g.fillStyle = '#8fd3ea'; g.fillRect(px + 37, py + 15, 3, 11); }
  }
  if (last) {                         // remate con volante de válvula
    g.fillStyle = C.stoneLo; g.fillRect(px, py + 30, T, 10);
    g.fillStyle = C.brassLo; g.fillRect(px + 7, py + 24, 26, 10);
    g.fillStyle = C.brass; g.fillRect(px + 7, py + 24, 26, 7);
    g.fillStyle = C.brassHi; g.fillRect(px + 7, py + 24, 26, 1);
    for (const rx of [9, 19, 29]) rivet(g, px + rx, py + 27);
  }
}

function roof(g, px, py, x, y, s) {
  g.fillStyle = C.roof; g.fillRect(px, py, T, T);
  for (let j = 0; j < 2; j++) for (let i = 0; i < 2; i++) {
    const bx = px + i * 20, by = py + j * 20;
    g.fillStyle = hash(x * 2 + i, y * 2 + j, 9) < 0.5 ? '#464e5b' : '#404854'; g.fillRect(bx, by, 20, 20);
    g.fillStyle = C.roofHi; g.fillRect(bx, by, 20, 1); g.fillRect(bx, by, 1, 20);
    g.fillStyle = C.roofLo; g.fillRect(bx, by + 19, 20, 1); g.fillRect(bx + 19, by, 1, 20);
    g.fillStyle = '#7d8792'; g.fillRect(bx + 2, by + 2, 1, 1); g.fillRect(bx + 17, by + 17, 1, 1);
  }
  const open = (dx, dy) => !isWall(tileAt(s, x + dx, y + dy)) && tileAt(s, x + dx, y + dy) !== ' ';
  const rimV = bx => { g.fillStyle = C.rimLo; g.fillRect(px + bx, py, 4, T); g.fillStyle = C.rim; g.fillRect(px + bx + (bx ? 0 : 1), py, 3, T); g.fillStyle = '#8b96a4'; g.fillRect(px + bx + (bx ? 0 : 1), py, 1, T); };
  const rimH = by => { g.fillStyle = C.rimLo; g.fillRect(px, py + by, T, 4); g.fillStyle = C.rim; g.fillRect(px, py + by + (by ? 0 : 1), T, 3); g.fillStyle = '#8b96a4'; g.fillRect(px, py + by + (by ? 0 : 1), T, 1); };
  if (open(-1, 0)) rimV(0);
  if (open(1, 0)) rimV(T - 4);
  if (open(0, -1)) rimH(0);
  const h = hash(x, y, 10);
  if (h < 0.11) {                     // chimenea
    g.fillStyle = C.ironLo; g.fillRect(px + 12, py + 12, 16, 16);
    g.fillStyle = C.brassLo; g.fillRect(px + 13, py + 13, 14, 14);
    g.fillStyle = C.brass; g.fillRect(px + 13, py + 13, 14, 12);
    g.fillStyle = C.brassHi; g.fillRect(px + 13, py + 13, 14, 1); g.fillRect(px + 13, py + 13, 1, 12);
    g.fillStyle = C.dark; g.fillRect(px + 16, py + 16, 8, 7);
    return 'chimney';
  }
  if (h < 0.19) {                     // claraboya encendida
    g.fillStyle = C.ironLo; g.fillRect(px + 10, py + 12, 20, 16);
    g.fillStyle = C.glow; g.fillRect(px + 12, py + 14, 16, 12);
    g.fillStyle = C.glowHi; g.fillRect(px + 12, py + 14, 16, 2); g.fillRect(px + 12, py + 14, 2, 12);
    g.fillStyle = C.ironLo; g.fillRect(px + 19, py + 14, 2, 12); g.fillRect(px + 12, py + 19, 16, 2);
  } else if (h < 0.26) {              // ventilador
    g.fillStyle = C.ironLo; g.fillRect(px + 11, py + 11, 18, 18);
    g.fillStyle = C.iron; g.fillRect(px + 12, py + 12, 16, 16);
    g.fillStyle = C.ironHi; g.fillRect(px + 19, py + 13, 2, 14); g.fillRect(px + 13, py + 19, 14, 2);
    g.fillStyle = C.brass; g.fillRect(px + 18, py + 18, 4, 4);
  } else if (h < 0.3) {               // engranaje de latón a la vista
    g.fillStyle = C.ironLo; g.fillRect(px + 9, py + 9, 22, 22);
    g.fillStyle = C.brassLo;
    g.fillRect(px + 17, py + 10, 6, 20); g.fillRect(px + 10, py + 17, 20, 6);
    g.fillRect(px + 12, py + 12, 4, 4); g.fillRect(px + 24, py + 12, 4, 4); g.fillRect(px + 12, py + 24, 4, 4); g.fillRect(px + 24, py + 24, 4, 4);
    g.fillStyle = C.brass; g.fillRect(px + 13, py + 13, 14, 14);
    g.fillStyle = C.brassHi; g.fillRect(px + 13, py + 13, 14, 1); g.fillRect(px + 13, py + 13, 1, 14);
    g.fillStyle = C.ironLo; g.fillRect(px + 17, py + 17, 6, 6);
    g.fillStyle = C.brassHi; g.fillRect(px + 19, py + 19, 2, 2);
  } else if (h < 0.36) {              // tubería que cruza el techo
    g.fillStyle = C.copper[1]; g.fillRect(px, py + 15, T, 9);
    g.fillStyle = C.copper[2]; g.fillRect(px, py + 16, T, 5);
    g.fillStyle = C.copper[3]; g.fillRect(px, py + 17, T, 2);
    g.fillStyle = C.brass; g.fillRect(px + 17, py + 13, 5, 13); g.fillStyle = C.brassHi; g.fillRect(px + 17, py + 13, 5, 1);
  }
  return null;
}

// Pared vista de frente: se dibuja cuando debajo hay suelo.
function facade(g, px, py, x, y) {
  g.fillStyle = C.rimLo; g.fillRect(px, py, T, 12);
  g.fillStyle = C.rim; g.fillRect(px, py, T, 9);
  g.fillStyle = '#8b96a4'; g.fillRect(px, py, T, 1);
  g.fillStyle = C.mortar; g.fillRect(px, py + 12, T, 28);
  for (let r = 0; r < 4; r++) for (let c = -1; c < 4; c++) {
    const bx = px + c * 12 + (r % 2 ? 6 : 0), by = py + 13 + r * 7;
    const x0 = Math.max(px, bx), x1 = Math.min(px + T, bx + 11);
    if (x1 <= x0) continue;
    g.fillStyle = C.brick[Math.floor(hash(x * 4 + c, y * 4 + r, 11) * 3)]; g.fillRect(x0, by, x1 - x0, 6);
    g.fillStyle = 'rgba(255,220,190,.12)'; g.fillRect(x0, by, x1 - x0, 1);
  }
  const h = hash(x, y, 12);
  if (h < 0.45) {                     // ventana con luz
    g.fillStyle = C.ironLo; g.fillRect(px + 13, py + 16, 14, 17);
    g.fillStyle = C.glow; g.fillRect(px + 15, py + 18, 10, 13);
    g.fillStyle = C.glowHi; g.fillRect(px + 15, py + 18, 10, 2);
    g.fillStyle = C.ironLo; g.fillRect(px + 19, py + 18, 2, 13); g.fillRect(px + 15, py + 23, 10, 2);
  } else if (h < 0.75) {              // bajante de cobre
    g.fillStyle = C.copper[1]; g.fillRect(px + 16, py + 12, 8, 28);
    g.fillStyle = C.copper[2]; g.fillRect(px + 17, py + 12, 5, 28);
    g.fillStyle = C.copper[3]; g.fillRect(px + 18, py + 12, 2, 28);
    g.fillStyle = C.brass; g.fillRect(px + 14, py + 24, 12, 4); g.fillStyle = C.brassHi; g.fillRect(px + 14, py + 24, 12, 1);
  }
  g.fillStyle = 'rgba(0,0,0,.35)'; g.fillRect(px, py + 37, T, 3);
}

function slit(g, px, py, x, y) {
  g.fillStyle = C.stoneLo; g.fillRect(px, py, T, T);
  for (let r = 0; r < 4; r++) for (let c = -1; c < 3; c++) {
    const bx = px + c * 20 + (r % 2 ? 10 : 0), by = py + r * 10;
    const x0 = Math.max(px, bx), x1 = Math.min(px + T, bx + 19);
    if (x1 <= x0) continue;
    g.fillStyle = hash(x * 3 + c, y * 4 + r, 13) < 0.5 ? C.stone : '#56514b'; g.fillRect(x0, by, x1 - x0, 9);
    g.fillStyle = C.stoneHi; g.fillRect(x0, by, x1 - x0, 1);
  }
  g.fillStyle = C.brassLo; g.fillRect(px + 2, py + 13, 36, 14);
  g.fillStyle = C.brass; g.fillRect(px + 2, py + 13, 36, 2);
  g.fillStyle = C.dark; g.fillRect(px + 4, py + 16, 32, 8);
  g.fillStyle = '#3b2a1a'; g.fillRect(px + 4, py + 19, 32, 2);
}

function planks(g, px, py, x, y) {
  g.fillStyle = C.wood[2]; g.fillRect(px, py, T, T);
  for (let c = 0; c < 5; c++) {
    g.fillStyle = C.wood[Math.floor(hash(x * 5 + c, y, 14) * 3)]; g.fillRect(px + c * 8, py, 7, T);
    g.fillStyle = 'rgba(255,230,200,.07)'; g.fillRect(px + c * 8, py, 1, T);
    g.fillStyle = '#2e2119'; g.fillRect(px + c * 8 + 3, py + 4 + Math.floor(hash(x * 5 + c, y, 15) * 28), 1, 1);
  }
  g.fillStyle = 'rgba(0,0,0,.25)'; g.fillRect(px, py, T, 5);
}

function door(g, px, py, open) {
  if (open) {
    g.fillStyle = C.plateLo; g.fillRect(px, py, T, T);
    g.fillStyle = '#454b53'; g.fillRect(px, py + 8, T, 26);
    g.fillStyle = C.iron; g.fillRect(px, py, T, 7); g.fillStyle = C.ironHi; g.fillRect(px, py, T, 1);
    g.fillStyle = C.iron; g.fillRect(px, py + 34, T, 6);
    g.fillStyle = C.brass; g.fillRect(px, py + 7, T, 1); g.fillRect(px, py + 33, T, 1);
    return;
  }
  g.fillStyle = C.ironLo; g.fillRect(px, py, T, T);
  g.fillStyle = C.iron; g.fillRect(px + 2, py + 2, 36, 36);
  g.fillStyle = C.ironHi; g.fillRect(px + 2, py + 2, 36, 1); g.fillRect(px + 2, py + 2, 1, 36);
  for (const [rx, ry] of [[5, 5], [33, 5], [5, 33], [33, 33], [19, 5], [19, 33]]) rivet(g, px + rx, py + ry);
  // volante de latón
  g.fillStyle = C.brassLo; g.fillRect(px + 12, py + 12, 16, 16);
  g.fillStyle = C.brass; g.fillRect(px + 13, py + 11, 14, 2); g.fillRect(px + 13, py + 27, 14, 2); g.fillRect(px + 11, py + 13, 2, 14); g.fillRect(px + 27, py + 13, 2, 14);
  g.fillStyle = C.iron; g.fillRect(px + 14, py + 14, 12, 12);
  g.fillStyle = C.brass; g.fillRect(px + 19, py + 13, 2, 14); g.fillRect(px + 13, py + 19, 14, 2);
  g.fillStyle = C.brassHi; g.fillRect(px + 18, py + 18, 4, 4); g.fillRect(px + 13, py + 11, 14, 1);
}

function lever(g, px, py, pulled) {
  g.fillStyle = C.ironLo; g.fillRect(px + 7, py + 25, 26, 11);
  g.fillStyle = C.brassLo; g.fillRect(px + 8, py + 24, 24, 10);
  g.fillStyle = C.brass; g.fillRect(px + 8, py + 24, 24, 7);
  g.fillStyle = C.brassHi; g.fillRect(px + 8, py + 24, 24, 1);
  rivet(g, px + 10, py + 27); rivet(g, px + 28, py + 27);
  g.fillStyle = C.dark; g.fillRect(px + 14, py + 26, 12, 3);
  const dir = pulled ? 1 : -1;
  for (let i = 0; i < 16; i++) {
    const lx = px + 19 + Math.round((dir * i * 9) / 16), ly = py + 27 - i;
    g.fillStyle = C.ironLo; g.fillRect(lx - 1, ly, 4, 1);
    g.fillStyle = '#9aa3ad'; g.fillRect(lx, ly, 2, 1);
  }
  const kx = px + 19 + dir * 9, ky = py + 9;
  g.fillStyle = C.dark; g.fillRect(kx - 3, ky - 3, 8, 8);
  g.fillStyle = pulled ? '#4aa3c9' : C.red; g.fillRect(kx - 2, ky - 2, 6, 6);
  g.fillStyle = pulled ? '#b9e6f5' : '#f08a6a'; g.fillRect(kx - 2, ky - 2, 3, 2);
}

function gate(g, px, py, x, s) {
  g.fillStyle = '#2b2620'; g.fillRect(px, py, T, T);
  g.fillStyle = '#4a4138'; for (let i = 0; i < 4; i++) g.fillRect(px, py + i * 10, T, 9);
  const grad = g.createLinearGradient(0, py, 0, py + T);
  grad.addColorStop(0, 'rgba(255,233,176,.85)'); grad.addColorStop(1, 'rgba(255,233,176,0)');
  g.fillStyle = grad; g.fillRect(px, py, T, T);
  chevrons(g, px, py, '#fff6d8');
  const post = bx => { g.fillStyle = C.brassLo; g.fillRect(px + bx, py, 5, T); g.fillStyle = C.brass; g.fillRect(px + bx, py, 4, T); g.fillStyle = C.brassHi; g.fillRect(px + bx, py, 1, T); };
  if (tileAt(s, x - 1, 0) !== 'E') post(0);
  if (tileAt(s, x + 1, 0) !== 'E') post(T - 5);
}

// Pinta el mapa entero. Devuelve dónde hay chimeneas, para el vapor.
export function renderMap(g, s, chapter) {
  g.clearRect(0, 0, s.w * T, s.h * T);
  const chimneys = [];
  const aq = chapter.aqueduct, rl = chapter.rails, pl = chapter.plating;
  for (let y = 0; y < s.h - s.fallen; y++) {
    for (let x = 0; x < s.w; x++) {
      const ch = s.tiles[y][x], px = x * T, py = y * T;
      const floor = () => {
        if (pl && x >= pl.x0 && x <= pl.x1) plating(g, px, py, x, y);
        else { setts(g, px, py, x, y); if (rl && x === rl.x && y >= rl.y0 && y <= rl.y1) rails(g, px, py); }
      };
      if (ch === '.') floor();
      else if (ch === 'w') grating(g, px, py, x);
      else if (ch === 'e') { grating(g, px, py, x); chevrons(g, px, py, C.cream); }
      else if (ch === 'L') { grating(g, px, py, x); lever(g, px, py, s.leverPulled); }
      else if (ch === 'E') gate(g, px, py, x, s);
      else if (ch === 'g') planks(g, px, py, x, y);
      else if (ch === 's') slit(g, px, py, x, y);
      else if (ch === 'D') door(g, px, py, false);
      else if (ch === 'd') door(g, px, py, true);
      else if (aq && x === aq.x && y >= aq.y0 && y <= aq.y1) aqueduct(g, px, py, x, y, ch, s, y === aq.y1);
      else if (walkable(s, x, y + 1) && tileAt(s, x, y + 1) !== 'g') facade(g, px, py, x, y);
      else if (roof(g, px, py, x, y, s) === 'chimney') chimneys.push([px + 20, py + 16]);
    }
  }
  return chimneys;
}

// Grietas de las filas que caen al final del turno: una quebrada por casilla.
export function drawCracks(g, x, y) {
  const px = x * T, py = y * T;
  const line = (salt, vertical) => {
    let a = 6 + Math.floor(hash(x, y, salt) * 26), b = 0;
    while (b < T) {
      const len = 4 + Math.floor(hash(x + b, y, salt + 1) * 6);
      const jog = hash(x, y + b, salt + 2) < 0.5 ? -2 : 2;
      g.fillStyle = 'rgba(10,7,5,.8)';
      if (vertical) { g.fillRect(px + a, py + b, 1, Math.min(len, T - b)); g.fillRect(px + Math.min(a, a + jog), py + Math.min(T - 1, b + len), 3, 1); }
      else { g.fillRect(px + b, py + a, Math.min(len, T - b), 1); g.fillRect(px + Math.min(T - 1, b + len), py + Math.min(a, a + jog), 1, 3); }
      g.fillStyle = 'rgba(255,214,170,.16)';
      if (vertical) g.fillRect(px + a + 1, py + b, 1, Math.min(len, T - b));
      else g.fillRect(px + b, py + a + 1, Math.min(len, T - b), 1);
      b += len;
      a = Math.max(3, Math.min(T - 5, a + jog));
    }
  };
  line(20, hash(x, y, 26) < 0.5);
  if (hash(x, y, 27) < 0.35) line(30, hash(x, y, 26) >= 0.5);
}

export const COLORS = C;
