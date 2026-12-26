// IA de la Guardia y de los vecinos. Cada plan dice a dónde va la unidad y qué hace
// al llegar; quien lo ejecuta (el juego o el simulador) aplica el movimiento y la acción.

import { triangle } from '../data/classes.js';
import {
  DIRS, key, onMap, weaponOf, classOf, occupancy, reachable, canStop, pathTo, distanceField,
  exitTiles, targetsFrom, forecast, expectedDamage, lineOfSight, walkable, isExit, doomed,
  turnsLeft, unitAt, unitById
} from './game.js';

const stay = u => ({ x: u.x, y: u.y, path: [[u.x, u.y]], action: null });
const go = (reach, n, action) => ({ x: n.x, y: n.y, path: pathTo(reach, n.x, n.y), action });

/* ---------- la Guardia ---------- */

function wallBuddies(s, e) {
  let n = 0;
  for (const [dx, dy] of DIRS) {
    const o = unitAt(s, e.x + dx, e.y + dy);
    if (o && o.team === e.team && classOf(o).wall && !o.noShield) n++;
  }
  return n;
}

function effectiveMode(s, e) {
  if (e.ai === 'wall' && wallBuddies(s, e) === 0) return 'zone';   // se quedó solo: rompe filas
  return e.ai;
}

// Casillas donde puede terminar su turno un enemigo, según su modo:
//   guard    no se mueve                 wall     aguanta la línea, solo ataca lo adyacente
//   support  se mueve detrás de la línea zone     ataca lo que tenga a su alcance
//   regroup  arrastrado por el agua: vuelve a su puesto
function enemyStops(s, e, occ) {
  const own = [{ x: e.x, y: e.y, cost: 0 }];
  if (e.stun > 0) return { stops: [], reach: null };
  const mode = effectiveMode(s, e);
  if (e.mov === 0 || mode === 'guard') return { stops: own, reach: null };
  if (mode === 'wall' && !doomed(s, e.y)) return { stops: own, reach: null };
  const reach = reachable(s, e, occ);
  let stops = [...reach.values()].filter(n => canStop(occ, e, n.x, n.y));
  if (mode === 'regroup') {
    // vuelve a su puesto por el camino más corto y pega solo si le queda alguien a mano
    const field = distanceField(s, [e.home]);
    const d = n => field.get(key(n.x, n.y)) ?? 99;
    const safe = stops.filter(n => !doomed(s, n.y));
    const n = (safe.length ? safe : stops).sort((a, b) => d(a) - d(b) || a.cost - b.cost)[0];
    return { stops: [n], reach };
  }
  if (mode === 'support' && e.leash !== null && s.units.some(o => onMap(o) && o.ai === 'wall')) {
    stops = stops.filter(n => n.y <= e.leash || (n.x === e.x && n.y === e.y));
  }
  return { stops, reach };
}

// Para cada enemigo, las casillas que puede atacar en su próxima fase.
export function buildThreat(s, occ = occupancy(s)) {
  const list = [];
  for (const e of s.units) {
    if (!onMap(e) || e.team !== 'enemy') continue;
    const w = weaponOf(e);
    if (!w) continue;
    const { stops } = enemyStops(s, e, occ);
    const tiles = new Set();
    for (const p of stops) {
      for (let dy = -w.max; dy <= w.max; dy++) {
        for (let dx = -w.max; dx <= w.max; dx++) {
          const d = Math.abs(dx) + Math.abs(dy);
          if (d < w.min || d > w.max) continue;
          const x = p.x + dx, y = p.y + dy;
          if (tiles.has(key(x, y)) || !walkable(s, x, y)) continue;
          if (d === 1 || lineOfSight(s, p.x, p.y, x, y)) tiles.add(key(x, y));
        }
      }
    }
    list.push({ e, tiles });
  }
  return list;
}

// Daño esperado que recibiría u si termina su turno en (x, y).
export function threatAt(s, threat, u, x, y) {
  let sum = 0;
  const k = key(x, y);
  for (const { e, tiles } of threat) {
    if (!tiles.has(k)) continue;
    const w = weaponOf(e);
    const tri = triangle(w, weaponOf(u));
    const dmg = Math.max(0, e.str + w.mt + tri - u.def);
    const hit = Math.max(0, Math.min(100, w.hit + e.skl * 2 + tri * 15 - u.spd * 2 - (e.wet ? 25 : 0)));
    sum += (dmg * hit) / 100;
  }
  return sum;
}

export function dangerTiles(s) {
  const all = new Set();
  for (const { tiles } of buildThreat(s)) for (const k of tiles) all.add(k);
  return all;
}

export function planEnemy(s, e) {
  if (!onMap(e) || e.stun > 0) return stay(e);
  const occ = occupancy(s);
  if (e.ai === 'wall' && wallBuddies(s, e) === 0) e.ai = 'zone';
  const { stops, reach } = enemyStops(s, e, occ);
  let best = null;
  for (const p of stops) {
    const fall = doomed(s, p.y) ? 1000 : 0;
    for (const t of targetsFrom(s, e, p.x, p.y)) {
      const f = forecast(s, e, t, p.x, p.y);
      if (!f.out || f.out.dmg <= 0) continue;
      let sc = expectedDamage(f.out);
      if (f.out.dmg * f.out.times >= t.hp) sc += (30 * f.out.hit) / 100;
      if (t.id === 'cayo') sc += 4;
      sc -= expectedDamage(f.back) * 0.4;
      sc -= p.cost * 0.05 + fall;
      if (!best || sc > best.sc) best = { sc, p, t };
    }
  }
  if (!best && e.ai === 'regroup' && stops.length && reach) return go(reach, stops[0], null);
  if (best && best.sc > -500) {
    return { x: best.p.x, y: best.p.y, path: reach ? pathTo(reach, best.p.x, best.p.y) : [[e.x, e.y]],
      action: { type: 'attack', target: best.t.id } };
  }
  // sin nadie a tiro: aguanta, salvo que el suelo se vaya
  if (doomed(s, e.y) && e.mov > 0) {
    const r = reachable(s, e, occ);
    const safe = [...r.values()].filter(n => canStop(occ, e, n.x, n.y) && !doomed(s, n.y))
      .sort((a, b) => a.y - b.y || a.cost - b.cost)[0];
    if (safe) return go(r, safe, null);
  }
  return stay(e);
}

/* ---------- los vecinos ---------- */

function context(s) {
  const occ = occupancy(s);
  return {
    occ,
    threat: buildThreat(s, occ),
    exitField: distanceField(s, exitTiles(s, 'E')),
    cayo: unitById(s, 'cayo'),
    urraca: unitById(s, 'urraca'),
    left: turnsLeft(s),
    fighters: s.units.filter(e => onMap(e) && e.team === 'enemy' && e.ai !== 'guard')
  };
}

// ¿le queda el tiempo justo para llegar a la salida?
function mustHurry(c, u) {
  const d = c.exitField.get(key(u.x, u.y));
  return d !== undefined && Math.ceil(d / u.mov) >= c.left - 1;
}

function stopsOf(s, u, c) {
  const reach = reachable(s, u, c.occ);
  const stops = [...reach.values()].filter(n => canStop(c.occ, u, n.x, n.y));
  const exit = stops.filter(n => isExit(s, n.x, n.y)).sort((a, b) => a.cost - b.cost)[0] || null;
  return { reach, stops, exit };
}

// Elige la parada con mejor nota. La nota la da score(n); el suelo que cae siempre pesa.
function pick(s, stops, score) {
  let best = null;
  for (const n of stops) {
    const sc = score(n) - (doomed(s, n.y) ? 1000 : 0) - n.cost * 0.01;
    if (!best || sc > best.sc) best = { sc, n };
  }
  return best && best.n;
}

// Civiles: escapan en cuanto pueden. Mientras tanto siguen a Cayo sin adelantarlo,
// evitando las casillas que la Guardia tiene a tiro.
function planCivil(s, u, c) {
  const { reach, stops, exit } = stopsOf(s, u, c);
  if (exit) return go(reach, exit, { type: 'escape' });
  const leader = c.cayo && onMap(c.cayo) ? c.cayo : null;
  const rush = !leader || mustHurry(c, u) || c.fighters.length === 0;
  const field = rush ? c.exitField : distanceField(s, [[leader.x, leader.y]]);
  const n = pick(s, stops, p => {
    const d = field.get(key(p.x, p.y));
    let sc = -(d === undefined ? 60 : d) * (rush ? 2 : 1.2);
    sc -= threatAt(s, c.threat, u, p.x, p.y) * 3;
    if (!rush && p.y <= leader.y) sc -= 8 + (leader.y - p.y) * 4;
    return sc;
  });
  return go(reach, n, null);
}

// casillas libres desde las que se puede pegar a un enemigo
function attackSpots(s, u, c) {
  const out = [];
  for (const e of s.units) {
    if (!onMap(e) || e.team !== 'enemy') continue;
    for (const [dx, dy] of DIRS) {
      const x = e.x + dx, y = e.y + dy;
      if (walkable(s, x, y) && canStop(c.occ, u, x, y)) out.push([x, y]);
    }
  }
  return out;
}

// Milicianos: pegan al que tengan a mano; si no, van hacia el enemigo más cercano;
// si no hay camino, siguen a Urraca. Se van cuando no queda Guardia o se acaba el tiempo.
function planMilicia(s, u, c) {
  const { reach, stops, exit } = stopsOf(s, u, c);
  const hurry = mustHurry(c, u);
  if (exit && (hurry || c.left <= 2)) return go(reach, exit, { type: 'escape' });

  let best = null;
  if (!hurry) {
    for (const p of stops) {
      if (doomed(s, p.y)) continue;
      for (const t of targetsFrom(s, u, p.x, p.y)) {
        const f = forecast(s, u, t, p.x, p.y);
        if (!f.out || f.out.dmg <= 0) continue;
        let sc = expectedDamage(f.out);
        if (f.out.dmg * f.out.times >= t.hp) sc += (25 * f.out.hit) / 100;
        sc -= expectedDamage(f.back) * 0.5;
        sc -= threatAt(s, c.threat, u, p.x, p.y) * 0.25 + p.cost * 0.05;
        if (!best || sc > best.sc) best = { sc, p, t };
      }
    }
  }
  const weak = u.hp <= 6;
  if (best && !(weak && exit)) return go(reach, best.p, { type: 'attack', target: best.t.id });
  if (exit && (c.fighters.length === 0 || weak)) return go(reach, exit, { type: 'escape' });

  let field = null;
  if (hurry || c.fighters.length === 0) field = c.exitField;
  else {
    const spots = attackSpots(s, u, c);
    const f = spots.length ? distanceField(s, spots) : null;
    if (f && f.get(key(u.x, u.y)) !== undefined) field = f;
    else if (c.urraca && onMap(c.urraca)) field = distanceField(s, [[c.urraca.x, c.urraca.y]]);
    else field = c.exitField;
  }
  const n = pick(s, stops, p => {
    const d = field.get(key(p.x, p.y));
    return -(d === undefined ? 60 : d) * 2 - threatAt(s, c.threat, u, p.x, p.y) * 0.5;
  });
  return go(reach, n, null);
}

export function planAlly(s, u) {
  if (!onMap(u) || u.stun > 0) return stay(u);
  const c = context(s);
  return u.ai === 'milicia' ? planMilicia(s, u, c) : planCivil(s, u, c);
}

// Orden en que actúan: primero los de más adelante, para que no se estorben.
export function aiOrder(s, team) {
  const list = s.units.filter(u => u.team === team && onMap(u) && !u.acted);
  if (team === 'ally') list.sort((a, b) => (a.ai === b.ai ? a.y - b.y : a.ai === 'milicia' ? -1 : 1));
  else list.sort((a, b) => b.y - a.y);
  return list;
}
