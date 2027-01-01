// Lo que comparten las partes de la página del simulador: armar elementos, cómo se llama y de qué
// color es cada tripulante, y avisar que algo de la partida cambió.

import { DATOS } from './datos.js';

// El color de cada tripulante: el acento de su traje, aclarado para leerse sobre oscuro.
export const COLOR = {
  quiroga: '#e6b04a', ibarra: '#45b5bb', noemi: '#6fd6ae', greta: '#f59a4a', maidana: '#e8685f',
  nico: '#f4cf52', robles: '#a3bb55', dante: '#739fe6', clara: '#b48cf0', vera: '#7fc26b',
  duarte: '#d08555', amparo: '#4fd3e4', lucio: '#d0668a'
};

export function h(etiqueta, props = {}, ...hijos) {
  const el = document.createElement(etiqueta);
  for (const [k, v] of Object.entries(props)) {
    if (v === false || v == null) continue;
    if (k === 'class') el.className = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k === 'style') el.style.cssText = v;
    else if (k === 'checked' || k === 'disabled') el[k] = !!v;
    else el.setAttribute(k, v === true ? '' : String(v));
  }
  for (const x of hijos.flat(Infinity)) if (x != null && x !== false) el.append(x);
  return el;
}

export const nombre = id => DATOS.elenco[id].nombre;

export function retrato(id) {
  return h('span', { class: 'hexa', style: `--c:${COLOR[id] || 'var(--tenue)'}` },
    h('img', { src: `retratos/${id}.webp`, alt: '', width: 144, height: 144, loading: 'lazy' }));
}

// Lo que hace la página cuando se toca algo de la partida: lo pone vista.js.
let alCambiar = como => como();
export const cambiar = como => alCambiar(como);
export const conCambiar = f => { alCambiar = f; };
