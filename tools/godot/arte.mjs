// Hornea el arte del tablero para el proyecto de Godot (godot/art/). El mapa, los muros
// y las figuras se siguen pintando con el código de src/render y src/art; acá se los
// pinta una vez en un navegador sin ventana y se guardan como imágenes:
//
//   mapa/<capítulo>.webp           el papel de arriba de todas las casillas
//   mapa/<capítulo>_borde.webp     cada fila tal como queda cuando es la última en pie
//   mapa/<capítulo>_grietas.webp   las rasgaduras de las filas que están por caer
//   mapa/<capítulo>_*.webp         parches: cómo queda el papel con la palanca volcada,
//                                  con cada puerta o compuerta abierta (o trabada), con
//                                  cada abertura o conducto sellado (o abierto, si empieza
//                                  soldado), con el registro del piso reventado, con cada
//                                  cantero en cada estado, con lo que rompe el perforador y
//                                  con cada grieta abierta o sellada y cada columna caída; y
//                                  el depósito sin hielo, con la calefacción encendida
//   mapa/<capítulo>.json           tamaño, lo que va con volumen sobre los techos y
//                                  dónde va cada parche
//   mapa/muros.webp y muros.json   los papeles de las paredes y el recorte de cada uno
//   figuras/<look>.webp            las miniaturas de origami; figuras.json, su tamaño
//   retratos/<look>.webp           los bustos de la ficha (los que no tienen lámina propia:
//                                  esos salen de tools/arte/retrato.py; los de la nave son la
//                                  foto de su pieza, hasta que tienen lámina)
//   piezas/<look>.glb y .webp      las piezas 3D talladas en Blender (tools/tallas)
//   huerta/<look>.glb y .webp      los cultivos, el árbol y el perforador mayor
//   garganta/<look>.glb y .webp    el carro, las columnas, la puerta de la bodega y la espuma
//   casco/<look>.glb y .webp       la nave por fuera, con el sol horneado
//   peso/<look>.glb y .webp        las palancas, los muebles y el gigante, en la nave en corte
//   motin/<look>.glb y .webp       la puerta de la bóveda, el timón, la mesa y las dos llaves
//   boveda/<look>.glb y .webp      lo que hay adentro: la baliza, la pasarela, los cajones, el rumbo
//   helada/<look>.glb y .webp      la carga, el hielo, el montacargas y la carga de Amparo, en la cubierta helada
//   capsulas/<look>.glb y .webp    las cápsulas y las cunas, su vidrio y quien duerme adentro
//
//   node tools/godot/arte.mjs                    (necesita Playwright; los datos van con datos.mjs)
//   node tools/godot/arte.mjs tunel tunel_sala   solo los muros y esos mapas
//   node tools/godot/arte.mjs piezas             solo lo tallado: las piezas del tablero y lo de bulto
//   node tools/godot/arte.mjs piezas --mirar     no escribe: dice si el juego tiene lo último que se talló

import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
import { desempacar } from '../../src/render/pieza.js';
import { TALLAS } from '../../src/art/tallas.js';
import { TALLAS_NAVE } from '../../src/art/tallas_nave.js';
import { TALLAS_HUERTA } from '../../src/art/tallas_huerta.js';
import { TALLAS_GARGANTA } from '../../src/art/tallas_garganta.js';
import { TALLAS_CASCO } from '../../src/art/tallas_casco.js';
import { TALLAS_HELADA } from '../../src/art/tallas_helada.js';
import { TALLAS_PESO } from '../../src/art/tallas_peso.js';
import { TALLAS_MOTIN } from '../../src/art/tallas_motin.js';
import { TALLAS_BOVEDA } from '../../src/art/tallas_boveda.js';
import { TALLAS_CAPSULAS, PUESTO } from '../../src/art/tallas_capsulas.js';

const raiz = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
const salida = path.join(raiz, 'godot/art');
const Q = 2;                              // píxeles de textura por cada píxel del dibujo
// tunel_sala y motin_boveda son el segundo tablero de su capítulo (Game lo pone en juego a mitad de camino)
const CAPITULOS = ['chapter1', 'nave1', 'nave2', 'cosecha', 'tunel', 'tunel_sala', 'nave3', 'helada', 'peso', 'motin', 'motin_boveda'];
const MIRAR = process.argv.includes('--mirar');
const SOLO = process.argv.slice(2).filter(a => a !== '--mirar');
const CALIDAD = 0.92;                     // de los .webp
const conLamina = look => fs.existsSync(path.join(raiz, 'assets', look + '-origami.webp'));

/* ---------- un navegador con el repositorio servido ---------- */

const TIPOS = { '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.png': 'image/png', '.svg': 'image/svg+xml', '.webp': 'image/webp', '.css': 'text/css', '.html': 'text/html' };
const servidor = http.createServer((req, res) => {
  const ruta = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (ruta === '/__arte') { res.writeHead(200, { 'content-type': 'text/html' }); return res.end('<!doctype html><meta charset="utf-8"><body></body>'); }
  const archivo = path.join(raiz, ruta);
  if (!archivo.startsWith(raiz)) { res.writeHead(403); return res.end(); }
  fs.readFile(archivo, (err, datos) => {
    if (err) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { 'content-type': TIPOS[path.extname(archivo)] || 'application/octet-stream' });
    res.end(datos);
  });
});
await new Promise(r => servidor.listen(0, '127.0.0.1', r));
const { chromium } = createRequire(import.meta.url)('playwright');
const navegador = await chromium.launch();
const pagina = await navegador.newPage();
pagina.on('pageerror', e => { console.error(String(e)); process.exitCode = 1; });
await pagina.goto(`http://127.0.0.1:${servidor.address().port}/__arte`);

const viejos = [];                         // con --mirar: lo que el juego tiene distinto de lo que se talló
const guardar = (rel, datos) => {
  const archivo = path.join(salida, rel);
  if (MIRAR) {
    if (!fs.existsSync(archivo) || !fs.readFileSync(archivo).equals(Buffer.from(datos))) viejos.push(rel);
    return;
  }
  fs.mkdirSync(path.dirname(archivo), { recursive: true });
  fs.writeFileSync(archivo, datos);
};
// Lo del tablero se importa como Image y no como textura: así va en el .pck tal cual (un .webp
// chico), y se carga en la placa solo lo que el capítulo usa (ver imagen() en tablero.gd). Sin
// esto, Godot importa lo nuevo como textura, y el tablero no lo puede leer.
const imagen = (rel, url) => {
  guardar(rel, Buffer.from(url.split(',')[1], 'base64'));
  const receta = path.join(salida, rel + '.import');
  if (!MIRAR && !rel.startsWith('retratos/') && !fs.existsSync(receta)) fs.writeFileSync(receta, '[remap]\n\nimporter="image"\ntype="Image"\n');
};
const json = (rel, datos) => guardar(rel, JSON.stringify(datos, null, '\t') + '\n');

/* ---------- los muros ---------- */

const muros = await pagina.evaluate(async ({ q, calidad }) => {
  const { renderWalls } = await import('/src/render/muros.js');
  const { canvas, uv } = renderWalls(q);
  return { url: canvas.toDataURL('image/webp', calidad), uv, ancho: canvas.width, alto: canvas.height };
}, { q: Q, calidad: CALIDAD });
imagen('mapa/muros.webp', muros.url);
json('mapa/muros.json', { ancho: muros.ancho, alto: muros.alto, uv: muros.uv });
console.log('muros', muros.ancho + 'x' + muros.alto, Object.keys(muros.uv).length, 'papeles');

/* ---------- el mapa de cada capítulo ---------- */

for (const nombre of CAPITULOS.filter(n => !SOLO.length || SOLO.includes(n))) {
  const m = await pagina.evaluate(async ({ nombre, q, calidad }) => {
    const { renderMap, drawCracks, T } = await import('/src/render/tiles.js');
    const { createGame } = await import('/src/core/game.js');
    const [de, parte] = { tunel_sala: ['tunel', 'sala'], motin_boveda: ['motin', 'adentro'] }[nombre] || [nombre];
    const sala = parte === 'sala';
    const entero = (await import(`/src/data/${de}.js`))[de];
    const capitulo = parte ? { ...entero, id: nombre, rows: entero[parte].rows, breaches: [], units: [], ...(entero.doors ? { doors: [], slots: [] } : {}) } : entero;
    // Un capítulo con kind (la nave) no pasa por las reglas de la web: para pintarlo
    // alcanza con el tablero.
    const plano = () => ({ w: capitulo.rows[0].length, h: capitulo.rows.length, tiles: capitulo.rows.map(r => [...r]), fallen: 0, fallPerTurn: 0, leverPulled: false, units: [] });
    // Lo que queda de la nave se pinta con las compuertas cerradas y sin ninguna de las dos salas de
    // arriba (las puertas, selladas): qué sala hay en cada lugar depende de la partida, y va en parches.
    const motin = capitulo.kind === 'motin';
    const sinSala = (s, m) => {
      for (const [x, y] of m.puerta) s.tiles[y][x] = 'û';
      for (let y = m.y0 - 1; y <= m.y1; y++) for (let x = m.x0 - 1; x <= m.x1 + 1; x++) s.tiles[y][x] = ' ';
    };
    const pelado = (con = null) => {
      const s = { ...plano(), motin: true, adentro: parte === 'adentro', modulos: con ? [con] : [] };
      for (const d of capitulo.doors) for (const [x, y] of d.tiles) s.tiles[y][x] = 'I';
      for (const m of capitulo.slots) if (!con || m.x0 !== con.x0) sinSala(s, m);
      return s;
    };
    const nuevo = () => (motin ? pelado() : capitulo.kind ? plano() : createGame(capitulo, 1));
    const pintar = s => {
      const c = document.createElement('canvas');
      c.width = Math.round(s.w * T * q); c.height = Math.round(s.h * T * q);
      const props = renderMap(c.getContext('2d'), s, q, { relieve: true });
      return { c, props, px: c.getContext('2d').getImageData(0, 0, c.width, c.height).data };
    };
    const s0 = nuevo(), base = pintar(s0), W = base.c.width, H = base.c.height, lado = T * q;

    // Lo que cambia de un papel a otro, en parches: un rectángulo por cada grupo de casillas tocadas.
    // Con cerca ([x, y]) solo cuenta lo que cambió a dos casillas o menos de ahí.
    const parches = (otro, etiqueta, cerca = null) => {
      const cols = s0.w, filas = s0.h, toca = new Uint8Array(cols * filas), caja = new Map();
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        const i = (y * W + x) * 4;
        if (Math.abs(base.px[i] - otro.px[i]) + Math.abs(base.px[i + 1] - otro.px[i + 1]) + Math.abs(base.px[i + 2] - otro.px[i + 2]) < 3) continue;
        if (cerca && Math.max(Math.abs(Math.floor(x / lado) - cerca[0]), Math.abs(Math.floor(y / lado) - cerca[1])) > 2) continue;
        const k = Math.floor(y / lado) * cols + Math.floor(x / lado);
        toca[k] = 1;
        const b = caja.get(k) || [x, y, x, y];
        caja.set(k, [Math.min(b[0], x), Math.min(b[1], y), Math.max(b[2], x), Math.max(b[3], y)]);
      }
      const out = [];
      for (let k = 0; k < toca.length; k++) {
        if (toca[k] !== 1) continue;
        const grupo = [k], b = [W, H, 0, 0];
        toca[k] = 2;
        for (let n = 0; n < grupo.length; n++) {
          const g = grupo[n], gx = g % cols, gy = Math.floor(g / cols), c = caja.get(g);
          b[0] = Math.min(b[0], c[0]); b[1] = Math.min(b[1], c[1]); b[2] = Math.max(b[2], c[2]); b[3] = Math.max(b[3], c[3]);
          for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
            const x = gx + dx, y = gy + dy, v = y * cols + x;
            if (x >= 0 && y >= 0 && x < cols && y < filas && toca[v] === 1) { toca[v] = 2; grupo.push(v); }
          }
        }
        const w = b[2] - b[0] + 1, h = b[3] - b[1] + 1, c = document.createElement('canvas');
        c.width = w; c.height = h;
        c.getContext('2d').drawImage(otro.c, b[0], b[1], w, h, 0, 0, w, h);
        out.push({ ...etiqueta, rect: [b[0], b[1], w, h], url: c.toDataURL('image/webp', calidad) });
      }
      return out;
    };

    const lista = [];
    const sp = nuevo(); sp.leverPulled = true;
    lista.push(...parches(pintar(sp), { cuando: 'palanca' }));
    // Cada abertura del casco, ya sellada. En la sala de relevo son conductos, y el registro
    // del piso además puede reventar.
    for (const b of capitulo.breaches || []) {
      const sb = nuevo();
      if (s0.tiles[b.y][b.x] === 'v') {                       // un conducto que empieza soldado y puede venir abierto
        sb.tiles[b.y][b.x] = 'V';
        lista.push(...parches(pintar(sb), { cuando: 'conducto', x: b.x, y: b.y }));
        continue;
      }
      sb.tiles[b.y][b.x] = capitulo.kind === 'deshielo' || capitulo.kind === 'descanso' ? (b.floor ? 'Z' : 'v') : 'b';
      lista.push(...parches(pintar(sb), { cuando: 'sellada', x: b.x, y: b.y }));
      if (!b.floor) continue;
      const so = nuevo();
      so.tiles[b.y][b.x] = 'O';
      lista.push(...parches(pintar(so), { cuando: 'reventado', x: b.x, y: b.y }));
    }
    // Cada armario de suministros, ya vacío.
    for (let y = 0; y < s0.h; y++) for (let x = 0; x < s0.w; x++) {
      if (s0.tiles[y][x] !== 'S') continue;
      const sv = nuevo();
      sv.tiles[y][x] = 'z';
      lista.push(...parches(pintar(sv), { cuando: 'vacio', x, y }));
    }
    // Una puerta de varias casillas se abre entera (ver doorTiles en game.js): un parche
    // por puerta, anotado en su primera casilla.
    const vista = new Set();
    for (let y = 0; y < s0.h; y++) for (let x = 0; x < s0.w; x++) {
      if (s0.tiles[y][x] !== 'D' || vista.has(y * s0.w + x)) continue;
      const sd = nuevo(), hojas = [[x, y]];
      vista.add(y * s0.w + x);
      for (let i = 0; i < hojas.length; i++) {
        for (const [dx, dy] of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
          const tx = hojas[i][0] + dx, ty = hojas[i][1] + dy;
          if (tx < 0 || ty < 0 || tx >= s0.w || ty >= s0.h || s0.tiles[ty][tx] !== 'D' || vista.has(ty * s0.w + tx)) continue;
          vista.add(ty * s0.w + tx);
          hojas.push([tx, ty]);
        }
      }
      for (const [tx, ty] of hojas) sd.tiles[ty][tx] = 'd';
      lista.push(...parches(pintar(sd), { cuando: 'puerta', x, y }));
    }

    // Las compuertas de la cubierta central: un parche por compuerta abierta y otro por
    // cada una que puede venir trabada, anotados en su primera casilla.
    const trabadas = new Set(motin ? capitulo.doors.map(d => d.id) : (capitulo.damage || []).map(d => d.door));
    for (const d of capitulo.doors || []) {
      const [x, y] = d.tiles[0];
      for (const [letra, cuando] of [['J', 'abierta'], ['Y', 'trabada']]) {
        if (letra === 'Y' && !trabadas.has(d.id)) continue;
        const sj = nuevo();
        for (const [tx, ty] of d.tiles) sj.tiles[ty][tx] = letra;
        lista.push(...parches(pintar(sj), { cuando, x, y }));
      }
    }

    // La sala de agricultura: cada cantero según cómo esté (la letra de sus casillas), el
    // casco cuando lo rompe el perforador y lo que queda después de que cruza.
    const rect = r => { const out = []; for (let y = r[1]; y <= r[3]; y++) for (let x = r[0]; x <= r[2]; x++) out.push([x, y]); return out; };
    for (const b of capitulo.beds || []) {
      for (const estado of ['2', '3', '4']) {
        if (s0.tiles[b.y0][b.x0] === estado) continue;
        const sc = nuevo();
        for (const [x, y] of rect([b.x0, b.y0, b.x1, b.y1])) if (sc.tiles[y][x] === s0.tiles[b.y0][b.x0]) sc.tiles[y][x] = estado;
        lista.push(...parches(pintar(sc), { cuando: 'cantero', x: b.x0, y: b.y0, letra: estado }));
      }
    }
    // La garganta: cada casilla que cambia de letra, sola. Una grieta marca también el piso
    // de al lado; una columna, solo el suyo.
    if (capitulo.kind === 'tunel') {
      const grietas = sala ? [...entero.sala.columnas.map(c => c.grieta), ...entero.sala.arrastre] : entero.trail.filter(t => t.que === 'grieta').map(t => [t.x, t.y]);
      const cambios = grietas.flatMap(([x, y]) => [[x, y, '<'], [x, y, '>']]);
      if (sala) for (const c of entero.sala.columnas) cambios.push([c.x, c.y, ';']);
      for (const [x, y, letra] of cambios) {
        const sg = nuevo();
        sg.tiles[y][x] = letra;
        lista.push(...parches(pintar(sg), { cuando: 'casilla', x, y, letra }, [x, y]));
      }
      // y lo que cambia de una sola vez cuando cede la puerta de la bodega: la compuerta de
      // servicio, abierta, y la esclusa de atrás, con su otra puerta
      if (sala) {
        const { compuerta, esclusa, ultima } = entero.sala.apertura;
        const sg = nuevo();
        for (const [x, y] of compuerta) sg.tiles[y][x] = 'Ë';
        const cs = pintar(sg);
        for (const [x, y] of compuerta) lista.push(...parches(cs, { cuando: 'casilla', x, y, letra: 'Ë' }, [x, y]));
        const se = nuevo();
        for (const [x, y] of rect(esclusa)) se.tiles[y][x] = ',';
        for (const [x, y] of rect(ultima)) se.tiles[y][x] = '[';
        const [x, y] = esclusa;
        lista.push(...parches(pintar(se), { cuando: 'casilla', x, y, letra: ',' }));
      }
    }
    // La nave en corte: la puerta que se sella cuando se va su sala.
    for (const r of capitulo.kind === 'peso' ? capitulo.rooms : []) {
      const sg = nuevo(), [x, y] = r.puerta[0];
      for (const [tx, ty] of r.puerta) sg.tiles[ty][tx] = 'û';
      lista.push(...parches(pintar(sg), { cuando: 'casilla', x, y, letra: 'û' }, [x, y]));
    }
    // La cubierta helada: el depósito con la calefacción encendida, con el techo de sus mamparos. No se
    // pega sobre el papel: el tablero lo va descubriendo a medida que llega el calor (ver helada.gd).
    if (capitulo.heater) {
      const st = nuevo(), d = capitulo.deposito, [x0, y0, x1, y1] = [d.x0 - 1, d.y0 - 1, d.x1 + 1, d.y1 + 1], c = document.createElement('canvas');
      st.tibia = true;
      c.width = (x1 - x0 + 1) * lado; c.height = (y1 - y0 + 1) * lado;
      c.getContext('2d').drawImage(pintar(st).c, -x0 * lado, -y0 * lado);
      lista.push({ cuando: 'calefaccion', x: x0, y: y0, rect: [x0 * lado, y0 * lado, c.width, c.height], url: c.toDataURL('image/webp', calidad) });
    }
    // El motín: cada sala, en cada uno de los dos lugares, y la bóveda abierta.
    if (motin) {
      for (const m of capitulo.slots) for (const id of Object.keys(capitulo.rooms)) lista.push(...parches(pintar(pelado({ ...m, id })), { cuando: 'sala', x: m.x0, y: m.y0, letra: id }));
    }
    if (capitulo.colossus) {
      const c = capitulo.colossus, sr = nuevo(), sa = nuevo();
      for (const [x, y] of rect(c.boca)) sr.tiles[y][x] = sa.tiles[y][x] = 'B';
      for (const [x, y] of rect(c.cuerpo)) { sr.tiles[y][x] = '!'; sa.tiles[y][x] = '*'; }
      for (const [x, y] of rect(c.carril)) sa.tiles[y][x] = '*';
      for (const [x, y] of rect(c.tronco)) sa.tiles[y][x] = '6';
      for (const r of sa.tiles) for (let x = 0; x < r.length; x++) if (r[x] === '5') r[x] = '7';
      // Estos no van por lo que cambió sino por casillas justas: pasan por el medio de un
      // cantero, que puede estar de cualquier manera.
      const [xa, , xb] = c.carril, ya = c.carril[3] + 1;
      const recortar = (otro, etiqueta, rects) => {
        for (const r of rects) {
          const w = (r[2] - r[0] + 1) * lado, h = (r[3] - r[1] + 1) * lado, k = document.createElement('canvas');
          k.width = w; k.height = h;
          k.getContext('2d').drawImage(otro.c, r[0] * lado, r[1] * lado, w, h, 0, 0, w, h);
          lista.push({ ...etiqueta, rect: [r[0] * lado, r[1] * lado, w, h], url: k.toDataURL('image/webp', calidad) });
        }
      };
      recortar(pintar(sr), { cuando: 'coloso', x: c.cuerpo[0], y: c.cuerpo[1] }, [[xa - 1, 0, xb + 1, 1], [xa, 2, xb, c.cuerpo[3]]]);
      recortar(pintar(sa), { cuando: 'arrasada', x: c.carril[0], y: c.carril[1] }, [[xa - 1, 0, xb + 1, 1], [xa, 2, xb, ya - 1], [xa, ya, xb + 1, ya + 2], c.tronco]);
    }

    // Cuando se cae el fondo, la última fila en pie cambia (los techos muestran su canto):
    // se guarda cada fila pintada como última, para poner en su lugar en ese momento.
    const borde = document.createElement('canvas');
    borde.width = W; borde.height = H;
    const gb = borde.getContext('2d');
    gb.drawImage(base.c, 0, 0);
    const entera = ['helada', 'peso', 'motin'].includes(capitulo.kind);              // donde no se cae nada, ni el canto ni las grietas
    for (let y = entera ? -1 : s0.h - 2; y >= 0; y--) {
      const sf = nuevo(); sf.fallen = s0.h - 1 - y;
      gb.drawImage(pintar(sf).c, 0, y * lado, W, lado, 0, y * lado, W, lado);
    }

    const g = document.createElement('canvas'), cae = !entera;
    if (!cae) borde.width = borde.height = g.width = g.height = 1;
    else {
      g.width = W; g.height = H;
      const gg = g.getContext('2d');
      gg.setTransform(q, 0, 0, q, 0, 0);
      for (let y = 0; y < s0.h; y++) for (let x = 0; x < s0.w; x++) drawCracks(gg, x, y);
    }

    return {
      id: capitulo.id, ancho: s0.w, alto: s0.h, casilla: T, q, props: base.props, parches: lista,
      url: base.c.toDataURL('image/webp', cae ? calidad : 0.8), borde: borde.toDataURL('image/webp', calidad), grietas: g.toDataURL('image/webp', calidad)
    };
  }, { nombre, q: Q, calidad: CALIDAD });

  imagen(`mapa/${m.id}.webp`, m.url);
  imagen(`mapa/${m.id}_borde.webp`, m.borde);
  imagen(`mapa/${m.id}_grietas.webp`, m.grietas);
  const parches = m.parches.map((p, i) => {
    const conSitio = p.cuando !== 'palanca';
    const archivo = `${m.id}_${p.cuando}${conSitio ? `_${p.x}_${p.y}` : ''}_${i}.webp`;
    imagen(`mapa/${archivo}`, p.url);
    return { cuando: p.cuando, ...(conSitio ? { x: p.x, y: p.y } : {}), ...(p.letra ? { letra: p.letra } : {}), rect: p.rect, archivo };
  });
  json(`mapa/${m.id}.json`, { ancho: m.ancho, alto: m.alto, casilla: m.casilla, q: m.q, props: m.props, parches });
  // los parches de un mapa anterior (otro tamaño, otras aberturas) ya no sirven: se van
  const vigentes = new Set(parches.map((p) => p.archivo));
  const deParche = new RegExp(`^${m.id}_(palanca|sellada|reventado|vacio|puerta|abierta|trabada|conducto|cantero|coloso|arrasada|casilla|sala)_.*\\.webp(\\.import)?$`);
  const deOtro = CAPITULOS.filter((c) => c.startsWith(`${m.id}_`));      // tunel_sala_… es del mapa tunel_sala, no de tunel
  for (const f of fs.readdirSync(path.join(salida, "mapa"))) {
    if (deOtro.some((c) => f.startsWith(`${c}_`))) continue;
    if (deParche.test(f) && !vigentes.has(f.replace(/\.import$/, ''))) fs.rmSync(path.join(salida, "mapa", f));
  }
  console.log(m.id, `${m.ancho}x${m.alto} casillas,`, m.props.length, 'adornos,', parches.length, 'parches');
}

if (SOLO.length) {
  if (MIRAR) viejos.length = 0;            // los muros se pintan en el navegador: no se comparan
  if (SOLO.includes('piezas')) de_tablero();
  de_bulto();
  await navegador.close();
  servidor.close();
  if (MIRAR) console.log(viejos.length ? 'El juego tiene viejo: ' + viejos.join(' ') : 'El juego tiene lo último que se talló.');
  process.exit(viejos.length ? 1 : 0);
}

/* ---------- las figuras de origami y sus bustos ---------- */

const figuras = await pagina.evaluate(async calidad => {
  const { svgOrigami } = await import('/src/art/origami.js');
  const { ELENCO } = await import('/src/art/elenco.js');
  const CW = 320, CH = 512, PIE = [226, 528], BUSTO = [112, 28, 244, 244];   // como en src/render/sprites.js
  const raster = svg => new Promise((res, rej) => {
    const img = new Image();
    img.onload = () => {
      const c = document.createElement('canvas');
      c.width = img.naturalWidth; c.height = img.naturalHeight;
      c.getContext('2d').drawImage(img, 0, 0);
      res(c.toDataURL('image/webp', calidad));
    };
    img.onerror = () => rej(new Error('No se pudo dibujar una figura.'));
    img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
  });
  const out = {};
  for (const [look, fig] of Object.entries(ELENCO)) {
    const [bx, by, bw] = fig.caja, pie = fig.pie || PIE;
    const cropH = pie[1] + 3 - by, k = Math.min((CW - 4) / bw, (CH - 4) / cropH), unit = fig.alto / 550;
    out[look] = {
      figura: await raster(svgOrigami({ ...fig, caja: [bx, by, bw, cropH] }, { ancho: Math.round(bw * k * 2), suelo: false })),
      busto: await raster(svgOrigami({ ...fig, caja: fig.busto || BUSTO }, { ancho: 320, suelo: false })),
      marco: { w: bw * unit, h: cropH * unit, ax: (pie[0] - bx) / bw }
    };
  }
  return out;
}, CALIDAD);
const marcos = {};
for (const [look, f] of Object.entries(figuras)) {
  imagen(`figuras/${look}.webp`, f.figura);
  if (!conLamina(look)) imagen(`retratos/${look}.webp`, f.busto);
  marcos[look] = f.marco;
}
json('figuras/figuras.json', marcos);
console.log('figuras', Object.keys(marcos).join(' '));

/* ---------- las piezas 3D ---------- */

// Lo que los capítulos ponen de bulto: piezas sin retrato, que el tablero carga solo cuando el
// mapa las usa (por eso cada carpeta lleva su propia lista). La sala de agricultura, el túnel y la
// antesala de la bodega, la nave por fuera, la cubierta helada, la nave en corte, la bóveda y el puente, y las cápsulas con quien duerme adentro.
function de_bulto() {
  for (const [carpeta, tallas] of Object.entries({ huerta: TALLAS_HUERTA, garganta: TALLAS_GARGANTA, casco: TALLAS_CASCO, helada: TALLAS_HELADA, peso: TALLAS_PESO, motin: TALLAS_MOTIN, boveda: TALLAS_BOVEDA, capsulas: TALLAS_CAPSULAS })) {
    const lista = {};
    for (const [look, mod] of Object.entries(tallas)) {
      const { vert, idx, alto } = desempacar(mod.malla);
      const pintada = mod.textura.length > 200;                                          // el vidrio no lleva pintura
      guardar(`${carpeta}/${look}.glb`, glb(look, vert, idx, pintada));
      if (pintada) imagen(`${carpeta}/${look}.webp`, mod.textura);
      lista[look] = { alto, vertices: vert.length / 8, triangulos: idx.length / 3 };
    }
    json(`${carpeta}/${carpeta}.json`, lista);
    console.log(carpeta, JSON.stringify(lista));
  }
  json('capsulas/puesto.json', PUESTO);
}

// Un .glb con la malla (posición, normal y uv) y un material que apunta a la textura de al lado.
function glb(nombre, vert, idx, pintada = true) {
  const n = vert.length / 8, pos = new Float32Array(n * 3), nor = new Float32Array(n * 3), uv = new Float32Array(n * 2);
  const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
  for (let i = 0; i < n; i++) {
    const nx = vert[i * 8 + 5], ny = vert[i * 8 + 6], nz = vert[i * 8 + 7], l = Math.hypot(nx, ny, nz) || 1;
    nor.set([nx / l, ny / l, nz / l], i * 3);
    uv.set([vert[i * 8 + 3], vert[i * 8 + 4]], i * 2);
    for (let k = 0; k < 3; k++) {
      const v = vert[i * 8 + k];
      pos[i * 3 + k] = v; lo[k] = Math.min(lo[k], v); hi[k] = Math.max(hi[k], v);
    }
  }
  const partes = [pos, nor, uv, idx].map(a => Buffer.from(a.buffer, a.byteOffset, a.byteLength));
  const vistas = [];
  let largo = 0;
  for (const p of partes) { vistas.push({ buffer: 0, byteOffset: largo, byteLength: p.length }); largo += p.length + ((4 - (p.length % 4)) % 4); }
  const bin = Buffer.alloc(largo);
  partes.forEach((p, i) => p.copy(bin, vistas[i].byteOffset));
  vistas[0].target = vistas[1].target = vistas[2].target = 34962; vistas[3].target = 34963;
  const doc = {
    asset: { version: '2.0', generator: 'Lastre: tools/godot/arte.mjs' },
    scene: 0, scenes: [{ nodes: [0] }], nodes: [{ name: nombre, mesh: 0 }],
    meshes: [{ name: nombre, primitives: [{ attributes: { POSITION: 0, NORMAL: 1, TEXCOORD_0: 2 }, indices: 3, material: 0 }] }],
    materials: [{ name: nombre, pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0, roughnessFactor: 0.85 } }],
    extensionsUsed: ['EXT_texture_webp'], extensionsRequired: ['EXT_texture_webp'],
    textures: [{ sampler: 0, extensions: { EXT_texture_webp: { source: 0 } } }],
    samplers: [{ magFilter: 9729, minFilter: 9987, wrapS: 33071, wrapT: 33071 }],
    images: [{ uri: nombre + '.webp', mimeType: 'image/webp' }],
    buffers: [{ byteLength: largo }], bufferViews: vistas,
    accessors: [
      { bufferView: 0, componentType: 5126, count: n, type: 'VEC3', min: lo, max: hi },
      { bufferView: 1, componentType: 5126, count: n, type: 'VEC3' },
      { bufferView: 2, componentType: 5126, count: n, type: 'VEC2' },
      { bufferView: 3, componentType: idx instanceof Uint32Array ? 5125 : 5123, count: idx.length, type: 'SCALAR' }
    ]
  };
  if (!pintada) {
    for (const que of ['extensionsUsed', 'extensionsRequired', 'textures', 'samplers', 'images']) delete doc[que];
    delete doc.materials[0].pbrMetallicRoughness.baseColorTexture;
  }
  let texto = Buffer.from(JSON.stringify(doc));
  texto = Buffer.concat([texto, Buffer.alloc((4 - (texto.length % 4)) % 4, 0x20)]);
  const cab = Buffer.alloc(12), c1 = Buffer.alloc(8), c2 = Buffer.alloc(8);
  cab.writeUInt32LE(0x46546c67, 0); cab.writeUInt32LE(2, 4); cab.writeUInt32LE(12 + 8 + texto.length + 8 + bin.length, 8);
  c1.writeUInt32LE(texto.length, 0); c1.writeUInt32LE(0x4e4f534a, 4);
  c2.writeUInt32LE(bin.length, 0); c2.writeUInt32LE(0x004e4942, 4);
  return Buffer.concat([cab, c1, texto, c2, bin]);
}

// Las piezas del tablero: la tripulación, el enjambre y las cápsulas en deshielo.
function de_tablero() {
  const piezas = {};
  for (const [look, mod] of Object.entries({ ...TALLAS, ...TALLAS_NAVE })) {
    const { vert, idx, alto } = desempacar(mod.malla);
    guardar(`piezas/${look}.glb`, glb(look, vert, idx));
    imagen(`piezas/${look}.webp`, mod.textura);            // la textura ya viene en webp: va tal cual
    // La gente de la nave no tiene figura de origami: su retrato es la foto de la pieza,
    // salvo quien ya tiene su lámina (ese lo recorta tools/arte/retrato.py).
    if (TALLAS_NAVE[look] && !conLamina(look)) imagen(`retratos/${look}.webp`, mod.retrato);
    piezas[look] = { alto, vertices: vert.length / 8, triangulos: idx.length / 3 };
  }
  json('piezas/piezas.json', piezas);
  console.log('piezas', JSON.stringify(piezas));
}

de_tablero();
de_bulto();

await navegador.close();
servidor.close();
