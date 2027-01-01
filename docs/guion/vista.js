// La página del visor del guion: los interruptores (quién está, qué pasó, qué se decide) y
// el libreto que resulta. Qué se dice y quién lo dice lo resuelve motor.js; los textos
// salen de datos.js, que se genera del guion del juego (tools/guion/datos.mjs).

import { DATOS } from './datos.js';
import { ESTADOS, AJUSTES, PORQUES, capitulo, estadoInicial, guion, exclusivas, lista, cambioDicho } from './motor.js';

// El color de cada tripulante: el acento de su traje, aclarado para leerse sobre oscuro.
const COLOR = {
  quiroga: '#e6b04a', ibarra: '#45b5bb', noemi: '#6fd6ae', greta: '#f59a4a', maidana: '#e8685f',
  nico: '#f4cf52', robles: '#a3bb55', dante: '#739fe6', clara: '#b48cf0', vera: '#7fc26b',
  duarte: '#d08555', amparo: '#4fd3e4', lucio: '#d0668a'
};
const CLAVE = 'cimbel.guion.v1';
const RUTAS = { 'capitulo-1': 'nave1', 'capitulo-2': 'nave2', 'capitulo-3': 'cosecha', 'capitulo-4': 'tunel', 'capitulo-5': 'nave3', 'capitulo-6': 'casco', 'capitulo-7': 'helada', 'capitulo-8': 'peso', 'capitulo-9': 'motin' };

// Cómo se nombra cada estado debajo del retrato.
const CUANDO = {
  nave1: { seis: { cae: 'cae antes de la racha' } },
  nave2: {
    seis: { antes: 'cayó en popa', asedio: 'cae en el asedio', final: 'cae al final' },
    tropa: { despierta: 'despierta', rota: 'cápsula rota', final: 'despierta y cae' }
  },
  cosecha: {
    seis: { antes: 'cayó antes', asedio: 'cae en la sala', adentro: 'queda adentro' },
    tropa: { despierta: 'a bordo', dormida: 'sin despertar', muerta: 'murió antes', asedio: 'cae en la sala', adentro: 'queda adentro' }
  },
  tunel: {
    seis: { antes: 'cayó antes', tunel: 'cae en el túnel', sala: 'cae en la sala', adentro: 'no sale a tiempo' },
    tropa: { despierta: 'a bordo', dormida: 'sin despertar', muerta: 'murió antes', tunel: 'cae en el túnel', sala: 'cae en la sala', adentro: 'no sale a tiempo' },
    relevos: { vivo: 'con el proyector', tunel: 'cae en el túnel', sala: 'cae en la sala', adentro: 'no sale a tiempo' }
  },
  nave3: {
    seis: { antes: 'cayó antes', asedio: 'cae en el descanso', antesala: 'quedó en la antesala' },
    tropa: { despierta: 'a bordo', dormida: 'sin despertar', muerta: 'murió antes', asedio: 'cae en el descanso', antesala: 'quedó en la antesala' },
    relevos: { vivo: 'en la radio', antes: 'cayó antes', asedio: 'cae en el descanso', antesala: 'quedó en la antesala' }
  },
  casco: {
    seis: { antes: 'cayó antes', vacio: 'se lo llevó una racha', barrido: 'salió con la sala verde', lanzado: 'lanzado al espacio', antesala: 'quedó en la antesala', asedio: 'cae al salir', final: 'cae al volver' },
    tropa: { despierta: 'a bordo', dormida: 'sin despertar', muerta: 'murió antes', vacio: 'se lo llevó una racha', barrido: 'salió con la sala verde', antesala: 'quedó en la antesala', asedio: 'cae al salir', final: 'cae al volver' },
    relevos: { vivo: 'con la espuma', antes: 'cayó antes', antesala: 'quedó en la antesala', asedio: 'cae al salir', final: 'cae al volver' }
  },
  helada: {
    seis: { antes: 'cayó antes', asedio: 'cae al bajar', final: 'cae en el depósito' },
    tropa: { despierta: 'a bordo', dormida: 'sigue dormida ahí', rescatada: 'despierta ahí', muerta: 'murió antes', asedio: 'cae al bajar', final: 'cae en el depósito' },
    relevos: { vivo: 'con el proyector', antes: 'cayó antes', asedio: 'cae al bajar', final: 'cae en el depósito' },
    nuevos: { luego: 'despierta al final', final: 'cae en el depósito' }
  },
  peso: {
    seis: { antes: 'cayó antes', asedio: 'cae al principio', sala: 'se va con una sala', boca: 'se lo lleva la boca', final: 'cae al final' },
    tropa: { despierta: 'a bordo', dormida: 'quedó dormido abajo', muerta: 'murió antes', asedio: 'cae al principio', sala: 'se va con una sala', boca: 'se lo lleva la boca', final: 'cae al final' },
    relevos: { vivo: 'con el proyector', antes: 'cayó antes', asedio: 'cae al principio', sala: 'se va con una sala', boca: 'se lo lleva la boca', final: 'cae al final' }
  },
  motin: {
    seis: { antes: 'cayó antes', antesala: 'quedó en la antesala', cae: 'queda en el suelo', comido: 'lo encuentra el enjambre', rematado: 'lo rematan en el suelo' },
    tropa: { despierta: 'a bordo', dormida: 'quedó dormido abajo', muerta: 'murió antes', antesala: 'quedó en la antesala', cae: 'queda en el suelo', comido: 'lo encuentra el enjambre', rematado: 'lo rematan en el suelo' },
    relevos: { vivo: 'con el proyector', antes: 'cayó antes', antesala: 'quedó en la antesala', cae: 'queda en el suelo', comido: 'lo encuentra el enjambre', rematado: 'lo rematan en el suelo' }
  }
};
const MOMENTO_DE_CAIDA = {
  nave1: { asedio: 'antes de la primera racha' },
  nave2: { asedio: 'al empezar el asedio', final: 'después del deshielo' },
  cosecha: { asedio: 'antes de que tiemble el piso', final: 'del otro lado de la compuerta' },
  tunel: { asedio: 'en el túnel', final: 'en la sala grande' },
  nave3: { asedio: 'durante el descanso' },
  casco: { asedio: 'antes de cerrar la primera grieta', final: 'al volver a la esclusa' },
  helada: { asedio: 'antes de despertar a nadie', final: 'en el depósito, con los tres despiertos' },
  peso: { asedio: 'antes de soltar la primera sala', final: 'antes de soltar la cuarta' },
  motin: { asedio: 'durante la pelea' }
};
const EFECTOS = { telon: 'Baja el telón', mapa: 'Se levanta el telón', apagon: 'Apagón', pasillo: 'El pasillo de servicio', esclusa: 'Se oye la esclusa', temblor: 'Tiembla la sala', alarma: 'Suena la alarma', marca: 'Se marca por dónde va a cruzar y dónde va a caer el árbol',
  cuerpos: 'La vista busca los cuerpos, a lo lejos', estela: 'La vista gira hacia popa', planeta: 'La vista gira a babor', gancho: 'Se abre un mosquetón', sacudon: 'La nave se frena de golpe', salto: 'La nave se suelta',
  pasa: 'Elige su lado', oscuro: 'Se queda todo a oscuras', late: 'Se enciende la luz, y se ve la bóveda entera',
  entran: 'El enjambre entra por la puerta que quedó abierta', cierra: 'Se cierra la puerta', rodean: 'El enjambre ya rodea la baliza' };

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
  const e = { cap: 'motin', verTodo: false, partida: estadoInicial(DATOS) };
  if (!guardado || typeof guardado !== 'object') return e;
  if (guardado.cap in e.partida) e.cap = guardado.cap;
  e.verTodo = !!guardado.verTodo;
  for (const [capId, p] of Object.entries(e.partida)) {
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
    for (const grupo of ['carro', 'bajan', 'desconfian']) if (grupo in p && Array.isArray(g[grupo])) p[grupo] = g[grupo].filter(id => id in DATOS.elenco);
    if ('por' in p && g.por && typeof g.por === 'object') for (const [id, por] of Object.entries(g.por)) if (id in DATOS.elenco && por in DATOS.elenco) p.por[id] = por;
    for (const [k, valores] of Object.entries(AJUSTES[capId] || {})) if (valores.includes(g[k])) p[k] = g[k];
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
  const hch = g.hechos;
  // en el túnel solo puede caer quien va en el carro
  const enElCarro = cap.id !== 'tunel' || hch.suben.includes(id);
  // y en la cubierta de carga, quien baja
  const abajo = cap.id !== 'helada' || grupo === 'nuevos' || hch.bajan.includes(id);
  // quedar en la antesala, solo si se abrió al vacío
  const seAbre = cap.id === 'tunel' ? hch.fin === 'bodega' : cap.id === 'nave3' ? e.antesala === 'abierta' : !!e.antesala;
  const estados = ESTADOS[cap.id][grupo].filter(x => (x !== 'tunel' || enElCarro) && (seAbre || !['adentro', 'antesala'].includes(x)) && (x !== 'lanzado' || id !== 'quiroga') && (abajo || !['asedio', 'final'].includes(x)) && (x !== 'rescatada' || !cap.helada?.cunas.includes(id)) && (x !== 'dormida' || !(cap.peso || cap.motin)?.nuevos.includes(id)) && (x !== 'antesala' || !cap.motin?.nuevos.includes(id)) && (x !== 'rematado' || hch.modo === 'boveda'));
  const est = estados.includes(e[grupo][id]) ? e[grupo][id] : e[grupo][id] === 'adentro' ? estados[0] : e[grupo][id] === 'antesala' ? grupo === 'tropa' ? 'muerta' : 'antes' : abajo ? 'sala' : estados[0];
  const enCuna = grupo === 'tropa' && !g.hechos.enTarima.includes(id);
  const dentro = est === estados[0] && !enCuna;
  const fuera = estados.slice(1);
  const rotulos = { ...CUANDO[cap.id][grupo] };
  // Amparo no duerme en la sala de relevo: su cuna está en la cubierta de carga
  if (grupo === 'tropa' && cap.tropa?.some(x => x.id === id && x.sin)) rotulos.dormida = 'sigue en su cuna, abajo';
  const cara = h('button', {
    class: 'cara', type: 'button', 'data-k': `cara-${id}`, 'aria-pressed': String(dentro), disabled: enCuna,
    title: enCuna ? `${nombre(id)} sigue en su cuna fría: no es una de las cápsulas que se despiertan` : `${nombre(id)}: clic para ${dentro ? 'sacar' : 'devolver'}`,
    onclick: () => cambiar(() => { e[grupo][id] = dentro ? fuera[0] : estados[0]; })
  }, retrato(id), h('span', { class: 'nombre' }, nombre(id)));
  // en el capítulo 4, debajo de cada uno, por dónde llega a la sala
  const papel = cap.id !== 'tunel' ? '' : hch.suben.includes(id) ? 'en el carro' : id === hch.rescata ? 'va por refuerzos' : grupo === 'relevos' ? rotulos.vivo : 'con los refuerzos';
  const lugar = cap.id !== 'helada' ? '' : grupo === 'nuevos' ? hch.por[id] ? `lo que le cuenta ${nombre(hch.por[id])}` : 'nadie abre su cuna' : id === hch.preso ? 'en el calabozo' : hch.bajan.includes(id) ? 'baja' : 'espera arriba';
  // en el motín, de qué lado queda cada uno, y por qué
  const lado = cap.motin && hch.reparto[id] ? `${{ mision: 'mantenerla', planeta: 'bajar' }[hch.reparto[id].lado]}: ${PORQUES[hch.reparto[id].por](nombre)}` : '';
  let pie;
  if (cap.id === 'tunel' && est === 'dormida' && hch.despiertan.includes(id) && hch.sala) rotulos.dormida = `lo despierta ${nombre(hch.rescata)}`;
  if (enCuna) pie = h('span', { class: 'cuando' }, 'sigue en su cuna');
  else if (dentro) pie = h('span', { class: 'cargo' }, papel || lugar || lado ? papel || lugar || lado : grupo === 'relevos' ? rotulos.vivo : grupo === 'tropa' && cap.id === 'nave2' ? rotulos.despierta : DATOS.elenco[id].cargo);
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

// Los ajustes de la sala de agricultura: la comida que se salva y la rama del árbol.
function ajustesDeLaCosecha(cap, e, hch) {
  return [h('section', { class: 'bloque' },
    h('h2', {}, 'Qué pasó y qué se decide'),
    h('p', { class: 'pista' }, 'La decisión también se puede tocar en el guion.'),
    segmento('Cajas de comida a salvo', 'comida', [0, 2, 5, 8].map(n => [n, String(n)]), e.comida, v => { e.comida = v; }, false,
      'Es la despensa para el resto de la campaña.'),
    segmento('La rama del árbol', 'rama', [['comida', 'Fruto'], ['medicina', 'Medicina'], ['aire', 'Aire']], e.rama, v => { e.rama = v; }),
    h('div', { class: 'ajuste' }, casilla('temprano', 'No queda ningún cantero que cuidar: el temblor se adelanta', e.temprano, v => { e.temprano = v; })))];
}

// Lo que se reparte, en los capítulos que sacan la comida de la despensa.
function ajustesDeLaComida(e, hch) {
  return [
    segmento('Cajas en la despensa', 'despensa', [0, 1, 3, 6].map(n => [n, String(n)]), e.despensa, v => { e.despensa = v; }),
    segmento('Lo que se reparte', 'racion', [['entera', 'Entera'], ['media', 'Media'], ['ayuno', 'Nada']], hch.racion, v => { e.racion = v; }, e.despensa < 1,
      e.despensa < 1 ? 'Con la despensa vacía no hay nada que repartir.'
        : { entera: 'Gasta dos cajas: todos juegan con 3 más de vida.', media: 'Gasta una caja: todos empiezan con su vida de siempre.', ayuno: 'No gasta: todos empiezan con 4 menos de vida.' }[hch.racion])
  ];
}

// Sube al carro a alguien más: si ya está lleno, baja quien hacía más que estaba elegido.
// (En el capítulo 7, lo mismo con quienes bajan.)
function subir(e, hch, id, lista = 'carro') {
  if (hch.elegidos.includes(id)) return;
  e[lista] = [...hch.elegidos.slice(1), id];
}

// Cómo despierta a quien duerme quien va por refuerzos, en el capítulo 4.
const aQuienes = hch => lista(hch.despiertan.map(nombre));

function pidePermiso(hch) {
  return !hch.aBordo.includes('quiroga') ? '' : hch.permiso ? ' con permiso del capitán' : ' sin permiso del capitán';
}

// Los ajustes del capítulo 4: quiénes suben al carro, y cómo sale la pelea.
function ajustesDelTunel(cap, e, hch) {
  const hay = hch.aBordo.length > 0;
  const refuerzos = !hay ? 'No queda nadie a bordo.' : [
    `${nombre(hch.fijo)} va siempre: lleva el señuelo y la espuma.`,
    hch.rescata ? `${nombre(hch.rescata)} no sube: va por refuerzos${hch.despiertan.length ? ` y despierta a ${aQuienes(hch)}${pidePermiso(hch)}` : ''}.`
      : 'Sin Ibarra ni Maidana nadie va por refuerzos: quien duerme sigue dormido.'].join(' ');
  const caben = hch.elegibles.length <= hch.elegidos.length;
  const cede = ['bodega', 'detenida', 'temprano'].includes(hch.fin);
  return [
    h('section', { class: 'bloque' },
      h('h2', {}, 'El carro'),
      h('p', { class: 'pista' }, refuerzos),
      hch.elegibles.length > 0 && h('div', { class: 'ajuste' },
        h('span', { class: 'rotulo' }, 'Suben también'),
        h('div', { class: `segmento varios${caben ? ' apagado' : ''}`, role: 'group', 'aria-label': 'Suben también' },
          hch.elegibles.map(id => h('button', {
            type: 'button', 'data-k': `carro-${id}`, 'aria-pressed': String(hch.elegidos.includes(id)), disabled: caben,
            onclick: () => cambiar(() => subir(e, hch, id))
          }, nombre(id)))),
        h('p', { class: 'pista' }, caben ? 'Caben todos los que quedan: el juego no pregunta.' : 'Son tres. Al elegir a alguien más, baja quien hacía más que estaba elegido.')),
      h('div', { class: 'ajuste' }, casilla('lejos', 'El perforador llega a la puerta antes que el carro', e.lejos, v => { e.lejos = v; }))),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que viene de antes'),
      ajustesDeLaComida(e, hch),
      segmento('La sala de popa', 'popa', [[false, 'Asegurada'], [true, 'Perdida']], e.popa, v => { e.popa = v; }, false,
        !hch.despiertan.length || !hch.aBordo.includes('quiroga') ? '' : hch.permiso
          ? `Sin salas perdidas y con menos de dos bajas, ${nombre(hch.rescata)} le pide autorización al capitán para despertar a ${aQuienes(hch)}.`
          : `Con una sala perdida o dos bajas, ${nombre(hch.rescata)} despierta a ${aQuienes(hch)} por su cuenta.`)),
    h('section', { class: 'bloque' },
      h('h2', {}, 'La sala grande'),
      segmento('Cómo termina', 'fin', [['mayor', 'Cae el monstruo'], ['puerta', 'Cede la puerta'], ['carro', 'Se pierde el carro']], cede ? 'puerta' : hch.fin, v => { e.fin = v === 'puerta' ? 'bodega' : v; }, !hch.vanEnCarro.length,
        !hch.vanEnCarro.length ? 'Cayeron todos los que iban en el carro.' : hch.fin === 'carro' ? 'La sala se pierde y el capitán pierde prestigio. La campaña sigue.' : ''),
      cede && segmento('La apertura al vacío', 'apertura', [['bodega', 'Nadie la detiene'], ['detenida', 'La detiene el capitán'], ['temprano', 'Cede antes de que lleguen']], hch.fin, v => { e.fin = v; }, false,
        hch.fin === 'detenida' ? 'La sala se salva: matan al perforador contra la segunda puerta.'
          : `${e.fin === 'detenida' ? 'Sin el capitán, o sin nadie más adentro, no se puede detener. ' : hch.fin === 'bodega' ? 'Debajo de cada retrato se elige quién no llega a salir. ' : ''}La sala se pierde y el capitán pierde prestigio. La campaña sigue.`),
      segmento('Cargas de espuma al llegar', 'espuma', [0, 1, 2, 4].map(n => [n, String(n)]), e.espuma, v => { e.espuma = v; }, !hch.sala),
      segmento('Grietas abiertas al terminar', 'grietas', [0, 1, 2, 4].map(n => [n, String(n)]), e.grietas, v => { e.grietas = v; }, !['mayor', 'detenida'].includes(hch.fin),
        ['mayor', 'detenida'].includes(hch.fin) && e.grietas >= 2 ? 'En el capítulo que sigue, por ahí entra más enjambre.' : ''),
      h('div', { class: 'ajuste' }, casilla('apuro', 'A la puerta de la bodega le quedan tres golpes o menos', hch.apuro, v => { e.apuro = v; }, hch.fin !== 'mayor')))
  ];
}

// Los ajustes del capítulo 6: con qué se llega, lo que contesta el capitán y cómo se vuelve.
function ajustesDelCasco(cap, e, hch) {
  const quien = hch.contra.asedio ? nombre(hch.contra.asedio) : '';
  const callado = !hch.discuten;
  const pista = clave => {
    const c = cambioDicho(DATOS, cap, hch.cambios[clave]);
    return callado ? '' : clave in hch.dichos ? (hch.dichos[clave] === 'harto' ? `${quien} no espera respuesta: se suelta. ${c}` : c || 'No le cambia la lealtad a nadie.') : clave === 'antena' && !hch.atados ? 'Ya no van en el mismo cable: no se pregunta.' : 'Esa grieta queda abierta: no se habla.';
  };
  const contesta = (rotulo, clave, opciones) => segmento(rotulo, clave, opciones, hch.dichos[clave] ?? null, v => { e[clave] = v; }, callado || !(clave in hch.dichos) || ['libre', 'harto'].includes(hch.dichos[clave]), pista(clave));
  const manda = hch.afuera.includes('quiroga');
  return [
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que viene de antes'),
      ajustesDeLaComida(e, hch),
      segmento('La sala de popa', 'popa', [[false, 'Asegurada'], [true, 'Perdida']], e.popa, v => { e.popa = v; }),
      segmento('La sala de relevo', 'relevo', [[false, 'Asegurada'], [true, 'Perdida']], e.relevo, v => { e.relevo = v; }),
      segmento('La antesala de la bodega', 'antesala', [[false, 'Asegurada'], [true, 'Se abrió al vacío']], e.antesala, v => { e.antesala = v; }, false,
        !e.antesala ? '' : hch.leyo ? `${nombre(hch.leyo)} leyó, en la terminal de la radio, que la apertura se cancelaba con la tarjeta del capitán.` : 'A quien quedó adentro se lo elige debajo de su retrato.'),
      segmento('Registros que leyó quien se llevó la tarjeta', 'pruebas', [0, 1, 2, 3, 4].map(n => [n, String(n)]), e.pruebas, v => { e.pruebas = v; }, false,
        'En orden: la radio, las cartas, el manifiesto y la orden de zarpe. Con el registro en la mano, negarlo cuesta más.'),
      segmento('El capitán, sobre la tarjeta', 'trato', [['nada', 'No lo sabe'], ['sabe', 'Lo sabe'], ['preso', 'Encerró a Ibarra']], e.trato, v => { e.trato = v; }, !hch.aBordo.includes('ibarra'),
        hch.preso ? 'Sale del calabozo para esto, atado con el capitán.' : ''),
      segmento('Cómo llega la tripulación con el capitán', 'previa', [['alta', 'Confía'], ['media', 'Lo justo'], ['baja', 'Desconfía']], e.previa, v => { e.previa = v; }, !hch.aBordo.includes('quiroga'),
        hch.cuerpos.length ? 'Ver los cuerpos les quita un punto de lealtad a todos.' : 'Es lo que dejaron los capítulos anteriores: salas, muertos y charlas.')),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que contesta el capitán'),
      h('p', { class: 'pista' }, callado ? (manda ? 'No queda nadie que le discuta.' : 'Sin capitán no hay discusión: manda Ibarra, si está.')
        : `Le discute ${quien}. También se puede tocar en el guion, donde se pregunta.`),
      contesta('Por la radio apagada', 'radio', [['confiesa', 'La apagó él'], ['calla', 'Silencio'], ['niega', 'Se rompió']]),
      contesta('Por la carga', 'carga', [['confiesa', 'Lo cuenta'], ['calla', 'Es asunto suyo'], ['niega', 'Suministros']]),
      contesta('Por el planeta', 'planeta', [['mision', 'La misión'], ['seguir', 'Es una orden'], ['despues', 'Adentro']]),
      contesta('Por la antena', 'antena', [['juntos', 'Van los dos'], ['suelta', 'Suelta el cable'], ['no', 'No: se suelta igual']])),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Cómo se vuelve'),
      segmento('Grietas que se cierran', 'cerradas', [0, 1, 2, 3].map(n => [n, String(n)]), e.cerradas, v => { e.cerradas = v; }, false,
        hch.grietas ? 'La bodega se pierde y el capitán pierde prestigio. La campaña sigue.' : ''),
      segmento('Quién revisa la antena', 'revisa', [['nadie', 'Nadie'], ['contra', callado ? 'Alguien' : quien], ['capitan', 'El capitán']], hch.revisa ? (hch.revisa === 'quiroga' ? 'capitan' : 'contra') : 'nadie', v => { e.revisa = v; }, !hch.dichos.antena,
        !hch.dichos.antena ? 'Se habla de ella al cerrar la tercera.' : hch.solto ? `Sin cable, solo va ${quien}.` : ''))
  ];
}

// Los ajustes del capítulo 7: con qué se llega, quiénes bajan y quién abre cada cuna.
function ajustesDeLaHelada(cap, e, hch) {
  const cuenta = { capitan: 'Le cuenta la versión del capitán: gana lealtad.', contra: 'Le cuenta la versión contraria: pierde lealtad al capitán.', duda: 'Le cuenta las dos versiones: no se la cambia.', sola: 'Le cuenta que el capitán murió.' };
  const caben = !hch.eligeGrupo;
  const cunas = hch.despiertos.map(id => h('div', { class: 'ajuste' },
    h('span', { class: 'rotulo' }, `Quién despierta a ${nombre(id)}`),
    h('div', { class: 'segmento varios', role: 'group', 'aria-label': `Quién despierta a ${nombre(id)}` },
      hch.pueden[id].map(q => h('button', { type: 'button', 'data-k': `por-${id}-${q}`, 'aria-pressed': String(hch.por[id] === q), onclick: () => cambiar(() => { e.por[id] = q; }) }, nombre(q)))),
    hch.version[id] && h('p', { class: 'pista' }, `${cuenta[hch.version[id]]}${hch.otraVez[id] ? ' Ya se lo contó a otro: esta vez, más corto.' : ''}`)));
  return [
    h('section', { class: 'bloque' },
      h('h2', {}, 'Quiénes bajan'),
      h('p', { class: 'pista' }, 'El capitán e Ibarra se quedan en el puente, salvo que no quede nadie más. La radio no llega hasta ahí.'),
      hch.elegibles.length > 0 && h('div', { class: 'ajuste' },
        h('span', { class: 'rotulo' }, 'Bajan'),
        h('div', { class: `segmento varios${caben ? ' apagado' : ''}`, role: 'group', 'aria-label': 'Bajan' },
          hch.elegibles.map(id => h('button', {
            type: 'button', 'data-k': `bajan-${id}`, 'aria-pressed': String(hch.elegidos.includes(id)), disabled: caben,
            onclick: () => cambiar(() => subir(e, hch, id, 'bajan'))
          }, nombre(id)))),
        h('p', { class: 'pista' }, caben ? 'Bajan todos los que pueden: el juego no pregunta.' : `Son ${cap.helada.cupo}. Al elegir a alguien más, se queda quien hacía más que estaba elegido.`))),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Las cunas'),
      h('p', { class: 'pista' }, 'Quien abre la cuna cuenta lo que pasó según cuánto confía en el capitán.'),
      cunas.length ? cunas : h('p', { class: 'pista' }, 'No queda nadie abajo que las abra.')),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que viene de antes'),
      ajustesDeLaComida(e, hch),
      segmento('La sala de relevo', 'relevo', [[false, 'Asegurada'], [true, 'Perdida']], e.relevo, v => { e.relevo = v; }, false,
        e.relevo ? 'Lo que la tomó siguió bajando: hay cuatro congelados más.' : ''),
      segmento('La antesala de la bodega', 'antesala', [['no', 'Asegurada'], ['rota', 'Puerta rota'], ['perdida', 'Perdida']], e.antesala, v => { e.antesala = v; }),
      segmento('La bodega, desde el casco', 'bodega', [[false, 'Asegurada'], [true, 'Perdida']], e.bodega, v => { e.bodega = v; }),
      segmento('Ibarra', 'preso', [[false, 'Libre'], [true, 'En el calabozo']], e.preso, v => { e.preso = v; }, e.seis.ibarra === 'antes' || e.seis.quiroga === 'antes'),
      segmento('Cómo llega la tripulación con el capitán', 'previa', [['alta', 'Confía'], ['media', 'Lo justo'], ['baja', 'Desconfía']], e.previa, v => { e.previa = v; }, !hch.capitan,
        hch.cuaderno && hch.capitan ? 'Es lo que dejaron los capítulos anteriores. Al saberse que mintió sobre la lista, todos pierden medio punto más.' : 'Es lo que dejaron los capítulos anteriores.'),
      segmento('Qué dijo el capitán de la carga, en el casco', 'carga', [['confiesa', 'Lo que podía'], ['calla', 'Nada'], ['niega', 'Suministros']], e.carga, v => { e.carga = v; }, !hch.capitan))
  ];
}

// Los ajustes del capítulo 8: con qué se llega, qué pasa con cada sala y lo que decide el capitán.
function ajustesDelPeso(cap, e, hch) {
  const P = cap.peso;
  const cosas = { repuestos: 'Repuestos a salvo', botiquin: 'Botiquines a salvo', comida: 'Cajas de comida a salvo', recuerdos: 'Cosas del dormitorio a salvo' };
  const cambio = clave => cambioDicho(DATOS, cap, hch.cambios[clave] || {}) || 'No le cambia la lealtad a nadie.';
  const sello = hch.sello;
  const porque = { desconfia: 'es quien menos confía en el capitán', muerto: 'nadie desconfía del capitán, y ya no puede defenderse', apenas: 'nadie desconfía del capitán: es quien menos confía' };
  return [
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que viene de antes'),
      ajustesDeLaComida(e, hch),
      segmento('Lo que quedó congelado abajo', 'heladas', [[false, 'Nada'], [true, 'Algo']], e.heladas, v => { e.heladas = v; }),
      segmento('La bodega, desde el casco', 'perdida', [[false, 'Asegurada'], [true, 'Perdida']], e.perdida, v => { e.perdida = v; }),
      segmento('Ibarra', 'preso', [[false, 'Libre'], [true, 'En el calabozo']], !!hch.preso, v => { e.preso = v; }, !hch.aBordo.includes('ibarra') || !hch.aBordo.includes('quiroga'),
        hch.preso ? 'Sale para esto: hacen falta manos.' : ''),
      segmento('Cómo llega la tripulación con el capitán', 'previa', [['alta', 'Confía'], ['media', 'Lo justo'], ['baja', 'Desconfía']], e.previa, v => { e.previa = v; }, !hch.aBordo.includes('quiroga'),
        'Es lo que dejaron los capítulos anteriores. De ahí sale quién cortó el sello.'),
      segmento('Qué dijo el capitán del planeta, en el casco', 'planeta', [['mision', 'La misión'], ['seguir', 'Es una orden'], ['despues', 'En la mesa']], e.planeta, v => { e.planeta = v; }, !hch.aBordo.includes('quiroga')),
      segmento('Y de la carga', 'carga', [['confiesa', 'Lo que podía'], ['calla', 'Nada'], ['niega', 'Suministros']], e.carga, v => { e.carga = v; }, !hch.aBordo.includes('quiroga'))),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Las salas'),
      h('p', { class: 'pista' }, hch.libres ? 'Con la cuarta que se suelta, termina: las demás se quedan con la nave.'
        : `Hay que soltar cuatro: ${hch.sueltas.length === 0 ? 'no se soltó ninguna' : hch.sueltas.length === 1 ? 'va una' : `van ${hch.sueltas.length}`}. Con menos, la partida se pierde.`),
      P.salas.map(r => [
        segmento(r.nombre, `sala-${r.id}`, [['queda', 'Se queda'], ['suelta', 'Se suelta'], ['mordida', 'La muerde']], hch.modulos[r.id], v => { e[`sala_${r.id}`] = v; }, false, `${r.cuesta}.`),
        r.fardo && hch.modulos[r.id] !== 'queda' && segmento(cosas[r.fardo], `salvo-${r.fardo}`, [0, 1, 2].map(n => [n, String(n)]), e[`salvo_${r.fardo}`], v => { e[`salvo_${r.fardo}`] = v; })
      ])),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que hace el capitán'),
      segmento('Por qué no suelta la bodega', 'bodega', [['orden', 'Es una orden'], ['mentira', 'La nave se parte'], ['admite', 'No puede decirlo']], hch.dichos.bodega ?? null, v => { e.bodega = v; }, !hch.discuten,
        hch.discuten ? cambio('bodega') : !hch.afuera.includes('quiroga') ? 'Sin capitán, la prohíbe Lucio; y sin Lucio, el acople no responde.' : !hch.sueltas.length ? 'Se pregunta al soltar la primera sala.' : 'No queda quien le pregunte.'),
      h('div', { class: 'ajuste' },
        h('span', { class: 'rotulo' }, 'Quién encuentra la sierra'),
        h('div', { class: 'segmento varios', role: 'group', 'aria-label': 'Quién encuentra la sierra' },
          [...(hch.modulos.dormitorio === 'suelta' ? [] : ['nadie']), ...hch.pudieron].map(id => h('button', { type: 'button', 'data-k': `halla-${id}`, 'aria-pressed': String((sello?.halla || 'nadie') === id), onclick: () => cambiar(() => { e.halla = id; }) }, id === 'nadie' ? 'Nadie' : nombre(id)))),
        h('p', { class: 'pista' }, sello ? `El sello lo cortó ${nombre(sello.id)}: ${porque[sello.como]}.` : 'Si nadie revisa el dormitorio, no se sabe quién cortó el sello.')),
      segmento('Con quien cortó el sello', 'sello', [['expone', 'Lo dice'], ['calla', 'Se lo guarda']], hch.dichos.sello ?? null, v => { e.sello = v; }, !('sello' in hch.dichos), 'sello' in hch.dichos ? cambio('sello') : ''))
  ];
}

// Los ajustes del capítulo 9: con qué se llega, qué contesta el capitán, y cómo termina la pelea.
function ajustesDelMotin(cap, e, hch) {
  const quien = id => id ? nombre(id) : '';
  const manda = quien(hch.manda), contra = quien(hch.contra.despues);
  const confia = ['ibarra', 'lucio', hch.manda];
  const van = n => n === 0 ? 'nadie' : n === 1 ? 'uno' : String(n);
  const finales = { perdona: 'Lo perdonan', encierra: 'Lo encierran', espacio: 'Al espacio', baliza: 'Se queda con ella', sigue: 'Sigue encendida', baja: 'La sueltan, y bajan' };
  return [
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que viene de antes'),
      segmento('Cajas en la despensa', 'despensa', [0, 2, 4].map(n => [n, String(n)]), e.despensa, v => { e.despensa = v; }, false,
        hch.aBordo.includes('lucio') && !hch.aBordo.includes('greta') && !hch.aBordo.includes('nico') ? 'Sin quien mantenga los motores y sin comida, a Lucio la cuenta le da al revés: se pasa de lado.' : 'Lucio solo se pasa de lado si no queda comida, ni Greta, ni Nico.'),
      segmento('Registros del capitán que se leyeron', 'pruebas', [0, 1, 2, 3, 4].map(n => [n, String(n)]), e.pruebas, v => { e.pruebas = v; }, false,
        hch.lector ? `Los leyó ${quien(hch.lector)}. En orden: la radio, las cartas, el manifiesto y la orden de zarpe. Con los cuatro, Clara ve que todo encaja.` : 'Nadie los leyó.'),
      segmento('La antesala de la bodega', 'antesala', [[false, 'No se abrió'], [true, 'Se abrió al vacío']], e.antesala, v => { e.antesala = v; }, false,
        !e.antesala ? '' : !hch.adentro.length ? 'A quien quedó adentro se lo elige debajo de su retrato.' : hch.sabenAntesala ? `${quien(hch.lector)} leyó que se cancelaba con la tarjeta del capitán, y lo dice. Maidana no se lo perdona.` : 'Nadie leyó que se cancelaba con la tarjeta del capitán.'),
      segmento('La bodega, desde el casco', 'perdida', [[false, 'Asegurada'], [true, 'Perdida']], e.perdida, v => { e.perdida = v; }),
      segmento('El comedor', 'comedor', [[false, 'Sigue ahí'], [true, 'Se soltó']], e.comedor, v => { e.comedor = v; }),
      segmento('Ibarra', 'preso', [[false, 'Libre'], [true, 'En el calabozo']], !!hch.preso, v => { e.preso = v; }, !hch.aBordo.includes('ibarra') || !hch.aBordo.includes('quiroga'),
        hch.preso ? 'Lo traen a la mesa.' : ''),
      hch.aBordo.includes('duarte') && h('div', { class: 'ajuste' },
        h('span', { class: 'rotulo' }, 'Quién despertó a Duarte'),
        h('div', { class: 'segmento varios', role: 'group', 'aria-label': 'Quién despertó a Duarte' },
          ['noemi', 'maidana', 'greta', 'dante', 'robles', 'clara'].map(id => h('button', { type: 'button', 'data-k': `saco-${id}`, 'aria-pressed': String(e.saco === id), onclick: () => cambiar(() => { e.saco = id; }) }, nombre(id)))),
        hch.bajas.includes(e.saco) && h('p', { class: 'pista' }, `${quien(e.saco)} murió: Duarte siente que le debe esto.`))),
    h('section', { class: 'bloque' },
      h('h2', {}, 'La confianza en el capitán'),
      h('p', { class: 'pista' }, 'Pesa solo si el capitán se calla. Si dice la verdad, cada uno elige por lo que cree.'),
      segmento('Cómo llega la tripulación', 'previa', [['suelta', 'De inicio'], ['alta', 'Confía'], ['media', 'Lo justo'], ['baja', 'Desconfía']], e.previa, v => { e.previa = v; }, !hch.aBordo.includes('quiroga'),
        '«De inicio» es la del nivel suelto. En la partida sale de lo que hizo el capitán en cada capítulo.'),
      h('div', { class: 'ajuste' },
        h('span', { class: 'rotulo' }, 'Desconfían, sea como sea'),
        h('div', { class: 'segmento varios', role: 'group', 'aria-label': 'Desconfían, sea como sea' },
          hch.aBordo.filter(id => !confia.includes(id)).map(id => h('button', { type: 'button', 'data-k': `desconfia-${id}`, 'aria-pressed': String(e.desconfian.includes(id)), onclick: () => cambiar(() => { e.desconfian = e.desconfian.includes(id) ? e.desconfian.filter(x => x !== id) : [...e.desconfian, id]; }) }, nombre(id)))))),
    h('section', { class: 'bloque' },
      h('h2', {}, 'La mesa'),
      h('p', { class: 'pista' }, hch.pregunta ? `Si se calla, ${hch.van.calla === 0 ? 'no se va nadie' : `se van ${van(hch.van.calla)}`.replace('se van uno', 'se va uno')} con ${quien(hch.contra.antes)}. Si habla, ${hch.van.verdad === 0 ? 'no se va nadie' : `se van ${van(hch.van.verdad)}`.replace('se van uno', 'se va uno')}.`
        : !hch.manda ? 'No queda quien conteste: se abre la puerta.' : hch.contra.antes === 'lucio' ? 'El capitán lo dice, y solo Lucio se opone.' : 'No queda quien le pida que abra.'),
      segmento(hch.manda ? `Qué contesta ${manda}` : 'Qué se contesta', 'respuesta', [['verdad', 'La verdad'], ['calla', 'No explica nada']], hch.respuesta || null, v => { e.respuesta = v; }, !hch.pregunta),
      segmento('A quién se sigue', 'bando', [['mision', manda || 'Quien manda'], ['planeta', contra || 'Quien pide que abra']], hch.pelean ? hch.bando : null, v => { e.bando = v; }, !hch.pelean,
        hch.duelo ? 'No queda nadie más a bordo: es uno contra el otro, y termina cuando uno cae.' : hch.pelean ? '' : hch.modo === 'hablar' ? 'A Ibarra no lo sigue nadie: se va solo a la bóveda, y hay que llegar antes que él.' : 'Nadie se levanta en contra: se pelea solo con el enjambre.')),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Cómo termina'),
      hch.pelean && segmento('La pelea', 'fin', [['reducido', `Cae ${contra}`], ...(hch.duelo ? [] : [['llegan', hch.modo === 'timon' ? 'Llegan al timón' : 'Abren la bóveda']]), ['nadie', hch.duelo ? `Cae ${manda}` : `Cae ${manda} con los suyos`]], hch.fin, v => { e.fin = v; }),
      hch.modo === 'hablar' && segmento('Ibarra', 'charla', [['habla', 'Llegan a hablar con él'], ['tarde', 'Llegan tarde']], hch.razon, v => { e.charla = v; }),
      segmento(hch.reo ? `Qué se hace con ${quien(hch.reo)}` : 'Qué se hace con la baliza', 'destino', hch.destinos.map(x => [x, finales[x]]), hch.destino || null, v => { e.destino = v; }, !hch.destinos.length,
        hch.destinos.length ? '' : hch.gana === 'nadie' ? 'Siguen juntos, y sabiendo.' : 'No queda a quién juzgar.'))
  ];
}

// Los ajustes del capítulo 5: la despensa, las salas, la tarjeta y lo que se trae al comedor.
function ajustesDelDescanso(cap, e, hch) {
  const quien = hch.intruso ? nombre(hch.intruso) : '';
  const sinTarjeta = !hch.intruso;
  const pistaTarjeta = sinTarjeta ? 'No queda nadie que pueda llevarse la tarjeta.'
    : hch.modo === 'decide' ? ''
      : hch.modo === 'avisa' ? `En la consola está ${nombre(hch.enConsola)}, que lo dice en voz alta: el capitán anula la tarjeta.`
        : hch.modo === 'mando' ? `Sin capitán no hay a quién avisarle: ${nombre(hch.enConsola)} sigue la tarjeta desde la consola.`
          : 'No hay nadie en la consola: nadie ve el registro.';
  const pistaJuicio = hch.seJuzga ? ''
    : sinTarjeta ? ''
      : hch.destino === 'cayo' ? `${quien} cae en el pasillo de servicio: no hay a quién juzgar.`
        : !hch.descubierto ? 'El capitán no se entera: no hay juicio.'
          : !hch.capitan ? 'Sin capitán no hay quien juzgue.'
            : 'Con una sala perdida el capitán no tiene prestigio para castigar: solo puede pedir la tarjeta de vuelta.';
  return [
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que viene de antes'),
      ajustesDeLaComida(e, hch),
      segmento('La sala de popa', 'popa', [[false, 'Asegurada'], [true, 'Perdida']], e.popa, v => { e.popa = v; }),
      segmento('La sala de relevo', 'relevo', [[false, 'Asegurada'], [true, 'Perdida']], e.relevo, v => { e.relevo = v; }),
      segmento('Grietas sin sellar en la antesala de la bodega', 'grietas', [0, 1, 2, 4].map(n => [n, String(n)]), hch.salas.includes('tunel') ? null : e.grietas, v => { e.grietas = v; }, hch.salas.includes('tunel'),
        hch.grietas >= 4 ? 'Por ellas entra enjambre a la cubierta, por las dos bandas.' : hch.grietas >= 2 ? 'Por ellas entra enjambre a la cubierta.' : ''),
      segmento('La antesala de la bodega', 'antesala', [['no', 'Asegurada'], ['rota', 'Puerta rota'], ['abierta', 'Se abrió'], ['perdida', 'Perdida']], e.antesala, v => { e.antesala = v; }, false,
        `${{ rota: 'El capitán detuvo la apertura, y la sala sigue en pie. ', perdida: 'Se perdió sin que nadie llegara a ella. ', abierta: hch.pudo ? `El capitán salió y no la detuvo: queda escrito en la primera terminal${hch.adentro.length ? '' : ', aunque hayan salido todos'}. A quien quedó adentro se lo elige debajo de su retrato. ` : '' }[e.antesala] || ''}El descanso dura ${hch.turnos} turnos.${hch.salas.includes('tunel') ? ' Sin la antesala, dura la mitad.' : hch.salas.length ? ' Cada sala perdida le quita dos turnos y le cuesta prestigio al capitán.' : ''}`)),
    h('section', { class: 'bloque' },
      h('h2', {}, 'La tarjeta del capitán'),
      h('p', { class: 'pista' }, sinTarjeta ? 'Nadie se la lleva.'
        : `Se la lleva ${quien}: el primero de la lista que no esté en la consola${hch.operador ? `, que es de ${nombre(hch.operador)}` : ''}. Las decisiones también se pueden tocar en el guion.`),
      segmento('Greta, al verla en el registro', 'tarjeta', [['calla', 'Calla'], ['avisa', 'Avisa']], hch.modo === 'decide' ? e.tarjeta : null, v => { e.tarjeta = v; }, hch.modo !== 'decide', pistaTarjeta),
      segmento('Terminales que registra', 'pruebas', [0, 1, 2, 3, 4].map(n => [n, String(n)]), sinTarjeta ? null : hch.pruebas, v => { e.pruebas = v; }, sinTarjeta,
        hch.revocada ? 'Con la tarjeta anulada solo alcanza la del cuarto que ya había abierto.' : ''),
      segmento('Cómo termina', 'destino', [['retirado', 'Vuelve'], ['tarde', 'No vuelve'], ['cayo', 'Cae ahí']], sinTarjeta ? null : hch.destino, v => { e.destino = v; },
        sinTarjeta || hch.intrusoCae),
      segmento('El capitán, con quien le robó', 'juicio', [['nada', 'Lo deja pasar'], ['preso', 'Lo encierra'], ['espacio', 'Al espacio']], hch.seJuzga ? e.juicio : null, v => { e.juicio = v; }, !hch.seJuzga, pistaJuicio)),
    h('section', { class: 'bloque' },
      h('h2', {}, 'Lo que queda en el comedor'),
      segmento('Cajas de raciones', 'raciones', [0, 1, 2].map(n => [n, String(n)]), e.raciones, v => { e.raciones = v; }, false,
        `Van a la despensa: ${hch.quedan === 1 ? 'queda una caja' : `quedan ${hch.quedan} cajas`} para lo que sigue.`),
      segmento('Cajas de botiquín', 'botiquin', [0, 1, 2].map(n => [n, String(n)]), e.botiquin, v => { e.botiquin = v; }),
      segmento('Células y chapas', 'otras', [0, 1, 2, 3, 4].map(n => [n, String(n)]), e.otras, v => { e.otras = v; }),
      segmento('Compuertas sin cerrar', 'abiertas', [0, 1, 2, 4].map(n => [n, String(n)]), e.abiertas, v => { e.abiertas = v; }, false,
        e.abiertas ? 'Por cada una va a entrar más enjambre en lo que sigue.' : ''))
  ];
}

function pintarPanel(cap, e, g) {
  const panel = document.getElementById('panel');
  const dos = cap.id === 'nave2';
  const sala = cap.id === 'cosecha';
  const mesa = cap.id === 'nave3';
  const tunel = cap.id === 'tunel';
  const casco = cap.id === 'casco';
  const helada = cap.id === 'helada';
  const peso = cap.id === 'peso';
  const motin = cap.id === 'motin';
  const tres = sala || mesa || tunel || casco || helada || peso || motin;
  const elenco = h('section', { class: 'bloque elenco' },
    h('h2', {}, 'Tripulación'),
    h('p', { class: 'pista' }, dos || tres
      ? 'Clic en un retrato para sacar o devolver a alguien. Debajo de quien falta se elige cuándo cayó.'
      : 'Clic en un retrato para sacar o devolver a alguien.'),
    h('div', { class: 'rieles' },
      h('div', { class: 'riel' }, cap.tripulacion.map(id => ficha(cap, e, g, id, 'seis'))),
      dos && h('h2', {}, 'En las cápsulas'),
      tres && h('h2', {}, peso || motin ? 'Despertaron en el viaje' : 'Despertaron en la sala de relevo'),
      (dos || tres) && h('div', { class: 'riel' }, g.hechos.orden.map(id => ficha(cap, e, g, id, 'tropa'))),
      (mesa || tunel || casco || helada || peso || motin) && g.hechos.suplente && h('h2', {}, `En el puesto de ${nombre(g.hechos.suplente.de)}`),
      (mesa || tunel || casco || helada || peso || motin) && g.hechos.suplente && h('div', { class: 'riel' }, ficha(cap, e, g, g.hechos.suplente.quien, 'relevos')),
      helada && h('h2', {}, 'En las cunas de la cubierta de carga'),
      helada && h('div', { class: 'riel' }, g.hechos.nuevos.map(id => ficha(cap, e, g, id, 'nuevos')))));

  const bloques = [elenco];
  if (sala) bloques.push(...ajustesDeLaCosecha(cap, e, g.hechos));
  if (tunel) bloques.push(...ajustesDelTunel(cap, e, g.hechos));
  if (mesa) bloques.push(...ajustesDelDescanso(cap, e, g.hechos));
  if (casco) bloques.push(...ajustesDelCasco(cap, e, g.hechos));
  if (helada) bloques.push(...ajustesDeLaHelada(cap, e, g.hechos));
  if (peso) bloques.push(...ajustesDelPeso(cap, e, g.hechos));
  if (motin) bloques.push(...ajustesDelMotin(cap, e, g.hechos));
  if (dos) {
    const hch = g.hechos;
    const claraDespierta = hch.enTarima.includes('clara') && e.tropa.clara !== 'rota';
    bloques.push(h('section', { class: 'bloque' },
      h('h2', {}, 'Qué pasó y qué se decide'),
      h('p', { class: 'pista' }, 'Las decisiones también se pueden tocar en el guion, donde se toman.'),
      segmento('La sala de popa', 'popa', [[false, 'Asegurada'], [true, 'Perdida']], e.perdida, v => { e.perdida = v; }),
      segmento('Cápsulas que se despiertan', 'capsulas', [[1, 'Una'], [2, 'Dos'], [3, 'Tres']], hch.seDecide ? e.capsulas : cap.protocolo, v => { e.capsulas = v; }, !hch.seDecide,
        [hch.seDecide ? '' : 'El juego lo pregunta con dos bajas o más en popa. Con menos, vale el protocolo: dos.',
          hch.orden.includes('amparo') ? 'Sin Noemí, la segunda es la de Amparo, que se hace cargo del botiquín; la de Dante pasa al tercer lugar.' : '',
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
      l.fx && h('span', { class: 'fx' }, l.fx === 'mapa' && estado.cap === 'casco' ? 'La vista vuelve al casco' : EFECTOS[l.fx]),
      h('p', {}, l.texto)));
}

// Detener la apertura de la antesala, o no: si la sala se abre, la nota de la decisión ya dice
// quiénes seguían adentro, y son los que no salen.
function abrirOFrenar(e, que) {
  if (que === 'dejar') {
    for (const id of guion(DATOS, estado.cap, e).hechos.siguenAdentro) {
      const grupo = ['seis', 'tropa', 'relevos'].find(k => id in e[k]);
      if (!['sala', 'tunel'].includes(e[grupo][id])) e[grupo][id] = 'adentro';
    }
  }
  e.fin = que === 'detener' ? 'detenida' : 'bodega';
}

function decision(l) {
  const e = estado.partida[estado.cap];
  return h('div', { class: `decision${l.dicha ? '' : ' muda'}` },
    h('div', { class: 'rotulo' }, l.dicha ? 'Decisión del jugador' : `Decisión que no se pregunta: ${l.motivo}`),
    h('h4', {}, l.titulo),
    l.nota && h('p', { class: 'nota' }, l.nota),
    l.parejas && h('ul', { class: 'parejas' }, l.parejas.map((p, k) => h('li', {}, p.length > 1 ? lista(p.map(nombre)) : `${nombre(p[0])}, sin cable`,
      k === 0 && p[0] === 'quiroga' && p.length > 1 && h('em', {}, 'siempre juntos')))),
    l.parejas && l.dicha && h('p', { class: 'nota' }, 'Son las que propone el juego. Cambiarlas no cambia lo que se dice.'),
    h('div', { class: 'opciones' }, l.opciones.map(o => h('button', {
      class: 'opcion', type: 'button', 'data-k': `opcion-${l.clave}-${o.v}`, 'aria-pressed': String(l.varios ? l.elegida.includes(o.v) : l.dicha && o.v === l.elegida), disabled: !l.dicha,
      onclick: () => cambiar(() => { if (l.varios) subir(e, guion(DATOS, estado.cap, e).hechos, o.v, l.clave); else if (l.clave === 'apertura') abrirOFrenar(e, o.v); else e[l.clave] = o.v; })
    }, h('strong', {}, o.name), h('span', {}, o.text), o.marca && h('em', {}, 'La que el juego deja señalada')))));
}

function caida(b) {
  const partes = [];
  if (b.como === 'capsula') {
    partes.push(h('div', { class: 'rotulo' }, `Se rompe la cápsula de ${nombre(b.id)}`));
    partes.push(h('p', { class: 'sola' }, `${nombre(b.id)} muere sin llegar a despertar.`));
  } else {
    const cuando = MOMENTO_DE_CAIDA[estado.cap][b.momento];
    partes.push(h('div', { class: 'rotulo' }, b.cuando ? `${nombre(b.id)} ${b.cuando}` : `Cae ${nombre(b.id)} · ${cuando}`));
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
  } else if (cap.id === 'cosecha') {
    const hch = g.hechos;
    filas.push(['Llegan a la sala', `${lista(hch.aBordo.map(nombre)) || 'nadie'} (${hch.aBordo.length})`]);
    if (hch.caen.length) filas.push(['Caen en la sala', lista(hch.caen.map(nombre))]);
    if (hch.adentro.length) filas.push(['Quedan adentro', lista(hch.adentro.map(nombre))]);
    if (hch.suplente && hch.salen.length) filas.push(['La radio', `murió ${nombre(hch.suplente.de)}: al terminar, ${nombre(hch.suplente.quien)} toma su puesto`]);
    if (hch.aBordo.length && hch.aBordo.length <= 5) filas.push(['La plaga', 'con cinco o menos en la sala, es más chica']);
    filas.push(['Cómo termina', hch.salen.length
      ? `${hch.comida === 0 ? 'no se salva ninguna caja' : `${hch.comida} cajas de comida a salvo`} · la rama ${{ comida: 'da fruto: una caja más por capítulo', medicina: 'da medicina: una dosis de adrenalina para cada uno', aire: 'da aire: una casilla más en los dos primeros turnos' }[e.rama]}`
      : 'no llega nadie a la antesala: la partida se pierde']);
  } else if (cap.id === 'tunel') {
    const hch = g.hechos;
    if (!hch.aBordo.length) filas.push(['En el carro', 'nadie: la partida se pierde']);
    else {
      filas.push(['En el carro', lista(hch.suben.map(nombre))]);
      filas.push(['Refuerzos', hch.rescata
        ? `${nombre(hch.rescata)} busca otra bajada${hch.despiertan.length ? `, despierta a ${aQuienes(hch)}${pidePermiso(hch)}` : ''}${hch.reserva.length > 1 ? ` y trae a ${lista(hch.reserva.filter(id => id !== hch.rescata).map(nombre))}` : ''}`
        : hch.reserva.length ? `bajan solos ${lista(hch.reserva.map(nombre))}` : 'no queda nadie arriba']);
      const caen = [...hch.caenTunel, ...hch.caenCarro];
      if (caen.length) filas.push(['Caen en el túnel', lista(caen.map(nombre))]);
      if (hch.caenSala.length) filas.push(['Caen en la sala', lista(hch.caenSala.map(nombre))]);
      const manos = [...new Set([hch.fijo, hch.rociaTunel, hch.sala && hch.rociaSala, hch.sala && hch.suplente?.desde === 'sala' && hch.suplente.quien, hch.sala && hch.rociaFinal].filter(Boolean))];
      filas.push(['El señuelo y la espuma', manos.map(nombre).join(', después ')]);
      if (hch.adentro.length) filas.push(['No salen a tiempo', lista(hch.adentro.map(nombre))]);
      filas.push(['Cómo termina', ['mayor', 'detenida'].includes(hch.fin)
        ? (hch.quedan.length ? `${hch.fin === 'detenida' ? 'el capitán detiene la apertura y cae el perforador, con la puerta de la bodega rota' : 'cae el perforador'} · ${hch.grietas === 0 ? 'ninguna grieta abierta' : hch.grietas === 1 ? 'una grieta abierta' : `${hch.grietas} grietas abiertas`}` : 'no queda nadie en la sala: la partida se pierde')
        : !hch.hayRetirada ? (hch.fin === 'bodega' ? 'no sale nadie: la partida se pierde' : 'no queda nadie arriba: la partida se pierde')
          : `${hch.fin === 'carro' ? 'se pierde el carro' : 'se parte la puerta de la bodega'}: la antesala se abre al vacío y la campaña sigue`]);
      if (hch.pudo) filas.push(['El capitán', hch.adentro.length ? 'pudo detener la apertura, y no lo hizo' : 'sale con todos los demás, y no la detiene']);
    }
  } else if (cap.id === 'nave3') {
    const hch = g.hechos;
    const mesa = hch.aBordo.filter(id => id !== hch.intruso);
    filas.push(['En la mesa', `${lista(mesa.map(nombre)) || 'nadie'}${hch.bajas.length ? ` · ${hch.bajas.length === 1 ? 'una silla vacía' : `${hch.bajas.length} sillas vacías`}` : ''}`]);
    if (hch.suplente) filas.push(['La radio', hch.bajas.includes(hch.suplente.quien) ? 'nadie' : `${nombre(hch.suplente.quien)}, en el puesto de ${nombre(hch.suplente.de)}${hch.suplente.desde === 'asedio' ? ', desde que cae' : ''}`]);
    filas.push(['El descanso', `${hch.turnos} turnos${hch.salas.length ? ` (${['', 'una sala perdida', 'dos salas perdidas', 'tres salas perdidas'][hch.salas.length]})` : ''}`]);
    filas.push(['La consola', hch.operador ? `${nombre(hch.operador)}, ${hch.operador === 'greta' ? 'dos órdenes' : 'una orden'} por turno` : 'nadie la sabe manejar: las compuertas, a mano']);
    if (hch.intruso) {
      const quien = nombre(hch.intruso);
      const visto = { decide: e.tarjeta === 'calla' ? 'Greta la ve y calla' : 'Greta la ve y avisa', avisa: `${hch.enConsola ? nombre(hch.enConsola) : ''} la ve y lo dice`, mando: 'la consola la sigue', '': 'nadie la ve' }[hch.modo];
      const fin = { retirado: 'vuelve a tiempo', tarde: 'no vuelve a tiempo', cayo: 'cae en el pasillo' }[hch.destino];
      filas.push(['La tarjeta', `se la lleva ${quien} · ${visto} · registra ${hch.pruebas} de ${cap.terminales.length} · ${fin}`]);
      if (hch.descubierto) {
        filas.push(['El capitán', hch.seJuzga ? { nada: `lo sabe, y deja pasar a ${quien} con una amonestación`, preso: `lo sabe, y encierra a ${quien}`, espacio: `lo sabe, y lanza a ${quien} al espacio` }[hch.juicio]
          : hch.destino === 'cayo' ? 'lo sabe, y ya no hay a quién juzgar' : hch.capitan ? 'lo sabe, pero sin prestigio no puede castigar' : 'ya no está']);
      }
    } else filas.push(['La tarjeta', 'nadie se la lleva']);
    filas.push(['En el comedor', `${hch.cajas === 1 ? 'una caja' : `${hch.cajas} cajas`} · en la despensa, ${hch.quedan} · ${hch.puertas ? (hch.puertas === 1 ? 'una compuerta sin cerrar' : `${hch.puertas} compuertas sin cerrar`) : 'la cubierta cerrada'}`]);
  } else if (cap.id === 'casco') {
    const hch = g.hechos;
    filas.push(['Salen', `${lista(hch.aBordo.map(nombre)) || 'nadie: la partida se pierde'} (${hch.aBordo.length})`]);
    if (!hch.afuera.includes('greta') && !hch.afuera.includes('nico')) filas.push(['Las grietas', 'nadie sabe soldar: se cierran con la espuma de los trajes']);
    if (hch.cuerpos.length) filas.push(['A la deriva', lista(hch.cuerpos.map(nombre))]);
    if (hch.cayeron.length) filas.push(['Caen afuera', lista(hch.cayeron.map(nombre))]);
    filas.push(['La espuma', hch.suplente && hch.suplente.desde !== 'final' && !hch.bajas.includes(hch.suplente.quien) ? `${nombre(hch.suplente.quien)}, en el puesto de ${nombre(hch.suplente.de)}` : !hch.sella ? 'todos llevan la suya' : hch.aBordo.includes('clara') ? 'Clara' : 'otro carga con la mochila']);
    filas.push(['La discusión', hch.contra.antes ? `${nombre(hch.contra.antes)}, en el mismo cable que el capitán${hch.contra.asedio !== hch.contra.antes ? (hch.contra.asedio ? ` · cuando cae, toma la palabra ${nombre(hch.contra.asedio)}` : '') : ''}` : hch.aBordo.includes('quiroga') ? 'no queda quien le discuta' : 'no hay: falta el capitán']);
    filas.push(['Cómo termina', !hch.quedan.length ? 'no vuelve nadie: la partida se pierde'
      : hch.grietas ? `vuelven con ${hch.grietas === 1 ? 'una grieta abierta' : `${hch.grietas} grietas abiertas`}: la bodega se pierde`
        : `las tres cerradas${hch.revisa ? ` · ${nombre(hch.revisa)} revisa la antena` : ''}`]);
    if (hch.quedan.includes('quiroga')) {
      const de = l => lista(l.map(nombre)) || 'nadie';
      filas.push(['De qué lado queda cada uno', `con el capitán, ${de(hch.lados.capitan)} · en contra, ${de(hch.lados.contra)}${hch.lados.dudan.length ? ` · dudan, ${de(hch.lados.dudan)}` : ''}`]);
    }
  } else if (cap.id === 'helada') {
    const hch = g.hechos;
    filas.push(['Bajan', `${lista(hch.bajan.map(nombre)) || 'nadie: la partida se pierde'}`]);
    filas.push(['En el puente', `${lista(hch.arriba.map(nombre)) || 'nadie'}${hch.preso ? ` · ${nombre(hch.preso)}, en el calabozo` : ''}`]);
    if (hch.caen.length) filas.push(['Caen al bajar', lista(hch.caen.map(nombre))]);
    const cree = { capitan: 'la versión del capitán', contra: 'la versión contraria', duda: 'las dos versiones', sola: 'que el capitán murió' };
    for (const id of hch.nuevos) if (hch.por[id]) filas.push([nombre(id), `lo que le cuenta ${nombre(hch.por[id])}: ${cree[hch.version[id]]}`]);
    const tropa = hch.dormidos;
    if (tropa.length) {
      const si = tropa.filter(id => hch.por[id]), no = tropa.filter(id => !hch.por[id]);
      filas.push(['Dormían ahí abajo', [si.length && `se despierta a ${lista(si.map(nombre))}`, no.length && `${no.length > 1 ? 'siguen durmiendo' : 'sigue durmiendo'} ${lista(no.map(nombre))}`].filter(Boolean).join(' · ')]);
    }
    if (hch.caenFinal.length) filas.push(['Caen en el depósito', lista(hch.caenFinal.map(nombre))]);
    filas.push(['Cómo termina', hch.vuelven.length ? `vuelven ${hch.vuelven.length}, y son ${new Set([...hch.vuelven, ...hch.arriba]).size} en la mesa` : 'no vuelve nadie: la partida se pierde']);
  } else if (cap.id === 'peso') {
    const hch = g.hechos;
    const salas = ids => lista(ids.map(id => cap.peso.salas.find(r => r.id === id).nombre.toLowerCase()));
    filas.push(['A bordo', `${lista(hch.aBordo.map(nombre)) || 'nadie: la partida se pierde'} (${hch.aBordo.length})`]);
    if (hch.cayeron.length) filas.push(['Caen', lista(hch.cayeron.map(nombre))]);
    filas.push(['Se sueltan', salas(hch.sueltas) || 'ninguna']);
    if (hch.mordidas.length) filas.push(['Se lleva la boca', salas(hch.mordidas)]);
    filas.push(['El sello', hch.sello ? `lo cortó ${nombre(hch.sello.id)}${'sello' in hch.dichos ? hch.dichos.sello === 'expone' ? ', y el capitán lo dice' : ', y el capitán se lo guarda' : ''}` : 'no se sabe quién lo cortó']);
    filas.push(['Cómo termina', !hch.quedan.length ? 'no queda nadie: la partida se pierde' : hch.libres ? `la nave se suelta, con ${hch.quedan.length === 1 ? 'una persona' : `${hch.quedan.length} personas`} a bordo` : 'no se sueltan cuatro salas: la partida se pierde']);
    if (hch.quedan.includes('quiroga') && hch.libres) {
      const de = l => lista(l.map(nombre)) || 'nadie';
      filas.push(['De qué lado queda cada uno', `con el capitán, ${de(hch.lados.capitan)} · en contra, ${de(hch.lados.contra)}${hch.lados.dudan.length ? ` · dudan, ${de(hch.lados.dudan)}` : ''}`]);
    }
  } else if (cap.id === 'motin') {
    const hch = g.hechos;
    const de = l => lista(l.map(nombre)) || 'nadie';
    filas.push(['A bordo', `${lista(hch.aBordo.map(nombre)) || 'nadie: la partida se pierde'} (${hch.aBordo.length})`]);
    if (hch.manda) filas.push(['En la mesa', hch.pregunta ? `${nombre(hch.contra.antes)} pide que se abra · ${nombre(hch.manda)} ${hch.respuesta === 'verdad' ? 'dice la verdad' : 'no explica nada'}` : hch.contra.antes === 'lucio' ? `${nombre(hch.manda)} abre la bóveda por su cuenta` : 'nadie pide que se abra']);
    if (hch.aBordo.length) {
      filas.push(['Por mantenerla encendida', de(hch.mision)]);
      filas.push(['Por soltarla y bajar', de(hch.planeta)]);
      filas.push(['Qué se pelea', hch.duelo ? 'uno contra el otro, hasta que uno caiga' : { timon: 'el timón', boveda: 'la bóveda: hacen falta la tarjeta y la llave', hablar: 'nada entre ellos: hay que alcanzar a Ibarra antes que el enjambre', abrir: 'nada entre ellos: hay que llegar a la bóveda entre el enjambre' }[hch.modo]]);
    }
    if (hch.murieron.length) filas.push(['No se levantan', lista(hch.murieron.map(nombre))]);
    filas.push(['Cómo termina', hch.pierde ? 'no queda nadie en pie: la partida se pierde' : { mision: `gana ${nombre(hch.manda)}: la nave sigue su viaje`, planeta: `gana ${nombre(hch.contra.despues)}: la nave baja`, nadie: hch.destino === 'baja' ? 'siguen juntos: la sueltan y bajan' : hch.destino ? 'siguen juntos: queda encendida' : 'siguen juntos, y sabiendo' }[hch.gana]]);
    if (!hch.pierde) filas.push(['Entran en la bóveda', hch.entran.length === 1 ? `${nombre(hch.entran[0])}, y nadie más` : de(hch.entran)]);
  } else {
    const hch = g.hechos;
    const llegan = cap.tripulacion.filter(id => e.seis[id] !== 'antes');
    filas.push(['Llegan a la sala', `${lista(llegan.map(nombre)) || 'nadie'} (${llegan.length} de ${cap.tripulacion.length})`]);
    filas.push(['La sala de popa', e.perdida ? 'perdida: el capitán llega sin prestigio' : 'asegurada']);
    filas.push(['En la tarima', `${hch.enTarima.length === 1 ? 'la cápsula' : 'las cápsulas'} de ${lista(hch.enTarima.map(nombre))}${hch.seDecide ? '' : ' (el protocolo)'}${hch.menosEnjambre ? ' · salen menos roedores' : ''} · ciclo ${e.deshielo === 'corto' ? 'cortado' : 'completo'}, ${hch.turnos} turnos`]);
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
    if (b.ocurre && !b.opcional) n++;
    partes.push(h('section', { class: `escena${b.ocurre ? '' : ' no-ocurre'}${b.opcional ? ' opcional' : ''}` },
      h('header', {},
        h('span', { class: 'numero' }, !b.ocurre ? 'No ocurre' : b.opcional ? b.rotulo || 'En la mesa' : `Escena ${n}`),
        h('h3', {}, b.titulo),
        h('p', { class: 'cuando-pasa' }, b.ocurre ? b.cuando : `${b.cuando} En esta partida no: ${b.porque}.`)),
      h('div', { class: 'lineas' }, b.lineas.map(l => linea(b.ocurre ? l : { ...l, estrella: false }, estado.verTodo))),
      b.deja && h('p', { class: 'queda' }, h('b', {}, 'Deja: '), b.deja + '.')));
  }
  partes.push(h('p', { class: 'pie' }, 'Los textos salen del guion del juego y las condiciones son las mismas que usa la partida.'
    + (cap.id === 'nave2' ? ' Quien cae «en el asedio» cae apenas empieza: está en la charla de entrada y falta en todo lo que sigue. Quien cae «al final» llega a ver abrirse las cápsulas y falta en la última escena.' : '')
    + (cap.id === 'cosecha' ? ' Quien «cae en la sala» cae antes de que tiemble el piso y falta en todo lo que sigue. Quien «queda adentro» no llega a la antesala: muere cuando se cierra la compuerta y falta en la última escena. Vera habla siempre: no pelea, y por eso no puede faltar.' : '')
    + (cap.id === 'tunel' ? ' Quien «cae en el túnel» cae antes de la mitad de la persecución y falta en todo lo que sigue; solo puede pasarle a quien va en el carro. Quien «cae en la sala» está en las escenas de la pelea y falta en la última. Quien «no sale a tiempo» sigue en la antesala cuando se abre al vacío: solo puede pasar si nadie detiene la apertura. Nadie que duerma aparece si no lo despertó alguien.' : '')
    + (cap.id === 'nave3' ? ' Quien cae «en el descanso» está en la mesa de entrada y falta en todo lo que sigue; si es quien se llevó la tarjeta, cae en el pasillo de servicio. Las conversaciones de la mesa son optativas: cada una ocurre si el jugador sienta a los dos a conversar.' : '')
    + (cap.id === 'casco' ? ' Quien «quedó a la deriva» murió en un capítulo anterior y salió al vacío: se lo llevó la racha o lo mandó lanzar el capitán, y es a quien ven afuera. Quien «cae al salir» falta desde la primera grieta; quien «cae al volver», solo en la última escena. De qué lado queda cada uno se calcula con lo que se elige aquí; en la partida pesa también lo que hizo el capitán en cada capítulo.' : '')
    + (cap.id === 'helada' ? ' Quien «cae al bajar» falta desde la primera cuna; quien «cae en el depósito», solo en la última escena. Solo puede caer quien baja. Quien «despierta al final» falta en las partes del recorrido que se cruzan antes. Qué versión cuenta cada uno se calcula con lo que se elige aquí; en la partida pesa también lo que hizo el capitán en cada capítulo.' : '')
    + (cap.id === 'peso' ? ' Quien «cae al principio» falta desde la primera sala que se suelta. Quien «se va con una sala» o «se lo lleva la boca» está en todas las escenas hasta que lo pierden. Quien «cae al final» falta solo en la última. De quién es la sierra, y de qué lado queda cada uno, se calcula con lo que se elige aquí; en la partida pesa también lo que hizo el capitán en cada capítulo.' : '')
    + (cap.id === 'motin' ? ' Quien «queda en el suelo» se levanta cuando termina la pelea. A quien «lo encuentra el enjambre» o «lo rematan en el suelo» no: falta en todo lo que sigue, y esto último solo puede pasar si el capitán se calló. Debajo de cada retrato se lee de qué lado queda y por qué. En la bóveda se camina sin turnos: cada cosa se mira si alguien se acerca.' : '')));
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
