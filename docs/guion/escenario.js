// La puesta en escena del simulador: convierte lo que se dice en una partida (motor.js) en pasos,
// uno por cada vez que el jugador aprieta para seguir, con lo que se ve en cada uno: el telón bajo
// y los retratos a los lados, o la sala del juego detrás. Las reglas son las de la partida (say,
// telon y _cara_del_telon, en godot/src/ui/hud.gd).

import { FONDOS } from './fondos/lista.js';
import { AJUSTES, ESTADOS, capitulo, estadoInicial, guion, hechos, unaEscena } from './motor.js';

export const EFECTOS = { telon: 'Baja el telón', mapa: 'Se levanta el telón', apagon: 'Apagón', pasillo: 'El pasillo de servicio', esclusa: 'Se oye la esclusa', temblor: 'Tiembla la sala', alarma: 'Suena la alarma', marca: 'Se marca por dónde va a cruzar y dónde va a caer el árbol',
  cuerpos: 'La vista busca los cuerpos, a lo lejos', estela: 'La vista gira hacia popa', planeta: 'La vista gira a babor', gancho: 'Se abre un mosquetón', vuelco: 'La nave se da vuelta', golpe: 'Un golpe sacude la nave y suena la alarma',
  pasa: 'Elige su lado', oscuro: 'Se queda todo a oscuras', late: 'Se enciende la luz, y se ve la bóveda entera',
  entran: 'El enjambre entra por la puerta que quedó abierta', cierra: 'Se cierra la puerta', rodean: 'El enjambre ya rodea la baliza' };
const TIEMBLA = ['temblor', 'vuelco', 'golpe'];

// Qué foto del juego va detrás. de: la de cada escena (_ es la del capítulo); en: la de adónde mira
// la cámara (at); fx: la que deja un efecto. Las fotos las saca tools/guion/fondos.sh.
const SALAS = {
  nave1: { _: 'popa', de: { racha: 'popa-racha' } },
  nave2: { _: 'relevo', de: { registro: 'relevo-registro', ruido: 'relevo-oscuro', capsulas: 'relevo-oscuro', despertar: 'relevo-tarima' }, en: { capsula1: 'relevo-tarima', registro: 'relevo-registro' }, fx: { apagon: 'relevo-oscuro' } },
  cosecha: { _: 'huerta', de: { coloso: 'huerta-coloso', caida: 'huerta-caido' }, en: { arbol: 'huerta-arbol', maiz: 'huerta-maiz', trigo: 'huerta-trigo', calabazas: 'huerta-antesala', '11,15': 'huerta-antesala' }, fijas: ['coloso', 'caida'] },
  tunel: { _: 'sala', de: { intro: 'tunel', aerosol_tunel: 'tunel-carro', radio: 'tunel-carro', lejos: 'tunel-carro', sala: 'sala-mayor', abierto: 'sala-mayor', furia: 'sala-mayor' }, en: { presa: 'tunel', mayor: 'sala-mayor', puerta: 'sala-puerta', salida: 'sala-salida' } },
  nave3: { _: 'comedor', de: { llegada: 'pasillo', tarjeta: 'comedor-consola', anulada: 'pasillo', prueba_radio: 'pasillo', prueba_cartas: 'pasillo', prueba_manifiesto: 'pasillo', prueba_orden: 'pasillo', retirada: 'pasillo' }, en: { consola: 'comedor-consola' }, fx: { pasillo: 'pasillo' } },
  casco: { _: 'casco', fx: { cuerpos: 'casco-cuerpos', estela: 'casco-estela', planeta: 'casco-planeta' } },
  helada: { _: 'helada', de: { galeria: 'helada-galeria', fondo: 'helada-galeria', pasillo: 'helada-pasillo', puerta: 'helada-pasillo', deposito: 'helada-deposito', despierta_duarte: 'cuna-duarte', despierta_amparo: 'cuna-amparo', despierta_lucio: 'helada-deposito', entrada: 'helada-entrada', calefaccion: 'helada-tibia', final: 'helada-deposito' } },
  sacudida: { _: 'cruz', de: { primer_giro: 'cruz-girada', compuerta: 'cruz-pozo', racimo: 'cruz-pozo', perdido: 'cruz-pozo', libre: 'cruz-girada' } },
  motin: { _: 'salon', de: { rematado: 'salon-puerta', adentro: 'boveda-oscura', mira_placa: 'boveda-placa', mira_carga: 'boveda-carga', mira_rumbo: 'boveda-rumbo', mira_enjambre: 'boveda-enjambre', mira_baliza: 'boveda' },
    fx: { oscuro: 'boveda-oscura', late: 'boveda-sola', entran: 'boveda-entran', rodean: 'boveda' }, mesa: 'salon-mesa' }
};
// la foto con la que se presenta cada capítulo
export const PORTADA = { nave1: 'popa', nave2: 'relevo', cosecha: 'huerta-arbol', tunel: 'sala-mayor', nave3: 'comedor', casco: 'casco-planeta', helada: 'helada', sacudida: 'cruz-entera', motin: 'boveda' };

// Si la partida es la que el juego da por defecto: entonces las fotos pueden mostrar a la
// tripulación. Con alguien menos, se usa la de la sala vacía: no se ve a quien no está.
export function estaEntera(datos, capId, e) {
  const d = estadoInicial(datos)[capId];
  return ['seis', 'tropa', 'relevos'].every(g => Object.entries(d[g] || {}).every(([id, v]) => e[g][id] === v));
}

const foto = (nombre, entera) => !entera && FONDOS.has(nombre + '-v') ? nombre + '-v' : FONDOS.has(nombre) ? nombre : nombre + '-v';

// El retrato de alguien: Vera lleva el casco puesto desde el capítulo 4, y Noemí tiene otra cara
// para cuando sonríe.
export function cara(id, capId, gesto = '') {
  if (id === 'vera' && !['nave1', 'nave2', 'cosecha'].includes(capId)) return 'veraCasco';
  return gesto === 'alegre' && id === 'noemi' ? 'noemi-alegre' : id;
}

// Los pasos de un capítulo en la partida e (g es lo que devolvió guion()). Cada uno:
//   id, escena (el bloque), tipo: 'rotulo' | 'linea' | 'decision' | 'fin'
//   linea: k, quien, texto, radio, efectos   decision: l (la del motor)
//   ve: { telon, lugar, caras: [a, b], habla: 0 | 1 | -1, fondo, tiembla }
export function pasos(datos, capId, e, g) {
  const entera = estaEntera(datos, capId, e), S = SALAS[capId], h = g.hechos, out = [];
  const st = { telon: false, lugar: '', quien: ['', ''], gesto: ['', ''], ultimo: '', fondo: '' };
  const ver = (habla, mas = {}) => ({ telon: st.telon, lugar: st.lugar, caras: st.quien.map((id, i) => id ? cara(id, capId, st.gesto[i]) : ''), habla, fondo: foto(st.fondo, entera), ...mas });
  // quien habla con el telón bajo: el lado que ya tenía, o el que esté libre, o el de quien no habló último
  const aLaVista = (id, gesto) => {
    if (!id) return -1;
    let i = st.quien.indexOf(id);
    if (i < 0) { i = !st.quien[0] ? 0 : !st.quien[1] ? 1 : 1 - Math.max(0, st.quien.indexOf(st.ultimo)); st.quien[i] = id; }
    st.gesto[i] = gesto; st.ultimo = id;
    return i;
  };
  for (const b of g.bloques) {
    if (b.tipo === 'caida') {
      st.telon = false;
      if (!st.fondo) st.fondo = S._;
      out.push({ id: `cae-${b.id}|titulo`, escena: `cae-${b.id}`, tipo: 'rotulo', caida: b, ve: ver(-1) });
      if (b.ultima) out.push({ id: `cae-${b.id}|0`, escena: `cae-${b.id}`, tipo: 'linea', k: b.k, quien: b.id, texto: b.ultima, aparte: 'lo último que dice', efectos: [], ve: ver(-1) });
      b.duelo.forEach((d, i) => out.push({ id: `cae-${b.id}|${i + 1}`, escena: `cae-${b.id}`, tipo: 'linea', k: d.k, quien: d.quien, texto: d.texto, aparte: d.a ? `a ${datos.elenco[d.a].nombre}` : '', efectos: [], ve: ver(-1) }));
      continue;
    }
    if (!b.ocurre) continue;
    st.telon = false; st.quien = ['', '']; st.gesto = ['', '']; st.ultimo = '';
    st.fondo = S.de?.[b.id] || S._;
    const primera = b.lineas.find(l => l.dicha);
    out.push({ id: `${b.id}|titulo`, escena: b.id, tipo: 'rotulo', bloque: b, ve: ver(-1) });
    if (primera?.fx === 'telon') out.at(-1).ve = { ...ver(-1), telon: true, lugar: primera.lugar };
    let efectos = [], tiembla = false;
    b.lineas.forEach((l, i) => {
      if (!l.dicha) return;
      if (l.fx === 'telon') { if (!st.telon) { st.quien = ['', '']; st.gesto = ['', '']; st.ultimo = ''; } st.telon = true; st.lugar = l.lugar; }
      else if (l.fx === 'mapa') { st.telon = false; st.fondo = entera && b.id === 'intro' && S.mesa || S.de?.[b.id] || S._; }
      else if (l.fx === 'esclusa') {                       // a quien se llevan, su retrato se va
        const sale = capId === 'motin' ? (h.gana === 'mision' ? h.contra?.despues : h.manda) : h.intruso;
        const lado = st.quien.indexOf(sale);
        if (lado >= 0) st.quien[lado] = '';
      }
      if (S.fx?.[l.fx]) st.fondo = S.fx[l.fx];
      if (l.en && !S.fijas?.includes(b.id) && S.en?.[String(l.en)]) st.fondo = S.en[String(l.en)];
      if (l.fx && !['telon', 'mapa', 'pasa'].includes(l.fx)) efectos.push(EFECTOS[l.fx]);
      if (TIEMBLA.includes(l.fx)) tiembla = true;
      const base = { id: `${b.id}|${i}`, escena: b.id, i, k: l.k, efectos, l };
      if (l.tipo === 'decision') out.push({ ...base, tipo: 'decision', ve: ver(-1) });
      else if (l.tipo === 'efecto') { if (!l.texto) return; out.push({ ...base, tipo: 'rotulo', texto: l.texto, ve: ver(-1) }); }
      else out.push({ ...base, tipo: 'linea', quien: l.quien, texto: l.texto, radio: !!l.radio, cara: l.cara || '', ve: ver(st.telon ? aLaVista(l.quien, l.cara || '') : -1, { tiembla }) });
      efectos = []; tiembla = false;
    });
  }
  out.push({ id: 'fin|', escena: 'fin', tipo: 'fin', ve: { ...ver(-1), telon: false, fondo: foto(S._, entera) } });
  return out;
}

// Una línea que en esta partida no se dice, sola, para leerla y cambiarla igual.
export function suelta(datos, capId, t) {
  const S = SALAS[capId] || SALAS.nave1;
  return { id: `suelta|${t.k}`, escena: 'suelta', tipo: t.obj.elige ? 'muda' : 'linea', suelta: true, k: t.k, quien: t.quien?.[0] === '@' ? '' : t.quien, texto: t.obj[t.campo] || t.obj.titulo || '', efectos: [], radio: !!t.obj.radio,
    ve: { telon: false, lugar: '', caras: ['', ''], habla: -1, fondo: foto(S.de?.[t.escena] || S._, false) } };
}

// Dónde queda quien miraba un paso cuando la partida cambia: la misma línea, aunque se haya corrido;
// si ya no se dice, la que quedó en su lugar.
export function reubicar(nuevos, viejo, viejos) {
  if (!viejo) return 0;
  const igual = p => p.escena === viejo.escena && p.tipo === viejo.tipo && p.k === viejo.k && p.texto === viejo.texto;
  let i = nuevos.findIndex(p => p.id === viejo.id && (!viejo.k || p.k === viejo.k));
  if (i < 0) i = nuevos.findIndex(igual);
  if (i < 0 && viejo.k) i = nuevos.findIndex(p => p.escena === viejo.escena && p.k === viejo.k);
  if (i >= 0) return i;
  // lo último que siga en pie de lo que venía antes
  const de = new Map(nuevos.map((p, n) => [p.id, n]));
  for (let j = viejos.indexOf(viejo); j >= 0; j--) if (de.has(viejos[j].id)) return Math.min(de.get(viejos[j].id) + 1, nuevos.length - 1);
  return 0;
}

// ---------- armar la partida en que se dice una línea ----------

const seDice = (datos, capId, e, k) => {
  const g = guion(datos, capId, e);
  return g.bloques.some(b => b.tipo === 'caida' ? (b.ultima && b.k === k) || b.duelo.some(d => d.k === k) : b.ocurre && b.lineas.some(l => l.dicha && l.k === k));
};

// Busca una partida en que se diga k, lo más parecida que se pueda a la partida e. De a pasos: en
// cada uno prueba cambiar una cosa y se queda con las que más acercan (a cuántas condiciones de la
// línea les falta cumplirse). null si no la encuentra. escena, condiciones y quien son los de la
// línea; respira deja que la página siga andando; tope, cuánto se busca, en milésimas.
export async function armar(datos, capId, e, k, { escena = '', condiciones = [], quien = [] } = {}, respira = () => {}, tope = 5000) {
  const entera = estadoInicial(datos)[capId];
  for (const x of [e, entera]) if (seDice(datos, capId, x, k)) return structuredClone(x);
  const cap = capitulo(datos, capId), gente = Object.keys(datos.elenco);
  const importan = new Set(quien);
  for (const c of condiciones) for (const parte of c.replace(/^!/, '').split(/[:=]/)) if (gente.includes(parte)) importan.add(parte);

  // todo lo que se le puede cambiar a una partida, de a una cosa: primero lo que la línea nombra
  const jugadas = [], mover = (peso, hace) => jugadas.push([peso, hace]);
  const nombra = x => condiciones.some(c => c.includes(x)) ? 0 : 1;
  for (const grupo of ['seis', 'tropa', 'relevos', 'nuevos']) for (const id of Object.keys(entera[grupo] || {})) for (const v of ESTADOS[capId][grupo]) mover(importan.has(id) ? 0 : 1, x => { x[grupo][id] = v; });
  for (const [clave, valores] of Object.entries(AJUSTES[capId] || {})) for (const v of valores) mover(Math.min(nombra(clave), nombra(String(v))), x => { x[clave] = v; });
  for (const [clave, valores] of [['capsulas', [1, 2, 3]], ['deshielo', ['normal', 'corto']], ['perdida', [true, false]], ['senuelo', [true, false]]]) if (clave in entera) for (const v of valores) mover(nombra(clave), x => { x[clave] = v; });
  for (const lugar of ['carro', 'bajan', 'desconfian']) if (lugar in entera) for (const id of gente) mover(importan.has(id) ? 0 : 1, x => {
    const hay = x[lugar] || [];
    x[lugar] = hay.includes(id) ? hay.filter(y => y !== id) : lugar === 'desconfian' ? [...hay, id] : [...hay.slice(1), id];
  });
  if ('por' in entera) for (const cuna of cap.helada?.cunas || []) for (const id of gente) if (id !== cuna) mover(importan.has(id) ? 0 : 1, x => { x.por[cuna] = id; });
  for (const grupo of ['tropa', 'relevos', 'nuevos']) if (Object.keys(entera[grupo] || {}).length > 1) for (const v of ESTADOS[capId][grupo]) mover(1, x => { for (const id of Object.keys(x[grupo])) x[grupo][id] = v; });
  jugadas.sort((a, b) => a[0] - b[0]);

  // quedan solo estos: los demás faltan desde antes, si en este capítulo se puede
  const solos = ids => {
    const x = structuredClone(entera);
    for (const [grupo, falta] of [['seis', ['antes', 'cae']], ['tropa', ['muerta', 'dormida', 'antes']], ['relevos', ['antes', 'dormida', 'muerta']], ['nuevos', ['luego', 'muerta', 'cae']]]) {
      const v = falta.find(f => ESTADOS[capId][grupo]?.includes(f));
      if (v) for (const id of Object.keys(x[grupo] || {})) if (!ids.includes(id)) x[grupo][id] = v;
    }
    return x;
  };
  const cruce = /^cruce-(.+)\+(.+)-(verdad|calla)$/.exec(escena);
  const lejos = x => {
    let b;
    if (cruce) {                                           // dos que se pegan: a bordo, y cada uno de su lado
      const h = hechos(datos, capId, x), dos = [cruce[1], cruce[2]], estan = dos.filter(id => h.aBordo.includes(id));
      const d = 2 * (2 - estan.length) + ((h.respuesta === 'verdad') !== (cruce[3] === 'verdad') ? 1 : 0) + (h.pelean ? 0 : 1)
        + (estan.length === 2 && h.reparto[dos[0]].lado === h.reparto[dos[1]].lado ? 1 : 0);
      return d || (seDice(datos, capId, x, k) ? 0 : .5);
    }
    try { b = (escena && unaEscena(datos, capId, x, escena)) || guion(datos, capId, x).bloques.find(y => y.tipo !== 'caida' && y.lineas.some(l => l.k === k)); } catch { return 99; }
    if (escena.startsWith('cae-')) return seDice(datos, capId, x, k) ? 0 : 1;
    const l = b?.lineas.find(y => y.k === k);
    if (!l) return b?.ocurre ? 6 : 8;
    const n = (b.ocurre ? 0 : 3) + (l.dicha ? 0 : l.faltan || 1);
    return n || (seDice(datos, capId, x, k) ? 0 : .5);
  };

  const limite = Date.now() + tope, vistas = new Set();
  let frente = [e, entera, solos([...importan]), ...[...new Set([...importan, ...Object.keys(entera.seis)])].map(id => solos([id]))].map(x => [lejos(x), x]);
  const lista = frente.find(([d]) => d === 0);
  if (lista) return structuredClone(lista[1]);
  let n = 0;
  for (let paso = 0; paso < 7; paso++) {
    const nuevas = [];
    for (const [, de] of frente) for (const [peso, hace] of jugadas) {
      const x = structuredClone(de);
      hace(x);
      const clave = JSON.stringify(x);
      if (vistas.has(clave)) continue;
      vistas.add(clave);
      const d = lejos(x);
      if (d === 0) return x;
      nuevas.push([d, x, peso]);
      if (++n % 20 === 0) { await respira(); if (Date.now() > limite) return null; }
    }
    // las más cercanas, y de cada distancia las que tocan lo que la línea nombra; y algunas de las
    // que empatan, salteadas, para no quedarse dando vueltas en el mismo lugar
    nuevas.sort((a, b) => a[0] - b[0] || a[2] - b[2]);
    const empatan = nuevas.filter(([d]) => d <= nuevas[0][0] + 1);
    frente = [...new Set([...nuevas.slice(0, 4), ...[1, 2, 3, 4, 5].map(i => empatan[Math.floor(empatan.length * i / 6)])])].filter(Boolean);
    if (!frente.length) return null;
  }
  return null;
}
