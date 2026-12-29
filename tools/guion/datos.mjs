// Arma los datos del visor del guion (docs/guion/) a partir del guion real del juego:
// las escenas de cada capítulo de Cimbel (src/data/nave*.js) y lo que se sabe de cada
// personaje (src/data/elenco.js). Hay que correrlo cada vez que cambia un diálogo:
//   node tools/guion/datos.mjs            escribe docs/guion/datos.js
//   node tools/guion/datos.mjs --mirar    no escribe: falla si el archivo quedó viejo
// Los retratos chicos salen de tools/guion/retratos.py.

import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { nave1 } from '../../src/data/nave1.js';
import { nave2 } from '../../src/data/nave2.js';
import { ELENCO } from '../../src/data/elenco.js';

const SALIDA = fileURLToPath(new URL('../../docs/guion/datos.js', import.meta.url));

function capitulo(c) {
  const tripulacion = c.units.filter(u => u.team === 'player').map(u => u.id);
  const nombres = Object.fromEntries(c.units.filter(u => u.team === 'player').map(u => [u.id, u.name]));
  const out = { id: c.id, numero: c.number, titulo: c.title, lugar: c.place, tripulacion, nombres, guion: c.script };
  if (c.pods) {
    // quién duerme en cada cápsula, en el orden en que se traen a la tarima; cuántas trae
    // el protocolo; el otro orden (sin: sin quién vale) y cómo se nombra a ciertos pares
    out.capsulas = c.pods.map((p, i) => ({ id: p.id, quien: p.wakes.id, rol: p.wakes.rol || p.wakes.name, numero: i + 1 }));
    out.protocolo = c.thaw?.pods ?? 2;
    if (c.podOrder) out.orden = { sin: c.podOrder.sin, capsulas: c.podOrder.ids };
    if (c.podNames) out.apodos = c.podNames;
    // con pocas cápsulas en la tarima sale menos enjambre por los conductos
    if (c.spawn?.calor) out.calor = c.spawn.calor;
    for (const p of c.pods) out.nombres[p.wakes.id] = p.wakes.name;
    // cuántos duermen en total: los de las cápsulas y los de las cunas frías
    out.dormidos = new Set([...c.pods.map(p => p.wakes.id), ...(c.sleepers || []).map(d => d.id)]).size;
  }
  if (c.thaw) out.deshielo = { normal: c.thaw.turns, corto: c.thaw.corto.turns, merma: c.thaw.corto.merma };
  const registro = (c.breaches || []).find(b => b.floor);
  if (registro) out.registro = { avisa: registro.warn, revienta: registro.burst, percibe: registro.sense || '' };
  return out;
}

const capitulos = [capitulo(nave1), capitulo(nave2)];
const nombres = Object.assign({}, ...capitulos.map(c => c.nombres));
const elenco = {};
for (const id of Object.keys(nombres)) {
  const e = ELENCO[id] || {};
  elenco[id] = { nombre: nombres[id], cargo: e.cargo || '', cae: e.cae || '' };
  if (e.duelo) elenco[id].duelo = e.duelo;
}
for (const c of capitulos) delete c.nombres;

const texto = `// Generado por tools/guion/datos.mjs a partir de src/data: no se edita a mano.
export const DATOS = ${JSON.stringify({ campania: nave1.campaign, elenco, capitulos }, null, 1)};
`;

if (process.argv.includes('--mirar')) {
  let actual = '';
  try { actual = readFileSync(SALIDA, 'utf8'); } catch {}
  if (actual !== texto) {
    console.error('docs/guion/datos.js quedó viejo: correr node tools/guion/datos.mjs');
    process.exit(1);
  }
  console.log('docs/guion/datos.js está al día');
} else {
  writeFileSync(SALIDA, texto);
  console.log(`docs/guion/datos.js: ${capitulos.length} capítulos, ${Object.keys(elenco).length} personajes`);
}
