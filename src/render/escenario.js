// Lo que rodea al tablero: la ciudad es una nave hecha de placas hexagonales que flotan
// a distintas alturas, cada una sostenida por sus rotores. Acá se arman las placas
// vecinas, otros distritos que quedan más abajo, entre las nubes; los rotores de la placa del capítulo,
// montados en brazos a los costados; y la hélice que el renderer hace girar en cada uno.

import { Buf, flat, box, lit, rgb, swatch } from './terreno.js';
import { BASE } from './relieve.js';

const HIERRO = rgb('#39414b'), NOCHE = rgb('#0c1119'), ORO = rgb('#e6bd7e'), COBRE = rgb('#d98f58');
const CASCO = rgb('#4d5d64'), MOSTAZA = rgb('#a8862f');
const CHAPAS = [rgb('#b25a38'), rgb('#35808a'), rgb('#8a8f96'), rgb('#d9b043'), rgb('#b25a38'), rgb('#35808a')];
const PALA = rgb('#ece5d3');

const tinte = (c, k) => [c[0] * k, c[1] * k, c[2] * k, 1];

// Tapa plana de varios lados: un abanico de triángulos desde el centro.
function poly(buf, pts, color, uvw, k = lit(0, 1, 0)) {
  const c = [0, 0, 0];
  for (const p of pts) for (let i = 0; i < 3; i++) c[i] += p[i] / pts.length;
  const uv = swatch(uvw, c[0] + c[2]), col = tinte(color, k);
  for (let i = 0; i < pts.length; i++) buf.tri([c, pts[i], pts[(i + 1) % pts.length]], uv, col);
}

const anillo = (cx, cy, cz, r, n, giro = 0) => Array.from({ length: n }, (_, i) => {
  const a = giro + (i * Math.PI * 2) / n;
  return [cx + Math.cos(a) * r, cy, cz + Math.sin(a) * r];
});

// El aro del rotor: latón arriba, hierro por fuera, oscuro por dentro, y la cruz que
// sostiene el eje. La hélice gira adentro, a la altura cy.
function aro(buf, cx, cy, cz, r, uvw) {
  const n = 8, g = Math.PI / 8;
  const out1 = anillo(cx, cy + r * 0.1, cz, r * 1.14, n, g), in1 = anillo(cx, cy + r * 0.1, cz, r, n, g);
  const out0 = anillo(cx, cy - r * 0.22, cz, r * 1.1, n, g), in0 = anillo(cx, cy - r * 0.22, cz, r, n, g);
  for (let i = 0; i < n; i++) {
    const j = (i + 1) % n, a = g + ((i + 0.5) * Math.PI * 2) / n, nx = Math.cos(a), nz = Math.sin(a);
    flat(buf, [out1[i], out1[j], in1[j], in1[i]], [0, 1, 0], ORO, uvw);
    flat(buf, [out1[i], out1[j], out0[j], out0[i]], [nx, 0, nz], HIERRO, uvw);
    flat(buf, [in1[j], in1[i], in0[i], in0[j]], [-nx, 0, -nz], NOCHE, uvw, 1.5);
  }
  const y0 = cy - r * 0.2, y1 = cy - r * 0.12, w = r * 0.06;
  box(buf, cx - r, y0, cz - w, cx + r, y1, cz + w, HIERRO, uvw, 'TS');
  box(buf, cx - w, y0, cz - r, cx + w, y1, cz + r, HIERRO, uvw, 'TWE');
}

// Una placa vecina: hexágono con su borde pintado, la quilla, unas cajas arriba y tres
// rotores en las puntas.
function placa(buf, rotores, cx, cy, cz, r, seed, uvw) {
  let sd = seed;
  const rnd = () => ((sd = (sd * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff);
  const g = Math.PI / 6;
  const top = anillo(cx, cy, cz, r, 6, g), piso = anillo(cx, cy + 0.03, cz, r * 0.88, 6, g);
  const bajo = anillo(cx, cy - r * 0.2, cz, r * 0.9, 6, g), quilla = [cx, cy - r * 0.7, cz];
  poly(buf, top, MOSTAZA, uvw);
  poly(buf, piso, CASCO, uvw);
  for (let i = 0; i < 6; i++) {
    const j = (i + 1) % 6, a = g + ((i + 0.5) * Math.PI) / 3, n = [Math.cos(a), 0, Math.sin(a)];
    flat(buf, [top[i], top[j], bajo[j], bajo[i]], n, HIERRO, uvw);
    buf.tri([bajo[i], bajo[j], quilla], swatch(uvw, i), tinte(HIERRO, lit(n[0] * 0.8, -0.5, n[2] * 0.8) * 0.8));
  }
  for (let i = 0; i < 9; i++) {                              // lo construido arriba
    const a = rnd() * 6.283, d = rnd() * r * 0.56, w = 0.7 + rnd() * 1.5, l = 0.7 + rnd() * 1.5, h = 0.5 + rnd() * 1.7;
    const x = cx + Math.cos(a) * d, z = cz + Math.sin(a) * d;
    box(buf, x - w, cy, z - l, x + w, cy + h, z + l, CHAPAS[Math.floor(rnd() * CHAPAS.length)], uvw);
  }
  for (let i = 0; i < 6; i += 2) {                           // rotores en tres puntas
    const a = g + (i * Math.PI) / 3, rr = r * 0.2, d = r + rr * 1.25;
    const x = cx + Math.cos(a) * d, z = cz + Math.sin(a) * d, y = cy - r * 0.08;
    const m = [cx + Math.cos(a) * r * 0.9, y - rr * 0.16, cz + Math.sin(a) * r * 0.9];
    const lado = [-Math.sin(a) * rr * 0.16, 0, Math.cos(a) * rr * 0.16];
    flat(buf, [[m[0] - lado[0], m[1], m[2] - lado[2]], [x - lado[0], m[1], z - lado[2]], [x + lado[0], m[1], z + lado[2]], [m[0] + lado[0], m[1], m[2] + lado[2]]], [0, 1, 0], COBRE, uvw);
    aro(buf, x, y, z, rr, uvw);
    rotores.push({ x, y, z, r: rr * 0.94, v: (0.9 + rnd() * 0.5) * (i % 4 ? 1 : -1), f: rnd() * 6.283 });
  }
}

// Las placas de abajo: más distritos como este.
export function buildBackdrop(uvw) {
  const buf = new Buf(), rotores = [];
  placa(buf, rotores, -11.5, -7, 13, 8.2, 11, uvw);
  placa(buf, rotores, 29, -9.5, 24, 9, 23, uvw);
  placa(buf, rotores, -13, -15, 37, 10, 37, uvw);
  placa(buf, rotores, 31, -17, 3, 11, 41, uvw);
  placa(buf, rotores, 8, -13, 51, 11.5, 53, uvw);
  placa(buf, rotores, -19, -19, -9, 10, 67, uvw);
  return { verts: buf.a, rotores };
}

// Los rotores de la placa del capítulo: dos por costado, en un brazo, mientras quede en
// pie la fila que los sostiene.
export function buildOutriggers(s, rows, uvw) {
  const buf = new Buf(), rotores = [];
  const r = 1.2, y = -0.5;
  for (const z of [4.5, 15.5, 26.5]) {
    if (z + 1 > rows) continue;
    for (const lado of [-1, 1]) {
      const borde = lado < 0 ? 0 : s.w, x = borde + lado * (r * 1.14 + 0.75);
      const x0 = Math.min(borde, x - lado * r), x1 = Math.max(borde, x - lado * r);
      box(buf, x0, y - 0.3, z - 0.2, x1, y - 0.06, z + 0.2, HIERRO, uvw, 'TS');
      box(buf, x0, y - 0.06, z - 0.07, x1, y + 0.06, z + 0.07, COBRE, uvw, 'TS');
      box(buf, borde - 0.02 * lado - 0.03, -BASE * 0.8, z - 0.34, borde - 0.02 * lado + 0.03, 0, z + 0.34, ORO, uvw, 'SWEN');
      aro(buf, x, y, z, r, uvw);
      rotores.push({ x, y, z, r: r * 0.94, v: 2.1 * lado, f: z });
    }
  }
  return { verts: buf.a, rotores };
}

// La hélice, de radio 1 y centrada en el origen: cuatro palas de papel plegadas al medio.
export function buildRotor(uvw) {
  const buf = new Buf(), uv = swatch(uvw, 4);
  for (let i = 0; i < 4; i++) {
    const a = (i * Math.PI) / 2, p = (r, da, y) => [Math.cos(a + da) * r, y, Math.sin(a + da) * r];
    buf.tri([p(0.12, -0.5, 0), p(0.98, -0.3, 0.07), p(0.98, 0, 0)], uv, tinte(PALA, 1));
    buf.tri([p(0.12, -0.5, 0), p(0.98, 0, 0), p(0.98, 0.3, -0.07)], uv, tinte(PALA, 0.72));
  }
  poly(buf, anillo(0, 0.08, 0, 0.2, 8), ORO, uvw);
  return buf.a;
}
