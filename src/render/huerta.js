// Los papeles de la sala de agricultura (La última cosecha): lo contrario del dormitorio.
// Losas claras y tibias con musgo en las juntas, una franja de pasto al pie de los
// mamparos, y canteros de tierra oscura en surcos, con su bordillo y su riego. Lo que
// crece encima (los cultivos, el árbol, las torres) son piezas: tools/tallas/huerta.py.
// Los pinta pintarNave (nave.js) para las casillas 0 a 9 y los signos.

import { T, cara, plano, papel, hash } from './tiles.js';

const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];
const letra = (s, x, y) => (y >= 0 && y < s.h && x >= 0 && x < s.w ? s.tiles[y][x] : ' ');
const esCantero = c => '1234'.includes(c);
const esMuro = c => c === 'H' || c === 'B' || c === ' ';
const recorte = (g, px, py) => { g.save(); g.beginPath(); g.rect(px, py, T, T); g.clip(); };

/* ---------- los senderos ---------- */

// Cuatro losas por casilla, corridas de una hilera a la otra, con musgo en las juntas.
function losas(g, px, py, x, y, tono = 0) {
  g.fillStyle = papel('pasto', -1.4); g.fillRect(px, py, T, T);
  for (let j = 0; j < 2; j++) {
    const fila = y * 2 + j, corre = fila % 2 ? 0 : 10, y0 = j * 20;
    for (let k = -1; k < 2; k++) {
      const a = k * 20 + corre, b = a + 20;
      if (b <= 0 || a >= T) continue;
      const col = x * 2 + k + (fila % 2 ? 0 : 0.5), n = (hash(Math.round(col * 2), fila, 201) - 0.5) * 0.7;
      const x0 = Math.max(0, a + 0.8), x1 = Math.min(T, b - 0.8);
      cara(g, px, py, 'losa', 0.45 + tono + n, caja(x0, y0 + 0.8, x1, y0 + 19.2), { dif: 0.2, filo: 0 });
      plano(g, px, py, 'rgba(255,255,240,.26)', caja(x0, y0 + 0.8, x1, y0 + 1.5));
      plano(g, px, py, 'rgba(40,44,28,.22)', caja(x0, y0 + 18.5, x1, y0 + 19.2));
    }
  }
}

// Matas de pasto que avanzan desde un borde de la casilla. lado: 'N', 'S', 'E' u 'O'.
function pasto(g, px, py, x, y, lado, hondo) {
  const n = 'NSEO'.indexOf(lado), pts = [];
  const P = (a, d) => (lado === 'N' ? [a, d] : lado === 'S' ? [a, T - d] : lado === 'O' ? [d, a] : [T - d, a]);
  pts.push(...P(0, 0));
  for (let i = 0; i <= 8; i++) pts.push(...P(i * 5, hondo * (i === 0 || i === 8 ? 0.8 : 0.55 + 0.75 * hash(x * 9 + i, y * 9 + n, 211))));
  pts.push(...P(T, 0));
  plano(g, px, py, 'rgba(30,48,20,.25)', pts.map((v, i) => v + (i % 2 ? 1.2 : 0.8)));
  plano(g, px, py, papel('pasto', -0.3), pts);
  for (let i = 0; i < 22; i++) {                             // las hojas sueltas, más claras
    const a = hash(x * 31 + i, y * 17 + n, 212) * T, d = hash(x * 13 + i, y * 29 + n, 213) * hondo * 0.95;
    const [cx, cy] = P(a, d), h = 1.8 + hash(i, x + y, 214) * 2.2, k = (hash(i, x * 3 + y, 215) - 0.5) * 2.4;
    g.strokeStyle = papel('pasto', 0.2 + hash(i, y - x, 216) * 1.6); g.lineWidth = 0.7;
    g.beginPath(); g.moveTo(px + cx, py + cy); g.lineTo(px + cx + k, py + cy - h); g.stroke();
  }
}

function sendero(g, px, py, x, y, s) {
  losas(g, px, py, x, y);
  recorte(g, px, py);
  const muro = (dx, dy) => esMuro(letra(s, x + dx, y + dy));
  if (muro(0, -1)) pasto(g, px, py, x, y, 'N', 12);
  if (muro(-1, 0)) pasto(g, px, py, x, y, 'O', 11);
  if (muro(1, 0)) pasto(g, px, py, x, y, 'E', 11);
  if (muro(0, 1)) pasto(g, px, py, x, y, 'S', 10);
  // hojas caídas: más cerca del árbol, más hojas
  const d = Math.hypot(x - 11, y - 7), n = Math.max(0, Math.round(5 - d * 0.75 + hash(x, y, 221) * 2));
  for (let i = 0; i < n; i++) {
    const cx = px + 4 + hash(x, i, 222 + y) * 32, cy = py + 4 + hash(y, i, 223 + x) * 32, a = hash(i, x * y, 224) * 7;
    g.fillStyle = papel(hash(i, x + y, 225) < 0.3 ? 'losa' : 'pasto', hash(i, x, 226) * 2 - 0.4);
    g.beginPath(); g.ellipse(cx, cy, 2.6, 1.2, a, 0, 7); g.fill();
  }
  g.restore();
}

/* ---------- los canteros ---------- */

const TIERRA = { 1: ['tierra', -0.1], 2: ['tierra', -1.3], 3: ['tierra', 1.1], 4: ['ceniza', -2.3] };

function cantero(g, px, py, x, y, s, ch) {
  const [nombre, t] = TIERRA[ch];
  recorte(g, px, py);
  cara(g, px, py, nombre, t - 0.7, caja(0, 0, T, T), { dif: 0, filo: 0 });
  // los surcos: dos lomos por casilla, a lo ancho, donde van las plantas
  for (const cy of [10, 30]) {
    const alto = ch === '4' ? 6 : 7.4;
    const borde = (k, sg) => { const p = []; for (let i = 0; i <= 8; i++) p.push(i * 5, cy + sg * (k + (hash(x * 8 + i, y * 2 + (cy > 20), 231 + sg) - 0.5) * 2.2)); return p; };
    const lomo = k => { const a = borde(alto * k, -1), b = borde(alto * k, 1), r = [...a]; for (let i = b.length - 2; i >= 0; i -= 2) r.push(b[i], b[i + 1]); return r; };
    cara(g, px, py, nombre, t, lomo(1), { dif: 0.5, filo: 0, ang: 270 });
    cara(g, px, py, nombre, t + 0.55, lomo(0.5), { dif: 0.3, filo: 0, ang: 270 });
  }
  for (let i = 0; i < 16; i++) {                             // terrones
    const cx = px + hash(x * 7 + i, y, 233) * T, cy = py + hash(y * 7 + i, x, 234) * T, r = 0.5 + hash(i, x + y * 3, 235) * (ch === '3' ? 1.9 : 1.1);
    g.fillStyle = papel(nombre, t + (hash(i, y, 236) < 0.5 ? 1.1 : -1.1));
    g.beginPath(); g.arc(cx, cy, r, 0, 7); g.fill();
  }
  if (ch === '1' || ch === '3') {                            // el riego: una manguera fina entre surco y surco
    plano(g, px, py, 'rgba(12,14,16,.75)', caja(0, 19.2, T, 20.9));
    plano(g, px, py, 'rgba(255,255,255,.18)', caja(0, 19.2, T, 19.7));
  }
  if (ch === '2') {                                          // la plaga: la tierra amoratada y sus raíces
    plano(g, px, py, 'rgba(52,34,74,.42)', caja(0, 0, T, T));
    for (let k = 0; k < 4; k++) {
      let cx = hash(x, y * 5 + k, 241) * T, cy = hash(y, x * 5 + k, 242) * T, a = hash(x + k, y, 243) * 6.3;
      g.lineCap = 'round';
      for (let i = 0; i < 5; i++) {
        const nx = cx + Math.cos(a) * 7, ny = cy + Math.sin(a) * 7;
        g.strokeStyle = 'rgba(20,12,34,.85)'; g.lineWidth = 2.6 - i * 0.4;
        g.beginPath(); g.moveTo(px + cx, py + cy); g.lineTo(px + nx, py + ny); g.stroke();
        g.strokeStyle = 'rgba(190,70,140,.55)'; g.lineWidth = 0.6;
        g.beginPath(); g.moveTo(px + cx, py + cy - 0.5); g.lineTo(px + nx, py + ny - 0.5); g.stroke();
        cx = nx; cy = ny; a += (hash(i, k + x, 244 + y) - 0.5) * 1.5;
      }
    }
  }
  if (ch === '4') {                                          // ceniza: rescoldos apagados y vetas claras
    for (let i = 0; i < 12; i++) {
      const cx = px + hash(x * 3 + i, y, 251) * T, cy = py + hash(y * 3 + i, x, 252) * T;
      g.fillStyle = i % 3 ? 'rgba(12,11,12,.55)' : 'rgba(196,192,186,.2)';
      g.beginPath(); g.ellipse(cx, cy, 2 + hash(i, x, 253) * 4, 1 + hash(i, y, 254) * 1.8, hash(i, x + y, 255) * 3, 0, 7); g.fill();
    }
  }
  // el bordillo, del lado que da a los senderos
  const libre = (dx, dy) => !esCantero(letra(s, x + dx, y + dy)), G = 3.6;
  const N = libre(0, -1), S = libre(0, 1), O = libre(-1, 0), E = libre(1, 0);
  const b = (pts, k) => { cara(g, px, py, 'perla', ch === '4' ? -1.6 + k : -0.3 + k, pts, { dif: 0.1, filo: 0 }); };
  const sombra = pts => plano(g, px, py, 'rgba(14,10,8,.36)', pts);
  if (N) { sombra(caja(0, G, T, G + 2.4)); b(caja(0, 0, T, G), 0.5); }
  if (O) { sombra(caja(G, N ? G : 0, G + 2, T)); b(caja(0, 0, G, T), 0.35); }
  if (E) b(caja(T - G, 0, T, T), -0.1);
  if (S) b(caja(0, T - G, T, T), -0.25);
  plano(g, px, py, 'rgba(255,255,255,.4)', caja(O ? 0 : 0, 0, N ? T : 0, 0.6));
  if (S) plano(g, px, py, 'rgba(20,26,30,.3)', caja(0, T - G, T, T - G + 0.6));
  if (E) plano(g, px, py, 'rgba(20,26,30,.3)', caja(T - G, N ? G : 0, T - G + 0.6, S ? T - G : T));
  g.restore();
}

/* ---------- el árbol y lo que deja el perforador ---------- */

// El cantero redondo del árbol: pasto adentro, bordillo afuera.
function pieDelArbol(g, px, py, x, y, s) {
  recorte(g, px, py);
  const cx = px + (11.5 - x) * T, cy = py + (7.5 - y) * T;     // el centro del árbol
  g.fillStyle = papel('pasto', -0.6); g.fillRect(px, py, T, T);
  const gr = g.createRadialGradient(cx, cy, 10, cx, cy, 62);
  gr.addColorStop(0, 'rgba(16,24,12,.75)'); gr.addColorStop(0.55, 'rgba(20,32,14,.4)'); gr.addColorStop(1, 'rgba(20,32,14,0)');
  g.fillStyle = gr; g.fillRect(px, py, T, T);
  for (let i = 0; i < 60; i++) {
    const a = px + hash(x * 41 + i, y, 261) * T, b = py + hash(y * 43 + i, x, 262) * T, h = 2 + hash(i, x + y, 263) * 3;
    g.strokeStyle = papel('pasto', -0.4 + hash(i, x - y, 264) * 1.9); g.lineWidth = 0.7;
    g.beginPath(); g.moveTo(a, b); g.lineTo(a + (hash(i, x, 265) - 0.5) * 3, b - h); g.stroke();
  }
  const libre = (dx, dy) => letra(s, x + dx, y + dy) !== '5', G = 5;
  if (libre(0, -1)) cara(g, px, py, 'losa', 1.1, caja(0, 0, T, G), { dif: 0.1, filo: 0.4 });
  if (libre(-1, 0)) cara(g, px, py, 'losa', 0.9, caja(0, 0, G, T), { dif: 0.1, filo: 0.4 });
  if (libre(1, 0)) cara(g, px, py, 'losa', 0.4, caja(T - G, 0, T, T), { dif: 0.1, filo: 0.4 });
  if (libre(0, 1)) cara(g, px, py, 'losa', 0.2, caja(0, T - G, T, T), { dif: 0.1, filo: 0.4 });
  g.restore();
}

// Piso roto: la zanja que dejó el perforador, con la tierra a la vista y las losas partidas.
// hondo: cuánto se hundió (1: por donde pasó el cuerpo).
function zanja(g, px, py, x, y, s) {
  recorte(g, px, py);
  g.fillStyle = papel('tierra', -1.5); g.fillRect(px, py, T, T);
  const igual = (dx, dy) => '*!7B'.includes(letra(s, x + dx, y + dy));
  for (let i = 0; i < 5; i++) {                              // los surcos que dejó al arrastrarse
    const a = 3 + i * 8 + hash(x, i, 271) * 3;
    plano(g, px, py, 'rgba(8,6,6,.4)', [a, 0, a + 2.4, 0, a + 2 + hash(i, x, 272) * 2, T, a - 0.6, T]);
    plano(g, px, py, 'rgba(190,150,110,.13)', [a + 2.4, 0, a + 3.2, 0, a + 3, T, a + 2.2, T]);
  }
  for (let i = 0; i < 9; i++) {                              // pedazos de losa
    const cx = hash(x * 5 + i, y, 273) * T, cy = hash(y * 5 + i, x, 274) * T, r = 1.6 + hash(i, x + y, 275) * 3.6, a0 = hash(i, x * y, 276) * 6;
    const pts = []; for (let k = 0; k < 4; k++) pts.push(cx + Math.cos(a0 + k * 1.57) * r * (0.7 + hash(i, k, 277) * 0.6), cy + Math.sin(a0 + k * 1.57) * r * (0.7 + hash(k, i, 278) * 0.6));
    plano(g, px, py, 'rgba(6,6,6,.45)', pts.map(v => v + 1));
    cara(g, px, py, 'losa', -1.2 + hash(i, y, 279) * 1.8, pts, { dif: 0.3, filo: 0.3 });
  }
  // la orilla: las losas del sendero, quebradas, que todavía asoman a los costados
  for (const [dx, sg] of [[-1, 1], [1, -1]]) {
    if (igual(dx, 0)) continue;
    const pts = [sg > 0 ? 0 : T, 0];
    for (let i = 0; i <= 6; i++) pts.push((sg > 0 ? 0 : T) + sg * (3 + hash(x * 7 + i, y * 6 + i, 281) * 7), i * (T / 6));
    pts.push(sg > 0 ? 0 : T, T);
    plano(g, px, py, 'rgba(6,5,5,.5)', pts.map((v, i) => (i % 2 ? v : v + sg * 2)));
    cara(g, px, py, 'losa', 0.1, pts, { dif: 0.3, filo: 0.4 });
  }
  g.restore();
}

// Donde quedó tendido el tronco: el sendero, tapado de hojas y corteza.
function bajoElTronco(g, px, py, x, y) {
  losas(g, px, py, x, y, -0.7);
  recorte(g, px, py);
  for (let i = 0; i < 26; i++) {
    const cx = px + hash(x * 11 + i, y, 291) * T, cy = py + hash(y * 11 + i, x, 292) * T;
    g.fillStyle = i % 4 ? papel('pasto', -1 + hash(i, x, 293) * 2.4) : papel('tierra', 0.6);
    g.beginPath(); g.ellipse(cx, cy, 3, 1.3, hash(i, x + y, 294) * 7, 0, 7); g.fill();
  }
  g.restore();
}

// El hoyo: la tierra, cada vez más oscura hacia el medio.
function hoyo(g, px, py, x, y) {
  recorte(g, px, py);
  g.fillStyle = '#17110f'; g.fillRect(px, py, T, T);
  const cx = px + (11.5 - x) * T, cy = py + (7.5 - y) * T;
  const gr = g.createRadialGradient(cx, cy, 14, cx, cy, 76);
  gr.addColorStop(0, '#050407'); gr.addColorStop(0.6, '#120d0d'); gr.addColorStop(1, '#3a2a20');
  g.fillStyle = gr; g.fillRect(px, py, T, T);
  g.restore();
}

/* ---------- la antesala ---------- */

function antesala(g, px, py, x, y, s) {
  const n = (hash(x, y, 301) - 0.5) * 0.16;
  cara(g, px, py, 'perla', -0.7 + n, caja(0, 0, T, T), { dif: 0.25, filo: 0 });
  plano(g, px, py, 'rgba(255,255,255,.4)', caja(0, 0, T, 0.7));
  plano(g, px, py, 'rgba(255,255,255,.4)', caja(0, 0, 0.7, T));
  plano(g, px, py, 'rgba(24,36,54,.2)', caja(0, T - 0.7, T, T));
  plano(g, px, py, 'rgba(24,36,54,.2)', caja(T - 0.7, 0, T, T));
  if (letra(s, x, y - 1) === 'H') {                          // la guía verde, al pie del mamparo que da a la sala
    plano(g, px, py, papel('menta', 0.1), caja(0, 4.4, T, 6.4));
    plano(g, px, py, papel('menta', 1.6), caja(0, 4.4, T, 4.9));
  }
}

// El umbral del arco: la rejilla de desagüe y, en el medio, la franja a rayas donde baja la
// compuerta. La barra de luz del lado de la sala es ámbar; la de la antesala, verde: a salvo
// se está recién ahí.
function arco(g, px, py, x, y, s) {
  antesala(g, px, py, x, y, s);
  plano(g, px, py, papel('grafito', 1.2), caja(0, 7, T, 33));
  for (let i = 0; i < 6; i++) plano(g, px, py, 'rgba(8,12,16,.6)', caja(0, 9.4 + i * 3.8, T, 11.4 + i * 3.8));
  recorte(g, px, py);
  g.fillStyle = papel('grafito', -0.6); g.fillRect(px, py + 13.4, T, 13.2);
  g.fillStyle = papel('ambar', 0.7);
  for (let i = -20; i < T + 20; i += 10) {
    g.beginPath(); g.moveTo(px + i, py + 25.8); g.lineTo(px + i + 5, py + 25.8); g.lineTo(px + i + 16, py + 14.2); g.lineTo(px + i + 11, py + 14.2); g.closePath(); g.fill();
  }
  g.fillStyle = 'rgba(8,12,16,.75)'; g.fillRect(px, py + 19.2, T, 1.6);        // el riel donde calza
  g.restore();
  for (const [y0, luz, tono] of [[3, 'rgba(255,190,90,.35)', papel('ambar', 1.6)], [35, 'rgba(120,235,170,.35)', papel('menta', 1.9)]]) {
    plano(g, px, py, luz, caja(0, y0 - 1.6, T, y0 + 3.6));
    plano(g, px, py, tono, caja(0, y0, T, y0 + 2));
  }
}

// Pinta una casilla de la sala de agricultura. Devuelve false si la letra no es de ahí.
export function pintarHuerta(g, px, py, x, y, ch, s) {
  if (ch === '0' || ch === '+') sendero(g, px, py, x, y, s);
  else if (esCantero(ch)) cantero(g, px, py, x, y, s, ch);
  else if (ch === '5') pieDelArbol(g, px, py, x, y, s);
  else if (ch === '6') bajoElTronco(g, px, py, x, y);
  else if (ch === '7') hoyo(g, px, py, x, y);
  else if (ch === '*' || ch === '!') zanja(g, px, py, x, y, s);
  else if (ch === '8' || ch === '&') antesala(g, px, py, x, y, s);
  else if (ch === '9') arco(g, px, py, x, y, s);
  else return false;
  return true;
}
