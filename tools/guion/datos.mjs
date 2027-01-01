// Arma los datos del visor del guion (docs/guion/) a partir del guion real del juego:
// las escenas de cada capítulo de Cimbel (src/data/nave*.js, cosecha.js, tunel.js, casco.js, helada.js, peso.js y motin.js) y lo que
// se sabe de cada personaje (src/data/elenco.js). Hay que correrlo cada vez que cambia un diálogo:
//   node tools/guion/datos.mjs            escribe docs/guion/datos.js
//   node tools/guion/datos.mjs --mirar    no escribe: falla si el archivo quedó viejo
// Los retratos chicos salen de tools/guion/retratos.py.

import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { nave1 } from '../../src/data/nave1.js';
import { nave2 } from '../../src/data/nave2.js';
import { cosecha } from '../../src/data/cosecha.js';
import { tunel } from '../../src/data/tunel.js';
import { nave3 } from '../../src/data/nave3.js';
import { casco } from '../../src/data/casco.js';
import { helada } from '../../src/data/helada.js';
import { peso } from '../../src/data/peso.js';
import { motin } from '../../src/data/motin.js';
import { CLASSES } from '../../src/data/classes.js';
import { ELENCO } from '../../src/data/elenco.js';

// Quien solo se despierta en el capítulo 2 si falta otro (Amparo, si murió Noemí): quién es, y por
// quién. No duerme en la sala de relevo, y mientras no haga falta sigue en su cuna.
const RELEVO = {};
for (const [de, pods] of Object.entries(nave2.pods_sin || {})) for (const p of pods) if (p.abajo) RELEVO[p.wakes.id] = de;

const SALIDA = fileURLToPath(new URL('../../docs/guion/datos.js', import.meta.url));

// Un texto como está escrito en src/data.
function literal(texto) {
  return `'${texto.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
}

// Los que pueden haber despertado en la sala de relevo.
function despiertos(gente) {
  return gente.filter(u => u.despierto).map(u => ({ id: u.id, protocolo: !!u.protocolo, ...(RELEVO[u.id] ? { sin: RELEVO[u.id] } : {}) }));
}

function capitulo(c) {
  const tripulacion = c.units.filter(u => u.team === 'player').map(u => u.id);
  const nombres = Object.fromEntries(c.units.filter(u => u.team === 'player').map(u => [u.id, u.name]));
  const out = { id: c.id, numero: c.number, titulo: c.title, lugar: c.place, tripulacion, nombres, guion: structuredClone(c.script) };
  if (c.pods) {
    // quién duerme en cada cápsula, en el orden en que se traen a la tarima; y cuántas trae
    // el protocolo
    const lista = pods => pods.map((p, i) => ({ id: p.id, quien: p.wakes.id, rol: p.wakes.rol || p.wakes.name, numero: i + 1 }));
    out.capsulas = lista(c.pods);
    // y las que se traen en su lugar si alguien no llegó vivo; relevo: quien no duerme en esta sala
    out.capsulasSin = Object.fromEntries(Object.entries(c.pods_sin || {}).map(([de, pods]) => [de, lista(pods)]));
    out.relevo = RELEVO;
    out.protocolo = c.thaw?.pods ?? 2;
    // con pocas cápsulas en la tarima sale menos enjambre por los conductos
    if (c.spawn?.calor) out.calor = c.spawn.calor;
    for (const p of [...c.pods, ...Object.values(c.pods_sin || {}).flat()]) out.nombres[p.wakes.id] = p.wakes.name;
    // cuántos duermen en total: los de las cápsulas y los de las cunas frías
    out.dormidos = new Set([...c.pods.map(p => p.wakes.id), ...(c.sleepers || []).map(d => d.id)]).size;
  }
  if (c.thaw) out.deshielo = { normal: c.thaw.turns, corto: c.thaw.corto.turns, merma: c.thaw.corto.merma };
  if (c.kind === 'descanso') {
    // la mesa: los seis de siempre y, aparte, quienes pueden haber despertado en la sala de
    // relevo (protocolo: los que están si no hay partida anterior)
    out.tripulacion = c.crew;
    out.tropa = despiertos(c.units.filter(u => u.team === 'player'));
    out.charlas = c.charlas.map(ch => ({ id: ch.id, entre: ch.entre, titulo: ch.name, efecto: ch.efecto, lineas: ch.lines }));
    out.descanso = { turnos: c.rest.turns, menos: c.rest.menos, min: c.rest.min, tunel: c.rest.tunel };
    out.consola = c.console.quien;                    // quién la maneja: el primero que esté
    out.intruso = { quien: c.intruder.quien, llega: c.intruder.llega };
    out.capitan = c.captain;
    out.tarjeta = c.card;                             // decide: quién puede callarlo
    out.juicio = c.trial;
    out.terminales = c.terminals.map(x => ({ id: x.id, nombre: x.name }));
    out.cajas = Object.fromEntries(Object.entries(c.kinds).map(([k, v]) => [k, { nombre: v.name, texto: v.text, hay: c.crates.filter(x => x.tipo === k).length }]));
    out.despensa = c.pantry;                          // con cuántas cajas de comida se llega, sin partida anterior
    out.compuertas = c.doors.filter(d => d.sector === 'cubierta').length;
  }
  if (c.kind === 'cosecha') {
    const gente = c.units.filter(u => u.team === 'player');
    out.tripulacion = gente.filter(u => !u.despierto).map(u => u.id);
    out.tropa = despiertos(gente);
    out.cosecha = { canteros: c.beds.length, avisa: c.colossus.avisa, sale: c.colossus.sale, turnos: c.colossus.turnos };
  }
  if (c.kind === 'tunel') {
    const gente = c.units.filter(u => u.team === 'player');
    out.tripulacion = gente.filter(u => !u.despierto).map(u => u.id);
    out.tropa = despiertos(gente);
    out.tunel = {
      lugares: c.cart.lugares, casco: c.hull.max, cargas: c.foam.cargas, golpes: c.sala.puerta.hp,
      rescata: c.rescue.por,                          // quién va por refuerzos: el primero que esté vivo
      despierta: c.rescue.despierta,                  // y a quiénes despierta: a todos los que sigan dormidos
      bajas: c.rescue.bajas,                          // desde cuántos muertos ya no le pide autorización al capitán
      aerosol: c.spray.quien,                         // sin operadora ni relevo, quién carga con su mochila
      apertura: { turnos: c.sala.apertura.turnos, pared: c.sala.apertura.pared }      // la cuenta para salir, y la de la segunda puerta
    };
    out.despensa = c.pantry;
  }
  if (c.kind === 'casco') {
    const gente = c.units.filter(u => u.team === 'player');
    out.tripulacion = gente.filter(u => !u.despierto).map(u => u.id);
    out.tropa = despiertos(gente);
    out.casco = {
      grietas: c.breaches.length, tardias: c.breaches.filter(b => b.tras).length,
      contra: c.cable.contra,                         // quién le discute al capitán: el primero que esté
      intruso: nave3.intruder.quien, consola: nave3.console.quien,      // y quién pudo llevarse la tarjeta
      pruebas: nave3.terminals.map(x => x.id),        // los registros, en el orden en que se leen
      respuestas: c.answers, cuerpos: c.bodies.lealtad,
      harto: c.antena.harto                           // con esa lealtad, quien discute se suelta sin esperar respuesta
    };
    out.despensa = c.pantry;
  }
  if (c.kind === 'helada') {
    // Vera va aparte: baja solo si tomó el puesto de Clara
    const gente = c.units.filter(u => u.team === 'player' && !c.voices[u.id]);
    out.tripulacion = gente.filter(u => !u.despierto).map(u => u.id);
    out.tropa = despiertos(gente);
    out.helada = {
      cupo: c.party.cupo, arriba: c.party.arriba, orden: c.party.orden,     // cuántos bajan, quiénes no y a quiénes propone
      cunas: c.berths.map(b => b.id),                 // los tres que hay que despertar, en el orden en que se los encuentra
      tropa: c.spare.quien,                           // y los que todavía durmieran, en las cunas que bajó el riel
      versiones: { capitan: c.relay.capitan, contra: c.relay.contra, duda: c.relay.duda }, mentira: c.lie.lealtad,
      cargas: CLASSES.tecnica.bomba.lleva
    };
    for (const b of c.berths) out.nombres[b.id] = b.name;
    out.suplente = { de: 'clara', quien: 'vera', entra: false };
    out.despensa = c.pantry;
  }
  if (c.kind === 'peso') {
    const gente = c.units.filter(u => u.team === 'player');
    out.tripulacion = gente.filter(u => !u.despierto).map(u => u.id);
    out.tropa = gente.filter(u => u.despierto).map(u => ({ id: u.id, protocolo: true }));
    out.peso = {
      nuevos: helada.berths.map(b => b.id),           // los del capítulo anterior: siempre despiertos, y el sello lo encontraron cortado
      salas: c.rooms.map(r => ({ id: r.id, nombre: r.name, cuesta: r.cuesta, fardo: r.pierde.fardo || '', lealtad: r.pierde.lealtad || 0, cada: !!r.pierde.cada })),
      hacen_falta: c.need, cuenta: c.cuenta, avanza: c.maw.every,
      respuestas: c.answers
    };
    out.despensa = c.pantry;
  }
  if (c.kind === 'motin') {
    const gente = c.units.filter(u => u.team === 'player');
    out.tripulacion = gente.filter(u => !u.despierto).map(u => u.id);
    out.tropa = gente.filter(u => u.despierto).map(u => ({ id: u.id, protocolo: true }));
    out.motin = {
      nuevos: helada.berths.map(b => b.id),           // los del capítulo 7: a esta altura están todos despiertos
      intruso: nave3.intruder.quien, consola: nave3.console.quien,      // quién pudo leer los registros del capitán
      pruebas: nave3.terminals.map(x => x.id),        // y en qué orden se leen
      muchos: c.muchos,                               // desde cuántos muertos la médica ya no quiere seguir
      frente: c.frente,                               // quién va adelante en la pelea
      lealtad: c.antes.lealtad, saco: c.antes.relevos.duarte.por,       // lo que se da por pasado si se empieza por aquí
      cruces: c.cruces, gritos: c.gritos              // lo que se dicen dos al pegarse
    };
    out.despensa = c.pantry;
  }
  // quien habla sin ser una pieza del tablero (Vera): está siempre
  if (c.voices) {
    out.voces = Object.keys(c.voices);
    for (const [id, v] of Object.entries(c.voices)) out.nombres[id] = v.name;
  }
  // quién toma el puesto de quien muere (Vera, el de Clara); entra: en el mismo capítulo, o
  // recién al terminar
  if (c.stand) out.suplente = { de: c.stand.de, quien: c.stand.id, entra: 'x' in c.stand };
  const registro = (c.breaches || []).find(b => b.floor);
  if (registro) out.registro = { avisa: registro.warn, revienta: registro.burst, percibe: registro.sense || '' };
  return out;
}

const capitulos = [capitulo(nave1), capitulo(nave2), capitulo(cosecha), capitulo(tunel), capitulo(nave3), capitulo(casco), capitulo(helada), capitulo(peso), capitulo(motin)];
const nombres = Object.assign({}, ...capitulos.map(c => c.nombres));
const elenco = {};
for (const id of Object.keys(nombres)) {
  const e = ELENCO[id] || {};
  elenco[id] = { nombre: nombres[id], cargo: e.cargo || '', cae: e.cae || '' };
  if (e.duelo) elenco[id].duelo = e.duelo;
  if (e.lealtad) elenco[id].lealtad = e.lealtad;
}
for (const c of capitulos) delete c.nombres;

// Una línea que se escribió una sola vez y se dice en varias escenas (lo que se le cuenta a quien
// despierta, en el capítulo 7) lleva junta: en el simulador, cambiarla en una la cambia en todas.
for (const c of capitulos) {
  const fuente = readFileSync(new URL(`../../src/data/${c.id}.js`, import.meta.url), 'utf8');
  const lineas = Object.values(c.guion).flat().filter(l => l.text);
  const veces = new Map();
  for (const l of lineas) veces.set(l.text, (veces.get(l.text) || 0) + 1);
  for (const l of lineas) if (veces.get(l.text) > 1 && fuente.split(literal(l.text)).length === 2) l.junta = true;
}

const texto = `// Generado por tools/guion/datos.mjs a partir de src/data: no se edita a mano.
export const DATOS = ${JSON.stringify({ campania: nave1.campaign, elenco, capitulos }, null, 1)};
`;

if (process.argv.includes('--mirar')) {
  let actual = '';
  try { actual = readFileSync(SALIDA, 'utf8'); } catch {}
  if (actual !== texto) {
    console.error('docs/guion/datos.js quedó viejo: correr node tools/guion/datos.mjs');
    process.exit(1);
  }
  console.log('docs/guion/datos.js está al día');
} else {
  writeFileSync(SALIDA, texto);
  console.log(`docs/guion/datos.js: ${capitulos.length} capítulos, ${Object.keys(elenco).length} personajes`);
}
