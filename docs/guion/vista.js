// La página del visor del guion: los interruptores (quién está, qué pasó, qué se decide) y
// el libreto que resulta. Qué se dice y quién lo dice lo resuelve motor.js; los textos
// salen de datos.js, que se genera del guion del juego (tools/guion/datos.mjs).

import { DATOS } from './datos.js';
import { ESTADOS, capitulo, estadoInicial, guion, exclusivas, lista } from './motor.js';

// El color de cada tripulante: el acento de su traje, aclarado para leerse sobre oscuro.
const COLOR = {
  quiroga: '#e6b04a', ibarra: '#45b5bb', noemi: '#6fd6ae', greta: '#f59a4a', maidana: '#e8685f',
  nico: '#f4cf52', robles: '#a3bb55', dante: '#739fe6', clara: '#b48cf0'
};
const CLAVE = 'cimbel.guion.v1';
const RUTAS = { 'capitulo-1': 'nave1', 'capitulo-2': 'nave2' };

// Cómo se nombra cada estado debajo del retrato.
const CUANDO = {
  nave1: { seis: { cae: 'cae antes de la racha' } },
  nave2: {
    seis: { antes: 'cayó en popa', asedio: 'cae en el asedio', final: 'cae al final' },
    tropa: { despierta: 'despierta', rota: 'cápsula rota', final: 'despierta y cae' }
  }
};
const MOMENTO_DE_CAIDA = { asedio: 'al empezar el asedio', final: 'después del deshielo' };
const EFECTOS = { telon: 'Baja el telón', mapa: 'Se levanta el telón', apagon: 'Apagón' };

let estado = null;

// ---------- armar elementos ----------

function h(etiqueta, props = {}, ...hijos) {
  const el = document.createElement(etiqueta);
  for (const [k, v] of Object.entries(props)) {
    if (v === false || v == null) continue;
    if (k === 'class') el.className = v;
    else if (k === 'onclick') el.addEventListener('click', v);
    else if (k === 'onchange') el.addEventListener('change', v);
    else if (k === 'style') el.style.cssText = v;
    else if (k === 'checked' || k === 'disabled') el[k] = !!v;
    else el.setAttribute(k, v === true ? '' : String(v));
  }
  for (const x of hijos.flat(Infinity)) if (x != null && x !== false) el.append(x);
  return el;
}

const nombre = id => DATOS.elenco[id].nombre;

function retrato(id) {
  return h('span', { class: 'hexa', style: `--c:${COLOR[id] || 'var(--tenue)'}` },
    h('img', { src: `retratos/${id}.webp`, alt: '', width: 144, height: 144, loading: 'lazy' }));
}

// ---------- el estado ----------

// Lo guardado en otra visita, sobre una partida nueva: solo lo que todavía vale.
function cargar(guardado) {
  const e = { cap: 'nave2', verTodo: false, partida: estadoInicial(DATOS) };
  if (!guardado || typeof guardado !== 'object') return e;
  if (guardado.cap in e.partida) e.cap = guardado.cap;
  e.verTodo = !!guardado.verTodo;
  for (const [capId, p] of Object.entries(e.partida)) {
    const g = guardado.partida?.[capId];
    if (!g) continue;
    for (const grupo of ['seis', 'tropa']) {
      for (const id of Object.keys(p[grupo] || {})) {
        if (ESTADOS[capId][grupo].includes(g[grupo]?.[id])) p[grupo][id] = g[grupo][id];
      }
    }
    if ('perdida' in p) p.perdida = !!g.perdida;
    if ('senuelo' in p) p.senuelo = !!g.senuelo;
    if ('capsulas' in p && [1, 2, 3].includes(g.capsulas)) p.capsulas = g.capsulas;
    if ('deshielo' in p && ['normal', 'corto'].includes(g.deshielo)) p.deshielo = g.deshielo;
  }
  return e;
}

function guardar() {
  try { localStorage.setItem(CLAVE, JSON.stringify(estado)); } catch { /* sin dónde guardar, se arranca de cero */ }
}

function cambiar(como) {
  como();
  guardar();
  pintar();
}

// ---------- el panel ----------

function ficha(cap, e, g, id, grupo) {
  const estados = ESTADOS[cap.id][grupo];
  const est = e[grupo][id];
  const enCuna = grupo === 'tropa' && !g.hechos.enTarima.includes(id);
  const dentro = est === estados[0] && !enCuna;
  const fuera = estados.slice(1);
  const rotulos = CUANDO[cap.id][grupo];
  const cara = h('button', {
    class: 'cara', type: 'button', 'data-k': `cara-${id}`, 'aria-pressed': String(dentro), disabled: enCuna,
    title: enCuna ? `${nombre(id)} sigue en su cuna fría: no es una de las cápsulas que se despiertan` : `${nombre(id)}: clic para ${dentro ? 'sacar' : 'devolver'}`,
    onclick: () => cambiar(() => { e[grupo][id] = dentro ? fuera[0] : estados[0]; })
  }, retrato(id), h('span', { class: 'nombre' }, nombre(id)));
  let pie;
  if (enCuna) pie = h('span', { class: 'cuando' }, 'sigue en su cuna');
  else if (dentro) pie = h('span', { class: 'cargo' }, grupo === 'tropa' ? rotulos.despierta : DATOS.elenco[id].cargo);
  else if (fuera.length > 1) {
    pie = h('button', {
      class: 'cuando', type: 'button', 'data-k': `cuando-${id}`, title: 'Clic para cambiar cuándo',
      onclick: () => cambiar(() => { e[grupo][id] = fuera[(fuera.indexOf(est) + 1) % fuera.length]; })
    }, `${rotulos[est]}\u00a0▸`);
  } else pie = h('span', { class: 'cuando' }, rotulos[est]);
  return h('div', { class: `ficha${dentro ? '' : enCuna ? ' fuera cuna' : ' fuera'}`, style: `--c:${COLOR[id]}` }, cara, pie);
}

function segmento(rotulo, clave, opciones, valor, alElegir, apagado = false, pista = '') {
  return h('div', { class: 'ajuste' },
    h('span', { class: 'rotulo' }, rotulo),
    h('div', { class: `segmento${apagado ? ' apagado' : ''}`, role: 'group', 'aria-label': rotulo },
      opciones.map(([v, texto]) => h('button', {
        type: 'button', 'data-k': `${clave}-${v}`, 'aria-pressed': String(v === valor), disabled: apagado,
        onclick: () => cambiar(() => alElegir(v))
      }, texto))),
    pista && h('p', { class: 'pista' }, pista));
}

function casilla(clave, texto, valor, alCambiar, apagada = false) {
  return h('label', { class: `casilla${apagada ? ' apagada' : ''}` },
    h('input', { type: 'checkbox', id: clave, 'data-k': clave, checked: valor, disabled: apagada, onchange: ev => cambiar(() => alCambiar(ev.target.checked)) }),
    h('span', {}, texto));
}

function pintarPanel(cap, e, g) {
  const panel = document.getElementById('panel');
  const dos = cap.id === 'nave2';
  const elenco = h('section', { class: 'bloque elenco' },
    h('h2', {}, 'Tripulación'),
    h('p', { class: 'pista' }, dos
      ? 'Clic en un retrato para sacar o devolver a alguien. Debajo de quien falta se elige cuándo cayó.'
      : 'Clic en un retrato para sacar o devolver a alguien.'),
    h('div', { class: 'rieles' },
      h('div', { class: 'riel' }, cap.tripulacion.map(id => ficha(cap, e, g, id, 'seis'))),
      dos && h('h2', {}, 'En las cápsulas'),
      dos && h('div', { class: 'riel' }, g.hechos.orden.map(id => ficha(cap, e, g, id, 'tropa')))));

  const bloques = [elenco];
  if (dos) {
    const hch = g.hechos;
    const claraDespierta = hch.enTarima.includes('clara') && e.tropa.clara !== 'rota';
    bloques.push(h('section', { class: 'bloque' },
      h('h2', {}, 'Qué pasó y qué se decide'),
      h('p', { class: 'pista' }, 'Las decisiones también se pueden tocar en el guion, donde se toman.'),
      segmento('La sala de popa', 'popa', [[false, 'Asegurada'], [true, 'Perdida']], e.perdida, v => { e.perdida = v; }),
      segmento('Cápsulas que se despiertan', 'capsulas', [[1, 'Una'], [2, 'Dos'], [3, 'Tres']], hch.seDecide ? e.capsulas : cap.protocolo, v => { e.capsulas = v; }, !hch.seDecide,
        [hch.seDecide ? '' : 'El juego lo pregunta con dos bajas o más en popa. Con menos, vale el protocolo: dos.',
          hch.ordenCambiado ? `Sin médica cambia el orden: primero ${lista(hch.orden.map(id => DATOS.elenco[id].nombre))}.` : '',
          hch.menosEnjambre ? 'Con una sola, la sala entibia menos y salen menos roedores.' : ''].filter(Boolean).join(' ')),
      segmento('Deshielo', 'deshielo', [['normal', `Completo · ${cap.deshielo.normal} turnos`], ['corto', `Cortado · ${cap.deshielo.corto} turnos`]], e.deshielo, v => { e.deshielo = v; }),
      h('div', { class: 'ajuste' }, casilla('senuelo', 'Clara usó el señuelo durante el asedio', e.senuelo && claraDespierta, v => { e.senuelo = v; }, !claraDespierta))));
  }
  bloques.push(h('section', { class: 'bloque' },
    h('h2', {}, 'Cómo se lee'),
    h('div', { class: 'ajuste' }, casilla('ver-todo', 'Mostrar también lo que no se dice, con el motivo', estado.verTodo, v => { estado.verTodo = v; })),
    h('dl', { class: 'leyenda' },
      h('dt', {}, '★'), h('dd', {}, 'Solo lo dice ese personaje: si falta, nadie lo dice en su lugar.'),
      h('dt', { class: 'etq' }, 'en lugar de…'), h('dd', {}, 'Lo diría otro, que no está: habla el siguiente.'),
      h('dt', { class: 'etq' }, 'porque falta…'), h('dd', {}, 'Solo se dice si ese personaje no está.')),
    h('button', { class: 'volver', type: 'button', 'data-k': 'volver', onclick: () => cambiar(() => { estado.partida[cap.id] = estadoInicial(DATOS)[cap.id]; }) }, 'Volver a todos vivos')));
  panel.replaceChildren(...bloques);
}

// ---------- el guion ----------

function linea(l, verTodo) {
  if (!l.dicha && !verTodo) return null;
  const clases = ['linea'];
  if (!l.dicha) clases.push('muda');
  if (l.tipo === 'decision') return decision(l);
  const no = !l.dicha && h('span', { class: 'etq no' }, `no se dice: ${l.motivo}`);
  if (!l.quien) {                                           // una acotación, o un efecto de pantalla
    clases.push('acotacion');
    return h('div', { class: clases.join(' ') },
      l.fx && h('span', { class: 'fx' }, EFECTOS[l.fx] + (l.lugar ? ` · ${l.lugar}` : '')),
      l.texto && h('p', {}, l.texto, no && ' ', no));
  }
  if (l.estrella) clases.push('estrella');
  const etiquetas = [];
  if (l.dicha) {
    for (const id of l.porFalta) etiquetas.push(`porque falta ${nombre(id)}`);
    if (l.enLugarDe && !l.porFalta.includes(l.enLugarDe)) etiquetas.push(`en lugar de ${nombre(l.enLugarDe)}`);
  }
  return h('div', { class: clases.join(' '), style: `--c:${COLOR[l.quien]}` },
    l.estrella && h('span', { class: 'marca', title: `Solo lo dice ${nombre(l.quien)}: si falta, nadie lo dice en su lugar`, role: 'img', 'aria-label': 'Línea exclusiva' }, '★'),
    retrato(l.quien),
    h('div', { class: 'dice' },
      h('div', { class: 'quien' }, nombre(l.quien),
        l.estrella && h('span', { class: 'etq oro' }, 'exclusiva'),
        etiquetas.map(t => h('span', { class: 'etq' }, t)), no),
      l.fx && h('span', { class: 'fx' }, EFECTOS[l.fx]),
      h('p', {}, l.texto)));
}

function decision(l) {
  const e = estado.partida[estado.cap];
  return h('div', { class: `decision${l.dicha ? '' : ' muda'}` },
    h('div', { class: 'rotulo' }, l.dicha ? 'Decisión del jugador' : `Decisión que no se pregunta: ${l.motivo}`),
    h('h4', {}, l.titulo),
    l.nota && h('p', { class: 'nota' }, l.nota),
    h('div', { class: 'opciones' }, l.opciones.map(o => h('button', {
      class: 'opcion', type: 'button', 'data-k': `opcion-${l.clave}-${o.v}`, 'aria-pressed': String(l.dicha && o.v === l.elegida), disabled: !l.dicha,
      onclick: () => cambiar(() => { e[l.clave] = o.v; })
    }, h('strong', {}, o.name), h('span', {}, o.text), o.marca && h('em', {}, 'La que el juego deja señalada')))));
}

function caida(b) {
  const partes = [];
  if (b.como === 'capsula') {
    partes.push(h('div', { class: 'rotulo' }, `Se rompe la cápsula de ${nombre(b.id)}`));
    partes.push(h('p', { class: 'sola' }, `${nombre(b.id)} muere sin llegar a despertar.`));
  } else {
    partes.push(h('div', { class: 'rotulo' }, `Cae ${nombre(b.id)}${estado.cap === 'nave1' ? ' · antes de la primera racha' : ` · ${MOMENTO_DE_CAIDA[b.momento]}`}`));
    if (b.ultima) partes.push(dicho(b.id, b.ultima, 'lo último que dice'));
  }
  for (const d of b.duelo) partes.push(dicho(d.quien, d.texto, d.a ? `a ${nombre(d.a)}` : ''));
  if (b.nota) partes.push(h('p', { class: 'queda' }, h('b', {}, 'Queda para la campaña: '), b.nota));
  return h('div', { class: 'caida' }, partes);
}

function dicho(id, texto, etiqueta) {
  return h('div', { class: 'linea', style: `--c:${COLOR[id]}` }, retrato(id),
    h('div', { class: 'dice' },
      h('div', { class: 'quien' }, nombre(id), etiqueta && h('span', { class: 'etq' }, etiqueta)),
      h('p', {}, texto)));
}

function resumen(cap, e, g) {
  const filas = [];
  const vivos = cap.tripulacion.filter(id => e.seis[id] === 'vivo');
  if (cap.id === 'nave1') {
    const caen = cap.tripulacion.filter(id => e.seis[id] !== 'vivo');
    filas.push(['En la sala', `${lista(vivos.map(nombre)) || 'nadie'} (${vivos.length} de ${cap.tripulacion.length})`]);
    if (caen.length) filas.push(['Caen antes de la racha', lista(caen.map(nombre))]);
  } else {
    const hch = g.hechos;
    const llegan = cap.tripulacion.filter(id => e.seis[id] !== 'antes');
    filas.push(['Llegan a la sala', `${lista(llegan.map(nombre)) || 'nadie'} (${llegan.length} de ${cap.tripulacion.length})`]);
    filas.push(['La sala de popa', e.perdida ? 'perdida: el capitán llega sin prestigio' : 'asegurada']);
    filas.push(['En la tarima', `${hch.enTarima.length === 1 ? 'la cápsula' : 'las cápsulas'} de ${lista(hch.enTarima.map(nombre))}${hch.seDecide ? '' : hch.ordenCambiado ? ' (el protocolo, sin médica)' : ' (el protocolo)'}${hch.menosEnjambre ? ' · salen menos roedores' : ''} · ciclo ${e.deshielo === 'corto' ? 'cortado' : 'completo'}, ${hch.turnos} turnos`]);
    filas.push(['Cómo termina', hch.salaPerdida
      ? 'se rompen todas las cápsulas: la sala se pierde'
      : `la sala se asegura y ${hch.abiertas.length > 1 ? 'despiertan' : 'despierta'} ${lista(hch.abiertas.map(nombre))}`]);
  }
  const ex = Object.entries(exclusivas(g)).sort((a, b) => b[1] - a[1]);
  filas.push(['Líneas exclusivas', ex.length ? ex.map(([id, n]) => `${nombre(id)} ${n}`).join(' · ') : 'ninguna', true]);
  return h('dl', { class: 'resumen' }, filas.map(([que, cual, oro]) => [
    h('dt', {}, oro ? '★ ' + que : que), h('dd', { class: oro ? 'oro' : '' }, cual)]));
}

function pintarGuion(cap, e, g) {
  const partes = [
    h('div', { class: 'titulo-cap' }, h('h2', {}, `${cap.numero}. ${cap.titulo}`), h('p', {}, cap.lugar)),
    resumen(cap, e, g)
  ];
  let n = 0;
  for (const b of g.bloques) {
    if (b.tipo === 'caida') { partes.push(caida(b)); continue; }
    if (!b.ocurre && !estado.verTodo) {
      partes.push(h('p', { class: 'omitida' }, h('b', {}, 'No ocurre'), h('strong', {}, b.titulo), `: ${b.porque}.`));
      continue;
    }
    if (b.ocurre) n++;
    partes.push(h('section', { class: `escena${b.ocurre ? '' : ' no-ocurre'}` },
      h('header', {},
        h('span', { class: 'numero' }, b.ocurre ? `Escena ${n}` : 'No ocurre'),
        h('h3', {}, b.titulo),
        h('p', { class: 'cuando-pasa' }, b.ocurre ? b.cuando : `${b.cuando} En esta partida no: ${b.porque}.`)),
      h('div', { class: 'lineas' }, b.lineas.map(l => linea(b.ocurre ? l : { ...l, estrella: false }, estado.verTodo)))));
  }
  partes.push(h('p', { class: 'pie' }, 'Los textos salen del guion del juego y las condiciones son las mismas que usa la partida.'
    + (cap.id === 'nave2' ? ' Quien cae «en el asedio» cae apenas empieza: está en la charla de entrada y falta en todo lo que sigue. Quien cae «al final» llega a ver abrirse las cápsulas y falta en la última escena.' : '')));
  document.getElementById('guion').replaceChildren(...partes);
}

function pintarCapitulos() {
  document.getElementById('capitulos').replaceChildren(...DATOS.capitulos.map(c => {
    const ruta = Object.keys(RUTAS).find(r => RUTAS[r] === c.id);
    return h('a', { class: 'capitulo', href: `#${ruta}`, 'data-k': `cap-${c.id}`, 'aria-current': c.id === estado.cap ? 'page' : null },
      h('b', {}, `Capítulo ${c.numero}`), h('span', {}, c.titulo));
  }));
}

function pintar() {
  const foco = document.activeElement?.dataset?.k;
  const cap = capitulo(DATOS, estado.cap);
  const e = estado.partida[estado.cap];
  const g = guion(DATOS, estado.cap, e);
  pintarCapitulos();
  pintarPanel(cap, e, g);
  pintarGuion(cap, e, g);
  if (foco) document.querySelector(`[data-k="${foco}"]`)?.focus({ preventScroll: true });
}

// ---------- arranque ----------

function porRuta() {
  const capId = RUTAS[location.hash.slice(1)];
  if (!capId || !estado || capId === estado.cap) return false;
  estado.cap = capId;
  return true;
}

function iniciar(dato) {
  let guardado = dato && dato.partida ? dato : null;
  if (!guardado) {
    try { guardado = JSON.parse(localStorage.getItem(CLAVE) || 'null'); } catch { guardado = null; }
  }
  estado = cargar(guardado);
  porRuta();
  pintar();
}

addEventListener('hashchange', () => {
  if (porRuta()) { guardar(); pintar(); scrollTo({ top: 0 }); }
});

// si la página se vuelve a publicar mientras está abierta, lo elegido no se pierde
const vivo = window.claude?.hot;
vivo?.snapshot?.(() => estado);
if (vivo?.ready) vivo.ready(iniciar); else iniciar(vivo?.data ?? {});
