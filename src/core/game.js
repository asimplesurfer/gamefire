// Reglas del juego, sin nada de pantalla. El estado es un objeto plano (JSON): se puede
// guardar, restaurar y simular desde Node. Cada acción cambia el estado y devuelve una
// lista de eventos que la capa visual anima.

import { CLASSES, WEAPONS, triangle } from '../data/classes.js';
import { WALKABLE, OPAQUE, EXITS, MAX_STEP, heightOf } from '../data/terrain.js';
import { nextRandom } from './rng.js';

export const DIRS = [[0, -1], [1, 0], [0, 1], [-1, 0]];
export const key = (x, y) => (y << 6) | x;
export const keyX = k => k & 63;
export const keyY = k => k >> 6;

/* ---------- creación ---------- */

export function createGame(chapter, seed = 1) {
  const s = {
    v: 2,
    chapter: chapter.id,
    seed, rng: seed >>> 0,
    w: chapter.rows[0].length,
    h: chapter.rows.length,
    tiles: chapter.rows.map(r => r.split('')),
    fallPerTurn: chapter.fallPerTurn,
    fallen: 0,
    npcNeeded: chapter.npcNeeded,
    turn: 1,
    phase: 'player',
    leverPulled: false,
    flood: { turns: 0, ...structuredClone(chapter.flood), duration: chapter.flood.turns },
    units: chapter.units.map(makeUnit),
    escapedNpc: 0,
    lostNpc: 0,
    result: null,
    reason: null,
    flags: {}
  };
  s.flood.turns = 0;
  while (s.flood.push.length < s.w) s.flood.push.push(0);
  // de entrada, cada bando mira hacia donde está el otro
  for (const u of s.units) {
    const otros = s.units.filter(o => !friendly(o, u));
    if (otros.length) face(u, otros.reduce((a, o) => a + o.x, 0) / otros.length, otros.reduce((a, o) => a + o.y, 0) / otros.length);
  }
  startPhase(s, 'player');
  return s;
}

function makeUnit(def, i) {
  const c = CLASSES[def.cls];
  return {
    id: def.id || def.cls + i,
    name: def.name || c.name,
    cls: def.cls, team: def.team, look: def.look || def.cls,
    x: def.x, y: def.y, home: [def.x, def.y],
    hp: c.hp, maxhp: c.hp, str: c.str, skl: c.skl, spd: c.spd, def: c.def, mov: c.mov,
    weapon: c.weapon,
    ai: def.ai || null, leash: def.leash ?? null,
    dir: [0, 1],                          // hacia dónde mira: [dx, dy]
    acted: false, alive: true, escaped: false,
    stun: 0, wet: false, noShield: false
  };
}

/* ---------- consultas ---------- */

export const classOf = u => CLASSES[u.cls];
export const weaponOf = u => (u.weapon ? WEAPONS[u.weapon] : null);
export const onMap = u => u.alive && !u.escaped;
export const sideOf = u => (u.team === 'enemy' ? 'guard' : 'folk');
export const friendly = (a, b) => sideOf(a) === sideOf(b);
export const unitById = (s, id) => s.units.find(u => u.id === id);

export function inMap(s, x, y) { return x >= 0 && y >= 0 && x < s.w && y < s.h - s.fallen; }
export function tileAt(s, x, y) { return inMap(s, x, y) ? s.tiles[y][x] : ' '; }
export function walkable(s, x, y) { return WALKABLE.has(tileAt(s, x, y)); }
// ¿se puede dar el paso de una casilla a la de al lado? No, si hay más de medio piso de desnivel.
export function canStep(s, x0, y0, x1, y1) {
  return walkable(s, x1, y1) && Math.abs(heightOf(tileAt(s, x1, y1)) - heightOf(tileAt(s, x0, y0))) <= MAX_STEP;
}
export function isExit(s, x, y) { return EXITS.has(tileAt(s, x, y)); }
export function unitAt(s, x, y) { return s.units.find(u => onMap(u) && u.x === x && u.y === y) || null; }

export function occupancy(s) {
  const m = new Map();
  for (const u of s.units) if (onMap(u)) m.set(key(u.x, u.y), u);
  return m;
}

// filas que se sueltan al final de este turno
export function doomed(s, y) { return y >= s.h - s.fallen - s.fallPerTurn; }
// turnos que quedan (contando este) antes de que caiga la fila y
export function turnsUntilFall(s, y) { return Math.ceil((s.h - s.fallen - y) / s.fallPerTurn); }
export function turnsLeft(s) { return turnsUntilFall(s, 0); }

const inRect = (r, x, y) => x >= r.x0 && x <= r.x1 && y >= r.y0 && y <= r.y1;
export function waterAt(s, x, y) {
  if (s.flood.turns <= 0 || !walkable(s, x, y)) return 0;
  if (inRect(s.flood.deep, x, y)) return 2;
  if (inRect(s.flood.shallow, x, y)) return 1;
  return 0;
}
export function moveCost(s, x, y) { return waterAt(s, x, y) === 2 ? 2 : 1; }

/* ---------- movimiento ---------- */

// Casillas alcanzables: Map clave -> { x, y, cost, prev }. Se puede atravesar a los
// propios, no a los contrarios.
export function reachable(s, u, occ = occupancy(s), maxCost = u.mov) {
  const out = new Map();
  const start = key(u.x, u.y);
  out.set(start, { x: u.x, y: u.y, cost: 0, prev: -1 });
  const open = [start];
  while (open.length) {
    let bi = 0;
    for (let i = 1; i < open.length; i++) if (out.get(open[i]).cost < out.get(open[bi]).cost) bi = i;
    const k = open.splice(bi, 1)[0];
    const n = out.get(k);
    for (const [dx, dy] of DIRS) {
      const x = n.x + dx, y = n.y + dy;
      if (!canStep(s, n.x, n.y, x, y)) continue;
      const o = occ.get(key(x, y));
      if (o && o !== u && !friendly(o, u)) continue;
      const c = n.cost + moveCost(s, x, y);
      if (c > maxCost) continue;
      const kk = key(x, y);
      const old = out.get(kk);
      if (!old || c < old.cost) {
        out.set(kk, { x, y, cost: c, prev: k });
        if (!open.includes(kk)) open.push(kk);
      }
    }
  }
  return out;
}

export function canStop(occ, u, x, y) {
  const o = occ.get(key(x, y));
  return !o || o === u;
}

export function pathTo(reach, x, y) {
  const path = [];
  let k = key(x, y);
  while (k !== -1 && reach.has(k)) {
    const n = reach.get(k);
    path.unshift([n.x, n.y]);
    k = n.prev;
  }
  return path;
}

// Distancia a pie desde un conjunto de casillas, ignorando unidades. Para la IA.
export function distanceField(s, goals) {
  const out = new Map();
  const q = [];
  for (const [x, y] of goals) {
    if (!inMap(s, x, y)) continue;
    out.set(key(x, y), 0);
    q.push([x, y]);
  }
  for (let i = 0; i < q.length; i++) {
    const [cx, cy] = q[i];
    const d = out.get(key(cx, cy));
    for (const [dx, dy] of DIRS) {
      const x = cx + dx, y = cy + dy;
      if (!canStep(s, cx, cy, x, y) || out.has(key(x, y))) continue;
      out.set(key(x, y), d + 1);
      q.push([x, y]);
    }
  }
  return out;
}

export function exitTiles(s, ch) {
  const out = [];
  for (let y = 0; y < s.h - s.fallen; y++) for (let x = 0; x < s.w; x++) if (s.tiles[y][x] === ch) out.push([x, y]);
  return out;
}

/* ---------- combate ---------- */

export function lineOfSight(s, x0, y0, x1, y1) {
  const dx = x1 - x0, dy = y1 - y0;
  const n = Math.max(Math.abs(dx), Math.abs(dy)) * 2;
  for (let i = 1; i < n; i++) {
    const x = Math.round(x0 + (dx * i) / n), y = Math.round(y0 + (dy * i) / n);
    if ((x === x0 && y === y0) || (x === x1 && y === y1)) continue;
    if (OPAQUE.has(tileAt(s, x, y))) return false;
  }
  return true;
}

export function canHit(s, u, ax, ay, tx, ty) {
  const w = weaponOf(u);
  if (!w) return false;
  const d = Math.abs(ax - tx) + Math.abs(ay - ty);
  if (d < w.min || d > w.max) return false;
  return d === 1 || lineOfSight(s, ax, ay, tx, ty);
}

export function targetsFrom(s, u, x, y) {
  if (!weaponOf(u)) return [];
  return s.units.filter(t => onMap(t) && !friendly(t, u) && canHit(s, u, x, y, t.x, t.y));
}

// Muro de escudos: +2 Def por lancero adyacente (máx. +4) contra ataques de frente
// (desde el sur). Por el costado o por la espalda vale la mitad.
export function wallBonus(s, d, fromY) {
  if (!classOf(d).wall || d.noShield || d.stun > 0) return 0;
  let n = 0;
  for (const [dx, dy] of DIRS) {
    const o = unitAt(s, d.x + dx, d.y + dy);
    if (o && o.team === d.team && classOf(o).wall && !o.noShield && o.stun === 0) n++;
  }
  n = Math.min(n, 2);
  return fromY !== undefined && fromY <= d.y ? n : n * 2;
}

export function defenseOf(s, d, fromY) {
  return d.def - (d.noShield ? 2 : 0) + wallBonus(s, d, fromY);
}

function strike(s, a, d, ax, ay, dx, dy) {
  const w = weaponOf(a);
  if (!w) return null;
  const dist = Math.abs(ax - dx) + Math.abs(ay - dy);
  if (dist < w.min || dist > w.max) return null;
  if (dist > 1 && !lineOfSight(s, ax, ay, dx, dy)) return null;
  const tri = triangle(w, weaponOf(d));
  const dmg = Math.max(0, a.str + w.mt + tri - defenseOf(s, d, ay));
  let hit = w.hit + a.skl * 2 + tri * 15 - (d.stun > 0 ? 0 : d.spd * 2) - (a.wet && w.type === 'arco' ? 25 : 0);
  hit = Math.max(0, Math.min(100, hit));
  return { dmg, hit, times: a.spd - d.spd >= 4 ? 2 : 1, tri };
}

// Pronóstico de a atacando a d desde (ax, ay). back es la respuesta de d, o null.
export function forecast(s, a, d, ax = a.x, ay = a.y) {
  const out = strike(s, a, d, ax, ay, d.x, d.y);
  const back = d.stun > 0 ? null : strike(s, d, a, d.x, d.y, ax, ay);
  return { out, back };
}

export function expectedDamage(st) { return st ? (st.dmg * st.hit * st.times) / 100 : 0; }

/* ---------- acciones ---------- */

export function commandsAt(s, u, x = u.x, y = u.y) {
  const c = { attack: [], heal: [], open: [], lever: false, escape: false };
  const cls = classOf(u);
  c.attack = targetsFrom(s, u, x, y);
  for (const [dx, dy] of DIRS) {
    const tx = x + dx, ty = y + dy;
    const t = tileAt(s, tx, ty);
    if (cls.opens && t === 'D') c.open.push([tx, ty]);
    if (cls.lever && t === 'L' && !s.leverPulled) c.lever = true;
    if (cls.heal) {
      const o = unitAt(s, tx, ty);
      if (o && o !== u && friendly(o, u) && o.hp < o.maxhp) c.heal.push(o);
    }
  }
  c.escape = isExit(s, x, y);
  return c;
}

// Deja a la unidad mirando hacia una casilla (por el eje en que queda más lejos).
export function face(u, x, y) {
  const dx = x - u.x, dy = y - u.y;
  if (dx || dy) u.dir = Math.abs(dx) > Math.abs(dy) ? [Math.sign(dx), 0] : [0, Math.sign(dy)];
}

// Mueve la unidad. Queda mirando hacia donde dio el último paso (con el camino, si se sabe).
export function moveUnit(s, u, x, y, path = null) {
  const n = path ? path.length : 0;
  if (n > 1) u.dir = [path[n - 1][0] - path[n - 2][0], path[n - 1][1] - path[n - 2][1]];
  else face(u, x, y);
  u.x = x; u.y = y;
}

export function actWait(s, u) { u.acted = true; return []; }

export function actAttack(s, a, d) {
  const ev = [];
  const f = forecast(s, a, d);
  face(a, d.x, d.y);
  if (f.back) face(d, a.x, a.y);            // quien contesta se da vuelta
  const order = [];
  if (f.out) order.push([a, d, f.out]);
  if (f.back) order.push([d, a, f.back]);
  if (f.out && f.out.times === 2) order.push([a, d, f.out]);
  if (f.back && f.back.times === 2) order.push([d, a, f.back]);
  for (const [x, y, st] of order) {
    if (!x.alive || !y.alive) break;
    const hit = nextRandom(s) * 100 < st.hit;
    const dmg = hit ? st.dmg : 0;
    y.hp = Math.max(0, y.hp - dmg);
    ev.push({ t: 'strike', from: x.id, to: y.id, hit, dmg, hp: y.hp });
    if (y.hp === 0) kill(s, y, ev, 'combat');
  }
  a.acted = true;
  return ev;
}

export function actHeal(s, u, target) {
  const amount = Math.min(classOf(u).heal, target.maxhp - target.hp);
  face(u, target.x, target.y);
  target.hp += amount;
  u.acted = true;
  return [{ t: 'heal', from: u.id, to: target.id, amount, hp: target.hp }];
}

// Las casillas de una puerta: la que se toca y las cerradas pegadas a ella, que son hojas
// de la misma puerta.
export function doorTiles(s, x, y) {
  const out = [[x, y]];
  for (let i = 0; i < out.length; i++) {
    for (const [dx, dy] of DIRS) {
      const tx = out[i][0] + dx, ty = out[i][1] + dy;
      if (tileAt(s, tx, ty) === 'D' && !out.some(p => p[0] === tx && p[1] === ty)) out.push([tx, ty]);
    }
  }
  return out;
}

// Abre una puerta entera: todas sus casillas de una vez.
export function actOpen(s, u, x, y) {
  const ev = [];
  for (const [tx, ty] of doorTiles(s, x, y)) {
    s.tiles[ty][tx] = 'd';
    ev.push({ t: 'open', x: tx, y: ty, by: u.id });
  }
  face(u, x, y);
  u.acted = true;
  return ev;
}

export function actEscape(s, u) {
  u.escaped = true;
  u.acted = true;
  if (u.team === 'ally') s.escapedNpc++;
  if (u.id === 'lena' && !s.leverPulled) s.flags.lenaFled = true;
  const ev = [{ t: 'escape', id: u.id }];
  checkResult(s, ev);
  return ev;
}

// Lena vuelca el acueducto sobre la avenida.
export function actLever(s, u) {
  const ev = [{ t: 'lever', by: u.id }];
  const f = s.flood;
  s.leverPulled = true;
  s.flags.lenaHelped = true;
  f.turns = f.duration;
  ev.push({ t: 'flood' });
  // de sur a norte, para que los de adelante dejen sitio a los de atrás
  const hit = s.units.filter(o => onMap(o) && inRect(f.deep, o.x, o.y)).sort((a, b) => b.y - a.y);
  for (const o of hit) {
    const want = f.push[o.x] || 0;
    let y = o.y, moved = 0;
    while (moved < want && canStep(s, o.x, y, o.x, y + 1) && !unitAt(s, o.x, y + 1)) { y++; moved++; }
    if (weaponOf(o) && weaponOf(o).type === 'arco') o.wet = true;
    const swept = moved >= 2;
    if (swept) {
      o.stun = f.stun;
      o.acted = true;
      if (classOf(o).wall) o.noShield = true;
      if (o.team === 'enemy') { o.ai = 'regroup'; o.leash = null; }
      o.hp = Math.max(1, o.hp - f.damage);
    }
    if (moved > 0) {
      ev.push({ t: 'push', id: o.id, from: [o.x, o.y], to: [o.x, y], swept, hp: o.hp });
      o.y = y;
    }
  }
  u.acted = true;
  return ev;
}

function kill(s, u, ev, cause) {
  u.alive = false;
  u.hp = 0;
  if (u.team === 'ally') s.lostNpc++;
  ev.push({ t: 'die', id: u.id, cause });
  checkResult(s, ev);
}

function checkResult(s, ev) {
  if (s.result) return;
  const cayo = unitById(s, 'cayo'), lena = unitById(s, 'lena');
  const npcs = s.units.filter(u => u.team === 'ally');
  const stillPossible = npcs.filter(u => u.alive).length;   // vivos en el mapa + ya escapados
  let result = null, reason = null;
  if (cayo && !cayo.alive) { result = 'defeat'; reason = 'cayo'; }
  else if (lena && !lena.alive) { result = 'defeat'; reason = 'lena'; }
  else if (stillPossible < s.npcNeeded) { result = 'defeat'; reason = 'npc'; }
  else if ((!cayo || cayo.escaped) && (!lena || lena.escaped) && s.escapedNpc >= s.npcNeeded) { result = 'victory'; }
  if (result) {
    s.result = result;
    s.reason = reason;
    ev.push({ t: 'result', result, reason });
  }
}

/* ---------- fases ---------- */

const ORDER = ['player', 'ally', 'enemy'];

export function startPhase(s, team) {
  s.phase = team;
  for (const u of s.units) if (u.team === team && onMap(u)) u.acted = u.stun > 0;
}

export function pendingUnits(s, team = s.phase) {
  return s.units.filter(u => u.team === team && onMap(u) && !u.acted);
}

// Cierra la fase actual. Tras la fase enemiga cae el suelo y empieza el turno siguiente.
export function endPhase(s) {
  const ev = [];
  if (s.result) return ev;
  for (const u of s.units) if (u.team === s.phase && u.stun > 0) u.stun--;
  const i = ORDER.indexOf(s.phase);
  if (i < ORDER.length - 1) {
    startPhase(s, ORDER[i + 1]);
    ev.push({ t: 'phase', team: s.phase });
    return ev;
  }
  // derrumbe
  const rows = [];
  for (let n = 0; n < s.fallPerTurn && s.fallen < s.h; n++) { rows.push(s.h - s.fallen - 1); s.fallen++; }
  const victims = s.units.filter(u => onMap(u) && rows.includes(u.y));
  ev.push({ t: 'collapse', rows, victims: victims.map(u => u.id) });
  for (const u of victims) kill(s, u, ev, 'fall');
  if (s.flood.turns > 0) { s.flood.turns--; if (s.flood.turns === 0) ev.push({ t: 'drain' }); }
  if (s.result) return ev;
  s.turn++;
  ev.push({ t: 'turn', n: s.turn });
  startPhase(s, 'player');
  ev.push({ t: 'phase', team: 'player' });
  return ev;
}
