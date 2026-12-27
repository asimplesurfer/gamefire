// Entrada y salida del mapa de un capítulo: lo que el editor cambia y el juego lee.
// Un mapa es un objeto plano { rows, fallPerTurn, npcNeeded, flood, units }.
// Acá se limpia, se revisa, se guarda en el navegador y se pasa a texto y de vuelta.

import { CLASSES } from './classes.js';
import { TERRAIN, WALKABLE, MAX_STEP, heightOf } from './terrain.js';

export const MAP_KEY = 'lastre.cap1.mapa.v1';
export const LIMITS = { minW: 6, maxW: 40, minH: 8, maxH: 60 };

// Lo que el editor ofrece para poner en el mapa. Los cuatro con id son únicos.
export const PIECES = [
  { key: 'lena', id: 'lena', cls: 'cartografa', team: 'player', name: 'Lena', look: 'lena' },
  { key: 'cayo', id: 'cayo', cls: 'lider', team: 'player', name: 'Cayo', look: 'cayo' },
  { key: 'pia', id: 'pia', cls: 'curandera', team: 'player', name: 'Pía', look: 'pia' },
  { key: 'urraca', id: 'urraca', cls: 'ladrona', team: 'player', name: 'Urraca', look: 'urraca' },
  { key: 'civil', cls: 'civil', team: 'ally', ai: 'civil', looks: ['civilA', 'civilB', 'civilC'],
    names: ['Rosa', 'Bruno', 'Elvira', 'Nico', 'Simón', 'Greta', 'Lucio', 'Amalia', 'Tomás', 'Irene', 'Félix', 'Carmen'] },
  { key: 'miliciano', cls: 'miliciano', team: 'ally', ai: 'milicia', looks: ['miliA', 'miliB'],
    names: ['Tacho', 'Vera', 'Lobo', 'Mirta', 'Rufo', 'Ada', 'Gaspar', 'Olmo', 'Chela', 'Bautista', 'Nora', 'Quique'] },
  { key: 'lancero', cls: 'lancero', team: 'enemy', ai: 'wall' },
  { key: 'arquero', cls: 'arquero', team: 'enemy', ai: 'support' },
  { key: 'arqueroGaleria', cls: 'arqueroGaleria', team: 'enemy', ai: 'guard' }
];

export const AI_MODES = {
  enemy: [
    ['wall', 'Muro', 'Aguanta su puesto y pega solo a lo que tiene al lado.'],
    ['support', 'Apoyo', 'Se mueve para tirar, sin pasar de la fila que le marques.'],
    ['guard', 'Guardia', 'No se mueve de su casilla.'],
    ['zone', 'Suelto', 'Va a pegarle a quien tenga a su alcance.']
  ],
  ally: [
    ['civil', 'Civil', 'Sigue a Cayo y escapa en cuanto puede.'],
    ['milicia', 'Milicia', 'Busca pelea y escapa al final.']
  ],
  player: []
};

const int = (v, lo, hi, def) => {
  const n = Math.round(Number(v));
  return Number.isFinite(n) ? Math.max(lo, Math.min(hi, n)) : def;
};
const rect = (r, w, h) => {
  const x0 = int(r?.x0, 0, w - 1, 0), x1 = int(r?.x1, 0, w - 1, 0), y0 = int(r?.y0, 0, h - 1, 0), y1 = int(r?.y1, 0, h - 1, 0);
  return { x0: Math.min(x0, x1), y0: Math.min(y0, y1), x1: Math.max(x0, x1), y1: Math.max(y0, y1) };
};

// Devuelve una copia prolija del mapa: filas del mismo ancho, letras conocidas, números
// dentro de rango. Tira un error (en castellano) si no hay forma de entenderlo.
export function cleanMap(raw) {
  if (!raw || typeof raw !== 'object' || !Array.isArray(raw.rows) || !raw.rows.length) throw new Error('No encuentro las filas del mapa (rows).');
  let rows = raw.rows.map(r => String(r)).slice(0, LIMITS.maxH);
  const w = Math.max(LIMITS.minW, Math.min(LIMITS.maxW, Math.max(...rows.map(r => r.length))));
  rows = rows.map(r => r.slice(0, w).padEnd(w, '#').replace(/./g, ch => (TERRAIN[ch] ? ch : '#')));
  while (rows.length < LIMITS.minH) rows.push('#'.repeat(w));
  const h = rows.length;
  const f = raw.flood || {};
  const push = Array.from({ length: w }, (_, x) => int(f.push?.[x], 0, 20, 0));
  const units = [];
  const seen = new Set();
  for (const u of Array.isArray(raw.units) ? raw.units : []) {
    if (!u || !CLASSES[u.cls] || !['player', 'ally', 'enemy'].includes(u.team)) continue;
    const out = { cls: u.cls, team: u.team, x: int(u.x, 0, w - 1, 0), y: int(u.y, 0, h - 1, 0) };
    if (typeof u.id === 'string' && u.id && !seen.has(u.id)) { out.id = u.id; seen.add(u.id); }
    if (typeof u.name === 'string' && u.name.trim()) out.name = u.name.trim().slice(0, 18);
    if (typeof u.look === 'string' && u.look) out.look = u.look;
    if (typeof u.ai === 'string' && u.ai) out.ai = u.ai;
    if (u.leash !== undefined && u.leash !== null && out.ai === 'support') out.leash = int(u.leash, 0, h - 1, out.y);
    units.push(order(out));
  }
  return {
    rows,
    fallPerTurn: int(raw.fallPerTurn, 1, 6, 2),
    npcNeeded: int(raw.npcNeeded, 0, 40, 6),
    flood: {
      turns: int(f.turns, 1, 9, 2), damage: int(f.damage, 0, 30, 6), stun: int(f.stun, 0, 6, 2),
      deep: rect(f.deep, w, h), shallow: rect(f.shallow, w, h), push
    },
    units
  };
}

// las claves de una unidad siempre en el mismo orden, para que el archivo se lea bien
function order(u) {
  const out = {};
  for (const k of ['id', 'cls', 'team', 'name', 'x', 'y', 'look', 'ai', 'leash']) if (u[k] !== undefined) out[k] = u[k];
  return out;
}

export const withMap = (chapter, map) => ({ ...chapter, ...map });

/* ---------- revisión ---------- */

function flood(map, starts, through) {
  const w = map.rows[0].length, h = map.rows.length;
  const seen = new Set(), q = [];
  for (const [x, y] of starts) { seen.add(y * w + x); q.push([x, y]); }
  for (let i = 0; i < q.length; i++) {
    const [cx, cy] = q[i];
    for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
      const x = cx + dx, y = cy + dy;
      if (x < 0 || y < 0 || x >= w || y >= h || seen.has(y * w + x)) continue;
      const ch = map.rows[y][x];
      if (!WALKABLE.has(ch) && !through.includes(ch)) continue;
      // una puerta cerrada se cuenta al nivel del suelo, como cuando se abre
      const level = c => (through.includes(c) && !WALKABLE.has(c) ? 0 : heightOf(c));
      if (Math.abs(level(ch) - level(map.rows[cy][cx])) > MAX_STEP) continue;
      seen.add(y * w + x);
      q.push([x, y]);
    }
  }
  return seen;
}

// errors: así no se puede jugar. warnings: se puede, pero conviene mirarlo.
export function checkMap(map) {
  const errors = [], warnings = [];
  const w = map.rows[0].length, h = map.rows.length;
  const at = (x, y) => map.rows[y][x];
  const find = ch => { const out = []; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (at(x, y) === ch) out.push([x, y]); return out; };
  const label = u => u.name || CLASSES[u.cls].name;
  const where = u => `(columna ${u.x + 1}, fila ${u.y + 1})`;

  const taken = new Map();
  for (const u of map.units) {
    if (!WALKABLE.has(at(u.x, u.y))) errors.push(`${label(u)} está sobre una casilla que no se pisa ${where(u)}.`);
    const k = u.y * w + u.x;
    if (taken.has(k)) errors.push(`${label(u)} y ${label(taken.get(k))} están en la misma casilla ${where(u)}.`);
    else taken.set(k, u);
  }
  const cayo = map.units.find(u => u.id === 'cayo'), lena = map.units.find(u => u.id === 'lena');
  if (!cayo) errors.push('Falta Cayo: tiene que estar en el mapa.');
  if (!lena) errors.push('Falta Lena: tiene que estar en el mapa.');
  const exits = find('E'), high = find('e'), levers = find('L'), doors = find('D'), spill = find('o');
  if (!exits.length) errors.push('No hay ninguna salida (casilla «Salida»).');
  const allies = map.units.filter(u => u.team === 'ally').length;
  if (allies < map.npcNeeded) errors.push(`Hacen falta ${map.npcNeeded} vecinos a salvo y en el mapa hay ${allies}.`);

  if (cayo && exits.length) {
    const open = flood(map, [[cayo.x, cayo.y]], []);
    const any = exits.some(([x, y]) => open.has(y * w + x));
    if (!any) {
      const withDoors = flood(map, [[cayo.x, cayo.y]], ['D']);
      if (!exits.some(([x, y]) => withDoors.has(y * w + x))) warnings.push('Cayo no tiene camino hasta la salida, ni con las puertas abiertas.');
      else if (!map.units.some(u => CLASSES[u.cls].opens)) warnings.push('Cayo solo llega a la salida pasando por una puerta y no hay quien la abra (falta Urraca).');
    }
  }
  if (lena) {
    const reach = flood(map, [[lena.x, lena.y]], []);
    if (![...exits, ...high].some(([x, y]) => reach.has(y * w + x))) warnings.push('Lena no tiene camino hasta ninguna salida.');
    const near = levers.some(([x, y]) => [[0, -1], [1, 0], [0, 1], [-1, 0]].some(([dx, dy]) => reach.has((y + dy) * w + x + dx)));
    if (levers.length && !near) warnings.push('Lena no puede llegar hasta la palanca.');
  }
  if (!levers.length) warnings.push('No hay palanca: Lena no va a poder volcar el acueducto.');
  if (levers.length > 1) warnings.push('Hay más de una palanca: todas hacen lo mismo.');
  if (levers.length && !spill.length) warnings.push('Hay palanca pero ningún aliviadero: el agua no tiene por dónde salir (es solo un detalle del dibujo).');
  if (doors.length && !map.units.some(u => CLASSES[u.cls].opens)) warnings.push('Hay puertas cerradas y nadie que las abra (falta Urraca).');
  const fallNow = map.units.filter(u => u.team !== 'enemy' && u.y >= h - map.fallPerTurn);
  if (fallNow.length) warnings.push(`${fallNow.map(label).join(', ')} arranca${fallNow.length > 1 ? 'n' : ''} sobre filas que caen al final del primer turno.`);
  const turns = Math.ceil(h / map.fallPerTurn);
  if (turns < 6) warnings.push(`El mapa entero cae en ${turns} turnos: es muy poco tiempo.`);
  return { errors, warnings };
}

/* ---------- texto ---------- */

const q = s => "'" + String(s).replace(/\\/g, '\\\\').replace(/'/g, "\\'") + "'";
const flat = o => '{ ' + Object.entries(o).map(([k, v]) => `${k}: ${typeof v === 'string' ? q(v) : v}`).join(', ') + ' }';

// El mapa como módulo de JavaScript, listo para guardar en src/data/chapter1.map.js.
export function mapToText(map) {
  const m = cleanMap(map), f = m.flood;
  return `// Mapa del capítulo 1: casillas, unidades y agua. Lo escribe el editor de mapas del
// juego (botón «Exportar»); para dejar fijo un mapa editado, reemplazá este archivo.
// La leyenda de las casillas está en src/data/terrain.js.

export default {
  rows: [
${m.rows.map(r => '    ' + q(r)).join(',\n')}
  ],
  fallPerTurn: ${m.fallPerTurn},   // filas que se sueltan del fondo al final de cada turno
  npcNeeded: ${m.npcNeeded},     // vecinos que tienen que escapar
  // por dónde corre el agua cuando Lena tira de la palanca
  flood: {
    turns: ${f.turns}, damage: ${f.damage}, stun: ${f.stun},
    deep: ${flat(f.deep)},
    shallow: ${flat(f.shallow)},
    push: [${f.push.join(', ')}]   // casillas de arrastre según la columna
  },
  units: [
${m.units.map(u => '    ' + flat(u)).join(',\n')}
  ]
};
`;
}

// Lee un mapa exportado (o JSON). No ejecuta nada: es un lector mínimo de literales.
export function textToMap(text) {
  const src = String(text);
  let i = src.indexOf('export default');
  i = i >= 0 ? i + 'export default'.length : 0;
  const fail = what => { throw new Error(`No pude leer el mapa: ${what}.`); };
  const skip = () => {
    for (;;) {
      while (i < src.length && /\s/.test(src[i])) i++;
      if (src.startsWith('//', i)) { while (i < src.length && src[i] !== '\n') i++; }
      else if (src.startsWith('/*', i)) { const e = src.indexOf('*/', i + 2); i = e < 0 ? src.length : e + 2; }
      else break;
    }
  };
  const value = () => {
    skip();
    const c = src[i];
    if (c === '{') {
      const out = {};
      i++;
      for (;;) {
        skip();
        if (src[i] === '}') { i++; return out; }
        let k;
        if (src[i] === '"' || src[i] === "'") k = value();
        else { const m = /^[A-Za-z_$][\w$]*/.exec(src.slice(i, i + 60)); if (!m) fail('esperaba el nombre de un dato'); k = m[0]; i += k.length; }
        skip();
        if (src[i] !== ':') fail(`falta «:» después de ${k}`);
        i++;
        out[k] = value();
        skip();
        if (src[i] === ',') i++;
        else if (src[i] !== '}') fail('falta una coma o una llave de cierre');
      }
    }
    if (c === '[') {
      const out = [];
      i++;
      for (;;) {
        skip();
        if (src[i] === ']') { i++; return out; }
        out.push(value());
        skip();
        if (src[i] === ',') i++;
        else if (src[i] !== ']') fail('falta una coma o un corchete de cierre');
      }
    }
    if (c === '"' || c === "'") {
      let out = '';
      i++;
      while (i < src.length && src[i] !== c) {
        if (src[i] === '\\') { i++; out += src[i] === 'n' ? '\n' : src[i]; } else out += src[i];
        i++;
      }
      if (i >= src.length) fail('hay un texto sin cerrar');
      i++;
      return out;
    }
    const m = /^(-?\d+(\.\d+)?|true|false|null)/.exec(src.slice(i, i + 30));
    if (!m) fail('hay algo que no es un mapa');
    i += m[0].length;
    return m[0] === 'true' ? true : m[0] === 'false' ? false : m[0] === 'null' ? null : Number(m[0]);
  };
  return cleanMap(value());
}

/* ---------- guardado en el navegador ---------- */

export function loadStoredMap() {
  try {
    const raw = globalThis.localStorage?.getItem(MAP_KEY);
    return raw ? cleanMap(JSON.parse(raw)) : null;
  } catch { return null; }
}
export function storeMap(map) {
  try { globalThis.localStorage?.setItem(MAP_KEY, JSON.stringify(cleanMap(map))); return true; } catch { return false; }
}
export function clearStoredMap() {
  try { globalThis.localStorage?.removeItem(MAP_KEY); } catch { /* nada que borrar */ }
}
export const sameMap = (a, b) => JSON.stringify(cleanMap(a)) === JSON.stringify(cleanMap(b));
