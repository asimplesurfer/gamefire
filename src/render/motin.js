// Los papeles de lo que queda de la nave (capítulo 9 de la campaña de la nave, «Mantener encendido»):
// el umbral de la bóveda, la antesala, el pasillo, la sala de la mesa,
// el puente y el pasillo de servicio. Las dos salas que se salvaron en el capítulo 8 llevan el piso, el
// dibujo y el color de siempre (ver salas.js); cuáles son depende de la partida: por eso van aparte, en
// parches (ver tools/godot/arte.mjs), y s.modulos dice cuál pintar en cada lugar.
//
// Con s.adentro pinta el otro mapa del capítulo, el de adentro de la bóveda.
//
// Los pinta pintarNave (nave.js). Lo que tiene volumen (la baliza, la puerta, el timón) son piezas:
// tools/tallas/motin.py y tools/tallas/boveda.py.

import { T, cara, plano, papel } from './tiles.js';
import { hash } from './relieve.js';
import { central, comedor } from './nave.js';
import { COLOR_DE_SALA, PISOS, caja, letra, trazo, enCasilla, sombra, losetas, dibujo, mamparo, sellada } from './salas.js';

const moduloDe = (s, x, y, borde = 0) => (s.modulos || []).find(m => x >= m.x0 - borde && x <= m.x1 + borde && y >= m.y0 - borde && y <= m.y1 + borde);
const puertaDe = (s, x, y) => (s.modulos || []).find(m => m.puerta.some(p => p[0] === x && p[1] === y));

const zona = (x, y) => (x <= 5 ? 'boveda' : x <= 12 && y <= 12 ? 'antesala' : y >= 13 ? 'servicio' : x >= 36 ? 'puente' : x >= 20 && x <= 28 ? 'mesa' : 'pasillo');

// El umbral de la bóveda, en el mapa de la nave: chapa casi negra, con la luz que sale de adentro.
function umbralDeBoveda(g, X, Y, x, y) {
  cara(g, 0, 0, 'grafito', 1.0 + (hash(x, y, 901) - 0.5) * 0.3, caja(X, Y, X + T, Y + T), { dif: 0.1, filo: 0 });
  plano(g, 0, 0, 'rgba(0,0,0,.34)', caja(X, Y, X + T, Y + 0.9)); plano(g, 0, 0, 'rgba(0,0,0,.34)', caja(X, Y, X + 0.9, Y + T));
  const gr = g.createLinearGradient(T, 0, 5 * T, 0);
  gr.addColorStop(0, 'rgba(255,176,84,.42)'); gr.addColorStop(1, 'rgba(255,150,64,0)');
  g.fillStyle = gr; g.fillRect(X, Y, T, T);
}

// Adentro de la bóveda (el segundo mapa, ver src/data/boveda.map.js): la plataforma de la baliza, con los
// anillos que el calor fue quemando alrededor; la pasarela de rejilla que llega hasta ahí; el descanso de
// los cajones, de chapa de carga, y el del rumbo.
const FARO = [12.5, 7.5];
const esPasarela = (x, y) => (x >= 11 && x <= 13 && (y <= 3 || (y >= 11 && y <= 15))) || (y === 7 && ((x >= 6 && x <= 8) || (x >= 16 && x <= 18)));

function adentro(g, X, Y, x, y, s) {
  const cx = FARO[0] * T, cy = FARO[1] * T;
  if (esPasarela(x, y)) {
    const vertical = x >= 11 && x <= 13 && y !== 7;
    plano(g, 0, 0, '#0b0f16', caja(X, Y, X + T, Y + T));
    for (let i = 0; i < 8; i++) {
      const a = i * 5;
      plano(g, 0, 0, papel('grafito', 1.9), vertical ? caja(X, Y + a, X + T, Y + a + 2.6) : caja(X + a, Y, X + a + 2.6, Y + T));
      plano(g, 0, 0, 'rgba(226,236,246,.13)', vertical ? caja(X, Y + a, X + T, Y + a + 0.7) : caja(X + a, Y, X + a + 0.7, Y + T));
    }
    const bordes = vertical ? [[x === 11, [0, 0, 4.4, T], [5.6, 0, 7, T]], [x === 13, [T - 4.4, 0, T, T], [T - 7, 0, T - 5.6, T]]] : [[true, [0, 0, T, 4.4], [0, 5.6, T, 7]], [true, [0, T - 4.4, T, T], [0, T - 7, T, T - 5.6]]];
    for (const [va, a, b] of bordes) {
      if (!va) continue;
      plano(g, 0, 0, papel('grafito', 2.7), caja(X + a[0], Y + a[1], X + a[2], Y + a[3]));
      plano(g, 0, 0, 'rgba(255,190,104,.8)', caja(X + b[0], Y + b[1], X + b[2], Y + b[3]));
    }
    return;
  }
  const carga = x <= 5, rumbo = x >= 19, llegada = y >= 16;
  if (carga) PISOS.carga(g, X, Y, x, y);
  else losetas(g, X, Y, x, y, 'grafito', rumbo ? 2.5 : llegada ? 2.1 : 1.5, { azar: 0.16, brillo: 'rgba(230,240,250,.07)' });
  if (!carga && !rumbo && !llegada) {
    plano(g, 0, 0, 'rgba(6,9,14,.3)', caja(X, Y, X + T, Y + T));
    for (let i = 0; i < 12; i++) {                                     // los anillos, más juntos cerca del pie
      const r = (1.62 + i * 0.3 + i * i * 0.018) * T, k = 0.5 * (1 - i / 14);
      trazo(g, `rgba(255,184,92,${k})`, i % 3 === 0 ? 2.6 : 1, () => g.arc(cx, cy, r, 0, 7));
    }
    for (let i = 0; i < 32; i++) {                                     // y las muescas, como las de un reloj
      const a = (i / 32) * Math.PI * 2, r0 = 2.9 * T, r1 = (i % 4 ? 3.08 : 3.3) * T;
      trazo(g, 'rgba(226,236,246,.26)', i % 4 ? 1 : 2, () => { g.moveTo(cx + Math.cos(a) * r0, cy + Math.sin(a) * r0); g.lineTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1); });
    }
  }
  if (rumbo) for (let i = 0; i < 3; i++) trazo(g, `rgba(116,214,236,${0.3 - i * 0.07})`, 1.4, () => g.arc(21 * T, 7 * T, (1.25 + i * 0.3) * T, 0, 7));
  if (llegada) {
    if (y === 16 && x >= 11 && x <= 13) for (let j = 0; j < 4; j++) plano(g, 0, 0, papel('mostaza', j % 2 ? -0.2 : 0.5), [X + j * 10 + 5, Y + 3, X + j * 10, Y + 9, X + j * 10 + 5, Y + 9, X + j * 10 + 10, Y + 3]);
    if (x === 12 && y === 17) trazo(g, 'rgba(226,236,246,.3)', 3, () => { g.moveTo(X + 8, Y + 26); g.lineTo(X + 20, Y + 12); g.lineTo(X + 32, Y + 26); });
  }
}

// La antesala: chapa de carga, arañada hacia la puerta, con la raya que no había que pasar.
function antesala(g, X, Y, x, y) {
  PISOS.carga(g, X, Y, x, y);
  for (let i = 0; i < 3; i++) {
    if (hash(x * 3 + i, y, 902) > 0.44) continue;
    const a = X + hash(x, y * 3 + i, 903) * T, b = Y + hash(y, x * 3 + i, 904) * T, l = 10 + hash(i, x + y, 905) * 18;
    trazo(g, 'rgba(206,220,234,.17)', 1, () => { g.moveTo(a, b); g.lineTo(a - l, b + (hash(x, i, 906) - 0.5) * 9); });
  }
  if (x === 7 && y >= 6 && y <= 10) for (let j = 0; j < 4; j++) plano(g, 0, 0, papel('mostaza', j % 2 ? -0.2 : 0.5), [X + 3, Y + j * 10 + 5, X + 9, Y + j * 10, X + 9, Y + j * 10 + 5, X + 3, Y + j * 10 + 10]);
}

// La sala de la mesa: madera en el medio, debajo de donde se comía, y chapa alrededor.
function mesa(g, X, Y, x, y) {
  if (x >= 22 && x <= 26 && y >= 6 && y <= 10) {
    comedor(g, X, Y, x, y);
    for (const [a, b, q] of [[x === 22, 0, [0, 0, 2.2, T]], [x === 26, 0, [T - 2.2, 0, T, T]], [y === 6, 0, [0, 0, T, 2.2]], [y === 10, 0, [0, T - 2.2, T, T]]]) if (a) plano(g, 0, 0, papel('bruma', 0.2), caja(X + q[0], Y + q[1], X + q[2], Y + q[3]));
  } else losetas(g, X, Y, x, y, 'grafito', 2.7, { azar: 0.2, brillo: 'rgba(230,240,250,.08)' });
}

// El pasillo central y el puente: los del resto de la nave, con sus líneas.
function pasillo(g, X, Y, x, y, donde) {
  central(g, X, Y, x, y, null);
  if (donde === 'puente') {
    plano(g, 0, 0, 'rgba(40,66,88,.3)', caja(X, Y, X + T, Y + T));
    const cx = 41.5 * T, cy = 8.5 * T;                                  // los arcos del puesto de mando
    for (const r of [1.7, 2.9]) trazo(g, 'rgba(90,206,232,.3)', 1.6, () => g.arc(cx, cy, r * T, Math.PI * 0.62, Math.PI * 1.38));
    return;
  }
  for (const [fila, b] of [[7, Y + 5.6], [9, Y + T - 7.4]]) {
    if (y !== fila) continue;
    plano(g, 0, 0, papel('mostaza', 0.3), caja(X, b, X + T, b + 1.8)); plano(g, 0, 0, 'rgba(255,240,190,.2)', caja(X, b, X + T, b + 0.5));
  }
  if (y === 8 && x % 5 === 2) {                                         // la flecha, hacia el puente
    const cy = Y + T / 2;
    g.fillStyle = 'rgba(222,232,242,.18)'; g.beginPath(); g.moveTo(X + 10, cy - 11); g.lineTo(X + 22, cy); g.lineTo(X + 10, cy + 11); g.lineTo(X + 16, cy + 11); g.lineTo(X + 29, cy); g.lineTo(X + 16, cy - 11); g.fill();
  }
}

// El pasillo de servicio: rejilla sobre los caños, angosto y sin pintar.
function servicio(g, X, Y, x, y) {
  plano(g, 0, 0, '#0a0e15', caja(X, Y, X + T, Y + T));
  for (const [c, a, k] of [['bruma', 7, -1.2], ['oxido', 22, -0.6], ['bruma', 30, -1.8]]) { plano(g, 0, 0, papel(c, k), caja(X, Y + a, X + T, Y + a + 4.5)); plano(g, 0, 0, 'rgba(255,255,255,.16)', caja(X, Y + a + 0.7, X + T, Y + a + 1.5)); }
  for (let i = 0; i < 5; i++) {
    plano(g, 0, 0, papel('grafito', 2.0), caja(X, Y + i * 8, X + T, Y + i * 8 + 2)); plano(g, 0, 0, 'rgba(220,232,244,.12)', caja(X, Y + i * 8, X + T, Y + i * 8 + 0.6));
    plano(g, 0, 0, papel('grafito', 2.4), caja(X + i * 8, Y, X + i * 8 + 2, Y + T)); plano(g, 0, 0, 'rgba(220,232,244,.12)', caja(X + i * 8, Y, X + i * 8 + 0.6, Y + T));
  }
  if (x % 4 === 0) plano(g, 0, 0, papel('grafito', 2.9), caja(X, Y, X + 4, Y + T));
}

function piso(g, px, py, x, y, s) {
  const m = moduloDe(s, x, y);
  enCasilla(g, px, py, x, y, (X, Y) => {
    if (s.adentro) { adentro(g, X, Y, x, y, s); return; }
    if (m) {
      PISOS[m.id](g, X, Y, x, y);
      dibujo(g, X, Y, m, [(m.x0 + m.x1 + 1) / 2, m.y0 + 2]);
    } else {
      const donde = zona(x, y);
      if (donde === 'boveda') umbralDeBoveda(g, X, Y, x, y);
      else if (donde === 'antesala') antesala(g, X, Y, x, y);
      else if (donde === 'mesa') mesa(g, X, Y, x, y);
      else if (donde === 'servicio') servicio(g, X, Y, x, y);
      else pasillo(g, X, Y, x, y, donde);
    }
    sombra(g, X, Y, x, y, s, m ? 0.34 : 0.3);
  });
}

// El umbral de una sala: una plancha lisa con la franja de su color. Es la puerta que el enjambre no pasa.
function umbral(g, px, py, x, y, s) {
  const m = puertaDe(s, x, y);
  enCasilla(g, px, py, x, y, (X, Y) => {
    cara(g, 0, 0, 'grafito', 2.3, caja(X, Y, X + T, Y + T), { dif: 0.2, filo: 0 });
    for (let i = 0; i < 5; i++) plano(g, 0, 0, 'rgba(210,224,238,.1)', caja(X, Y + 12 + i * 3.6, X + T, Y + 13.2 + i * 3.6));
    for (const b of [Y + 3, Y + T - 7]) { plano(g, 0, 0, COLOR_DE_SALA[m ? m.id : 'taller'], caja(X, b, X + T, b + 4)); plano(g, 0, 0, 'rgba(255,255,255,.22)', caja(X, b, X + T, b + 0.8)); }
  });
}

export function pintarMotin(g, px, py, x, y, ch, s) {
  if (ch === 'ù' || ch === 'ä') mamparo(g, px, py, x, y, s, moduloDe(s, x, y, 1) || null);
  else if (ch === 'ç') umbral(g, px, py, x, y, s);
  else if (ch === 'û') sellada(g, px, py, x, y);
  else if ('àâêôÇðÞÐ'.includes(ch)) piso(g, px, py, x, y, s);
  else return false;
  return true;
}
