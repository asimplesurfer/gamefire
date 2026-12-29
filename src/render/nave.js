// Los papeles de la nave: la campaña Cimbel. Todo lo contrario del Borde: paneles
// lisos y claros, juntas finas, rejillas prolijas y una sola luz de color (cian). Los
// pinta renderMap (tiles.js) para las casillas del grupo «Nave» de terrain.js.
//
// El tono del piso dice la altura: el foso es gris medio, la repisa gris claro y las
// pasarelas casi blancas. Y el dibujo dice si las botas agarran: panel liso, no; rejilla
// (o el piso punteado del pasillo), sí.

import { T, cara, plano, papel, hash, stairDir } from './tiles.js';
import { pintarHuerta } from './huerta.js';
import { pintarGarganta } from './garganta.js';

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

// Suministros: el panel del piso con una tapa embutida y la cruz del botiquín. Lleno, la
// cruz y el testigo van encendidos; vacío, la tapa queda corrida y adentro no hay nada.
function suministros(g, px, py, x, y, vacio) {
  panel(g, px, py, x, y, 'bruma', -0.9);
  redondo(g, px + 7, py + 7, T - 14, T - 14, 3.4);
  g.fillStyle = papel('grafito', vacio ? 0.2 : 1.1); g.fill();
  g.strokeStyle = 'rgba(255,255,255,.4)'; g.lineWidth = 0.6; g.stroke();
  if (vacio) {
    plano(g, px, py, papel('bruma', 0.2), caja(7.6, 7.6, 17, T - 7.6));                 // la tapa, corrida a un lado
    plano(g, px, py, 'rgba(24,36,54,.35)', caja(17, 7.6, 17.8, T - 7.6));
    plano(g, px, py, 'rgba(8,12,20,.5)', caja(18.6, 9.4, T - 9.4, T - 9.4));            // el hueco
    return;
  }
  plano(g, px, py, papel('menta', 0.9), caja(17.6, 12.4, 22.4, T - 12.4));
  plano(g, px, py, papel('menta', 0.9), caja(12.4, 17.6, T - 12.4, 22.4));
  plano(g, px, py, papel('menta', 2), caja(18.6, 13.2, 19.6, T - 13.2));
  plano(g, px, py, papel('menta', 2), caja(13.2, 18.4, T - 13.2, 19.3));
  g.fillStyle = papel('menta', 1.6); g.beginPath(); g.arc(px + T - 10.6, py + 10.6, 1.2, 0, 7); g.fill();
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
function mamparo(g, px, py, x, y, s, dorm = false) {
  const n = (hash(x, y, 7) - 0.5) * 0.3;
  cara(g, px, py, 'grafito', 2.2 + n, caja(0, 0, T, T), { dif: 0.3, filo: 0 });
  plano(g, px, py, 'rgba(255,255,255,.06)', caja(0, 0, T, 0.6));
  plano(g, px, py, 'rgba(255,255,255,.06)', caja(0, 0, 0.6, T));
  plano(g, px, py, 'rgba(0,0,0,.2)', caja(0, T - 0.6, T, T));
  plano(g, px, py, 'rgba(0,0,0,.2)', caja(T - 0.6, 0, T, T));
  const sala = (dx, dy) => { const yy = y + dy, xx = x + dx; return yy >= 0 && yy < s.h && xx >= 0 && xx < s.w && !'HBbVvW'.includes(s.tiles[yy][xx]); };
  const G = 4.5;                                              // grosor de la piel
  const piel = (pts) => { plano(g, px, py, dorm ? papel('pizarra', 1.6) : papel('perla', 0.6), pts); };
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
  const casco = (dx, dy) => { const yy = y + dy, xx = x + dx; return yy < 0 || yy >= s.h || xx < 0 || xx >= s.w || 'HBbVvW'.includes(s.tiles[yy][xx]); };
  return [[0, 1], [0, -1], [1, 0], [-1, 0]].find(([dx, dy]) => !casco(dx, dy)) || [0, 1];
}

// Un conducto de aire, sobre la tapa del mamparo: el lomo del caño que viene del interior
// de la nave y entra en la sala. La boca, con sus lamas, va en la cara del mamparo (ver
// muros.js). Soldado, lleva el cordón de la soldadura donde antes estaba el testigo.
function conducto(g, px, py, x, y, s, soldado) {
  mamparo(g, px, py, x, y, s, enDormitorio(s, x, y));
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
    const rojo = enDormitorio(s, x, y);                                              // en el dormitorio el testigo es de alarma
    g.fillStyle = rojo ? 'rgba(238,84,62,.34)' : 'rgba(236,160,60,.3)'; g.fillRect(-6.5, m - 5.4, 13, 3.6);
    g.fillStyle = rojo ? '#f2705c' : papel('ambar', 1); g.fillRect(-5, m - 4.3, 10, 1.4);   // el testigo: abierto
  }
  g.restore();
}

// El registro del piso. G: la tapa de rejilla en su marco, con las bandas de aviso. Z: una
// plancha soldada encima. O: lo que queda cuando revienta, el fondo de la cubierta de
// abajo (la casilla va hundida: ver terrain.js).
function registro(g, px, py, x, y, ch, s) {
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
  if (enDormitorio(s, x, y)) cubierta(g, px, py, x, y, s); else panel(g, px, py, x, y, 'bruma', -0.9);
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
function muelle(g, px, py, x, y, nombre, t, s) {
  const dorm = enDormitorio(s, x, y);
  if (dorm) tarima(g, px, py, x, y, s, true); else panel(g, px, py, x, y, nombre, t);
  redondo(g, px + 6, py + 3.5, T - 12, T - 7, 9);
  g.fillStyle = dorm ? papel('pizarra', 0.2) : papel(nombre, t - 0.6); g.fill();
  g.strokeStyle = 'rgba(236,160,60,.26)'; g.lineWidth = 3.6; g.stroke();
  g.strokeStyle = papel('ambar', 0.9); g.lineWidth = 1.1; g.stroke();
  for (let i = 0; i < 4; i++) {
    const by = 12.4 + i * 4.4;
    plano(g, px, py, 'rgba(24,36,54,.3)', caja(13, by, T - 13, by + 1.2));
    plano(g, px, py, dorm ? 'rgba(200,222,240,.14)' : 'rgba(255,255,255,.3)', caja(13, by + 1.2, T - 13, by + 1.8));
  }
}

/* ---------- el dormitorio ---------- */
// La sala de relevo no usa el juego de papeles de la sala de popa. Acá la cubierta es de
// pizarra, en tablas largas que corren a lo largo de la sala; las cunas son bajas y
// oscuras, y lo único claro es la escarcha. El color lo pone la luz (ver «la penumbra» en
// godot/src/render/tablero.gd): tibia en la tarima, fría sobre las cunas ocupadas, roja en
// las bocas de los conductos.

const letra = (s, x, y) => (y >= 0 && y < s.h && x >= 0 && x < s.w ? s.tiles[y][x] : ' ');

// ¿La casilla es del dormitorio? Las letras propias dicen que sí; las compartidas (un
// conducto, el registro, un muelle), si tienen al lado alguna de las propias.
function enDormitorio(s, x, y) {
  if (!s) return false;
  if ('Vv'.includes(letra(s, x, y))) {                                // un conducto es de la sala a la que da su boca
    const [dx, dy] = haciaLaSala(s, x, y);
    if ('xhlIJY'.includes(letra(s, x + dx, y + dy))) return false;
  }
  if ('iTKQWR'.includes(letra(s, x, y))) return true;
  for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if ('iTKQWR'.includes(letra(s, x + dx, y + dy))) return true;
  return false;
}

// La escarcha que avanza desde lo frío: desde una cuna ocupada, mucha; desde un mamparo, poca.
function escarcha(g, px, py, x, y, s) {
  const frio = (dx, dy) => { const c = letra(s, x + dx, y + dy); return c === 'Q' ? 1 : ('WVv'.includes(c) ? 0.45 : 0); };
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();
  for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0], [-1, -1], [1, -1], [1, 1], [-1, 1]]) {
    const f = frio(dx, dy);
    if (!f) continue;
    const diagonal = dx !== 0 && dy !== 0;
    if (diagonal && (frio(dx, 0) || frio(0, dy))) continue;
    const cx = px + T / 2 + dx * T / 2, cy = py + T / 2 + dy * T / 2, hondo = (diagonal ? 13 : 15) * (0.6 + f * 0.6);
    let velo;
    if (diagonal) velo = g.createRadialGradient(cx, cy, 0, cx, cy, hondo);
    else velo = g.createLinearGradient(cx, cy, cx - dx * hondo, cy - dy * hondo);
    velo.addColorStop(0, `rgba(214,236,246,${0.34 * f})`); velo.addColorStop(1, 'rgba(214,236,246,0)');
    g.fillStyle = velo; g.fillRect(px, py, T, T);
    const n = diagonal ? 5 : Math.round(15 * f);                      // los cristales
    for (let i = 0; i < n; i++) {
      const a = hash(x * 5 + i, y * 3 + dx, 81), b = Math.pow(hash(x + i, y * 7 + dy, 82), 1.7), r = 0.9 + hash(i, x + y * 5, 83) * 2.3, giro = hash(i + dx, x - y, 84) * 6.3;
      const lx = diagonal ? cx - dx * a * hondo * 0.8 : (dx ? cx - dx * b * hondo : px + a * T);
      const ly = diagonal ? cy - dy * b * hondo * 0.8 : (dy ? cy - dy * b * hondo : py + a * T);
      const p = k => [lx + Math.cos(giro + k) * r - px, ly + Math.sin(giro + k) * r * 0.75 - py];
      g.globalAlpha = (0.28 + hash(i, y, 85) * 0.4) * (0.5 + f * 0.5);
      plano(g, px, py, papel('escarcha', hash(i, x, 86) * 2), [...p(0), ...p(2.1), ...p(4.2)]);
    }
    g.globalAlpha = 1;
  }
  g.restore();
}

// Cubierta del dormitorio: dos tablas de pizarra por casilla, a lo largo de la sala, con
// las juntas de punta alternadas y un bulón en cada una.
function cubierta(g, px, py, x, y, s) {
  for (let i = 0; i < 2; i++) {
    const col = x * 2 + i, n = (hash(col, Math.floor((y + (col % 2)) / 2), 91) - 0.5) * 0.5;
    cara(g, px, py, 'pizarra', 0.5 + n, caja(i * 20, 0, i * 20 + 20, T), { dif: 0.2, filo: 0 });
    plano(g, px, py, 'rgba(8,12,20,.5)', caja(i * 20, 0, i * 20 + 0.9, T));           // la junta larga
    plano(g, px, py, 'rgba(190,214,236,.11)', caja(i * 20 + 0.9, 0, i * 20 + 1.6, T));
    if ((y + col) % 2 === 0) {                                                        // la junta de punta
      plano(g, px, py, 'rgba(8,12,20,.5)', caja(i * 20, 0, i * 20 + 20, 0.9));
      plano(g, px, py, 'rgba(190,214,236,.1)', caja(i * 20, 0.9, i * 20 + 20, 1.5));
      for (const bx of [4.5, 16]) {
        g.fillStyle = 'rgba(8,12,20,.55)'; g.beginPath(); g.arc(px + i * 20 + bx, py + 4.4, 1.1, 0, 7); g.fill();
        g.fillStyle = 'rgba(190,214,236,.2)'; g.beginPath(); g.arc(px + i * 20 + bx - 0.3, py + 4.1, 0.45, 0, 7); g.fill();
      }
    }
  }
  if (s) escarcha(g, px, py, x, y, s);
}

// La tarima de deshielo: chapa labrada más clara, que agarra las botas. Donde da al piso
// de abajo lleva un burlete de luz tibia. conMuelle: sin el labrado en el centro.
function tarima(g, px, py, x, y, s, conMuelle = false) {
  const n = (hash(x, y, 93) - 0.5) * 0.2;
  cara(g, px, py, 'pizarra', 1.9 + n, caja(0, 0, T, T), { dif: 0.25, filo: 0 });
  plano(g, px, py, 'rgba(8,12,20,.42)', caja(0, 0, T, 0.8));
  plano(g, px, py, 'rgba(8,12,20,.42)', caja(0, 0, 0.8, T));
  plano(g, px, py, 'rgba(200,222,240,.13)', caja(0, 0.8, T, 1.4));
  plano(g, px, py, 'rgba(200,222,240,.13)', caja(0.8, 0, 1.4, T));
  if (!conMuelle) {
    g.save();
    g.beginPath(); g.rect(px + 4, py + 4, T - 8, T - 8); g.clip();
    g.lineWidth = 1; g.lineCap = 'round';
    for (let j = 0; j < 6; j++) for (let i = 0; i < 6; i++) {                          // el labrado, en espiga
      const cx = px + 6.5 + i * 5.6, cy = py + 6.5 + j * 5.6, d = (i + j) % 2 ? 1 : -1;
      g.strokeStyle = 'rgba(8,12,20,.4)'; g.beginPath(); g.moveTo(cx - 1.5, cy - 1.5 * d); g.lineTo(cx + 1.5, cy + 1.5 * d); g.stroke();
      g.strokeStyle = 'rgba(200,222,240,.2)'; g.beginPath(); g.moveTo(cx - 1.5, cy - 1.5 * d - 0.7); g.lineTo(cx + 1.5, cy + 1.5 * d - 0.7); g.stroke();
    }
    g.restore();
  }
  const baja = (dx, dy) => 'iGZOR'.includes(letra(s, x + dx, y + dy));
  const burlete = (pts, halo) => {
    plano(g, px, py, 'rgba(240,160,62,.2)', halo);
    plano(g, px, py, papel('ambar', 0.7), pts);
  };
  if (baja(0, -1)) burlete(caja(0, 1.4, T, 2.9), caja(0, 0, T, 5.6));
  if (baja(0, 1)) burlete(caja(0, T - 2.9, T, T - 1.4), caja(0, T - 5.6, T, T));
  if (baja(-1, 0)) burlete(caja(1.4, 0, 2.9, T), caja(0, 0, 5.6, T));
  if (baja(1, 0)) burlete(caja(T - 2.9, 0, T - 1.4, T), caja(T - 5.6, 0, T, T));
}

// Quien duerme en una cuna, visto desde arriba y boca arriba. Es de la familia de las
// piezas: cabezón, con el casco grande y redondo sobre un cuerpo chico, tapado hasta el
// cuello. El visor va bajado: un vidrio negro con una raya de luz, sin cara a la vista.
// cx: el medio; y0: donde empieza el casco; y1: hasta dónde llega la manta.
function durmiente(g, cx, y0, y1) {
  const yb = y0 + 16.6;                                                // donde empieza el cuerpo, bajo el casco
  if (y1 - yb > 9) {
    redondo(g, cx - 6.4, yb - 1, 12.8, 8, 3.2);                        // los hombros del traje
    g.fillStyle = '#8fa9b6'; g.fill();
    redondo(g, cx - 7.6, yb + 3.4, 15.2, y1 - yb - 3.4, [3, 3, 6.5, 6.5]);   // la manta
    const manta = g.createLinearGradient(cx - 7.6, 0, cx + 7.6, 0);
    manta.addColorStop(0, '#16303f'); manta.addColorStop(0.42, '#234656'); manta.addColorStop(1, '#122a38');
    g.fillStyle = manta; g.fill();
    g.strokeStyle = 'rgba(5,22,34,.5)'; g.lineWidth = 0.7; g.stroke();
    for (let c = yb + 12.5; c < y1 - 3; c += 5.2) {                    // el acolchado
      g.fillStyle = 'rgba(5,22,34,.5)'; g.fillRect(cx - 6.6, c, 13.2, 1);
      g.fillStyle = 'rgba(214,240,248,.1)'; g.fillRect(cx - 6.6, c + 1, 13.2, 0.5);
    }
    redondo(g, cx - 8.2, yb + 3, 16.4, 3.6, 1.7);                      // el embozo
    g.fillStyle = '#a9c3cf'; g.fill();
    g.fillStyle = 'rgba(5,22,34,.3)'; g.fillRect(cx - 7.2, yb + 6.6, 14.4, 0.7);
  }
  g.fillStyle = '#0a2230';                                             // el aro del cuello
  g.beginPath(); g.ellipse(cx, yb + 0.9, 5.6, 2.3, 0, 0, 7); g.fill();
  redondo(g, cx - 9.6, y0, 19.2, 18, 8.3);                             // el casco
  const casco = g.createRadialGradient(cx - 3.2, y0 + 5, 1.5, cx, y0 + 9, 11.5);
  casco.addColorStop(0, '#e6eef2'); casco.addColorStop(0.55, '#bccfd8'); casco.addColorStop(1, '#7495a7');
  g.fillStyle = casco; g.fill();
  g.strokeStyle = 'rgba(5,22,34,.55)'; g.lineWidth = 0.7; g.stroke();
  g.fillStyle = 'rgba(5,22,34,.38)'; g.fillRect(cx - 0.9, y0 + 0.8, 1.8, 3.4);   // la costura del casco, arriba
  redondo(g, cx - 7.4, y0 + 4.9, 14.8, 9.6, 4);                        // el marco del visor
  g.fillStyle = '#22323d'; g.fill();
  redondo(g, cx - 6.5, y0 + 5.7, 13, 8, 3.3);                          // el vidrio, negro
  const vidrio = g.createLinearGradient(0, y0 + 5.7, 0, y0 + 13.7);
  vidrio.addColorStop(0, '#0c1822'); vidrio.addColorStop(1, '#040a10');
  g.fillStyle = vidrio; g.fill();
  g.save();                                                            // la raya de luz que lo cruza
  redondo(g, cx - 6.5, y0 + 5.7, 13, 8, 3.3); g.clip();
  g.fillStyle = 'rgba(150,196,214,.34)';
  g.beginPath(); g.moveTo(cx - 4.6, y0 + 5.7); g.lineTo(cx - 2.4, y0 + 5.7); g.lineTo(cx - 5.2, y0 + 13.7); g.lineTo(cx - 7.4, y0 + 13.7); g.fill();
  g.fillStyle = 'rgba(150,196,214,.2)';
  g.beginPath(); g.moveTo(cx - 1.2, y0 + 5.7); g.lineTo(cx - 0.4, y0 + 5.7); g.lineTo(cx - 3.2, y0 + 13.7); g.lineTo(cx - 4, y0 + 13.7); g.fill();
  g.restore();
}

// Una cuna: ocupa dos casillas, una arriba de la otra, y se pinta entera recortada a la
// que toca. Vacía (K): el molde acolchado a la vista y el testigo apagado. Ocupada (Q): la
// tapa cerrada, con una ventana larga y empañada sobre quien duerme, y la luz fría.
function cuna(g, px, py, x, y, s, ocupada) {
  const ch = ocupada ? 'Q' : 'K';
  let arriba = 0;
  while (letra(s, x, y - arriba - 1) === ch) arriba++;
  const cabeza = arriba % 2 === 0 && letra(s, x, y + 1) === ch;       // la cabecera es la casilla de arriba del par
  const suelta = !cabeza && arriba % 2 === 0;                          // una cuna de una sola casilla
  const oy = cabeza || suelta ? py : py - T, largo = suelta ? T : 2 * T;
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();                       // el fondo también: su borde no pisa la otra mitad
  cara(g, px, py, 'pizarra', -0.6, caja(0, 0, T, T), { dif: 0.2, filo: 0 });
  redondo(g, px + 2.5, oy + 2.5, T - 5, largo - 5, 7);                 // el casco de la cuna
  g.fillStyle = papel('grafito', 1.5); g.fill();
  g.strokeStyle = 'rgba(200,222,240,.2)'; g.lineWidth = 0.8; g.stroke();
  redondo(g, px + 5.5, oy + 5.5, T - 11, largo - 11, 5);
  if (ocupada) {
    const tapa = g.createLinearGradient(px + 5, 0, px + T - 5, 0);
    tapa.addColorStop(0, papel('bruma', -1.6)); tapa.addColorStop(0.4, papel('bruma', 0.2)); tapa.addColorStop(1, papel('bruma', -2));
    g.fillStyle = tapa; g.fill();
    const alto = suelta ? largo - 19.5 : largo - 29;                   // de la ventana
    const k = suelta ? 0.9 : 1.12;                                     // en una cuna corta, quien duerme va más chico
    const ventana = () => redondo(g, px + 7, oy + 7.5, T - 14, alto, [10, 10, 6, 6]);
    for (let c = oy + 7.5 + alto + 4.2; c < oy + largo - 9; c += 5) {  // las costillas de la tapa, a los pies
      g.fillStyle = 'rgba(8,12,20,.34)'; g.fillRect(px + 6.5, c, T - 13, 1.2);
      g.fillStyle = 'rgba(214,236,246,.22)'; g.fillRect(px + 6.5, c + 1.2, T - 13, 0.6);
    }
    ventana();
    const vidrio = g.createLinearGradient(0, oy + 7.5, 0, oy + 7.5 + alto);
    vidrio.addColorStop(0, '#1b566c'); vidrio.addColorStop(1, '#0b2a39');
    g.fillStyle = vidrio; g.fill();
    g.save();
    ventana(); g.clip();
    g.save();
    g.translate(px + T / 2, oy + 9.8); g.scale(k, k);
    durmiente(g, 0, 0, (alto - 5.2) / k);
    g.restore();
    const helada = g.createLinearGradient(px + 7, oy + 7.5, px + T - 7, oy + 7.5 + alto);
    helada.addColorStop(0, 'rgba(226,244,250,.34)'); helada.addColorStop(0.45, 'rgba(226,244,250,.03)'); helada.addColorStop(1, 'rgba(226,244,250,.26)');
    g.fillStyle = helada; g.fillRect(px, oy, T, largo);
    g.restore();
    ventana();
    g.strokeStyle = 'rgba(96,210,232,.34)'; g.lineWidth = 3; g.stroke();
    g.strokeStyle = papel('cian', 1); g.lineWidth = 0.9; g.stroke();
    g.fillStyle = papel('cian', 0.8); g.fillRect(px + 14, oy + largo - 8.2, T - 28, 1.6);   // el testigo: duerme
  } else {
    g.fillStyle = '#0d1119'; g.fill();                                 // el molde, vacío
    g.strokeStyle = 'rgba(8,12,20,.6)'; g.lineWidth = 1; g.stroke();
    redondo(g, px + 9.5, oy + 8.5, T - 19, 12, 4);                      // el apoyo de la cabeza
    g.fillStyle = papel('grafito', 0.6); g.fill();
    for (let c = oy + 26; c < oy + largo - 10; c += 7.5) {             // el acolchado
      redondo(g, px + 8.5, c, T - 17, 5.6, 2);
      g.fillStyle = papel('grafito', 0.1); g.fill();
      g.fillStyle = 'rgba(200,222,240,.07)'; g.fillRect(px + 9.5, c + 0.5, T - 19, 0.7);
    }
    g.fillStyle = papel('grafito', 2); g.fillRect(px + 14, oy + largo - 8.2, T - 28, 1.6);  // el testigo, apagado
  }
  g.restore();
}

// La compuerta de salida, en el mamparo de babor: la cubierta con el riel de la hoja y las
// flechas de luz verde hacia afuera (el oeste).
function compuerta(g, px, py, x, y, s) {
  cubierta(g, px, py, x, y, null);
  plano(g, px, py, papel('grafito', 0.2), caja(T - 5, 0, T - 2.4, T));
  plano(g, px, py, 'rgba(200,222,240,.14)', caja(T - 2.4, 0, T - 1.8, T));
  for (let i = 0; i < 3; i++) {
    const cx = 27.5 - i * 9.5, a = 0.5 + i * 0.22;
    g.globalAlpha = a;
    plano(g, px, py, papel('menta', 0.4), [cx, 9, cx - 7, 20, cx, 31, cx - 4.2, 31, cx - 11.2, 20, cx - 4.2, 9]);
    plano(g, px, py, papel('menta', 1.9), [cx, 9, cx - 7, 20, cx, 31, cx - 1, 31, cx - 8, 20, cx - 1, 9]);
    g.globalAlpha = 1;
  }
}

// La consola de deshielo, entre las dos cápsulas: una caja de grafito con dos pantallas
// tibias, una mirando a cada cápsula.
function consola(g, px, py) {
  cara(g, px, py, 'grafito', 1.5, caja(0, 0, T, T), { dif: 0.5, filo: 0.6 });
  redondo(g, px + 4, py + 4, T - 8, T - 8, 3);
  g.fillStyle = papel('grafito', 0.3); g.fill();
  g.strokeStyle = 'rgba(200,222,240,.16)'; g.lineWidth = 0.7; g.stroke();
  for (const sx of [7, 22]) {
    redondo(g, px + sx, py + 9, 11, 14, 1.6);
    g.fillStyle = '#3a2410'; g.fill();
    g.strokeStyle = 'rgba(240,160,62,.3)'; g.lineWidth = 2.2; g.stroke();
    for (let i = 0; i < 4; i++) plano(g, px, py, papel('ambar', i === 2 ? 1.8 : 0.6), caja(sx + 1.8, 11.4 + i * 2.9, sx + 1.8 + [7, 4.6, 7.6, 3.4][i], 12.5 + i * 2.9));
  }
  for (let i = 0; i < 5; i++) plano(g, px, py, papel(i === 1 ? 'cian' : 'grafito', i === 1 ? 0.8 : 2), caja(8 + i * 5.2, 28.5, 11.6 + i * 5.2, 30.4));
}

/* ---------- la cubierta central ---------- */
// El descanso pasa en la cubierta central, que tampoco usa los papeles de las otras dos
// salas: pasillos de goma gris con una guía mostaza al pie de los mamparos, el comedor
// con piso de corcho y una mesa larga de nogal, y compuertas de grafito entre los tramos.
// El pasillo de servicio usa los papeles del dormitorio: oscuro y frío.

const esMamparo = c => 'HWVvUN'.includes(c);

// Piso de goma: una baldosa por casilla, con pastillas antideslizantes y, donde hay un
// mamparo al lado, la guía mostaza que lo acompaña.
function central(g, px, py, x, y, s) {
  const n = (hash(x, y, 101) - 0.5) * 0.3;
  cara(g, px, py, 'goma', 1.25 + n, caja(0, 0, T, T), { dif: 0.22, filo: 0 });
  plano(g, px, py, 'rgba(8,9,12,.44)', caja(0, 0, T, 0.8));
  plano(g, px, py, 'rgba(8,9,12,.44)', caja(0, 0, 0.8, T));
  plano(g, px, py, 'rgba(255,246,226,.09)', caja(0.8, 0.8, T, 1.4));
  plano(g, px, py, 'rgba(255,246,226,.09)', caja(0.8, 0.8, 1.4, T));
  for (let j = 0; j < 3; j++) for (let i = 0; i < 3; i++) {                       // las pastillas
    const cx = px + 11 + i * 9.5, cy = py + 11 + j * 9.5;
    g.fillStyle = 'rgba(8,9,12,.22)'; redondo(g, cx - 1.9, cy - 1.9, 3.8, 3.8, 1.2); g.fill();
    g.fillStyle = 'rgba(255,246,226,.07)'; redondo(g, cx - 1.9, cy - 2.4, 3.8, 1.2, 0.6); g.fill();
  }
  if (!s) return;
  const muro = (dx, dy) => esMamparo(letra(s, x + dx, y + dy));
  const A = 4.4, B = 6;                                                            // entre qué y qué va la guía
  const guia = pts => { plano(g, px, py, papel('mostaza', 0.3), pts); plano(g, px, py, 'rgba(255,240,190,.2)', [pts[0], pts[1], pts[2], pts[3], pts[2], pts[3] + 0.5, pts[0], pts[1] + 0.5]); };
  const n_ = muro(0, -1), s_ = muro(0, 1), o_ = muro(-1, 0), e_ = muro(1, 0);
  if (n_) guia(caja(o_ ? A : 0, A, e_ ? T - A : T, B));
  if (s_) guia(caja(o_ ? A : 0, T - B, e_ ? T - A : T, T - A));
  if (o_) guia(caja(A, n_ ? A : 0, B, s_ ? T - A : T));
  if (e_) guia(caja(T - B, n_ ? A : 0, T - A, s_ ? T - A : T));
  for (const [dx, dy] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) {                   // la esquina de un mamparo que asoma
    if (!muro(dx, dy) || muro(dx, 0) || muro(0, dy)) continue;
    const x0 = dx < 0 ? 0 : T - B, x1 = dx < 0 ? B : T, y0 = dy < 0 ? 0 : T - B, y1 = dy < 0 ? B : T;
    guia(caja(x0, dy < 0 ? A : T - B, x1, dy < 0 ? B : T - A));
    guia(caja(dx < 0 ? A : T - B, y0, dx < 0 ? B : T - A, y1));
  }
}

// Piso del comedor: tablillas de corcho a lo ancho, cuatro por casilla, con las juntas de
// punta alternadas de una hilera a la otra.
function comedor(g, px, py, x, y) {
  for (let i = 0; i < 4; i++) {
    const fila = y * 4 + i, corte = fila % 2 ? 12 : 28, y0 = i * 10;
    for (const [a, b, k] of [[0, corte, x - 1], [corte, T, x]]) {
      const n = (hash(k, fila, 111) - 0.5) * 0.8;
      cara(g, px, py, 'corcho', 1.2 + n, caja(a, y0, b, y0 + 10), { dif: 0.16, filo: 0, ang: 200 });
    }
    plano(g, px, py, 'rgba(22,12,5,.42)', caja(0, y0, T, y0 + 0.7));
    plano(g, px, py, 'rgba(255,232,196,.08)', caja(0, y0 + 0.7, T, y0 + 1.2));
    plano(g, px, py, 'rgba(22,12,5,.38)', caja(corte, y0, corte + 0.7, y0 + 10));
  }
}

// Un asiento de la mesa: el piso del comedor y un taburete fijo, de tapizado oscuro.
function asiento(g, px, py, x, y) {
  comedor(g, px, py, x, y);
  g.fillStyle = 'rgba(14,8,4,.42)'; g.beginPath(); g.ellipse(px + 21.6, py + 22.2, 12.2, 11.6, 0, 0, 7); g.fill();
  g.fillStyle = papel('grafito', 1.4); g.beginPath(); g.arc(px + 20, py + 20, 11.6, 0, 7); g.fill();
  g.strokeStyle = 'rgba(230,236,244,.2)'; g.lineWidth = 0.6; g.stroke();
  const tapiz = g.createRadialGradient(px + 16.5, py + 16, 1, px + 20, py + 20, 11);
  tapiz.addColorStop(0, '#59636f'); tapiz.addColorStop(1, '#333b46');
  g.fillStyle = tapiz; g.beginPath(); g.arc(px + 20, py + 20, 9.6, 0, 7); g.fill();
  g.strokeStyle = 'rgba(8,10,14,.5)'; g.lineWidth = 0.7; g.stroke();
  g.strokeStyle = 'rgba(230,236,244,.15)'; g.lineWidth = 0.6;                        // la costura
  g.beginPath(); g.arc(px + 20, py + 20, 6.8, 0, 7); g.stroke();
}

// La mesa del comedor, vista desde arriba: tablas de nogal a lo largo, el filete del canto
// en los bordes libres y lo que quedó servido.
function mesa(g, px, py, x, y, s) {
  const es = (dx, dy) => letra(s, x + dx, y + dy) === 'A';
  cara(g, px, py, 'nogal', 1.9, caja(0, 0, T, T), { dif: 0.3, filo: 0, ang: 250 });
  for (let i = 0; i < 4; i++) {                                                     // las tablas y su veta
    const n = (hash(i, y, 121) - 0.5) * 0.7;
    cara(g, px, py, 'nogal', 1.9 + n, caja(0, i * 10, T, i * 10 + 10), { dif: 0.14, filo: 0, ang: 180 });
    plano(g, px, py, 'rgba(8,5,3,.5)', caja(0, i * 10, T, i * 10 + 0.6));
    for (let k = 0; k < 3; k++) {
      const vy = i * 10 + 2.4 + k * 2.6 + hash(x, i * 3 + k, 122) * 0.8, va = hash(x + k, i, 123) * 22;
      plano(g, px, py, 'rgba(255,224,180,.05)', caja(va, vy, va + 12 + hash(k, x, 124) * 10, vy + 0.45));
    }
  }
  const canto = pts => { plano(g, px, py, papel('nogal', 3.2), pts); };
  if (!es(0, -1)) { canto(caja(0, 0, T, 1.8)); plano(g, px, py, 'rgba(8,5,3,.4)', caja(0, 1.8, T, 2.4)); }
  if (!es(0, 1)) { canto(caja(0, T - 1.8, T, T)); plano(g, px, py, 'rgba(8,5,3,.4)', caja(0, T - 2.4, T, T - 1.8)); }
  if (!es(-1, 0)) { canto(caja(0, 0, 1.8, T)); plano(g, px, py, 'rgba(8,5,3,.4)', caja(1.8, 0, 2.4, T)); }
  if (!es(1, 0)) { canto(caja(T - 1.8, 0, T, T)); plano(g, px, py, 'rgba(8,5,3,.4)', caja(T - 2.4, 0, T - 1.8, T)); }
  const jarro = (cx, cy) => {
    g.fillStyle = 'rgba(8,5,3,.4)'; g.beginPath(); g.arc(px + cx + 0.9, py + cy + 1.1, 3.5, 0, 7); g.fill();
    g.fillStyle = papel('bruma', 1.4); g.beginPath(); g.arc(px + cx, py + cy, 3.3, 0, 7); g.fill();
    g.fillStyle = '#231710'; g.beginPath(); g.arc(px + cx, py + cy, 2.2, 0, 7); g.fill();
    g.fillStyle = papel('bruma', 1.4); g.fillRect(px + cx + 2.8, py + cy - 0.8, 2.4, 1.6);
  };
  const que = hash(x, y, 125);
  if (que < 0.34) {                                                                 // una bandeja con su jarro
    g.fillStyle = 'rgba(8,5,3,.4)'; redondo(g, px + 9.8, py + 12, 22, 17, 2.4); g.fill();
    g.fillStyle = papel('bruma', 0.2); redondo(g, px + 9, py + 11, 22, 17, 2.4); g.fill();
    g.strokeStyle = 'rgba(255,255,255,.3)'; g.lineWidth = 0.6; g.stroke();
    g.fillStyle = papel('bruma', -1.2); redondo(g, px + 11.4, py + 13.4, 10, 12.2, 1.4); g.fill();
    jarro(26, 17);
  } else if (que < 0.62) {                                                          // dos jarros
    jarro(12, 14); jarro(27, 26);
  } else if (que < 0.84) {                                                          // una tableta encendida
    g.save(); g.translate(px + 20, py + 20); g.rotate(-0.22);
    g.fillStyle = 'rgba(8,5,3,.4)'; redondo(g, -9.2, -6, 20, 14, 1.6); g.fill();
    g.fillStyle = papel('grafito', 0.6); redondo(g, -10, -7, 20, 14, 1.6); g.fill();
    g.fillStyle = '#0b2530'; redondo(g, -8.6, -5.6, 17.2, 11.2, 1); g.fill();
    for (let i = 0; i < 3; i++) { g.fillStyle = papel('cian', i ? -0.4 : 0.8); g.fillRect(-7, -4 + i * 2.8, [11, 13.4, 7][i], 1); }
    g.restore();
  }
}

// Una compuerta. La hoja corre de mamparo a mamparo: se dibuja con el paso de arriba abajo
// y se gira si los mamparos quedan arriba y abajo. Cerrada (I) es la tapa de la hoja, un
// bloque de grafito; abierta (J), el umbral con sus rieles y el testigo en verde; trabada
// (Y), la hoja torcida a medio camino y el testigo en rojo.
function compuertaCentral(g, px, py, x, y, s, ch) {
  const pared = c => 'HWIJYVv'.includes(c);
  const aLoAncho = pared(letra(s, x - 1, y)) || pared(letra(s, x + 1, y));
  const oscura = enDormitorio(s, x, y);
  if (ch !== 'I') { if (oscura) cubierta(g, px, py, x, y, null); else central(g, px, py, x, y, null); }
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();
  g.translate(px + T / 2, py + T / 2);
  if (!aLoAncho) g.rotate(Math.PI / 2);
  const m = T / 2;
  const r = (color, x0, y0, x1, y1) => { g.fillStyle = color; g.fillRect(x0, y0, x1 - x0, y1 - y0); };
  if (ch === 'I') {
    const lomo = g.createLinearGradient(0, -m, 0, m);
    lomo.addColorStop(0, papel('grafito', 3.4)); lomo.addColorStop(0.5, papel('grafito', 2.4)); lomo.addColorStop(1, papel('grafito', 1.6));
    r(lomo, -m, -m, m, m);
    r('rgba(255,255,255,.16)', -m, -m, m, -m + 0.8);
    r('rgba(0,0,0,.4)', -m, m - 0.8, m, m);
    for (const sy of [-1, 1]) {                                                     // la franja de aviso, a los dos lados del paso
      const y0 = sy < 0 ? -m + 3 : m - 6.4;
      r(papel('mostaza', 0.2), -m, y0, m, y0 + 3.4);
      g.fillStyle = papel('grafito', 0.8);
      for (let i = -m - 4; i < m + 4; i += 6.8) { g.beginPath(); g.moveTo(i, y0 + 3.4); g.lineTo(i + 3.4, y0 + 3.4); g.lineTo(i + 6.8, y0); g.lineTo(i + 3.4, y0); g.fill(); }
    }
    g.fillStyle = papel('grafito', 1.2); redondo(g, -m + 3, -8.6, T - 6, 17.2, 2); g.fill();      // el rebaje de la hoja
    g.strokeStyle = 'rgba(255,255,255,.1)'; g.lineWidth = 0.6; g.stroke();
    r('rgba(0,0,0,.6)', -0.6, -8.6, 0.6, 8.6);                                      // donde se encuentran los dos paños
    r('rgba(255,255,255,.14)', 0.6, -8.6, 1.1, 8.6);
    for (const sx of [-1, 1]) {                                                     // el testigo: cerrada
      r('rgba(238,159,56,.26)', sx * 9.5 - 5, -2.6, sx * 9.5 + 5, 2.6);
      r(papel('ambar', 1.2), sx * 9.5 - 3.6, -0.9, sx * 9.5 + 3.6, 0.9);
    }
  } else {
    const luz = ch === 'J' ? 'menta' : 'rojo', halo = ch === 'J' ? 'rgba(67,197,145,.2)' : 'rgba(222,100,80,.24)';
    r(papel('grafito', 0.6), -m, -6.4, m, 6.4);                                     // el umbral
    r('rgba(255,255,255,.12)', -m, -6.4, m, -5.8);
    r(papel('grafito', 2.4), -m, -4.6, m, -2.6);                                    // los dos rieles
    r(papel('grafito', 2.4), -m, 2.6, m, 4.6);
    r('rgba(0,0,0,.5)', -m, -2.6, m, -2);
    r('rgba(0,0,0,.5)', -m, 4.6, m, 5.2);
    r(halo, -m + 5, -2, m - 5, 2);
    r(papel(luz, 0.6), -m + 7, -0.7, m - 7, 0.7);
    for (const sx of [-1, 1]) {                                                     // las hojas, guardadas en los mamparos
      r(papel('grafito', 2.8), sx < 0 ? -m : m - 4.4, -7.6, sx < 0 ? -m + 4.4 : m, 7.6);
      r('rgba(255,255,255,.14)', sx < 0 ? -m + 3.8 : m - 4.4, -7.6, sx < 0 ? -m + 4.4 : m - 3.8, 7.6);
    }
    if (ch === 'Y') {                                                               // trabada: una hoja torcida a medio salir
      g.fillStyle = 'rgba(0,0,0,.4)';
      g.beginPath(); g.moveTo(-m, -6); g.lineTo(-3.2, -7.4); g.lineTo(-1.4, 7.8); g.lineTo(-m, 8); g.fill();
      g.fillStyle = papel('grafito', 2.6);
      g.beginPath(); g.moveTo(-m, -7.2); g.lineTo(-4.4, -8.6); g.lineTo(-2.6, 6.6); g.lineTo(-m, 6.8); g.fill();
      g.strokeStyle = 'rgba(255,255,255,.16)'; g.lineWidth = 0.6; g.stroke();
      g.fillStyle = papel('mostaza', 0.2);
      g.beginPath(); g.moveTo(-7.8, -8.3); g.lineTo(-4.4, -8.6); g.lineTo(-2.6, 6.6); g.lineTo(-6, 6.7); g.fill();
      g.strokeStyle = 'rgba(8,9,12,.7)'; g.lineWidth = 0.9; g.lineCap = 'round';      // los arañazos
      for (let i = 0; i < 3; i++) { g.beginPath(); g.moveTo(-17 + i * 2.6, -4 + i * 1.5); g.lineTo(-10 + i * 2.6, 3 + i * 1.5); g.stroke(); }
    }
  }
  g.restore();
}

// Un puesto: mueble de grafito con una pantalla. El de las compuertas (U) muestra el plano
// de la cubierta, con el anillo del pasillo y las compuertas; una terminal del pasillo de
// servicio (N), un registro de texto y la ranura de la tarjeta.
function puesto(g, px, py, x, y, terminal) {
  cara(g, px, py, 'grafito', 1.6, caja(0, 0, T, T), { dif: 0.5, filo: 0.6 });
  redondo(g, px + 3, py + 3, T - 6, T - 6, 3);
  g.fillStyle = papel('grafito', 0.4); g.fill();
  g.strokeStyle = 'rgba(200,222,240,.16)'; g.lineWidth = 0.7; g.stroke();
  redondo(g, px + 5.5, py + 5.5, T - 11, 19, 2);                                     // la pantalla
  g.fillStyle = '#071a22'; g.fill();
  g.strokeStyle = 'rgba(63,198,221,.28)'; g.lineWidth = 2; g.stroke();
  if (terminal) {
    for (let i = 0; i < 5; i++) plano(g, px, py, papel('cian', i === 1 ? 1.4 : -0.2), caja(8.5, 8.2 + i * 3, 8.5 + [17, 22, 12, 19, 9][i], 9.3 + i * 3));
    plano(g, px, py, papel('grafito', 2.6), caja(8, 28.5, 22, 32.5));                // el teclado
    for (let i = 0; i < 4; i++) plano(g, px, py, 'rgba(0,0,0,.45)', caja(9.2 + i * 3.2, 29.4, 11.4 + i * 3.2, 31.6));
    plano(g, px, py, '#05080c', caja(25.5, 29.6, 33, 31.2));                         // la ranura de la tarjeta
    plano(g, px, py, papel('ambar', 1), caja(25.5, 32, 28, 33));
  } else {
    g.strokeStyle = papel('cian', 0.2); g.lineWidth = 0.9;                           // el plano: el anillo y el comedor
    g.strokeRect(px + 9, py + 8.4, T - 18, 13.2);
    g.fillStyle = 'rgba(63,198,221,.3)'; g.fillRect(px + 15.5, py + 12.2, T - 31, 5.6);
    g.fillStyle = papel('ambar', 1.4);                                               // las compuertas
    for (const [dx, dy] of [[9, 12], [9, 17.5], [T - 10.6, 12], [T - 10.6, 17.5], [14, 7.6], [24.4, 7.6], [14, 20.8], [24.4, 20.8], [19.2, 11.4], [19.2, 17.6]]) g.fillRect(px + dx, py + dy, 1.6, 1.6);
    for (let i = 0; i < 6; i++) plano(g, px, py, papel(i === 4 ? 'cian' : 'grafito', i === 4 ? 0.8 : 2.6), caja(7 + i * 4.5, 28.6, 10.2 + i * 4.5, 31.4));
    plano(g, px, py, papel('ambar', 1), caja(7, 32.4, 12, 33.4));
  }
}

// Pinta una casilla de la nave. Devuelve false si la letra no es de la nave.
export function pintarNave(g, px, py, x, y, ch, s, H) {
  const nivel = NIVEL[ch];
  if (ch === 'n' || ch === 'm' || ch === 'k') panel(g, px, py, x, y, ...nivel);
  else if (ch === 'j' || ch === 'q' || ch === 'y') anclaje(g, px, py, x, y, ...nivel);
  else if (ch === 'f') pasillo(g, px, py, x, y, ...nivel);
  else if (ch === 'S' || ch === 'z') suministros(g, px, py, x, y, ch === 'z');
  else if (ch === 'X') umbral(g, px, py, x, y, ...nivel);
  else if (ch === 'F') retirada(g, px, py, x, y, ...nivel);
  else if (ch === 'u') escalera(g, px, py, x, y, s, H);
  else if (ch === 'H') mamparo(g, px, py, x, y, s);
  else if (ch === 'W') mamparo(g, px, py, x, y, s, true);
  else if (ch === 'i') cubierta(g, px, py, x, y, s);
  else if (ch === 'T') tarima(g, px, py, x, y, s);
  else if (ch === 'K' || ch === 'Q') cuna(g, px, py, x, y, s, ch === 'Q');
  else if (ch === 'R') compuerta(g, px, py, x, y, s);
  else if (ch === 'M' && enDormitorio(s, x, y)) consola(g, px, py);
  else if (ch === 'M') maquina(g, px, py, x, y);
  else if (ch === 'B') abertura(g, px, py, x, y, s);
  else if (ch === 'b') sellada(g, px, py, x, y);
  else if (ch === 'V' || ch === 'v') conducto(g, px, py, x, y, s, ch === 'v');
  else if (ch === 'G' || ch === 'Z' || ch === 'O') registro(g, px, py, x, y, ch, s);
  else if (ch === 'C') zocaloCapsula(g, px, py);
  else if (ch === 'P') muelle(g, px, py, x, y, 'bruma', 0.55, s);
  else if (ch === 'x') central(g, px, py, x, y, s);
  else if (ch === 'h') comedor(g, px, py, x, y);
  else if (ch === 'l') asiento(g, px, py, x, y);
  else if (ch === 'A') mesa(g, px, py, x, y, s);
  else if (ch === 'I' || ch === 'J' || ch === 'Y') compuertaCentral(g, px, py, x, y, s, ch);
  else if (ch === 'U' || ch === 'N' || ch === '?') puesto(g, px, py, x, y, ch !== 'U');
  else if (!(ch === '!' && '={'.includes(s.tiles[0][0])) && pintarHuerta(g, px, py, x, y, ch, s)) ;
  else if (!pintarGarganta(g, px, py, x, y, ch, s)) return false;
  if (ch !== 'B' && ch !== 'b') chamusco(g, px, py, x, y, s);
  return true;
}
