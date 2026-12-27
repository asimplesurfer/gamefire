// Arranque, entrada del jugador y flujo de turnos. Las reglas viven en core/, el dibujo
// en render/ y los paneles en ui/; acá solo se decide qué pasa con cada toque.

import { chapter1 } from './data/chapter1.js';
import { loadStoredMap, withMap, sameMap } from './data/mapio.js';
import {
  createGame, key, keyX, keyY, onMap, unitAt, unitById, classOf, weaponOf, friendly, reachable, canStop, pathTo,
  occupancy, commandsAt, moveUnit, actWait, actAttack, actHeal, actOpen, actEscape, actLever, pendingUnits,
  endPhase, forecast, canHit, wallBonus, walkable, lineOfSight, turnsLeft, tileAt, inMap
} from './core/game.js';
import { planAlly, planEnemy, aiOrder, buildThreat, dangerTiles } from './core/ai.js';
import { buildSprites } from './render/sprites.js';
import { Renderer } from './render/renderer.js';
import { Hud } from './ui/hud.js';

const SAVE_KEY = 'lastre.cap1.v2';
const $ = id => document.getElementById(id);

// El capítulo con el mapa que haya dejado guardado el editor, si hay uno.
let chapter = chapter1, edited = false;
function loadChapter(given) {
  const map = given || loadStoredMap();
  edited = !!map && !sameMap(map, chapter1);
  chapter = edited ? withMap(chapter1, map) : chapter1;
}

let s = null;          // estado de la partida
let renderer, hud, sprites;
let saved = null;      // último punto de guardado, como JSON
const ui = {
  mode: 'title',       // title | idle | move | menu | target | forecast | busy | over
  sel: null, origin: null, reach: null, stops: null,
  kind: null, targets: [], target: null,
  hoverUnit: null, danger: false, speed: 1
};

/* ---------- guardado ---------- */

const valid = d => !!d && d.v === 2 && d.chapter === chapter.id && Array.isArray(d.units) && !d.result && d.phase === 'player';

function checkpoint() {
  saved = JSON.stringify(s);
  try { localStorage.setItem(SAVE_KEY, saved); } catch { /* sin almacenamiento: se juega igual */ }
}
function clearSave() {
  saved = null;
  try { localStorage.removeItem(SAVE_KEY); } catch { /* nada que borrar */ }
}
function loadSave() {
  try {
    const d = JSON.parse(localStorage.getItem(SAVE_KEY) || 'null');
    return valid(d) ? d : null;
  } catch { return null; }
}

/* ---------- arranque ---------- */

async function boot(data) {
  loadChapter();
  sprites = await buildSprites();
  const canvas = $('view');
  try {
    renderer = new Renderer({ gl: canvas, fx: $('fx') }, sprites);
  } catch (err) {
    $('nogl').hidden = false;
    $('title').hidden = true;
    throw err;
  }
  hud = new Hud({ sprites });
  bindInput(canvas);
  bindButtons();
  new ResizeObserver(() => renderer.resize()).observe($('stage'));

  window.claude?.hot?.snapshot?.(() => (saved ? { game: JSON.parse(saved) } : {}));

  const live = data && valid(data.game) ? data.game : null;
  if (live) resume(live);
  else showTitle();
  requestAnimationFrame(frame);
}

// La pantalla de título, con el mapa de fondo.
function showTitle() {
  s = createGame(chapter, 1);
  renderer.setState(s);
  renderer.resize();
  clearSelection();
  hud.showUnit(s, null);
  hud.sync(s);
  ui.mode = 'title';
  hud.showTitle(true, !!loadSave(), edited);
}

function frame(now) {
  if (ui.mode !== 'editor') {
    renderer.plain = ui.mode === 'title';
    if (ui.mode === 'title' && !renderer.reduced) renderer.title(now);
    renderer.draw(now);
    if (hud.menuOpen && ui.sel) hud.placeMenu(...renderer.cssOfTile(ui.sel.x, ui.sel.y));
  }
  requestAnimationFrame(frame);
}

function setMode(m) {
  ui.mode = m;
  const playing = m === 'idle' || m === 'move';
  hud.setEndTurn(playing, s ? pendingUnits(s, 'player').length : 0);
}

async function newGame() {
  renderer.cam.sway = 0;
  hud.showTitle(false);
  hud.hideEnd();
  hud.clearLog();
  clearSave();
  s = createGame(chapter, ((Math.random() * 0x7fffffff) | 0) || 1);
  renderer.setState(s);
  renderer.resize();
  clearSelection();
  hud.showUnit(s, null);
  refresh();
  setMode('busy');
  await scene('intro');
  checkpoint();
  await hud.banner('Tu turno', 'player', `Turno 1 · el suelo aguanta ${turnsLeft(s)} turnos`);
  await beginPlayerPhase(true);
}

async function resume(state) {
  renderer.cam.sway = 0;
  hud.showTitle(false);
  hud.hideEnd();
  hud.clearLog();
  s = state;
  saved = JSON.stringify(s);
  renderer.setState(s);
  renderer.resize();
  clearSelection();
  hud.showUnit(s, null);
  refresh();
  setMode('busy');
  await beginPlayerPhase(true);
}

/* ---------- escenas ---------- */

function scene(name) {
  const rows = s.fallPerTurn === 1 ? 'se suelta una fila' : `se sueltan ${s.fallPerTurn} filas`;
  const folk = `${s.npcNeeded} vecino${s.npcNeeded === 1 ? '' : 's'}`;
  const lines = (chapter.script[name] || [])
    .filter(l => !l.who || unitById(s, l.who)?.alive)
    .map(l => ({ ...l, text: l.text.replace('{vecinos}', folk).replace('{filas}', rows) }));
  if (!lines.length) return Promise.resolve();
  hud.toast('');
  return hud.say(s, lines, (line, u) => {
    if (Array.isArray(line.at)) return renderer.focus(line.at[0], line.at[1], true);
    if (line.at === 'guardia') {
      const g = s.units.filter(o => o.team === 'enemy' && onMap(o) && o.ai !== 'guard');
      const all = g.length ? g : s.units.filter(o => o.team === 'enemy' && onMap(o));
      if (!all.length) return null;
      return renderer.focus(Math.round(all.reduce((n, o) => n + o.x, 0) / all.length), Math.round(all.reduce((n, o) => n + o.y, 0) / all.length), true);
    }
    const who = typeof line.at === 'string' ? unitById(s, line.at) : u;
    return who && onMap(who) ? renderer.focus(who.x, who.y, true) : null;
  });
}

/* ---------- animar lo que resolvieron las reglas ---------- */

const short = u => (u.team === 'enemy' ? u.name.split(' ')[0] : u.name);

async function play(events) {
  for (let i = 0; i < events.length; i++) {
    const ev = events[i];
    switch (ev.t) {
      case 'strike': {
        const a = unitById(s, ev.from), d = unitById(s, ev.to);
        await renderer.focus(d.x, d.y);
        await renderer.animStrike(ev, a, d);
        hud.log(ev.hit ? `${short(a)} golpea a ${short(d)}: ${ev.dmg}` : `${short(a)} falla contra ${short(d)}`, a.team);
        break;
      }
      case 'die': {
        const u = unitById(s, ev.id);
        if (ev.cause !== 'fall') await renderer.animDie(ev.id);
        hud.log(ev.cause === 'fall' ? `${short(u)} cae al vacío` : `${short(u)} queda fuera de combate`, u.team);
        break;
      }
      case 'escape': {
        const u = unitById(s, ev.id);
        await renderer.animEscape(ev.id);
        hud.log(`${u.name} escapa`, u.team);
        break;
      }
      case 'heal': {
        const a = unitById(s, ev.from), b = unitById(s, ev.to);
        await renderer.animHeal(ev.to, ev.amount, ev.hp);
        hud.log(`${a.name} cura a ${b.name}: +${ev.amount}`, a.team);
        break;
      }
      case 'open':
        await renderer.focus(ev.x, ev.y);
        await renderer.animOpen(ev.x, ev.y);
        hud.log(`${unitById(s, ev.by).name} abre una puerta`, 'player');
        break;
      case 'lever':
        renderer.rebuild();
        hud.log('Lena tira de la palanca', 'player');
        await renderer.pause(450);
        break;
      case 'flood':
        await renderer.focus(Math.round((s.flood.deep.x0 + s.flood.deep.x1) / 2), Math.round((s.flood.deep.y0 + s.flood.deep.y1) / 2), true);
        await renderer.animFlood();
        hud.log('El acueducto se vuelca sobre la avenida');
        break;
      case 'push': {
        const list = [ev];
        while (events[i + 1] && events[i + 1].t === 'push') list.push(events[++i]);
        await renderer.animPush(list);
        const swept = list.filter(p => p.swept).length;
        if (swept) hud.log(`El agua arrastra a ${swept} guardia${swept === 1 ? '' : 's'}`);
        break;
      }
      case 'collapse':
        await renderer.focus(Math.floor(s.w / 2), Math.max(0, Math.min(...ev.rows) - 2), ev.victims.length > 0);   // que el derrumbe siempre se vea
        hud.log(ev.rows.length === 1 ? 'Se suelta una fila del fondo' : `Se sueltan ${ev.rows.length} filas del fondo`);
        await renderer.animCollapse(ev.rows, ev.victims);
        break;
      case 'drain':
        hud.log('El agua se escurre');
        break;
      case 'phase':
        if (ev.team === 'ally' && s.units.some(u => u.team === 'ally' && onMap(u))) await hud.banner('Los vecinos', 'ally');
        else if (ev.team === 'enemy' && s.units.some(u => u.team === 'enemy' && onMap(u))) await hud.banner('La Guardia', 'enemy');
        else if (ev.team === 'player') {
          const left = turnsLeft(s);
          await hud.banner('Tu turno', 'player', `Turno ${s.turn} · el suelo aguanta ${left} turno${left === 1 ? '' : 's'}`);
        }
        break;
      default:
        break;
    }
    hud.sync(s);
  }
}

/* ---------- turnos ---------- */

async function beginPlayerPhase(first) {
  refresh();
  if (s.result) return finish();
  const pending = pendingUnits(s, 'player');
  if (!pending.length) { await renderer.pause(350); return cycle(); }
  const lead = pending.find(u => u.id === 'cayo') || pending[0];
  await renderer.focus(lead.x, lead.y, first);
  setMode('idle');
  if (s.turn === 1) hud.toast('Tocá una figura de ficha azul para moverla. Los vecinos, de ficha verde, se mueven solos.');
}

// Cierra el turno del jugador: vecinos, Guardia, derrumbe y vuelta a empezar.
async function cycle() {
  clearSelection();
  hud.toast('');
  setMode('busy');
  await play(endPhase(s));
  if (!s.result && s.phase === 'ally') { await runAI('ally'); if (!s.result) await play(endPhase(s)); }
  if (!s.result && s.phase === 'enemy') { await runAI('enemy'); if (!s.result) await play(endPhase(s)); }
  if (s.result) return finish();
  checkpoint();
  await beginPlayerPhase(false);
}

async function runAI(team) {
  const walking = [];
  while (!s.result) {
    const u = aiOrder(s, team)[0];
    if (!u) break;
    const plan = team === 'ally' ? planAlly(s, u) : planEnemy(s, u);
    const moved = plan.x !== u.x || plan.y !== u.y;
    moveUnit(s, u, plan.x, plan.y, plan.path);
    const kind = plan.action && plan.action.type;
    if (kind === 'attack') {
      await Promise.all(walking.splice(0));
      await renderer.focus(plan.x, plan.y);
      if (moved) await renderer.animMove(u.id, plan.path, 55);
      await play(actAttack(s, u, unitById(s, plan.action.target)));
    } else if (kind === 'escape') {
      const ev = actEscape(s, u);
      walking.push((async () => { if (moved) await renderer.animMove(u.id, plan.path, 50); await play(ev); })());
      await renderer.pause(60);
    } else {
      actWait(s, u);
      if (moved) { walking.push(renderer.animMove(u.id, plan.path, 50)); await renderer.pause(45); }
    }
  }
  await Promise.all(walking);
  hud.sync(s);
}

async function finish() {
  clearSelection();
  setMode('over');
  clearSave();
  hud.toast('');
  hud.sync(s);
  await renderer.pause(600);
  hud.showEnd(s);
}

/* ---------- selección y acciones del jugador ---------- */

function refresh() {
  renderer.hl.danger = ui.danger && s && !s.result ? dangerTiles(s) : null;
  hud.sync(s);
}

function clearSelection() {
  if (ui.sel && renderer.isHeld(ui.sel.id)) renderer.drop(ui.sel.id, ui.sel.x, ui.sel.y);   // la pieza vuelve a su casilla
  ui.sel = null; ui.origin = null; ui.reach = null; ui.stops = null;
  ui.kind = null; ui.targets = []; ui.target = null;
  const hl = renderer.hl;
  hl.move = hl.attack = hl.heal = hl.path = hl.targets = null;
  hud.hideMenu();
  hud.hideForecast();
}

function select(u) {
  clearSelection();
  ui.sel = u;
  ui.origin = [u.x, u.y];
  ui.originDir = u.dir;
  const occ = occupancy(s);
  ui.reach = reachable(s, u, occ);
  ui.stops = new Set();
  for (const n of ui.reach.values()) if (canStop(occ, u, n.x, n.y)) ui.stops.add(key(n.x, n.y));
  renderer.hl.move = ui.stops;
  if (renderer.isPiece(u)) renderer.hold(u.id, u.x, u.y);       // las piezas 3D se levantan del tablero

  // en rojo, lo que podría atacar desde cualquiera de esas casillas
  const w = weaponOf(u);
  if (w) {
    const fringe = new Set();
    for (const k of ui.stops) {
      const px = keyX(k), py = keyY(k);
      for (let dy = -w.max; dy <= w.max; dy++) for (let dx = -w.max; dx <= w.max; dx++) {
        const d = Math.abs(dx) + Math.abs(dy), x = px + dx, y = py + dy;
        if (d < w.min || d > w.max || !walkable(s, x, y)) continue;
        const kk = key(x, y);
        if (ui.stops.has(kk) || fringe.has(kk)) continue;
        if (d === 1 || lineOfSight(s, px, py, x, y)) fringe.add(kk);
      }
    }
    renderer.hl.attack = fringe;
  }
  // en verde, a quién podría curar; con esquinas, las puertas o la palanca a mano
  const cls = classOf(u);
  const near = (x, y) => [[0, -1], [1, 0], [0, 1], [-1, 0]].some(([dx, dy]) => x + dx >= 0 && y + dy >= 0 && ui.stops.has(key(x + dx, y + dy)));
  if (cls.heal) {
    renderer.hl.heal = new Set(s.units.filter(o => onMap(o) && o !== u && friendly(o, u) && o.hp < o.maxhp && near(o.x, o.y)).map(o => key(o.x, o.y)));
  }
  if (cls.opens || cls.lever) {
    const marks = [];
    for (let y = 0; y < s.h - s.fallen; y++) for (let x = 0; x < s.w; x++) {
      const t = s.tiles[y][x];
      if (((t === 'D' && cls.opens) || (t === 'L' && cls.lever && !s.leverPulled)) && near(x, y)) marks.push([x, y]);
    }
    renderer.hl.targets = marks.length ? marks : null;
  }
  setMode('move');
  hud.showUnit(s, u);
  hud.toast('');
}

function inspect(u) {
  renderer.hl.attack = null;
  hud.showUnit(s, u || null);
  if (u && u.team === 'enemy' && onMap(u)) {
    const th = buildThreat(s).find(t => t.e === u);
    renderer.hl.attack = th ? th.tiles : null;
  }
}

// La mejor casilla alcanzable que cumple ok(); desempata por nota y después por pasos.
function bestSpot(ok, score = () => 0) {
  let best = null;
  for (const k of ui.stops) {
    const n = ui.reach.get(k);
    if (!ok(n)) continue;
    const sc = score(n);
    if (!best || sc > best.sc || (sc === best.sc && n.cost < best.n.cost)) best = { sc, n };
  }
  return best && best.n;
}
const adjacentTo = (x, y) => p => Math.abs(p.x - x) + Math.abs(p.y - y) === 1;

async function moveSel(x, y) {
  const u = ui.sel;
  const hl = renderer.hl;
  hl.move = hl.attack = hl.heal = hl.path = hl.targets = null;
  const held = renderer.isHeld(u.id);                           // una pieza 3D: va por el aire y cae
  if (x === u.x && y === u.y) {
    if (held) { setMode('busy'); await renderer.drop(u.id, x, y); }
    return;
  }
  const path = pathTo(ui.reach, x, y);
  setMode('busy');
  moveUnit(s, u, x, y, path);
  if (held) await renderer.drop(u.id, x, y);
  else await renderer.animMove(u.id, path, 60);
}

function undoMove() {
  const u = ui.sel;
  moveUnit(s, u, ui.origin[0], ui.origin[1]);
  u.dir = ui.originDir;
  renderer.place(u.id, u.x, u.y);
  select(u);
}

function openMenu() {
  const u = ui.sel, c = commandsAt(s, u);
  const items = [];
  if (c.attack.length) items.push({ id: 'attack', label: 'Atacar', primary: true });
  if (c.heal.length) items.push({ id: 'heal', label: 'Curar', primary: true });
  if (c.open.length) items.push({ id: 'open', label: 'Abrir puerta', primary: true });
  if (c.lever) items.push({ id: 'lever', label: 'Tirar de la palanca', primary: true });
  if (c.escape) items.push({ id: 'escape', label: 'Escapar', primary: true });
  items.push({ id: 'wait', label: 'Esperar' }, { id: 'cancel', label: 'Cancelar' });
  const hl = renderer.hl;
  hl.move = hl.attack = hl.heal = hl.path = hl.targets = null;
  hud.hideForecast();
  hud.toast('');
  setMode('menu');
  hud.showMenu(items, pickMenu);
}

function pickMenu(id) {
  const u = ui.sel, c = commandsAt(s, u);
  if (id === 'cancel') return undoMove();
  if (id === 'wait') return act(() => actWait(s, u));
  if (id === 'lever') return doLever();
  if (id === 'escape') return doEscape();
  const lists = {
    attack: c.attack.map(t => ({ x: t.x, y: t.y, unit: t })),
    heal: c.heal.map(t => ({ x: t.x, y: t.y, unit: t })),
    open: c.open.map(([x, y]) => ({ x, y }))
  };
  const list = lists[id];
  if (list.length === 1) return runTarget(id, list[0]);
  ui.kind = id;
  ui.targets = list;
  renderer.hl.targets = list.map(t => [t.x, t.y]);
  hud.hideMenu();
  hud.toast({ attack: 'Elegí a quién atacar.', heal: 'Elegí a quién curar.', open: 'Elegí qué puerta abrir.' }[id]);
  setMode('target');
}

function runTarget(kind, t) {
  const u = ui.sel;
  if (kind === 'attack') return showForecast(t.unit);
  if (kind === 'heal') return act(() => actHeal(s, u, t.unit));
  return act(() => actOpen(s, u, t.x, t.y));
}

function showForecast(t) {
  const u = ui.sel;
  ui.target = t;
  hud.hideMenu();
  hud.toast('');
  renderer.hl.targets = [[t.x, t.y]];
  const f = forecast(s, u, t);
  const notes = [];
  const wb = wallBonus(s, t, u.y);
  if (wb) notes.push(`Muro de escudos: +${wb} de defensa`);
  if (f.out && f.out.tri > 0) notes.push('Ventaja de arma');
  if (f.out && f.out.tri < 0) notes.push('Desventaja de arma');
  if (!f.back) notes.push(t.stun > 0 ? 'Está en el suelo: no responde' : 'No puede responder');
  setMode('forecast');
  hud.showForecast(u, t, f, notes.join(' · '), () => act(() => actAttack(s, ui.sel, ui.target)), backToMenu);
}

function backToMenu() {
  renderer.hl.targets = null;
  openMenu();
}

async function act(fn) {
  const u = ui.sel;
  setMode('busy');
  hud.hideMenu();
  hud.hideForecast();
  hud.toast('');
  renderer.hl.targets = renderer.hl.path = null;
  const ev = fn();
  await play(ev);
  await afterAction(u, ev);
}

async function afterAction(u, ev) {
  clearSelection();
  if (!s.result && ev.some(e => e.t === 'open') && !s.flags.sawDoor) { s.flags.sawDoor = true; await scene('firstDoor'); }
  if (!s.result && ev.some(e => e.t === 'escape' && e.id === 'cayo')) await scene('cayoOut');
  refresh();
  if (s.result) return finish();
  checkpoint();
  if (!pendingUnits(s, 'player').length) { await renderer.pause(250); return cycle(); }
  setMode('idle');
  hud.showUnit(s, onMap(u) ? u : null);
}

async function doLever() {
  const u = ui.sel;
  setMode('busy');
  hud.hideMenu();
  await scene('lever');
  renderer.holdFlood();
  const ev = actLever(s, u);
  await play(ev);
  await scene('afterFlood');
  await afterAction(u, ev);
}

async function doEscape() {
  const u = ui.sel;
  const lena = u.id === 'lena';
  setMode('busy');
  hud.hideMenu();
  if (lena && !s.leverPulled) {
    const ok = await hud.ask('Si Lena cruza ahora, el acueducto queda cerrado y los de abajo se arreglan solos. ¿Cruzar?', 'Cruzar', 'Todavía no');
    if (!ok) return openMenu();
  }
  if (lena && s.leverPulled) await scene('lenaLeaves');
  const ev = actEscape(s, u);
  await play(ev);
  if (lena && s.flags.lenaFled) await scene('lenaFlees');
  await afterAction(u, ev);
}

/* ---------- toques sobre el mapa ---------- */

function clickTile(x, y) {
  if (!s || hud.modalOpen || hud.talking) return;
  const u = inMap(s, x, y) ? unitAt(s, x, y) : null;
  switch (ui.mode) {
    case 'idle':
      if (u && u.team === 'player' && !u.acted && s.phase === 'player') return select(u);
      return inspect(u);
    case 'move':
      return clickMove(x, y, u);
    case 'menu':
      if (u !== ui.sel) undoMove();
      return;
    case 'target': {
      const hit = ui.targets.find(t => t.x === x && t.y === y);
      return hit ? runTarget(ui.kind, hit) : backToMenu();
    }
    case 'forecast':
      if (u && u === ui.target) return act(() => actAttack(s, ui.sel, ui.target));
      if (u && commandsAt(s, ui.sel).attack.includes(u)) return showForecast(u);
      return backToMenu();
    default:
      return;
  }
}

async function clickMove(x, y, u) {
  const me = ui.sel, cls = classOf(me);
  if (x === me.x && y === me.y) return openMenu();
  if (!inMap(s, x, y)) { clearSelection(); setMode('idle'); return inspect(null); }
  if (ui.stops.has(key(x, y))) { await moveSel(x, y); return openMenu(); }

  if (u && !friendly(u, me) && weaponOf(me)) {
    const spot = bestSpot(p => canHit(s, me, p.x, p.y, u.x, u.y), p => {
      const f = forecast(s, me, u, p.x, p.y);
      return f.out ? f.out.dmg * f.out.times : 0;
    });
    if (spot) { await moveSel(spot.x, spot.y); return showForecast(u); }
  }
  if (u && u !== me && friendly(u, me) && cls.heal && u.hp < u.maxhp) {
    const spot = bestSpot(adjacentTo(x, y));
    if (spot) { await moveSel(spot.x, spot.y); return act(() => actHeal(s, me, u)); }
  }
  const t = tileAt(s, x, y);
  if (t === 'D' && cls.opens) {
    const spot = bestSpot(adjacentTo(x, y));
    if (spot) { await moveSel(spot.x, spot.y); return act(() => actOpen(s, me, x, y)); }
  }
  if (t === 'L' && cls.lever && !s.leverPulled) {
    const spot = bestSpot(adjacentTo(x, y));
    if (spot) { await moveSel(spot.x, spot.y); return doLever(); }
  }
  if (u && u.team === 'player' && !u.acted) return select(u);
  clearSelection();
  setMode('idle');
  inspect(u);
}

function hover(cx, cy) {
  if (!s || ui.mode === 'title' || ui.mode === 'editor') return;
  const [x, y] = renderer.tileAtCss(cx, cy);
  pointAt(x, y);
}

// Lleva el cursor a una casilla: la marca, muestra el camino y la ficha de quien esté ahí.
// Si lo que se mueve es una pieza 3D no hay camino dibujado: la pieza va por el aire hasta
// la casilla señalada, ya mirando hacia donde quedaría.
function pointAt(x, y) {
  const inside = inMap(s, x, y);
  renderer.hl.cursor = inside ? [x, y] : null;
  if (ui.mode === 'move') {
    const path = inside && ui.stops.has(key(x, y)) ? pathTo(ui.reach, x, y) : null;
    if (!renderer.isHeld(ui.sel.id)) renderer.hl.path = path;
    else if (path) {
      const n = path.length;
      renderer.hold(ui.sel.id, x, y, n > 1 ? Math.atan2(path[n - 1][0] - path[n - 2][0], path[n - 1][1] - path[n - 2][1]) : null);
    }
  }
  if (ui.mode === 'idle' || ui.mode === 'move') {
    const u = inside ? unitAt(s, x, y) : null;
    if (u !== ui.hoverUnit) {
      ui.hoverUnit = u;
      if (u) hud.showUnit(s, u);
      else if (ui.sel) hud.showUnit(s, ui.sel);
    }
  }
}

// El cursor con las flechas: "arriba" es hacia el fondo de la pantalla, gire como gire la cámara.
function stepCursor(sx, sy) {
  const d = renderer.screenDirs();
  let [x, y] = renderer.hl.cursor || (ui.sel ? [ui.sel.x, ui.sel.y] : null) || (() => {
    const u = pendingUnits(s, 'player')[0] || s.units.find(onMap);
    return u ? [u.x, u.y] : [Math.floor(s.w / 2), Math.floor((s.h - s.fallen) / 2)];
  })();
  if (renderer.hl.cursor) { x += d.right[0] * sx + d.up[0] * sy; y += d.right[1] * sx + d.up[1] * sy; }
  x = Math.max(0, Math.min(s.w - 1, x));
  y = Math.max(0, Math.min(s.h - s.fallen - 1, y));
  pointAt(x, y);
  renderer.focus(x, y);
}

function cancel() {
  if (!s || hud.modalOpen || hud.talking) return;
  if (ui.mode === 'forecast' || ui.mode === 'target') return backToMenu();
  if (ui.mode === 'menu') return undoMove();
  if (ui.mode === 'move') { clearSelection(); setMode('idle'); hud.showUnit(s, null); }
  else if (ui.mode === 'idle') inspect(null);
}

function nextUnit() {
  if (ui.mode !== 'idle' && ui.mode !== 'move') return;
  const list = pendingUnits(s, 'player');
  if (!list.length) return;
  const i = ui.sel ? list.indexOf(ui.sel) : -1;
  const u = list[(i + 1) % list.length];
  select(u);
  pointAt(u.x, u.y);                 // el cursor de teclado sale desde la figura elegida
  renderer.focus(u.x, u.y, true);
}

function endTurn() {
  if (ui.mode !== 'idle' && ui.mode !== 'move') return;
  const pending = pendingUnits(s, 'player').length;
  if (pending && !hud.endArmed) return hud.armEnd(pending);
  hud.disarmEnd();
  cycle();
}

/* ---------- entrada ---------- */

function bindInput(canvas) {
  const pts = new Map();
  let pinch = 0, dragged = false;
  const pos = e => { const r = canvas.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };

  canvas.addEventListener('pointerdown', e => {
    if (e.button === 2) return;
    try { canvas.setPointerCapture(e.pointerId); } catch { /* puntero ya suelto */ }
    const [x, y] = pos(e);
    pts.set(e.pointerId, { x, y, sx: x, sy: y });
    if (pts.size === 1) dragged = false;
    if (pts.size === 2) {
      const [a, b] = [...pts.values()];
      pinch = Math.hypot(a.x - b.x, a.y - b.y);
      dragged = true;
    }
  });
  canvas.addEventListener('pointermove', e => {
    const [x, y] = pos(e);
    const p = pts.get(e.pointerId);
    if (!p) { if (e.pointerType === 'mouse') hover(x, y); return; }
    if (pts.size === 2) {
      p.x = x; p.y = y;
      const [a, b] = [...pts.values()];
      const d = Math.hypot(a.x - b.x, a.y - b.y);
      if (d > pinch * 1.22) { renderer.zoomStep(1); pinch = d; }
      else if (d < pinch * 0.82) { renderer.zoomStep(-1); pinch = d; }
      return;
    }
    if (!dragged && Math.hypot(x - p.sx, y - p.sy) > 7) { dragged = true; canvas.classList.add('grab'); }
    if (dragged) renderer.dragBy(x - p.x, y - p.y);
    p.x = x; p.y = y;
  });
  const up = e => {
    if (!pts.has(e.pointerId)) return;
    pts.delete(e.pointerId);
    canvas.classList.remove('grab');
    if (e.type === 'pointerup' && !dragged && pts.size === 0) {
      const [x, y] = pos(e);
      const [tx, ty] = renderer.tileAtCss(x, y);
      clickTile(tx, ty);
    }
  };
  canvas.addEventListener('pointerup', up);
  canvas.addEventListener('pointercancel', up);
  canvas.addEventListener('pointerleave', e => { if (e.pointerType === 'mouse') { renderer.hl.cursor = null; renderer.hl.path = null; ui.hoverUnit = null; } });
  canvas.addEventListener('contextmenu', e => { e.preventDefault(); cancel(); });
  canvas.addEventListener('wheel', e => {
    e.preventDefault();
    if (e.ctrlKey || e.metaKey || (e.deltaMode === 0 && Math.abs(e.deltaY) >= 50 && !e.deltaX)) renderer.zoomStep(e.deltaY < 0 ? 1 : -1);
    else renderer.dragBy(-e.deltaX, -e.deltaY);
  }, { passive: false });

  window.addEventListener('keydown', e => {
    if (ui.mode === 'editor') return;
    const tag = e.target instanceof HTMLElement ? e.target.tagName : '';
    if (/^(INPUT|TEXTAREA|SELECT)$/.test(tag)) return;
    if (e.key === 'Escape') { if (!$('help').hidden) $('help').hidden = true; else cancel(); return; }
    if (hud.modalOpen || hud.talking || !s) return;
    const arrow = { ArrowUp: [0, 1], ArrowDown: [0, -1], ArrowLeft: [-1, 0], ArrowRight: [1, 0], w: [0, 1], s: [0, -1], a: [-1, 0], d: [1, 0] }[e.key];
    if (e.key === 'Tab') { e.preventDefault(); nextUnit(); }
    else if (e.key === '+' || e.key === '=') renderer.zoomStep(1);
    else if (e.key === '-') renderer.zoomStep(-1);
    else if (e.key === 'q' || e.key === 'Q') renderer.rotateStep(-1);
    else if (e.key === 'e' || e.key === 'E') renderer.rotateStep(1);
    else if (arrow && hud.menuOpen) {                       // con el menú abierto, las flechas eligen la opción
      e.preventDefault();
      const items = [...$('menu').querySelectorAll('button')], i = items.indexOf(document.activeElement);
      items[(i + (arrow[1] > 0 || arrow[0] < 0 ? -1 : 1) + items.length) % items.length]?.focus();
    }
    else if (arrow && ['idle', 'move', 'target', 'forecast'].includes(ui.mode)) { e.preventDefault(); stepCursor(arrow[0], arrow[1]); }
    else if ((e.key === 'Enter' || e.key === ' ') && tag !== 'BUTTON' && renderer.hl.cursor) { e.preventDefault(); clickTile(renderer.hl.cursor[0], renderer.hl.cursor[1]); }
  });
}

function bindButtons() {
  $('btn-start').addEventListener('click', () => newGame());
  $('btn-continue').addEventListener('click', () => { const d = loadSave(); if (d) resume(d); else newGame(); });
  $('btn-howto').addEventListener('click', () => hud.showHelp());
  $('btn-help').addEventListener('click', () => { hud.toggleMore(false); hud.showHelp(); });
  $('btn-speed').addEventListener('click', () => {
    ui.speed = ui.speed === 1 ? 2 : 1;
    renderer.speed = ui.speed;
    hud.setSpeed(ui.speed);
  });
  $('btn-restart').addEventListener('click', async () => {
    hud.toggleMore(false);
    if (ui.mode !== 'idle' && ui.mode !== 'move' && ui.mode !== 'over') return;
    if (await hud.ask('¿Empezar el capítulo de nuevo? Se pierde la partida en curso.', 'Reiniciar', 'Seguir jugando')) newGame();
  });
  $('btn-danger').addEventListener('click', () => {
    ui.danger = !ui.danger;
    hud.setDanger(ui.danger);
    refresh();
  });
  $('btn-rot-left').addEventListener('click', () => renderer.rotateStep(-1));
  $('btn-rot-right').addEventListener('click', () => renderer.rotateStep(1));
  $('btn-editor').addEventListener('click', openEditor);
  $('btn-editor-2').addEventListener('click', async () => {
    hud.toggleMore(false);
    if (ui.mode !== 'idle' && ui.mode !== 'move' && ui.mode !== 'over') return;
    if (await hud.ask('¿Abrir el editor de mapas? La partida en curso queda guardada en el último turno.', 'Abrir el editor', 'Seguir jugando')) openEditor();
  });
  $('btn-zoom-in').addEventListener('click', () => renderer.zoomStep(1));
  $('btn-zoom-out').addEventListener('click', () => renderer.zoomStep(-1));
  $('btn-end').addEventListener('click', endTurn);
  $('btn-next').addEventListener('click', nextUnit);
  $('end-again').addEventListener('click', () => newGame());
}

/* ---------- editor de mapas ---------- */

// El editor se carga recién cuando se pide. Al cerrarlo se vuelve al título con el mapa
// que haya quedado guardado; si eligió probarlo, arranca la partida.
async function openEditor() {
  const { openEditor: open } = await import('./editor/editor.js');
  hud.showTitle(false);
  hud.hideEnd();
  clearSelection();
  ui.mode = 'editor';
  open({
    root: $('editor'), base: chapter1, map: chapter, sprites,
    onClose({ play, changed, map }) {
      if (changed) clearSave();
      loadChapter(map);
      if (play) newGame();
      else showTitle();
    }
  });
}

// Para pruebas automáticas: abrir con ?debug deja el estado a mano en la consola.
if (new URLSearchParams(location.search).has('debug')) {
  window.__lastre = { get s() { return s; }, ui, get renderer() { return renderer; }, get hud() { return hud; } };
}

const hot = window.claude?.hot;
if (hot?.ready) hot.ready(d => boot(d || {}));
else boot(hot?.data ?? {});
