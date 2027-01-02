// Los papeles de la cubierta helada (capítulo 7 de la campaña de la nave, «Todos arriba»): la
// cubierta de carga sin calefacción. Es la misma chapa de trabajo que la antesala de la bodega,
// pero oscura y tomada por la escarcha, que se junta contra los mamparos y la carga y queda
// gastada por donde se camina.
//
// La escarcha es un relieve de verdad (un campo de alturas continuo en todo el mapa, no un
// dibujo por casilla), iluminado de costado: así se ve gruesa donde se acumuló y apenas un velo
// donde no. La usan también los mamparos (muros.js).
//
// s.tibia: la cubierta con la calefacción andando. La escarcha se fue, y donde era más gruesa quedó
// un charco (ver «calefaccion» en tools/godot/arte.mjs, que guarda así el depósito).
//
// Los pinta pintarNave (nave.js). Lo que tiene volumen (la carga, las cápsulas, el hielo de los
// bichos, las puntas del piso roto) son piezas: tools/tallas/helada.py.

import { T, cara, plano, papel } from './tiles.js';
import { hash } from './relieve.js';

const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];
const letra = (s, x, y) => (y >= 0 && y < s.h && x >= 0 && x < s.w ? s.tiles[y][x] : ' ');
const trazo = (g, color, ancho, fn) => { g.strokeStyle = color; g.lineWidth = ancho; g.beginPath(); fn(); g.stroke(); };
const suave = (a, b, x) => { const t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); };

/* ---------- la escarcha ---------- */

export function ruido(x, y, sal) {
  const i = Math.floor(x), j = Math.floor(y), a = x - i, b = y - j, u = a * a * (3 - 2 * a), v = b * b * (3 - 2 * b);
  const h = (p, q) => hash(i + p, j + q, sal);
  return (h(0, 0) * (1 - u) + h(1, 0) * u) * (1 - v) + (h(0, 1) * (1 - u) + h(1, 1) * u) * v;
}
// el grueso, sin la acumulación: manchas grandes, sus bordes y el grano
const grueso = (x, y, sal) => 0.5 * ruido(x * 0.62, y * 0.62, sal) + 0.24 * ruido(x * 1.9, y * 1.9, sal + 1) + 0.16 * ruido(x * 5.3, y * 5.3, sal + 2) + 0.1 * ruido(x * 14, y * 14, sal + 3);

const hechas = new Map();

// Un pedazo de escarcha de w × h casillas, como lienzo. campo(u, v): cuánto se suma en ese punto
// (u, v en casillas desde la esquina del pedazo). (X, Y): dónde está en el mapa, para que case
// con el de al lado.
export function escarcha(clave, w, h, X, Y, sal, campo, fuerza = 1) {
  if (hechas.has(clave)) return hechas.get(clave);
  const P = 80, W = Math.round(w * P), H = Math.round(h * P), c = document.createElement('canvas');
  c.width = W; c.height = H;
  const g = c.getContext('2d'), img = g.createImageData(W, H), d = img.data;
  const alto = (i, j) => { const u = i / P, v = j / P; return grueso(X + u, Y + v, sal) + campo(u, v); };
  let fila = [];
  for (let i = -1; i < W; i++) fila.push(alto(i, -1));
  for (let j = 0; j < H; j++) {
    const esta = [alto(-1, j)];
    for (let i = 0; i < W; i++) {
      const f = alto(i, j);
      esta.push(f);
      const k = suave(0.47, 0.68, f), n = (j * W + i) * 4;
      if (k <= 0) continue;
      const sale = (f - fila[i]) * 9 * (0.35 + 0.65 * k);              // contra el punto de arriba a la izquierda, de donde viene la luz
      const l = Math.max(0, Math.min(1, 0.5 + 0.22 * k - sale));
      const chispa = hash(Math.round(X * P) + i, Math.round(Y * P) + j, sal + 9) > 0.994 ? 30 : 0;
      d[n] = 128 + 104 * l + chispa; d[n + 1] = 166 + 76 * l + chispa; d[n + 2] = 192 + 58 * l + chispa;
      d[n + 3] = 255 * Math.min(0.94, (0.16 + 0.8 * k) * k * fuerza + 0.05);
    }
    fila = esta;
  }
  g.putImageData(img, 0, 0);
  hechas.set(clave, c);
  return c;
}

const SOLIDO = 'üÉÁ[';
// Cuánta se junta en un punto: contra lo sólido, y más en los rincones. Por el medio, gastada, y al
// borde de un hueco la barre el aire que sube. Va por la distancia a la casilla sólida más
// cercana, así no salta de una casilla a la otra.
function junta(s, x, y) {
  const cerca = [], hoyos = [];
  for (let b = -1; b <= 1; b++) for (let a = -1; a <= 1; a++) {
    const c = letra(s, x + a, y + b);
    if (c !== ' ' && SOLIDO.includes(c)) cerca.push([a, b]);
    else if (c === 'ú') hoyos.push([a, b]);
  }
  const lejos = (lista, u, v) => { let d = 9; for (const [a, b] of lista) d = Math.min(d, Math.hypot(Math.max(a - u, 0, u - a - 1), Math.max(b - v, 0, v - b - 1))); return d; };
  return (u, v) => -0.06 + 0.27 * (1 - suave(0, 0.62, lejos(cerca, u, v))) - 0.16 * (1 - suave(0, 0.4, lejos(hoyos, u, v)));
}

function enCasilla(g, px, py, x, y, fn) {
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();
  g.translate(px - x * T, py - y * T);
  fn(x * T, y * T);
  g.restore();
}

/* ---------- el piso ---------- */

// Las bahías de carga: un marco con las esquinas marcadas y su número, del mismo naranja
// gastado en toda la cubierta. [x0, y0, x1, y1, número] en casillas.
const BAHIAS = [[6, 15, 10, 19, '31'], [11, 18, 15, 22, '32'], [15, 13, 19, 17, '33'], [18, 18, 22, 22, '34'], [12, 2, 14, 5, '21'], [17, 2, 20, 6, '22'], [23, 3, 26, 7, '23'], [31, 9, 34, 13, '24']];

function chapa(g, X, Y, x, y) {
  const fj = Math.floor(y / 2), corre = (fj % 2) * 1, col = Math.floor((x + corre) / 2);
  cara(g, 0, 0, 'pizarra', 0.35 + (hash(col, fj, 601) - 0.5) * 0.7, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
  g.lineCap = 'round';                                                 // el labrado, en rombos
  for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) {
    const cx = X + 5 + i * 10, cy = Y + 5 + j * 10, a = (i + j) % 2 ? 0.7 : -0.7, c = Math.cos(a) * 2.4, n = Math.sin(a) * 2.4;
    trazo(g, 'rgba(6,9,15,.34)', 1.1, () => { g.moveTo(cx - c + 0.5, cy - n + 0.9); g.lineTo(cx + c + 0.5, cy + n + 0.9); });
    trazo(g, 'rgba(176,204,228,.13)', 1.1, () => { g.moveTo(cx - c, cy - n); g.lineTo(cx + c, cy + n); });
  }
  g.lineCap = 'butt';
  if ((x + corre) % 2 === 0) { plano(g, 0, 0, 'rgba(4,6,11,.62)', caja(X, Y, X + 1.4, Y + T)); plano(g, 0, 0, 'rgba(176,204,228,.13)', caja(X + 1.4, Y, X + 2.1, Y + T)); }
  if (y % 2 === 0) { plano(g, 0, 0, 'rgba(4,6,11,.62)', caja(X, Y, X + T, Y + 1.4)); plano(g, 0, 0, 'rgba(176,204,228,.13)', caja(X, Y + 1.4, X + T, Y + 2.1)); }
}

function bahias(g, X, Y) {
  for (const [bx0, by0, bx1, by1, n] of BAHIAS) {
    const [a, b, c, d] = [bx0 * T + 5, by0 * T + 5, bx1 * T - 5, by1 * T - 5];
    if (X > c + 4 || X + T < a - 4 || Y > d + 4 || Y + T < b - 4) continue;
    g.strokeStyle = 'rgba(214,128,70,.3)'; g.lineWidth = 1.8; g.strokeRect(a, b, c - a, d - b);
    g.fillStyle = 'rgba(222,134,72,.62)';
    for (const [cx, cy, sx, sy] of [[a, b, 1, 1], [c, b, -1, 1], [a, d, 1, -1], [c, d, -1, -1]]) {
      g.fillRect(Math.min(cx, cx + 17 * sx), Math.min(cy, cy + 3.4 * sy), 17, 3.4); g.fillRect(Math.min(cx, cx + 3.4 * sx), Math.min(cy, cy + 17 * sy), 3.4, 17);
    }
    g.fillStyle = 'rgba(222,134,72,.34)'; g.font = `700 ${Math.min(62, (c - a) * 0.62)}px "Liberation Sans", Arial, sans-serif`; g.textAlign = 'center'; g.textBaseline = 'middle';
    g.fillText(n, (a + c) / 2, (b + d) / 2 + 3);
  }
}

function sombra(g, X, Y, x, y, s, es, k) {
  for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
    if (!es(letra(s, x + dx, y + dy))) continue;
    const cx = X + T / 2 + dx * T / 2, cy = Y + T / 2 + dy * T / 2, gr = g.createLinearGradient(cx, cy, cx - dx * 17, cy - dy * 17);
    gr.addColorStop(0, `rgba(5,8,15,${k})`); gr.addColorStop(1, 'rgba(5,8,15,0)');
    g.fillStyle = gr; g.fillRect(X, Y, T, T);
  }
}

// Lo que queda de la escarcha cuando se derrite: la chapa mojada, más oscura, con el filo de luz del
// lado de donde viene.
function charco(x, y, campo) {
  const P = 80, c = document.createElement('canvas');
  c.width = c.height = P;
  const g = c.getContext('2d'), img = g.createImageData(P, P), d = img.data;
  const alto = (i, j) => suave(0.56, 0.62, 0.62 * ruido((x + i / P) * 0.62, (y + j / P) * 0.62, 610) + 0.3 * ruido((x + i / P) * 1.9, (y + j / P) * 1.9, 611) + campo(i / P, j / P));
  for (let j = 0; j < P; j++) for (let i = 0; i < P; i++) {
    const k = alto(i, j), n = (j * P + i) * 4;
    if (k <= 0) continue;
    const filo = Math.max(0, k - alto(i - 2, j - 2)) + 0.5 * Math.max(0, k - alto(i + 2, j + 2)), brillo = 0.5 * ruido((x + i / P) * 1.3 + (y + j / P) * 0.5, (y + j / P) * 3.1, 655) ** 3;
    d[n] = 14 + 190 * (filo + brillo * 0.5); d[n + 1] = 18 + 176 * (filo + brillo * 0.5); d[n + 2] = 24 + 158 * (filo + brillo * 0.5);
    d[n + 3] = 255 * Math.min(0.8, k * 0.42 + filo * 0.5);
  }
  g.putImageData(img, 0, 0);
  return c;
}

const ponerEscarcha = (g, X, Y, x, y, s, extra = 0, fuerza = 1) => {
  const campo = junta(s, x, y);
  if (s.tibia) { g.drawImage(charco(x, y, campo), X, Y, T, T); return; }
  g.drawImage(escarcha(`piso ${x} ${y} ${letra(s, x, y)}`, 1, 1, x, y, 610, (u, v) => campo(u, v) + extra, fuerza), X, Y, T, T);
};

function piso(g, px, py, x, y, s, ch) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    chapa(g, X, Y, x, y);
    bahias(g, X, Y);
    for (let i = 0; i < 2; i++) {                                      // raspones de lo que se arrastró
      if (hash(x + i * 7, y, 602) > 0.34) continue;
      const cx = X + hash(x, y + i, 603) * T, cy = Y + hash(y, x + i, 604) * T, a = (hash(i, x, 605) - 0.5) * 1.1;
      trazo(g, 'rgba(188,212,232,.16)', 0.8, () => { g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * 22, cy + Math.sin(a) * 22); });
    }
    sombra(g, X, Y, x, y, s, c => 'üÉÁ['.includes(c) && c !== ' ', 0.5);
    ponerEscarcha(g, X, Y, x, y, s, ch === 'É' ? 0.12 : 0);
    for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {       // al borde de un hueco la chapa quedó vencida y sin pintura
      if (letra(s, x + dx, y + dy) !== 'ú') continue;
      const cx = X + T / 2 + dx * T / 2, cy = Y + T / 2 + dy * T / 2, gr = g.createLinearGradient(cx, cy, cx - dx * 9, cy - dy * 9);
      gr.addColorStop(0, 'rgba(8,11,18,.74)'); gr.addColorStop(1, 'rgba(8,11,18,0)');
      g.fillStyle = gr; g.fillRect(X, Y, T, T);
    }
  });
}

// Lo que se ve por un hueco: el entrepiso, a oscuras. Vigas, un caño y el frío que sube.
function hueco(g, px, py, x, y, s) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    plano(g, 0, 0, '#05070c', caja(X, Y, X + T, Y + T));
    for (let k = Math.floor(X / 52) - 1; k * 52 < X + T; k++) {        // las vigas, de lado a lado
      const a = k * 52 + 14;
      plano(g, 0, 0, '#0c1119', caja(a, Y, a + 13, Y + T)); plano(g, 0, 0, '#141b27', caja(a, Y, a + 2, Y + T)); plano(g, 0, 0, '#04060a', caja(a + 13, Y, a + 17, Y + T));
    }
    for (let k = Math.floor(Y / 96) - 1; k * 96 < Y + T; k++) {        // los caños, por debajo
      const b = k * 96 + 30;
      plano(g, 0, 0, '#101722', caja(X, b, X + T, b + 7)); plano(g, 0, 0, '#1c2636', caja(X, b + 1.4, X + T, b + 2.8));
    }
    const gr = g.createRadialGradient(X + 20, Y + 20, 2, X + 20, Y + 20, 30);
    gr.addColorStop(0, 'rgba(66,120,158,.1)'); gr.addColorStop(1, 'rgba(66,120,158,0)');
    g.fillStyle = gr; g.fillRect(X, Y, T, T);
    sombra(g, X, Y, x, y, s, c => c !== 'ú', 0.7);
  });
}

// La plancha que aguanta: una pasarela de rejilla con sus barandas al ras, limpia de hielo
// porque el aire le pasa por abajo.
function plancha(g, px, py, x, y, s) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    chapa(g, X, Y, x, y);
    plano(g, 0, 0, '#0a0e16', caja(X, Y + 5, X + T, Y + 35));
    for (let i = 0; i < 8; i++) { plano(g, 0, 0, papel('bruma', -0.9), caja(X + i * 5, Y + 5, X + i * 5 + 2.5, Y + 35)); plano(g, 0, 0, 'rgba(214,232,244,.24)', caja(X + i * 5, Y + 5, X + i * 5 + 0.7, Y + 35)); }
    for (const b of [13.5, 24.5]) { plano(g, 0, 0, papel('bruma', -1.7), caja(X, Y + b, X + T, Y + b + 2.2)); plano(g, 0, 0, 'rgba(214,232,244,.2)', caja(X, Y + b, X + T, Y + b + 0.6)); }
    for (const b of [1.6, 34.4]) { cara(g, 0, 0, 'bruma', 0.2, caja(X, Y + b, X + T, Y + b + 4), { dif: 0, filo: 0 }); plano(g, 0, 0, 'rgba(240,250,255,.5)', caja(X, Y + b, X + T, Y + b + 0.8)); plano(g, 0, 0, 'rgba(5,8,15,.6)', caja(X, Y + b + 4, X + T, Y + b + 5)); }
    ponerEscarcha(g, X, Y, x, y, s, -0.1, 0.8);
  });
}

// Los mamparos vistos de arriba: el canto oscuro, y la escarcha que se asoma hacia adentro.
function mamparo(g, px, py, x, y, s) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    cara(g, 0, 0, 'grafito', 0.7, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
    plano(g, 0, 0, 'rgba(176,204,228,.05)', caja(X, Y + 13, X + T, Y + 14)); plano(g, 0, 0, 'rgba(176,204,228,.05)', caja(X, Y + 26, X + T, Y + 27));
    if ((x + y) % 2) plano(g, 0, 0, 'rgba(0,0,0,.35)', caja(X, Y, X + 1, Y + T));
    const da = (dx, dy) => { const c = letra(s, x + dx, y + dy); return c !== ' ' && c !== 'ü' && c !== 'Á'; };
    const lados = [[0, -1], [1, 0], [0, 1], [-1, 0]].filter(([a, b]) => da(a, b));
    for (const [a, b] of lados) plano(g, 0, 0, papel('pizarra', 1.6), a ? caja(X + (a > 0 ? 34 : 0), Y, X + (a > 0 ? T : 6), Y + T) : caja(X, Y + (b > 0 ? 34 : 0), X + T, Y + (b > 0 ? T : 6)));
    if (!s.tibia) g.drawImage(escarcha(`techo ${x} ${y}`, 1, 1, x, y, 640, (u, v) => { let k = -0.04; for (const [a, b] of lados) k += 0.24 * (1 - suave(0, 0.7, (a < 0 ? u : a > 0 ? 1 - u : 0) + (b < 0 ? v : b > 0 ? 1 - v : 0))); return k; }, 0.9), X, Y, T, T);
  });
}

function compuerta(g, px, py, x, y, s) {
  cara(g, px, py, 'grafito', 1.2, caja(0, 0, T, T), { dif: 0, filo: 0 });
  plano(g, px, py, papel('pizarra', 0.6), caja(6, letra(s, x, y - 1) === 'Á' ? 0 : 4, 34, letra(s, x, y + 1) === 'Á' ? T : 36));
  plano(g, px, py, papel('ambar', 0.4), caja(18.8, letra(s, x, y - 1) === 'Á' ? 0 : 9, 21.2, letra(s, x, y + 1) === 'Á' ? T : 31));
  enCasilla(g, px, py, x, y, (X, Y) => ponerEscarcha(g, X, Y, x, y, s, -0.02, 0.8));
}

// El pie de una cuna: la plancha donde está atornillada, con hielo alrededor.
function pie(g, px, py, x, y, s) {
  piso(g, px, py, x, y, s, 'ñ');
  g.beginPath(); g.roundRect(px + 5, py + 5, T - 10, T - 10, 6); g.fillStyle = papel('grafito', 1.2); g.fill();
  g.strokeStyle = 'rgba(200,222,240,.24)'; g.lineWidth = 0.9; g.stroke();
}

export function pintarHelada(g, px, py, x, y, ch, s) {
  if (ch === 'ñ' || ch === 'É' || ch === 'Ó' || ch === 'Ñ' || ch === 'å' || (ch === '[' && s.tiles[0][0] === 'ü')) piso(g, px, py, x, y, s, ch);
  else if (ch === 'ú') hueco(g, px, py, x, y, s);
  else if (ch === 'Í') plancha(g, px, py, x, y, s);
  else if (ch === 'ü') mamparo(g, px, py, x, y, s);
  else if (ch === 'Á') compuerta(g, px, py, x, y, s);
  else if (ch === 'Ú' || ch === 'Ü') pie(g, px, py, x, y, s);
  else return false;
  return true;
}
