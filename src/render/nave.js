// Los papeles de la nave: la campaña Cimbel. Todo lo contrario del Borde: paneles
// lisos y claros, juntas finas, rejillas prolijas y una sola luz de color (cian). Los
// pinta renderMap (tiles.js) para las casillas del grupo «Nave» de terrain.js.
//
// El tono del piso dice la altura: el foso es gris medio, la repisa gris claro y las
// pasarelas casi blancas. Y el dibujo dice si las botas agarran: panel liso, no; rejilla
// (o el piso punteado del pasillo), sí.

import { T, cara, plano, papel, hash, stairDir } from './tiles.js';

const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];

// papel y tono de cada piso
const NIVEL = {
  n: ['bruma', -0.9], j: ['bruma', -0.9],
  m: ['bruma', 0.55], q: ['bruma', 0.55],
  k: ['perla', 0.25], y: ['perla', 0.25], u: ['perla', 0],
  f: ['bruma', 1.5], X: ['bruma', 1.5], F: ['bruma', 1.5]
};

const redondo = (g, x, y, w, h, r) => { g.beginPath(); g.roundRect(x, y, w, h, r); };

// Un panel liso: la base, la junta con los vecinos y un rebaje muy leve.
function panel(g, px, py, x, y, nombre, t) {
  const n = (hash(x, y, 5) - 0.5) * 0.16;
  cara(g, px, py, nombre, t + n, caja(0, 0, T, T), { dif: 0.3, filo: 0 });
  plano(g, px, py, 'rgba(255,255,255,.34)', caja(0, 0, T, 0.7));
  plano(g, px, py, 'rgba(255,255,255,.34)', caja(0, 0, 0.7, T));
  plano(g, px, py, 'rgba(24,36,54,.2)', caja(0, T - 0.7, T, T));
  plano(g, px, py, 'rgba(24,36,54,.2)', caja(T - 0.7, 0, T, T));
  redondo(g, px + 3.2, py + 3.2, T - 6.4, T - 6.4, 2.6);
  g.strokeStyle = 'rgba(24,36,54,.09)'; g.lineWidth = 0.7; g.stroke();
}

// Anclaje: el mismo panel del piso con una placa imantada embutida, de ranuras finas, y
// un filete de luz alrededor. Acá agarran las botas.
function anclaje(g, px, py, x, y, nombre, t) {
  panel(g, px, py, x, y, nombre, t);
  redondo(g, px + 6.5, py + 6.5, T - 13, T - 13, 4);
  g.fillStyle = papel(nombre, t - 0.55); g.fill();
  for (let i = 0; i < 5; i++) {
    const by = 11 + i * 4.3;
    plano(g, px, py, 'rgba(24,36,54,.34)', caja(11, by, T - 11, by + 1.2));
    plano(g, px, py, 'rgba(255,255,255,.3)', caja(11, by + 1.2, T - 11, by + 1.8));
  }
  redondo(g, px + 5.4, py + 5.4, T - 10.8, T - 10.8, 4.8);
  g.strokeStyle = 'rgba(63,198,221,.22)'; g.lineWidth = 3.4; g.stroke();
  g.strokeStyle = papel('cian', 0.5); g.lineWidth = 1.1; g.stroke();
  g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 0.4; g.stroke();
}

// Piso del pasillo: liso, con un punteado antideslizante y una guía de luz al costado.
function pasillo(g, px, py, x, y, nombre, t) {
  panel(g, px, py, x, y, nombre, t);
  g.fillStyle = 'rgba(24,36,54,.16)';
  for (let j = 0; j < 5; j++) for (let i = 0; i < 5; i++) {
    g.beginPath(); g.arc(px + 8 + i * 6, py + 8 + j * 6, 0.9, 0, 7); g.fill();
  }
}

// Umbral de la puerta de la sala: el riel de la hoja y dos testigos de luz.
function umbral(g, px, py, x, y, nombre, t) {
  panel(g, px, py, x, y, nombre, t);
  plano(g, px, py, papel('grafito', 0.4), caja(0, 15.5, T, 18));
  plano(g, px, py, papel('grafito', 0.4), caja(0, 22, T, 24.5));
  plano(g, px, py, 'rgba(255,255,255,.22)', caja(0, 18, T, 18.5));
  plano(g, px, py, papel('cian', 0.6), caja(3, 19.3, T - 3, 20.7));
  plano(g, px, py, papel('cian', 1.8), caja(3, 19.3, T - 3, 19.8));
}

// Retirada: el piso del pasillo con tres flechas de luz verde hacia afuera (el sur).
function retirada(g, px, py, x, y, nombre, t) {
  pasillo(g, px, py, x, y, nombre, t);
  for (let i = 0; i < 3; i++) {
    const cy = 8.5 + i * 9.5, a = 0.5 + i * 0.22;
    g.globalAlpha = a;
    plano(g, px, py, papel('menta', 0.4), [9, cy, 20, cy + 7, 31, cy, 31, cy + 4.2, 20, cy + 11.2, 9, cy + 4.2]);
    plano(g, px, py, papel('menta', 1.9), [9, cy, 20, cy + 7, 31, cy, 31, cy + 1, 20, cy + 8, 9, cy + 1]);
    g.globalAlpha = 1;
  }
}

// Escalera: cuatro peldaños claros con su tira antideslizante, hacia la casilla más alta.
function escalera(g, px, py, x, y, s, H) {
  const [dx, dy] = stairDir(s, x, y, H);
  for (let i = 0; i < 4; i++) {
    const a = dx > 0 || dy > 0 ? i * 10 : 30 - i * 10;       // i = 0 es el peldaño más bajo
    cara(g, px, py, 'perla', -0.9 + i * 0.4, dx ? caja(a, 0, a + 10, T) : caja(0, a, T, a + 10), { filo: 0.5, dif: 0.2 });
    const e = dx > 0 || dy > 0 ? a : a + 8.2;                // el canto que mira hacia abajo
    plano(g, px, py, papel('grafito', 1.2), dx ? caja(e, 3, e + 1.8, T - 3) : caja(3, e, T - 3, e + 1.8));
    const l = dx > 0 || dy > 0 ? a + 8.9 : a + 0.3;
    plano(g, px, py, 'rgba(255,255,255,.5)', dx ? caja(l, 0, l + 0.8, T) : caja(0, l, T, l + 0.8));
  }
}

// La tapa de un mamparo: el casco cortado, como en un plano. Relleno de grafito, y donde
// da a la sala, la piel blanca del mamparo vista de canto.
function mamparo(g, px, py, x, y, s) {
  const n = (hash(x, y, 7) - 0.5) * 0.3;
  cara(g, px, py, 'grafito', 2.2 + n, caja(0, 0, T, T), { dif: 0.3, filo: 0 });
  plano(g, px, py, 'rgba(255,255,255,.06)', caja(0, 0, T, 0.6));
  plano(g, px, py, 'rgba(255,255,255,.06)', caja(0, 0, 0.6, T));
  plano(g, px, py, 'rgba(0,0,0,.2)', caja(0, T - 0.6, T, T));
  plano(g, px, py, 'rgba(0,0,0,.2)', caja(T - 0.6, 0, T, T));
  const sala = (dx, dy) => { const yy = y + dy, xx = x + dx; return yy >= 0 && yy < s.h && xx >= 0 && xx < s.w && !'HBbVv'.includes(s.tiles[yy][xx]); };
  const G = 4.5;                                              // grosor de la piel
  const piel = (pts) => { plano(g, px, py, papel('perla', 0.6), pts); };
  if (sala(0, -1)) { piel(caja(0, 0, T, G)); plano(g, px, py, 'rgba(24,36,54,.3)', caja(0, G, T, G + 0.7)); }
  if (sala(0, 1)) { piel(caja(0, T - G, T, T)); plano(g, px, py, 'rgba(24,36,54,.3)', caja(0, T - G - 0.7, T, T - G)); }
  if (sala(-1, 0)) { piel(caja(0, 0, G, T)); plano(g, px, py, 'rgba(24,36,54,.3)', caja(G, 0, G + 0.7, T)); }
  if (sala(1, 0)) { piel(caja(T - G, 0, T, T)); plano(g, px, py, 'rgba(24,36,54,.3)', caja(T - G - 0.7, 0, T - G, T)); }
  for (const [dx, dy] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) {    // la piel dobla en las esquinas de la sala
    if (!sala(dx, dy) || sala(dx, 0) || sala(0, dy)) continue;
    piel(caja(dx < 0 ? 0 : T - G, dy < 0 ? 0 : T - G, dx < 0 ? G : T, dy < 0 ? G : T));
  }
  if (hash(x, y, 8) < 0.16) {                                  // alguna tapa de registro
    redondo(g, px + 12, py + 12, T - 24, T - 24, 2);
    g.fillStyle = papel('grafito', 1.4 + n); g.fill();
    g.strokeStyle = 'rgba(255,255,255,.1)'; g.lineWidth = 0.6; g.stroke();
  }
}

// Un bloque de maquinaria: caja de grafito con rejas de ventilación y una barra de luz.
function maquina(g, px, py, x, y) {
  cara(g, px, py, 'grafito', 1.3, caja(0, 0, T, T), { dif: 0.5, filo: 0.6 });
  redondo(g, px + 4, py + 4, T - 8, T - 8, 3);
  g.fillStyle = papel('grafito', 0.3); g.fill();
  g.strokeStyle = 'rgba(255,255,255,.1)'; g.lineWidth = 0.6; g.stroke();
  const vertical = hash(x, y, 9) < 0.5;
  for (let i = 0; i < 4; i++) {
    const a = 9 + i * 4.4;
    plano(g, px, py, papel('grafito', -1.6), vertical ? caja(a, 8, a + 2.2, 24) : caja(8, a, 24, a + 2.2));
    plano(g, px, py, 'rgba(255,255,255,.1)', vertical ? caja(a + 2.2, 8, a + 2.8, 24) : caja(8, a + 2.2, 24, a + 2.8));
  }
  plano(g, px, py, papel('cian', 0.2), caja(8, 28.5, 32, 31));
  plano(g, px, py, papel('cian', 1.8), caja(8, 28.5, 32, 29.3));
}

// Una abertura: el casco rasgado y, detrás, el vacío. Las esquirlas salen de los bordes
// que dan a otro mamparo.
function abertura(g, px, py, x, y, s) {
  plano(g, px, py, '#04060b', caja(0, 0, T, T));
  for (let i = 0; i < 7; i++) {                                // estrellas
    const sx = 3 + hash(x * 7 + i, y, 31) * 34, sy = 3 + hash(x, y * 7 + i, 32) * 34, r = 0.35 + hash(i, x + y, 33) * 0.55;
    g.fillStyle = `rgba(255,255,255,${0.5 + hash(i, x, 34) * 0.5})`;
    g.beginPath(); g.arc(px + sx, py + sy, r, 0, 7); g.fill();
  }
  const muro = (dx, dy) => { const yy = y + dy, xx = x + dx; return yy >= 0 && yy < s.h && xx >= 0 && xx < s.w && 'HBb'.includes(s.tiles[yy][xx]); };
  // cada borde: [dx, dy, origen, a lo largo, hacia adentro]
  const bordes = [[0, -1, [0, 0], [1, 0], [0, 1]], [0, 1, [0, T], [1, 0], [0, -1]], [-1, 0, [0, 0], [0, 1], [1, 0]], [1, 0, [T, 0], [0, 1], [-1, 0]]];
  for (const [dx, dy, o, u, v] of bordes) {
    if (!muro(dx, dy)) continue;
    let a = 0, i = 0;
    while (a < T) {
      const w = Math.min(T - a, 5 + hash(x * 5 + i, y * 3 + dx, 41 + dy) * 7), d = 4 + hash(x + i, y * 5 + dy, 43 + dx) * 9;
      const p = (al, ad) => [o[0] + u[0] * al + v[0] * ad, o[1] + u[1] * al + v[1] * ad];
      const m = a + w * (0.25 + hash(i, x - y, 45) * 0.5);
      cara(g, px, py, i % 2 ? 'bruma' : 'perla', -1.6 - hash(i, x, 47) * 1.2, [...p(a, 0), ...p(a + w, 0), ...p(m, d)], { dif: 0.5, filo: 0.9 });
      a += w; i++;
    }
  }
  const brillo = g.createRadialGradient(px + T / 2, py + T / 2, 4, px + T / 2, py + T / 2, 30);
  brillo.addColorStop(0, 'rgba(255,60,40,0)'); brillo.addColorStop(1, 'rgba(255,60,40,.3)');
  plano(g, px, py, brillo, caja(0, 0, T, T));
}

// Abertura sellada: una plancha de emergencia soldada, con el cordón todavía caliente.
function sellada(g, px, py, x, y) {
  cara(g, px, py, 'bruma', -0.4, caja(0, 0, T, T), { dif: 0.4, filo: 0 });
  redondo(g, px + 3, py + 3, T - 6, T - 6, 2);
  g.fillStyle = papel('bruma', 0.6); g.fill();
  g.strokeStyle = papel('ambar', 0.4); g.lineWidth = 2.2; g.stroke();
  g.strokeStyle = papel('ambar', 2); g.lineWidth = 0.8; g.setLineDash([2.2, 1.6]); g.stroke(); g.setLineDash([]);
  g.strokeStyle = 'rgba(24,36,54,.3)'; g.lineWidth = 1.2;
  g.beginPath(); g.moveTo(px + 9, py + 9); g.lineTo(px + T - 9, py + T - 9); g.moveTo(px + T - 9, py + 9); g.lineTo(px + 9, py + T - 9); g.stroke();
  for (const [bx, by] of [[8, 8], [T - 8, 8], [8, T - 8], [T - 8, T - 8]]) {
    g.fillStyle = papel('grafito', 1.5); g.beginPath(); g.arc(px + bx, py + by, 1.5, 0, 7); g.fill();
    g.fillStyle = 'rgba(255,255,255,.35)'; g.beginPath(); g.arc(px + bx - 0.4, py + by - 0.4, 0.6, 0, 7); g.fill();
  }
}

// Lo que deja una abertura en las casillas de alrededor: hollín, los zarpazos del enjambre
// y esquirlas. Queda aunque después se la selle.
function chamusco(g, px, py, x, y, s) {
  const rota = (dx, dy) => { const yy = y + dy, xx = x + dx; return yy >= 0 && yy < s.h && xx >= 0 && xx < s.w && 'Bb'.includes(s.tiles[yy][xx]); };
  const lados = [[0, -1], [1, 0], [0, 1], [-1, 0]].filter(d => rota(d[0], d[1]));
  const puntas = [[-1, -1], [1, -1], [1, 1], [-1, 1]].filter(d => rota(d[0], d[1]));
  if (!lados.length && !puntas.length) return;
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();
  const hollin = (cx, cy, r, a) => {
    const gr = g.createRadialGradient(px + cx, py + cy, 1, px + cx, py + cy, r);
    gr.addColorStop(0, `rgba(22,18,16,${a})`); gr.addColorStop(0.55, `rgba(22,18,16,${a * 0.45})`); gr.addColorStop(1, 'rgba(22,18,16,0)');
    g.fillStyle = gr; g.fillRect(px, py, T, T);
  };
  for (const [dx, dy] of puntas) hollin(20 + dx * 20, 20 + dy * 20, 15, 0.3);
  for (const [dx, dy] of lados) {
    const ex = 20 + dx * 20, ey = 20 + dy * 20;              // el medio del borde que da a la abertura
    hollin(ex, ey, 34, 0.5);
    const ux = -dx, uy = -dy, vx = -dy, vy = dx;             // hacia adentro, y a lo largo del borde
    // un zarpazo: tres surcos parejos, al sesgo, con el filo de abajo en luz
    const lado = hash(x, y, 51) < 0.5 ? 1 : -1, o0 = lado * (5 + hash(x, y, 52) * 3);
    for (let i = 0; i < 3; i++) {
      const o = o0 + lado * i * 4.2, l0 = 5 + i * 1.3, l1 = 22 + hash(i, x + y, 53) * 5 - i * 1.5;
      const p = (l, k) => [px + ex + vx * (o + lado * l * 0.34 + k) + ux * l, py + ey + vy * (o + lado * l * 0.34 + k) + uy * l];
      const surco = (k, color, ancho) => {
        g.strokeStyle = color; g.lineWidth = ancho; g.lineCap = 'round';
        g.beginPath(); g.moveTo(...p(l0, k)); g.quadraticCurveTo(...p((l0 + l1) / 2, k + lado * 1.6), ...p(l1, k)); g.stroke();
      };
      surco(0.9, 'rgba(255,255,255,.5)', 0.8);
      surco(0, 'rgba(14,17,24,.8)', 1.9 - i * 0.2);
    }
    // el borde mismo, mellado
    let a = 0, i = 0;
    while (a < T) {
      const w = Math.min(T - a, 5 + hash(x * 5 + i, y * 3 + dx, 55 + dy) * 7), d = 1.2 + hash(x + i, y * 5 + dy, 56 + dx) * 2.6;
      const o0b = a - 20, o1b = a + w - 20, om = (o0b + o1b) / 2;
      plano(g, px, py, papel('grafito', i % 2 ? 0.8 : -0.4), [ex + vx * o0b, ey + vy * o0b, ex + vx * o1b, ey + vy * o1b, ex + vx * om + ux * d, ey + vy * om + uy * d]);
      a += w; i++;
    }
  }
  g.restore();
}

/* ---------- la sala de relevo ---------- */

// Hacia dónde queda la sala desde una casilla del casco: el primer lado que no es casco.
function haciaLaSala(s, x, y) {
  const casco = (dx, dy) => { const yy = y + dy, xx = x + dx; return yy < 0 || yy >= s.h || xx < 0 || xx >= s.w || 'HBbVv'.includes(s.tiles[yy][xx]); };
  return [[0, 1], [0, -1], [1, 0], [-1, 0]].find(([dx, dy]) => !casco(dx, dy)) || [0, 1];
}

// Un conducto de aire, sobre la tapa del mamparo: el lomo del caño que viene del interior
// de la nave y entra en la sala. La boca, con sus lamas, va en la cara del mamparo (ver
// muros.js). Soldado, lleva el cordón de la soldadura donde antes estaba el testigo.
function conducto(g, px, py, x, y, s, soldado) {
  mamparo(g, px, py, x, y, s);
  const [dx, dy] = haciaLaSala(s, x, y);
  g.save();
  g.translate(px + T / 2, py + T / 2);
  g.rotate(Math.atan2(dy, dx) - Math.PI / 2);                 // en el dibujo, la sala queda abajo
  const m = T / 2, a = 11;                                     // a: medio ancho del caño
  const lomo = g.createLinearGradient(-a, 0, a, 0);
  lomo.addColorStop(0, papel('bruma', -1.8)); lomo.addColorStop(0.36, papel('perla', 0.2)); lomo.addColorStop(1, papel('bruma', -1.4));
  g.fillStyle = lomo; g.fillRect(-a, -m, 2 * a, T);
  g.fillStyle = 'rgba(24,36,54,.34)'; g.fillRect(-a - 0.8, -m, 0.8, T); g.fillRect(a, -m, 0.8, T);
  for (let i = 0; i < 4; i++) {                                // los aros
    const c = -m + 5 + i * 9;
    g.fillStyle = 'rgba(24,36,54,.3)'; g.fillRect(-a, c, 2 * a, 1.4);
    g.fillStyle = 'rgba(255,255,255,.4)'; g.fillRect(-a, c + 1.4, 2 * a, 0.6);
  }
  g.fillStyle = papel('grafito', 0.8); g.fillRect(-a - 2.5, m - 7, 2 * a + 5, 7);     // el collar con que entra en el mamparo
  g.fillStyle = 'rgba(255,255,255,.16)'; g.fillRect(-a - 2.5, m - 7, 2 * a + 5, 0.7);
  if (soldado) {
    g.fillStyle = papel('ambar', 0.4); g.fillRect(-a - 1, m - 4.6, 2 * a + 2, 2.4);
    g.fillStyle = papel('ambar', 2);
    for (let i = 0; i < 6; i++) g.fillRect(-a + 0.5 + i * 3.8, m - 3.9, 2.2, 0.9);
  } else {
    g.fillStyle = 'rgba(236,160,60,.3)'; g.fillRect(-6.5, m - 5.4, 13, 3.6);
    g.fillStyle = papel('ambar', 1); g.fillRect(-5, m - 4.3, 10, 1.4);              // el testigo: abierto
  }
  g.restore();
}

// El registro del piso. G: la tapa de rejilla en su marco, con las bandas de aviso. Z: una
// plancha soldada encima. O: lo que queda cuando revienta, el fondo de la cubierta de
// abajo (la casilla va hundida: ver terrain.js).
function registro(g, px, py, x, y, ch) {
  if (ch === 'O') {
    const hondo = g.createRadialGradient(px + T / 2, py + T / 2, 3, px + T / 2, py + T / 2, 30);
    hondo.addColorStop(0, '#05070b'); hondo.addColorStop(1, '#161b25');
    plano(g, px, py, hondo, caja(0, 0, T, T));
    plano(g, px, py, papel('grafito', -0.4), caja(0, 15, T, 19));            // un larguero de la cubierta de abajo
    plano(g, px, py, 'rgba(255,255,255,.08)', caja(0, 15, T, 15.7));
    plano(g, px, py, papel('grafito', -0.8), caja(24, 0, 27.5, T));
    for (let i = 0; i < 5; i++) {                                              // pedazos de la tapa, caídos
      const cx = 6 + hash(x + i, y, 61) * 28, cy = 6 + hash(x, y + i, 62) * 28, r = 2.2 + hash(i, x + y, 63) * 3, giro = hash(i, x, 64) * 6.3;
      const p = k => [cx + Math.cos(giro + k) * r, cy + Math.sin(giro + k) * r * 0.7];
      plano(g, px, py, papel(i % 2 ? 'grafito' : 'bruma', i % 2 ? 1.2 : -1.8), [...p(0), ...p(1.7), ...p(3.4), ...p(4.9)]);
    }
    return;
  }
  panel(g, px, py, x, y, 'bruma', -0.9);
  redondo(g, px + 3.5, py + 3.5, T - 7, T - 7, 2.5);                           // el marco
  g.fillStyle = papel('grafito', 0.9); g.fill();
  g.save();
  redondo(g, px + 3.5, py + 3.5, T - 7, T - 7, 2.5); g.clip();
  g.fillStyle = papel('ambar', 0.1);
  for (let i = -T; i < T * 2; i += 8) {                                        // bandas de aviso, al sesgo
    g.beginPath(); g.moveTo(px + i, py); g.lineTo(px + i + 4, py); g.lineTo(px + i + 4 - T, py + T); g.lineTo(px + i - T, py + T); g.fill();
  }
  g.restore();
  redondo(g, px + 7.5, py + 7.5, T - 15, T - 15, 1.6);
  g.fillStyle = papel('grafito', 1.6); g.fill();
  g.strokeStyle = 'rgba(255,255,255,.14)'; g.lineWidth = 0.6; g.stroke();
  if (ch === 'G') {                                                            // la rejilla: abajo está oscuro
    for (let i = 0; i < 5; i++) {
      const by = 10.4 + i * 4.2;
      plano(g, px, py, '#090c12', caja(10.5, by, T - 10.5, by + 2.3));
      plano(g, px, py, 'rgba(255,255,255,.2)', caja(10.5, by + 2.3, T - 10.5, by + 2.9));
    }
    plano(g, px, py, papel('grafito', 1.6), caja(19, 9.5, 21, T - 9.5));
    return;
  }
  redondo(g, px + 5.5, py + 5.5, T - 11, T - 11, 2);                           // soldado: la plancha encima
  g.fillStyle = papel('bruma', 0.5); g.fill();
  g.strokeStyle = papel('ambar', 0.4); g.lineWidth = 2.2; g.stroke();
  g.strokeStyle = papel('ambar', 2); g.lineWidth = 0.8; g.setLineDash([2.2, 1.6]); g.stroke(); g.setLineDash([]);
  g.strokeStyle = 'rgba(24,36,54,.3)'; g.lineWidth = 1.2;
  g.beginPath(); g.moveTo(px + 11, py + 11); g.lineTo(px + T - 11, py + T - 11); g.moveTo(px + T - 11, py + 11); g.lineTo(px + 11, py + T - 11); g.stroke();
  for (const [bx, by] of [[10, 10], [T - 10, 10], [10, T - 10], [T - 10, T - 10]]) {
    g.fillStyle = papel('grafito', 1.5); g.beginPath(); g.arc(px + bx, py + by, 1.4, 0, 7); g.fill();
  }
}

// El zócalo de una cápsula blindada: grafito, con un aro de luz fría. La cápsula va de
// bulto encima (ver tablero.gd).
function zocaloCapsula(g, px, py) {
  cara(g, px, py, 'grafito', 1.3, caja(0, 0, T, T), { dif: 0.4, filo: 0.5 });
  redondo(g, px + 6, py + 3.5, T - 12, T - 7, 9);
  g.fillStyle = papel('grafito', 0.3); g.fill();
  g.strokeStyle = 'rgba(63,198,221,.24)'; g.lineWidth = 3.2; g.stroke();
  g.strokeStyle = papel('cian', 0.4); g.lineWidth = 1; g.stroke();
}

// El muelle de una cápsula en deshielo: el panel de la repisa con la placa donde calza la
// cápsula y un aro tibio alrededor.
function muelle(g, px, py, x, y, nombre, t) {
  panel(g, px, py, x, y, nombre, t);
  redondo(g, px + 6, py + 3.5, T - 12, T - 7, 9);
  g.fillStyle = papel(nombre, t - 0.6); g.fill();
  g.strokeStyle = 'rgba(236,160,60,.26)'; g.lineWidth = 3.6; g.stroke();
  g.strokeStyle = papel('ambar', 0.9); g.lineWidth = 1.1; g.stroke();
  for (let i = 0; i < 4; i++) {
    const by = 12.4 + i * 4.4;
    plano(g, px, py, 'rgba(24,36,54,.3)', caja(13, by, T - 13, by + 1.2));
    plano(g, px, py, 'rgba(255,255,255,.3)', caja(13, by + 1.2, T - 13, by + 1.8));
  }
}

// Pinta una casilla de la nave. Devuelve false si la letra no es de la nave.
export function pintarNave(g, px, py, x, y, ch, s, H) {
  const nivel = NIVEL[ch];
  if (ch === 'n' || ch === 'm' || ch === 'k') panel(g, px, py, x, y, ...nivel);
  else if (ch === 'j' || ch === 'q' || ch === 'y') anclaje(g, px, py, x, y, ...nivel);
  else if (ch === 'f') pasillo(g, px, py, x, y, ...nivel);
  else if (ch === 'X') umbral(g, px, py, x, y, ...nivel);
  else if (ch === 'F') retirada(g, px, py, x, y, ...nivel);
  else if (ch === 'u') escalera(g, px, py, x, y, s, H);
  else if (ch === 'H') mamparo(g, px, py, x, y, s);
  else if (ch === 'M') maquina(g, px, py, x, y);
  else if (ch === 'B') abertura(g, px, py, x, y, s);
  else if (ch === 'b') sellada(g, px, py, x, y);
  else if (ch === 'V' || ch === 'v') conducto(g, px, py, x, y, s, ch === 'v');
  else if (ch === 'G' || ch === 'Z' || ch === 'O') registro(g, px, py, x, y, ch);
  else if (ch === 'C') zocaloCapsula(g, px, py);
  else if (ch === 'P') muelle(g, px, py, x, y, 'bruma', 0.55);
  else return false;
  if (ch !== 'B' && ch !== 'b') chamusco(g, px, py, x, y, s);
  return true;
}
