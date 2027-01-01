// La página del simulador: la escena como se ve en la partida, el libreto al lado, quién está, el
// buscador y los cambios. Qué se dice lo resuelve motor.js; cómo se pone en escena, escenario.js;
// los cambios y dónde se guardan, cambios.js. Los textos salen de datos.js, que se genera del guion
// del juego (tools/guion/datos.mjs).

import { DATOS as JUEGO } from './datos.js';
import { AJUSTES, ESCENAS, ESTADOS, capitulo, estadoInicial, guion, lista, motivo } from './motor.js';
import { COLOR, conCambiar, h, nombre, retrato } from './comun.js';
import { EXPLICA, MOMENTO_DE_CAIDA, abrirOFrenar, ajustes, resumen, subir, tripulacion } from './ajustes.js';
import { PORTADA, armar, cara, pasos, reubicar, suelta } from './escenario.js';
import { cambioDe, camposDe, conCambios, crearAlmacen, enTexto, leer, lineaNueva, voseo } from './cambios.js';

const $ = id => document.getElementById(id);
const CLAVE = 'cimbel.guion.v1';
const CAPITULOS = JUEGO.capitulos.map(c => c.id);
const ruta = capId => `#capitulo-${CAPITULOS.indexOf(capId) + 1}`;
const quieto = matchMedia('(prefers-reduced-motion: reduce)');
const angosta = matchMedia('(max-width: 999px)');

let estado = null;                                         // lo que se recuerda de una visita a otra
let almacen = null;
let guionCon = null;                                       // el guion con los cambios puestos: { datos, textos, estados }
let partida = null;                                        // lo que dice el motor de la partida de este capítulo
let P = [], n = 0;                                         // los pasos, y en cuál se está
let fuera = null;                                          // una línea que no se dice en esta partida, mostrada sola
let hoja = 'libreto', enInicio = true;
let edita = null;                                          // qué se está escribiendo: { que: 'linea' | 'nueva' | 'decision', k }
let solo = false, reloj = 0;                               // si avanza solo
let recien = new Set();                                    // lo que se empezó a decir con el último cambio de la partida
const abiertas = new Set(), cerradas = new Set();          // en el libreto: lo que se desplegó y lo que se plegó
let busca = { texto: '', quien: '' };

const ahora = () => fuera || P[n];
const capActual = () => capitulo(guionCon.datos, estado.cap);

// ---------- lo que se recuerda ----------

// Lo guardado en otra visita, sobre una partida nueva: solo lo que todavía vale.
function cargar(guardado) {
  const e = { cap: 'nave1', en: {}, partida: estadoInicial(JUEGO) };
  if (!guardado || typeof guardado !== 'object') return e;
  if (guardado.cap in e.partida) e.cap = guardado.cap;
  for (const [capId, p] of Object.entries(e.partida)) {
    if (typeof guardado.en?.[capId] === 'string') e.en[capId] = guardado.en[capId];
    const g = guardado.partida?.[capId];
    if (!g) continue;
    for (const grupo of ['seis', 'tropa', 'relevos', 'nuevos']) {
      for (const id of Object.keys(p[grupo] || {})) {
        if (ESTADOS[capId][grupo].includes(g[grupo]?.[id])) p[grupo][id] = g[grupo][id];
      }
    }
    if ('perdida' in p) p.perdida = !!g.perdida;
    if ('senuelo' in p) p.senuelo = !!g.senuelo;
    if ('capsulas' in p && [1, 2, 3].includes(g.capsulas)) p.capsulas = g.capsulas;
    if ('deshielo' in p && ['normal', 'corto'].includes(g.deshielo)) p.deshielo = g.deshielo;
    for (const grupo of ['carro', 'bajan', 'desconfian']) if (grupo in p && Array.isArray(g[grupo])) p[grupo] = g[grupo].filter(id => id in JUEGO.elenco);
    if ('por' in p && g.por && typeof g.por === 'object') for (const [id, por] of Object.entries(g.por)) if (id in JUEGO.elenco && por in JUEGO.elenco) p.por[id] = por;
    for (const [k, valores] of Object.entries(AJUSTES[capId] || {})) if (valores.includes(g[k])) p[k] = g[k];
  }
  return e;
}

function guardar() {
  try { localStorage.setItem(CLAVE, JSON.stringify(estado)); } catch { /* sin dónde guardar, se arranca de cero */ }
}

// ---------- rehacer lo que se dice ----------

const dichas = g => new Set(g.bloques.flatMap(b => b.tipo === 'caida' ? [b.ultima && b.k, ...b.duelo.map(d => d.k)] : b.ocurre ? b.lineas.filter(l => l.dicha).map(l => l.k) : []).filter(Boolean));

function rehacer() {
  const viejo = P[n], viejos = P;
  partida = guion(guionCon.datos, estado.cap, estado.partida[estado.cap]);
  P = pasos(guionCon.datos, estado.cap, estado.partida[estado.cap], partida);
  n = reubicar(P, viejo, viejos);
}

const MUERTE = new Set(['antes', 'muerta', 'cae', 'asedio', 'final', 'adentro', 'tunel', 'sala', 'antesala', 'vacio', 'barrido', 'lanzado', 'boca', 'rota', 'comido', 'rematado']);
const muerto = (capId, grupo, x) => MUERTE.has(x) && !(capId === 'motin' && x === 'cae');

// Quien muere en un capítulo falta en los que siguen; y si se lo devuelve, vuelve también a ellos.
function heredar(antes) {
  const e = estado.partida[estado.cap], mueren = [];
  for (const grupo of ['seis', 'tropa', 'relevos', 'nuevos']) for (const id of Object.keys(e[grupo] || {})) {
    const era = muerto(estado.cap, grupo, antes[grupo][id]), es = muerto(estado.cap, grupo, e[grupo][id]);
    if (era === es) continue;
    if (es) mueren.push(id);
    for (const capId of CAPITULOS.slice(CAPITULOS.indexOf(estado.cap) + 1)) {
      const p = estado.partida[capId], limpia = estadoInicial(JUEGO)[capId];
      for (const g of ['seis', 'tropa', 'relevos']) {
        if (!p[g] || !(id in p[g])) continue;
        const falta = g === 'tropa' ? 'muerta' : 'antes';
        if (es && !muerto(capId, g, p[g][id]) && ESTADOS[capId][g].includes(falta)) p[g][id] = falta;
        if (!es && p[g][id] === falta) p[g][id] = limpia[g][id];
      }
    }
  }
  return mueren;
}

// Cada vez que se toca algo de la partida: se rehace lo que se dice y se avisa cuánto cambió.
conCambiar(como => {
  soltarEdicion();
  const antes = structuredClone(estado.partida[estado.cap]), decia = dichas(partida);
  como();
  const mueren = heredar(antes);
  guardar();
  fuera = null; edita = null;
  rehacer();
  const dice = dichas(partida);
  recien = new Set([...dice].filter(k => !decia.has(k)));
  const salen = [...decia].filter(k => !dice.has(k)).length;
  const van = recien.size + salen;
  avisar([van === 0 ? 'No cambia nada de lo que se dice' : [recien.size && (recien.size === 1 ? 'Una línea nueva' : `${recien.size} líneas nuevas`), salen && (salen === 1 ? 'una que ya no se dice' : `${salen} que ya no se dicen`)].filter(Boolean).join(' y '),
    mueren.length && estado.cap !== CAPITULOS.at(-1) && `${lista(mueren.map(nombre))} ${mueren.length > 1 ? 'faltan' : 'falta'} también en los capítulos que siguen`].filter(Boolean).join('. ') + '.');
  pintar();
});

let apaga = 0;
function avisar(texto, boton) {
  $('avisos').replaceChildren(h('p', { class: 'toast' }, texto, boton));
  clearTimeout(apaga);
  apaga = setTimeout(() => $('avisos').replaceChildren(), boton ? 7000 : 4200);
}

// ---------- la escena ----------

let escribe = 0;                                           // el texto que se está escribiendo solo, letra por letra
let completar = null;

// Escribe el texto de a poco, como en el juego: dos letras cada 22 milésimas.
function teclear(p, texto, deGolpe, alTerminar) {
  cancelAnimationFrame(escribe);
  const va = h('span'), falta = h('span', { class: 'falta', 'aria-hidden': 'true' });
  p.replaceChildren(va, falta);
  const poner = i => { va.textContent = texto.slice(0, i); falta.textContent = texto.slice(i); };
  const fin = () => { cancelAnimationFrame(escribe); poner(texto.length); completar = null; alTerminar(); };
  if (deGolpe || quieto.matches) { fin(); return; }
  completar = fin;
  const t0 = performance.now();
  const sigue = () => {
    const i = Math.floor((performance.now() - t0) / 22) * 2;
    if (i >= texto.length) { fin(); return; }
    poner(i);
    escribe = requestAnimationFrame(sigue);
  };
  sigue();
}

let fondoPuesto = '';
function ponerFondo(nombreFondo) {
  if (nombreFondo === fondoPuesto) return;
  const [a, b] = $('fondos').children;
  const entra = a.classList.contains('esta') ? b : a, sale = entra === a ? b : a;
  fondoPuesto = nombreFondo;
  const lista = () => { if (fondoPuesto !== nombreFondo) return; entra.classList.add('esta'); sale.classList.remove('esta'); };
  entra.onload = lista;
  entra.src = `fondos/${nombreFondo}.webp`;
  if (entra.complete && entra.naturalWidth) lista();
}

function ponerCaras(ve) {
  const caras = $('telon').querySelectorAll('.cara');
  ve.caras.forEach((id, i) => {
    const img = caras[i];
    img.classList.toggle('esta', !!id);
    img.classList.toggle('habla', ve.habla === i);
    if (id && img.dataset.de !== id) { img.dataset.de = id; img.src = `retratos/grande/${id}.webp`; }
  });
}

// Pinta el paso en que se está. deGolpe: sin escribir letra por letra (al volver atrás o al saltar).
function pintarPaso(deGolpe = true) {
  clearTimeout(reloj);
  const p = ahora(), ve = p.ve, pantalla = $('pantalla');
  const telonAntes = pantalla.classList.contains('telon-bajo');
  pantalla.classList.toggle('telon-bajo', ve.telon);
  pantalla.classList.toggle('apagada', p.tipo === 'rotulo' || p.tipo === 'fin');
  pantalla.dataset.tipo = edita ? 'edita' : p.tipo;
  ponerFondo(ve.fondo);
  if (ve.telon) { $('lugar').textContent = ve.lugar; ponerCaras(ve); }
  else if (telonAntes) setTimeout(() => { if (!pantalla.classList.contains('telon-bajo')) ponerCaras({ caras: ['', ''], habla: -1 }); }, quieto.matches ? 0 : 450);
  if (ve.tiembla && !deGolpe && !quieto.matches) { pantalla.classList.remove('tiembla'); void pantalla.offsetWidth; pantalla.classList.add('tiembla'); } else pantalla.classList.remove('tiembla');
  $('efecto').textContent = p.efectos?.join(' · ') || '';
  cancelAnimationFrame(escribe); completar = null;
  for (const id of ['rotulo', 'cuadro', 'decide']) if (!(edita && id !== 'rotulo')) $(id).replaceChildren();
  if (edita) return pintarEditor(p);
  if (p.tipo === 'rotulo') $('rotulo').replaceChildren(...rotulo(p).filter(Boolean));
  else if (p.tipo === 'fin') $('rotulo').replaceChildren(...final().filter(Boolean));
  else if (p.tipo === 'decision') $('decide').replaceChildren(...decision(p).filter(Boolean));
  else {
    const t = guionCon.textos.get(p.k);
    const texto = h('p', { class: `texto${p.quien ? '' : ' acotacion'}` });
    $('cuadro').replaceChildren(...[
      !ve.telon && p.quien && h('img', { class: 'chica', src: `retratos/grande/${cara(p.quien, estado.cap, p.cara)}.webp`, alt: '' }),
      h('div', { class: 'dice' },
        h('div', { class: 'cabeza' },
          p.quien && h('b', { class: 'nombre' }, nombre(p.quien) + (p.radio ? ' · por radio' : '')),
          etiquetas(p, t).map(x => h('span', { class: 'chapa' + (x.clase ? ' ' + x.clase : '') }, x.texto)),
          t && h('button', { class: 'editar', type: 'button', 'data-k': 'editar', onclick: () => editar({ que: 'linea', k: p.k }), title: 'Tecla E' }, 'Editar')),
        texto)
    ].filter(Boolean));
    teclear(texto, p.texto, deGolpe || p.suelta, () => seguirSolo(p));
  }
  if (p.suelta) $('rotulo').replaceChildren(h('div', { class: 'no-se-dice' },
    h('p', {}, h('b', {}, 'En esta partida no se dice'), `: ${porQueNo(p.k)}.`),
    guionCon.textos.get(p.k)?.obj.quitada ? h('button', { class: 'boton oro', type: 'button', 'data-k': 'reponer', onclick: () => reponer(p.k) }, 'Volver a ponerla')
      : h('button', { class: 'boton oro', type: 'button', 'data-k': 'armar', onclick: ev => armarPartida(p.k, ev.currentTarget) }, 'Armar una partida en que se diga'),
    h('button', { class: 'boton', type: 'button', 'data-k': 'volver-partida', onclick: () => { fuera = null; pintarPaso(); marcarLibreto(); pintarMandos(); } }, 'Volver a la escena')));
  if (p.tipo === 'rotulo') seguirSolo(p);
}

function etiquetas(p, t) {
  const out = [];
  if (p.aparte) out.push({ texto: p.aparte });
  const l = p.l;
  if (l?.dicha && p.quien) {
    if (l.porFalta?.length) out.push({ texto: `porque falta ${lista(l.porFalta.map(nombre))}` });
    if (l.enLugarDe && !l.porFalta.includes(l.enLugarDe)) out.push({ texto: `en lugar de ${nombre(l.enLugarDe)}` });
  }
  if (t?.cambio?.campos || t?.nueva) out.push({ texto: t.nueva ? 'Línea nueva' : 'Cambiado', clase: 'cambiado' });
  if (t?.cambio?.apunte) out.push({ texto: 'Con nota', clase: 'cambiado' });
  return out;
}

const LLAMADAS = { caida: 'Alguien cae', escena: 'Escena' };
function rotulo(p) {
  if (p.caida) {
    const b = p.caida, capsula = b.como === 'capsula';
    return [h('p', { class: 'antes' }, LLAMADAS.caida),
      h('h2', {}, capsula ? `Se rompe la cápsula de ${nombre(b.id)}` : `Cae ${nombre(b.id)}`),
      h('p', {}, capsula ? 'Muere sin llegar a despertar.' : b.cuando ? `${nombre(b.id)} ${b.cuando}.` : `Pasa ${MOMENTO_DE_CAIDA[estado.cap][b.momento]}.`),
      b.nota && h('p', { class: 'queda' }, b.nota)];
  }
  if (p.texto) return [h('p', { class: 'antes' }, 'En la pelea'), h('h2', {}, p.texto)];
  const b = p.bloque, orden = partida.bloques.filter(x => x.tipo === 'escena' && x.ocurre && !x.opcional).indexOf(b) + 1;
  return [h('p', { class: 'antes' }, b.opcional ? b.rotulo || 'En la mesa' : `${LLAMADAS.escena} ${orden}`), h('h2', {}, b.titulo), h('p', {}, b.cuando), b.deja && h('p', { class: 'queda' }, `Deja: ${b.deja}.`)];
}

function final() {
  const sigue = CAPITULOS[CAPITULOS.indexOf(estado.cap) + 1], cap = capActual();
  return [h('p', { class: 'antes' }, `Fin del capítulo ${cap.numero}`), h('h2', {}, cap.titulo),
    resumen(cap, estado.partida[estado.cap], partida),
    h('div', { class: 'botones' },
      sigue && h('a', { class: 'boton oro', href: ruta(sigue), 'data-k': 'sigue-cap', onclick: () => { delete estado.en[sigue]; } }, `Seguir con «${capitulo(JUEGO, sigue).titulo}»`),
      h('button', { class: 'boton', type: 'button', 'data-k': 'de-nuevo', onclick: () => ir(0) }, 'Volver a empezar'))];
}

// Lo que se pregunta: se contesta ahí mismo y la escena sigue con lo que corresponda.
function decision(p) {
  const l = p.l, e = estado.partida[estado.cap], t = guionCon.textos.get(p.k), grupo = l.varios;
  const elegir = o => tocar(() => {
    if (l.varios) subir(e, guion(guionCon.datos, estado.cap, e).hechos, o.v, l.clave);
    else if (l.clave === 'apertura') abrirOFrenar(estado.cap, e, o.v);
    else e[l.clave] = o.v;
  }, !l.varios);
  return [
    h('div', { class: 'cabeza' }, h('p', { class: 'antes' }, l.parejas ? 'Se arman las parejas' : 'Decide quien juega'), t?.cambio?.campos && h('span', { class: 'chapa cambiado' }, 'Cambiado'),
      h('button', { class: 'editar', type: 'button', 'data-k': 'editar', title: 'Tecla E', onclick: () => editar({ que: 'decision', k: p.k }) }, 'Editar')),
    h('h2', {}, l.titulo),
    l.nota && h('p', { class: 'nota' }, l.nota),
    l.parejas && h('ul', { class: 'parejas' }, l.parejas.map(x => h('li', {}, x.length > 1 ? lista(x.map(nombre)) : `${nombre(x[0])}, sin cable`))),
    l.parejas && h('p', { class: 'nota' }, 'Son las que propone el juego. Cambiarlas no cambia lo que se dice.'),
    h('div', { class: `opciones${grupo ? ' gente' : ''}` }, l.opciones.map(o => h('button', {
      class: 'opcion', type: 'button', 'data-k': `opcion-${l.clave}-${o.v}`, 'aria-pressed': String(grupo ? l.elegida.includes(o.v) : o.v === l.elegida), onclick: () => elegir(o)
    }, grupo && retrato(o.v), h('strong', {}, o.name), o.text && h('span', {}, o.text)))),
    (grupo || l.parejas) && h('div', { class: 'botones' }, h('button', { class: 'boton oro', type: 'button', 'data-k': 'listos', onclick: () => avanzar() }, 'Seguir'))];
}

// Contesta una decisión: se rehace la partida y, si era una sola respuesta, se sigue de largo.
function tocar(como, sigue) {
  const viejas = dichas(partida);
  como(); guardar(); rehacer();
  recien = new Set([...dichas(partida)].filter(k => !viejas.has(k)));
  pintarLibreto(); pintarQuien();
  if (sigue) avanzar(true); else { pintarPaso(); pintarMandos(); }
}

// ---------- andar por la escena ----------

function ir(i, { deGolpe = true, mover = true } = {}) {
  if (edita) {                                             // al guardar lo escrito, los pasos se pueden correr de lugar
    const a = P[i];
    soltarEdicion();
    const j = P.findIndex(p => p.escena === a?.escena && p.tipo === a.tipo && (a.k ? p.k === a.k : p.id === a.id));
    if (j >= 0) i = j;
  }
  fuera = null;
  n = Math.max(0, Math.min(P.length - 1, i));
  estado.en[estado.cap] = P[n].id;
  guardar();
  pintarPaso(deGolpe); pintarMandos(); marcarLibreto(mover);
  const q = P[n + 1]?.ve;                                   // lo que viene, para que no parpadee
  if (q) { new Image().src = `fondos/${q.fondo}.webp`; for (const c of q.caras) if (c) new Image().src = `retratos/grande/${c}.webp`; }
}
function avanzar(forzar) {
  if (edita && fuera) { soltarEdicion(); pintarPaso(); return; }
  if (completar && !forzar && !edita) { completar(); return; }
  if (fuera) { fuera = null; pintarPaso(); pintarMandos(); marcarLibreto(); return; }
  if (n < P.length - 1) ir(n + 1, { deGolpe: false }); else parar();
}
const volver = () => { parar(); if (fuera) ir(n); else ir(n - 1); };
function saltarEscena() {
  const de = P[n].escena;
  let i = n;
  while (i < P.length - 1 && P[i].escena === de) i++;
  ir(i, { deGolpe: false });
}
function parar() { if (solo) { solo = false; clearTimeout(reloj); pintarMandos(); } }
function seguirSolo(p) {
  if (!solo || edita || p !== P[n]) return;
  if (p.tipo === 'decision' || p.tipo === 'fin') { parar(); return; }
  clearTimeout(reloj);
  reloj = setTimeout(() => { if (solo) avanzar(true); }, p.tipo === 'rotulo' ? 2200 : 900 + Math.min(5000, (p.texto || '').length * 32));
}

function pintarMandos() {
  const p = P[n];
  const tramos = [];
  P.forEach((x, i) => { const u = tramos.at(-1); if (u?.escena === x.escena) u.hasta = i; else tramos.push({ escena: x.escena, desde: i, hasta: i, nombre: x.bloque?.titulo || (x.caida ? `Cae ${nombre(x.caida.id)}` : 'El final') }); });
  const lineas = P.filter(x => x.k), voy = lineas.filter(x => P.indexOf(x) <= n).length;
  const esta = tramos.find(t => t.desde <= n && n <= t.hasta);
  conservarFoco(() => $('mandos').replaceChildren(
    h('div', { class: 'linea-de-tiempo' }, tramos.map(t => h('button', {
      type: 'button', class: 'tramo', title: t.nombre, 'aria-label': `Ir a: ${t.nombre}`, 'aria-current': t === esta ? 'step' : null, style: `flex-grow:${t.hasta - t.desde + 1};--va:${n >= t.hasta ? 1 : n < t.desde ? 0 : (n - t.desde + 1) / (t.hasta - t.desde + 1)}`, onclick: () => ir(t.desde)
    }))),
    h('div', { class: 'botones' },
      h('button', { class: 'boton', type: 'button', 'data-k': 'atras', disabled: n === 0 && !fuera, onclick: volver }, 'Atrás'),
      h('button', { class: 'boton oro', type: 'button', 'data-k': 'seguir', disabled: p.tipo === 'fin' && !fuera, onclick: () => avanzar() }, 'Seguir'),
      h('button', { class: 'boton', type: 'button', 'data-k': 'solo', 'aria-pressed': String(solo), onclick: () => { solo = !solo; pintarMandos(); if (solo) { if (!completar) seguirSolo(P[n]); } } }, solo ? 'Pausa' : 'Automático'),
      h('button', { class: 'boton', type: 'button', 'data-k': 'saltar', disabled: p.tipo === 'fin', onclick: () => { parar(); saltarEscena(); } }, 'Saltar escena'),
      h('p', { class: 'donde' }, h('b', {}, esta?.nombre || ''), ` ${voy} de ${lineas.length}`))));
}

// ---------- escribir ----------

function editar(que) {
  if (que.que !== 'nueva') soltarEdicion();
  if (fuera && que.k !== fuera.k) fuera = null;
  parar();
  edita = { ...que };
  pintarPaso();
}
// Lo que se estaba escribiendo no se pierde al irse a otro lado: si cambió algo, se guarda.
function soltarEdicion() {
  if (!edita) return;
  const guarda = edita.guarda, campos = [...$('pantalla').querySelectorAll('.editor textarea')];
  const escrito = campos.some(x => x.value.trim() !== x.dataset.era.trim()) && $('ed-texto')?.value.trim() !== '';
  if (escrito && guarda) guarda();
  edita = null;
}
function dejarDeEditar() { edita = null; pintarPaso(); pintarMandos(); }

function pintarEditor(p) {
  const t = guionCon.textos.get(edita.k);
  if (!t) { edita = null; pintarPaso(); return; }
  const donde = edita.que === 'decision' ? $('decide') : $('cuadro');
  (donde === $('decide') ? $('cuadro') : $('decide')).replaceChildren();
  donde.replaceChildren(...(edita.que === 'nueva' ? editorNueva(t) : edita.que === 'decision' ? editorDecision(t) : editorLinea(t, p)));
  const campo = donde.querySelector('textarea, input');
  donde.querySelectorAll('textarea').forEach(x => { x.dataset.era = x.value; crecer(x); });
  campo?.focus({ preventScroll: true });
  campo?.setSelectionRange?.(campo.value.length, campo.value.length);
}

function crecer(x) { x.style.height = 'auto'; x.style.height = `${x.scrollHeight + 2}px`; }

// Un campo para escribir, con lo que conviene saber de lo que se escribe.
function campo(id, rotuloCampo, valor, mas = {}) {
  const pista = h('p', { class: 'pista' });
  const mirar = texto => {
    const v = voseo(texto), datos = [...new Set((texto.match(/\{\w+\}/g) || []))];
    pista.textContent = [datos.length && `Lo que está entre llaves lo completa el juego: ${datos.join(', ')}.`, v && `La tripulación habla en español neutro: conviene cambiar «${v}».`].filter(Boolean).join(' ');
    pista.classList.toggle('ojo', !!v);
  };
  const area = h('textarea', { id, rows: 1, spellcheck: 'true', lang: 'es', 'aria-label': rotuloCampo || 'Lo que dice', ...mas, oninput: ev => { crecer(ev.target); if (!mas.libre) mirar(ev.target.value); }, onkeydown: ev => { if (ev.key === 'Enter' && (ev.metaKey || ev.ctrlKey || (!ev.shiftKey && !mas.libre))) { ev.preventDefault(); ev.target.closest('.editor').querySelector('[data-k="guardar"]').click(); } } });
  area.value = valor;
  if (!mas.libre) mirar(valor);
  return h('label', { class: 'campo' }, rotuloCampo && h('span', {}, rotuloCampo), area, pista);
}
const valor = id => $(id).value.replace(/\s+/g, ' ').trim();

function botonesDelEditor(guardarlo, ...mas) {
  edita.guarda = guardarlo;
  return h('div', { class: 'botones' },
    h('button', { class: 'boton oro', type: 'button', 'data-k': 'guardar', onclick: guardarlo }, 'Guardar'),
    h('button', { class: 'boton', type: 'button', 'data-k': 'cancelar', onclick: dejarDeEditar }, 'Cancelar'),
    h('span', { class: 'hueco' }), ...mas);
}

function reponer(k) {
  const t = guionCon.textos.get(k);
  anotar(t, cambioDe(t, { quita: false }, Date.now()), 'La línea se vuelve a decir.');
  irA(k);
}

// Anota un cambio (o lo borra, si el texto quedó como estaba) y vuelve a la escena.
function anotar(t, cambio, que) {
  const id = t.nueva ? t.k : t.cambio?.id || t.k;
  edita = null;
  if (cambio) almacen.poner(cambio); else if (t.cambio) almacen.sacar(id);
  avisar(que, h('button', { class: 'boton', type: 'button', onclick: () => { ponerHoja('cambios'); } }, 'Ver los cambios'));
}

function editorLinea(t, p) {
  const apunte = t.cambio?.apunte || '';
  const listo = () => {
    const texto = valor('ed-texto'), nota = $('ed-nota').value.trim();
    if (!texto) { avisar('Para que no se diga, está «Quitar la línea».'); return; }
    const c = cambioDe(t, { campos: { text: texto }, quita: false, apunte: nota }, Date.now());
    if (!c && !t.cambio) { dejarDeEditar(); return; }
    anotar(t, c, c ? 'Guardado. Todavía no está en el juego.' : 'Quedó como estaba.');
  };
  const quitar = () => {
    if (t.nueva) { edita = null; almacen.sacar(t.k); avisar('Línea quitada.'); return; }
    anotar(t, cambioDe(t, { quita: true }, Date.now()), 'La línea ya no se dice.');
  };
  const fija = t.escena === 'gritos' || t.cap === 'elenco';
  return [h('div', { class: 'editor' },
    h('div', { class: 'cabeza' }, h('b', { class: 'nombre' }, t.nueva ? 'Línea nueva' : p.quien ? nombre(p.quien) : 'Acotación'),
      [].concat(t.obj.who || []).length > 1 && h('span', { class: 'chapa' }, `o quien esté: ${lista([].concat(t.obj.who).filter(id => id !== p.quien && id in JUEGO.elenco).slice(0, 4).map(nombre))}${[].concat(t.obj.who).length > 5 ? '…' : ''}`),
      t.obj.junta && h('span', { class: 'chapa' }, 'se dice igual en otras escenas: cambia en todas')),
    campo('ed-texto', '', leer(t)),
    t.cambio?.campos?.text && h('p', { class: 'original' }, h('b', {}, 'En el juego: '), t.cambio.campos.text.antes),
    campo('ed-nota', 'Nota para Claude, si hace falta', apunte, { libre: true, placeholder: 'Que suene más seco, que lo diga otro, que se diga solo si…' }),
    botonesDelEditor(listo,
      !fija && h('button', { class: 'boton', type: 'button', 'data-k': 'otra', onclick: () => { const k = t.k; soltarEdicion(); editar({ que: 'nueva', k }); } }, 'Agregar una línea después'),
      t.cambio && !t.nueva && h('button', { class: 'boton', type: 'button', 'data-k': 'original', onclick: () => anotar(t, null, 'Quedó como en el juego.') }, 'Volver al original'),
      !fija && !t.obj.quitada && h('button', { class: 'boton rojo', type: 'button', 'data-k': 'quitar', onclick: quitar }, 'Quitar la línea')))];
}

function editorNueva(t) {
  const estan = partida.hechos.aBordo || capActual().tripulacion;
  const gente = Object.keys(JUEGO.elenco).sort((a, b) => estan.includes(b) - estan.includes(a));
  const quien = h('select', { id: 'ed-quien' }, h('option', { value: '' }, 'Nadie: es una acotación'), gente.map(id => h('option', { value: id }, nombre(id) + (estan.includes(id) ? '' : ' (no está en esta partida)'))));
  const escucha = P[n]?.ve.caras.map(c => gente.find(id => c === id || c.startsWith(`${id}-`) || c === `${id}Casco`)).find(id => id && id !== t.quien);
  quien.value = escucha || estan.find(id => id !== t.quien) || '';
  const listo = () => {
    const texto = valor('ed-texto');
    if (!texto) { $('ed-texto').focus(); return; }
    const c = lineaNueva(t, $('ed-quien').value, texto, Date.now());
    edita = null;
    almacen.poner(c);
    const i = P.findIndex(p => p.k === c.id);
    if (i >= 0) ir(i);
    avisar('Línea agregada. Todavía no está en el juego.');
  };
  return [h('div', { class: 'editor' },
    h('p', { class: 'original' }, h('b', {}, 'Después de: '), leer(t) || t.obj.titulo),
    h('label', { class: 'campo' }, h('span', {}, 'Quién habla'), quien),
    campo('ed-texto', 'Lo que dice', ''),
    botonesDelEditor(listo))];
}

function editorDecision(t) {
  const campos = camposDe(t);
  const listo = () => {
    const c = cambioDe(t, { campos: Object.fromEntries(campos.map(([k]) => [k, valor(`ed-${k}`) || leer(t, k)])), apunte: $('ed-nota').value.trim() }, Date.now());
    if (!c && !t.cambio) { dejarDeEditar(); return; }
    anotar(t, c, c ? 'Guardado. Todavía no está en el juego.' : 'Quedó como estaba.');
  };
  return [h('div', { class: 'editor' },
    campos.map(([k, rotuloCampo]) => campo(`ed-${k}`, rotuloCampo, leer(t, k))),
    campo('ed-nota', 'Nota para Claude, si hace falta', t.cambio?.apunte || '', { libre: true }),
    botonesDelEditor(listo, t.cambio && h('button', { class: 'boton', type: 'button', 'data-k': 'original', onclick: () => anotar(t, null, 'Quedó como en el juego.') }, 'Volver al original')))];
}

// ---------- ir a una línea, esté o no en esta partida ----------

function tituloDe(capId, escena) {
  if (capId === 'elenco') return `Cuando cae ${nombre(escena)}`;
  if (escena === 'gritos' || escena.startsWith('cruce-')) return 'Cuando se cruzan';
  if (escena.startsWith('cae-')) return `Cuando cae ${nombre(escena.slice(4))}`;
  const cap = capitulo(JUEGO, capId);
  if (escena.startsWith('charla-')) return cap.charlas.find(ch => `charla-${ch.id}` === escena)?.titulo || '';
  return ESCENAS[capId].find(x => x.id === escena || x.versiones?.includes(escena))?.titulo || ESCENAS[capId].find(x => x.id === escena.split('_')[0])?.titulo || '';
}
const contexto = t => t.cap === 'elenco' ? tituloDe(t.cap, t.escena) : `${capitulo(JUEGO, t.cap).numero}. ${capitulo(JUEGO, t.cap).titulo} · ${tituloDe(t.cap, t.escena)}`;

function porQueNo(k) {
  const t = guionCon.textos.get(k);
  if (t?.obj.quitada) return 'se quitó';
  for (const b of partida.bloques) {
    if (b.tipo === 'caida') continue;
    const l = b.lineas.find(x => x.k === k);
    if (l) return !b.ocurre ? b.porque : l.motivo || 'no le toca a nadie';
  }
  if (t?.cap === 'elenco') return `${nombre(t.escena)} no cae`;
  const cond = t?.obj.si?.[0];
  return cond ? motivo(cond, JUEGO) || 'es de otra versión de la escena' : 'es de otra versión de la escena';
}

function irA(k) {
  const t = guionCon.textos.get(k);
  if (!t) return;
  soltarEdicion();
  const capId = t.cap === 'elenco' ? enInicio ? 'nave1' : estado.cap : t.cap;
  parar();
  if (enInicio || capId !== estado.cap) entrar(capId, false);
  const i = P.findIndex(p => p.k === k);
  if (i >= 0) ir(i);
  else { fuera = suelta(guionCon.datos, estado.cap, t); pintarPaso(); pintarMandos(); marcarLibreto(); }
  if (angosta.matches) scrollTo({ top: 0, behavior: quieto.matches ? 'auto' : 'smooth' });
}

async function armarPartida(k, boton) {
  const t = guionCon.textos.get(k), capId = estado.cap;
  boton.disabled = true; boton.textContent = 'Buscando…';
  let si = [...(t.obj.si || [])], quien = [].concat(t.obj.who || []).filter(id => id in JUEGO.elenco);
  if (t.cap === 'elenco') { si = [`con:${t.escena}`]; quien = [t.quien, t.escena].filter(Boolean); }
  const x = await armar(guionCon.datos, capId, estado.partida[capId], k, { escena: t.cap === 'elenco' ? '' : t.escena, condiciones: si, quien }, () => new Promise(r => setTimeout(r)));
  if (estado.cap !== capId || fuera?.k !== k) return;
  if (!x) { boton.textContent = 'No encontré cómo'; avisar('No encontré una partida suelta en que se diga. Se puede leer y editar igual.'); return; }
  const antes = estado.partida[capId], otros = [];
  for (const g of ['seis', 'tropa', 'relevos', 'nuevos']) for (const id of Object.keys(x[g] || {})) if (x[g][id] !== antes[g][id]) otros.push(nombre(id));
  const sueltos = Object.keys(AJUSTES[capId] || {}).some(c => x[c] !== antes[c]);
  estado.partida[capId] = x;
  guardar(); fuera = null; rehacer(); pintar();
  irA(k);
  avisar(`Partida armada${otros.length ? `: cambia lo que pasa con ${lista([...new Set(otros)])}` : sueltos ? ': cambia lo que se decidió' : ''}.`);
}

// ---------- el libreto ----------

function pintarLibreto() {
  if (hoja !== 'libreto' || enInicio) return;
  const de = new Map(P.map((p, i) => [p.id, i]));
  const secciones = [];
  let orden = 0;
  for (const b of partida.bloques) {
    if (b.tipo === 'caida') {
      const i = de.get(`cae-${b.id}|titulo`);
      secciones.push(h('section', { class: 'parte cae' },
        h('button', { type: 'button', class: 'titulo', 'data-i': i, onclick: () => ir(i) }, b.como === 'capsula' ? `Se rompe la cápsula de ${nombre(b.id)}` : `Cae ${nombre(b.id)}`),
        h('div', { class: 'renglones' }, P.filter(p => p.escena === `cae-${b.id}` && p.tipo === 'linea').map(p => renglon({ quien: p.quien, texto: p.texto, k: p.k }, P.indexOf(p))))));
      continue;
    }
    if (b.ocurre && !b.opcional) orden++;
    const plegada = b.ocurre ? cerradas.has(b.id) : !abiertas.has(b.id);
    const plegar = () => { const s = b.ocurre ? cerradas : abiertas; if (s.has(b.id)) s.delete(b.id); else s.add(b.id); conservarFoco(pintarLibreto); };
    secciones.push(h('section', { class: `parte${b.ocurre ? '' : ' no'}` },
      h('button', { type: 'button', class: 'titulo', 'data-k': `parte-${b.id}`, 'aria-expanded': String(!plegada), onclick: plegar },
        h('span', { class: 'num' }, !b.ocurre ? '–' : b.opcional ? '·' : String(orden)), h('span', {}, b.titulo), !b.ocurre && h('em', {}, `No ocurre: ${b.porque}`)),
      !plegada && h('div', { class: 'renglones' }, renglones(b, de))));
  }
  const lugar = $('contenido'), alto = lugar.scrollTop;
  lugar.replaceChildren(h('div', { class: 'libreto' }, secciones));
  lugar.scrollTop = alto;
  marcarLibreto(false);
}

// Las líneas de una escena. Las que no se dicen van plegadas, de a tandas.
function renglones(b, de) {
  const out = [];
  let mudas = [];
  const cerrar = () => {
    if (!mudas.length) return;
    const grupo = mudas, clave = `${b.id}|${grupo[0].k}`;
    mudas = [];
    if (abiertas.has(clave) || !b.ocurre) out.push(...grupo.map(l => renglon(l, -1)));
    if (b.ocurre) out.push(h('button', { type: 'button', class: 'mas', 'data-k': `mas-${clave}`, 'aria-expanded': String(abiertas.has(clave)), onclick: () => { if (abiertas.has(clave)) abiertas.delete(clave); else abiertas.add(clave); conservarFoco(pintarLibreto); } },
      abiertas.has(clave) ? 'Plegar' : grupo.length === 1 ? '+ 1 línea según la partida' : `+ ${grupo.length} líneas según la partida`));
  };
  b.lineas.forEach((l, i) => {
    if (l.tipo === 'efecto' && !l.texto) return;
    if (!l.dicha || !b.ocurre) { mudas.push(l); return; }
    cerrar();
    out.push(l.tipo === 'efecto' ? h('p', { class: 'entre' }, l.texto) : renglon(l, de.get(`${b.id}|${i}`)));
  });
  cerrar();
  return out;
}

function renglon(l, i) {
  const alPrincipio = l.k.startsWith('nave1.intro');        // todavía no puede faltar nadie
  const t = guionCon.textos.get(l.k), c = t?.cambio, decide = l.tipo === 'decision';
  return h('button', {
    type: 'button', class: `renglon${i < 0 ? ' muda' : ''}${l.quien ? '' : ' sin'}${decide ? ' pregunta' : ''}${recien.has(l.k) && i >= 0 ? ' recien' : ''}${c ? ' tocada' : ''}${t?.obj.quitada ? ' quitada' : ''}`,
    'data-i': i >= 0 ? i : null, 'data-k': `r-${l.k}`, style: l.quien ? `--c:${COLOR[l.quien]}` : null, title: i < 0 ? `No se dice: ${l.motivo}` : null,
    onclick: () => { parar(); if (i >= 0) { ir(i, { mover: false }); alTope(); } else irA(l.k); }
  }, l.quien && h('b', {}, nombre(l.quien), l.estrella && !alPrincipio && h('i', { title: `Solo lo dice ${nombre(l.quien)}: si falta, se pierde` }, ' ★')),
    h('span', {}, decide ? l.titulo : l.texto),
    decide && i >= 0 && !l.parejas && h('em', {}, l.varios ? lista(l.elegida.map(nombre)) : l.opciones.find(o => o.v === l.elegida)?.name || ''),
    i < 0 && l.motivo && h('em', {}, l.motivo));
}
const alTope = () => { if (angosta.matches) scrollTo({ top: 0, behavior: quieto.matches ? 'auto' : 'smooth' }); };

function marcarLibreto(mover = true) {
  if (hoja !== 'libreto' || enInicio) return;
  const c = $('contenido');
  c.querySelector('[aria-current]')?.removeAttribute('aria-current');
  let i = fuera ? -1 : n;
  let el = fuera ? c.querySelector(`[data-k="r-${CSS.escape(fuera.k)}"]`) : c.querySelector(`[data-i="${i}"]`);
  if (!el && !fuera && P[n].tipo === 'rotulo' && P[n].bloque) el = c.querySelector(`[data-k="parte-${CSS.escape(P[n].escena)}"]`);
  if (!el) return;
  el.setAttribute('aria-current', 'true');
  if (!mover || angosta.matches) return;
  const r = el.getBoundingClientRect(), R = c.getBoundingClientRect();
  if (r.top < R.top + 50 || r.bottom > R.bottom - 90) c.scrollTo({ top: c.scrollTop + r.top - R.top - R.height * .32, behavior: quieto.matches ? 'auto' : 'smooth' });
  else c.scrollTo({ top: c.scrollTop, behavior: 'instant' });       // ya se ve: que no siga corriendo hacia la de antes
}

// ---------- quién está ----------

function pintarQuien() {
  const cap = capActual(), e = estado.partida[estado.cap];
  const mas = ajustes(cap, e, partida), eraAbierto = $('quien').querySelector('details')?.open;
  conservarFoco(() => $('quien').replaceChildren(
    h('div', { class: 'cabeza' }, h('h2', {}, 'Quién está'), h('p', { class: 'pista' }, 'Tocar un retrato saca o devuelve a alguien, y la escena cambia con eso.'),
      h('button', { class: 'boton', type: 'button', 'data-k': 'todos', onclick: () => tocarTodo() }, 'Todos vivos')),
    tripulacion(cap, e, partida),
    EXPLICA[cap.id] && h('details', { class: 'explica' }, h('summary', {}, 'Qué quiere decir cada caída'), h('p', { class: 'pista' }, EXPLICA[cap.id])),
    mas.length > 0 && h('details', { class: 'paso', open: eraAbierto ?? !angosta.matches }, h('summary', {}, h('h2', {}, 'Qué pasó y qué se decide')), h('div', { class: 'bloques' }, mas))));
}
function tocarTodo() {
  const decia = dichas(partida);
  estado.partida[estado.cap] = estadoInicial(JUEGO)[estado.cap];
  fuera = null; edita = null; guardar(); rehacer();
  recien = new Set([...dichas(partida)].filter(k => !decia.has(k)));
  pintar();
}

// ---------- buscar ----------

const sinTildes = s => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

function pintarBuscar() {
  const entrada = h('input', { type: 'search', id: 'busca', placeholder: 'Una palabra, o una frase', autocomplete: 'off', 'aria-label': 'Buscar en todo el guion', oninput: ev => { busca.texto = ev.target.value; pintarResultados(); } });
  entrada.value = busca.texto;
  $('contenido').replaceChildren(h('div', { class: 'buscar' }, entrada,
    h('div', { class: 'quienes', role: 'group', 'aria-label': 'Solo lo que dice' }, Object.keys(JUEGO.elenco).map(id => h('button', { type: 'button', 'data-k': `de-${id}`, title: nombre(id), 'aria-label': nombre(id), 'aria-pressed': String(busca.quien === id), onclick: () => { busca.quien = busca.quien === id ? '' : id; conservarFoco(pintarBuscar); } }, retrato(id)))),
    h('div', { id: 'resultados', class: 'resultados', 'aria-live': 'polite' })));
  pintarResultados();
}

function pintarResultados() {
  const q = sinTildes(busca.texto.trim());
  if (q.length < 2 && !busca.quien) { $('resultados').replaceChildren(h('p', { class: 'pista' }, 'Busca en los nueve capítulos, también en lo que en esta partida no se dice. Tocar un resultado lleva a esa línea.')); return; }
  const hay = [];
  for (const t of guionCon.textos.values()) {
    if (busca.quien && ![].concat(t.obj.who || t.quien || []).includes(busca.quien)) continue;
    const textos = t.obj.elige ? camposDe(t).map(([k]) => leer(t, k)) : [leer(t)];
    const texto = textos.find(x => sinTildes(x).includes(q));
    if (texto) hay.push([t, texto]);
  }
  const orden = t => t.cap === 'elenco' ? 99 : CAPITULOS.indexOf(t.cap);
  hay.sort((a, b) => orden(a[0]) - orden(b[0]));
  const marca = texto => {
    const i = q ? sinTildes(texto).indexOf(q) : -1;
    return i < 0 || sinTildes(texto).length !== texto.length ? [texto] : [texto.slice(0, i), h('mark', {}, texto.slice(i, i + q.length)), texto.slice(i + q.length)];
  };
  $('resultados').replaceChildren(h('p', { class: 'pista' }, hay.length === 0 ? 'No aparece.' : hay.length === 1 ? 'Una línea.' : `${hay.length} líneas${hay.length > 80 ? ': van las primeras 80' : ''}.`),
    ...hay.slice(0, 80).map(([t, texto]) => h('button', { type: 'button', class: `renglon hallado${t.quien ? '' : ' sin'}`, 'data-k': `h-${t.k}`, style: COLOR[t.quien] ? `--c:${COLOR[t.quien]}` : null, onclick: () => irA(t.k) },
      h('small', {}, contexto(t)), COLOR[t.quien] && h('b', {}, nombre(busca.quien || t.quien)), h('span', {}, marca(texto)))));
}

// ---------- los cambios ----------

function pintarCambios() {
  const todos = almacen.lista(), cambios = todos.filter(c => c.id !== 'nota:general'), general = almacen.docs['nota:general']?.apunte || '';
  const enPagina = almacen.modo === 'artefacto';
  const orden = c => c.cap === 'elenco' ? 99 : CAPITULOS.indexOf(c.cap);
  const caja = h('textarea', { id: 'nota-general', class: 'general', rows: 2, lang: 'es', placeholder: 'Algo más general: cómo habla alguien, una escena que no convence…', 'aria-label': 'Algo más para Claude', oninput: ev => crecer(ev.target), onchange: ev => {
    const apunte = ev.target.value.trim();
    if (apunte) almacen.poner({ id: 'nota:general', k: '', cap: '', escena: '', quien: '', antes: '', apunte, ts: Date.now() }); else if (general) almacen.sacar('nota:general');
  } });
  caja.value = general;
  $('contenido').replaceChildren(h('div', { class: 'cambios' },
    h('p', { class: 'como' }, enPagina
      ? 'Los cambios quedan guardados en esta página. Cuando estén listos, basta con decirle a Claude en el chat que los pase al juego.'
      : almacen.modo === 'conectando' ? 'Abriendo los cambios guardados…'
        : 'Los cambios quedan guardados en este navegador. Para pasarlos al juego, copiarlos y pegarlos en el chat con Claude.'),
    almacen.error && h('p', { class: 'mal' }, almacen.error),
    !cambios.length && h('div', { class: 'nada' }, h('p', {}, 'Todavía no hay cambios.'), h('p', { class: 'pista' }, 'En cualquier línea de una escena, «Editar» la cambia ahí mismo: el texto, quién habla después, o una nota.')),
    [...cambios].sort((a, b) => orden(a) - orden(b)).map(c => ficharCambio(c)),
    h('label', { class: 'campo' }, h('span', {}, 'Algo más para Claude'), caja),
    todos.length > 0 && h('button', { class: `boton${enPagina ? '' : ' oro'}`, type: 'button', 'data-k': 'copiar', onclick: copiar }, 'Copiar todos los cambios')));
  crecer(caja);
}

function ficharCambio(c) {
  const e = guionCon.estados.get(c.id) || { estado: 'perdido', k: '' };
  return h('article', { class: `cambio ${e.estado}` },
    h('small', {}, contexto(c)),
    h('div', { class: 'de' }, COLOR[c.quien] && h('b', { style: `--c:${COLOR[c.quien]}` }, nombre(c.quien)), c.nueva && h('span', { class: 'chapa cambiado' }, 'Línea nueva'), c.quita && h('span', { class: 'chapa rojo' }, 'Se quita'),
      e.estado === 'hecho' && h('span', { class: 'chapa verde' }, 'Ya está en el juego'), e.estado === 'perdido' && h('span', { class: 'chapa rojo' }, 'En el juego esa línea ya no está igual')),
    c.nueva && h('p', { class: 'ahora' }, c.nueva.text),
    Object.values(c.campos || {}).flatMap(x => [h('p', { class: 'antes' }, x.antes), h('p', { class: 'ahora' }, x.ahora)]),
    c.quita && !c.campos && h('p', { class: 'antes' }, c.antes),
    c.apunte && !c.campos && !c.quita && !c.nueva && h('p', { class: 'ahora' }, c.antes),
    c.apunte && h('p', { class: 'apunte' }, h('b', {}, 'Nota: '), c.apunte),
    h('div', { class: 'botones' },
      e.k && h('button', { class: 'boton', type: 'button', 'data-k': `ver-${c.id}`, onclick: () => irA(e.k) }, 'Ver en la escena'),
      h('button', { class: 'boton', type: 'button', 'data-k': `des-${c.id}`, onclick: () => { almacen.sacar(c.id); avisar(e.estado === 'hecho' ? 'Sacado de la lista.' : 'Deshecho.', h('button', { class: 'boton', type: 'button', onclick: () => almacen.poner(c) }, 'Volver a ponerlo')); } }, e.estado === 'hecho' ? 'Sacar de la lista' : 'Deshacer')));
}

async function copiar() {
  const texto = enTexto(almacen.lista(), JUEGO.elenco, c => c.id === 'nota:general' ? 'En general' : contexto(c));
  try { await navigator.clipboard.writeText(texto); avisar('Copiado. Falta pegarlo en el chat con Claude.'); }
  catch {
    const caja = h('textarea', { class: 'para-copiar', readonly: true, rows: 8, 'aria-label': 'Los cambios, para copiar a mano' });
    caja.value = texto;
    $('contenido').append(caja);
    caja.focus(); caja.select();
    avisar('El navegador no dejó copiar. El texto quedó seleccionado para copiarlo a mano.');
  }
}

// ---------- las pestañas, la barra y la primera pantalla ----------

function ponerHoja(cual) {
  hoja = cual;
  document.body.dataset.hoja = cual;
  pintarPestanias(); pintarHoja();
  $('contenido').scrollTop = 0;
}
function pintarHoja() {
  if (hoja === 'libreto') { pintarLibreto(); marcarLibreto(); } else if (hoja === 'buscar') pintarBuscar(); else if (hoja === 'cambios') pintarCambios();
}
const cuantos = () => almacen.lista().filter(c => guionCon.estados.get(c.id)?.estado !== 'hecho').length;

function pintarPestanias() {
  const v = cuantos();
  const ps = [!enInicio && ['libreto', 'Libreto'], !enInicio && ['quien', 'Quién está'], ['buscar', 'Buscar'], ['cambios', 'Cambios']].filter(Boolean);
  conservarFoco(() => $('pestanias').replaceChildren(...ps.map(([id, texto]) => h('button', { type: 'button', role: 'tab', class: `p-${id}`, 'data-k': `p-${id}`, 'aria-selected': String(hoja === id), onclick: () => { ponerHoja(id); if (id === 'buscar') $('busca').focus(); } }, texto, id === 'cambios' && v > 0 && h('b', {}, String(v))))));
}

function pintarBarra() {
  const i = CAPITULOS.indexOf(estado.cap);
  const elegir = h('select', { id: 'elige-cap', 'aria-label': 'Capítulo', onchange: ev => { location.hash = ruta(ev.target.value); } }, JUEGO.capitulos.map(c => h('option', { value: c.id }, `${c.numero}. ${c.titulo}`)));
  elegir.value = estado.cap;
  const paso = (j, signo, que) => CAPITULOS[j] ? h('a', { class: 'flecha', href: ruta(CAPITULOS[j]), 'aria-label': `${que}: ${JUEGO.capitulos[j].titulo}`, 'data-k': `viaje-${signo}` }, signo) : h('span', { class: 'flecha', 'aria-hidden': 'true' }, signo);
  conservarFoco(() => $('viaje').replaceChildren(...(enInicio ? [] : [paso(i - 1, '‹', 'Capítulo anterior'), elegir, paso(i + 1, '›', 'Capítulo siguiente')])));
  const v = cuantos();
  $('guardado').textContent = almacen.guardando ? 'Guardando…' : almacen.error ? 'Sin guardar en la página' : v === 0 ? '' : v === 1 ? 'Un cambio guardado' : `${v} cambios guardados`;
}

function pintarInicio() {
  const porCap = {};
  for (const c of almacen.lista()) porCap[c.cap] = (porCap[c.cap] || 0) + 1;
  const sigue = estado.en[estado.cap] && capitulo(JUEGO, estado.cap);
  $('inicio').replaceChildren(
    h('div', { class: 'saludo' }, h('h1', {}, 'El guion, como se ve en la partida'),
      h('p', {}, 'Cada capítulo se lee con sus escenas, sus retratos y sus decisiones. Cualquier línea se cambia ahí mismo.'),
      sigue && h('a', { class: 'boton oro', href: ruta(estado.cap), 'data-k': 'seguir-donde' }, `Seguir en «${sigue.titulo}»`)),
    h('div', { class: 'tarjetas' }, JUEGO.capitulos.map(c => h('a', { class: 'tarjeta', href: ruta(c.id), 'data-k': `cap-${c.id}` },
      h('img', { src: `fondos/${PORTADA[c.id]}.webp`, alt: '', loading: 'lazy', width: 1440, height: 810 }),
      h('span', { class: 'num' }, `Capítulo ${c.numero}`), h('strong', {}, c.titulo), h('span', { class: 'sala' }, c.lugar),
      porCap[c.id] && h('b', { class: 'chapa cambiado' }, porCap[c.id] === 1 ? 'Un cambio' : `${porCap[c.id]} cambios`)))));
}

// Repinta algo sin que se pierda en qué botón estaba el teclado.
function conservarFoco(pinta) {
  const k = document.activeElement?.dataset?.k;
  pinta();
  if (k && (!document.activeElement || document.activeElement === document.body)) document.querySelector(`[data-k="${CSS.escape(k)}"]`)?.focus({ preventScroll: true });
}

function pintar() {
  $('inicio').hidden = !enInicio; $('fija').hidden = enInicio; $('quien').hidden = enInicio;
  document.body.dataset.hoja = hoja;
  document.body.classList.toggle('en-inicio', enInicio);
  pintarBarra(); pintarPestanias();
  if (enInicio) pintarInicio(); else { if (!edita) pintarPaso(); pintarMandos(); pintarQuien(); }
  if (!$('contenido').contains(document.activeElement) || !document.activeElement.matches('input, textarea')) conservarFoco(pintarHoja);
}

// ---------- arranque ----------

function entrar(capId, dePaso = true) {
  soltarEdicion();
  const otra = capId !== estado.cap || enInicio;
  enInicio = false; estado.cap = capId; fuera = null; edita = null; recien = new Set(); P = []; n = 0;
  if (!['libreto', 'quien'].includes(hoja) && dePaso) hoja = 'libreto';
  rehacer();
  n = Math.max(0, P.findIndex(p => p.id === estado.en[capId]));
  if (n === P.length - 1) n = 0;
  guardar();
  if (otra) { $('contenido').scrollTop = 0; cerradas.clear(); abiertas.clear(); }
  pintar();
  if (location.hash !== ruta(capId)) history.replaceState(null, '', ruta(capId));
}
function alInicio() { soltarEdicion(); enInicio = true; parar(); if (['libreto', 'quien'].includes(hoja)) hoja = 'cambios'; pintar(); }

function porRuta() {
  const capId = CAPITULOS[Number(/^#capitulo-(\d)$/.exec(location.hash)?.[1]) - 1];
  if (capId) { parar(); entrar(capId); if (angosta.matches) scrollTo({ top: 0 }); } else alInicio();
}

// Cada vez que cambia la lista de cambios, acá o en la página: el guion se vuelve a armar.
function conLosCambios() {
  guionCon = conCambios(JUEGO, almacen.lista());
  if (enInicio) return pintar();
  const k = fuera?.k;
  rehacer();
  if (k) { const t = guionCon.textos.get(k); fuera = t ? suelta(guionCon.datos, estado.cap, t) : null; }
  pintar();
}

function iniciar(dato) {
  let guardado = dato && dato.partida ? dato : null;
  if (!guardado) {
    try { guardado = JSON.parse(localStorage.getItem(CLAVE) || 'null'); } catch { guardado = null; }
  }
  estado = cargar(guardado);
  almacen = crearAlmacen(() => { if (guionCon) conLosCambios(); });
  guionCon = conCambios(JUEGO, almacen.lista());
  porRuta();
  almacen.conectar();
  addEventListener('hashchange', porRuta);
}

$('pantalla').addEventListener('click', ev => {
  if (edita || ev.target.closest('button, a, textarea, input, select, label, .decide, .resumen')) return;
  if (getSelection()?.toString()) return;
  parar(); avanzar();
});

addEventListener('keydown', ev => {
  if (ev.defaultPrevented || ev.metaKey || ev.ctrlKey || ev.altKey) return;
  const escribiendo = ev.target.matches?.('input:not([type=checkbox]), textarea, select');
  if (ev.key === 'Escape' && edita) { dejarDeEditar(); return; }
  if (escribiendo) return;
  if (ev.key === '/') { ev.preventDefault(); ponerHoja('buscar'); $('busca').focus(); return; }
  if (enInicio || edita) return;
  const enBoton = ev.target.closest?.('button, a, summary, [type=checkbox]');
  if (ev.key === 'ArrowRight' || ((ev.key === ' ' || ev.key === 'Enter') && !enBoton)) { ev.preventDefault(); parar(); if (P[n].tipo === 'decision' && !fuera && !P[n].l.varios && !P[n].l.parejas) ir(n + 1, { deGolpe: false }); else avanzar(); }
  else if (ev.key === 'ArrowLeft') { ev.preventDefault(); volver(); }
  else if (ev.key === 'e' || ev.key === 'E') {
    const p = ahora();
    if (!p.k) return;
    ev.preventDefault();
    editar({ que: p.tipo === 'decision' ? 'decision' : 'linea', k: p.k });
  }
});

// si la página se vuelve a publicar mientras está abierta, lo elegido no se pierde
const vivo = window.claude?.hot;
vivo?.snapshot?.(() => estado);
if (vivo?.ready) vivo.ready(iniciar); else iniciar(vivo?.data ?? {});
