// Las salas de la nave en corte (el capítulo 9 de la campaña de la nave, ver motin.js): el piso de cada
// una, con su dibujo pintado adentro, del color de su franja en los mamparos (muros.js): así se sabe
// cuál es sin ningún cartel. Los muebles son piezas: tools/tallas/peso.py.

import { T, cara, plano, papel } from './tiles.js';
import { hash } from './relieve.js';
import { central, comedor } from './nave.js';

export const caja = (x0, y0, x1, y1) => [x0, y0, x1, y0, x1, y1, x0, y1];
export const letra = (s, x, y) => (y >= 0 && y < s.h && x >= 0 && x < s.w ? s.tiles[y][x] : ' ');
export const trazo = (g, color, ancho, fn) => { g.strokeStyle = color; g.lineWidth = ancho; g.beginPath(); fn(); g.stroke(); };
const DIRS = [[0, -1], [1, 0], [0, 1], [-1, 0]];
const PARED = 'ùûä';

// El color de cada sala: el de su franja, y el de su dibujo en el piso.
export const COLOR_DE_SALA = { carga: '#d9824a', taller: '#c99a34', enfermeria: '#35a98a', despensa: '#86a84e', dormitorio: '#6f93c4', comedor: '#c9705a' };

export function enCasilla(g, px, py, x, y, fn) {
  g.save();
  g.beginPath(); g.rect(px, py, T, T); g.clip();
  g.translate(px - x * T, py - y * T);
  fn(x * T, y * T);
  g.restore();
}

export function sombra(g, X, Y, x, y, s, k) {
  for (const [dx, dy] of DIRS) {
    if (!PARED.includes(letra(s, x + dx, y + dy))) continue;
    const cx = X + T / 2 + dx * T / 2, cy = Y + T / 2 + dy * T / 2, gr = g.createLinearGradient(cx, cy, cx - dx * 15, cy - dy * 15);
    gr.addColorStop(0, `rgba(5,8,15,${k})`); gr.addColorStop(1, 'rgba(5,8,15,0)');
    g.fillStyle = gr; g.fillRect(X, Y, T, T);
  }
}

// Losetas de lado casillas, con su junta: la base de casi todas las salas.
export function losetas(g, X, Y, x, y, nombre, t, { lado = 1, azar = 0.3, junta = 'rgba(6,9,15,.42)', brillo = 'rgba(255,255,255,.14)' } = {}) {
  const n = Math.round(1 / lado), L = T / n;
  for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) {
    const a = X + i * L, b = Y + j * L;
    cara(g, 0, 0, nombre, t + (hash(x * n + i, y * n + j, 801) - 0.5) * azar * 2, caja(a, b, a + L, b + L), { dif: 0.18, filo: 0 });
    plano(g, 0, 0, junta, caja(a, b, a + L, b + 0.8)); plano(g, 0, 0, junta, caja(a, b, a + 0.8, b + L));
    plano(g, 0, 0, brillo, caja(a + 0.8, b + 0.8, a + L, b + 1.3)); plano(g, 0, 0, brillo, caja(a + 0.8, b + 0.8, a + 1.3, b + L));
  }
}

export const PISOS = {
  // chapa labrada, con las correderas por donde entra la carga
  carga(g, X, Y, x, y) {
    cara(g, 0, 0, 'pizarra', 1.0 + (hash(x >> 1, y >> 1, 802) - 0.5) * 0.5, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
    g.lineCap = 'round';
    for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) {
      const cx = X + 5 + i * 10, cy = Y + 5 + j * 10, a = (i + j) % 2 ? 0.7 : -0.7, c = Math.cos(a) * 2.4, n = Math.sin(a) * 2.4;
      trazo(g, 'rgba(6,9,15,.34)', 1.1, () => { g.moveTo(cx - c + 0.5, cy - n + 0.9); g.lineTo(cx + c + 0.5, cy + n + 0.9); });
      trazo(g, 'rgba(190,214,236,.16)', 1.1, () => { g.moveTo(cx - c, cy - n); g.lineTo(cx + c, cy + n); });
    }
    g.lineCap = 'butt';
    if (x % 2 === 0) plano(g, 0, 0, 'rgba(4,6,11,.5)', caja(X, Y, X + 1.2, Y + T));
    if (y % 2 === 0) plano(g, 0, 0, 'rgba(4,6,11,.5)', caja(X, Y, X + T, Y + 1.2));
  },
  // goma oscura con manchas de aceite
  taller(g, X, Y, x, y) {
    losetas(g, X, Y, x, y, 'grafito', 2.0, { azar: 0.25, brillo: 'rgba(255,246,226,.06)' });
    for (let i = 0; i < 2; i++) {
      if (hash(x + i * 9, y, 803) > 0.3) continue;
      const cx = X + hash(x, y + i, 804) * T, cy = Y + hash(y, x + i, 805) * T, r = 6 + hash(x, y, 806) * 9, gr = g.createRadialGradient(cx, cy, 1, cx, cy, r);
      gr.addColorStop(0, 'rgba(8,8,10,.42)'); gr.addColorStop(0.7, 'rgba(8,8,10,.24)'); gr.addColorStop(1, 'rgba(8,8,10,0)');
      g.fillStyle = gr; g.fillRect(X, Y, T, T);
    }
  },
  enfermeria(g, X, Y, x, y) { losetas(g, X, Y, x, y, 'perla', 0.35, { lado: 0.5, azar: 0.16, junta: 'rgba(40,70,78,.26)', brillo: 'rgba(255,255,255,.4)' }); },
  despensa(g, X, Y, x, y) { losetas(g, X, Y, x, y, 'bruma', -0.7, { lado: 0.5, azar: 0.34, junta: 'rgba(20,28,24,.4)', brillo: 'rgba(240,255,230,.12)' }); plano(g, 0, 0, 'rgba(112,128,70,.16)', caja(X, Y, X + T, Y + T)); },
  // alfombra, en tiras
  dormitorio(g, X, Y, x, y) {
    cara(g, 0, 0, 'pizarra', 2.5 + (hash(x, 0, 807) - 0.5) * 0.3, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
    for (let i = 0; i < 20; i++) { plano(g, 0, 0, `rgba(${i % 2 ? '10,14,26' : '196,214,240'},${0.05 + hash(x * 20 + i, y, 808) * 0.07})`, caja(X + i * 2, Y, X + i * 2 + 1, Y + T)); }
    plano(g, 0, 0, 'rgba(8,12,22,.34)', caja(X, Y, X + 0.9, Y + T));
  },
  comedor(g, X, Y, x, y) { comedor(g, X, Y, x, y); }
};

/* ---------- el dibujo de cada sala ---------- */

// Cada uno entra en un cuadrado de -1 a 1, con una sola tinta.
const DIBUJOS = {
  carga(g) {
    g.strokeRect(-0.72, -0.34, 1.44, 1.06);
    g.beginPath(); g.moveTo(-0.72, -0.34); g.lineTo(-0.42, -0.78); g.lineTo(0.42, -0.78); g.lineTo(0.72, -0.34); g.moveTo(0, -0.78); g.lineTo(0, 0.1); g.stroke();
  },
  taller(g) {
    g.save(); g.rotate(0.78);
    g.beginPath(); g.arc(0, -0.62, 0.36, -0.9, Math.PI + 0.9); g.stroke();
    g.beginPath(); g.moveTo(-0.15, -0.3); g.lineTo(-0.15, 0.86); g.lineTo(0.15, 0.86); g.lineTo(0.15, -0.3); g.stroke();
    g.restore();
  },
  enfermeria(g) { g.beginPath(); for (const [x, y] of [[-0.26, -0.8], [0.26, -0.8], [0.26, -0.26], [0.8, -0.26], [0.8, 0.26], [0.26, 0.26], [0.26, 0.8], [-0.26, 0.8], [-0.26, 0.26], [-0.8, 0.26], [-0.8, -0.26], [-0.26, -0.26]]) g.lineTo(x, y); g.closePath(); g.fill(); },
  despensa(g) {
    g.beginPath(); g.moveTo(0, 0.86); g.lineTo(0, -0.6); g.stroke();
    for (let i = 0; i < 4; i++) for (const l of [-1, 1]) { g.beginPath(); g.ellipse(l * 0.25, -0.34 + i * 0.3, 0.28, 0.12, l * -0.7, 0, 7); g.fill(); }
    g.beginPath(); g.ellipse(0, -0.72, 0.12, 0.24, 0, 0, 7); g.fill();
  },
  dormitorio(g) {
    g.beginPath(); g.moveTo(-0.84, -0.6); g.lineTo(-0.84, 0.66); g.moveTo(-0.84, 0.3); g.lineTo(0.84, 0.3); g.moveTo(0.84, -0.06); g.lineTo(0.84, 0.66); g.stroke();
    g.beginPath(); g.roundRect(-0.64, -0.16, 0.44, 0.3, 0.1); g.fill();
    g.beginPath(); g.roundRect(-0.1, -0.16, 0.86, 0.3, 0.06); g.fill();
  },
  comedor(g) {
    g.beginPath(); g.moveTo(-0.42, 0.84); g.lineTo(-0.42, -0.8); g.moveTo(-0.66, -0.8); g.lineTo(-0.66, -0.34); g.quadraticCurveTo(-0.66, -0.12, -0.42, -0.12); g.quadraticCurveTo(-0.18, -0.12, -0.18, -0.34); g.lineTo(-0.18, -0.8); g.stroke();
    g.beginPath(); g.moveTo(0.34, 0.84); g.lineTo(0.34, -0.8); g.quadraticCurveTo(0.74, -0.5, 0.7, 0.08); g.lineTo(0.34, 0.08); g.stroke();
  }
};

const TAMANIO = { despensa: 0.44, comedor: 0.72 };

export function dibujo(g, X, Y, sala, donde) {
  const [cx, cy] = donde, r = (TAMANIO[sala.id] || 0.86) * T;
  if (Math.abs(X + T / 2 - cx * T) > r + T || Math.abs(Y + T / 2 - cy * T) > r + T) return;
  g.save();
  g.translate(cx * T, cy * T);
  g.globalAlpha = sala.id === 'enfermeria' ? 0.62 : 0.56;
  g.scale(r, r);
  g.strokeStyle = g.fillStyle = COLOR_DE_SALA[sala.id]; g.lineWidth = 0.13; g.lineJoin = g.lineCap = 'round';
  DIBUJOS[sala.id](g);
  g.restore();
}

export function mamparo(g, px, py, x, y, s, r) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    cara(g, 0, 0, 'grafito', 1.1, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
    if ((x + y) % 2) plano(g, 0, 0, 'rgba(0,0,0,.28)', caja(X, Y, X + 1, Y + T));
    for (const [a, b] of DIRS) {
      const c = letra(s, x + a, y + b);
      if (c === ' ' || PARED.includes(c)) continue;
      const q = k => (a ? caja(X + (a > 0 ? T - k : 0), Y, X + (a > 0 ? T : k), Y + T) : caja(X, Y + (b > 0 ? T - k : 0), X + T, Y + (b > 0 ? T : k)));
      plano(g, 0, 0, papel('bruma', 0.4), q(6));
      if (r && 'âêôèç'.includes(c)) plano(g, 0, 0, COLOR_DE_SALA[r.id], q(2.4));
    }
  });
}

// La puerta, sellada: dos hojas encontradas y la barra que las traba.
export function sellada(g, px, py, x, y) {
  enCasilla(g, px, py, x, y, (X, Y) => {
    cara(g, 0, 0, 'grafito', 1.4, caja(X, Y, X + T, Y + T), { dif: 0, filo: 0 });
    plano(g, 0, 0, papel('bruma', -0.6), caja(X, Y + 8, X + T, Y + T - 8));
    plano(g, 0, 0, papel('mostaza', 0.3), caja(X, Y + 18.6, X + T, Y + 21.4));
  });
}
