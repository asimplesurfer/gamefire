// Juega el capítulo 1 muchas veces con un jugador automático sencillo, para medir la
// dificultad con y sin la palanca.   node tools/simulate.mjs [partidas]
import { chapter1 } from '../src/data/chapter1.js';
import {
  DIRS, createGame, endPhase, key, onMap, occupancy, reachable, canStop, distanceField, exitTiles,
  doomed, turnsLeft, isExit, commandsAt, moveUnit, actWait, actAttack, actEscape, actOpen, actLever,
  actHeal, unitById, targetsFrom, forecast, expectedDamage
} from '../src/core/game.js';
import { planAlly, planEnemy, aiOrder, buildThreat, threatAt } from '../src/core/ai.js';

// Casillas de un tipo a las que la unidad puede arrimarse: [x, y, desdeX, desdeY].
function standsFor(s, u, ch) {
  const field = distanceField(s, [[u.x, u.y]]);
  const out = [];
  for (let y = 0; y < s.h - s.fallen; y++) for (let x = 0; x < s.w; x++) {
    if (s.tiles[y][x] !== ch) continue;
    const stand = DIRS.map(([dx, dy]) => [x + dx, y + dy]).filter(p => field.has(key(p[0], p[1])))
      .sort((a, b) => field.get(key(a[0], a[1])) - field.get(key(b[0], b[1])))[0];
    if (stand) out.push([x, y, stand[0], stand[1]]);
  }
  return out;
}
const FAR_DOOR = new WeakMap();   // por partida: la puerta más cercana a la salida

function apply(s, u, p) {
  moveUnit(s, u, p.x, p.y);
  if (!p.action) return actWait(s, u);
  if (p.action.type === 'attack') return actAttack(s, u, unitById(s, p.action.target));
  if (p.action.type === 'escape') return actEscape(s, u);
  return actWait(s, u);
}

function stopsOf(s, u) {
  const occ = occupancy(s);
  const reach = reachable(s, u, occ);
  return [...reach.values()].filter(n => canStop(occ, u, n.x, n.y));
}
const nearest = (s, stops, field) => stops.filter(p => !doomed(s, p.y))
  .sort((a, b) => (field.get(key(a.x, a.y)) ?? 99) - (field.get(key(b.x, b.y)) ?? 99) || a.cost - b.cost)[0];

function botLena(s, u, st) {
  const lever = st.lever && !s.leverPulled ? standsFor(s, u, 'L')[0] : null;
  const want = !!lever;
  const high = exitTiles(s, 'e');
  const field = distanceField(s, want ? [[lever[2], lever[3]]] : high.length ? high : exitTiles(s, 'E'));
  const n = nearest(s, stopsOf(s, u), field);
  if (n) moveUnit(s, u, n.x, n.y);
  const c = commandsAt(s, u);
  if (want && c.lever && s.turn >= (st.leverAt || 0)) return actLever(s, u);
  if (!want && c.escape) return actEscape(s, u);
  return actWait(s, u);
}

function botUrraca(s, u, st) {
  // de la más cercana al fondo a la más lejana; con rush, solo la que da detrás de la Guardia
  const closed = standsFor(s, u, 'D').sort((a, b) => b[1] - a[1]);
  if (!FAR_DOOR.has(s)) FAR_DOOR.set(s, closed.length ? closed[closed.length - 1].slice(0, 2).join() : '');
  const doors = st.rush ? closed.filter(d => d.slice(0, 2).join() === FAR_DOOR.get(s)) : closed;
  if (!doors.length) { u.ai = 'milicia'; const p = planAlly(s, u); u.ai = null; return apply(s, u, p); }
  const [dx, dy, sx, sy] = doors[0];
  const n = nearest(s, stopsOf(s, u), distanceField(s, [[sx, sy]]));
  if (n) moveUnit(s, u, n.x, n.y);
  if (commandsAt(s, u).open.some(([x, y]) => x === dx && y === dy)) return actOpen(s, u, dx, dy);
  return actWait(s, u);
}

function botCayo(s, u) {
  const stops = stopsOf(s, u), threat = buildThreat(s);
  const exitField = distanceField(s, exitTiles(s, 'E'));
  const left = turnsLeft(s);
  const d0 = exitField.get(key(u.x, u.y));
  const hurry = d0 !== undefined && Math.ceil(d0 / u.mov) >= left - 1;
  const exit = stops.find(p => isExit(s, p.x, p.y));
  if (exit && (s.escapedNpc >= s.npcNeeded - 2 || hurry || left <= 3)) { moveUnit(s, u, exit.x, exit.y); return actEscape(s, u); }
  let best = null;
  for (const p of stops) {
    if (doomed(s, p.y)) continue;
    const inc = threatAt(s, threat, u, p.x, p.y);
    const base = -(exitField.get(key(p.x, p.y)) ?? 60) - inc * 1.5 - (inc >= u.hp * 0.7 ? 200 : 0) - p.cost * 0.01;
    if (!best || base > best.sc) best = { sc: base, p, t: null };
    for (const t of targetsFrom(s, u, p.x, p.y)) {
      const f = forecast(s, u, t, p.x, p.y);
      if (!f.out || f.out.dmg <= 0) continue;
      const sc = base + expectedDamage(f.out) * 1.2 + (f.out.dmg * f.out.times >= t.hp ? 20 : 0) - expectedDamage(f.back);
      if (sc > best.sc) best = { sc, p, t };
    }
  }
  if (!best) return actWait(s, u);
  moveUnit(s, u, best.p.x, best.p.y);
  return best.t ? actAttack(s, u, best.t) : actWait(s, u);
}

function botPia(s, u) {
  const cayo = unitById(s, 'cayo');
  const stops = stopsOf(s, u), threat = buildThreat(s);
  const exit = stops.find(p => isExit(s, p.x, p.y));
  const follow = onMap(cayo);
  if (exit && (!follow || turnsLeft(s) <= 3)) { moveUnit(s, u, exit.x, exit.y); return actEscape(s, u); }
  const field = distanceField(s, follow ? [[cayo.x, cayo.y]] : exitTiles(s, 'E'));
  let best = null;
  for (const p of stops) {
    if (doomed(s, p.y)) continue;
    const base = -(field.get(key(p.x, p.y)) ?? 60) - threatAt(s, threat, u, p.x, p.y) * 3 - (follow && p.y <= cayo.y ? 6 : 0);
    if (!best || base > best.sc) best = { sc: base, p, t: null };
    for (const t of commandsAt(s, u, p.x, p.y).heal) {
      const miss = t.maxhp - t.hp;
      if (miss < 5) continue;
      const sc = base + Math.min(10, miss) * (t.id === 'cayo' ? 3 : 1.5);
      if (sc > best.sc) best = { sc, p, t };
    }
  }
  if (!best) return actWait(s, u);
  moveUnit(s, u, best.p.x, best.p.y);
  return best.t ? actHeal(s, u, best.t) : actWait(s, u);
}

export function play(seed, st, trace) {
  const s = createGame(chapter1, seed);
  const bots = { lena: botLena, urraca: botUrraca, cayo: botCayo, pia: botPia };
  let guard = 0;
  while (!s.result && guard++ < 60) {
    for (const id of ['lena', 'urraca', 'cayo', 'pia']) {
      const u = unitById(s, id);
      if (!s.result && onMap(u) && !u.acted) bots[id](s, u, st);
    }
    for (const team of ['ally', 'enemy']) {
      if (s.result) break;
      endPhase(s);
      for (const u of aiOrder(s, team)) {
        if (s.result) break;
        if (onMap(u) && !u.acted) apply(s, u, team === 'ally' ? planAlly(s, u) : planEnemy(s, u));
      }
    }
    if (trace) trace(s);
    if (!s.result) endPhase(s);
  }
  return s;
}

export function ascii(s) {
  const occ = occupancy(s);
  const glyph = u => u.id === 'lena' ? '@' : u.id === 'cayo' ? 'C' : u.id === 'pia' ? 'P' : u.id === 'urraca' ? 'U'
    : u.cls === 'civil' ? 'c' : u.cls === 'miliciano' ? 'm' : u.cls === 'lancero' ? (u.stun ? 'x' : 'l') : 'a';
  const rows = [];
  for (let y = 0; y < s.h - s.fallen; y++) {
    let r = String(y).padStart(2) + ' ';
    for (let x = 0; x < s.w; x++) { const u = occ.get(key(x, y)); r += u ? glyph(u) : s.tiles[y][x]; }
    rows.push(r);
  }
  return rows.join('\n');
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const N = Number(process.argv[2]) || 200;
  const strategies = {
    'palanca, abre las tres puertas': { lever: true },
    'palanca, directo a la puerta del fondo': { lever: true, rush: true },
    'huye, abre las tres puertas': { lever: false },
    'huye, directo a la puerta del fondo': { lever: false, rush: true }
  };
  for (const [name, st] of Object.entries(strategies)) {
    const t = { win: 0, turns: 0, npc: 0, civ: 0, mil: 0, why: {} };
    for (let i = 1; i <= N; i++) {
      const s = play(i * 7919, st);
      if (s.result === 'victory') { t.win++; t.turns += s.turn; }
      else t.why[s.reason || 'tiempo'] = (t.why[s.reason || 'tiempo'] || 0) + 1;
      t.npc += s.escapedNpc;
      t.civ += s.units.filter(u => u.cls === 'civil' && u.escaped).length;
      t.mil += s.units.filter(u => u.cls === 'miliciano' && u.escaped).length;
    }
    console.log(`${name.padEnd(40)} victorias ${(100 * t.win / N).toFixed(0).padStart(3)}%  turno medio ${(t.turns / Math.max(1, t.win)).toFixed(1)}` +
      `  vecinos a salvo ${(t.npc / N).toFixed(1)} (civiles ${(t.civ / N).toFixed(1)}, milicia ${(t.mil / N).toFixed(1)})  derrotas ${JSON.stringify(t.why)}`);
  }
}
