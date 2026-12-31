// Las insignias de las habilidades (godot/art/insignias/<habilidad>.webp): una medalla hexagonal
// de esmalte, con el dibujo en relieve de lo que hace cada una. El color del esmalte dice de qué
// tipo es (tipo, en SKILLS de src/data/classes.js): ataque, defensa, apoyo, movimiento u oficio.
//
//   node tools/arte/insignias.mjs                 todas (necesita Playwright)
//   node tools/arte/insignias.mjs --hoja h.png    además, una lámina con todas para mirarlas
//
// Cada dibujo es un SVG en un cuadro de −50 a 50, con la luz de arriba a la izquierda. Usa pocos
// tonos: c, el metal claro; s, el metal en sombra; a, el color de su tipo, encendido; o, un hueco
// oscuro.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
import { SKILLS } from '../../src/data/classes.js';

const raiz = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
const salida = path.join(raiz, 'godot/art/insignias');
const LADO = 224;

// tipo -> esmalte del centro, esmalte del borde, color encendido
const ESMALTE = {
  ataque: ['#94372f', '#34100f', '#ffb28a'],
  defensa: ['#2f5c97', '#0f1c33', '#9fd0ff'],
  apoyo: ['#23795f', '#0a2620', '#97f0c4'],
  movimiento: ['#97701f', '#33230a', '#ffe08a'],
  oficio: ['#64489a', '#1d1433', '#d4bcff']
};

/* ---------- las formas que se repiten ---------- */

const P = (d, clase, extra = '') => `<path d="${d}" class="${clase}" ${extra}/>`;
const G = (t, ...hijos) => `<g transform="${t}">${hijos.join('')}</g>`;
const mov = (x, y, k = 1, g = 0) => `translate(${x} ${y}) rotate(${g}) scale(${k})`;
const linea = (d, clase, w, extra = '') => `<path d="${d}" class="t${clase}" stroke-width="${w}" ${extra}/>`;
const disco = (x, y, r, clase) => `<circle cx="${x}" cy="${y}" r="${r}" class="${clase}"/>`;
const aro = (x, y, r, clase, w, extra = '') => `<circle cx="${x}" cy="${y}" r="${r}" class="t${clase}" stroke-width="${w}" ${extra}/>`;

// Una espada con la punta arriba: la hoja en dos caras, la guarda y el puño. Mide 64 de alto.
const espada = (hoja = 'c', cara = 's', guarda = 'a') =>
  P('M0 -36 L6 -26 L6 12 L0 12 Z', hoja) + P('M0 -36 L-6 -26 L-6 12 L0 12 Z', cara) +
  P('M-14 12 L14 12 L12 18 L-12 18 Z', guarda) + P('M-3 18 L3 18 L3 28 L-3 28 Z', 's') + disco(0, 30, 4, guarda);
// Una lanza con la punta arriba, desde y0 hasta la punta.
const lanza = (largo = 70) =>
  P(`M-2.2 ${largo / 2} L2.2 ${largo / 2} L2.2 ${-largo / 2 + 18} L-2.2 ${-largo / 2 + 18} Z`, 's') +
  P(`M0 ${-largo / 2 - 8} L8 ${-largo / 2 + 12} L0 ${-largo / 2 + 22} Z`, 'c') + P(`M0 ${-largo / 2 - 8} L-8 ${-largo / 2 + 12} L0 ${-largo / 2 + 22} Z`, 's') +
  P(`M-6 ${-largo / 2 + 20} L6 ${-largo / 2 + 20} L6 ${-largo / 2 + 25} L-6 ${-largo / 2 + 25} Z`, 'a');
// Un escudo de dos caras.
const escudo = (izq = 'c', der = 's') =>
  P('M0 -34 L-28 -24 L-28 2 C-28 18 -14 29 0 36 Z', izq) + P('M0 -34 L28 -24 L28 2 C28 18 14 29 0 36 Z', der);
// Un tripulante: el casco con su visor y los hombros.
const gente = (casco = 'c', cuerpo = 's', visor = 'o') =>
  P('M-17 24 C-17 10 -9 5 0 5 C9 5 17 10 17 24 Z', cuerpo) + `<rect x="-12.5" y="-20" width="25" height="24" rx="10.5" class="${casco}"/>` + `<rect x="-8.5" y="-12" width="17" height="10" rx="4.2" class="${visor}"/>`;
const corazon = clase => P('M0 30 C-34 8 -34 -26 -14 -26 C-6 -26 -2 -21 0 -15 C2 -21 6 -26 14 -26 C34 -26 34 8 0 30 Z', clase);
const cruz = (l, g, clase) => P(`M${-g} ${-l} L${g} ${-l} L${g} ${-g} L${l} ${-g} L${l} ${g} L${g} ${g} L${g} ${l} L${-g} ${l} L${-g} ${g} L${-l} ${g} L${-l} ${-g} L${-g} ${-g} Z`, clase);
const punta = (x, y, g, clase = 'a', k = 1) => G(mov(x, y, k, g), P('M0 -9 L10 6 L0 2 L-10 6 Z', clase));      // la punta de una flecha
const galon = (x, y, k = 1, clase = 'a') => G(mov(x, y, k), P('M-9 -16 L0 -16 L11 0 L0 16 L-9 16 L2 0 Z', clase));
const chispa = (x, y, k = 1, clase = 'a', g = 0) => G(mov(x, y, k, g), P('M0 -14 L3 -3 L14 0 L3 3 L0 14 L-3 3 L-14 0 L-3 -3 Z', clase));
const gota = (x, y, k = 1, clase = 'a') => G(mov(x, y, k), P('M0 -13 C6 -4 9 0 9 5 A9 9 0 0 1 -9 5 C-9 0 -6 -4 0 -13 Z', clase));
const burbuja = (x, y, r, w = 3) => disco(x, y, r, 'v') + aro(x, y, r, 'a', w) + linea(`M${x - r * 0.66} ${y - r * 0.18} A${r * 0.7} ${r * 0.7} 0 0 1 ${x - r * 0.12} ${y - r * 0.68}`, 'c', w * 0.9);
const garra = clase => P('M-16 24 C-24 4 -14 -16 8 -28 C2 -12 4 -2 16 2 C4 4 -4 12 -16 24 Z', clase);

// Un gancho de carga colgado de su argolla (la argolla en 0 -26; la punta, a la izquierda).
const gancho = (clase = 'c', aroClase = 's') => aro(0, -22, 6.5, aroClase, 4.4) + linea('M0 -14 L0 -2 C0 6 15 5 15 18 A15 15 0 0 1 -15 18', clase, 8) + P('M-21 20 L-9 20 L-15 5 Z', clase);
// Una cadena derecha: eslabones de frente y de canto, uno sí y uno no.
const cadena = (n, paso = 12) => Array.from({ length: n }, (_, i) => i % 2 ? linea(`M${i * paso - 6.5} 0 L${i * paso + 6.5} 0`, 's', 4.6) : `<rect x="${i * paso - 8}" y="-5" width="16" height="10" rx="5" class="tc" stroke-width="3.8"/>`).join('');
// Una carga: tres barras atadas con cinta, y el detonador encima con su testigo.
const bomba = (barra = 'c', cinta = 's', luz = 'a') => [-15, 0, 15].map(x => `<rect x="${x - 6.6}" y="-13" width="13.2" height="32" rx="3" class="${barra}"/>`).join('') + `<rect x="-24" y="-4" width="48" height="13" rx="2" class="${cinta}"/>` + disco(0, 2.5, 4.4, luz);
// El escudo de abordaje: alto, de cantos rectos, con su mirilla.
const paves = (izq = 'c', der = 's') => P('M0 -38 L-19 -34 L-23 -26 L-23 26 L-17 35 L0 38 Z', izq) + P('M0 -38 L19 -34 L23 -26 L23 26 L17 35 L0 38 Z', der) + P('M-14 -21 L14 -21 L14 -13 L-14 -13 Z', 'o');

/* ---------- los dibujos ---------- */

const DIBUJO = {
  // capitán
  mando: () => G(mov(0, 8, 1.15), gente()) + [[26, 5], [37, 3.6]].map(([r, w]) => linea(`M${-r} ${-14 - r * 0.42} A${r * 1.1} ${r * 1.1} 0 0 0 ${-r} ${-14 + r * 0.62}`, 'a', w) + linea(`M${r} ${-14 - r * 0.42} A${r * 1.1} ${r * 1.1} 0 0 1 ${r} ${-14 + r * 0.62}`, 'a', w)).join('') + chispa(0, -36, 0.72),
  guardia: () => G(mov(-15, -6, 0.82), escudo('s', 'n')) + G(mov(12, 5, 0.96), escudo()) + G(mov(12, 5, 0.96), P('M0 -18 L14 -13 L14 2 C14 10 7 16 0 20 Z', 'a')),
  temple: () => corazon('n') + `<clipPath id="medio"><path d="M-50 2 L-20 -4 L-6 6 L8 -4 L22 5 L50 0 L50 50 L-50 50 Z"/></clipPath><g clip-path="url(#medio)">${corazon('a')}</g>` + corazon('b') + G(mov(0, -4, 1.12, 38), espada('c', 's', 'c')),
  aplomo: () => linea('M0 -46 L0 -20', 's', 2.6) + disco(0, -44, 4, 'c') + P('M-12 -22 L12 -22 L17 -6 L0 34 Z', 'c') + P('M0 -22 L12 -22 L17 -6 L0 34 Z', 's') + P('M-13 -26 L13 -26 L13 -19 L-13 -19 Z', 'a') + linea('M-40 38 L-10 38 M10 38 L40 38', 'a', 4) + linea('M-34 4 L-24 4 M24 4 L34 4', 'a', 3.4),
  avance: () => linea('M-28 -36 L-28 40', 's', 4.6) + disco(-28, -39, 4.4, 'a') + P('M-26 -34 L34 -34 L20 -16 L34 2 L-26 2 Z', 'c') + P('M-26 -16 L20 -16 L34 2 L-26 2 Z', 's') + galon(-8, -16, 0.62) + galon(8, -16, 0.62) + linea('M-10 24 L26 24', 'a', 5) + punta(32, 24, 90, 'a', 0.95),
  vigor: () => G(mov(0, 1, 1.18), corazon('c') + P('M0 30 C34 8 34 -26 14 -26 C6 -26 2 -21 0 -15 Z', 's')) + cruz(13, 4.4, 'e'),
  // segundo
  anticipo: () => G(mov(4, 4, 1.06, 46), espada('n', 'n', 'n')) + G(mov(-2, 0, 1.16, -42), espada()) + chispa(-24, -26, 1.05) + chispa(-24, -26, 0.5, 'c'),
  cobertura: () => G(mov(-14, 21, 0.72), gente('s', 'n')) + G(mov(14, 21, 0.72), gente('s', 'n')) + P('M-40 14 C-40 -18 -22 -34 0 -38 C22 -34 40 -18 40 14 L31 14 C31 -10 18 -23 0 -27 C-18 -23 -31 -10 -31 14 Z', 'c') + P('M0 -38 C22 -34 40 -18 40 14 L31 14 C31 -10 18 -23 0 -27 Z', 's') + P('M0 -38 L7 -31 L0 -23 L-7 -31 Z', 'a'),
  empuje: () => G(mov(22, 4, 0.94), gente('s', 'n')) + P('M-42 -9 L-8 -9 L-8 -22 L12 2 L-8 26 L-8 13 L-42 13 Z', 'c') + P('M-42 2 L12 2 L-8 26 L-8 13 L-42 13 Z', 's') + linea('M-36 -24 L-20 -24 M-30 28 L-18 28', 'a', 4) + linea('M42 -12 L42 16', 'a', 4),
  zancada: () => P('M-16 -34 L8 -34 L8 0 C12 8 30 8 34 18 L34 24 L-16 24 Z', 'c') + P('M-4 -34 L8 -34 L8 0 C12 8 30 8 34 18 L34 24 L6 24 C2 10 -4 2 -4 -10 Z', 's') + P('M-18 24 L36 24 L36 31 L-18 31 Z', 'a') + P('M-18 -36 L10 -36 L10 -28 L-18 -28 Z', 'a') + linea('M-42 -18 L-25 -18 M-46 0 L-25 0 M-40 17 L-25 17', 'a', 4.4),
  remate: () => aro(0, 2, 32, 'a', 5.4, 'stroke-dasharray="150 52" transform="rotate(-62 0 2)"') + punta(9.5, -29, 80, 'a', 1.12) + G(mov(0, 2, 1.04, 180), espada('s', 'c', 'c')),
  punteria: () => aro(0, 0, 30, 'c', 4.6) + aro(0, 0, 16, 's', 3.4) + linea('M0 -44 L0 -22 M0 22 L0 44 M-44 0 L-22 0 M22 0 L44 0', 'c', 4.6) + disco(0, 0, 6.4, 'a'),
  // médica
  curaPropia: () => aro(0, 0, 34, 'a', 5, 'stroke-dasharray="176 38" transform="rotate(-70 0 0)"') + punta(8, -33.5, 78, 'a', 1.08) + cruz(20, 7.4, 'c') + P('M0 0 L20 -7.4 L20 7.4 L7.4 7.4 L7.4 20 L-7.4 20 Z', 's'),
  curaFuerte: () => [0, 45, 90, 135, 180, 225, 270, 315].map(g => G(mov(0, 0, 1, g + 22.5), P('M-2.6 -30 L2.6 -30 L1.4 -43 L-1.4 -43 Z', 'a'))).join('') + cruz(27, 10, 'c') + P('M0 0 L27 -10 L27 10 L10 10 L10 27 L-10 27 Z', 's'),
  curaYPaso: () => G(mov(-14, 0, 1), cruz(23, 8.4, 'c') + P('M0 0 L23 -8.4 L23 8.4 L8.4 8.4 L8.4 23 L-8.4 23 Z', 's')) + galon(20, 0, 1.06) + galon(36, 0, 1.06),
  cuidado: () => G(mov(-21, 20, 0.86), gente('c', 's')) + G(mov(21, 20, 0.86), gente('c', 's')) + G(mov(0, -21, 0.62), corazon('a')) + G(mov(0, -22, 1), cruz(8, 2.8, 'c')),
  alcance: () => P('M-40 -14 L6 -14 L6 -2 L-18 -2 L-22 24 L-36 24 L-32 -2 L-40 -2 Z', 'c') + P('M-40 -7 L6 -7 L6 -2 L-18 -2 L-22 24 L-29 24 L-25 -2 L-40 -2 Z', 's') + linea('M12 -8 L20 -8 M25 -8 L32 -8', 'a', 5) + aro(39, -8, 6, 'a', 3.6) + disco(39, -8, 2, 'c'),
  reflejos: () => P('M8 -42 L-20 4 L-3 4 L-10 40 L22 -10 L4 -10 L14 -42 Z', 'c') + P('M14 -42 L4 -10 L22 -10 L-10 40 L1 -2 L-8 -2 Z', 's') + linea('M-42 -16 L-24 -16 M-46 2 L-30 2 M-40 20 L-24 20', 'a', 4.4),
  // ingeniera
  llama: () => G(mov(-24, 24, 1, 45), P('M-7 -14 L7 -14 L5 18 L-5 18 Z', 's') + P('M-9 -20 L9 -20 L7 -12 L-7 -12 Z', 'c')) + P('M-13 13 C-20 -10 2 -12 4 -26 C10 -20 12 -16 12 -12 C20 -18 24 -30 40 -40 C40 -14 34 14 -4 20 Z', 'a') + P('M-8 12 C-10 0 6 -2 10 -10 C12 -6 13 -4 13 -2 C18 -6 22 -14 29 -22 C28 -4 18 12 -8 12 Z', 'c'),
  pulso: () => aro(18, 0, 21, 'c', 4.4) + linea('M18 -29 L18 -15 M18 15 L18 29 M39 0 L46 0', 'c', 4.4) + linea('M-46 0 L-34 0 L-29 -14 L-22 16 L-16 -8 L-12 0 L18 0', 'a', 4.8) + disco(18, 0, 5, 'a'),
  blindaje: () => G(mov(0, 0, 1.12), escudo()) + linea('M0 -36 L0 36 M-29 -6 L29 -6', 'o', 3.4) + [[-19, -18], [19, -18], [-17, 8], [17, 8]].map(([x, y]) => disco(x, y, 3.4, 'a')).join(''),
  puesta: () => G(mov(8, 2, 1.1, 40), espada()) + G(mov(-6, 2, 1.12, -42), P('M-5 -14 L5 -14 L5 30 A5 5 0 0 1 -5 30 Z', 'a') + P('M-13 -36 L-13 -22 L-5 -12 L5 -12 L13 -22 L13 -36 L6 -36 L6 -25 L-6 -25 L-6 -36 Z', 'a') + disco(0, 28, 2.4, 'o')),
  fogonazo: () => P('M0 -42 L8 -16 L30 -30 L17 -8 L43 0 L17 8 L30 30 L8 16 L0 42 L-8 16 L-30 30 L-17 8 L-43 0 L-17 -8 L-30 -30 L-8 -16 Z', 'a') + P('M0 -24 L5 -9 L17 -17 L9 -5 L24 0 L9 5 L17 17 L5 9 L0 24 L-5 9 L-17 17 L-9 5 L-24 0 L-9 -5 L-17 -17 L-5 -9 Z', 'c'),
  // operadora
  largoAlcance: () => disco(-30, 14, 7, 'c') + [15, 26, 37].map((r, i) => linea(`M${-30 + r * 0.2} ${14 - r} A${r} ${r} 0 0 1 ${-30 + r} ${14 - r * 0.02}`, i === 2 ? 'a' : 's', 4)).join('') + linea('M-20 4 L22 -28', 'c', 4.4) + punta(28, -32.5, 53, 'c', 1.15) + linea('M-40 34 L40 34', 'a', 3.4, 'stroke-dasharray="7 6"'),
  reserva: () => [-20, 4].map((x, i) => G(mov(x, 2), P('M-10 -24 L10 -24 L10 26 L-10 26 Z', i ? 'c' : 's') + P('M0 -24 L10 -24 L10 26 L0 26 Z', i ? 's' : 'n') + P('M-5 -32 L5 -32 L5 -24 L-5 -24 Z', 'a') + P('M-10 -8 L10 -8 L10 6 L-10 6 Z', 'a'))).join('') + cruz(0, 0, 'c') + G(mov(30, -12), cruz(12, 4, 'a')),
  enlace: () => linea('M0 -24 L-29 22 L29 22 Z', 'a', 4.4, 'stroke-dasharray="8 5"') + G(mov(0, -23, 0.74), gente()) + G(mov(-28, 22, 0.66), gente('c', 's')) + G(mov(28, 22, 0.66), gente('c', 's')),
  dobleCapa: () => burbuja(0, 0, 40, 3.6) + burbuja(0, 2, 29, 3.6) + G(mov(0, 4, 0.92), gente()),
  rebote: () => burbuja(-12, 10, 27, 3.8) + G(mov(-12, 11, 0.72), gente('s', 'n')) + linea('M42 -34 L12 -14 L42 10', 'c', 5.4) + punta(45, 13, 129, 'c', 1.05) + chispa(11, -13, 0.62),
  paredLarga: () => [-32, -16, 0, 16, 32].map((x, i) => G(mov(x, i % 2 ? 1 : 4), `<rect x="-9" y="-17" width="18" height="33" rx="7" class="${i % 2 ? 's' : 'c'}"/>` + disco(-2.4, -9, 3, i % 2 ? 'c' : 'b'))).join('') + linea('M-32 32 L32 32', 'a', 4.4) + punta(-38, 32, -90, 'a', 0.92) + punta(38, 32, 90, 'a', 0.92),
  apoyoYPaso: () => burbuja(-13, 0, 27, 3.8) + G(mov(-13, 2, 0.76), gente()) + galon(24, 0, 1.06, 'c') + galon(39, 0, 1.06, 'c'),
  // los relevos
  oficio: () => G(mov(5, 4, 1.12, 42), P('M-5 -14 L5 -14 L5 30 A5 5 0 0 1 -5 30 Z', 's') + P('M-13 -36 L-13 -22 L-5 -12 L5 -12 L13 -22 L13 -36 L6 -36 L6 -25 L-6 -25 L-6 -36 Z', 'c')) + G(mov(-5, 6, 1.1, -42), P('M-6 -8 L6 -8 L4.5 30 L-4.5 30 Z', 's') + P('M-8 -16 L8 -16 L6 -6 L-6 -6 Z', 'c') + P('M0 -42 C8 -30 8 -24 6 -17 L-6 -17 C-8 -24 -8 -30 0 -42 Z', 'a')),
  oficioRadio: () => linea('M0 -14 L0 36 M0 6 L-16 36 M0 6 L16 36 M-9 23 L9 23', 'c', 4.4) + disco(0, -18, 6.4, 'a') + [15, 26].map(r => linea(`M${-r * 0.8} ${-18 - r * 0.75} A${r * 1.1} ${r * 1.1} 0 0 0 ${-r * 0.8} ${-18 + r * 0.75} M${r * 0.8} ${-18 - r * 0.75} A${r * 1.1} ${r * 1.1} 0 0 1 ${r * 0.8} ${-18 + r * 0.75}`, 'a', 4)).join(''),
  oficioMedico: () => linea('M-12 -20 L-12 -31 L12 -31 L12 -20', 's', 5) + P('M-35 -20 L35 -20 L35 26 L-35 26 Z', 'c') + P('M0 -20 L35 -20 L35 26 L-35 26 Z', 's') + P('M-35 -4 L-16 -4 L-16 2 L-35 2 Z M16 -4 L35 -4 L35 2 L16 2 Z', 'o') + G(mov(0, 3), cruz(17, 6.4, 'a')),
  // artillero
  tiroLimpio: () => G(mov(0, 6, 1.06), gente('a', 'n')) + `<g mask="url(#paso)">${G(mov(0, 0, 1.08, 90), lanza(78))}</g>` + aro(0, 2, 32, 'a', 3, 'stroke-dasharray="6 6"'),
  perforante: () => G(mov(-10, 0), P('M-5 -30 L5 -34 L5 30 L-5 34 Z', 's')) + G(mov(14, 0), P('M-5 -30 L5 -34 L5 30 L-5 34 Z', 'n')) + G(mov(2, 0, 1.12, 90), lanza(76)) + linea('M9 -14 L2 -24 M9 14 L2 24 M-15 -14 L-22 -22 M-15 14 L-22 22', 'a', 3.6),
  linea3: () => [-24, 0, 24].map((x, i) => G(mov(x, 0), P('M0 -22 L11 0 L0 22 L-11 0 Z', i === 2 ? 'a' : 'n') + `<path d="M0 -22 L11 0 L0 22 L-11 0 Z" class="ta" stroke-width="3"/>`)).join('') + G(mov(2, 0, 1.12, 90), lanza(80)),
  plantado: () => G(mov(0, -4, 1.1, 180), lanza(68)) + P('M-40 32 L-10 30 L0 40 L10 30 L40 32 L34 40 L-34 40 Z', 's') + linea('M-14 28 L-26 18 M14 28 L26 18 M-22 32 L-36 28 M22 32 L36 28', 'a', 3.6) + P('M-40 30 L-12 28 L-6 33 L-40 35 Z M40 30 L12 28 L6 33 L40 35 Z', 'c'),
  // grumete
  escurridizo: () => G(mov(-20, 4, 1.12), `<g opacity=".3">${gente('a', 'a', 'a')}</g>`) + G(mov(-7, 4, 1.12), `<g opacity=".55">${gente('a', 'a', 'a')}</g>`) + G(mov(11, 4, 1.18), gente()) + linea('M-44 -28 L-20 -28 M-38 34 L-16 34', 'a', 3.6),
  pasoLigero: () => G(mov(-21, -12, 0.84), garra('n')) + G(mov(21, 12, 0.84, 180), garra('n')) + linea('M-34 34 C-12 34 -14 6 0 0 C14 -6 10 -30 30 -32', 'c', 6) + punta(37, -32.5, 88, 'c', 1.2) + disco(-34, 34, 5, 'a'),
  golpeYFuga: () => G(mov(8, -2, 1.12, 45), espada()) + linea('M10 34 C-20 40 -40 20 -36 -10', 'a', 5.4) + punta(-35, -16, 4, 'a', 1.2),
  dobleFilo: () => G(mov(8, 2, 1.12, 32), espada()) + G(mov(-8, 2, 1.12, -32), espada()) + chispa(0, -8, 0.5, 'a'),
  ensanado: () => [-19, 0, 19].map((x, i) => P(`M${x + 12} -38 C${x + 8} -14 ${x} 8 ${x - 12} ${26 + (i === 1 ? 8 : 0)} C${x - 8} 4 ${x - 3} -16 ${x + 12} -38 Z`, i === 1 ? 'c' : 's')).join('') + gota(23, 24, 1.1),
  arremetida: () => G(mov(-9, -9, 1.04, 45), espada('s', 'n', 's')) + G(mov(8, 8, 1.16, 45), espada()) + linea('M-44 6 L-30 -8 M-40 26 L-22 8 M-24 40 L-8 24', 'a', 4),
  aprendiz: () => P('M0 -4 C-10 -14 -26 -14 -40 -10 L-40 26 C-26 22 -10 22 0 32 Z', 'c') + P('M0 -4 C10 -14 26 -14 40 -10 L40 26 C26 22 10 22 0 32 Z', 's') + linea('M-32 0 C-24 -2 -16 -2 -8 3 M-32 10 C-24 8 -16 8 -8 13 M32 0 C24 -2 16 -2 8 3 M32 10 C24 8 16 8 8 13', 'o', 2.4) + chispa(0, -27, 1.12) + chispa(0, -27, 0.5, 'c'),
  // contramaestre
  cadenaLarga: () => G(mov(-34, -32, 1, 41), cadena(5, 12)) + G(mov(15, 15, 0.98), gancho('c', 'c')) + linea('M-38 34 L-18 34 M-38 24 L-26 24', 'a', 4),
  tironFuerte: () => G(mov(27, -7, 0.86), gente('s', 'n')) + linea('M-46 -7 L-36 -7', 's', 5) + G(mov(-15, -7, 0.9, -90), gancho()) + G('scale(-1 1)', galon(-22, 31, 0.74) + galon(-4, 31, 0.74) + galon(14, 31, 0.74)),
  // técnica
  cargaDoble: () => G(mov(0, -6), P('M0 -36 L7 -16 L25 -27 L16 -8 L36 -2 L14 6 L-14 6 L-36 -2 L-16 -8 L-25 -27 L-7 -16 Z', 'a')) + G(mov(-14, 17, 0.9), bomba('s', 'n', 'c')) + G(mov(12, 22, 1.04), bomba('c', 's', 'a')),
  cargasExtra: () => G(mov(-21, 22, 0.8), bomba()) + G(mov(21, 22, 0.8), bomba()) + G(mov(0, -2, 0.8), bomba()) + G(mov(0, -32), cruz(11, 3.6, 'a')),
  cargaYPaso: () => G(mov(-16, 4, 1.02), bomba()) + linea('M-42 30 L10 30', 'a', 3.6, 'stroke-dasharray="7 6"') + galon(23, 2, 1.06, 'a') + galon(38, 2, 1.06, 'a'),
  cargaAmiga: () => G(mov(-23, 6, 0.96), gente()) + linea('M1 -32 A42 42 0 0 1 1 36', 'a', 5) + G(mov(29, 20, 0.62), bomba('s', 'n', 'c')) + chispa(29, -9, 0.86) + chispa(29, -9, 0.4, 'c'),
  // capitán de reemplazo
  escudoFirme: () => G(mov(-23, 8, 0.86), gente('s', 'n')) + G(mov(8, 1, 1.02), paves() + linea('M-15 4 L0 13 L15 4 M-15 15 L0 24 L15 15', 'a', 4.4)),
  contragolpe: () => G(mov(-15, 2, 0.98), paves()) + linea('M44 -30 L16 -8', 'c', 5.4) + linea('M15 -4 C24 12 32 18 38 24', 'a', 5.4) + punta(41.5, 28, 132, 'a', 1.15) + chispa(12, -6, 0.9) + chispa(12, -6, 0.42, 'c')
};

/* ---------- la medalla ---------- */

// Los que llegan hasta el borde van un poco más chicos, para no pisar el aro.
const CHICOS = { llama: 0.94, rebote: 0.92, pasoLigero: 0.93, perforante: 0.96, linea3: 0.96, tiroLimpio: 0.96, largoAlcance: 0.97, paredLarga: 1, plantado: 1, escurridizo: 1, enlace: 1 };
const hex = r => Array.from({ length: 6 }, (_, i) => [Math.sin(i * Math.PI / 3) * r, -Math.cos(i * Math.PI / 3) * r].map(v => v.toFixed(2)).join(' ')).map((p, i) => (i ? 'L' : 'M') + p).join(' ') + ' Z';
const canto = (i, r0, r1) => {                                          // una de las seis caras del aro
  const p = (k, r) => `${(Math.sin(k * Math.PI / 3) * r).toFixed(2)} ${(-Math.cos(k * Math.PI / 3) * r).toFixed(2)}`;
  return `M${p(i, r0)} L${p(i + 1, r0)} L${p(i + 1, r1)} L${p(i, r1)} Z`;
};
const ARO = ['#aeb8c8', '#5f6b7e', '#3a4352', '#525d70', '#8b97aa', '#dfe5ee'];      // cada cara, según le da la luz

function medalla(id) {
  const [centro, borde, vivo] = ESMALTE[SKILLS[id].tipo];
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${LADO}" height="${LADO}" viewBox="-75 -75 150 150">
<defs>
<radialGradient id="esmalte" cx=".38" cy=".28" r=".85"><stop offset="0" stop-color="${centro}"/><stop offset="1" stop-color="${borde}"/></radialGradient>
<linearGradient id="claro" gradientUnits="userSpaceOnUse" x1="-30" y1="-40" x2="26" y2="40"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#ccd5e2"/></linearGradient>
<linearGradient id="sombra" gradientUnits="userSpaceOnUse" x1="-30" y1="-40" x2="30" y2="44"><stop offset="0" stop-color="#b4c0d2"/><stop offset="1" stop-color="#7f8ca2"/></linearGradient>
<filter id="relieve" x="-30%" y="-30%" width="160%" height="160%"><feDropShadow dx="1.2" dy="2.4" stdDeviation="1.7" flood-color="#000" flood-opacity=".55"/></filter>
<mask id="paso"><rect x="-80" y="-80" width="160" height="160" fill="#fff"/><rect x="-17" y="-24" width="34" height="58" rx="12" fill="#000"/></mask>
<clipPath id="adentro"><path d="${hex(62)}"/></clipPath>
</defs>
<style>
.c{fill:url(#claro)} .s{fill:url(#sombra)} .a{fill:${vivo}} .n{fill:#5d6a80} .o{fill:${borde}} .e{fill:${centro}} .b{fill:none;stroke:#fff;stroke-width:2.6;stroke-linejoin:round} .v{fill:${vivo};fill-opacity:.14}
.tc,.ts,.ta,.to{fill:none;stroke-linecap:round;stroke-linejoin:round}
.tc{stroke:#eef2f8} .ts{stroke:#97a4b8} .ta{stroke:${vivo}} .to{stroke:${borde};stroke-opacity:.75}
</style>
<path d="${hex(73)}" fill="#0b0e14"/>
${ARO.map((c, i) => `<path d="${canto(i, 71.5, 62)}" fill="${c}" stroke="${c}" stroke-width=".5"/>`).join('')}
<path d="${hex(62)}" fill="url(#esmalte)"/>
<g clip-path="url(#adentro)"><path d="M-80 -80 L34 -80 L-46 80 L-80 80 Z" fill="#fff" opacity=".07"/><path d="${hex(62)}" fill="none" stroke="#000" stroke-opacity=".45" stroke-width="5"/></g>
<path d="${hex(57)}" fill="none" stroke="${vivo}" stroke-opacity=".34" stroke-width="1.3"/>
<g filter="url(#relieve)" transform="scale(${CHICOS[id] ?? 1.08})">${DIBUJO[id]()}</g>
</svg>`;
}

const ids = Object.keys(SKILLS);
const faltan = ids.filter(id => !DIBUJO[id] || !ESMALTE[SKILLS[id].tipo]);
const sobran = Object.keys(DIBUJO).filter(id => !SKILLS[id]);
if (faltan.length || sobran.length) throw new Error(`sin dibujo o sin tipo: ${faltan}; dibujos de más: ${sobran}`);

const { chromium } = createRequire(import.meta.url)('playwright');
const navegador = await chromium.launch();
const pagina = await navegador.newPage();
fs.mkdirSync(salida, { recursive: true });
let bytes = 0;
for (const id of ids) {
  const url = await pagina.evaluate(async ({ svg, lado }) => {
    const img = new Image();
    img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
    await img.decode();
    const c = document.createElement('canvas');
    c.width = c.height = lado;
    c.getContext('2d').drawImage(img, 0, 0);
    return c.toDataURL('image/webp', 0.9);
  }, { svg: medalla(id), lado: LADO });
  const datos = Buffer.from(url.split(',')[1], 'base64');
  bytes += datos.length;
  fs.writeFileSync(path.join(salida, id + '.webp'), datos);
  // se la ve de muchos tamaños: con mipmaps, chica no queda dentada
  const receta = path.join(salida, id + '.webp.import');
  if (!fs.existsSync(receta)) fs.writeFileSync(receta, '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.9\nmipmaps/generate=true\n');
}
console.log(`${ids.length} insignias, ${Math.round(bytes / 1024)} KB`);

const h = process.argv.indexOf('--hoja');
if (h > 0) {
  await pagina.setViewportSize({ width: 1500, height: 1130 });
  await pagina.setContent(`<body style="margin:14px;background:#0a0c10;color:#c9cfda;font:13px sans-serif;display:grid;grid-template-columns:repeat(9,1fr);gap:12px 4px;text-align:center">${ids.map(id => `<div><img width="132" src="data:image/svg+xml;charset=utf-8,${encodeURIComponent(medalla(id))}"><br><img width="34" src="data:image/svg+xml;charset=utf-8,${encodeURIComponent(medalla(id))}"> ${SKILLS[id].name}</div>`).join('')}</body>`);
  await pagina.screenshot({ path: process.argv[h + 1] });
}
await navegador.close();
