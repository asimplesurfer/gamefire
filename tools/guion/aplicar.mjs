// Pasa al juego los cambios que se hicieron en el simulador del guion (docs/guion/): los escribe en
// src/data/*.js, vuelve a generar los datos del juego y del simulador y comprueba que cada uno haya
// quedado.
//   node tools/guion/aplicar.mjs <archivo>            los cambios: lo que copia «Copiar todos los
//                                                     cambios», o los documentos de la colección
//                                                     `cambios` del artefacto, en JSON o uno por renglón
//   node tools/guion/aplicar.mjs <archivo> --probar   dice qué haría, sin escribir nada
// Lo que no se puede escribir solo (notas para Claude, un texto que ya no está) lo lista al final.

import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { camposDe, conCambios, leer, voseo } from '../../docs/guion/cambios.js';

const aca = ruta => fileURLToPath(new URL(ruta, import.meta.url));
const fuente = cap => aca(`../../src/data/${cap}.js`);
const literal = texto => `'${texto.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
const correr = guion => execFileSync(process.execPath, [aca(guion)], { stdio: ['ignore', 'ignore', 'inherit'] });
const datosDelGuion = async vez => (await import(`../../docs/guion/datos.js?vez=${vez}`)).DATOS;

// Los cambios, vengan como vengan.
export function leerCambios(texto) {
  const bloque = /```json\s*([\s\S]*?)```/.exec(texto)?.[1] ?? texto;
  let x;
  try { x = JSON.parse(bloque); } catch { x = bloque.split('\n').filter(r => r.trim().startsWith('{')).map(r => JSON.parse(r)); }
  return (Array.isArray(x) ? x : x.docs || [x]).map(c => c.data || c).filter(c => c && typeof c.id === 'string');
}

// Todas las veces que un texto está escrito en un archivo.
function veces(codigo, texto) {
  const lit = literal(texto), out = [];
  for (let i = codigo.indexOf(lit); i >= 0; i = codigo.indexOf(lit, i + 1)) out.push([i, i + lit.length]);
  return out;
}

// Dónde está escrito un campo de un texto. Si lo mismo está escrito varias veces, están en el mismo
// orden que en los datos; si no coinciden las cuentas, manda la cercanía con las líneas vecinas.
function ubicar(codigo, textos, t, campo) {
  const dice = leer({ ...t, obj: t.original }, campo), donde = veces(codigo, dice);
  if (donde.length <= 1) return donde[0] || null;
  const iguales = [];
  for (const x of textos.values()) {
    if (x.nueva || (x.cap === 'elenco') !== (t.cap === 'elenco') || (x.cap !== t.cap)) continue;
    for (const [c] of camposDe(x)) if (leer({ ...x, obj: x.original }, c) === dice) iguales.push(`${x.k}|${c}`);
  }
  if (iguales.length === donde.length) return donde[iguales.indexOf(`${t.k}|${campo}`)];
  const cerca = (t.lineas || []).filter(l => l.k !== t.k && !l.nueva).map(l => textos.get(l.k)).filter(Boolean)
    .map(x => veces(codigo, leer({ ...x, obj: x.original }) || x.original.titulo || '')).filter(v => v.length === 1).map(v => v[0][0]);
  if (!cerca.length) return null;
  const lejos = p => Math.min(...cerca.map(c => Math.abs(c - p[0])));
  return [...donde].sort((a, b) => lejos(a) - lejos(b))[0];
}

// Cómo está escrita la línea que tiene ese texto: sola en su renglón ({ … } o linea('…')), o dentro
// de un renglón con otras (['quién', 'qué', 'condición']). null si es de otra forma.
function pieza(codigo, [a, b]) {
  const [desde, hasta] = renglonDe(codigo, a), renglon = codigo.slice(desde, hasta);
  if (/^\s*(\{.*\}|\w+\('.*\)),?\s*$/.test(renglon)) return { sep: '\n', sangria: /^\s*/.exec(renglon)[0], coma: /,\s*$/.test(renglon), fin: hasta, saca: [desde, hasta + 1] };
  const antes = /\['\w+',\s*$/.exec(codigo.slice(desde, a)), despues = /^(,\s*'[^'\n]*')*\]/.exec(codigo.slice(b, hasta));
  if (!antes || !despues) return null;
  const ini = desde + antes.index, fin = b + despues[0].length, sigue = codigo.slice(fin, fin + 2) === ', ';
  return { sep: ', ', coma: true, fin, saca: sigue ? [ini, fin + 2] : [codigo.slice(ini - 2, ini) === ', ' ? ini - 2 : ini, fin] };
}

const renglonDe = (codigo, p) => [codigo.lastIndexOf('\n', p) + 1, (codigo.indexOf('\n', p) + 1 || codigo.length + 1) - 1];

// Lo que hay que escribir: { archivos: Map(cap → código nuevo), hechos, sueltos }.
export function preparar(datos, cambios, leerFuente = cap => readFileSync(fuente(cap), 'utf8')) {
  const { textos, estados } = conCambios(datos, cambios);
  const codigos = new Map(), ops = new Map(), puestos = [], sueltos = [];
  const codigo = cap => { if (!codigos.has(cap)) { codigos.set(cap, leerFuente(cap)); ops.set(cap, []); } return codigos.get(cap); };
  for (const c of [...cambios].sort((a, b) => (a.ts || 0) - (b.ts || 0))) {
    const { estado } = estados.get(c.id);
    if (c.apunte) sueltos.push([c, `nota: ${c.apunte}`]);
    if (c.id.startsWith('nota:')) continue;
    if (estado === 'perdido') { sueltos.push([c, 'en el juego esa línea ya no está igual']); continue; }
    if (estado === 'hecho') continue;
    const t = [...textos.values()].find(x => x.cambio === c);
    const base = c.nueva ? [...textos.values()].find(x => x.k === c.k && !x.nueva) || [...textos.values()].find(x => !x.nueva && x.tandas.some(([l]) => l.includes(t.obj)) && (leer({ ...x, obj: x.original }) || x.original.titulo) === c.antes) : t;
    const src = codigo(base.cap), op = ops.get(base.cap);
    const ancla = ubicar(src, textos, base, leer({ ...base, obj: base.original }) ? 'text' : 'titulo');
    if (!ancla) { sueltos.push([c, 'no aparece en src/data: hay que escribirlo a mano']); continue; }
    const esta = pieza(src, ancla);
    if (c.nueva) {
      if (!esta || (esta.sep === ', ' && !c.nueva.who)) { sueltos.push([c, 'la línea de antes no está escrita sola: hay que escribirlo a mano']); continue; }
      const si = (base.original.si || []).map(literal), dice = literal(c.nueva.text);
      const cuerpo = esta.sep === ', ' ? `[${[literal(c.nueva.who), dice, ...si].join(', ')}]`
        : `${esta.sangria}{ ${c.nueva.who ? `who: ${literal(c.nueva.who)}, ` : ''}${si.length ? `si: [${si.join(', ')}], ` : ''}text: ${dice} },`;
      op.push({ a: esta.fin, b: esta.fin, sep: esta.sep, texto: cuerpo, coma: !esta.coma });
      puestos.push(c);
    } else if (c.quita) {
      if (!esta) { sueltos.push([c, 'no está escrita sola: hay que quitarla a mano']); continue; }
      op.push({ a: esta.saca[0], b: esta.saca[1], texto: '' });
      puestos.push(c);
    } else {
      let bien = true;
      for (const [campo, x] of Object.entries(c.campos || {})) {
        if (leer({ ...t, obj: t.original }, campo) === x.ahora) continue;
        const p = ubicar(src, textos, t, campo);
        const ya = p && op.find(o => o.a === p[0] && o.b === p[1]);
        // un texto escrito una vez y dicho en varios lados se cambia una sola vez
        if (ya) { if (ya.texto !== literal(x.ahora)) { bien = false; sueltos.push([c, `«${x.antes}» está escrito una sola vez y tiene dos cambios distintos`]); } }
        else if (p) op.push({ a: p[0], b: p[1], texto: literal(x.ahora) }); else { bien = false; sueltos.push([c, `no aparece «${x.antes}» en src/data: hay que escribirlo a mano`]); }
      }
      if (bien && c.campos) puestos.push(c);
    }
    for (const x of [c.nueva?.text, ...Object.values(c.campos || {}).map(y => y.ahora)]) if (voseo(x)) sueltos.push([c, `dice «${voseo(x)}», y la tripulación habla en español neutro`]);
  }
  const archivos = new Map();
  for (const [cap, lista] of ops) {
    // todo se ubicó sobre el archivo como estaba: se arma de una sola pasada
    lista.forEach((o, n) => { o.n = n; });
    lista.sort((x, y) => x.a - y.a || x.n - y.n);
    const src = codigos.get(cap), conComa = new Set();
    let out = '', i = 0;
    for (const o of lista) {
      // lo que se agrega después de una línea que se quita va en su lugar
      if (o.a < i) { if (o.texto) out += o.texto + o.sep; i = Math.max(i, o.b); continue; }
      out += src.slice(i, o.a);
      if (o.coma && !conComa.has(o.a)) { out += ','; conComa.add(o.a); }
      out += (o.sep || '') + o.texto;
      i = o.b;
    }
    if (lista.length) archivos.set(cap, out + src.slice(i));
  }
  return { archivos, puestos, sueltos };
}

async function principal() {
  const [archivo, probar] = process.argv.slice(2);
  if (!archivo) { console.error('Falta el archivo con los cambios.'); process.exit(2); }
  const cambios = leerCambios(readFileSync(archivo, 'utf8'));
  correr('./datos.mjs');
  const { archivos, puestos, sueltos } = preparar(await datosDelGuion(1), cambios);
  const decir = c => `${c.k || 'en general'}${c.antes ? ` «${c.antes.slice(0, 60)}${c.antes.length > 60 ? '…' : ''}»` : ''}`;
  console.log(`${cambios.length} cambios: ${puestos.length} para escribir en ${[...archivos.keys()].join(', ') || 'ningún archivo'}`);
  if (probar !== '--probar') {
    for (const [cap, codigo] of archivos) writeFileSync(fuente(cap), codigo);
    correr('./datos.mjs');
    correr('../godot/datos.mjs');
    const { estados } = conCambios(await datosDelGuion(2), puestos);
    const faltan = puestos.filter(c => estados.get(c.id).estado !== 'hecho' && !(c.apunte && estados.get(c.id).estado === 'puesto'));
    console.log(faltan.length ? `Revisar, no quedaron como se pidió:\n${faltan.map(c => `  ${decir(c)}`).join('\n')}` : 'Todos quedaron en el juego. Falta correr las pruebas y exportar la web.');
    if (faltan.length) process.exitCode = 1;
  }
  if (sueltos.length) console.log(`Para resolver a mano:\n${sueltos.map(([c, que]) => `  ${decir(c)}: ${que}`).join('\n')}`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) await principal();
