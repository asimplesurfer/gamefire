// Reparte los logros en sus pizarras y le busca lugar a cada insignia, para que al sumar uno
// nuevo en src/data/logros.js no haya que acomodar nada a mano. Lo llama datos.mjs.
//
// Cada grupo (TABLEROS) va en su pizarra. Las insignias miden según la dificultad; si son muchas,
// se achican todas lo mismo, hasta CHICO, y si ni así entran, ese grupo sigue en otra pizarra. El
// lugar sale de separarlas de a poco hasta que ninguna toque a otra, ni al marco, ni al nombre de
// la pizarra, ni a la repisa.

export const LADO = [21, 28, 36, 47];      // cuánto mide cada una según la dificultad
const CHICO = 0.7;
const AIRE = 2.2;                          // lo que queda entre una y otra, por lo menos

// Las medidas de los dibujos (ver TABLEROS en tools/arte/logros.py): lo que ocupan el nombre,
// arriba, la repisa, abajo, y las cuatro esquineras.
const esquinas = (w, h, n) => [[0, 0, n, n], [w - n, 0, w, n], [0, h - n, n, h], [w - n, h - n, w, h]];
const FORMAS = {
  ancho: { w: 160, h: 100, tapa: [[36, 0, 124, 15.5], [57, 89.5, 103, 100], ...esquinas(160, 100, 12)] },
  parado: { w: 100, h: 140, tapa: [[4, 0, 96, 17], [27, 129.5, 73, 140], ...esquinas(100, 140, 10)] }
};
const MARCO = 6.5;

const azar = semilla => () => { semilla = (semilla * 1664525 + 1013904223) >>> 0; return semilla / 2 ** 32; };

// Cuánto se meten unas en otras (y en lo que no se puede tapar) después de separarlas.
function separar(p, r, f, aire, vueltas) {
  const pared = Math.max(0.5, (aire - AIRE) * 0.45);     // con lugar de sobra, también se despegan del marco
  let peor = 0;
  for (let v = 0; v < vueltas; v++) {
    peor = 0;
    for (let i = 0; i < p.length; i++) {
      for (let j = i + 1; j < p.length; j++) {
        const dx = p[j][0] - p[i][0], dy = p[j][1] - p[i][1], d = Math.hypot(dx, dy) || 0.01, m = r[i] + r[j] + aire - d;
        if (m <= 0) continue;
        peor = Math.max(peor, m);
        const k = m / d / (r[i] + r[j]);                 // las grandes se corren menos
        p[i][0] -= dx * k * r[j]; p[i][1] -= dy * k * r[j];
        p[j][0] += dx * k * r[i]; p[j][1] += dy * k * r[i];
      }
      for (const [x0, y0, x1, y1] of f.tapa) {
        const cx = Math.min(Math.max(p[i][0], x0), x1), cy = Math.min(Math.max(p[i][1], y0), y1);
        const dx = p[i][0] - cx, dy = p[i][1] - cy, d = Math.hypot(dx, dy), m = r[i] + pared - d;
        if (m <= 0) continue;
        peor = Math.max(peor, m);
        if (d > 0.01) { p[i][0] += dx / d * m; p[i][1] += dy / d * m; } else p[i][1] += (y0 === 0 ? 1 : -1) * m;
      }
      const borde = MARCO + r[i] + pared - 0.5;
      p[i][0] = Math.min(Math.max(p[i][0], borde), f.w - borde);
      p[i][1] = Math.min(Math.max(p[i][1], borde), f.h - borde);
    }
    if (peor < 0.05) break;
  }
  return peor;
}

// Un lugar para cada una, lo más sueltas que se pueda, o null si no entran.
function acomodar(lados, f) {
  let mejor = null, suelto = -1;
  for (let semilla = 1; semilla <= 120; semilla++) {
    const al = azar(semilla * 7919);
    const r = lados.map(l => l / 2 * 0.96);              // los dibujos no llegan a las esquinas del cuadro
    let p = r.map(() => [MARCO + al() * (f.w - 2 * MARCO), 15 + al() * (f.h - 30)]);
    if (separar(p, r, f, AIRE, 900) > 0.3) continue;
    let aire = AIRE;
    for (let a = AIRE + 1; a < 30; a += 1) {             // con lugar de sobra, se reparten
      const q = p.map(x => [...x]);
      if (separar(q, r, f, a, 260) > 0.3) break;
      p = q; aire = a;
    }
    if (aire > suelto) { suelto = aire; mejor = p.map(x => x.map(n => Math.round(n * 10) / 10)); }
  }
  return mejor;
}

// Las pizarras de una campaña: [{ id, name, parte, de, logros: { id: { ancho, parado } } }] y cuánto
// se achicó todo (escala).
export function pizarras(tableros, logros) {
  for (let escala = 1; ; escala = Math.round((escala - 0.05) * 100) / 100) {
    const out = [];
    let entran = true;
    for (const t of tableros) {
      const van = logros.filter(l => l.tablero === t.id);
      if (!van.length) continue;
      const partes = escala > CHICO ? [van] : enPartes(van, escala);
      partes.forEach((parte, i) => {
        const lugares = {};
        for (const forma in FORMAS) lugares[forma] = acomodar(parte.map(l => LADO[l.dificultad - 1] * escala), FORMAS[forma]);
        if (!lugares.ancho || !lugares.parado) { entran = false; return; }
        out.push({ id: t.id, name: t.name, parte: i + 1, de: partes.length,
          logros: Object.fromEntries(parte.map((l, k) => [l.id, { ancho: lugares.ancho[k], parado: lugares.parado[k] }])) });
      });
      if (!entran) break;
    }
    if (entran) return { escala, lados: LADO.map(l => Math.round(l * escala * 10) / 10), pizarras: out };
    if (escala <= CHICO) throw new Error('no entran los logros en sus pizarras');
  }
}

// Cuando ni achicadas entran todas: en cuántas pizarras hace falta repartirlas.
function enPartes(van, escala) {
  for (let n = 1; n <= van.length; n++) {
    const por = Math.ceil(van.length / n);
    const partes = Array.from({ length: n }, (_, i) => van.slice(i * por, (i + 1) * por)).filter(p => p.length);
    if (partes.every(p => Object.values(FORMAS).every(f => acomodar(p.map(l => LADO[l.dificultad - 1] * escala), f)))) return partes;
  }
  return van.map(l => [l]);
}
