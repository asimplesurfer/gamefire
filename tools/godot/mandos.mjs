// Los mandos que no informan sus botones en el orden estándar: de la base de datos de SDL
// (https://github.com/mdqinc/SDL_GameControllerDB, licencia zlib) saca, para cada fabricante y
// producto, qué número tiene cada botón, y lo deja en godot/data/mandos.json para
// godot/src/mando.gd.
//
//   node tools/godot/mandos.mjs [ruta/de/gamecontrollerdb.txt]
//
// Sin ruta, la baja. Solo usa las entradas de Windows y de Mac: en un navegador, los números de
// los botones son los mismos en los dos.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const FUENTE = 'https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/master/gamecontrollerdb.txt';
// el orden de cada forma: ver ORDEN en src/mando.gd. Al final va cuántos ejes tiene
const ORDEN = ['a', 'b', 'y', 'x', 'leftshoulder', 'rightshoulder', 'lefttrigger', 'righttrigger', 'start',
  'dpup', 'dpdown', 'dpleft', 'dpright', 'righty', 'rightx'];

const texto = process.argv[2] ? readFileSync(process.argv[2], 'utf8') : await (await fetch(FUENTE)).text();
const formas = [];
const mandos = {};
const puntos = {};
for (const linea of texto.split('\n')) {
  if (!linea.trim() || linea[0] === '#') continue;
  const [guid, , ...resto] = linea.trim().split(',');
  const d = Object.fromEntries(resto.filter((x) => x.includes(':')).map((x) => [x.slice(0, x.indexOf(':')), x.slice(x.indexOf(':') + 1)]));
  if (!['Windows', 'Mac OS X'].includes(d.platform) || !d.a || !d.b) continue;
  if (!/^[0-9a-f]{32}$/.test(guid) || guid.slice(12, 16) !== '0000' || guid.slice(20, 24) !== '0000') continue;
  const id = guid.slice(10, 12) + guid.slice(8, 10) + guid.slice(18, 20) + guid.slice(16, 18);
  if (id.startsWith('0000')) continue;
  // de las entradas de un mismo mando gana la de Windows, y la que nombra los botones por su lugar
  const vale = (d.platform === 'Windows' ? 2 : 0) + (d.hint && !d.hint.startsWith('!') ? 0 : 1);
  if (puntos[id] >= vale) continue;
  puntos[id] = vale;
  const ejes = Math.max(1, ...Object.values(d).map((v) => +(/^[+-]?a(\d+)~?$/.exec(v) || [0, 0])[1])) + 1;
  const forma = [...ORDEN.map((k) => d[k] || ''), ejes].join(' ');
  if (!formas.includes(forma)) formas.push(forma);
  mandos[id] = formas.indexOf(forma);
}
const ruta = path.join(RAIZ, 'godot/data/mandos.json');
const usadas = [...new Set(Object.values(mandos))].sort((a, b) => a - b);
const ordenados = Object.fromEntries(Object.keys(mandos).sort().map((k) => [k, usadas.indexOf(mandos[k])]));
writeFileSync(ruta, JSON.stringify({ formas: usadas.map((i) => formas[i]), mandos: ordenados }));
console.log(`${Object.keys(mandos).length} mandos, ${usadas.length} formas: ${ruta}`);
