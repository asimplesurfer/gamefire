// Todo lo que no es el mapa: barra superior, ficha de unidad, menú de acciones,
// pronóstico de combate, diálogos, carteles de fase y pantallas de título y final.

import { classOf, weaponOf, onMap, turnsLeft, unitById } from '../core/game.js';
import { SW } from '../render/sprites.js';

const $ = id => document.getElementById(id);
const TEAM_LABEL = { player: 'A tus órdenes', ally: 'Vecino', enemy: 'Guardia' };
const TYPE_LABEL = { espada: 'espada', hacha: 'hacha', lanza: 'lanza', arco: 'arco' };

export class Hud {
  constructor({ sprites, lenaPortrait }) {
    this.sprites = sprites;
    this.lenaPortrait = lenaPortrait;
    this.busts = {};
    this.reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    this.speed = 1;
    this.logItems = [];
    this.shown = null;

    const more = $('more'), btnMore = $('btn-more');
    btnMore.addEventListener('click', e => { e.stopPropagation(); this.toggleMore(more.hidden); });
    document.addEventListener('pointerdown', e => { if (!more.hidden && !more.contains(e.target) && e.target !== btnMore) this.toggleMore(false); });
    $('help-close').addEventListener('click', () => { $('help').hidden = true; });
  }

  toggleMore(open) { $('more').hidden = !open; $('btn-more').setAttribute('aria-expanded', String(open)); }

  /* ---------- retratos ---------- */

  // Busto recortado de la figura del mapa, para quien no tiene retrato propio.
  bust(look) {
    if (look === 'lena') {
      const img = new Image();
      img.src = this.lenaPortrait.src;
      img.alt = '';
      return img;
    }
    if (!this.busts[look]) {
      const src = (this.sprites[look] || this.sprites.civilA).base;
      const data = src.getContext('2d').getImageData(0, 0, src.width, src.height).data;
      let top = 0;
      outer: for (let y = 0; y < src.height; y++) for (let x = 8; x < 32; x++) if (data[(y * src.width + x) * 4 + 3]) { top = y; break outer; }
      const c = document.createElement('canvas');
      c.width = 32; c.height = 32;
      const g = c.getContext('2d');
      g.fillStyle = '#3a342d'; g.fillRect(0, 0, 32, 32);
      g.fillStyle = '#4a433a'; g.fillRect(0, 0, 32, 14);
      g.drawImage(src, (SW - 32) / 2, Math.max(0, top - 3), 32, 32, 0, 0, 32, 32);
      this.busts[look] = c;
    }
    const copy = document.createElement('canvas');
    copy.width = 32; copy.height = 32;
    copy.getContext('2d').drawImage(this.busts[look], 0, 0);
    return copy;
  }

  /* ---------- barra y objetivo ---------- */

  sync(s) {
    const chip = (el, long, short, value) => {
      const a = document.createElement('span'), b = document.createElement('span');
      a.className = 'lbl-long'; a.textContent = long;
      b.className = 'lbl-short'; b.textContent = short;
      el.replaceChildren(a, b, ' ' + value);
    };
    chip($('chip-turn'), 'Turno', 'T', s.turn);
    const left = turnsLeft(s);
    const floor = $('chip-floor');
    chip(floor, 'Suelo', 'Suelo', left);
    floor.title = `La celda entera cae en ${left} turno${left === 1 ? '' : 's'}`;
    floor.classList.toggle('hot', left <= 4);
    const npc = $('chip-npc');
    chip(npc, 'Vecinos', 'Vec.', `${s.escapedNpc}/${s.npcNeeded}`);
    npc.classList.toggle('ok', s.escapedNpc >= s.npcNeeded);

    const mark = (el, u, label) => {
      el.className = u.escaped ? 'done' : !u.alive ? 'lost' : '';
      el.textContent = label;
    };
    mark($('goal-cayo'), unitById(s, 'cayo'), 'Cayo escapa');
    mark($('goal-lena'), unitById(s, 'lena'), 'Lena escapa');
    const g = $('goal-npc');
    g.className = s.escapedNpc >= s.npcNeeded ? 'done' : '';
    g.textContent = `${s.npcNeeded} vecinos escapan (${s.escapedNpc}/${s.npcNeeded})`;
    const standing = s.units.filter(u => u.team === 'ally' && onMap(u)).length;
    $('goal-foot').textContent = `Vecinos en el mapa: ${standing} · perdidos: ${s.lostNpc}`;
    if (this.shown) this.showUnit(s, this.shown);
  }

  setDanger(on) { $('btn-danger').setAttribute('aria-pressed', String(on)); }
  setSpeed(n) { this.speed = n; $('btn-speed').textContent = 'Velocidad ×' + n; }

  setEndTurn(enabled, pending) {
    const end = $('btn-end'), next = $('btn-next');
    end.disabled = !enabled;
    next.disabled = !enabled || pending === 0;
    if (!enabled) this.disarmEnd();
  }
  armEnd(pending) {
    const end = $('btn-end');
    end.classList.add('armed');
    end.textContent = pending === 1 ? '¿Seguro? Queda 1' : `¿Seguro? Quedan ${pending}`;
    clearTimeout(this.armTimer);
    this.armTimer = setTimeout(() => this.disarmEnd(), 3000);
  }
  disarmEnd() {
    const end = $('btn-end');
    clearTimeout(this.armTimer);
    end.classList.remove('armed');
    end.textContent = 'Fin del turno';
  }
  get endArmed() { return $('btn-end').classList.contains('armed'); }

  /* ---------- ficha de unidad ---------- */

  showUnit(s, u) {
    this.shown = u || null;
    $('unit-empty').hidden = !!u;
    $('unit-body').hidden = !u;
    if (!u) return;
    const cls = classOf(u), w = weaponOf(u);
    if (this.portraitOf !== u.look) {
      this.portraitOf = u.look;
      $('unit-portrait').replaceChildren(this.bust(u.look));
    }
    const name = $('unit-name');
    name.textContent = u.name;
    name.className = 'unit-name t-' + u.team;
    $('unit-class').textContent = `${cls.name === u.name ? TEAM_LABEL[u.team] : cls.name + ' · ' + TEAM_LABEL[u.team]}`;
    const r = u.hp / u.maxhp;
    const bar = $('unit-hpbar');
    bar.style.width = Math.round(r * 100) + '%';
    bar.style.background = r > 0.5 ? 'var(--green)' : r > 0.25 ? 'var(--amber)' : 'var(--red)';
    $('unit-hp').textContent = `${u.hp}/${u.maxhp}`;
    const stats = [['Fue', u.str], ['Hab', u.skl], ['Vel', u.spd], ['Def', u.def - (u.noShield ? 2 : 0)], ['Mov', u.mov]];
    $('unit-stats').replaceChildren(...stats.map(([k, v]) => {
      const d = document.createElement('div'), dt = document.createElement('dt'), dd = document.createElement('dd');
      dt.textContent = k; dd.textContent = v; d.append(dt, dd);
      return d;
    }));
    const weapon = $('unit-weapon');
    weapon.replaceChildren();
    if (w) {
      const b = document.createElement('b');
      b.textContent = w.name;
      const range = w.min === w.max ? `alcance ${w.min}` : `alcance ${w.min}–${w.max}`;
      weapon.append(b, ` · ${TYPE_LABEL[w.type]} · poder ${w.mt} · ${range}`);
    } else weapon.append('Sin arma');
    const tags = [];
    if (!u.alive) tags.push('Caído');
    else if (u.escaped) tags.push('A salvo');
    if (u.stun > 0) tags.push(`En el suelo (${u.stun})`);
    if (u.noShield) tags.push('Sin escudo');
    if (u.wet && w && w.type === 'arco') tags.push('Cuerda mojada');
    $('unit-tags').replaceChildren(...tags.map(t => { const e = document.createElement('span'); e.className = 'tag'; e.textContent = t; return e; }));
    $('unit-note').textContent = cls.note || '';
  }

  /* ---------- menú de acciones ---------- */

  showMenu(items, onPick) {
    const menu = $('menu');
    menu.replaceChildren(...items.map((it, i) => {
      const b = document.createElement('button');
      b.type = 'button';
      b.className = 'btn' + (it.primary ? '' : ' iron');
      b.textContent = it.label;
      b.setAttribute('role', 'menuitem');
      b.addEventListener('click', () => onPick(it.id));
      if (i === 0) queueMicrotask(() => b.focus({ preventScroll: true }));
      return b;
    }));
    menu.hidden = false;
  }
  hideMenu() { $('menu').hidden = true; }
  get menuOpen() { return !$('menu').hidden; }

  // Coloca el menú al lado de la casilla (en pantallas angostas va abajo, acoplado).
  placeMenu(cx, cy, tile) {
    const menu = $('menu'), stage = $('stage');
    if (menu.hidden) return;
    const W = stage.clientWidth, H = stage.clientHeight;
    const dock = W < 560;
    menu.classList.toggle('dock', dock);
    if (dock) return;
    const mw = menu.offsetWidth, mh = menu.offsetHeight;
    let x = cx + tile * 0.7;
    if (x + mw > W - 8) x = cx - tile * 0.7 - mw;
    const y = Math.max(8, Math.min(H - mh - 8, cy - mh / 2 + tile / 2));
    menu.style.left = Math.max(8, x) + 'px';
    menu.style.top = y + 'px';
  }

  /* ---------- pronóstico ---------- */

  showForecast(a, d, f, note, onOk, onBack) {
    const side = (el, u, st, other) => {
      const name = document.createElement('div');
      name.className = 'fc-name t-' + u.team;
      name.textContent = u.name;
      const row = (k, v, cls) => {
        const r = document.createElement('div'), s = document.createElement('span'), b = document.createElement('b');
        r.className = 'fc-row'; s.textContent = k; b.textContent = v; if (cls) b.className = cls;
        r.append(s, b);
        return r;
      };
      const total = other ? Math.min(u.hp, other.dmg * other.times) : 0;
      const rows = [row('PV', total ? `${u.hp} → ${u.hp - total}` : String(u.hp))];
      if (st) {
        rows.push(row('Daño', st.dmg + (st.times === 2 ? ' ×2' : ''), st.tri > 0 ? 'up' : st.tri < 0 ? 'down' : ''));
        rows.push(row('Acierto', st.hit + '%'));
      } else rows.push(row('Daño', '—'), row('Acierto', '—'));
      el.replaceChildren(name, ...rows);
    };
    side($('fc-a'), a, f.out, f.back);
    side($('fc-d'), d, f.back, f.out);
    $('fc-note').textContent = note || '';
    const ok = $('fc-ok'), back = $('fc-back');
    ok.onclick = onOk; back.onclick = onBack;
    $('forecast').hidden = false;
    queueMicrotask(() => ok.focus({ preventScroll: true }));
  }
  hideForecast() { $('forecast').hidden = true; }

  /* ---------- avisos ---------- */

  toast(text) { const t = $('toast'); t.textContent = text; t.hidden = !text; }

  banner(text, team, sub = '') {
    const el = $('banner');
    const color = { player: 'var(--blue)', ally: 'var(--green)', enemy: 'var(--red)', floor: 'var(--amber)' }[team] || 'var(--brass)';
    el.style.setProperty('--bn', color);
    $('banner-text').textContent = text;
    $('banner-sub').textContent = sub;
    const ms = (this.reduced ? 500 : 900) / this.speed;
    el.style.animationDuration = ms + 'ms';
    el.hidden = true;
    void el.offsetWidth;
    el.hidden = false;
    return new Promise(res => setTimeout(() => { el.hidden = true; res(); }, ms));
  }

  log(text, team) {
    this.logItems.push({ text, team });
    if (this.logItems.length > 40) this.logItems.shift();
    const list = $('log-list');
    const li = document.createElement('li');
    li.textContent = text;
    if (team) li.className = 't-' + team;
    list.append(li);
    while (list.children.length > 12) list.firstChild.remove();
  }
  clearLog() { this.logItems.length = 0; $('log-list').replaceChildren(); }

  /* ---------- diálogos ---------- */

  // Muestra las líneas una por una. focus(line) mueve la cámara antes de cada una.
  async say(s, lines, focus) {
    const box = $('dialog'), text = $('dlg-text'), next = $('dlg-next'), skip = $('dlg-skip');
    let skipped = false;
    skip.hidden = lines.length < 2;
    box.hidden = false;
    for (const line of lines) {
      if (skipped) break;
      const u = line.who ? unitById(s, line.who) : null;
      $('dlg-name').textContent = u ? u.name : '';
      $('dlg-portrait').replaceChildren(...(u ? [this.bust(u.look)] : []));
      text.textContent = '';
      if (focus) await focus(line, u);
      await new Promise(res => {
        let i = 0, timer = null;
        const full = line.text;
        const finish = () => { clearInterval(timer); timer = null; text.textContent = full; };
        if (this.reduced) finish();
        else timer = setInterval(() => { i += 2; text.textContent = full.slice(0, i); if (i >= full.length) finish(); }, 22);
        const advance = () => { if (timer) finish(); else done(); };
        const onKey = e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); advance(); } };
        const onSkip = () => { skipped = true; done(); };
        const done = () => {
          clearInterval(timer);
          next.removeEventListener('click', advance);
          skip.removeEventListener('click', onSkip);
          box.removeEventListener('click', onBox);
          window.removeEventListener('keydown', onKey);
          res();
        };
        const onBox = e => { if (e.target !== next && e.target !== skip) advance(); };
        next.addEventListener('click', advance);
        skip.addEventListener('click', onSkip);
        box.addEventListener('click', onBox);
        window.addEventListener('keydown', onKey);
        next.focus({ preventScroll: true });
      });
    }
    box.hidden = true;
  }
  get talking() { return !$('dialog').hidden; }

  ask(text, yes, no) {
    $('ask-text').textContent = text;
    const y = $('ask-yes'), n = $('ask-no');
    y.textContent = yes; n.textContent = no;
    $('ask').hidden = false;
    y.focus({ preventScroll: true });
    return new Promise(res => {
      const close = v => { $('ask').hidden = true; y.onclick = n.onclick = null; res(v); };
      y.onclick = () => close(true);
      n.onclick = () => close(false);
    });
  }

  /* ---------- pantallas ---------- */

  showTitle(show, canContinue = false) {
    $('title').hidden = !show;
    $('btn-continue').hidden = !canContinue;
    if (show) $('btn-start').focus({ preventScroll: true });
  }
  showHelp() { $('help').hidden = false; $('help-close').focus({ preventScroll: true }); }
  get modalOpen() { return !$('help').hidden || !$('ask').hidden || !$('end').hidden || !$('title').hidden; }

  showEnd(s) {
    const win = s.result === 'victory';
    const end = $('end');
    end.classList.toggle('defeat', !win);
    $('end-kicker').textContent = 'Capítulo 1 · La Poda';
    $('end-title').textContent = win ? 'A salvo' : 'Derrota';
    const reasons = {
      cayo: 'Cayo cayó, y sin él la columna se deshizo antes de llegar a la puerta.',
      lena: 'Lena se fue al vacío con la celda.',
      npc: 'Ya no quedan seis vecinos para cruzar la puerta.'
    };
    const saved = s.escapedNpc;
    $('end-text').textContent = win
      ? `La celda de los Aljibes se desprende del Panal, pero ${saved} vecinos cruzaron la puerta con Cayo.`
      : reasons[s.reason] || 'La celda cayó.';
    const stats = [
      ['Turno', s.turn], ['Vecinos a salvo', saved], ['Vecinos perdidos', s.lostNpc],
      ['Guardias caídos', s.units.filter(u => u.team === 'enemy' && !u.alive).length]
    ];
    $('end-stats').replaceChildren(...stats.map(([k, v]) => {
      const d = document.createElement('div'), dt = document.createElement('dt'), dd = document.createElement('dd');
      dt.textContent = k; dd.textContent = v; d.append(dt, dd);
      return d;
    }));
    const tips = {
      cayo: 'Cayo no tiene que ir al frente: la milicia puede romper la línea por la espalda si Urraca le abre la puerta del fondo.',
      lena: 'La pasarela también se desprende. Lena tiene que estar arriba antes de que el fondo la alcance.',
      npc: 'Los civiles siguen a Cayo: si él espera lejos de las ballestas y de las lanzas, ellos también.'
    };
    $('end-choice').textContent = !win
      ? tips[s.reason] || ''
      : s.flags.lenaHelped
        ? 'Lena abrió el acueducto. En el Borde ya corre la voz: una cartógrafa del Consejo eligió a los de abajo.'
        : 'Lena cruzó sola. Nadie abajo supo que alguien miraba desde la pasarela.';
    $('end-again').textContent = win ? 'Jugar de nuevo' : 'Reintentar';
    end.hidden = false;
    $('end-again').focus({ preventScroll: true });
  }
  hideEnd() { $('end').hidden = true; }
}
