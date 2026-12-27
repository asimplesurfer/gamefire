// Dibuja la partida como un tablero de papel visto en diagonal desde arriba: cada casilla
// es una caja con su altura, la cámara mira hacia el fondo del mapa y se puede girar, y
// las figuras son carteles planos parados sobre su casilla o, las que ya la tienen, su
// pieza 3D de madera. Todo va en WebGL; encima, un lienzo 2D para lo que es cartel puro
// (barras de vida, números, chispas, vapor).
//
// Lleva su propia copia "visual" de cada unidad (posición, altura, PV, opacidad) para
// poder animar lo que las reglas ya resolvieron de golpe.

import { T, renderMap, stairDir } from './tiles.js';
import { renderWalls } from './muros.js';
import { buildTerrain, buildPiece, STRIDE } from './terreno.js';
import { PASO } from './pieza.js';
import { heightMap, BASE, hash } from './relieve.js';
import * as M from './mat4.js';
import { heightOf } from '../data/terrain.js';
import { onMap, waterAt, keyX, keyY, key } from '../core/game.js';

const FOV = (30 * Math.PI) / 180;
const PITCH = (48 * Math.PI) / 180;      // cuánto mira hacia abajo la cámara
const SIN_P = Math.sin(PITCH), COS_P = Math.cos(PITCH);
const TARGET_Y = 0.3;
// El fondo es liso y apagado, para que no compita con el tablero.
const SKY_TOP = [0.2, 0.235, 0.285], SKY_BOTTOM = [0.105, 0.125, 0.165], FOG = [0.16, 0.19, 0.235];
const TALLA = 1.05;                       // tamaño de las piezas 3D sobre el tablero
const TAU = Math.PI * 2;
const TEAM = { player: [0.31, 0.5, 0.9], ally: [0.33, 0.7, 0.48], enemy: [0.86, 0.33, 0.26] };
const TEAM_CSS = { player: '#4f80e6', ally: '#55b37b', enemy: '#db5443' };
const wait = ms => new Promise(r => setTimeout(r, ms));
const ease = t => 1 - (1 - t) * (1 - t);
const smooth = t => t * t * (3 - 2 * t);

const VS = `
attribute vec3 aPos; attribute vec2 aUv; attribute vec4 aCol;
uniform mat4 uVP; uniform mat4 uModel; uniform vec3 uFog;
varying vec2 vUv; varying vec4 vCol; varying float vFog;
void main() {
  vec4 p = uVP * (uModel * vec4(aPos, 1.0));
  gl_Position = p; vUv = aUv; vCol = aCol;
  vFog = clamp((p.w - uFog.x) * uFog.y, 0.0, 1.0) * uFog.z;
}`;

// uMode 0: papel teñido por el color del vértice. uMode 1: figura, y el "color" del
// vértice trae (destello, apagado, -, opacidad). uMode 2: pieza 3D; el "color" trae la
// normal, uLuz de dónde viene la luz (en el espacio de la pieza) y uFx el destello y el
// apagado.
const FS = `
precision mediump float;
uniform sampler2D uTex; uniform vec3 uFogCol; uniform float uAlpha; uniform float uMode; uniform vec2 uFx; uniform vec3 uLuz;
varying vec2 vUv; varying vec4 vCol; varying float vFog;
void main() {
  vec4 t = texture2D(uTex, vUv);
  vec4 c;
  if (uMode > 1.5) {
    vec3 n = normalize(vCol.xyz);
    vec3 rgb = t.rgb * (0.58 + 0.1 * n.y + 0.56 * max(0.0, dot(n, uLuz)));
    rgb = mix(rgb, vec3(1.0), uFx.x);
    float l = dot(rgb, vec3(0.3, 0.59, 0.11));
    c = vec4(mix(rgb, vec3(l) * 0.74 + vec3(0.03, 0.04, 0.07), uFx.y), 1.0);
  } else if (uMode > 0.5) {
    vec3 rgb = mix(t.rgb, vec3(t.a), vCol.r);
    float l = dot(rgb, vec3(0.3, 0.59, 0.11));
    rgb = mix(rgb, vec3(l) * 0.74 + vec3(0.03, 0.04, 0.07) * t.a, vCol.g);
    c = vec4(rgb, t.a) * vCol.a;
  } else {
    c = vec4(t.rgb * vCol.rgb, t.a) * vCol.a;
  }
  c.rgb = mix(c.rgb, uFogCol * c.a, vFog);
  gl_FragColor = c * uAlpha;
}`;

// Vértices que cambian cada cuadro.
class Batch {
  constructor(gl) { this.gl = gl; this.buf = gl.createBuffer(); this.a = new Float32Array(STRIDE * 6 * 256); this.n = 0; }
  reset() { this.n = 0; }
  v(p, u, w, c) {
    if (this.n + STRIDE > this.a.length) { const b = new Float32Array(this.a.length * 2); b.set(this.a); this.a = b; }
    const A = this.a, o = this.n;
    A[o] = p[0]; A[o + 1] = p[1]; A[o + 2] = p[2]; A[o + 3] = u; A[o + 4] = w; A[o + 5] = c[0]; A[o + 6] = c[1]; A[o + 7] = c[2]; A[o + 8] = c[3];
    this.n += STRIDE;
  }
  // esquinas en orden: arriba-izq, arriba-der, abajo-der, abajo-izq; uv = [u0, v0, u1, v1]
  quad(p0, p1, p2, p3, uv, c) {
    this.v(p0, uv[0], uv[1], c); this.v(p1, uv[2], uv[1], c); this.v(p2, uv[2], uv[3], c);
    this.v(p0, uv[0], uv[1], c); this.v(p2, uv[2], uv[3], c); this.v(p3, uv[0], uv[3], c);
  }
  tri(p0, p1, p2, uv, c) { this.v(p0, uv[0], uv[1], c); this.v(p1, uv[2], uv[1], c); this.v(p2, uv[2], uv[3], c); }
  upload() { const gl = this.gl; gl.bindBuffer(gl.ARRAY_BUFFER, this.buf); gl.bufferData(gl.ARRAY_BUFFER, this.a.subarray(0, this.n), gl.DYNAMIC_DRAW); }
  get count() { return this.n / STRIDE; }
}

export class Renderer {
  // el: { gl: lienzo del tablero, fx: lienzo 2D de encima }. sprites: lo que arma sprites.js.
  constructor(el, sprites) {
    this.canvas = el.gl;
    this.fxCanvas = el.fx;
    this.g2 = el.fx.getContext('2d');
    this.sprites = sprites;
    this.map = document.createElement('canvas');
    this.cam = { x: 0, z: 0, yaw: 0, yawTo: 0, sway: 0, zoom: 48, tx: null, tz: null, done: null };
    this.views = new Map();
    this.fx = [];
    this.pieces = [];
    this.hl = { move: null, attack: null, heal: null, danger: null, path: null, cursor: null, targets: null };
    this.speed = 1;
    this.shakeUntil = 0;
    this.flood = null;
    this.viewFallen = 0;
    this.chimneys = [];
    this.now = 0;
    this.reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    this.initGL();
    this.canvas.addEventListener('webglcontextlost', e => { e.preventDefault(); this.lost = true; });
    this.canvas.addEventListener('webglcontextrestored', () => { this.lost = false; this.initGL(); if (this.s) this.rebuild(); });
  }

  /* ---------- WebGL ---------- */

  initGL() {
    const opts = { antialias: true, alpha: false, depth: true, premultipliedAlpha: true };
    const gl = this.canvas.getContext('webgl2', opts) || this.canvas.getContext('webgl', opts);
    if (!gl) throw new Error('sin-webgl');
    this.gl = gl;
    this.gl2 = typeof WebGL2RenderingContext !== 'undefined' && gl instanceof WebGL2RenderingContext;
    this.aniso = gl.getExtension('EXT_texture_filter_anisotropic');
    this.maxTex = Math.min(4096, gl.getParameter(gl.MAX_TEXTURE_SIZE));

    const shader = (type, src) => {
      const sh = gl.createShader(type);
      gl.shaderSource(sh, src); gl.compileShader(sh);
      if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(sh));
      return sh;
    };
    const prog = gl.createProgram();
    gl.attachShader(prog, shader(gl.VERTEX_SHADER, VS));
    gl.attachShader(prog, shader(gl.FRAGMENT_SHADER, FS));
    gl.bindAttribLocation(prog, 0, 'aPos'); gl.bindAttribLocation(prog, 1, 'aUv'); gl.bindAttribLocation(prog, 2, 'aCol');
    gl.linkProgram(prog);
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(prog));
    gl.useProgram(prog);
    this.u = {};
    for (const n of ['uVP', 'uModel', 'uFog', 'uFogCol', 'uAlpha', 'uMode', 'uTex', 'uFx', 'uLuz']) this.u[n] = gl.getUniformLocation(prog, n);
    gl.uniform1i(this.u.uTex, 0);
    gl.uniform3fv(this.u.uFogCol, FOG);
    for (let i = 0; i < 3; i++) gl.enableVertexAttribArray(i);
    gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true);
    gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
    gl.depthFunc(gl.LEQUAL);

    const walls = renderWalls(2);
    this.uvw = walls.uv;
    this.texWalls = this.texture(walls.canvas);
    const h = walls.uv.hoja, du = (h.u1 - h.u0) * 0.2, dv = (h.v1 - h.v0) * 0.2;
    this.hoja = [h.u0 + du, h.v0 + dv, h.u1 - du, h.v0 + dv + (h.v1 - h.v0) * 0.35];
    this.texSprites = this.texture(this.sprites.atlas);
    this.texMap = gl.createTexture();

    // las piezas 3D: malla e índices fijos y su textura
    this.tallas = {};
    for (const [look, p] of Object.entries(this.sprites.tallas || {})) {
      const buf = gl.createBuffer(), ibuf = gl.createBuffer();
      gl.bindBuffer(gl.ARRAY_BUFFER, buf); gl.bufferData(gl.ARRAY_BUFFER, p.vert, gl.STATIC_DRAW);
      gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, ibuf); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, p.idx, gl.STATIC_DRAW);
      this.tallas[look] = { buf, ibuf, n: p.idx.length, alto: p.alto * TALLA, tex: this.texture(p.textura) };
    }

    this.bufTops = gl.createBuffer(); this.bufWalls = gl.createBuffer(); this.bufPieces = gl.createBuffer();
    this.nTops = this.nWalls = 0;
    this.over = new Batch(gl);        // lo que va apoyado sobre las casillas
    this.figs = new Batch(gl);        // las figuras
    this.back = new Batch(gl);        // el cielo
    this.identity = M.identity();
  }

  texture(canvas, tex = null) {
    const gl = this.gl, t = tex || gl.createTexture();
    gl.bindTexture(gl.TEXTURE_2D, t);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, canvas);
    const pot = n => (n & (n - 1)) === 0, mip = this.gl2 || (pot(canvas.width) && pot(canvas.height));
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, mip ? gl.LINEAR_MIPMAP_LINEAR : gl.LINEAR);
    if (mip) gl.generateMipmap(gl.TEXTURE_2D);
    if (this.aniso) gl.texParameterf(gl.TEXTURE_2D, this.aniso.TEXTURE_MAX_ANISOTROPY_EXT, 4);
    return t;
  }

  bind(buf) {
    const gl = this.gl;
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.vertexAttribPointer(0, 3, gl.FLOAT, false, STRIDE * 4, 0);
    gl.vertexAttribPointer(1, 2, gl.FLOAT, false, STRIDE * 4, 12);
    gl.vertexAttribPointer(2, 4, gl.FLOAT, false, STRIDE * 4, 20);
  }

  /* ---------- estado ---------- */

  setState(s) {
    this.s = s;
    const q = Math.max(0.5, Math.min(2, Math.floor((this.maxTex / (Math.max(s.w, s.h) * T)) * 4) / 4));
    this.q = q;
    this.map.width = Math.round(s.w * T * q);
    this.map.height = Math.round(s.h * T * q);
    this.viewFallen = s.fallen;
    this.fx.length = 0;
    this.pieces.length = 0;
    this.flood = null;
    this.rebuild();
    this.syncViews();
  }

  // repinta el papel de arriba y vuelve a armar las cajas
  rebuild() { this.repaint(); this.remesh(); }

  repaint() {
    const s = this.s;
    this.chimneys = renderMap(this.map.getContext('2d'), s, this.q, { relieve: true, grietas: true });
    this.texture(this.map, this.texMap);
  }

  remesh() {
    const gl = this.gl, s = this.s, rows = s.h - this.viewFallen;
    const t = buildTerrain(s, rows, this.uvw, this.chimneys.filter(c => c[1] < rows));
    this.H = t.H;
    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufTops); gl.bufferData(gl.ARRAY_BUFFER, t.tops, gl.STATIC_DRAW);
    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufWalls); gl.bufferData(gl.ARRAY_BUFFER, t.walls, gl.STATIC_DRAW);
    this.nTops = t.tops.length / STRIDE; this.nWalls = t.walls.length / STRIDE;
  }

  // altura a la que se para una figura en una casilla
  stand(x, y) {
    const row = this.s.tiles[y], ch = row ? row[x] : null;
    return ch == null ? 0 : heightOf(ch) + (ch === 't' ? 0.25 : 0);
  }

  // altura de la superficie de una casilla en un punto suyo (fx, fy entre 0 y 1)
  surf(x, y, fx = 0.5, fy = 0.5) {
    const s = this.s;
    if (x < 0 || y < 0 || x >= s.w || y >= s.h) return 0;
    const ch = s.tiles[y][x];
    if (ch === 't') {
      const [dx, dy] = stairDir(s, x, y, this.H);
      const a = dx > 0 ? fx : dx < 0 ? 1 - fx : dy > 0 ? fy : 1 - fy;
      return heightOf(ch) - 0.5 + 0.27 + a;
    }
    if (ch === 'a' || ch === 'o') return heightOf(ch) + 0.52;
    return y < this.H.rows ? this.H.at(x, y) : heightOf(ch);
  }

  syncViews() {
    for (const u of this.s.units) {
      this.views.set(u.id, { x: u.x, y: u.y, hy: this.stand(u.x, u.y), hp: u.hp, alpha: onMap(u) ? 1 : 0, ox: 0, oz: 0, lift: 0, flash: 0, fall: null });
    }
  }

  /* ---------- cámara ---------- */

  resize() {
    const r = this.canvas.getBoundingClientRect();
    this.dpr = Math.min(window.devicePixelRatio || 1, 2);
    this.cssW = Math.max(1, r.width);
    this.cssH = Math.max(1, r.height);
    for (const c of [this.canvas, this.fxCanvas]) {
      c.width = Math.round(this.cssW * this.dpr);
      c.height = Math.round(this.cssH * this.dpr);
    }
    this.focal = this.cssH / 2 / Math.tan(FOV / 2);       // píxeles por casilla a distancia 1
    if (!this.s) return;
    this.minZoom = 22;
    this.maxZoom = 110;
    // por defecto: unas 11 casillas a lo ancho, sin que queden diminutas
    if (!this.zoomSet) this.cam.zoom = Math.max(30, Math.min(64, this.cssH / 11, this.cssW / 10));
    this.clamp();
    this.updateCamera(0, 0);
  }

  setZoom(z) {
    this.cam.zoom = Math.max(this.minZoom, Math.min(this.maxZoom, z));
    this.zoomSet = true;
    this.clamp();
  }
  zoomStep(dir) { this.setZoom(this.cam.zoom * (dir > 0 ? 1.15 : 1 / 1.15)); }

  // gira la cámara un cuarto de vuelta
  rotateStep(dir) { this.cam.yawTo += (dir * Math.PI) / 2; }

  // Para el teclado: a qué dirección del mapa corresponde "arriba" y "derecha" en pantalla.
  screenDirs() {
    const k = ((Math.round(this.cam.yawTo / (Math.PI / 2)) % 4) + 4) % 4;
    return { up: [[0, -1], [1, 0], [0, 1], [-1, 0]][k], right: [[1, 0], [0, 1], [-1, 0], [0, -1]][k] };
  }

  // media extensión, en casillas, de lo que la pantalla cubre del suelo
  extent() {
    const hx = this.cssW / this.cam.zoom / 2, hz = this.cssH / (this.cam.zoom * SIN_P) / 2;
    const c = Math.abs(Math.cos(this.cam.yaw)), sn = Math.abs(Math.sin(this.cam.yaw));
    return [c * hx + sn * hz, sn * hx + c * hz];
  }

  bounds() {
    const [ex, ez] = this.extent(), w = this.s.w, rows = this.s.h - this.viewFallen;
    const span = (size, e, lo, hi) => (2 * e >= size + lo + hi ? [(size + hi - lo) / 2, (size + hi - lo) / 2] : [e - lo, size - e + hi]);
    const [minX, maxX] = span(w, ex, 3.2, 3.2), [minZ, maxZ] = span(rows, ez, 2.6, 3.4);
    return { minX, maxX, minZ, maxZ };
  }

  clamp() {
    const b = this.bounds();
    this.cam.x = Math.max(b.minX, Math.min(b.maxX, this.cam.x));
    this.cam.z = Math.max(b.minZ, Math.min(b.maxZ, this.cam.z));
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
    const c = Math.cos(this.cam.yaw), sn = Math.sin(this.cam.yaw);
    const r = -dxCss / this.cam.zoom, f = dyCss / (this.cam.zoom * SIN_P);
    this.cam.x += c * r + sn * f;
    this.cam.z += sn * r - c * f;
    this.clamp();
  }

  // Mueve la cámara hasta centrar una casilla. Si ya se ve con margen, no hace nada.
  focus(x, y, force = false) {
    if (!force) {
      const [px, py] = this.project(x + 0.5, this.surf(x, y), y + 0.5);
      const mx = Math.min(this.cssW * 0.2, this.cam.zoom * 2), my = Math.min(this.cssH * 0.25, this.cam.zoom * 3);
      if (px > mx && px < this.cssW - mx && py > my && py < this.cssH - my) return Promise.resolve();
    }
    const b = this.bounds();
    const tx = Math.max(b.minX, Math.min(b.maxX, x + 0.5)), tz = Math.max(b.minZ, Math.min(b.maxZ, y + 0.5));
    if (Math.abs(tx - this.cam.x) + Math.abs(tz - this.cam.z) < 0.05) return Promise.resolve();
    this.stopGlide();
    return new Promise(res => { this.cam.tx = tx; this.cam.tz = tz; this.cam.done = res; });
  }

  // Paseo lento por el mapa, para la pantalla de título.
  title(now) {
    const b = this.bounds();
    this.cam.z = b.minZ + (b.maxZ - b.minZ) * (0.5 - 0.5 * Math.cos(now / 9000));
    this.cam.sway = 0.16 * Math.sin(now / 6500);
  }

  updateCamera(sx, sz) {
    const cam = this.cam, yaw = cam.yaw + cam.sway;
    const f = [COS_P * Math.sin(yaw), -SIN_P, -COS_P * Math.cos(yaw)];
    const d = this.focal / cam.zoom;
    const target = [cam.x + sx, TARGET_Y, cam.z + sz];
    const eye = [target[0] - f[0] * d, target[1] - f[1] * d, target[2] - f[2] * d];
    const view = M.lookAt(eye, target);
    const proj = M.perspective(FOV, this.cssW / this.cssH, Math.max(0.5, d * 0.3), d * 3 + 70);
    this.vp = M.multiply(proj, view.m);
    this.eye = eye; this.fwd = view.forward; this.right = view.right; this.up = view.up; this.dist = d;
    this.sideX = Math.cos(yaw); this.sideZ = Math.sin(yaw);   // "derecha" de la pantalla, sobre el suelo
  }

  // punto del mundo -> [x, y] en píxeles CSS, y a qué distancia queda de la cámara
  project(x, y, z) {
    const p = M.project(this.vp, x, y, z);
    return [(p[0] / p[3] * 0.5 + 0.5) * this.cssW, (0.5 - p[1] / p[3] * 0.5) * this.cssH, p[3]];
  }

  // Casilla bajo un punto de la pantalla: sigue el rayo hasta que toca una caja.
  pick(cx, cy) {
    const tan = Math.tan(FOV / 2), nx = ((cx / this.cssW) * 2 - 1) * tan * (this.cssW / this.cssH), ny = (1 - (cy / this.cssH) * 2) * tan;
    const d = [0, 1, 2].map(i => this.fwd[i] + this.right[i] * nx + this.up[i] * ny), o = this.eye;
    if (d[1] >= -1e-4) return [-1, -1];
    const t0 = Math.max(0, (2.4 - o[1]) / d[1]), t1 = (-0.02 - o[1]) / d[1];
    const s = this.s, rows = s.h - this.viewFallen;
    let px = 0, pz = 0;
    for (let t = t0; t <= t1; t += 0.02) {
      px = o[0] + d[0] * t; pz = o[2] + d[2] * t;
      const x = Math.floor(px), y = Math.floor(pz);
      if (x < 0 || y < 0 || x >= s.w || y >= rows) continue;
      if (o[1] + d[1] * t <= this.surf(x, y, px - x, pz - y)) return [x, y];
    }
    return [Math.floor(px), Math.floor(pz)];
  }

  // Casilla que el jugador quiso tocar. Si el dedo cae sobre una figura y la casilla de
  // atrás no dice nada (no está resaltada ni ocupada), vale la casilla de la figura.
  tileAtCss(cx, cy) {
    const [x, y] = this.pick(cx, cy), s = this.s, hl = this.hl, k = key(x, y);
    const inside = x >= 0 && y >= 0 && x < s.w && y < s.h - this.viewFallen;
    if (inside && ((hl.move && hl.move.has(k)) || (hl.attack && hl.attack.has(k)) || (hl.heal && hl.heal.has(k))
      || (hl.targets && hl.targets.some(t => t[0] === x && t[1] === y)) || s.units.some(u => onMap(u) && u.x === x && u.y === y))) return [x, y];
    let best = null, bestW = Infinity;
    for (const u of s.units) {
      const v = this.views.get(u.id);
      if (!onMap(u) || !v || v.alpha <= 0) continue;
      const [px, py, w] = this.project(v.x + 0.5, v.hy, v.y + 0.5), ppu = this.focal / w, f = this.frame(u);
      if (Math.abs(cx - px) < 0.27 * ppu && cy < py + 0.06 * ppu && cy > py - f.h * 0.94 * ppu && w < bestW) { best = u; bestW = w; }
    }
    return best ? [best.x, best.y] : [x, y];
  }

  // Dónde poner un cartel sobre la figura de una casilla: [x, y de arriba de la cabeza, tamaño de la casilla].
  cssOfTile(x, y) {
    const [px, py, w] = this.project(x + 0.5, this.stand(x, y), y + 0.5), ppu = this.focal / w;
    return [px, py - 1.35 * ppu, ppu];
  }

  frame(u) { return this.sprites.frames[u.look] || this.sprites.frames[u.cls] || this.sprites.frames.civilA; }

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
      const [x0, y0] = path[i - 1], [x1, y1] = path[i], h0 = this.stand(x0, y0), h1 = this.stand(x1, y1);
      const hop = Math.abs(h1 - h0) > 0.05 ? 0.16 : 0;     // un saltito al cambiar de nivel
      v.face = Math.atan2(x1 - x0, y1 - y0);               // mira hacia donde pisa
      await this.tween(msPerTile * (hop ? 1.5 : 1), t => {
        v.x = x0 + (x1 - x0) * t; v.y = y0 + (y1 - y0) * t;
        v.hy = h0 + (h1 - h0) * smooth(t) + hop * Math.sin(Math.PI * t);
      });
    }
    v.face = null;
    if (path.length) this.place(id, path[path.length - 1][0], path[path.length - 1][1]);
  }

  place(id, x, y) { const v = this.views.get(id); v.x = x; v.y = y; v.hy = this.stand(x, y); }

  // la cabeza de una figura, en el mundo
  head(v) { return [v.x + 0.5, v.hy + 1.3 / COS_P, v.y + 0.5]; }

  number(v, text, color) { const [x, y, z] = this.head(v); this.fx.push({ type: 'num', x, y, z, text, color, t0: performance.now(), dur: 800 / this.speed }); }

  sparks(v, color, n = 7) {
    for (let i = 0; i < n; i++) {
      const a = Math.random() * Math.PI * 2, sp = 0.0012 + Math.random() * 0.002;
      this.fx.push({ type: 'dot', x: v.x + 0.5, y: v.hy + 0.9, z: v.y + 0.5, vx: Math.cos(a) * sp, vy: 0.001 + Math.random() * 0.002, vz: Math.sin(a) * sp, color, t0: performance.now(), dur: 420, size: 0.07, spin: Math.random() * 3 });
    }
  }

  puff(x, y, z, n = 6, spread = 0.25) {
    for (let i = 0; i < n; i++) {
      this.fx.push({ type: 'puff', x: x + (Math.random() - 0.5) * spread, y, z: z + (Math.random() - 0.5) * spread, vx: (Math.random() - 0.5) * 0.0002, vy: 0.0005 + Math.random() * 0.0005, vz: 0, t0: performance.now() + i * 40, dur: 1400 + Math.random() * 600, size: 0.09 + Math.random() * 0.08, spin: Math.random() * 3 });
    }
  }

  async animStrike(ev, from, to) {
    const a = this.views.get(from.id), d = this.views.get(to.id);
    const dx = Math.sign(d.x - a.x) * 0.28, dz = Math.sign(d.y - a.y) * 0.28;
    await this.tween(110, t => { a.ox = dx * ease(t); a.oz = dz * ease(t); });
    if (ev.hit) {
      d.flash = performance.now() + 130;
      d.hp = ev.hp;
      this.number(d, '-' + ev.dmg, ev.dmg === 0 ? '#d8d2c4' : '#ffd9c9');
      this.sparks(d, ev.dmg === 0 ? '#d8d2c4' : '#ffe7a3');
      if (ev.dmg >= 8) this.shake(140);
    } else this.number(d, 'falla', '#dbe6ec');
    await this.tween(150, t => { a.ox = dx * (1 - t); a.oz = dz * (1 - t); });
    a.ox = a.oz = 0;
    await this.pause(120);
  }

  async animDie(id) {
    const v = this.views.get(id);
    v.flash = performance.now() + 160;
    await this.tween(420, t => { v.alpha = 1 - t; v.lift = 0.15 * t; });
    v.alpha = 0; v.lift = 0;
  }

  async animEscape(id) {
    const v = this.views.get(id);
    await this.tween(360, t => { v.alpha = 1 - t; v.lift = 0.55 * t; });
    v.alpha = 0; v.lift = 0;
  }

  async animHeal(id, amount, hp) {
    const v = this.views.get(id);
    v.hp = hp;
    this.number(v, '+' + amount, '#a8f0bf');
    this.sparks(v, '#a8f0bf', 9);
    await this.pause(380);
  }

  async animOpen(x, y) {
    this.rebuild();
    this.puff(x + 0.5, 0.5, y + 0.5, 8, 0.7);
    this.shake(120);
    await this.pause(320);
  }

  // el agua no se dibuja hasta que arranca animFlood
  holdFlood() { this.flood = { t0: Infinity, dur: 1 }; }

  async animFlood() {
    this.rebuild();
    this.flood = { t0: performance.now(), dur: (this.reduced ? 1 : 1500) / this.speed };
    this.shake(900);
    for (const [x, y, dir] of this.spouts()) this.puff(x + 0.5 + dir * 0.7, 0.9, y + 0.5, 14, 0.7);
    await this.pause(1500);
    this.flood = null;
  }

  // bocas del acueducto que quedan en pie: [x, y, hacia dónde tiran (+1 este, -1 oeste)]
  spouts() {
    const s = this.s, out = [], rows = s.h - this.viewFallen;
    const walk = (x, y) => x >= 0 && x < s.w && heightOf(s.tiles[y][x]) < 0.3 && !'#sDao'.includes(s.tiles[y][x]);
    for (let y = 0; y < rows; y++) for (let x = 0; x < s.w; x++) {
      if (s.tiles[y][x] === 'o') out.push([x, y, walk(x + 1, y) || !walk(x - 1, y) ? 1 : -1]);
    }
    return out;
  }

  async animPush(list) {
    await Promise.all(list.map(ev => {
      const v = this.views.get(ev.id);
      const y0 = ev.from[1], y1 = ev.to[1], h0 = this.stand(ev.from[0], y0), h1 = this.stand(ev.to[0], y1);
      return this.tween(520, t => { v.y = y0 + (y1 - y0) * ease(t); v.hy = h0 + (h1 - h0) * ease(t); }).then(() => {
        v.y = y1; v.hy = h1; v.hp = ev.hp;
        if (ev.swept) { v.flash = performance.now() + 140; this.sparks(v, '#c8ecf8', 8); }
      });
    }));
    await this.pause(250);
  }

  // Las filas se sueltan casilla a casilla, con lo que tengan encima.
  async animCollapse(rows, victims) {
    const s = this.s, gl = this.gl;
    this.shake(650);
    await this.pause(420);
    const t0 = performance.now(), data = [], dur = 1000 / this.speed;
    this.pieces.length = 0;
    for (const y of rows) {
      for (let x = 0; x < s.w; x++) {
        const p = buildPiece(s, this.H, x, y, this.uvw, this.chimneys);
        const delay = (hash(x, y, 31) * 380 + (rows[0] - y) * 160) / this.speed;
        const piece = { t0: t0 + delay, dur, center: p.center, rx: (hash(x, y, 32) - 0.5) * 1.6, rz: (hash(x, y, 33) - 0.5) * 1.6 };
        piece.top0 = data.length / STRIDE; data.push(...p.tops); piece.topN = p.tops.length / STRIDE;
        piece.wall0 = data.length / STRIDE; data.push(...p.walls); piece.wallN = p.walls.length / STRIDE;
        this.pieces.push(piece);
        for (const id of victims) {
          const u = s.units.find(o => o.id === id);
          if (u.x === x && u.y === y) this.views.get(id).fall = { t0: t0 + delay, dur };
        }
      }
    }
    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufPieces);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(data), gl.DYNAMIC_DRAW);
    this.viewFallen += rows.length;
    this.remesh();                       // las cajas que quedan; el papel de arriba se repinta al final
    await this.pause(1350);
    for (const id of victims) { const v = this.views.get(id); v.alpha = 0; v.fall = null; }
    this.pieces.length = 0;
    this.rebuild();
    this.clamp();
  }

  /* ---------- dibujo ---------- */

  draw(now) {
    const s = this.s, gl = this.gl;
    if (!s || this.lost || !this.cssW) return;
    this.now = now;
    const cam = this.cam;
    if (cam.tx !== null) {
      cam.x += (cam.tx - cam.x) * 0.2; cam.z += (cam.tz - cam.z) * 0.2;
      if (Math.abs(cam.tx - cam.x) + Math.abs(cam.tz - cam.z) < 0.03 || this.reduced) {
        cam.x = cam.tx; cam.z = cam.tz;
        this.stopGlide();
      }
    }
    if (cam.yaw !== cam.yawTo) {
      cam.yaw += (cam.yawTo - cam.yaw) * (this.reduced ? 1 : 0.16);
      if (Math.abs(cam.yawTo - cam.yaw) < 0.002) cam.yaw = cam.yawTo;
      this.clamp();
    }
    let sx = 0, sz = 0;
    if (now < this.shakeUntil) { sx = (Math.random() - 0.5) * 0.12; sz = (Math.random() - 0.5) * 0.12; }
    this.updateCamera(sx, sz);

    gl.viewport(0, 0, this.canvas.width, this.canvas.height);
    gl.clearColor(FOG[0], FOG[1], FOG[2], 1);
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    gl.uniform1f(this.u.uAlpha, 1);
    gl.uniform1f(this.u.uMode, 0);
    gl.uniformMatrix4fv(this.u.uModel, false, this.identity);
    gl.activeTexture(gl.TEXTURE0);

    this.drawSky();

    // el tablero
    gl.enable(gl.DEPTH_TEST); gl.depthMask(true); gl.disable(gl.BLEND);
    gl.uniformMatrix4fv(this.u.uVP, false, this.vp);
    gl.uniform3f(this.u.uFog, this.dist + 3, 1 / 30, 0.5);
    gl.bindTexture(gl.TEXTURE_2D, this.texMap); this.bind(this.bufTops); gl.drawArrays(gl.TRIANGLES, 0, this.nTops);
    gl.bindTexture(gl.TEXTURE_2D, this.texWalls); this.bind(this.bufWalls); gl.drawArrays(gl.TRIANGLES, 0, this.nWalls);
    this.drawPieces(now);
    this.stepPieces(now);
    const units = this.visibleUnits(now);
    this.drawTallas(units, now);

    // lo apoyado en el suelo y las figuras
    this.over.reset();
    this.addWater(now);
    this.addDoomed(now);
    this.addHighlights(now);
    for (const it of units) this.addToken(it);
    gl.enable(gl.BLEND); gl.depthMask(false);
    gl.uniformMatrix4fv(this.u.uModel, false, this.identity);
    gl.uniform1f(this.u.uAlpha, 1);
    if (this.over.count) { this.over.upload(); gl.bindTexture(gl.TEXTURE_2D, this.texWalls); this.bind(this.over.buf); gl.drawArrays(gl.TRIANGLES, 0, this.over.count); }

    this.figs.reset();
    for (const it of units) this.addFigure(it, now);
    if (this.figs.count) {
      gl.uniform1f(this.u.uMode, 1);
      this.figs.upload(); gl.bindTexture(gl.TEXTURE_2D, this.texSprites); this.bind(this.figs.buf); gl.drawArrays(gl.TRIANGLES, 0, this.figs.count);
      gl.uniform1f(this.u.uMode, 0);
    }
    gl.depthMask(true); gl.disable(gl.BLEND);

    this.drawOverlay(units, now);
    this.ambient(now);
  }

  drawSky() {
    const gl = this.gl, b = this.back, uv = [this.hoja[0], this.hoja[1], this.hoja[0], this.hoja[1]];
    gl.disable(gl.DEPTH_TEST); gl.disable(gl.BLEND);
    gl.uniformMatrix4fv(this.u.uVP, false, this.identity);
    gl.uniform3f(this.u.uFog, 0, 0, 0);
    b.reset();
    const top = [...SKY_TOP, 1], bot = [...SKY_BOTTOM, 1];
    b.v([-1, 1, 0], uv[0], uv[1], top); b.v([1, 1, 0], uv[0], uv[1], top); b.v([1, -1, 0], uv[0], uv[1], bot);
    b.v([-1, 1, 0], uv[0], uv[1], top); b.v([1, -1, 0], uv[0], uv[1], bot); b.v([-1, -1, 0], uv[0], uv[1], bot);
    b.upload(); gl.bindTexture(gl.TEXTURE_2D, this.texWalls); this.bind(b.buf); gl.drawArrays(gl.TRIANGLES, 0, 6);
  }

  drawPieces(now) {
    if (!this.pieces.length) return;
    const gl = this.gl;
    gl.enable(gl.BLEND);
    this.bind(this.bufPieces);
    for (const p of this.pieces) {
      const t = (now - p.t0) / p.dur;
      if (t >= 1) continue;
      const k = Math.max(0, t), fall = k * k * 9;
      gl.uniformMatrix4fv(this.u.uModel, false, M.tumble(p.center[0], p.center[1], p.center[2], 0, -fall, 0, p.rx * k, p.rz * k));
      gl.uniform1f(this.u.uAlpha, 1 - k * k * k);
      gl.bindTexture(gl.TEXTURE_2D, this.texMap); gl.drawArrays(gl.TRIANGLES, p.top0, p.topN);
      gl.bindTexture(gl.TEXTURE_2D, this.texWalls); gl.drawArrays(gl.TRIANGLES, p.wall0, p.wallN);
    }
    gl.disable(gl.BLEND);
    gl.uniform1f(this.u.uAlpha, 1);
    gl.uniformMatrix4fv(this.u.uModel, false, this.identity);
  }

  // Las piezas 3D: sólidas, antes que todo lo transparente. Cada una mira hacia donde
  // camina o hacia quien ataca (u.dir), y gira sobre su peana para darse vuelta. La luz
  // les llega siempre desde arriba y a la izquierda de la cámara.
  drawTallas(units, now) {
    const gl = this.gl, s = this.s, cy = Math.cos(this.cam.yaw), sy = Math.sin(this.cam.yaw);
    const L = [-0.5 * cy - 0.48 * sy, 0.72, -0.5 * sy + 0.48 * cy];
    let alguna = false;
    for (const { u, v, x, y, z, alpha } of units) {
      const t = this.tallas[u.look];
      if (!t) continue;
      if (!alguna) {
        alguna = true;
        gl.uniform1f(this.u.uMode, 2);
      }
      const d = u.dir || [0, 1], meta = v.face ?? Math.atan2(d[0], d[1]);
      if (v.yaw === undefined || this.reduced) v.yaw = meta;
      else {
        v.yaw += ((((meta - v.yaw) % TAU) + TAU * 1.5) % TAU - Math.PI) * 0.24;
        if (v.yaw > Math.PI) v.yaw -= TAU; else if (v.yaw < -Math.PI) v.yaw += TAU;
      }
      const down = u.stun > 0 && onMap(u), mine = u.team === s.phase, tilt = down ? 0.62 : 0;
      const bob = v.held ? 0.03 * Math.sin(now / 380) : !down && mine && !u.acted && !v.fall && !this.reduced ? 0.022 + 0.022 * Math.sin(now / 300 + hash(u.x, u.y, 50) * 6) : 0;
      const m = M.pose(x, y + v.lift + bob + (down ? 0.1 : 0.012), z, v.yaw, tilt, TALLA, v.lx || 0, v.lz || 0, t.alto * 0.85);
      gl.uniformMatrix4fv(this.u.uModel, false, m);
      // la luz, llevada al espacio de la pieza
      gl.uniform3f(this.u.uLuz, (m[0] * L[0] + m[1] * L[1] + m[2] * L[2]) / TALLA, (m[4] * L[0] + m[5] * L[1] + m[6] * L[2]) / TALLA, (m[8] * L[0] + m[9] * L[1] + m[10] * L[2]) / TALLA);
      gl.uniform2f(this.u.uFx, now < v.flash ? 1 : 0, u.acted && u.team === 'player' && s.phase === 'player' ? 1 : 0);
      gl.uniform1f(this.u.uAlpha, alpha);
      if (alpha < 1) gl.enable(gl.BLEND); else gl.disable(gl.BLEND);
      gl.bindTexture(gl.TEXTURE_2D, t.tex);
      gl.bindBuffer(gl.ARRAY_BUFFER, t.buf);
      gl.vertexAttribPointer(0, 3, gl.FLOAT, false, PASO * 4, 0);
      gl.vertexAttribPointer(1, 2, gl.FLOAT, false, PASO * 4, 12);
      gl.vertexAttribPointer(2, 3, gl.FLOAT, false, PASO * 4, 20);
      gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, t.ibuf);
      gl.drawElements(gl.TRIANGLES, t.n, gl.UNSIGNED_SHORT, 0);
    }
    if (!alguna) return;
    gl.disable(gl.BLEND);
    gl.uniform1f(this.u.uMode, 0);
    gl.uniform1f(this.u.uAlpha, 1);
    gl.uniformMatrix4fv(this.u.uModel, false, this.identity);
  }

  /* ---------- la pieza en la mano ---------- */

  isPiece(u) { return !!this.tallas[u.look]; }
  isHeld(id) { const v = this.views.get(id); return !!(v && v.held); }

  // Levanta una pieza 3D y la lleva flotando sobre la casilla (x, y), como si se la
  // tuviera agarrada de la cabeza. face: hacia dónde quedaría mirando si se la suelta ahí.
  hold(id, x, y, face = null) {
    const v = this.views.get(id);
    v.gen = (v.gen || 0) + 1;
    if (v.held) Object.assign(v.held, { x, y, face });
    else { v.held = { x, y, face }; v.vx = v.vy = 0; }
  }

  // La suelta sobre (x, y): termina de llegar, cae y da un rebote corto.
  async drop(id, x, y) {
    const v = this.views.get(id);
    if (!v.held) return this.place(id, x, y);
    const gen = ++v.gen, mia = () => v.gen === gen, t0 = performance.now();
    v.held.x = x; v.held.y = y;
    while (!this.reduced && mia() && Math.hypot(v.x - x, v.y - y) > 0.06 && performance.now() - t0 < 500) await new Promise(requestAnimationFrame);
    if (!mia()) return;
    v.held = null; v.face = null;
    const x0 = v.x, y0 = v.y, l0 = v.lift, h0 = v.hy, h1 = this.stand(x, y);
    await this.tween(140, t => { if (mia()) { v.x = x0 + (x - x0) * t; v.y = y0 + (y - y0) * t; v.lift = l0 * (1 - t * t); v.hy = h0 + (h1 - h0) * t; } });
    if (!mia()) return;
    this.place(id, x, y); v.lift = 0;
    for (let i = 0; i < 6 && !this.reduced; i++) {          // el polvo del golpe, alrededor de la peana
      const a = (i / 6) * TAU + Math.random(), sp = 0.0011 + Math.random() * 0.0008;
      this.fx.push({ type: 'dot', x: x + 0.5 + Math.cos(a) * 0.3, y: h1 + 0.05, z: y + 0.5 + Math.sin(a) * 0.3, vx: Math.cos(a) * sp, vy: 0.0004, vz: Math.sin(a) * sp, color: '#d9d0bd', t0: performance.now(), dur: 320, size: 0.05, spin: Math.random() * 3 });
    }
    await this.tween(130, t => { if (mia()) v.lift = 0.05 * Math.sin(Math.PI * t); });
    if (mia()) v.lift = 0;
  }

  // Un paso de la física de las piezas: la que está en la mano sigue a su casilla con un
  // resorte y se inclina hacia donde va, más cuanto más rápido; al frenar, se balancea.
  stepPieces(now) {
    const f = Math.min(3, (now - (this.lastStep || now)) / 16.7);
    this.lastStep = now;
    for (const u of this.s.units) {
      if (!this.tallas[u.look]) continue;
      const v = this.views.get(u.id), h = v && v.held;
      if (!v || (!h && !v.lx && !v.lz)) continue;
      let tx = 0, tz = 0;
      if (h) {
        if (this.reduced) { v.x = h.x; v.y = h.y; v.vx = v.vy = 0; }
        else {
          v.vx += ((h.x - v.x) * 0.06 - v.vx * 0.4) * f; v.vy += ((h.y - v.y) * 0.06 - v.vy * 0.4) * f;
          v.x += v.vx * f; v.y += v.vy * f;
          const m = Math.hypot(v.vx, v.vy) * 3.4, k = m > 0.5 ? 0.5 / m : 1;
          tx = v.vx * 3.4 * k; tz = v.vy * 3.4 * k;
        }
        const piso = Math.max(this.stand(Math.round(v.x), Math.round(v.y)), this.stand(h.x, h.y));
        v.hy += (piso - v.hy) * Math.min(1, 0.3 * f);
        v.lift += (0.42 - v.lift) * Math.min(1, 0.22 * f);
        v.face = h.face;
      }
      if (this.reduced) { v.lx = v.lz = v.lvx = v.lvz = 0; continue; }
      v.lvx = (v.lvx || 0) + ((tx - (v.lx || 0)) * 0.13 - (v.lvx || 0) * 0.26) * f;
      v.lvz = (v.lvz || 0) + ((tz - (v.lz || 0)) * 0.13 - (v.lvz || 0) * 0.26) * f;
      v.lx = (v.lx || 0) + v.lvx * f; v.lz = (v.lz || 0) + v.lvz * f;
      if (!h && Math.abs(v.lx) + Math.abs(v.lz) + Math.abs(v.lvx) + Math.abs(v.lvz) < 0.002) v.lx = v.lz = v.lvx = v.lvz = 0;
    }
  }

  // Las figuras a la vista, de la más lejana a la más cercana.
  visibleUnits(now) {
    const out = [];
    for (const u of this.s.units) {
      const v = this.views.get(u.id);
      if (!v || v.alpha <= 0) continue;
      let alpha = v.alpha, drop = 0;
      if (v.fall) {
        const t = (now - v.fall.t0) / v.fall.dur;
        if (t >= 1) continue;
        if (t > 0) { drop = t * t * 9; alpha *= 1 - t * t * t; }
      }
      const x = v.x + 0.5 + v.ox, y = v.hy - drop, z = v.y + 0.5 + v.oz;
      const depth = (x - this.eye[0]) * this.fwd[0] + (y - this.eye[1]) * this.fwd[1] + (z - this.eye[2]) * this.fwd[2];
      out.push({ u, v, x, y, z, alpha, depth });
    }
    return out.sort((a, b) => b.depth - a.depth);
  }

  /* ---------- lo apoyado en las casillas ---------- */

  // polígono apoyado sobre una casilla; pts en coordenadas de la casilla (0 a 1)
  lay(x, y, pts, lift, c) {
    const p = pts.map(([fx, fy]) => [x + fx, this.surf(x, y, Math.max(0, Math.min(1, fx)), Math.max(0, Math.min(1, fy))) + lift, y + fy]);
    if (p.length === 4) this.over.quad(p[0], p[1], p[2], p[3], this.hoja, c);
    else for (let i = 1; i < p.length - 1; i++) this.over.tri(p[0], p[i], p[i + 1], this.hoja, c);
  }

  rect(x, y, x0, y0, x1, y1, lift, c) { this.lay(x, y, [[x0, y0], [x1, y0], [x1, y1], [x0, y1]], lift, c); }

  addWater(now) {
    const s = this.s, rows = s.h - this.viewFallen;
    if (s.flood.turns <= 0) return;
    const f = s.flood, y0 = f.deep.y0, y1 = f.shallow.y1;
    const prog = this.flood ? Math.min(1, (now - this.flood.t0) / this.flood.dur) : 1;
    if (prog <= 0) return;
    for (let y = y0; y <= Math.min(y1, rows - 1); y++) {
      if ((y - y0) / (y1 - y0 + 1) > prog) break;
      for (let x = 0; x < s.w; x++) {
        const d = waterAt(s, x, y);
        if (!d) continue;
        const lift = d === 2 ? 0.1 : 0.05;
        this.rect(x, y, 0, 0, 1, 1, lift, d === 2 ? [0.22, 0.56, 0.76, 0.66] : [0.32, 0.66, 0.84, 0.4]);
        for (let i = 0; i < 3; i++) {                       // pliegues de luz que corren con el agua
          const off = ((now / (d === 2 ? 700 : 1400) + hash(x, y, 40 + i)) % 1), sx = 0.1 + i * 0.3 + hash(x, y, 43 + i) * 0.08;
          this.lay(x, y, [[sx, off], [sx + 0.2, off], [sx + 0.16, Math.min(1, off + 0.07)], [sx + 0.04, Math.min(1, off + 0.07)]], lift + 0.006, [0.86, 0.95, 0.99, d === 2 ? 0.7 : 0.45]);
        }
      }
    }
    // chorros de los aliviaderos: una lámina que cae de la boca a la calle
    for (const [x, y, dir] of this.spouts()) {
      const top = heightOf('o') + 0.2, mx = x + 0.5 + dir * 0.63, o = this.over, c = [0.78, 0.92, 0.98, 0.86];
      const p = k => [mx + dir * (0.05 + 0.42 * k * k), top - (top - 0.1) * k, 0];
      for (let i = 0; i < 4; i++) {
        const a = p(i / 4), b = p((i + 1) / 4), w = 0.15 + i * 0.03, wb = 0.15 + (i + 1) * 0.03;
        o.quad([a[0], a[1], y + 0.5 - w], [a[0], a[1], y + 0.5 + w], [b[0], b[1], y + 0.5 + wb], [b[0], b[1], y + 0.5 - wb], this.hoja, i % 2 ? c : [0.9, 0.97, 1, 0.9]);
      }
      const fx = mx + dir * 0.47, r = 0.24 + 0.03 * Math.sin(now / 90);
      const foam = [];
      for (let i = 0; i < 6; i++) foam.push([fx + Math.cos(i * 1.047) * r, 0.13, y + 0.5 + Math.sin(i * 1.047) * r]);
      for (let i = 1; i < 5; i++) o.tri(foam[0], foam[i], foam[i + 1], this.hoja, [1, 1, 1, 0.8]);
    }
  }

  addDoomed(now) {
    const s = this.s, rows = s.h - this.viewFallen, pulse = 0.2 + 0.1 * Math.sin(now / 260);
    for (let y = Math.max(0, rows - s.fallPerTurn); y < rows; y++) {
      for (let x = 0; x < s.w; x++) this.rect(x, y, 0, 0, 1, 1, 0.012, [0.84, 0.27, 0.13, pulse]);
    }
  }

  addHighlights(now) {
    const hl = this.hl;
    const fill = (set, c, edge) => {
      if (!set) return;
      for (const k of set) {
        const x = keyX(k), y = keyY(k);
        this.rect(x, y, 0.04, 0.04, 0.96, 0.96, 0.016, c);
        if (edge) {
          this.rect(x, y, 0.04, 0.04, 0.96, 0.09, 0.019, edge); this.rect(x, y, 0.04, 0.91, 0.96, 0.96, 0.019, edge);
          this.rect(x, y, 0.04, 0.09, 0.09, 0.91, 0.019, edge); this.rect(x, y, 0.91, 0.09, 0.96, 0.91, 0.019, edge);
        }
      }
    };
    fill(hl.danger, [0.89, 0.29, 0.2, 0.2], [0.89, 0.29, 0.2, 0.34]);
    fill(hl.attack, [0.91, 0.31, 0.24, 0.36], [1, 0.7, 0.62, 0.62]);
    fill(hl.move, [0.27, 0.5, 0.98, 0.36], [0.72, 0.84, 1, 0.66]);
    fill(hl.heal, [0.35, 0.8, 0.51, 0.36], [0.74, 0.97, 0.8, 0.66]);

    if (hl.path && hl.path.length > 1) {
      const c = [1, 0.96, 0.78, 0.96], w = 0.07;
      for (let i = 1; i < hl.path.length; i++) {
        const [x0, y0] = hl.path[i - 1], [x1, y1] = hl.path[i], dx = x1 - x0, dy = y1 - y0;
        // media tira en cada casilla, cada una a su altura
        for (const [x, y, a, b] of [[x0, y0, 0, 0.5], [x1, y1, -0.5, 0]]) {
          const ax = 0.5 + dx * a, ay = 0.5 + dy * a, bx = 0.5 + dx * b, by = 0.5 + dy * b;
          this.rect(x, y, Math.min(ax, bx) - w, Math.min(ay, by) - w, Math.max(ax, bx) + w, Math.max(ay, by) + w, 0.024, c);
        }
      }
      const [ex, ey] = hl.path[hl.path.length - 1];
      this.lay(ex, ey, [[0.5, 0.3], [0.7, 0.5], [0.5, 0.7], [0.3, 0.5]], 0.027, c);
    }
    if (hl.targets) {
      const r = 0.05 + 0.03 * ((Math.floor(now / 180) % 3));
      for (const [x, y] of hl.targets) this.corners(x, y, r, [1, 0.95, 0.76, 1]);
    }
    if (hl.cursor) this.corners(hl.cursor[0], hl.cursor[1], 0.02, [0.95, 0.82, 0.48, 1]);
  }

  // cuatro esquineros de papel alrededor de una casilla
  corners(x, y, inset, c) {
    const l = 0.3, w = 0.08, dark = [0.07, 0.09, 0.16, 0.9], a = inset, b = 1 - inset;
    for (const [cx, cy, sx, sy] of [[a, a, 1, 1], [b, a, -1, 1], [a, b, 1, -1], [b, b, -1, -1]]) {
      for (const [col, g, lift] of [[dark, 0.02, 0.03], [c, 0, 0.034]]) {
        const X = (p, q) => [Math.min(cx + sx * p, cx + sx * q), Math.max(cx + sx * p, cx + sx * q)];
        const Y = (p, q) => [Math.min(cy + sy * p, cy + sy * q), Math.max(cy + sy * p, cy + sy * q)];
        const [x0, x1] = X(-g, l + g), [y0, y1] = Y(-g, w + g), [x2, x3] = X(-g, w + g), [y2, y3] = Y(-g, l + g);
        this.rect(x, y, x0, y0, x1, y1, lift, col);
        this.rect(x, y, x2, y2, x3, y3, lift, col);
      }
    }
  }

  // la ficha del bando bajo cada figura: un hexágono de papel, y su sombra
  addToken({ u, v, x, y, z, alpha }) {
    if (v.fall) return;
    const o = this.over, base = v.hy + 0.02, t = TEAM[u.team];
    if (this.tallas[u.look]) {
      // bajo una pieza 3D, solo un anillo fino y brillante del color del bando, con un halo
      const aro = (r0, r1, yy, c) => {
        for (let i = 0; i < 32; i++) {
          const a0 = (i / 32) * TAU, a1 = ((i + 1) / 32) * TAU, c0 = Math.cos(a0), s0 = Math.sin(a0), c1 = Math.cos(a1), s1 = Math.sin(a1);
          o.quad([x + c0 * r1, yy, z + s0 * r1], [x + c1 * r1, yy, z + s1 * r1], [x + c1 * r0, yy, z + s1 * r0], [x + c0 * r0, yy, z + s0 * r0], this.hoja, c);
        }
      };
      const luz = [Math.min(1, t[0] + 0.22), Math.min(1, t[1] + 0.22), Math.min(1, t[2] + 0.1)];
      aro(0.34, 0.47, base, [...luz, 0.2 * alpha]);
      aro(0.385, 0.425, base + 0.004, [...luz, alpha]);
      return;
    }
    const hex = (cx, cz, r, yy) => { const p = []; for (let i = 0; i < 6; i++) p.push([cx + Math.cos(i * 1.0472 + 0.5236) * r, yy, cz + Math.sin(i * 1.0472 + 0.5236) * r * 0.9]); return p; };
    const fan = (p, c) => { for (let i = 1; i < 5; i++) o.tri(p[0], p[i], p[i + 1], this.hoja, c); };
    fan(hex(x + 0.07, z + 0.06, 0.4, base), [0.06, 0.07, 0.13, 0.3 * alpha]);
    fan(hex(x, z, 0.38, base + 0.004), [t[0] * 0.42, t[1] * 0.42, t[2] * 0.42, alpha]);
    const p = hex(x, z, 0.31, base + 0.008), c = [x, base + 0.008, z];
    for (let i = 0; i < 6; i++) {
      const k = [1.12, 1, 0.86, 0.8, 0.92, 1.06][i];
      o.tri(c, p[i], p[(i + 1) % 6], this.hoja, [Math.min(1, t[0] * k), Math.min(1, t[1] * k), Math.min(1, t[2] * k), alpha]);
    }
  }

  // Una figura: cartel parado sobre su casilla, de frente a la cámara. Se estira en
  // vertical lo que la cámara lo aplasta, así en pantalla conserva su proporción.
  addFigure({ u, v, x, y, z, alpha }, now) {
    if (this.tallas[u.look]) return;                        // tiene pieza 3D
    const s = this.s, f = this.frame(u), down = u.stun > 0 && onMap(u);
    const mine = u.team === s.phase;
    const bob = !down && mine && !u.acted && !v.fall && !this.reduced && Math.floor(now / 420 + hash(u.x, u.y, 50) * 2) % 2 ? 0.035 : 0;
    const h = (f.h * (down ? 0.62 : 1)) / COS_P, flip = u.team === 'enemy';
    const left = (flip ? 1 - f.ax : f.ax) * f.w, right = f.w - left;
    const y0 = y + v.lift + bob + 0.012, rx = this.sideX, rz = this.sideZ;
    const u0 = flip ? f.u1 : f.u0, u1 = flip ? f.u0 : f.u1;
    const col = [now < v.flash ? 1 : 0, u.acted && u.team === 'player' && s.phase === 'player' ? 1 : 0, 0, alpha];
    this.figs.quad(
      [x - rx * left, y0 + h, z - rz * left], [x + rx * right, y0 + h, z + rz * right],
      [x + rx * right, y0, z + rz * right], [x - rx * left, y0, z - rz * left],
      [u0, f.v0, u1, f.v1], col
    );
  }

  /* ---------- carteles 2D ---------- */

  drawOverlay(units, now) {
    const g = this.g2;
    g.setTransform(this.dpr, 0, 0, this.dpr, 0, 0);
    g.clearRect(0, 0, this.cssW, this.cssH);

    for (const { u, v, x, y, z, alpha } of units) {
      if (v.fall || alpha < 0.5 || this.plain) continue;       // plain: sin carteles (pantalla de título)
      const [px, py, w] = this.project(x, y + v.lift, z), ppu = this.focal / w, f = this.frame(u);
      const talla = this.tallas[u.look];
      const top = talla ? this.project(x, y + v.lift + talla.alto * (u.stun > 0 ? 0.8 : 1), z)[1] - 0.2 * ppu : py - f.h * (u.stun > 0 ? 0.62 : 1) * ppu;
      // barra de vida: una tirita de papel sobre la cabeza
      const bw = Math.max(18, 0.56 * ppu), bh = Math.max(4, Math.round(0.085 * ppu)), bx = px - bw / 2, by = top - bh - 3;
      const r = Math.max(0, v.hp / u.maxhp);
      g.fillStyle = 'rgba(16,19,34,.88)';
      g.fillRect(bx - 1.5, by - 1.5, bw + 3, bh + 3);
      g.fillStyle = '#3b3f52'; g.fillRect(bx, by, bw, bh);
      g.fillStyle = r > 0.5 ? '#7ed492' : r > 0.25 ? '#ecc65a' : '#e8604f';
      g.fillRect(bx, by, r > 0 ? Math.max(1.5, bw * r) : 0, bh);
      g.fillStyle = TEAM_CSS[u.team];
      g.beginPath(); g.moveTo(bx - 1.5, by - 1.5); g.lineTo(bx - 1.5 - bh * 0.9, by + bh / 2); g.lineTo(bx - 1.5, by + bh + 1.5); g.closePath(); g.fill();
      if (u.stun > 0 && onMap(u)) {                          // aturdido: estrellitas de papel
        g.fillStyle = '#ffe07a';
        for (let i = 0; i < 3; i++) {
          const a = now / 260 + (i * Math.PI * 2) / 3, sx = px + Math.cos(a) * 0.24 * ppu, sy = by - 0.12 * ppu + Math.sin(a) * 0.07 * ppu, k = 0.055 * ppu;
          g.beginPath(); g.moveTo(sx, sy - k); g.lineTo(sx + k, sy); g.lineTo(sx, sy + k); g.lineTo(sx - k, sy); g.closePath(); g.fill();
        }
      }
    }

    for (const f of this.fx) {
      const t = (now - f.t0) / f.dur;
      if (t < 0 || t >= 1) continue;
      const el = now - f.t0;
      if (f.type === 'num') {
        const [px, py, w] = this.project(f.x, f.y, f.z), size = Math.max(14, Math.min(26, 0.38 * (this.focal / w)));
        g.globalAlpha = t < 0.7 ? 1 : 1 - (t - 0.7) / 0.3;
        g.font = `700 ${size}px "DM Sans", system-ui, sans-serif`;
        g.textAlign = 'center';
        const yy = py - 10 - 24 * ease(t);
        g.lineWidth = 4; g.lineJoin = 'round'; g.strokeStyle = 'rgba(16,19,34,.92)';
        g.strokeText(f.text, px, yy);
        g.fillStyle = f.color; g.fillText(f.text, px, yy);
      } else {
        const wy = f.y + f.vy * el - (f.type === 'dot' ? 0.000004 * el * el : 0);
        const [px, py, w] = this.project(f.x + f.vx * el, wy, f.z + f.vz * el), ppu = this.focal / w;
        const size = (f.type === 'puff' ? f.size * (1 + t * 1.6) : f.size) * ppu;
        g.globalAlpha = f.type === 'puff' ? 0.62 * (1 - t) : 1 - t;
        g.fillStyle = f.type === 'puff' ? '#f4efe4' : f.color;
        const a = f.spin + t * 2;
        g.beginPath();
        for (let i = 0; i < 4; i++) { const ang = a + (i * Math.PI) / 2; g.lineTo(px + Math.cos(ang) * size, py + Math.sin(ang) * size * 0.8); }
        g.closePath(); g.fill();
      }
    }
    g.globalAlpha = 1;
    if (this.fx.length > 400 || (this.fx.length && Math.random() < 0.05)) this.fx = this.fx.filter(f => now - f.t0 < f.dur);
  }

  // vapor de las chimeneas
  ambient(now) {
    if (this.reduced || !this.chimneys.length || now - (this.lastPuff || 0) < 420) return;
    this.lastPuff = now;
    const [x, y, kind] = this.chimneys[Math.floor(Math.random() * this.chimneys.length)];
    if (kind === 'chimenea' && y < this.H.rows) this.puff(x + 0.5, this.H.at(x, y) + 0.86, y + 0.5, 2, 0.1);
  }
}
