// Editor de mapas del capítulo. Trabaja sobre una copia del mapa (casillas, unidades,
// agua y números del capítulo), lo muestra visto desde arriba y lo guarda en el navegador
// para que el juego lo use. «Exportar» lo da como texto, que es lo que hay que pegar en
// src/data/chapter1.map.js para dejarlo fijo.

import { TERRAIN, TILE_CHARS, WALKABLE } from '../data/terrain.js';
import { CLASSES } from '../data/classes.js';
import { PIECES, AI_MODES, LIMITS, cleanMap, checkMap, mapToText, textToMap, storeMap, clearStoredMap, sameMap } from '../data/mapio.js';
import { T, renderMap, previewTile } from '../render/tiles.js';

const TEAM = { player: '#4f80e6', ally: '#55b37b', enemy: '#db5443' };
const TEAM_NAME = { player: 'A tus órdenes', ally: 'Vecino', enemy: 'Guardia' };

// h('button.btn', { onclick }, 'texto'): un elemento con sus clases, atributos e hijos
function h(spec, attrs = {}, ...kids) {
  const [tag, ...cls] = spec.split('.');
  const el = document.createElement(tag || 'div');
  if (cls.length) el.className = cls.join(' ');
  for (const [k, v] of Object.entries(attrs)) {
    if (v === false || v == null) continue;
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k in el && k !== 'list') el[k] = v;
    else el.setAttribute(k, v === true ? '' : v);
  }
  el.append(...kids.flat().filter(k => k != null && k !== false));
  return el;
}

export function openEditor({ root, base, map, sprites, onClose }) {
  let m = cleanMap(map);
  const stored = JSON.stringify(m);          // lo que el juego tenía al abrir
  let savedNow = stored;                     // lo último guardado
  const undo = [], redo = [];
  let tool = { kind: 'tile', ch: '.' };
  let tab = 'tiles';
  let sel = -1;                              // unidad elegida
  let hover = null;
  let drag = null;                           // lo que se está arrastrando
  let pushValue = 3;
  const view = { x: 0, y: 0, z: 1, fit: true };
  let dirty = true, alive = true;
  const mapCanvas = document.createElement('canvas');
  let mapQ = 1, mapStale = true;
  const bustCache = {};
  const bust = look => (bustCache[look] ||= sprites.bust(look));
  const W = () => m.rows[0].length, H = () => m.rows.length;
  const unitAt = (x, y) => m.units.findIndex(u => u.x === x && u.y === y);
  const lookOf = u => u.look || u.cls;
  const label = u => u.name || CLASSES[u.cls].name;

  /* ---------- cambios ---------- */

  const snapshot = () => JSON.stringify(m);
  function remember() { undo.push(snapshot()); if (undo.length > 80) undo.shift(); redo.length = 0; }
  function changed(tiles = true) { if (tiles) mapStale = true; dirty = true; refreshSide(); }
  function restore(json) { m = cleanMap(JSON.parse(json)); sel = -1; view.fit = view.fit && true; changed(); renderPanel(); }
  function doUndo() { if (!undo.length) return; redo.push(snapshot()); restore(undo.pop()); }
  function doRedo() { if (!redo.length) return; undo.push(snapshot()); restore(redo.pop()); }

  function setTile(x, y, ch) {
    if (x < 0 || y < 0 || x >= W() || y >= H() || m.rows[y][x] === ch) return false;
    m.rows[y] = m.rows[y].slice(0, x) + ch + m.rows[y].slice(x + 1);
    return true;
  }

  function fill(x, y, ch) {
    const from = m.rows[y][x];
    if (from === ch) return;
    const q = [[x, y]];
    setTile(x, y, ch);
    for (let i = 0; i < q.length; i++) {
      for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
        const nx = q[i][0] + dx, ny = q[i][1] + dy;
        if (nx >= 0 && ny >= 0 && nx < W() && ny < H() && m.rows[ny][nx] === from) { setTile(nx, ny, ch); q.push([nx, ny]); }
      }
    }
  }

  function placePiece(piece, x, y) {
    const here = unitAt(x, y);
    if (piece.id) {
      const i = m.units.findIndex(u => u.id === piece.id);
      if (i >= 0) { if (here >= 0 && here !== i) return; m.units[i].x = x; m.units[i].y = y; sel = i; return; }
    }
    if (here >= 0) { sel = here; return; }
    const same = m.units.filter(u => u.cls === piece.cls);
    const u = { cls: piece.cls, team: piece.team, x, y };
    if (piece.id) u.id = piece.id;
    if (piece.name) u.name = piece.name;
    if (piece.names) u.name = piece.names.find(n => !m.units.some(o => o.name === n)) || piece.names[same.length % piece.names.length];
    if (piece.look) u.look = piece.look;
    if (piece.looks) u.look = piece.looks[same.length % piece.looks.length];
    if (piece.ai) u.ai = piece.ai;
    if (u.ai === 'support') u.leash = Math.min(H() - 1, y + 1);
    m.units.push(u);
    sel = m.units.length - 1;
  }

  // Agrega o saca una fila o una columna en un borde, corriendo lo que haga falta.
  function resize(side, delta) {
    const w = W(), hh = H();
    if ((side === 'top' || side === 'bottom') && (hh + delta < LIMITS.minH || hh + delta > LIMITS.maxH)) return;
    if ((side === 'left' || side === 'right') && (w + delta < LIMITS.minW || w + delta > LIMITS.maxW)) return;
    remember();
    let dx = 0, dy = 0;
    if (side === 'top') { if (delta > 0) m.rows.unshift(m.rows[0]); else m.rows.shift(); dy = delta; }
    if (side === 'bottom') { if (delta > 0) m.rows.push(m.rows[hh - 1]); else m.rows.pop(); }
    if (side === 'left') { m.rows = m.rows.map(r => (delta > 0 ? r[0] + r : r.slice(1))); dx = delta; m.flood.push = delta > 0 ? [m.flood.push[0], ...m.flood.push] : m.flood.push.slice(1); }
    if (side === 'right') { m.rows = m.rows.map(r => (delta > 0 ? r + r[w - 1] : r.slice(0, -1))); m.flood.push = delta > 0 ? [...m.flood.push, m.flood.push[w - 1]] : m.flood.push.slice(0, -1); }
    const nw = m.rows[0].length, nh = m.rows.length;
    m.units = m.units.map(u => ({ ...u, x: u.x + dx, y: u.y + dy, ...(u.leash != null ? { leash: u.leash + dy } : {}) }))
      .filter(u => u.x >= 0 && u.y >= 0 && u.x < nw && u.y < nh);
    for (const r of [m.flood.deep, m.flood.shallow]) { r.x0 += dx; r.x1 += dx; r.y0 += dy; r.y1 += dy; }
    m = cleanMap(m);
    sel = -1;
    view.fit = true;
    changed();
    renderPanel();
  }

  /* ---------- estructura ---------- */

  const canvas = h('canvas.ed-canvas', { 'aria-label': 'Mapa en edición' });
  const g = canvas.getContext('2d');
  const status = h('div.ed-status');
  const panel = h('div.ed-panel');
  const tabs = h('div.ed-tabs', { role: 'tablist' });
  const toastEl = h('div.ed-toast', { hidden: true });
  const sheetHost = h('div');
  const btnUndo = h('button.btn.iron', { type: 'button', title: 'Deshacer (Ctrl+Z)', onclick: doUndo }, 'Deshacer');
  const btnRedo = h('button.btn.iron', { type: 'button', title: 'Rehacer (Ctrl+Y)', onclick: doRedo }, 'Rehacer');
  const btnPlay = h('button.btn', { type: 'button', onclick: play }, 'Probar');
  const btnSave = h('button.btn.iron', { type: 'button', onclick: () => save(true) }, 'Guardar');

  root.replaceChildren(
    h('header.ed-bar', {},
      h('div.ed-title', {}, h('b', {}, 'Editor de mapas'), h('span', {}, 'Capítulo 1 · La Poda')),
      h('div.ed-actions', {},
        btnUndo, btnRedo,
        h('button.btn.iron', { type: 'button', onclick: exportSheet }, 'Exportar'),
        h('button.btn.iron', { type: 'button', onclick: importSheet }, 'Importar'),
        h('button.btn.iron', { type: 'button', onclick: askRestore }, 'Restaurar original'),
        btnSave, btnPlay,
        h('button.btn.iron', { type: 'button', onclick: close }, 'Cerrar'))),
    h('div.ed-body', {},
      h('aside.ed-side', {}, tabs, panel),
      h('div.ed-stage', {}, canvas,
        h('div.ed-zoom', {},
          h('button.btn.iron.sq', { type: 'button', 'aria-label': 'Acercar', onclick: () => zoomBy(1.25) }, '+'),
          h('button.btn.iron.sq', { type: 'button', 'aria-label': 'Alejar', onclick: () => zoomBy(0.8) }, '−'),
          h('button.btn.iron.sq', { type: 'button', 'aria-label': 'Ver todo el mapa', title: 'Ver todo el mapa', onclick: () => { view.fit = true; dirty = true; } }, '⤢')),
        status, toastEl)),
    sheetHost
  );
  root.hidden = false;

  const TABS = [['tiles', 'Casillas'], ['units', 'Unidades'], ['water', 'Agua'], ['map', 'Mapa'], ['check', 'Revisar']];
  function renderTabs() {
    const { errors, warnings } = checkMap(m);
    tabs.replaceChildren(...TABS.map(([id, name]) => {
      const n = id === 'check' ? errors.length + warnings.length : 0;
      return h('button.ed-tab' + (id === tab ? '.on' : '') + (id === 'check' && errors.length ? '.bad' : ''), {
        type: 'button', role: 'tab', 'aria-selected': String(id === tab),
        onclick: () => { tab = id; tool = { tiles: { kind: 'tile', ch: '.' }, units: { kind: 'select' } }[id] || { kind: 'pan' }; renderPanel(); dirty = true; }
      }, name, n ? h('i', {}, String(n)) : null);
    }));
    btnPlay.disabled = errors.length > 0;
    btnPlay.title = errors.length ? 'Hay errores en «Revisar»' : 'Guardar y jugar este mapa';
  }

  function refreshSide() {
    renderTabs();
    btnUndo.disabled = !undo.length;
    btnRedo.disabled = !redo.length;
    btnSave.textContent = snapshot() === savedNow ? 'Guardado' : 'Guardar';
    if (tab === 'check') renderPanel();
  }

  const toolBtn = (name, t, title) => h('button.ed-tool' + (sameTool(t) ? '.on' : ''), { type: 'button', title, onclick: () => { tool = t; renderPanel(); dirty = true; } }, name);
  const sameTool = t => t.kind === tool.kind && t.ch === tool.ch && t.piece === tool.piece && t.which === tool.which;
  const field = (text, input, hint) => h('label.ed-field', {}, h('span', {}, text), input, hint ? h('small', {}, hint) : null);
  const num = (id, value, min, max, set) => h('input', { id, type: 'number', min, max, value, inputMode: 'numeric', onchange: e => {
    const v = Math.max(min, Math.min(max, Math.round(Number(e.target.value)) || 0));
    remember(); set(v); m = cleanMap(m); changed(); renderPanel();
  } });

  function renderPanel() {
    renderTabs();
    const out = [];
    if (tab === 'tiles') {
      out.push(h('div.ed-row', {},
        toolBtn('Pincel', { kind: 'tile', ch: tool.ch || '.' }, 'Pinta casilla por casilla'),
        toolBtn('Relleno', { kind: 'fill', ch: tool.ch || '.' }, 'Cambia toda una zona de casillas iguales'),
        toolBtn('Mover vista', { kind: 'pan' }, 'Arrastra el mapa')));
      for (const group of ['Suelo', 'Objetivos', 'Muros', 'Agua']) {
        out.push(h('h3', {}, group), h('div.ed-swatches', {}, TILE_CHARS.filter(ch => TERRAIN[ch].group === group).map(ch => {
          const on = (tool.kind === 'tile' || tool.kind === 'fill') && tool.ch === ch;
          const c = previewTile(ch, 44);
          return h('button.ed-swatch' + (on ? '.on' : ''), { type: 'button', title: TERRAIN[ch].hint, onclick: () => { tool = { kind: tool.kind === 'fill' ? 'fill' : 'tile', ch }; renderPanel(); } }, c, h('span', {}, TERRAIN[ch].name));
        })));
      }
      const t = TERRAIN[tool.ch];
      if (t && (tool.kind === 'tile' || tool.kind === 'fill')) out.push(h('p.ed-hint', {}, h('b', {}, t.name + '. '), t.hint, ` Altura: ${t.h}.`));
    }
    if (tab === 'units') {
      out.push(h('div.ed-row', {},
        toolBtn('Elegir y mover', { kind: 'select' }, 'Tocá una figura para verla; arrastrala para moverla'),
        toolBtn('Borrar', { kind: 'erase' }, 'Tocá una figura para sacarla del mapa')));
      for (const team of ['player', 'ally', 'enemy']) {
        out.push(h('h3', {}, { player: 'Protagonistas', ally: 'Vecinos', enemy: 'La Guardia' }[team]), h('div.ed-pieces', {}, PIECES.filter(p => p.team === team).map(p => {
          const on = tool.kind === 'unit' && tool.piece === p;
          const placed = p.id && m.units.some(u => u.id === p.id);
          const c = h('canvas', { width: 80, height: 80 });
          c.getContext('2d').drawImage(bust(p.look || (p.looks ? p.looks[0] : p.cls)), 0, 0, 80, 80);
          return h('button.ed-piece' + (on ? '.on' : ''), { type: 'button', title: CLASSES[p.cls].note, onclick: () => { tool = { kind: 'unit', piece: p }; renderPanel(); } },
            c, h('span', {}, p.name || CLASSES[p.cls].name), placed ? h('small', {}, 'ya está: lo mueve') : null);
        })));
      }
      const u = m.units[sel];
      if (u) {
        const piece = PIECES.find(p => (p.id ? p.id === u.id : p.cls === u.cls && !p.id)) || {};
        const modes = AI_MODES[u.team] || [];
        const set = fn => e => { remember(); fn(e.target.value); m = cleanMap(m); changed(false); renderPanel(); };
        out.push(h('div.ed-inspect', {},
          h('h3', {}, 'Figura elegida'),
          h('p.ed-hint', {}, `${CLASSES[u.cls].name} · ${TEAM_NAME[u.team]} · columna ${u.x + 1}, fila ${u.y + 1}`),
          field('Nombre', h('input', { id: 'ed-name', type: 'text', maxLength: 18, value: u.name || '', placeholder: CLASSES[u.cls].name, onchange: set(v => { if (v.trim()) u.name = v.trim(); else delete u.name; }) })),
          piece.looks ? field('Aspecto', h('select', { id: 'ed-look', onchange: set(v => { u.look = v; }) }, piece.looks.map((l, i) => h('option', { value: l, selected: lookOf(u) === l }, `Variante ${i + 1}`)))) : null,
          modes.length ? field('Conducta', h('select', { id: 'ed-ai', onchange: set(v => { u.ai = v; if (v === 'support') u.leash = Math.min(H() - 1, u.y + 1); else delete u.leash; }) },
            modes.map(([k, name]) => h('option', { value: k, selected: u.ai === k }, name))), (modes.find(a => a[0] === u.ai) || [])[2]) : null,
          u.ai === 'support' ? field('No pasa de la fila', num('ed-leash', (u.leash ?? u.y) + 1, 1, H(), v => { u.leash = v - 1; }), 'Mientras quede algún lancero de «Muro» en pie.') : null,
          h('button.btn.iron', { type: 'button', onclick: () => { remember(); m.units.splice(sel, 1); sel = -1; changed(false); renderPanel(); } }, 'Sacar del mapa')));
      } else out.push(h('p.ed-hint', {}, 'Elegí una pieza y tocá una casilla para ponerla. Con «Elegir y mover», tocá una figura para cambiarle el nombre o la conducta.'));
    }
    if (tab === 'water') {
      const f = m.flood;
      out.push(
        h('p.ed-hint', {}, 'Cuando Lena tira de la palanca, el agua cubre estas dos zonas. En la profunda arrastra hacia el fondo a quien esté adentro; a quien arrastra dos casillas o más lo deja en el suelo.'),
        h('div.ed-row', {},
          toolBtn('Marcar zona profunda', { kind: 'zone', which: 'deep' }, 'Arrastrá sobre el mapa para marcar el rectángulo'),
          toolBtn('Marcar zona baja', { kind: 'zone', which: 'shallow' }, 'Arrastrá sobre el mapa para marcar el rectángulo')),
        h('div.ed-row', {},
          toolBtn('Pintar arrastre', { kind: 'push' }, 'Tocá una columna para darle el arrastre elegido'),
          h('label.ed-inline', {}, 'de ', h('input', { id: 'ed-push', type: 'number', min: 0, max: 20, value: pushValue, onchange: e => { pushValue = Math.max(0, Math.min(20, Math.round(Number(e.target.value)) || 0)); e.target.value = pushValue; } }), ' casillas')),
        field('Turnos que dura el agua', num('ed-turns', f.turns, 1, 9, v => { f.turns = v; })),
        field('Daño al que arrastra', num('ed-damage', f.damage, 0, 30, v => { f.damage = v; })),
        field('Turnos que queda en el suelo', num('ed-stun', f.stun, 0, 6, v => { f.stun = v; })));
    }
    if (tab === 'map') {
      const size = (name, n, a, b) => h('div.ed-size', {}, h('span', {}, `${name}: `, h('b', {}, String(n))),
        h('div.ed-row', {}, ...[[a, 1, '+ '], [a, -1, '− '], [b, 1, '+ '], [b, -1, '− ']].map(([side, d, sign]) =>
          h('button.ed-tool', { type: 'button', onclick: () => resize(side, d) }, sign + { top: 'arriba', bottom: 'abajo', left: 'izquierda', right: 'derecha' }[side]))));
      out.push(
        size('Filas', H(), 'top', 'bottom'),
        size('Columnas', W(), 'left', 'right'),
        h('p.ed-hint', {}, `Entre ${LIMITS.minW} y ${LIMITS.maxW} columnas, y entre ${LIMITS.minH} y ${LIMITS.maxH} filas. Una fila o columna nueva copia la de al lado.`),
        field('Filas que caen por turno', num('ed-fall', m.fallPerTurn, 1, 6, v => { m.fallPerTurn = v; }), `Así, el mapa entero cae en ${Math.ceil(H() / m.fallPerTurn)} turnos. Los números del borde dicen en qué turno cae cada fila.`),
        field('Vecinos que tienen que escapar', num('ed-npc', m.npcNeeded, 0, 40, v => { m.npcNeeded = v; }), `En el mapa hay ${m.units.filter(u => u.team === 'ally').length}.`));
    }
    if (tab === 'check') {
      const { errors, warnings } = checkMap(m);
      if (!errors.length && !warnings.length) out.push(h('p.ed-ok', {}, 'Todo en orden: el mapa se puede jugar.'));
      if (errors.length) out.push(h('h3', {}, 'Así no se puede jugar'), h('ul.ed-list.bad', {}, errors.map(e => h('li', {}, e))));
      if (warnings.length) out.push(h('h3', {}, 'Conviene mirarlo'), h('ul.ed-list', {}, warnings.map(e => h('li', {}, e))));
      out.push(h('p.ed-hint', {}, '«Probar» guarda el mapa en este navegador y arranca el capítulo con él. Para dejarlo fijo en el juego, usá «Exportar».'));
    }
    panel.replaceChildren(...out);
  }

  /* ---------- hojas: exportar, importar, preguntas ---------- */

  function sheet(title, ...kids) {
    const box = h('div.sheet.plate.ed-sheet', { role: 'dialog', 'aria-label': title }, h('h2', {}, title), ...kids);
    const wrap = h('div.overlay.ed-over', { onpointerdown: e => { if (e.target === wrap) closeSheet(); } }, box);
    sheetHost.replaceChildren(wrap);
    return box;
  }
  function closeSheet() { sheetHost.replaceChildren(); }

  function toast(text) {
    toastEl.textContent = text; toastEl.hidden = false;
    clearTimeout(toast.t);
    toast.t = setTimeout(() => { toastEl.hidden = true; }, 2600);
  }

  function exportSheet() {
    const text = mapToText(m);
    const area = h('textarea', { id: 'ed-export', readOnly: true, spellcheck: false, value: text });
    const note = h('p.ed-hint', { 'aria-live': 'polite' });
    const copy = async () => {
      try { await navigator.clipboard.writeText(text); note.textContent = 'Copiado.'; }
      catch { area.focus(); area.select(); note.textContent = document.execCommand && document.execCommand('copy') ? 'Copiado.' : 'No pude copiarlo solo: el texto quedó seleccionado, copialo con Ctrl+C.'; }
    };
    const download = () => {
      const a = h('a', { href: URL.createObjectURL(new Blob([text], { type: 'text/javascript' })), download: 'chapter1.map.js' });
      document.body.append(a); a.click(); a.remove();
    };
    sheet('Exportar el mapa',
      h('p', {}, 'Este texto es el mapa completo. Para dejarlo fijo en el juego, copialo y pegalo en el chat (o reemplazá con él el archivo ', h('code', {}, 'src/data/chapter1.map.js'), '). «Guardar» solo lo deja en este navegador.'),
      area, note,
      h('div.sheet-actions', {},
        h('button.btn', { type: 'button', onclick: copy }, 'Copiar'),
        window.claude ? null : h('button.btn.iron', { type: 'button', onclick: download }, 'Descargar archivo'),
        h('button.btn.iron', { type: 'button', onclick: closeSheet }, 'Cerrar')));
  }

  function importSheet() {
    const area = h('textarea', { id: 'ed-import', spellcheck: false, placeholder: 'Pegá acá un mapa exportado…' });
    const note = h('p.ed-hint.bad', { 'aria-live': 'polite' });
    const file = h('input', { id: 'ed-file', type: 'file', accept: '.js,.json,.txt', onchange: async () => { if (file.files[0]) area.value = await file.files[0].text(); } });
    const load = () => {
      try {
        const next = textToMap(area.value);
        remember(); m = next; sel = -1; view.fit = true; changed(); renderPanel(); closeSheet();
        toast('Mapa cargado. Todavía no está guardado.');
      } catch (err) { note.textContent = err.message; }
    };
    sheet('Importar un mapa',
      h('p', {}, 'Pegá el texto de un mapa exportado, o elegí el archivo. Reemplaza lo que estás editando (se puede deshacer).'),
      area, field('O un archivo', file), note,
      h('div.sheet-actions', {},
        h('button.btn', { type: 'button', onclick: load }, 'Cargar'),
        h('button.btn.iron', { type: 'button', onclick: closeSheet }, 'Cancelar')));
  }

  function ask(title, text, options) {
    sheet(title, h('p', {}, text), h('div.sheet-actions', {}, options.map(([name, fn, main]) => h('button.btn' + (main ? '' : '.iron'), { type: 'button', onclick: () => { closeSheet(); fn && fn(); } }, name))));
  }

  function askRestore() {
    ask('Restaurar el mapa original', 'Vuelve a cargar el mapa con el que viene el capítulo. Lo que estás editando se reemplaza (se puede deshacer).', [
      ['Restaurar', () => { remember(); m = cleanMap(base); sel = -1; view.fit = true; changed(); renderPanel(); toast('Mapa original cargado. Guardá para que el juego lo use.'); }, true],
      ['Cancelar']
    ]);
  }

  function save(tell) {
    const ok = sameMap(m, base) ? (clearStoredMap(), true) : storeMap(m);
    if (ok) savedNow = snapshot();
    if (tell) toast(ok ? 'Guardado en este navegador. El juego ya usa este mapa.' : 'Este navegador no deja guardar. Usá «Exportar» para no perder el mapa.');
    refreshSide();
    return ok;
  }

  function finish(playNow) {
    alive = false;
    window.removeEventListener('keydown', onKey);
    ro.disconnect();
    root.hidden = true;
    root.replaceChildren();
    // si no se pudo guardar pero se quiere probar, el mapa viaja en mano
    onClose({ play: playNow, changed: savedNow !== stored || playNow, map: playNow ? cleanMap(m) : null });
  }

  function play() {
    if (checkMap(m).errors.length) { tab = 'check'; renderPanel(); return; }
    save(false);
    finish(true);
  }

  function close() {
    if (snapshot() === savedNow) return finish(false);
    ask('Hay cambios sin guardar', 'Si salís sin guardar, el juego sigue con el mapa de antes.', [
      ['Guardar y salir', () => { save(false); finish(false); }, true],
      ['Salir sin guardar', () => finish(false)],
      ['Seguir editando']
    ]);
  }

  /* ---------- vista ---------- */

  let cssW = 1, cssH = 1, dpr = 1;
  function resizeCanvas() {
    const r = canvas.getBoundingClientRect();
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    cssW = Math.max(1, r.width); cssH = Math.max(1, r.height);
    canvas.width = Math.round(cssW * dpr); canvas.height = Math.round(cssH * dpr);
    dirty = true;
  }
  const ro = new ResizeObserver(resizeCanvas);
  ro.observe(canvas);

  function fit() {
    const mw = W() * T, mh = H() * T, left = 36, pad = 14;      // a la izquierda van los turnos
    let z = Math.min((cssW - left - pad) / mw, (cssH - pad * 2) / mh);
    // si el mapa es mucho más alto que la pantalla, mejor que se lea y se recorra
    if (z < 0.55) z = Math.min(0.8, (cssW - left - pad) / mw);
    view.z = Math.max(0.25, Math.min(1.6, z));
    view.x = Math.max(left, (cssW - mw * view.z) / 2);
    view.y = mh * view.z + pad * 2 > cssH ? pad : (cssH - mh * view.z) / 2;
  }
  function zoomBy(k, cx = cssW / 2, cy = cssH / 2) {
    const z = Math.max(0.25, Math.min(2.5, view.z * k));
    view.x = cx - ((cx - view.x) / view.z) * z; view.y = cy - ((cy - view.y) / view.z) * z;
    view.z = z; view.fit = false; dirty = true;
  }
  const tileOf = (cx, cy) => [Math.floor((cx - view.x) / (T * view.z)), Math.floor((cy - view.y) / (T * view.z))];
  const inside = (x, y) => x >= 0 && y >= 0 && x < W() && y < H();

  function paintMap() {
    mapQ = Math.max(0.5, Math.min(2, Math.floor((4096 / (Math.max(W(), H()) * T)) * 4) / 4));
    mapCanvas.width = Math.round(W() * T * mapQ); mapCanvas.height = Math.round(H() * T * mapQ);
    renderMap(mapCanvas.getContext('2d'), { w: W(), h: H(), fallen: 0, fallPerTurn: m.fallPerTurn, tiles: m.rows, leverPulled: false }, mapQ);
    mapStale = false;
  }

  function draw() {
    if (!alive) return;
    requestAnimationFrame(draw);
    if (!dirty) return;
    dirty = false;
    if (mapStale) paintMap();
    if (view.fit) fit();
    const z = view.z, cell = T * z, w = W(), hh = H();
    g.setTransform(dpr, 0, 0, dpr, 0, 0);
    g.fillStyle = '#c7d6db'; g.fillRect(0, 0, cssW, cssH);
    g.imageSmoothingQuality = 'high';
    g.fillStyle = 'rgba(20,24,41,.35)'; g.fillRect(view.x + 5 * z, view.y + 7 * z, w * cell, hh * cell);
    g.drawImage(mapCanvas, view.x, view.y, w * cell, hh * cell);

    // agua
    const zone = (r, color, name) => {
      g.fillStyle = color;
      g.fillRect(view.x + r.x0 * cell, view.y + r.y0 * cell, (r.x1 - r.x0 + 1) * cell, (r.y1 - r.y0 + 1) * cell);
      if (tab === 'water') {
        g.strokeStyle = '#1c5876'; g.lineWidth = 2; g.setLineDash(name === 'profunda' ? [] : [6, 4]);
        g.strokeRect(view.x + r.x0 * cell + 1, view.y + r.y0 * cell + 1, (r.x1 - r.x0 + 1) * cell - 2, (r.y1 - r.y0 + 1) * cell - 2);
        g.setLineDash([]);
        g.fillStyle = '#123a50'; g.font = `700 ${Math.max(10, 12 * Math.min(1.3, z + 0.3))}px "DM Sans", sans-serif`; g.textAlign = 'left'; g.textBaseline = 'top';
        g.fillText('zona ' + name, view.x + r.x0 * cell + 5, view.y + r.y0 * cell + 4);
      }
    };
    const strong = tab === 'water';
    zone(m.flood.shallow, strong ? 'rgba(80,161,191,.38)' : 'rgba(80,161,191,.16)', 'baja');
    zone(m.flood.deep, strong ? 'rgba(40,111,144,.5)' : 'rgba(40,111,144,.2)', 'profunda');
    if (strong) {
      g.font = `700 ${Math.max(10, 15 * Math.min(1.2, z + 0.2))}px "DM Sans", sans-serif`; g.textAlign = 'center'; g.textBaseline = 'middle';
      for (let x = m.flood.deep.x0; x <= m.flood.deep.x1; x++) {
        const cx = view.x + (x + 0.5) * cell, cy = view.y + (m.flood.deep.y1 + 0.5) * cell;
        g.fillStyle = 'rgba(20,24,41,.8)'; g.beginPath(); g.arc(cx, cy, cell * 0.3, 0, 7); g.fill();
        g.fillStyle = '#eaf7fb'; g.fillText('↓' + m.flood.push[x], cx, cy + 1);
      }
    }

    // cuadrícula
    g.strokeStyle = 'rgba(20,24,41,.16)'; g.lineWidth = 1; g.beginPath();
    for (let x = 0; x <= w; x++) { const px = Math.round(view.x + x * cell) + 0.5; g.moveTo(px, view.y); g.lineTo(px, view.y + hh * cell); }
    for (let y = 0; y <= hh; y++) { const py = Math.round(view.y + y * cell) + 0.5; g.moveTo(view.x, py); g.lineTo(view.x + w * cell, py); }
    g.stroke();

    // en qué turno cae cada fila
    g.font = `600 ${Math.max(9, Math.min(13, cell * 0.34))}px "DM Sans", sans-serif`; g.textAlign = 'right'; g.textBaseline = 'middle';
    for (let y = 0; y < hh; y++) {
      const turn = Math.ceil((hh - y) / m.fallPerTurn);
      g.fillStyle = turn <= 2 ? '#a8392b' : 'rgba(27,33,64,.62)';
      g.fillText('T' + turn, view.x - 6, view.y + (y + 0.5) * cell);
    }

    // figuras
    m.units.forEach((u, i) => {
      if (drag && drag.kind === 'unit' && drag.i === i && drag.to) return;
      drawUnit(u, u.x, u.y, i === sel);
    });
    if (drag && drag.kind === 'unit' && drag.to) drawUnit(m.units[drag.i], drag.to[0], drag.to[1], true, 0.75);
    const s = m.units[sel];
    if (s && s.ai === 'support' && s.leash != null) {     // hasta dónde baja
      const py = view.y + (s.leash + 1) * cell;
      g.strokeStyle = TEAM.enemy; g.lineWidth = 2; g.setLineDash([7, 5]);
      g.beginPath(); g.moveTo(view.x, py); g.lineTo(view.x + w * cell, py); g.stroke(); g.setLineDash([]);
    }

    // lo que se está marcando
    if (drag && drag.kind === 'zone' && drag.to) {
      const x0 = Math.min(drag.from[0], drag.to[0]), x1 = Math.max(drag.from[0], drag.to[0]), y0 = Math.min(drag.from[1], drag.to[1]), y1 = Math.max(drag.from[1], drag.to[1]);
      g.strokeStyle = '#fff'; g.lineWidth = 2; g.strokeRect(view.x + x0 * cell, view.y + y0 * cell, (x1 - x0 + 1) * cell, (y1 - y0 + 1) * cell);
    }
    if (hover && inside(hover[0], hover[1])) {
      g.strokeStyle = '#141829'; g.lineWidth = 3; g.strokeRect(view.x + hover[0] * cell + 1.5, view.y + hover[1] * cell + 1.5, cell - 3, cell - 3);
      g.strokeStyle = '#f0d68a'; g.lineWidth = 1.5; g.strokeRect(view.x + hover[0] * cell + 1.5, view.y + hover[1] * cell + 1.5, cell - 3, cell - 3);
      if (tool.kind === 'push') { g.fillStyle = 'rgba(240,214,138,.25)'; g.fillRect(view.x + hover[0] * cell, view.y, cell, hh * cell); }
    }
  }

  function drawUnit(u, x, y, chosen, alpha = 1) {
    const cell = T * view.z, cx = view.x + (x + 0.5) * cell, cy = view.y + (y + 0.5) * cell, r = cell * 0.44;
    g.globalAlpha = alpha;
    g.fillStyle = 'rgba(20,24,41,.85)'; g.beginPath(); g.arc(cx, cy, r + 1.5, 0, 7); g.fill();
    g.fillStyle = TEAM[u.team]; g.beginPath(); g.arc(cx, cy, r, 0, 7); g.fill();
    g.save(); g.beginPath(); g.arc(cx, cy, r - Math.max(1.5, cell * 0.05), 0, 7); g.clip();
    g.fillStyle = '#efe6d2'; g.fillRect(cx - r, cy - r, r * 2, r * 2);
    g.drawImage(bust(lookOf(u)), cx - r * 1.05, cy - r * 0.95, r * 2.1, r * 2.1);
    g.restore();
    if (chosen) { g.strokeStyle = '#fff'; g.lineWidth = 2.5; g.beginPath(); g.arc(cx, cy, r + 3.5, 0, 7); g.stroke(); }
    g.globalAlpha = 1;
  }

  function describe(x, y) {
    if (!inside(x, y)) { status.textContent = ''; return; }
    const t = TERRAIN[m.rows[y][x]], i = unitAt(x, y);
    status.textContent = `Columna ${x + 1}, fila ${y + 1} · ${t.name}${WALKABLE.has(m.rows[y][x]) ? '' : ' (no se pisa)'} · altura ${t.h}${i >= 0 ? ' · ' + label(m.units[i]) : ''}`;
  }

  /* ---------- entrada ---------- */

  const pts = new Map();
  let pinch = 0;
  const pos = e => { const r = canvas.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };

  function line(x0, y0, x1, y1, fn) {            // todas las casillas entre dos puntos
    const dx = Math.abs(x1 - x0), dy = Math.abs(y1 - y0), sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    let err = dx - dy;
    for (;;) {
      fn(x0, y0);
      if (x0 === x1 && y0 === y1) break;
      const e2 = err * 2;
      if (e2 > -dy) { err -= dy; x0 += sx; }
      if (e2 < dx) { err += dx; y0 += sy; }
    }
  }

  canvas.addEventListener('pointerdown', e => {
    try { canvas.setPointerCapture(e.pointerId); } catch { /* puntero ya suelto */ }
    const [cx, cy] = pos(e);
    pts.set(e.pointerId, [cx, cy]);
    if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch = Math.hypot(a[0] - b[0], a[1] - b[1]); drag = { kind: 'pinch' }; return; }
    const [x, y] = tileOf(cx, cy);
    if (e.button === 1 || e.button === 2 || tool.kind === 'pan') { drag = { kind: 'pan', last: [cx, cy] }; return; }
    if (!inside(x, y)) { drag = { kind: 'pan', last: [cx, cy] }; return; }
    if (tool.kind === 'tile') { remember(); if (setTile(x, y, tool.ch)) changed(); drag = { kind: 'paint', last: [x, y] }; }
    else if (tool.kind === 'fill') { remember(); fill(x, y, tool.ch); changed(); }
    else if (tool.kind === 'unit') { remember(); placePiece(tool.piece, x, y); changed(false); renderPanel(); }
    else if (tool.kind === 'erase') { const i = unitAt(x, y); if (i >= 0) { remember(); m.units.splice(i, 1); sel = -1; changed(false); renderPanel(); } }
    else if (tool.kind === 'select') {
      const i = unitAt(x, y);
      sel = i;
      if (i >= 0) drag = { kind: 'unit', i, from: [x, y], to: null };
      dirty = true; renderPanel();
    }
    else if (tool.kind === 'zone') drag = { kind: 'zone', from: [x, y], to: [x, y] };
    else if (tool.kind === 'push') { remember(); m.flood.push[x] = pushValue; changed(false); drag = { kind: 'push' }; }
    dirty = true;
  });

  canvas.addEventListener('pointermove', e => {
    const [cx, cy] = pos(e), [x, y] = tileOf(cx, cy);
    if (pts.has(e.pointerId)) pts.set(e.pointerId, [cx, cy]);
    if (!hover || hover[0] !== x || hover[1] !== y) { hover = [x, y]; describe(x, y); dirty = true; }
    if (!drag) return;
    if (drag.kind === 'pinch' && pts.size === 2) {
      const [a, b] = [...pts.values()], d = Math.hypot(a[0] - b[0], a[1] - b[1]);
      if (pinch > 0) zoomBy(d / pinch, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2);
      pinch = d;
    } else if (drag.kind === 'pan') {
      view.x += cx - drag.last[0]; view.y += cy - drag.last[1]; drag.last = [cx, cy]; view.fit = false; dirty = true;
    } else if (drag.kind === 'paint' && inside(x, y)) {
      let any = false;
      line(drag.last[0], drag.last[1], x, y, (px, py) => { if (setTile(px, py, tool.ch)) any = true; });
      drag.last = [x, y];
      if (any) changed();
    } else if (drag.kind === 'unit') {
      drag.to = inside(x, y) && (x !== drag.from[0] || y !== drag.from[1]) ? [x, y] : null; dirty = true;
    } else if (drag.kind === 'zone') {
      drag.to = [Math.max(0, Math.min(W() - 1, x)), Math.max(0, Math.min(H() - 1, y))]; dirty = true;
    } else if (drag.kind === 'push' && inside(x, y) && m.flood.push[x] !== pushValue) { m.flood.push[x] = pushValue; changed(false); }
  });

  const up = e => {
    pts.delete(e.pointerId);
    const d = drag;
    if (d && d.kind === 'pinch') { if (pts.size < 2) drag = null; return; }
    drag = null;
    if (!d) return;
    if (d.kind === 'unit' && d.to && unitAt(d.to[0], d.to[1]) < 0) {
      remember(); m.units[d.i].x = d.to[0]; m.units[d.i].y = d.to[1]; changed(false); renderPanel();
    } else if (d.kind === 'zone' && d.to) {
      remember();
      m.flood[tool.which] = { x0: Math.min(d.from[0], d.to[0]), y0: Math.min(d.from[1], d.to[1]), x1: Math.max(d.from[0], d.to[0]), y1: Math.max(d.from[1], d.to[1]) };
      changed(false);
    }
    dirty = true;
  };
  canvas.addEventListener('pointerup', up);
  canvas.addEventListener('pointercancel', up);
  canvas.addEventListener('pointerleave', () => { hover = null; status.textContent = ''; dirty = true; });
  canvas.addEventListener('contextmenu', e => e.preventDefault());
  canvas.addEventListener('wheel', e => {
    e.preventDefault();
    const [cx, cy] = pos(e);
    if (e.ctrlKey || e.metaKey) zoomBy(e.deltaY < 0 ? 1.12 : 1 / 1.12, cx, cy);
    else { view.x -= e.deltaX; view.y -= e.deltaY; view.fit = false; dirty = true; }
  }, { passive: false });

  function onKey(e) {
    if (root.hidden) return;
    if (e.key === 'Escape' && sheetHost.firstChild) { closeSheet(); return; }
    if (e.target instanceof HTMLElement && /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName)) return;
    const mod = e.ctrlKey || e.metaKey;
    if (mod && e.key.toLowerCase() === 'z' && !e.shiftKey) { e.preventDefault(); doUndo(); }
    else if (mod && (e.key.toLowerCase() === 'y' || (e.key.toLowerCase() === 'z' && e.shiftKey))) { e.preventDefault(); doRedo(); }
    else if (mod && e.key.toLowerCase() === 's') { e.preventDefault(); save(true); }
    else if ((e.key === 'Delete' || e.key === 'Backspace') && sel >= 0 && tab === 'units') { remember(); m.units.splice(sel, 1); sel = -1; changed(false); renderPanel(); }
  }
  window.addEventListener('keydown', onKey);

  if (new URLSearchParams(location.search).has('debug')) window.__edView = () => view;
  renderPanel();
  refreshSide();
  resizeCanvas();
  requestAnimationFrame(draw);
}
