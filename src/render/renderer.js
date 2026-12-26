// Dibuja la partida en el lienzo: cielo, mapa, agua, resaltados, unidades y efectos.
// Lleva su propia copia "visual" de cada unidad (posición, PV, opacidad) para poder
// animar lo que las reglas ya resolvieron de golpe.

import { T, renderMap, drawCracks, hash } from './tiles.js';
import { SW, GROUND } from './sprites.js';
import { onMap, waterAt, tileAt, keyX, keyY } from '../core/game.js';

const TEAM = { player: '#5b8cff', ally: '#5fc98a', enemy: '#e8594a' };
const TEAM_DARK = { player: '#1d2f66', ally: '#1c4a30', enemy: '#5e1c16' };
const wait = ms => new Promise(r => setTimeout(r, ms));
const ease = t => 1 - (1 - t) * (1 - t);

export class Renderer {
  constructor(canvas, chapter, sprites) {
    this.canvas = canvas;
    this.g = canvas.getContext('2d');
    this.chapter = chapter;
    this.sprites = sprites;
    this.map = document.createElement('canvas');
    this.cam = { x: 0, y: 0, zoom: 1, tx: null, ty: null, done: null };
    this.views = new Map();
    this.fx = [];
    this.hl = { move: null, attack: null, heal: null, danger: null, path: null, cursor: null, targets: null };
    this.speed = 1;
    this.shakeUntil = 0;
    this.flood = null;
    this.viewFallen = 0;
    this.chimneys = [];
    this.clouds = makeClouds();
    this.now = 0;
    this.reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  }

  setState(s) {
    this.s = s;
    this.map.width = s.w * T;
    this.map.height = s.h * T;
    this.viewFallen = s.fallen;
    this.fx.length = 0;
    this.flood = null;
    this.rebuild();
    this.syncViews();
  }

  rebuild() { this.chimneys = renderMap(this.map.getContext('2d'), this.s, this.chapter); }

  syncViews() {
    for (const u of this.s.units) {
      this.views.set(u.id, { x: u.x, y: u.y, hp: u.hp, alpha: onMap(u) ? 1 : 0, ox: 0, oy: 0, flash: 0, fall: null });
    }
  }

  /* ---------- cámara ---------- */

  resize() {
    const r = this.canvas.getBoundingClientRect();
    this.dpr = Math.min(window.devicePixelRatio || 1, 3);
    this.cssW = Math.max(1, r.width);
    this.cssH = Math.max(1, r.height);
    this.canvas.width = Math.round(this.cssW * this.dpr);
    this.canvas.height = Math.round(this.cssH * this.dpr);
    if (!this.s) return;
    this.minZoom = 0.5;
    this.maxZoom = 2;
    if (!this.zoomSet) {
      // por defecto: unas 12 filas a la vista, sin que las casillas queden diminutas
      const tile = Math.max(30, Math.min(64, this.cssH / 12, this.cssW / 10));
      this.cam.zoom = this.snap(tile / T);
    }
    this.clamp();
  }

  // El zoom va en pasos de medio píxel de pantalla por píxel de dibujo, para que no baile.
  snap(z) {
    const k = Math.max(1, Math.round(z * this.dpr * 2)) / 2 / this.dpr;
    return Math.max(this.minZoom, Math.min(this.maxZoom, k));
  }

  setZoom(z) {
    const cx = this.cam.x + this.cssW / this.cam.zoom / 2, cy = this.cam.y + this.cssH / this.cam.zoom / 2;
    this.cam.zoom = this.snap(z);
    this.zoomSet = true;
    this.cam.x = cx - this.cssW / this.cam.zoom / 2;
    this.cam.y = cy - this.cssH / this.cam.zoom / 2;
    this.stopGlide();
    this.clamp();
  }

  zoomStep(dir) {
    const step = 0.5 / this.dpr * Math.max(1, Math.round(this.dpr / 2));
    this.setZoom(this.cam.zoom + dir * step);
  }

  bounds() {
    const vw = this.cssW / this.cam.zoom, vh = this.cssH / this.cam.zoom;
    const W = this.s.w * T, H = (this.s.h - this.viewFallen) * T + 110;
    return { vw, vh, minX: vw >= W ? (W - vw) / 2 : 0, maxX: vw >= W ? (W - vw) / 2 : W - vw, minY: 0, maxY: Math.max(0, H - vh) };
  }

  clamp() {
    const b = this.bounds();
    this.cam.x = Math.max(b.minX, Math.min(b.maxX, this.cam.x));
    this.cam.y = Math.max(b.minY, Math.min(b.maxY, this.cam.y));
  }

  // corta un desplazamiento de cámara en curso y avisa a quien lo esperaba
  stopGlide() {
    this.cam.tx = null;
    const done = this.cam.done;
    this.cam.done = null;
    if (done) done();
  }

  dragBy(dxCss, dyCss) {
    this.stopGlide();
    this.cam.x -= dxCss / this.cam.zoom;
    this.cam.y -= dyCss / this.cam.zoom;
    this.clamp();
  }

  // Mueve la cámara hasta centrar una casilla. Si ya se ve con margen, no hace nada.
  focus(x, y, force = false) {
    const b = this.bounds();
    const px = x * T + T / 2, py = y * T + T / 2;
    const mx = Math.min(b.vw * 0.2, T * 2), my = Math.min(b.vh * 0.25, T * 3);
    const visible = px > this.cam.x + mx && px < this.cam.x + b.vw - mx && py > this.cam.y + my && py < this.cam.y + b.vh - my;
    if (visible && !force) return Promise.resolve();
    const tx = Math.max(b.minX, Math.min(b.maxX, px - b.vw / 2)), ty = Math.max(b.minY, Math.min(b.maxY, py - b.vh / 2));
    if (Math.abs(tx - this.cam.x) + Math.abs(ty - this.cam.y) < 2) return Promise.resolve();
    this.stopGlide();
    return new Promise(res => { this.cam.tx = tx; this.cam.ty = ty; this.cam.done = res; });
  }

  tileAtCss(cx, cy) {
    const x = Math.floor((cx / this.cam.zoom + this.cam.x) / T), y = Math.floor((cy / this.cam.zoom + this.cam.y) / T);
    return [x, y];
  }

  cssOfTile(x, y) {
    return [(x * T + T / 2 - this.cam.x) * this.cam.zoom, (y * T - this.cam.y) * this.cam.zoom];
  }

  /* ---------- animaciones ---------- */

  tween(ms, fn) {
    const dur = this.reduced ? 0 : ms / this.speed;
    return new Promise(res => {
      const t0 = performance.now();
      const step = () => {
        const t = dur <= 0 ? 1 : Math.min(1, (performance.now() - t0) / dur);
        fn(t);
        if (t < 1) requestAnimationFrame(step); else res();
      };
      step();
    });
  }
  pause(ms) { return wait(this.reduced ? 0 : ms / this.speed); }
  shake(ms) { if (!this.reduced) this.shakeUntil = performance.now() + ms; }

  async animMove(id, path, msPerTile = 75) {
    const v = this.views.get(id);
    for (let i = 1; i < path.length; i++) {
      const [x0, y0] = path[i - 1], [x1, y1] = path[i];
      await this.tween(msPerTile, t => { v.x = x0 + (x1 - x0) * t; v.y = y0 + (y1 - y0) * t; });
    }
    if (path.length) { v.x = path[path.length - 1][0]; v.y = path[path.length - 1][1]; }
  }

  place(id, x, y) { const v = this.views.get(id); v.x = x; v.y = y; }

  number(x, y, text, color) { this.fx.push({ type: 'num', x: x * T + T / 2, y: y * T + 2, text, color, t0: performance.now(), dur: 800 / this.speed }); }

  sparks(x, y, color, n = 7) {
    for (let i = 0; i < n; i++) {
      const a = Math.random() * Math.PI * 2, sp = 0.03 + Math.random() * 0.06;
      this.fx.push({ type: 'dot', x: x * T + T / 2, y: y * T + T / 2 - 8, vx: Math.cos(a) * sp, vy: Math.sin(a) * sp - 0.03, color, t0: performance.now(), dur: 380, size: 2 });
    }
  }

  puff(px, py, n = 6, spread = 10) {
    for (let i = 0; i < n; i++) {
      this.fx.push({ type: 'puff', x: px + (Math.random() - 0.5) * spread, y: py, vx: (Math.random() - 0.5) * 0.008, vy: -0.012 - Math.random() * 0.012, t0: performance.now() + i * 40, dur: 1400 + Math.random() * 600, size: 3 + Math.random() * 3 });
    }
  }

  async animStrike(ev, from, to) {
    const a = this.views.get(from.id), d = this.views.get(to.id);
    const dx = Math.sign(d.x - a.x) * 11, dy = Math.sign(d.y - a.y) * 11;
    await this.tween(110, t => { a.ox = dx * ease(t); a.oy = dy * ease(t); });
    if (ev.hit) {
      d.flash = performance.now() + 130;
      d.hp = ev.hp;
      this.number(d.x, d.y, '-' + ev.dmg, ev.dmg === 0 ? '#c9c2b3' : '#ffd9c9');
      this.sparks(d.x, d.y, ev.dmg === 0 ? '#c9c2b3' : '#ffe7a3');
      if (ev.dmg >= 8) this.shake(140);
    } else this.number(d.x, d.y, 'falla', '#c9d6dd');
    await this.tween(150, t => { a.ox = dx * (1 - t); a.oy = dy * (1 - t); });
    a.ox = a.oy = 0;
    await this.pause(120);
  }

  async animDie(id) {
    const v = this.views.get(id);
    v.flash = performance.now() + 160;
    await this.tween(420, t => { v.alpha = 1 - t; v.oy = -6 * t; });
    v.alpha = 0; v.oy = 0;
  }

  async animEscape(id) {
    const v = this.views.get(id);
    await this.tween(360, t => { v.alpha = 1 - t; v.oy = -22 * t; });
    v.alpha = 0; v.oy = 0;
  }

  async animHeal(id, amount, hp) {
    const v = this.views.get(id);
    v.hp = hp;
    this.number(v.x, v.y, '+' + amount, '#9ff0b8');
    this.sparks(v.x, v.y, '#9ff0b8', 9);
    await this.pause(380);
  }

  async animOpen(x, y) {
    this.rebuild();
    this.puff(x * T + T / 2, y * T + T / 2, 8, 26);
    this.shake(120);
    await this.pause(320);
  }

  // el agua no se dibuja hasta que arranca animFlood
  holdFlood() { this.flood = { t0: Infinity, dur: 1 }; }

  async animFlood() {
    this.rebuild();
    this.flood = { t0: performance.now(), dur: (this.reduced ? 1 : 1500) / this.speed };
    this.shake(900);
    const aq = this.chapter.aqueduct;
    for (let y = 0; y < this.s.h; y++) if (this.s.tiles[y][aq.x] === 'o') this.puff((aq.x + 1) * T, y * T + 20, 14, 30);
    await this.pause(1500);
    this.flood = null;
  }

  async animPush(list) {
    await Promise.all(list.map(ev => {
      const v = this.views.get(ev.id);
      const y0 = ev.from[1], y1 = ev.to[1];
      return this.tween(520, t => { v.y = y0 + (y1 - y0) * ease(t); }).then(() => {
        v.y = y1; v.hp = ev.hp;
        if (ev.swept) { v.flash = performance.now() + 140; this.sparks(v.x, v.y, '#bfe9f7', 8); }
      });
    }));
    await this.pause(250);
  }

  // Las filas se sueltan casilla a casilla, con lo que tengan encima.
  async animCollapse(rows, victims) {
    const s = this.s, mg = this.map.getContext('2d');
    this.shake(650);
    await this.pause(420);
    const t0 = performance.now();
    for (const y of rows) {
      for (let x = 0; x < s.w; x++) {
        const piece = document.createElement('canvas');
        piece.width = T; piece.height = T;
        piece.getContext('2d').drawImage(this.map, x * T, y * T, T, T, 0, 0, T, T);
        const delay = (hash(x, y, 31) * 380 + (rows[0] - y) * 160) / this.speed;
        this.fx.push({ type: 'fall', img: piece, x: x * T, y: y * T, t0: t0 + delay, dur: 900 / this.speed, spin: (hash(x, y, 32) - 0.5) * 0.5 });
        for (const id of victims) {
          const u = s.units.find(o => o.id === id), v = this.views.get(id);
          if (u.x === x && u.y === y) v.fall = { t0: t0 + delay, dur: 900 / this.speed };
        }
      }
      mg.clearRect(0, y * T, s.w * T, T);
    }
    this.viewFallen += rows.length;
    await this.pause(1250);
    for (const id of victims) { const v = this.views.get(id); v.alpha = 0; v.fall = null; }
    this.clamp();
  }

  /* ---------- dibujo ---------- */

  draw(now) {
    const g = this.g, s = this.s;
    if (!s) return;
    this.now = now;
    const cam = this.cam;
    if (cam.tx !== null) {
      cam.x += (cam.tx - cam.x) * 0.2; cam.y += (cam.ty - cam.y) * 0.2;
      if (Math.abs(cam.tx - cam.x) + Math.abs(cam.ty - cam.y) < 1 || this.reduced) {
        cam.x = cam.tx; cam.y = cam.ty;
        this.stopGlide();
      }
    }
    const k = cam.zoom * this.dpr;
    g.setTransform(1, 0, 0, 1, 0, 0);
    g.imageSmoothingEnabled = false;
    this.drawSky(g, now);

    let sx = 0, sy = 0;
    if (now < this.shakeUntil) { sx = (Math.random() - 0.5) * 5; sy = (Math.random() - 0.5) * 5; }
    g.setTransform(k, 0, 0, k, Math.round((-cam.x + sx) * k), Math.round((-cam.y + sy) * k));

    const rowsLeft = s.h - this.viewFallen;
    this.drawUnderside(g, rowsLeft);
    g.drawImage(this.map, 0, 0);
    this.drawWater(g, now, rowsLeft);
    this.drawDoomed(g, now, rowsLeft);
    this.drawHighlights(g, now);
    this.drawFalling(g, now);
    this.drawUnits(g, now);
    this.drawFx(g, now);
    this.ambient(now);
  }

  drawSky(g, now) {
    const w = this.canvas.width, h = this.canvas.height;
    const grad = g.createLinearGradient(0, 0, 0, h);
    grad.addColorStop(0, '#7fa3bd'); grad.addColorStop(1, '#b9cdd8');
    g.fillStyle = grad; g.fillRect(0, 0, w, h);
    const span = h + 300, sc = Math.max(2, Math.round(this.cam.zoom * this.dpr * 2));
    for (const c of this.clouds) {
      const x = ((c.x * (w + 400) + now * c.v * this.dpr) % (w + 400)) - 200;
      const y = ((((c.y * span - this.cam.y * 0.3 * this.cam.zoom * this.dpr) % span) + span) % span) - 150;
      g.globalAlpha = c.a;
      g.drawImage(c.img, Math.round(x), Math.round(y), c.img.width * sc, c.img.height * sc);
    }
    g.globalAlpha = 1;
  }

  // el canto de la placa: vigas bajo la última fila que queda
  drawUnderside(g, rowsLeft) {
    const y = rowsLeft * T, w = this.s.w * T;
    g.fillStyle = '#1c1f24'; g.fillRect(0, y, w, 18);
    g.fillStyle = '#343a42'; g.fillRect(0, y, w, 4);
    g.fillStyle = '#565f6a'; g.fillRect(0, y, w, 1);
    for (let x = 0; x < w; x += 20) {
      g.fillStyle = '#2a2f36'; g.fillRect(x + 8, y + 4, 4, 14);
      g.fillStyle = '#8a6a25'; g.fillRect(x + 2, y + 6, 2, 2);
    }
    const grad = g.createLinearGradient(0, y + 18, 0, y + 46);
    grad.addColorStop(0, 'rgba(20,22,28,.55)'); grad.addColorStop(1, 'rgba(20,22,28,0)');
    g.fillStyle = grad; g.fillRect(0, y + 18, w, 28);
  }

  drawWater(g, now, rowsLeft) {
    const s = this.s;
    if (s.flood.turns <= 0) return;
    const f = s.flood, y0 = f.deep.y0, y1 = f.shallow.y1;
    const prog = this.flood ? Math.min(1, (now - this.flood.t0) / this.flood.dur) : 1;
    for (let y = y0; y <= Math.min(y1, rowsLeft - 1); y++) {
      if ((y - y0) / (y1 - y0 + 1) > prog) break;
      for (let x = f.deep.x0; x <= f.deep.x1; x++) {
        const d = waterAt(s, x, y);
        if (!d) continue;
        const px = x * T, py = y * T;
        g.fillStyle = d === 2 ? 'rgba(52,142,190,.6)' : 'rgba(70,160,205,.32)';
        g.fillRect(px, py, T, T);
        g.fillStyle = d === 2 ? 'rgba(214,241,250,.65)' : 'rgba(214,241,250,.4)';
        for (let i = 0; i < 3; i++) {
          const off = Math.floor(now / (d === 2 ? 28 : 55) + hash(x, y, 40 + i) * T) % T;
          g.fillRect(px + 4 + i * 12 + Math.floor(hash(x, y, 43 + i) * 4), py + off, 7, 1);
        }
      }
    }
    // chorros de los aliviaderos
    const aq = this.chapter.aqueduct;
    for (let y = 0; y < rowsLeft; y++) {
      if (s.tiles[y][aq.x] !== 'o') continue;
      const px = (aq.x + 1) * T, py = y * T + 14;
      g.fillStyle = 'rgba(190,232,246,.9)'; g.fillRect(px - 2, py, 16, 13);
      g.fillStyle = 'rgba(255,255,255,.9)';
      for (let i = 0; i < 4; i++) g.fillRect(px + ((Math.floor(now / 30) + i * 5) % 16), py + 1 + i * 3, 4, 1);
    }
  }

  drawDoomed(g, now, rowsLeft) {
    const s = this.s, pulse = 0.2 + 0.1 * Math.sin(now / 260);
    for (let y = Math.max(0, rowsLeft - s.fallPerTurn); y < rowsLeft; y++) {
      for (let x = 0; x < s.w; x++) drawCracks(g, x, y);
      g.fillStyle = `rgba(214,70,34,${pulse})`;
      g.fillRect(0, y * T, s.w * T, T);
    }
  }

  drawHighlights(g, now) {
    const hl = this.hl;
    const fill = (set, color, edge) => {
      if (!set) return;
      for (const k of set) {
        const px = keyX(k) * T, py = keyY(k) * T;
        g.fillStyle = color; g.fillRect(px + 1, py + 1, T - 2, T - 2);
        if (edge) { g.fillStyle = edge; g.fillRect(px + 1, py + 1, T - 2, 1); g.fillRect(px + 1, py + T - 2, T - 2, 1); g.fillRect(px + 1, py + 1, 1, T - 2); g.fillRect(px + T - 2, py + 1, 1, T - 2); }
      }
    };
    fill(hl.danger, 'rgba(226,74,52,.2)', 'rgba(226,74,52,.4)');
    fill(hl.attack, 'rgba(232,80,60,.34)', 'rgba(255,170,150,.55)');
    fill(hl.move, 'rgba(70,130,255,.36)', 'rgba(170,205,255,.6)');
    fill(hl.heal, 'rgba(90,205,130,.36)', 'rgba(180,245,200,.6)');
    if (hl.path && hl.path.length > 1) {
      g.fillStyle = '#fff3c4';
      for (let i = 1; i < hl.path.length; i++) {
        const [x0, y0] = hl.path[i - 1], [x1, y1] = hl.path[i];
        const ax = Math.min(x0, x1) * T + T / 2 - 2, ay = Math.min(y0, y1) * T + T / 2 - 2;
        g.fillRect(ax, ay, Math.abs(x1 - x0) * T + 4, Math.abs(y1 - y0) * T + 4);
      }
      const [ex, ey] = hl.path[hl.path.length - 1];
      g.fillRect(ex * T + T / 2 - 5, ey * T + T / 2 - 5, 10, 10);
    }
    if (hl.targets) {
      const r = 2 + Math.floor((now / 180) % 3);
      for (const [x, y] of hl.targets) corners(g, x * T + r, y * T + r, T - r * 2, '#fff1c2');
    }
    if (hl.cursor) corners(g, hl.cursor[0] * T + 1, hl.cursor[1] * T + 1, T - 2, '#f0d68a');
  }

  drawFalling(g, now) {
    for (const f of this.fx) {
      if (f.type !== 'fall') continue;
      const t = (now - f.t0) / f.dur;
      if (t <= 0) { g.drawImage(f.img, f.x, f.y); continue; }
      if (t >= 1) continue;
      g.save();
      g.globalAlpha = 1 - t * t;
      g.translate(f.x + T / 2, f.y + T / 2 + t * t * 260);
      g.rotate(f.spin * t);
      const sc = 1 - t * 0.35;
      g.scale(sc, sc);
      g.drawImage(f.img, -T / 2, -T / 2);
      g.restore();
    }
  }

  drawUnits(g, now) {
    const s = this.s;
    const list = s.units.map(u => [u, this.views.get(u.id)]).filter(([, v]) => v && v.alpha > 0)
      .sort((a, b) => a[1].y - b[1].y || a[1].x - b[1].x);
    for (const [u, v] of list) {
      let fy = 0, alpha = v.alpha, scale = 1;
      if (v.fall) {
        const t = (now - v.fall.t0) / v.fall.dur;
        if (t >= 1) continue;
        if (t > 0) { fy = t * t * 260; alpha *= 1 - t * t; scale = 1 - t * 0.35; }
      }
      const cx = v.x * T + T / 2 + v.ox, base = v.y * T + T - 5 + v.oy + fy;
      const set = this.sprites[u.look] || this.sprites.civilA;
      const mine = u.team === s.phase;
      const img = now < v.flash ? set.flash : (u.acted && u.team === 'player' && s.phase === 'player' ? set.done : set.base);
      g.globalAlpha = alpha;
      // base de color del bando
      g.fillStyle = TEAM_DARK[u.team]; ellipse(g, cx, base - 1, 14, 6);
      g.fillStyle = TEAM[u.team]; ellipse(g, cx, base - 2, 12, 4);
      const down = u.stun > 0 && onMap(u);
      const bob = !down && mine && !u.acted && !v.fall && Math.floor(now / 420 + hash(u.x, u.y, 50) * 2) % 2 ? -1 : 0;
      g.save();
      g.translate(Math.round(cx), Math.round(base + bob));
      if (u.team === 'enemy') g.scale(-1, 1);
      if (down) g.scale(1, 0.62);
      g.scale(scale, scale);
      g.drawImage(img, -SW / 2, -GROUND);
      g.restore();
      if (down) {
        g.fillStyle = '#ffe07a';
        for (let i = 0; i < 3; i++) {
          const a = now / 260 + (i * Math.PI * 2) / 3;
          g.fillRect(Math.round(cx + Math.cos(a) * 9) - 1, Math.round(base - 38 + Math.sin(a) * 3) - 1, 3, 3);
        }
      }
      // barra de vida
      if (!v.fall) {
        const w = 26, r = Math.max(0, v.hp / u.maxhp);
        g.fillStyle = '#15130f'; g.fillRect(Math.round(cx - w / 2) - 1, Math.round(base) + 1, w + 2, 5);
        g.fillStyle = r > 0.5 ? '#6fd08a' : r > 0.25 ? '#e8c14a' : '#e8594a';
        g.fillRect(Math.round(cx - w / 2), Math.round(base) + 2, Math.max(r > 0 ? 1 : 0, Math.round(w * r)), 3);
      }
      g.globalAlpha = 1;
    }
  }

  drawFx(g, now) {
    for (const f of this.fx) {
      const t = (now - f.t0) / f.dur;
      if (t < 0 || t >= 1 || f.type === 'fall') continue;
      if (f.type === 'num') {
        g.globalAlpha = t < 0.7 ? 1 : 1 - (t - 0.7) / 0.3;
        g.font = '700 15px "Pixelify Sans", monospace';
        g.textAlign = 'center';
        const y = f.y - 22 * ease(t);
        g.fillStyle = '#15130f';
        for (const [ox, oy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [1, 1]]) g.fillText(f.text, f.x + ox, y + oy);
        g.fillStyle = f.color; g.fillText(f.text, f.x, y);
      } else if (f.type === 'dot') {
        const el = now - f.t0;
        g.globalAlpha = 1 - t;
        g.fillStyle = f.color;
        g.fillRect(Math.round(f.x + f.vx * el), Math.round(f.y + f.vy * el + 0.00012 * el * el), f.size, f.size);
      } else if (f.type === 'puff') {
        const el = now - f.t0;
        g.globalAlpha = 0.5 * (1 - t);
        g.fillStyle = '#ece7dc';
        const sz = Math.round(f.size + t * 5);
        g.fillRect(Math.round(f.x + f.vx * el - sz / 2), Math.round(f.y + f.vy * el - sz / 2), sz, sz);
      }
    }
    g.globalAlpha = 1;
    if (this.fx.length > 400 || (this.fx.length && Math.random() < 0.05)) this.fx = this.fx.filter(f => now - f.t0 < f.dur);
  }

  // vapor de las chimeneas
  ambient(now) {
    if (this.reduced || !this.chimneys.length || now - (this.lastPuff || 0) < 420) return;
    this.lastPuff = now;
    const rowsLeft = this.s.h - this.viewFallen;
    const [x, y] = this.chimneys[Math.floor(Math.random() * this.chimneys.length)];
    if (y < rowsLeft * T) this.puff(x, y, 2, 4);
  }
}

function ellipse(g, cx, cy, rx, ry) {
  // elipse de píxeles, sin suavizado
  for (let y = -ry; y <= ry; y++) {
    const w = Math.round(rx * Math.sqrt(1 - (y * y) / (ry * ry + 0.5)));
    g.fillRect(Math.round(cx) - w, Math.round(cy) + y, w * 2, 1);
  }
}

function corners(g, x, y, size, color) {
  const l = 8;
  for (const [cx, cy, dx, dy] of [[x, y, 1, 1], [x + size, y, -1, 1], [x, y + size, 1, -1], [x + size, y + size, -1, -1]]) {
    g.fillStyle = '#15130f';
    g.fillRect(Math.min(cx, cx + dx * l) - 1, Math.min(cy, cy + dy * 3) - 1, l + 2, 5);
    g.fillRect(Math.min(cx, cx + dx * 3) - 1, Math.min(cy, cy + dy * l) - 1, 5, l + 2);
    g.fillStyle = color;
    g.fillRect(Math.min(cx, cx + dx * l), Math.min(cy, cy + dy * 3), l, 3);
    g.fillRect(Math.min(cx, cx + dx * 3), Math.min(cy, cy + dy * l), 3, l);
  }
}

function makeClouds() {
  const shapes = [];
  for (let n = 0; n < 4; n++) {
    const c = document.createElement('canvas');
    c.width = 64; c.height = 22;
    const g = c.getContext('2d');
    let seed = n * 97 + 13;
    const rnd = () => ((seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff);
    const blobs = [];
    for (let i = 0; i < 7; i++) blobs.push([8 + rnd() * 48, 11 + rnd() * 5, 5 + rnd() * 6]);
    for (let y = 0; y < 22; y++) for (let x = 0; x < 64; x++) {
      let inside = false, top = false;
      for (const [bx, by, r] of blobs) {
        const d = (x - bx) * (x - bx) + (y - by) * (y - by) * 2.2;
        if (d < r * r) { inside = true; if (y < by - r * 0.25) top = true; }
      }
      if (inside && y < 18) { g.fillStyle = top ? '#f6f1e6' : '#d7dee3'; g.fillRect(x, y, 1, 1); }
    }
    shapes.push(c);
  }
  const out = [];
  for (let i = 0; i < 11; i++) {
    out.push({ img: shapes[i % shapes.length], x: (i * 0.37) % 1, y: (i * 0.61 + 0.07) % 1, v: 0.004 + (i % 3) * 0.003, a: 0.55 + (i % 4) * 0.1 });
  }
  return out;
}
