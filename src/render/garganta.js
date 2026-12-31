// Los papeles de «La garganta» (capítulo 4 de la campaña de la nave). Son dos lugares que no
// se parecen a los anteriores ni entre sí:
//
//   el túnel   lo que el perforador mayor abrió por debajo de la cubierta: material molido,
//              oscuro y tibio, con los surcos de sus anillos cruzados de lado a lado, las
//              costillas de la nave partidas y pedazos de cubierta y de cable en el piso;
//   la sala    la antesala de la bodega: planchas de acero, carriles y bahías pintados en
//              mostaza, y la zona de peligro delante de la puerta.
//
// Los dibujos grandes (un surco, una plancha caída, un carril) se piensan para el tablero
// entero, en píxeles desde su esquina, y cada casilla muestra el pedazo que le toca.
// Los pinta pintarNave (nave.js). Lo que tiene volumen propio (el carro, las columnas, los
// escombros, la puerta, la espuma) son piezas: tools/tallas/garganta.py.

import { T, cara, plano, papel } from './tiles.js';
import { hash } from './relieve.js';

const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];
const letra = (s, x, y) => (y >= 0 && y < s.h && x >= 0 && x < s.w ? s.tiles[y][x] : ' ');
const deSala = s => s.tiles[0][0] === '{';
const esGrieta = c => c === '<' || c === '>';
const TAU = Math.PI * 2;

// Dibuja en coordenadas del tablero, recortado a la casilla (x, y) puesta en (px, py).
function enCasilla(g, px, py, x, y, fn) {
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();
  g.translate(px - x * T, py - y * T);
  fn(x * T, y * T);
  g.restore();
}

const trazo = (g, color, ancho, fn) => { g.strokeStyle = color; g.lineWidth = ancho; g.beginPath(); fn(); g.stroke(); };
const girado = (cx, cy, a, pts) => { const c = Math.cos(a), s = Math.sin(a), out = []; for (let i = 0; i < pts.length; i += 2) out.push(cx + pts[i] * c - pts[i + 1] * s, cy + pts[i] * s + pts[i + 1] * c); return out; };

/* ---------- el túnel ---------- */

const C = 40;                                          // una casilla (T, que aquí todavía no se puede leer: tiles.js importa este archivo)
const EJE = 4.5 * C;                                  // el medio del túnel
const surcoX = (k, Y) => k * 27 + 26 * ((Y - EJE) / 150) ** 2;

// Los pedazos de cubierta que quedaron aplastados en el piso: [x, y, medio ancho, medio
// largo, giro, papel, tono]. Más hacia los costados que por el medio, por donde pasó.
const PLANCHAS = [];
for (let i = 0; i < 74; i++) {
  const lado = hash(i, 1, 401) < 0.5 ? -1 : 1, lejos = 34 + hash(i, 2, 402) * 96;
  const [p, t] = [['grafito', 2], ['bruma', -2.6], ['oxido', -0.8], ['hierro', 1.6], ['ceniza', -1.8]][Math.floor(hash(i, 3, 403) * 5)];
  PLANCHAS.push([hash(i, 4, 404) * 41 * C, EJE + lado * lejos, 6 + hash(i, 5, 405) * 12, 4 + hash(i, 6, 406) * 7, hash(i, 7, 407) * TAU, p, t + hash(i, 8, 408) * 0.6, i]);
}
const CABLES = [];
for (let i = 0; i < 22; i++) {
  const X = hash(i, 11, 411) * 40 * C, Y = 1.2 * C + hash(i, 12, 412) * 6.6 * C;
  CABLES.push([X, Y, X + 30 + hash(i, 13, 413) * 70, Y + (hash(i, 14, 414) - 0.5) * 50, (hash(i, 15, 415) - 0.5) * 60, ['cian', 'rojo', 'mostaza', 'ceniza'][i % 4]]);
}
const COSTILLAS = [5.3, 13.4, 21.3, 29.4, 37.3];      // dónde lo cruza el armazón de la nave (casillas)

function plancha(g, [cx, cy, a, b, giro, nombre, t, i]) {
  const pts = girado(cx, cy, giro, [-a, -b * 0.8, -a * 0.2, -b, a, -b * 0.7, a * 0.86, b * 0.3, a * 0.95, b, -a * 0.5, b * 0.9, -a * 0.9, b * 0.4]);
  g.save(); g.translate(1.8, 2.2); plano(g, 0, 0, 'rgba(6,4,4,.5)', pts); g.restore();
  cara(g, 0, 0, nombre, t, pts, { dif: 0.9, filo: 0.5 });
  if (a > 11) for (const u of [-0.6, 0, 0.6]) { const [rx, ry] = girado(cx, cy, giro, [a * u, -b * 0.5]); g.fillStyle = 'rgba(8,8,10,.6)'; g.beginPath(); g.arc(rx, ry, 0.9, 0, 7); g.fill(); }
  if (nombre === 'grafito' && i % 3 === 0) {           // le quedó un pedazo de la guía pintada
    const [x0, y0, x1, y1] = girado(cx, cy, giro, [-a * 0.7, b * 0.3, a * 0.6, b * 0.3]);
    trazo(g, papel('mostaza', -0.8), 1.8, () => { g.moveTo(x0, y0); g.lineTo(x1, y1); });
  }
}

function pisoTunel(g, px, py, x, y, s) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    // el material molido: apisonado por el medio, más suelto y rojizo hacia los costados
    const gr = g.createLinearGradient(0, T, 0, 8 * T);
    for (const [p, c] of [[0, '#3f2f27'], [0.2, '#382c27'], [0.36, '#2c2626'], [0.5, '#272325'], [0.64, '#2b2526'], [0.82, '#372b26'], [1, '#3c2d26']]) gr.addColorStop(p, c);
    g.fillStyle = gr; g.fillRect(X, Y, T, T);
    // los surcos: cada anillo dejó el suyo, curvado hacia atrás contra las paredes
    for (let k = Math.floor(X / 27) - 3; k <= (X + T) / 27 + 1; k++) {
      const hondo = 0.62 + hash(k, 1, 421) * 0.38;
      const curva = dx => { g.moveTo(surcoX(k, Y - 4) + dx, Y - 4); for (let i = 0; i <= 6; i++) { const yy = Y - 4 + i * 8; g.lineTo(surcoX(k, yy) + dx + (hash(k, yy, 422) - 0.5) * 1.4, yy); } };
      trazo(g, `rgba(8,5,6,${0.42 * hondo})`, 9, () => curva(0));
      trazo(g, `rgba(8,5,6,${0.5 * hondo})`, 4, () => curva(-1.5));
      trazo(g, `rgba(196,138,104,${0.2 * hondo})`, 1.4, () => curva(5.6));
    }
    for (let i = 0; i < 44; i++) {                       // el grano: gravilla de casco
      const cx = X + hash(x * 47 + i, y, 431) * T, cy = Y + hash(y * 53 + i, x, 432) * T, r = 0.4 + hash(i, x + y * 7, 433) ** 3 * 2.4;
      const n = hash(i, x * 3 + y, 434);
      g.fillStyle = n < 0.45 ? 'rgba(10,8,9,.6)' : n < 0.8 ? papel('teja', -0.6 + n) : papel('ceniza', -2 + n);
      g.beginPath(); g.ellipse(cx, cy, r, r * 0.75, n * 6, 0, 7); g.fill();
    }
    for (const c of COSTILLAS) {                         // el armazón, partido por el medio
      if (Math.abs(c - x - 0.5) > 1.2) continue;
      for (const [y0, y1, corre] of [[0.6 * T, 2.75 * T, 5], [6.35 * T, 8.4 * T, -4]]) {
        const cx = c * T, punta = y0 < EJE ? y1 : y0, base = y0 < EJE ? y0 : y1, sg = Math.sign(punta - base);
        const pts = [cx - 7, base, cx + 7, base, cx + 7 + corre, punta - sg * 9, cx + 2 + corre, punta - sg * 3, cx - 1 + corre, punta - sg * 10, cx - 6 + corre, punta];
        g.save(); g.translate(2.4, 2.6); plano(g, 0, 0, 'rgba(4,3,4,.55)', pts); g.restore();
        cara(g, 0, 0, 'hierro', 1.5, pts, { dif: 1.3, ang: 180, filo: 0.6 });
        for (let q = base + sg * 14; (punta - sg * 16 - q) * sg > 0; q += sg * 16) {
          const k = corre * (q - base) / (punta - base);
          g.fillStyle = 'rgba(10,8,10,.75)'; g.beginPath(); g.arc(cx + k, q, 3, 0, 7); g.fill();
          g.strokeStyle = 'rgba(255,255,255,.1)'; g.lineWidth = 0.7; g.beginPath(); g.arc(cx + k, q, 3.4, 0.5, 2.6); g.stroke();
        }
      }
    }
    for (const p of PLANCHAS) if (Math.abs(p[0] - X - 20) < 44 && Math.abs(p[1] - Y - 20) < 44) plancha(g, p);
    g.lineCap = 'round';
    for (const [x0, y0, x1, y1, vuelo, color] of CABLES) {
      if (x1 < X - 8 || x0 > X + T + 8 || Math.min(y0, y1) - 34 > Y + T || Math.max(y0, y1) + 34 < Y) continue;
      const curva = (dx, dy) => { g.moveTo(x0 + dx, y0 + dy); g.bezierCurveTo(x0 + (x1 - x0) * 0.3 + dx, y0 + vuelo + dy, x0 + (x1 - x0) * 0.7 + dx, y1 - vuelo + dy, x1 + dx, y1 + dy); };
      trazo(g, 'rgba(4,3,4,.6)', 2.8, () => curva(0.8, 1.2));
      trazo(g, '#17161a', 2.2, () => curva(0, 0));
      trazo(g, papel(color, -1.6), 0.8, () => curva(-0.3, -0.5));
    }
    g.lineCap = 'butt';
    sombraDePared(g, X, Y, x, y, s, c => c === '=' || esGrieta(c), 0.6);
  });
  grietaEnElPiso(g, px, py, x, y, s);
}

// La sombra al pie de las paredes.
function sombraDePared(g, X, Y, x, y, s, es, k) {
  for (const [dx, dy, x0, y0, x1, y1] of [[0, -1, X, Y, X, Y + 17], [0, 1, X, Y + T, X, Y + T - 12], [-1, 0, X, Y, X + 14, Y], [1, 0, X + T, Y, X + T - 10, Y]]) {
    if (!es(letra(s, x + dx, y + dy))) continue;
    const gr = g.createLinearGradient(x0, y0, x1, y1);
    gr.addColorStop(0, `rgba(5,4,6,${k})`); gr.addColorStop(1, 'rgba(5,4,6,0)');
    g.fillStyle = gr; g.fillRect(X, Y, T, T);
  }
}

// La pared vista desde arriba: el corte de la nave. Relleno oscuro, y del lado del túnel el
// borde mordido con las capas de la cubierta a la vista.
function paredTunel(g, px, py, x, y, s) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    g.fillStyle = '#17151a'; g.fillRect(X, Y, T, T);
    for (let i = 0; i < 5; i++) {                        // lo que va por dentro: vigas y caños cortados
      const cx = X + hash(x * 5 + i, y, 441) * T, cy = Y + hash(y * 5 + i, x, 442) * T, r = 1.6 + hash(i, x + y, 443) * 3;
      if (hash(i, x * 2 + y, 444) < 0.4) { g.fillStyle = papel('hierro', 0.2); g.beginPath(); g.arc(cx, cy, r, 0, 7); g.fill(); g.fillStyle = '#0b0a0d'; g.beginPath(); g.arc(cx, cy, r * 0.62, 0, 7); g.fill(); }
      else { g.fillStyle = 'rgba(255,240,230,.035)'; g.fillRect(cx - r * 2, cy - 1, r * 4, 2); }
    }
    for (const [dx, dy] of [[0, 1], [0, -1], [1, 0], [-1, 0]]) {
      if (!'~%!'.includes(letra(s, x + dx, y + dy))) continue;
      const borde = (hondo, sal) => {                    // el borde del corte, a hondo píxeles del túnel
        const pts = [];
        for (let i = 0; i <= 8; i++) {
          const a = i * 5, d = hondo + (hash((dx ? Y : X) + a, dx + dy * 3 + (dx ? x : y) * 7, sal) - 0.5) * hondo * 0.6;
          if (dy > 0) pts.push(X + a, Y + T - d); else if (dy < 0) pts.push(X + a, Y + d); else if (dx > 0) pts.push(X + T - d, Y + a); else pts.push(X + d, Y + a);
        }
        if (dy > 0) pts.push(X + T, Y + T + 1, X, Y + T + 1); else if (dy < 0) pts.push(X + T, Y - 1, X, Y - 1); else if (dx > 0) pts.push(X + T + 1, Y + T, X + T + 1, Y); else pts.push(X - 1, Y + T, X - 1, Y);
        return pts;
      };
      plano(g, 0, 0, '#0c0b0e', borde(13, 451));
      plano(g, 0, 0, papel('teja', -1.6), borde(9.5, 452));
      plano(g, 0, 0, papel('oxido', -0.7), borde(5.6, 453));
      plano(g, 0, 0, papel('ceniza', -1.2), borde(2.2, 454));
    }
    if (esGrieta(letra(s, x, y))) return;
  });
}

/* ---------- las grietas ---------- */

// El recorrido de una grieta desde el pie de la pared: una quebrada que se afina, en píxeles
// desde el medio de la casilla de la pared. baja: 1 si entra hacia el sur, -1 hacia el norte.
function quebrada(x, y, baja, largo, corre = 0) {
  const pts = [[(hash(x, y, 461) - 0.5) * 3 + corre, 0]];
  for (let i = 1; i <= 6; i++) pts.push([corre * (1 - i / 9) + (hash(x + i, y, 462) - 0.5) * 17, (largo * i) / 6]);
  return pts.map(([a, b]) => [a, b * baja]);
}

function grietaEnElPiso(g, px, py, x, y, s) {
  for (const dy of [-1, 1]) for (const dx of [-1, 0, 1]) {
    const c = letra(s, x + dx, y + dy);
    if (!esGrieta(c)) continue;
    enCasilla(g, px, py, x, y, () => {
      const baja = -dy, ox = (x + dx) * T + 20, oy = dy < 0 ? y * T : (y + 1) * T, pts = quebrada(x + dx, y + dy, baja, 34);
      const cinta = (ancho, col) => {
        const a = [], b = [];
        pts.forEach(([u, v], i) => { const w = ancho * (1 - i / 6.2) ** 0.8; a.push(ox + u - w, oy + v); b.unshift(oy + v); b.unshift(ox + u + w); });
        const orden = [];
        for (let i = 0; i < b.length; i += 2) orden.push(b[i], b[i + 1]);
        plano(g, 0, 0, col, [...a, ...orden]);
      };
      if (c === '<') {
        cinta(13, 'rgba(120,160,180,.1)');
        cinta(8.4, papel('ceniza', -2.2));
        cinta(6.6, papel('ceniza', -0.4));
        cinta(5.6, '#04060c');
        g.lineCap = 'round';                             // las rajas finas que salen de ella
        for (const i of [1, 2, 3, 4]) {
          const [u, v] = pts[i], sg = i % 2 ? 1 : -1;
          trazo(g, 'rgba(6,8,14,.85)', 1.2, () => { g.moveTo(ox + u, oy + v); g.lineTo(ox + u + sg * 8, oy + v + baja * 3); g.lineTo(ox + u + sg * 13, oy + v + baja * 9); });
          trazo(g, 'rgba(180,210,226,.22)', 0.5, () => { g.moveTo(ox + u, oy + v + 0.9); g.lineTo(ox + u + sg * 8, oy + v + baja * 3 + 0.9); });
        }
        g.lineCap = 'butt';
      } else {                                           // sellada: el cordón de soldadura, todavía tibio
        cinta(7, 'rgba(8,6,8,.5)');
        cinta(4.4, papel('ceniza', -0.6));
        g.lineCap = 'round'; g.lineJoin = 'round';
        const linea = () => pts.slice(0, 6).forEach(([u, v], i) => (i ? g.lineTo(ox + u, oy + v) : g.moveTo(ox + u, oy + v)));
        trazo(g, papel('ambar', -1.2), 3, linea);
        g.setLineDash([1.6, 1.8]); trazo(g, papel('ambar', 1.2), 1.4, linea); g.setLineDash([]);
        g.lineCap = 'butt';
      }
    });
  }
}

// La grieta vista de arriba, en el canto de la pared: un tajo por el que se ve el espacio, o
// la plancha que la cierra. Con relieve el tajo lo arma terreno.gd; aquí va su borde frío.
function grietaEnLaPared(g, px, py, x, y, ch) {
  if (ch === '<') {
    const pts = [20 - 7, 0, 20 + 7, 0, 20 + 4, 10, 20 + 8, 20, 20 + 4.5, 30, 20 + 7, 40, 20 - 6, 40, 20 - 3, 29, 20 - 7, 19, 20 - 3, 9];
    g.save(); g.beginPath(); g.rect(px, py, T, T); g.clip();
    g.strokeStyle = papel('ceniza', -0.4); g.lineWidth = 2.4; g.lineJoin = 'round';
    g.beginPath(); for (let i = 0; i < pts.length; i += 2) g.lineTo(px + pts[i], py + pts[i + 1]); g.closePath(); g.stroke();
    plano(g, px, py, '#03050a', pts);
    g.restore();
    return;
  }
  g.save();                                              // el trazo de la chapa no se le pasa al resto del mapa
  cara(g, px, py, 'ceniza', -1, caja(6, 3, 34, 37), { dif: 0.7, filo: 0.6 });
  g.strokeStyle = papel('ambar', -0.6); g.lineWidth = 2; g.strokeRect(px + 6, py + 3, 28, 34);
  g.strokeStyle = papel('ambar', 1.4); g.lineWidth = 0.8; g.setLineDash([2.2, 1.8]); g.strokeRect(px + 6, py + 3, 28, 34); g.setLineDash([]);
  for (const [a, b] of [[10, 7], [30, 7], [10, 33], [30, 33]]) { g.fillStyle = 'rgba(10,10,14,.6)'; g.beginPath(); g.arc(px + a, py + b, 1.4, 0, 7); g.fill(); }
  g.restore();
}

/* ---------- la sala ---------- */

const CARRIL = [4 * C, 7 * C, 21.4 * C, 10 * C];        // el camino de los carros, hasta la puerta
const BAHIAS = [[8, 1, 11, 4, '02'], [13, 1, 16, 4, '04'], [18.6, 1, 22.6, 5, '06'], [8, 13, 11, 16, '01'], [13, 13, 16, 16, '03'], [18.6, 12, 22.6, 16, '05']];
const COLUMNAS = [[6, 3], [6, 13], [12, 5], [12, 11], [17, 3], [17, 13]];

// Pintura vieja: el mismo trazo, gastado a manchones.
function gastar(g, X, Y, x, y, k = 1) {
  for (let i = 0; i < 16 * k; i++) {
    const cx = X + hash(x * 19 + i, y, 471) * T, cy = Y + hash(y * 23 + i, x, 472) * T;
    g.fillStyle = `rgba(52,57,66,${0.25 + hash(i, x + y, 473) * 0.5})`;
    g.beginPath(); g.ellipse(cx, cy, 0.8 + hash(i, x, 474) * 3.4, 0.5 + hash(i, y, 475) * 1.2, hash(i, x * y, 476) * 3, 0, 7); g.fill();
  }
}

function pisoSala(g, px, py, x, y, s, ch) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    // las planchas: de dos por dos, corridas de una hilera a la otra
    const fj = Math.floor(y / 2), corre = fj % 2, col = Math.floor((x + corre) / 2), tono = 0.95 + (hash(col, fj, 481) - 0.5) * 0.7;
    cara(g, 0, 0, 'hierro', tono, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
    g.lineCap = 'round';                                 // el labrado antideslizante
    for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) {
      const cx = X + 5 + i * 10, cy = Y + 5 + j * 10, a = (i + j) % 2 ? 0.8 : -0.8;
      trazo(g, 'rgba(255,255,255,.06)', 1.3, () => { g.moveTo(cx - Math.cos(a) * 2.6, cy - Math.sin(a) * 2.6); g.lineTo(cx + Math.cos(a) * 2.6, cy + Math.sin(a) * 2.6); });
      trazo(g, 'rgba(0,0,0,.16)', 0.8, () => { g.moveTo(cx - Math.cos(a) * 2.6 + 0.6, cy - Math.sin(a) * 2.6 + 1); g.lineTo(cx + Math.cos(a) * 2.6 + 0.6, cy + Math.sin(a) * 2.6 + 1); });
    }
    g.lineCap = 'butt';
    const izq = (x + corre) % 2 === 0, arr = y % 2 === 0;
    if (izq) { plano(g, 0, 0, 'rgba(6,8,12,.6)', caja(X, Y, X + 1.4, Y + T)); plano(g, 0, 0, 'rgba(255,255,255,.09)', caja(X + 1.4, Y, X + 2.2, Y + T)); }
    if (arr) { plano(g, 0, 0, 'rgba(6,8,12,.6)', caja(X, Y, X + T, Y + 1.4)); plano(g, 0, 0, 'rgba(255,255,255,.09)', caja(X, Y + 1.4, X + T, Y + 2.2)); }
    if (izq && arr) for (const [a, b] of [[6, 6], [74, 6], [6, 74], [74, 74]]) { g.fillStyle = 'rgba(6,8,12,.6)'; g.beginPath(); g.arc(X + a, Y + b, 1.5, 0, 7); g.fill(); }

    // las bahías: un marco fino con las esquinas marcadas y su número
    for (const [bx0, by0, bx1, by1, n] of BAHIAS) {
      const [a, b, c, d] = [bx0 * T + 5, by0 * T + 5, bx1 * T - 5, by1 * T - 5];
      if (X > c + 4 || X + T < a - 4 || Y > d + 4 || Y + T < b - 4) continue;
      g.strokeStyle = 'rgba(193,201,210,.2)'; g.lineWidth = 1.4; g.strokeRect(a, b, c - a, d - b);
      g.fillStyle = 'rgba(205,212,220,.42)';
      for (const [cx, cy, sx, sy] of [[a, b, 1, 1], [c, b, -1, 1], [a, d, 1, -1], [c, d, -1, -1]]) {
        g.fillRect(Math.min(cx, cx + 15 * sx), Math.min(cy, cy + 3 * sy), 15, 3); g.fillRect(Math.min(cx, cx + 3 * sx), Math.min(cy, cy + 15 * sy), 3, 15);
      }
      g.fillStyle = 'rgba(205,212,220,.16)'; g.font = '700 58px "Liberation Sans", Arial, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle';
      g.fillText(n, (a + c) / 2, (b + d) / 2 + 3);
    }
    // el carril: dos bandas mostaza y las flechas que llevan a la puerta
    const [cx0, cy0, cx1, cy1] = CARRIL;
    if (X + T > cx0 && X < cx1 && Y + T > cy0 - 6 && Y < cy1 + 6) {
      g.fillStyle = papel('mostaza', -0.5);
      for (const yy of [cy0 + 2, cy1 - 6.4]) g.fillRect(cx0, yy, cx1 - cx0, 4.4);
      for (let k = 0; k < 5; k++) {
        const fx = cx0 + 66 + k * 142, fy = EJE + 4 * T;
        plano(g, 0, 0, papel('mostaza', -1.1), [fx, fy - 20, fx + 13, fy - 20, fx + 31, fy, fx + 13, fy + 20, fx, fy + 20, fx + 18, fy]);
      }
    }
    // la zona de peligro, delante de la puerta
    const [zx0, zy0, zx1, zy1] = [21.7 * T, 6.75 * T, 24 * T, 10.25 * T];
    if (X + T > zx0 && Y + T > zy0 && Y < zy1) {
      g.save(); g.beginPath(); g.rect(zx0, zy0, zx1 - zx0, zy1 - zy0); g.rect(zx0 + 9, zy0 + 9, zx1 - zx0, zy1 - zy0 - 18); g.clip('evenodd');
      g.fillStyle = papel('mostaza', 0); g.fillRect(zx0, zy0, zx1 - zx0, zy1 - zy0);
      g.fillStyle = '#16181d';
      for (let d = -160; d < 300; d += 17) { g.beginPath(); g.moveTo(zx0 + d, zy1); g.lineTo(zx0 + d + 8.5, zy1); g.lineTo(zx0 + d + 8.5 + 140, zy0); g.lineTo(zx0 + d + 140, zy0); g.fill(); }
      g.restore();
      g.fillStyle = 'rgba(150,54,36,.16)'; g.fillRect(zx0 + 9, zy0 + 9, zx1 - zx0, zy1 - zy0 - 18);
    }
    for (const [ax, ay] of COLUMNAS) {                   // el pie de cada columna: su recuadro, a rayas
      const a = ax * T - 5, b = ay * T - 5, L = T + 10;
      if (X > a + L || X + T < a || Y > b + L || Y + T < b) continue;
      g.save(); g.beginPath(); g.rect(a, b, L, L); g.rect(a + 5, b + 5, L - 10, L - 10); g.clip('evenodd');
      g.fillStyle = papel('mostaza', -0.4); g.fillRect(a, b, L, L);
      g.fillStyle = '#16181d';
      for (let d = -60; d < 60; d += 12) { g.beginPath(); g.moveTo(a + d, b + L); g.lineTo(a + d + 6, b + L); g.lineTo(a + d + 6 + L, b); g.lineTo(a + d + L, b); g.fill(); }
      g.restore();
    }
    gastar(g, X, Y, x, y);
    for (let i = 0; i < 3; i++) {                        // arañazos y manchas de aceite
      if (hash(x + i * 7, y, 491) > 0.4) continue;
      const cx = X + hash(x, y + i, 492) * T, cy = Y + hash(y, x + i, 493) * T, a = (hash(i, x, 494) - 0.5) * 1.2;
      trazo(g, 'rgba(210,220,232,.12)', 0.8, () => { g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * 20, cy + Math.sin(a) * 20); });
    }
    if (hash(x * 3 + 1, y * 5 + 2, 495) < 0.05) {
      const gr = g.createRadialGradient(X + 20, Y + 20, 2, X + 20, Y + 20, 13 + hash(y, x, 496) * 6);
      gr.addColorStop(0, 'rgba(8,8,12,.34)'); gr.addColorStop(0.6, 'rgba(8,8,12,.24)'); gr.addColorStop(1, 'rgba(8,8,12,0)');
      g.fillStyle = gr; g.fillRect(X, Y, T, T);
    }
    if (x === 1 && y >= 6 && y <= 10 || x === 2 && y >= 6 && y <= 10) {   // lo que entró con el perforador: material del túnel
      for (let i = 0; i < 46; i++) {
        const cx = X + hash(x * 47 + i, y, 501) * T, cy = Y + hash(y * 53 + i, x, 502) * T, r = 0.6 + hash(i, x + y, 503) ** 2 * (x === 1 ? 4 : 2.4);
        g.fillStyle = hash(i, y, 504) < 0.5 ? 'rgba(24,18,17,.8)' : papel('teja', -1.2 + hash(i, x, 505)); g.beginPath(); g.ellipse(cx, cy, r, r * 0.7, i, 0, 7); g.fill();
      }
    }
    if (ch === ';') {                                    // el pie de una columna que se vino abajo
      g.lineCap = 'round';
      for (let i = 0; i < 9; i++) {
        const a = (i / 9) * TAU + hash(x, i, 511), r0 = 6, r1 = 15 + hash(y, i, 512) * 10;
        trazo(g, 'rgba(6,8,12,.8)', 1.4, () => { g.moveTo(X + 20 + Math.cos(a) * r0, Y + 20 + Math.sin(a) * r0); g.lineTo(X + 20 + Math.cos(a + 0.2) * r1, Y + 20 + Math.sin(a + 0.2) * r1); });
      }
      g.lineCap = 'butt';
      const gr = g.createRadialGradient(X + 20, Y + 20, 3, X + 20, Y + 20, 24);
      gr.addColorStop(0, 'rgba(8,8,12,.75)'); gr.addColorStop(1, 'rgba(8,8,12,0)');
      g.fillStyle = gr; g.fillRect(X, Y, T, T);
    }
    sombraDePared(g, X, Y, x, y, s, c => '{<>['.includes(c), 0.42);
  });
  grietaEnElPiso(g, px, py, x, y, s);
}

// El mamparo de la sala, visto de arriba: el acero oscuro y un filo de luz hacia adentro.
function mamparoSala(g, px, py, x, y, s) {
  cara(g, px, py, 'grafito', 0.6, caja(0, 0, T, T), { dif: 0, filo: 0 });
  plano(g, px, py, 'rgba(255,255,255,.03)', caja(0, 13, T, 14)); plano(g, px, py, 'rgba(255,255,255,.03)', caja(0, 26, T, 27));
  if ((x + y) % 2) plano(g, px, py, 'rgba(0,0,0,.35)', caja(0, 0, 1, T));
  const dentro = (dx, dy) => ',:|;}@'.includes(letra(s, x + dx, y + dy)) && letra(s, x + dx, y + dy) !== ' ';
  for (const [dx, dy, c0, c1] of [[0, 1, caja(0, 35, T, T), caja(0, 33, T, 35)], [0, -1, caja(0, 0, T, 5), caja(0, 5, T, 7)], [1, 0, caja(35, 0, T, T), caja(33, 0, 35, T)], [-1, 0, caja(0, 0, 5, T), caja(5, 0, 7, T)]]) {
    if (!dentro(dx, dy)) continue;
    plano(g, px, py, papel('blindaje', -0.4), c0);
    plano(g, px, py, papel('mostaza', -0.9), c1);
  }
}

function bocaDelTunel(g, px, py, x, y, s) {
  pisoTunel(g, px, py, x, y, { ...s, tiles: s.tiles.map(r => r.map(c => (c === ':' ? '~' : c))) });
  g.save(); g.beginPath(); g.rect(px, py, T, T); g.clip();   // la cubierta, arrancada hacia adentro
  for (const [hondo, col, sal] of [[13, '#0a090c', 521], [10, papel('oxido', -1.4), 522], [7, papel('hierro', 1.2), 523]]) {
    const pts = [];
    for (let i = 0; i <= 6; i++) pts.push(T - hondo - (hash(y * 6 + i, sal, 3) - 0.5) * 9, (i * T) / 6);
    plano(g, px, py, col, [...pts, T + 1, T, T + 1, 0]);
  }
  g.restore();
}

// La compuerta de servicio, por donde llegan los demás.
function compuertaServicio(g, px, py, x, y, s) {
  cara(g, px, py, 'grafito', 1.4, caja(0, 0, T, T), { dif: 0, filo: 0 });
  plano(g, px, py, papel('hierro', -0.6), caja(letra(s, x - 1, y) === '}' ? 0 : 4, 6, letra(s, x + 1, y) === '}' ? T : 36, 34));
  g.save(); g.beginPath(); g.rect(px, py, T, 5); g.clip();
  g.fillStyle = papel('mostaza', 0); g.fillRect(px, py, T, 5);
  g.fillStyle = '#16181d'; for (let d = -8; d < T; d += 10) { g.beginPath(); g.moveTo(px + d, py + 5); g.lineTo(px + d + 5, py + 5); g.lineTo(px + d + 9, py); g.lineTo(px + d + 4, py); g.fill(); }
  g.restore();
  plano(g, px, py, papel('menta', 0.6), caja(letra(s, x - 1, y) === '}' ? 0 : 8, 18.8, letra(s, x + 1, y) === '}' ? T : 32, 21.2));
}

// La misma compuerta, abierta mientras dura la cuenta para que la antesala se abra al vacío: el
// riel de las hojas, y tres flechas de luz verde hacia afuera (el sur).
function compuertaAbierta(g, px, py, x, y, s) {
  const izq = letra(s, x - 1, y) === 'Ë', der = letra(s, x + 1, y) === 'Ë';
  cara(g, px, py, 'grafito', 0.4, caja(0, 0, T, T), { dif: 0, filo: 0 });
  plano(g, px, py, papel('grafito', 1.4), caja(izq ? 0 : 2.5, 0, der ? T : T - 2.5, T));
  plano(g, px, py, papel('grafito', 0.2), caja(0, 3, T, 5.4));
  plano(g, px, py, 'rgba(200,222,240,.16)', caja(0, 5.4, T, 6));
  for (let i = 0; i < 3; i++) {
    const cy = 8.5 + i * 9.5;
    g.globalAlpha = 0.55 + i * 0.22;
    plano(g, px, py, papel('menta', 0.4), [9, cy, 20, cy + 7, 31, cy, 31, cy + 4.2, 20, cy + 11.2, 9, cy + 4.2]);
    plano(g, px, py, papel('menta', 1.9), [9, cy, 20, cy + 7, 31, cy, 31, cy + 1, 20, cy + 8, 9, cy + 1]);
    g.globalAlpha = 1;
  }
}

export function pintarGarganta(g, px, py, x, y, ch, s) {
  if (ch === '~' || ch === '%' || (ch === '!' && !deSala(s))) pisoTunel(g, px, py, x, y, s);
  else if (ch === '=') paredTunel(g, px, py, x, y, s);
  else if (ch === '<' || ch === '>') { (deSala(s) ? mamparoSala : paredTunel)(g, px, py, x, y, s); grietaEnLaPared(g, px, py, x, y, ch); }
  else if (',|;@$'.includes(ch) || (ch === '!' && deSala(s))) pisoSala(g, px, py, x, y, s, ch);
  else if (ch === '{') mamparoSala(g, px, py, x, y, s);
  else if (ch === '[' || ch === ']') { cara(g, px, py, 'hierro', -1.8, caja(0, 0, T, T), { dif: 0, filo: 0 }); plano(g, px, py, 'rgba(150,54,36,.16)', caja(0, 0, T, T)); }
  else if (ch === ':') bocaDelTunel(g, px, py, x, y, s);
  else if (ch === '}') compuertaServicio(g, px, py, x, y, s);
  else if (ch === 'Ë') compuertaAbierta(g, px, py, x, y, s);
  else return false;
  return true;
}
