// Le busca lugar a cada insignia en el plano de los logros, para que al sumar uno nuevo en
// src/data/logros.js no haya que acomodar nada a mano. Lo llama datos.mjs.
//
// Van todas juntas, sin orden ni grupos: lo único que dice algo es el tamaño, que es la dificultad.
// Se mezclan, y cada una va al hueco más cerca del centro donde no toque a las que ya están. Con
// eso queda un montón más o menos redondo, más ancho que alto, y de los bordes sale el plano vacío.

export const LADO = [120, 168, 236, 336];  // cuánto mide cada una según la dificultad
const AIRE = [40, 130];                    // lo que queda entre una y otra: entre esto y esto, al azar
const ANCHO = 1.5;                         // cuánto más ancho que alto es el montón
const SEMILLA = 41;

const azar = semilla => () => { semilla = (semilla * 1664525 + 1013904223) >>> 0; return semilla / 2 ** 32; };

// Mezcladas, pero salteando los tamaños: que las grandes no queden pegadas unas con otras.
function mezclar(logros, al) {
  const grupos = [4, 3, 2, 1].map(d => logros.filter(l => l.dificultad === d).map(l => [al(), l]).sort((a, b) => a[0] - b[0]).map(x => x[1])).filter(g => g.length);
  const out = [];
  for (const g of grupos) g.forEach((l, i) => out.push([(i + 0.35 + al() * 0.3) / g.length, l]));
  return out.sort((a, b) => a[0] - b[0]).map(x => x[1]);
}

function repartir(logros, semilla) {
  const al = azar(semilla), puestos = [];
  for (const l of mezclar(logros, al)) {
    const r = LADO[l.dificultad - 1] / 2 * 0.96, aire = AIRE[0] + al() * (AIRE[1] - AIRE[0]), gira = al() * Math.PI * 2;
    let donde = null;
    for (let k = 0; !donde; k++) {                     // en espiral, desde el centro
      const d = 7 * Math.sqrt(k), a = gira + k * 2.399963;
      const x = Math.cos(a) * d * ANCHO ** 0.5, y = Math.sin(a) * d / ANCHO ** 0.5;
      if (puestos.every(p => Math.hypot(p.x - x, p.y - y) >= p.r + r + Math.max(AIRE[0], aire))) donde = { x, y };
    }
    puestos.push({ id: l.id, r, ...donde });
  }
  return puestos;
}

// { lados, lugares: { id: [x, y] } }, con el centro del montón en (0, 0).
export function plano(logros) {
  const puestos = repartir(logros, SEMILLA);
  const medio = eje => (Math.min(...puestos.map(p => p[eje] - p.r)) + Math.max(...puestos.map(p => p[eje] + p.r))) / 2;
  const cx = medio('x'), cy = medio('y'), de = Object.fromEntries(puestos.map(p => [p.id, [Math.round(p.x - cx), Math.round(p.y - cy)]]));
  return { lados: LADO, lugares: Object.fromEntries(logros.map(l => [l.id, de[l.id]])) };
}
