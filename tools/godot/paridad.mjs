// Traza de referencia para comprobar que las reglas y la IA de Godot (godot/src/core/)
// juegan exactamente igual que las de la web (src/core/). Juega partidas enteras con el
// jugador automático de tools/simulate.mjs y anota, turno a turno, una huella del estado
// completo; godot/tests/paridad.gd repite las mismas partidas y compara.
//
//   node tools/godot/paridad.mjs [partidas] [--sondas k] [--detalle i,j] [--salida archivo]
//   godot --headless --path godot --script res://tests/paridad.gd
//
//   partidas     semillas por política (40 si no se dice). Son las de simulate.mjs: i * 7919.
//   --sondas k   en las primeras k partidas de cada política (10 si no se dice) se anota
//                además, cada turno, una sonda: todas las consultas de game.js y ai.js sobre
//                ese estado y un turno más jugado con caminos y eventos.
//   --detalle    para depurar: guarda también los estados completos de esas partidas, y así
//                paridad.gd dice en qué unidad y en qué campo está la diferencia.
//   --salida     dónde se escribe la traza (godot/tests/paridad.json si no se dice).
//
// Hay que volver a correrlo cada vez que cambien las reglas, la IA o los datos de la web.

import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { chapter1 } from '../../src/data/chapter1.js';
import * as G from '../../src/core/game.js';
import * as AI from '../../src/core/ai.js';
import { play } from '../simulate.mjs';

// Las estrategias de tools/simulate.mjs, en el mismo orden, y una más que solo se usa acá:
// tirar de la palanca tarde, cuando la milicia ya está peleando.
const POLITICAS = {
  'palanca, abre las tres puertas': { lever: true },
  'palanca, directo a la puerta del fondo': { lever: true, rush: true },
  'huye, abre las tres puertas': { lever: false },
  'huye, directo a la puerta del fondo': { lever: false, rush: true },
  'palanca en el turno 5, abre las tres puertas': { lever: true, leverAt: 5 }
};

/* ---------- huellas ---------- */

// Un número con decimales (daño esperado, riesgo): se compara bit a bit.
class Real { constructor(v) { this.v = v; } }
const real = v => new Real(v);
const hex = v => { const b = Buffer.alloc(8); b.writeDoubleLE(v + 0); return b.toString('hex'); };

// Texto canónico de un valor, igual al que arma canon() en paridad.gd. Distingue enteros
// de decimales, así que también se nota si en Godot se cuela un float donde va un int.
export function canon(v) {
  if (v === null || v === undefined) return 'n';
  if (v === true) return 'T';
  if (v === false) return 'F';
  if (typeof v === 'number') return Number.isInteger(v) ? 'i' + v : 'f' + hex(v);
  if (typeof v === 'string') return JSON.stringify(v);
  if (v instanceof Real) return 'f' + hex(v.v);
  if (Array.isArray(v)) return '[' + v.map(canon).join(',') + ']';
  if (v instanceof Map) return '{' + [...v].map(([k, x]) => canon(k) + ':' + canon(x)).join(',') + '}';
  if (v instanceof Set) return '{' + [...v].map(k => canon(k) + ':T').join(',') + '}';
  return '{' + Object.entries(v).map(([k, x]) => JSON.stringify(k) + ':' + canon(x)).join(',') + '}';
}

const huella = v => crypto.createHash('md5').update(canon(v), 'utf8').digest('hex').slice(0, 8);

// Las partes de un valor (los elementos de una lista, los pares de un Map), para que con
// --detalle se pueda decir en cuál está la diferencia.
const partes = v => Array.isArray(v) ? v : v instanceof Map ? [...v] : v instanceof Set ? [...v].map(k => [k, true])
  : v && typeof v === 'object' && !(v instanceof Real) ? Object.entries(v) : [v];

/* ---------- sonda ---------- */

const ids = us => us.map(u => u.id);
const ordenes = c => ({ attack: ids(c.attack), heal: ids(c.heal), open: c.open, lever: c.lever, escape: c.escape });

// Todo lo que exportan game.js y ai.js, consultado sobre una copia del estado, y después
// un turno más: el jugador hace lo primero que tenga a mano y la IA juega con sus caminos.
// Devuelve una lista de [nombre, valor]; paridad.gd arma la misma.
export function sonda(s0) {
  const s = structuredClone(s0);
  const out = [];
  const add = (nombre, v) => out.push([nombre, v]);

  // el tablero, con una casilla de borde por fuera
  const filas = [];
  for (let y = -1; y <= s.h; y++) {
    const fila = [y, G.doomed(s, y), G.turnsUntilFall(s, y), ''];
    for (let x = -1; x <= s.w; x++) {
      const k = G.key(x, y);
      fila[3] += G.tileAt(s, x, y);
      fila.push(k, G.keyX(k), G.keyY(k),
        (G.inMap(s, x, y) ? 1 : 0) + (G.walkable(s, x, y) ? 2 : 0) + (G.isExit(s, x, y) ? 4 : 0) + G.waterAt(s, x, y) * 8 +
        G.moveCost(s, x, y) * 32 + (G.canStep(s, x, y, x + 1, y) ? 128 : 0) + (G.canStep(s, x, y, x, y + 1) ? 256 : 0) +
        (G.canStep(s, x + 1, y, x, y) ? 512 : 0) + (G.canStep(s, x, y + 1, x, y) ? 1024 : 0));
    }
    filas.push(fila);
  }
  add('tablero', filas);
  add('turnos', G.turnsLeft(s));
  add('salidas', [G.exitTiles(s, 'E'), G.exitTiles(s, 'e'), G.exitTiles(s, 'D'), G.exitTiles(s, 'L')]);
  add('campo', G.distanceField(s, G.exitTiles(s, 'E')));
  add('campo2', G.distanceField(s, [[-1, 3], [4, 9], [4, 9], [0, 8], [5, s.h]]));
  const occ = G.occupancy(s);
  add('ocupadas', [...occ].map(([k, u]) => [k, u.id]));
  const threat = AI.buildThreat(s);
  add('amenaza', threat.map(t => [t.e.id, t.tiles]));
  add('peligro', AI.dangerTiles(s));
  add('pendientes', [ids(G.pendingUnits(s)), ids(G.pendingUnits(s, 'player')), ids(G.pendingUnits(s, 'ally')), ids(G.pendingUnits(s, 'enemy'))]);
  add('orden', [ids(AI.aiOrder(s, 'ally')), ids(AI.aiOrder(s, 'enemy')), ids(AI.aiOrder(s, 'player'))]);

  // cada unidad: adónde llega, qué puede hacer y qué le espera contra cada contrario
  for (const u of s.units) {
    const w = G.weaponOf(u);
    add('unidad:' + u.id, [G.classOf(u).name, w ? w.name : null, G.onMap(u), G.sideOf(u), G.unitById(s, u.id) === u,
      G.unitAt(s, u.x, u.y) === u, G.friendly(u, s.units[0]), G.friendly(u, s.units[s.units.length - 1])]);
    if (!G.onMap(u)) continue;
    const reach = G.reachable(s, u);
    add('alcance:' + u.id, reach);
    add('alcance3:' + u.id, G.reachable(s, u, occ, 3));
    const paradas = [...reach.values()].filter(n => G.canStop(occ, u, n.x, n.y));
    const lejos = paradas[paradas.length - 1];
    add('camino:' + u.id, [G.pathTo(reach, lejos.x, lejos.y), G.pathTo(reach, u.x, u.y), G.pathTo(reach, -1, 0), G.pathTo(reach, u.x, s.h)]);
    add('ordenes:' + u.id, [ordenes(G.commandsAt(s, u)), ordenes(G.commandsAt(s, u, lejos.x, lejos.y))]);
    add('blancos:' + u.id, [ids(G.targetsFrom(s, u, u.x, u.y)), ids(G.targetsFrom(s, u, lejos.x, lejos.y))]);
    add('muro:' + u.id, [G.wallBonus(s, u), G.wallBonus(s, u, u.y - 1), G.wallBonus(s, u, u.y), G.wallBonus(s, u, u.y + 1),
      G.defenseOf(s, u), G.defenseOf(s, u, u.y - 1), G.defenseOf(s, u, u.y + 1)]);
    add('riesgo:' + u.id, [real(AI.threatAt(s, threat, u, u.x, u.y)), real(AI.threatAt(s, threat, u, lejos.x, lejos.y))]);
    const pron = [];
    for (const t of s.units) {
      if (!G.onMap(t) || G.friendly(t, u)) continue;
      const f = G.forecast(s, u, t);
      pron.push([t.id, f, real(G.expectedDamage(f.out)), real(G.expectedDamage(f.back)), G.forecast(s, u, t, lejos.x, lejos.y),
        G.canHit(s, u, u.x, u.y, t.x, t.y), G.lineOfSight(s, u.x, u.y, t.x, t.y)]);
    }
    add('pronostico:' + u.id, pron);
  }

  // hacia dónde queda mirando una unidad
  const m = { x: 5, y: 5, dir: [0, 1] };
  const giros = [];
  for (const [x, y] of [[5, 5], [7, 6], [4, 9], [5.5, 5.25], [3.5, 2.5], [5, 4.75], [6, 4]]) { G.face(m, x, y); giros.push([...m.dir]); }
  G.moveUnit(s, m, 6, 5); giros.push([m.x, m.y, ...m.dir]);
  G.moveUnit(s, m, 6, 5); giros.push([m.x, m.y, ...m.dir]);
  G.moveUnit(s, m, 4, 8, [[6, 5], [6, 6], [5, 6], [5, 7], [5, 8], [4, 8]]); giros.push([m.x, m.y, ...m.dir]);
  G.moveUnit(s, m, 4, 2, [[4, 8]]); giros.push([m.x, m.y, ...m.dir]);
  G.moveUnit(s, m, 1, 2, []); giros.push([m.x, m.y, ...m.dir]);
  add('giros', giros);

  // un turno más, con eventos y caminos
  const turno = [['derrumbe', G.endPhase(s)]];
  if (!s.result) {
    for (const u of G.pendingUnits(s)) {
      const c = G.commandsAt(s, u);
      if (c.lever) turno.push([u.id, 'palanca', G.actLever(s, u)]);
      else if (c.open.length) turno.push([u.id, 'abre', G.actOpen(s, u, c.open[0][0], c.open[0][1])]);
      else if (c.heal.length) turno.push([u.id, 'cura', G.actHeal(s, u, c.heal[0])]);
      else if (c.attack.length) turno.push([u.id, 'ataca', G.actAttack(s, u, c.attack[0])]);
      else turno.push([u.id, 'espera', G.actWait(s, u)]);
      if (s.result) break;
    }
    for (const team of ['ally', 'enemy']) {
      if (s.result) break;
      turno.push(['fase', G.endPhase(s)]);
      for (const u of AI.aiOrder(s, team)) {
        if (s.result) break;
        if (!G.onMap(u) || u.acted) continue;
        const p = team === 'ally' ? AI.planAlly(s, u) : AI.planEnemy(s, u);
        G.moveUnit(s, u, p.x, p.y, p.path);
        let ev;
        if (!p.action) ev = G.actWait(s, u);
        else if (p.action.type === 'attack') ev = G.actAttack(s, u, G.unitById(s, p.action.target));
        else ev = G.actEscape(s, u);
        turno.push([u.id, p, ev]);
      }
    }
    turno.push(['derrumbe', G.endPhase(s)]);
  }
  add('turno', turno);
  add('estado', s);
  return out;
}

/* ---------- partidas ---------- */

function jugar(n, st, conSonda, conDetalle) {
  const semilla = n * 7919;
  const j = { n, semilla, inicio: huella(G.createGame(chapter1, semilla)), turnos: [] };
  if (conSonda) j.sondas = [];
  if (conDetalle) j.detalle = { estados: [], sondas: [] };
  const s = play(semilla, st, s => {
    j.turnos.push(huella(s));
    if (conSonda) {
      const so = sonda(s);
      j.sondas.push(huella(so));
      if (conDetalle) j.detalle.sondas.push(so.map(([nombre, v]) => [nombre, huella(v), partes(v).map(huella).join(' ')]));
    }
    if (conDetalle) j.detalle.estados.push(structuredClone(s));
  });
  j.turnos = j.turnos.join(' ');
  if (conSonda) j.sondas = j.sondas.join(' ');
  j.final = { result: s.result, reason: s.reason, turn: s.turn, escapedNpc: s.escapedNpc, lostNpc: s.lostNpc, rng: s.rng, estado: huella(s) };
  if (conDetalle) j.detalle.final = structuredClone(s);
  return j;
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const args = process.argv.slice(2);
  const opcion = (nombre, def) => { const i = args.indexOf(nombre); return i < 0 ? def : args.splice(i, 2)[1]; };
  const sondas = Number(opcion('--sondas', 10));
  const detalle = String(opcion('--detalle', '')).split(',').filter(Boolean).map(Number);
  const salida = path.resolve(opcion('--salida', path.join(path.dirname(fileURLToPath(import.meta.url)), '../../godot/tests/paridad.json')));
  const N = Number(args[0]) || 40;

  const politicas = [];
  let turnos = 0;
  for (const [nombre, st] of Object.entries(POLITICAS)) {
    const juegos = [];
    for (let n = 1; n <= N; n++) juegos.push(jugar(n, st, n <= sondas, detalle.includes(n)));
    turnos += juegos.reduce((a, j) => a + j.turnos.split(' ').length, 0);
    politicas.push({ nombre, st, juegos });
    const g = juegos.filter(j => j.final.result === 'victory').length;
    console.log(`${nombre.padEnd(46)} ${N} partidas, ${g} victorias`);
  }

  // una partida por renglón, para que el archivo sea chico y se pueda comparar
  const cabecera = {
    nota: 'Traza de las reglas de la web. La escribe tools/godot/paridad.mjs y la lee godot/tests/paridad.gd; no se edita a mano.',
    version: 1, capitulo: chapter1.id, partidas: N, sondas: Math.min(sondas, N), detalle
  };
  const texto = '{\n' + Object.entries(cabecera).map(([k, v]) => `${JSON.stringify(k)}: ${JSON.stringify(v)},\n`).join('') +
    '"politicas": [\n' + politicas.map(p => `{"nombre": ${JSON.stringify(p.nombre)}, "st": ${JSON.stringify(p.st)}, "juegos": [\n` +
      p.juegos.map(j => JSON.stringify(j)).join(',\n') + '\n]}').join(',\n') + '\n]\n}\n';
  fs.mkdirSync(path.dirname(salida), { recursive: true });
  fs.writeFileSync(salida, texto);
  console.log(`${path.basename(salida)}: ${politicas.length * N} partidas, ${turnos} turnos, ${(texto.length / 1024).toFixed(0)} KB`);
}
