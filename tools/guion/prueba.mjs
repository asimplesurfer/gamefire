// Prueba del visor del guion (docs/guion/): que los datos estén al día con el guion del
// juego, que el visor conozca todas las condiciones que el guion usa y que, en unos casos
// conocidos, diga lo mismo que dice el juego (los mismos que revisa godot/tests/relevo.gd).
//   node tools/guion/prueba.mjs

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { DATOS } from '../../docs/guion/datos.js';
import { EFECTOS, PORTADA, armar, pasos, reubicar, suelta } from '../../docs/guion/escenario.js';
import { cambioDe, camposDe, conCambios, enTexto, leer, lineaNueva, voseo } from '../../docs/guion/cambios.js';
import { leerCambios, preparar } from './aplicar.mjs';
import { ESCENAS, ESTADOS, AJUSTES, estadoInicial, guion, exclusivas, hechos, motivo } from '../../docs/guion/motor.js';

let cuenta = 0, fallas = 0;
function ok(bien, que) {
  cuenta++;
  if (!bien) { fallas++; console.log('  FALLA  ' + que); }
}

// lo que se dice en una escena: "Nombre: texto" (las acotaciones, solo el texto)
function dichos(g, id) {
  const b = g.bloques.find(x => x.tipo === 'escena' && x.id === id);
  if (!b || !b.ocurre) return null;
  return b.lineas.filter(l => l.dicha && l.tipo === 'linea').map(l => (l.quien ? DATOS.elenco[l.quien].nombre + ': ' : '') + l.texto);
}
const dijo = (d, texto) => !!d && d.some(l => l.includes(texto));
const estrella = (g, id, texto) => g.bloques.find(x => x.id === id).lineas.find(l => (l.texto || '').includes(texto))?.estrella;

// --- los datos están al día ---
try {
  execFileSync('node', [fileURLToPath(new URL('./datos.mjs', import.meta.url)), '--mirar'], { stdio: 'pipe' });
  ok(true, '');
} catch { ok(false, 'docs/guion/datos.js quedó viejo: correr node tools/guion/datos.mjs'); }

// --- el visor conoce todo lo que el guion usa ---
for (const cap of DATOS.capitulos) {
  const conocidas = new Set(ESCENAS[cap.id].flatMap(e => e.versiones || [e.id]));
  ok(new Set(ESCENAS[cap.id].map(e => e.id)).size === ESCENAS[cap.id].length, `cada escena de ${cap.id} tiene su nombre`);
  for (const [nombre, lineas] of Object.entries(cap.guion)) {
    ok(conocidas.has(nombre) || (/^cae-(.+)$/.exec(nombre)?.[1] in DATOS.elenco), `el visor muestra la escena ${cap.id}.${nombre}`);
    for (const l of lineas) {
      for (const cond of l.si || []) {
        let texto = '';
        try { texto = motivo(cond, DATOS); } catch (e) { texto = ''; }
        ok(texto !== '', `condición conocida: ${cond}`);
      }
      if (l.fx) ok(l.fx in EFECTOS, `el visor sabe nombrar el efecto ${l.fx}`);
      // '@intruso' es quien se llevó la tarjeta del capitán, sea quien sea; '@rescata', quien
      // va por refuerzos, y '@rocia', quien lleva el señuelo; '@contra', quien le discute al
      // capitán, y '@antena', quien la revisa
      for (const id of l.who ? [].concat(l.who) : []) ok(id === '@intruso' ? !!cap.intruso : ['@rescata', '@rocia'].includes(id) ? !!cap.tunel : id === '@contra' ? !!(cap.casco || cap.sacudida || cap.motin) : ['@manda', '@lector', '@abrio', '@remata'].includes(id) ? !!cap.motin : id === '@antena' ? !!cap.casco : id === '@por' ? !!cap.helada : ['@piloto', '@sostiene', '@sostenido'].includes(id) ? !!cap.sacudida : !!DATOS.elenco[id], `habla alguien que existe: ${id}`);
    }
  }
}

// --- todas las combinaciones se pueden armar sin que nada reviente ---
{
  let armadas = 0;
  const seis = DATOS.capitulos[1].tripulacion;
  for (let m = 0; m < 4 ** seis.length; m += 7) {            // una de cada siete: 586 partidas
    const e = estadoInicial(DATOS);
    seis.forEach((id, k) => { e.nave2.seis[id] = ESTADOS.nave2.seis[Math.floor(m / 4 ** k) % 4]; });
    e.nave2.tropa.dante = ESTADOS.nave2.tropa[m % 3];
    e.nave2.tropa.robles = ESTADOS.nave2.tropa[Math.floor(m / 3) % 3];
    e.nave2.capsulas = 1 + (m % 3);
    e.nave2.deshielo = m % 2 ? 'corto' : 'normal';
    e.nave2.perdida = m % 5 === 0;
    e.nave2.senuelo = m % 4 === 0;
    try { guion(DATOS, 'nave2', e.nave2); armadas++; } catch (err) { ok(false, `partida ${m}: ${err.message}`); break; }
  }
  for (let m = 0; m < 64; m++) {
    const e = estadoInicial(DATOS);
    DATOS.capitulos[0].tripulacion.forEach((id, k) => { if (m >> k & 1) e.nave1.seis[id] = 'cae'; });
    const g = guion(DATOS, 'nave1', e.nave1);
    const b = g.bloques.find(x => x.id === 'racha');
    // nadie le habla a quien ya no está, y si queda alguien, alguien avisa
    ok(m === 63 ? !b.ocurre : b.lineas.every(l => l.dicha || l.motivo.includes('en la sala')) && new Set(b.lineas.filter(l => l.dicha).map(l => l.quien)).size >= Math.min(2, b.version.startsWith('rachaSolo') ? 1 : 2), `capítulo 1, combinación ${m}: la versión ${b.version} se dice entera`);
    armadas++;
  }
  ok(armadas > 600, `se armaron ${armadas} partidas`);
}

// --- capítulo 1: las versiones del aviso ---
{
  const e = estadoInicial(DATOS);
  let g = guion(DATOS, 'nave1', e.nave1);
  ok(g.bloques.find(x => x.id === 'racha').version === 'racha' && dijo(dichos(g, 'racha'), 'Greta: Capitán, la sala está perdiendo presión'), 'con todos, avisa Greta');
  ok(!g.bloques.find(x => x.id === 'racha').lineas.some(l => l.estrella), 'y nada es exclusivo: cada versión dice lo mismo con otras voces');
  e.nave1.seis.greta = 'cae';
  g = guion(DATOS, 'nave1', e.nave1);
  ok(g.bloques.find(x => x.id === 'racha').version === 'rachaSinGreta' && dijo(dichos(g, 'racha'), 'Ibarra: Capitán, la alarma de descompresión.'), 'sin Greta, da la alarma Ibarra');
  ok(g.bloques[1].tipo === 'caida' && g.bloques[1].id === 'greta' && g.bloques[1].ultima.includes('soplete'), 'y antes, lo último que dice Greta');
  // la escena con la que empieza la campaña: hablan los seis, caiga quien caiga después
  for (const id of DATOS.capitulos[0].tripulacion) e.nave1.seis[id] = 'cae';
  g = guion(DATOS, 'nave1', e.nave1);
  ok(g.bloques[0].id === 'intro' && g.bloques[0].ocurre && g.bloques[0].lineas.every(l => l.dicha), 'el capítulo 1 empieza en el puente, con los seis');
  ok(DATOS.capitulos[0].tripulacion.every(id => g.bloques[0].lineas.some(l => l.quien === id)), 'y se presentan todos');
  const abre = dichos(g, 'intro');
  ok(dijo(abre, 'Faltan once semanas para llegar a la colonia.') && dijo(abre, 'la Candelaria, registro 128, día 312') && dijo(abre, 'Ya golpearon la nave cuatro veces') && dijo(abre, 'están entrando.') && dijo(abre, 'Nico toma su espada por primera vez'), 'qué llevan, adónde, quién los sigue y cómo empieza');
  for (const id of DATOS.capitulos[0].tripulacion) e.nave1.seis[id] = 'vivo';
  e.nave1.seis.greta = 'cae';
  e.nave1.seis.greta = 'vivo'; e.nave1.seis.quiroga = 'cae';
  ok(guion(DATOS, 'nave1', e.nave1).bloques.find(x => x.id === 'racha').version === 'rachaSinCapitan', 'sin el capitán, su versión');
  e.nave1.seis.greta = 'cae';
  ok(guion(DATOS, 'nave1', e.nave1).bloques.find(x => x.id === 'racha').version === 'rachaSinLosDos', 'sin los dos, lo dicen otros dos');
  for (const [quedan, version, texto] of [[['greta', 'quiroga'], 'racha', 'Entonces vamos a los anclajes'], [['ibarra', 'nico'], 'rachaSinLosDos', 'Nico: ¡Vamos a los anclajes'], [['quiroga'], 'rachaSoloQuiroga', 'No pienso salir de esta nave'], [['nico'], 'rachaSoloNico', 'los entrenamientos'], [['greta'], 'rachaSolo', 'Greta: Es la alarma'], [['noemi'], 'rachaSolo', 'Noemí: Es la alarma']]) {
    const x = estadoInicial(DATOS);
    for (const id of DATOS.capitulos[0].tripulacion) if (!quedan.includes(id)) x.nave1.seis[id] = 'cae';
    const y = guion(DATOS, 'nave1', x.nave1);
    ok(y.bloques.find(b => b.id === 'racha').version === version && dijo(dichos(y, 'racha'), texto) && !dijo(dichos(y, 'racha'), 'Todos a los anclajes'), `con ${quedan.join(' y ')}: ${version}`);
  }
  {
    const x = estadoInicial(DATOS), ultima = id => guion(DATOS, 'nave1', x.nave1).bloques.find(b => b.tipo === 'caida' && b.id === id).ultima;
    x.nave1.seis.ibarra = x.nave1.seis.greta = 'cae';
    ok(ultima('ibarra').startsWith('Se lo advertí, capitán') && ultima('greta').includes('Denle el soplete a Nico'), 'lo último que dicen es lo de este capítulo');
    x.nave1.seis.quiroga = x.nave1.seis.nico = 'cae';
    ok(ultima('ibarra').includes('no insistí') && ultima('greta').includes('evacuar'), 'y cambia si ya cayó aquel a quien le hablan');
  }
  e.nave1.seis.nico = 'cae';
  const c = guion(DATOS, 'nave1', e.nave1).bloques.find(x => x.tipo === 'caida' && x.id === 'nico');
  ok(c.duelo.length === 0 && c.nota.includes('Dante no le perdona'), 'si cae Nico, Dante duerme y no reacciona, pero queda anotado');
}

// --- capítulo 2, con la tripulación entera ---
{
  const e = estadoInicial(DATOS);
  const g = guion(DATOS, 'nave2', e.nave2);
  const intro = dichos(g, 'intro');
  const decisiones = g.bloques[0].lineas.filter(l => l.tipo === 'decision' && l.dicha).map(l => l.titulo);
  ok(decisiones.length === 1 && decisiones[0] === '¿Cuánto dura el deshielo?', `con la tripulación entera solo se decide el ciclo: ${decisiones}`);
  ok(dijo(intro, 'Noemí: Entramos seis y salimos seis.') && !dijo(intro, 'La situación es desesperada') && !dijo(intro, 'El protocolo se cumple'), 'sin bajas, del protocolo no se habla');
  ok(dijo(intro, 'Quiroga: Greta, inicie el relevo. Cápsulas uno y dos: la operadora de radio y el infante.') && dijo(intro, 'Greta: Iniciado. Ocho minutos de deshielo.'), 'el relevo se inicia con dos cápsulas y ocho minutos');
  ok(dijo(intro, 'El ciclo completo. Si despiertan, que despierten enteros.') && dijo(intro, 'Quiroga: A la operadora la elige el protocolo, no yo. Se despierta de a dos: quien cubre y quien pelea.') && dijo(intro, 'Ibarra: ¿Solo dos?') && dijo(intro, 'Quiroga: En esta nave ya hay quien manda. El teniente espera.') && dijo(intro, 'Ibarra: A la orden.'), 'el ciclo completo, e Ibarra pregunta por el teniente');
  ok(dijo(dichos(g, 'registro'), 'Greta: Cuatro minutos, no más.') && dichos(g, 'ruido') === null, 'del registro avisa Greta');
  ok(dichos(g, 'capsulas') === null && dijo(dichos(g, 'despertar'), 'Clara: Clara, operadora de radio.') && dijo(dichos(g, 'despertar'), 'Nico: Aquí, Dante. Estoy entero.') && !dijo(dichos(g, 'despertar'), 'Robles'), 'despiertan Clara y Dante; Robles sigue en su cuna');
  const fin = dichos(g, 'final');
  ok(dijo(fin, 'Greta: Las cápsulas ya están frías') && dijo(fin, 'Quiroga: La bodega. Carga para la colonia.') && dijo(fin, 'Clara: Las radios no dejan de responder solas, capitán.') && !dijo(fin, 'hermano'), 'al final Greta pregunta por el piso, y Clara por la radio');
  // las estrellas: lo de Greta y lo de Ibarra
  ok(estrella(g, 'registro', 'está vibrando') && estrella(g, 'registro', 'Cuatro minutos') && estrella(g, 'final', 'rascando el piso'), 'lo que nota Greta lleva estrella');
  ok(estrella(g, 'intro', 'Pidamos ayuda') && estrella(g, 'intro', '¿Solo dos?') && estrella(g, 'intro', 'Me gustaría verlas'), 'los comentarios de Ibarra llevan estrella');
  ok(!estrella(g, 'intro', 'Once semanas. La orden no cambió') && !estrella(g, 'intro', '¿cuánto falta para la colonia?') && !estrella(g, 'intro', 'Una cosa más, antes de entrar') && !estrella(g, 'final', 'La bodega. Carga'), 'lo que otro diría en su lugar, no');
  ok(!estrella(g, 'intro', 'Las soldaduras son feas'), 'ni el parte del casco: sin Greta lo da Nico');
  ok(!estrella(g, 'intro', 'Movimiento en los conductos') && !estrella(g, 'intro', 'Suena la alarma'), 'ni lo que dice cualquiera, ni las acotaciones');
  const n = exclusivas(g);
  ok(n.ibarra >= 3 && n.greta >= 4 && n.clara === 4 && !n.robles, `cuántas tiene cada uno: ${JSON.stringify(n)}`);
}

// --- capítulo 2, sin Greta ni Noemí, una sola cápsula (como _sin_greta en relevo.gd) ---
{
  const e = estadoInicial(DATOS);
  e.nave2.seis.greta = 'antes'; e.nave2.seis.noemi = 'antes'; e.nave2.capsulas = 1;
  const g = guion(DATOS, 'nave2', e.nave2);
  const intro = dichos(g, 'intro');
  const decisiones = g.bloques[0].lineas.filter(l => l.tipo === 'decision' && l.dicha).map(l => l.titulo);
  ok(decisiones.join(' · ') === '¿Cuántas cápsulas se despiertan? · ¿Cuánto dura el deshielo?', `con dos bajas se deciden las dos cosas: ${decisiones}`);
  ok(dijo(intro, 'Entramos seis. Salimos cuatro. Noemí y Greta se quedaron ahí adentro.'), `el recuento nombra a las dos: ${intro[1]}`);
  ok(dijo(intro, 'La situación es desesperada.') && dijo(intro, 'Sin médica, nadie puede sostener una cápsula que se rompe.') && !dijo(intro, 'Noemí:'), 'la situación es desesperada, y lo del ciclo lo plantea otro');
  ok(!dijo(intro, 'cambia el orden') && dijo(intro, 'Ibarra: La operadora de radio. Tal vez ella sí consiga que alguien nos escuche.') && !dijo(intro, '¿Solo dos?'), 'la que se despierta es la operadora');
  ok(g.bloques[0].lineas.filter(l => l.tipo === 'decision' && l.dicha && l.clave === 'capsulas').map(l => l.opciones[0].name).join() === 'Una sola: Clara', 'y la pregunta ofrece primero a Clara');
  ok(dijo(intro, 'Quiroga: Una sola: la operadora de radio. Los demás siguen en sus cunas.') && dijo(intro, 'Nico: ¿Mi hermano se queda dormido?') && dijo(intro, 'Cápsula uno: la operadora de radio.'), `una sola cápsula, la de Clara: ${intro}`);
  ok(dijo(intro, 'Nico: El casco está cerrado, creo.') && dijo(intro, 'autorizo la adrenalina') && dijo(intro, 'Quiroga: Inicien el relevo.'), 'Nico lleva el soplete y se autoriza la adrenalina');
  ok(dichos(g, 'registro') === null && dijo(dichos(g, 'ruido'), '¿Oyeron eso? Un golpe sordo. Vino de abajo.'), 'sin Greta se oye un ruido y nada más');
  const fin = dichos(g, 'final');
  ok(!dijo(fin, 'rascando el piso') && !dijo(fin, 'La bodega') && !dijo(fin, 'murió en esta sala'), `al final nadie pregunta por el piso, ni Nico da por muerto a Dante: ${fin}`);
  const hch = hechos(DATOS, 'nave2', e.nave2);
  ok(hch.enTarima.join() === 'clara' && hch.dormidos.join() === 'amparo,dante' && hch.menosEnjambre, `en la tarima, Clara; a Amparo no la suben, y Dante y Robles siguen dormidos: ${hch.enTarima} · ${hch.dormidos}`);
  const desp = dichos(g, 'despertar');
  ok(dijo(desp, 'Clara: Clara, operadora de radio.') && dijo(desp, 'Y ya no hay médica a bordo. Va a hacer falta quien cubra.') && !dijo(desp, 'Dante') && !dijo(desp, 'Teniente Robles'), `despierta Clara, y nadie más: ${desp}`);
}

// --- capítulo 2, sin médica: con Clara despierta Amparo, que se hace cargo del botiquín (como godot/tests/botiquin.gd) ---
{
  const e = estadoInicial(DATOS);
  e.nave2.seis.noemi = 'antes';
  const g = guion(DATOS, 'nave2', e.nave2);
  const hch = hechos(DATOS, 'nave2', e.nave2);
  const intro = dichos(g, 'intro');
  ok(!hch.seDecide && hch.orden.join() === 'clara,amparo,dante' && hch.enTarima.join() === 'clara,amparo' && hch.dormidos.join() === 'dante' && !hch.menosEnjambre,
    `el protocolo trae a Clara y a Amparo: ${hch.enTarima} · ${hch.dormidos}`);
  ok(dijo(intro, 'Greta, inicie el relevo. Cápsulas uno y dos: la operadora de radio y la técnica de carga.') && !g.bloques[0].lineas.some(l => l.tipo === 'decision' && l.dicha && l.clave === 'capsulas'), 'con una sola baja no se pregunta cuántas');
  ok(dijo(intro, 'Amparo. Técnica de carga. Curso de primeros auxilios.') && dijo(intro, 'Quiroga: No figura porque la saqué yo.') && dijo(intro, '¿Hay alguien más fuera de la lista?') && dijo(intro, 'Quiroga: No.') && dijo(intro, 'autorizo la adrenalina'), 'el cuaderno de Noemí nombra a una más, y el capitán dice que no hay otra');
  const desp = dichos(g, 'despertar');
  ok(dijo(desp, 'Clara: Clara, operadora de radio.') && dijo(desp, 'Amparo: Yo hice un curso de primeros auxilios.') && dijo(desp, 'Quiroga: La refrigeración de la carga. Sigue encendida.') && dijo(desp, 'Quiroga: Este es el botiquín de Noemí, la médica.') && !dijo(desp, 'Y ya no hay médica a bordo.') && !dijo(desp, 'Dante:') && !dijo(desp, 'Teniente Robles'), `despiertan Clara y Amparo; Dante y Robles siguen en sus cunas: ${desp}`);
  {
    // y con las tres, Dante
    const e2 = estadoInicial(DATOS);
    e2.nave2.seis.noemi = 'antes'; e2.nave2.seis.maidana = 'antes'; e2.nave2.capsulas = 3;
    const g2 = guion(DATOS, 'nave2', e2.nave2), h2 = hechos(DATOS, 'nave2', e2.nave2);
    ok(h2.enTarima.join() === 'clara,amparo,dante' && dijo(dichos(g2, 'intro'), 'Quiroga: Tres. Que traigan también la cápsula del infante.') && dijo(dichos(g2, 'intro'), 'Cápsulas uno, dos y tres.') && dijo(dichos(g2, 'despertar'), 'Dante: ¿Dónde está Nico?'), 'con tres, también Dante');
    // con Noemí viva, ni se la nombra
    ok(DATOS.capitulos.filter(c => ['nave2', 'cosecha', 'tunel', 'nave3', 'casco'].includes(c.id)).every(c => !guion(DATOS, c.id, estadoInicial(DATOS)[c.id]).bloques.some(b => b.ocurre && b.lineas?.some(l => l.dicha && (l.quien === 'amparo' || (l.texto || '').includes('Amparo'))))), 'con Noemí viva, a Amparo no la nombra nadie hasta el capítulo 7');
    // el capítulo 4: ya no duerme en la sala de relevo, así que nadie la va a buscar
    const e4 = estadoInicial(DATOS).tunel;
    e4.seis.noemi = 'antes';
    let g4 = guion(DATOS, 'tunel', e4);
    ok(g4.hechos.aBordo.includes('amparo') && dijo(dichos(g4, 'sala'), 'Amparo: Respira. ¿Lo ven?') && !dijo(dichos(g4, 'sala'), ': Pero respira.'), 'en la garganta, la que ve que respira es Amparo');
    e4.tropa.amparo = 'dormida';
    g4 = guion(DATOS, 'tunel', e4);
    ok(!g4.hechos.aBordo.includes('amparo') && !g4.hechos.despiertan.includes('amparo') && !g4.hechos.duermen.includes('amparo') && !dijo(dichos(g4, 'sala'), 'Amparo:'), 'y si no la subieron, sigue en su cuna: Ibarra no la encuentra');
  }
  // la única cápsula, rota: se nombra a la operadora
  const e3 = estadoInicial(DATOS);
  e3.nave2.seis.noemi = 'antes'; e3.nave2.seis.maidana = 'antes'; e3.nave2.capsulas = 1; e3.nave2.tropa.clara = 'rota';
  const rotas = dichos(guion(DATOS, 'nave2', e3.nave2), 'capsulas');
  ok(dijo(rotas, 'La cápsula está rota. La operadora de radio no sobrevivió al corte del ciclo.') && !dijo(rotas, 'El teniente'), `si se rompe la única cápsula, es la de Clara: ${rotas}`);
}

// --- capítulo 2, tres cápsulas y el ciclo cortado (como _decisiones en relevo.gd) ---
{
  const e = estadoInicial(DATOS);
  e.nave2.seis.ibarra = 'antes'; e.nave2.seis.maidana = 'antes'; e.nave2.capsulas = 3; e.nave2.deshielo = 'corto'; e.nave2.senuelo = true;
  const g = guion(DATOS, 'nave2', e.nave2);
  const intro = dichos(g, 'intro');
  ok(dijo(intro, 'Quiroga: Tres. Que traigan también la cápsula del teniente.') && dijo(intro, 'Que se corte el ciclo.') && dijo(intro, 'Noemí: Queda anotado que lo advertí.'), 'tres cápsulas y el ciclo cortado');
  ok(dijo(intro, 'Greta, inicie el relevo. Cápsulas uno, dos y tres.') && dijo(intro, 'Iniciado. Cinco minutos de deshielo.') && !dijo(intro, '¿Solo dos?'), 'el relevo se inicia con lo decidido');
  ok(dichos(g, 'registro') === null && dichos(g, 'ruido') === null, 'con el ciclo cortado nadie avisa del registro');
  const d = dichos(g, 'despertar');
  ok(dijo(d, 'Clara: Clara, operadora de radio.') && dijo(d, 'Robles: Teniente Robles.') && dijo(d, 'Me pesan los brazos.') && dijo(d, 'Noemí: Menos de lo que debía. Lo que le falta ya no vuelve.'), 'despierta Clara, y el ciclo cortado se nota');
  const fin = dichos(g, 'final');
  ok(dijo(fin, 'Clara: Rocié a uno de los nuestros') && dijo(fin, 'Clara: Las radios no dejan de responder solas, capitán.'), 'al final Clara pregunta por el aerosol y por la radio');
  ok(estrella(g, 'final', 'Rocié a uno de los nuestros') && estrella(g, 'despertar', 'Clara, operadora de radio'), 'lo de Clara es exclusivo');
}

// --- los hermanos ---
{
  const e = estadoInicial(DATOS);
  e.nave2.tropa.dante = 'rota';
  let g = guion(DATOS, 'nave2', e.nave2);
  let c = g.bloques.find(x => x.tipo === 'caida' && x.id === 'dante');
  ok(c.como === 'capsula' && c.ultima === '' && c.duelo.length === 2 && c.duelo[0].texto.includes('Ni siquiera llegó a abrir los ojos') && c.duelo[1].texto.includes('Usted ordenó despertarlo'), 'si se rompe la cápsula de Dante, Nico reacciona y se lo reprocha al capitán');
  ok(dijo(dichos(g, 'final'), 'Nico: Mi hermano se embarcó para no dejarme solo.') && dijo(dichos(g, 'final'), 'Quiroga: La orden fue mía.') && c.nota.includes('Nico no le perdona'), 'y al final pide cuentas');
  e.nave2.tropa.dante = 'despierta'; e.nave2.seis.nico = 'final';
  g = guion(DATOS, 'nave2', e.nave2);
  c = g.bloques.find(x => x.tipo === 'caida' && x.id === 'nico');
  ok(c.ultima.includes('no me escondí') && c.duelo[0]?.quien === 'dante' && c.duelo[0].texto === 'Lo sé, Nico. Lo sé.' && c.duelo.length === 2, 'si Nico cae después del deshielo, Dante reacciona');
  ok(dijo(dichos(g, 'despertar'), 'Nico: Aquí, Dante. Estoy entero.') && dijo(dichos(g, 'final'), 'Dante: Mi hermano entró a pelear con una espada y una orden.') && dijo(dichos(g, 'final'), 'Quiroga: Yo.'), 'y Dante pide cuentas');
  e.nave2.seis.nico = 'vivo'; e.nave2.tropa.dante = 'rota'; e.nave2.tropa.clara = 'rota';
  g = guion(DATOS, 'nave2', e.nave2);
  ok(dijo(dichos(g, 'capsulas'), 'Las dos cápsulas están rotas.') && dijo(dichos(g, 'capsulas'), 'En las cunas frías todavía hay un dormido.') && dichos(g, 'despertar') === null && dichos(g, 'final') === null, 'con las dos rotas, la sala se pierde');
}

// --- el capítulo 3: los mismos casos que revisa godot/tests/huerta.gd ---
{
  const e = estadoInicial(DATOS).cosecha;
  Object.assign(e, { comida: 2, rama: 'medicina' });
  e.tropa.dante = 'adentro';
  let g = guion(DATOS, 'cosecha', e);
  let intro = dichos(g, 'intro');
  ok(dijo(intro, 'Ibarra: Capitán, repasé el registro de alarmas.') && dijo(intro, 'El capitán mira la pantalla apagada de la radio. No contesta.') && dijo(intro, 'Vera: Puente, habla Vera, de agricultura.') && dijo(intro, 'Nico: ¿Vera está despierta?'), 'Ibarra pregunta, el capitán no contesta y los corta Vera');
  ok(dijo(dichos(g, 'temblor'), 'El piso tiembla.') && dijo(dichos(g, 'temblor'), 'Greta: Eso no viene de adentro.') && dijo(dichos(g, 'coloso'), 'Quiroga: Eso no se pelea. Despejen el centro.') && dijo(dichos(g, 'caida'), 'Greta: La sala pierde aire.'), 'tiembla, se abre el casco y cae el árbol');
  const c = g.bloques.findIndex(b => b.tipo === 'caida' && b.id === 'dante');
  ok(c > g.bloques.findIndex(b => b.id === 'caida') && c < g.bloques.findIndex(b => b.id === 'final') && g.bloques[c].ultima.includes('mi hermano') && g.bloques[c].duelo[0]?.quien === 'nico', 'Dante queda adentro, y Nico reacciona antes de la última escena');
  let fin = dichos(g, 'final');
  ok(dijo(fin, 'Noemí: Faltan los que quedaron adentro.') && dijo(fin, 'Vera: Dos cajas. No alcanza para todos los días.') && dijo(fin, 'Ibarra: Debajo de esto está la bodega.') && dijo(fin, 'Vera: Medicina, entonces.') && !dijo(fin, 'Fruta, entonces') && dijo(fin, 'Ibarra: Capitán. Sigo esperando la respuesta.'), `la cuenta, la bodega y la rama: ${fin}`);
  ok(![...intro, ...fin].some(l => l.includes('{')), 'sin datos sin completar');
  ok(!g.bloques.some(b => b.tipo === 'escena' && b.lineas.some(l => l.quien === 'vera' && l.estrella)), 'lo de Vera no lleva estrella: no puede faltar');
  ok(estrella(g, 'intro', 'Ya está anotado. Le estoy preguntando por qué.') && !estrella(g, 'intro', 'Capitán, repasé el registro de alarmas'), 'la pregunta de Ibarra es suya; la cuenta de las alarmas la sigue otro');
  // sin el capitán ni Greta
  const e2 = estadoInicial(DATOS).cosecha;
  e2.seis.quiroga = 'antes'; e2.seis.greta = 'antes'; e2.comida = 0; e2.temprano = true;
  g = guion(DATOS, 'cosecha', e2);
  intro = dichos(g, 'intro');
  ok(dijo(intro, 'Ibarra: Al margen de cada una de esas cuatro, el capitán escribió la misma palabra. «Previsto».') && dijo(intro, 'Vera: Tomen una bengala cada uno y enciéndanlo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.') && !dijo(intro, 'Quiroga:'), 'sin el capitán, queda lo que escribió al margen');
  ok(g.bloques.find(b => b.id === 'temblor').version === 'temblorTemprano' && dijo(dichos(g, 'caida'), 'Vera: La sala pierde aire.') && dijo(dichos(g, 'final'), 'Vera: No salió ni una caja.'), 'el temblor adelantado, y ni una caja');
  // nadie llega a la antesala
  const e3 = estadoInicial(DATOS).cosecha;
  for (const id of Object.keys(e3.seis)) e3.seis[id] = 'adentro';
  for (const id of Object.keys(e3.tropa)) if (e3.tropa[id] === 'despierta') e3.tropa[id] = 'asedio';
  g = guion(DATOS, 'cosecha', e3);
  ok(dichos(g, 'caida') !== null && dichos(g, 'final') === null, 'si nadie llega a la antesala, no hay escena final');
  let armadas = 0;
  const A = AJUSTES.cosecha, seis = Object.keys(e3.seis), tropa = Object.keys(e3.tropa);
  for (let m = 0; m < 4 ** 6 * 125; m += 331) {
    const x = estadoInicial(DATOS).cosecha;
    seis.forEach((id, k) => { x.seis[id] = ESTADOS.cosecha.seis[Math.floor(m / 4 ** k) % 4]; });
    tropa.forEach((id, k) => { x.tropa[id] = ESTADOS.cosecha.tropa[Math.floor(m / (4 ** 6 * 5 ** k)) % 5]; });
    Object.keys(A).forEach((k, i) => { x[k] = A[k][(m + i * 5) % A[k].length]; });
    try {
      const gx = guion(DATOS, 'cosecha', x);
      exclusivas(gx);
      if (gx.bloques.some(b => b.tipo === 'escena' && b.ocurre && b.lineas.some(l => l.dicha && (l.texto || '').includes('{')))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.message}`); break; }
  }
  ok(armadas > 1500, `se arman ${armadas} partidas del capítulo 3 sin que nada reviente`);
}

// --- el capítulo 4: los mismos casos que revisa godot/tests/garganta.gd ---
{
  const nuevo = () => estadoInicial(DATOS).tunel;
  const de = e => guion(DATOS, 'tunel', e);
  let e = nuevo();
  let g = de(e);
  let h = g.hechos;
  ok(h.fijo === 'clara' && h.rescata === 'ibarra' && String(h.despiertan) === 'robles' && String(h.suben) === 'clara,greta,maidana,quiroga' && String(h.reserva) === 'ibarra,noemi,nico,dante', `sin partida anterior: va Clara, Ibarra sale por refuerzos y va a despertar a Robles. ${h.suben} / ${h.reserva}`);
  let intro = dichos(g, 'intro');
  ok(dijo(intro, 'Vera: ¿Hasta dónde baja?') && dijo(intro, 'Greta: Las puedo soldar a la carrera, si alguien me lleva cerca.') && dijo(intro, 'Con seis grietas abiertas a la vez nos partimos en dos.') && dijo(intro, 'Vera: El carro de la cosecha entra en ese túnel.') && dijo(intro, 'Hay cuatro cargas, y son las últimas.'), 'al borde del hoyo');
  ok(dijo(intro, 'Quiroga: Clara va en el carro. Y tres más.') && dijo(intro, 'Ibarra: Yo no subo.') && dijo(intro, 'Ibarra: Se lo digo cuando la encuentre.') && !dijo(intro, 'Maidana: Yo no subo.'), 'quién va, y quién no');
  const sube = g.bloques[0].lineas.find(l => l.tipo === 'decision' && l.clave === 'carro');
  ok(sube.dicha && sube.varios && sube.opciones.length === 6 && sube.nota.startsWith('Clara va siempre.') && String(sube.elegida) === 'greta,maidana,quiroga', `se elige a tres entre seis: ${sube.opciones.map(o => o.v)}`);
  ok(dijo(dichos(g, 'radio'), 'Ibarra: Carro, aquí Ibarra.') && dijo(dichos(g, 'radio'), 'Ibarra: Pero con los que somos no alcanza. Capitán, Robles sigue dormido en la sala de relevo.') && dijo(dichos(g, 'radio'), 'Quiroga: Concedida.') && !dijo(dichos(g, 'radio'), '¿Con qué autorización?') && dijo(dichos(g, 'radio'), 'Maidana: Refuerzos. Solo falta la mitad del túnel.'), `a mitad del túnel avisa por radio: ${dichos(g, 'radio')}`);
  let sala = dichos(g, 'sala');
  ok(dijo(sala, 'Ibarra: Dije que venía con gente.') && dijo(sala, 'Robles: Teniente Robles. Salí del hielo hace media hora.') && dijo(sala, 'Clara: Un golpe de verdad se lo puede dar él solo.') && dijo(sala, 'Ibarra: El panel pide una tarjeta. Una sola. No acepta la mía.') && dijo(sala, 'Quiroga: No. Pide la mía.') && dijo(sala, 'Una pared de espuma también lo frena.'), 'llegan los refuerzos, y la puerta pide una sola tarjeta');
  let fin = dichos(g, 'final');
  ok(dijo(fin, 'Greta: Y ni una grieta abierta.') && dijo(fin, 'Quiroga: Teniente. Lamento haberlo despertado para esto.') && dijo(fin, 'Ibarra: Hizo bien en autorizarlo.') && !dijo(fin, 'Nadie autorizó') && dijo(fin, 'Ibarra: Capitán. ¿Qué llevamos en la bodega?') && dijo(fin, 'Quiroga: Suministros para una colonia.'), 'y la pregunta por la bodega');
  ok(dichos(g, 'lejos') === null && dichos(g, 'puerta') === null && dichos(g, 'proyector') === null && dichos(g, 'aerosol') === null && dichos(g, 'aerosol_tunel') === null && dichos(g, 'retirada') === null, 'lo demás no ocurre');
  ok(estrella(g, 'final', 'Entonces no le molestará que los veamos.') && !estrella(g, 'intro', 'Las puedo soldar a la carrera') && !estrella(g, 'intro', 'Dos cubiertas. Después dobla') && !estrella(g, 'sala', 'Dije que venía con gente'), 'la respuesta de Ibarra es suya; lo de Greta lo toma Nico, y el recorrido lo cuenta otro si falta Ibarra');
  // con una sala perdida, dos bajas o las dos cosas, Ibarra no pide permiso: lo despierta por su cuenta
  for (const [popa, bajas, razon] of [[true, [], 'la sala trasera.'], [false, ['noemi', 'greta'], 'a demasiada gente.'], [true, ['noemi', 'greta'], 'la sala trasera y a demasiada gente.']]) {
    const x = nuevo();
    x.popa = popa;
    for (const id of bajas) x.seis[id] = 'antes';
    const gx = de(x), radio = dichos(gx, 'radio'), f = dichos(gx, 'final');
    ok(!gx.hechos.permiso && String(gx.hechos.despiertan) === 'robles' && dijo(radio, 'Ibarra: Y no alcanza. Antes paso por la sala de relevo y despierto a Robles.') && dijo(radio, 'Quiroga: ¿Con qué autorización?') && dijo(radio, `Ibarra: Con la mía. Con la suya ya perdimos ${razon}`) && !dijo(radio, 'Concedida') && radio.filter(l => l.includes('Con la mía')).length === 1 && estrella(gx, 'radio', '¿Con qué autorización?'), `sin prestigio lo decide Ibarra: ${radio}`);
    ok(dijo(f, 'Quiroga: Teniente. Nadie autorizó que lo despertaran.') && dijo(f, 'Ibarra: Hacía falta. Ya lo vio.') && !dijo(f, 'Hizo bien'), 'y el capitán se lo reprocha al final');
  }
  {
    const x = nuevo();
    x.seis.quiroga = 'antes';
    const radio = dichos(de(x), 'radio');
    ok(dijo(radio, 'despierto a Robles') && !dijo(radio, 'autorización') && !dijo(radio, 'Con la mía'), 'sin capitán nadie pide ni reclama nada');
    const una = nuevo();
    una.seis.noemi = 'antes';
    ok(de(una).hechos.permiso && dijo(dichos(de(una), 'radio'), 'Quiroga: Concedida.'), 'con una sola baja todavía se lo pide');
  }
  // en el carro, quien elija el jugador: los demás hablan por radio o no hablan
  e.carro = ['quiroga', 'noemi', 'dante'];
  g = de(e);
  ok(String(g.hechos.suben) === 'clara,quiroga,noemi,dante' && dijo(dichos(g, 'radio'), 'Dante: Refuerzos.') && !dichos(g, 'intro').at(-1).startsWith('Maidana') && dichos(g, 'intro').at(-1) === 'Quiroga: Y que nadie se baje. Quien se baje, se queda.', `después de elegir solo hablan los del carro: ${dichos(g, 'intro').slice(-2)}`);
  // nadie que duerma aparece solo: sin Ibarra ni Maidana, Robles sigue dormido
  e = nuevo();
  e.seis.ibarra = 'antes';
  g = de(e);
  ok(g.hechos.rescata === 'maidana' && dijo(dichos(g, 'intro'), 'Maidana: Yo no subo.') && dijo(dichos(g, 'radio'), 'Maidana: Gracias, capitán. Paso a buscarlo y bajamos.') && dijo(dichos(g, 'sala'), 'Robles: Teniente Robles.'), 'sin Ibarra va Maidana, y es quien despierta a Robles');
  e.seis.maidana = 'antes';
  g = de(e);
  ok(g.hechos.rescata === '' && dichos(g, 'radio') === null && !dijo(dichos(g, 'sala'), 'Robles:') && dichos(g, 'sala').includes('Por la compuerta de servicio, de a uno, llegan los que habían quedado arriba.'), 'sin ninguno de los dos nadie despierta a Robles, y no aparece');
  // Robles ya despierto o muerto: se despierta a Dante si sigue dormido; si no, a nadie
  e = nuevo();
  e.tropa.robles = 'despierta';
  ok(de(e).hechos.despiertan.length === 0 && !dijo(dichos(de(e), 'radio'), 'sala de relevo'), 'si no queda a quién despertar, solo trae a los que quedaron');
  e.tropa.robles = 'muerta'; e.tropa.dante = 'dormida'; e.carro = ['greta', 'nico', 'quiroga'];
  g = de(e);
  ok(String(g.hechos.despiertan) === 'dante' && dijo(dichos(g, 'radio'), 'Nico: ¿A Dante?') && dijo(dichos(g, 'sala'), 'Nico: Dante…'), 'o a Dante, y Nico lo oye por la radio');
  // si duermen los dos, los despierta a los dos
  e.tropa.robles = 'dormida';
  g = de(e);
  ok(String(g.hechos.despiertan) === 'robles,dante' && dijo(dichos(g, 'radio'), 'Robles y Dante siguen dormidos en la sala de relevo.') && dijo(dichos(g, 'radio'), 'Quiroga: Concedida. Que no quede nadie en esa sala.') && dijo(dichos(g, 'radio'), 'Ibarra: Gracias, capitán. Paso a buscarlos y bajamos.') && dijo(dichos(g, 'sala'), 'Robles: Teniente Robles.') && dijo(dichos(g, 'sala'), 'Dante: Infante Dante.'), `o a los dos: ${dichos(g, 'radio')}`);
  // Clara: murió antes, cae en el túnel, cae en la sala
  e = nuevo();
  e.tropa.clara = 'muerta';
  g = de(e);
  ok(g.hechos.fijo === 'vera' && dijo(dichos(g, 'intro'), 'Vera: En el estuche de Clara había espuma de sellado.') && dijo(dichos(g, 'intro'), 'Quiroga: Vera va en el carro.') && dichos(g, 'proyector') === null, 'si Clara murió antes, en el carro va Vera');
  e.relevos.vera = 'tunel';
  g = de(e);
  ok(dijo(dichos(g, 'aerosol_tunel'), 'Greta: El señuelo y la espuma los llevo yo.') && dijo(dichos(g, 'sala'), 'Greta: Un golpe de verdad') && !dijo(dichos(g, 'final'), 'Vera:'), 'y si cae ella, otro carga con la mochila');
  e = nuevo();
  e.tropa.clara = 'tunel';
  g = de(e);
  let orden = g.bloques.map(b => b.id);
  ok(dijo(dichos(g, 'proyector'), 'Vera: Su proyector quedó en el carro') && orden.indexOf('proyector') === orden.indexOf('sala') - 1 && dijo(dichos(g, 'sala'), 'Vera: Un golpe de verdad') && dichos(g, 'aerosol_tunel') === null, 'si Clara cae en el túnel, Vera la reemplaza al llegar a la sala');
  e.tropa.clara = 'sala';
  g = de(e);
  orden = g.bloques.map(b => b.id);
  ok(dijo(dichos(g, 'proyector'), 'Vera:') && orden.indexOf('proyector') === orden.indexOf('clara') + 1 && orden.indexOf('clara') > orden.indexOf('puerta') && dijo(dichos(g, 'sala'), 'Clara: Un golpe de verdad'), 'y si cae en la sala, enseguida');
  e.relevos.vera = 'sala';
  g = de(e);
  ok(g.bloques.filter(b => b.tipo === 'caida').map(b => b.id).join() === 'clara,vera' && dijo(dichos(g, 'aerosol'), 'Noemí: El señuelo y la espuma los llevo yo.'), 'si caen las dos, otro carga con la mochila');
  // dormida no es muerta: sin operadora ni relevo, alguien carga con la mochila desde el principio
  e = nuevo();
  e.tropa.clara = 'dormida';
  g = de(e);
  ok(g.hechos.fijo === 'noemi' && !g.hechos.oficio && dijo(dichos(g, 'intro'), 'Noemí: En la mochila de la operadora quedaron el señuelo y la espuma de sellado.') && g.hechos.suplente === null, 'con Clara dormida, la mochila la lleva Noemí');
  // cómo termina
  e = nuevo();
  Object.assign(e, { fin: 'bodega', grietas: 4, lejos: true, espuma: 0 });
  g = de(e);
  ok(dichos(g, 'final') === null && !dijo(dichos(g, 'retirada'), 'La puerta de la bodega cede.') && dijo(dichos(g, 'vencida'), 'está trabado') && dijo(dichos(g, 'retirada'), 'Quiroga: La orden fue mía.') && dijo(dichos(g, 'retirada'), '¿Desde cuándo?') && dichos(g, 'puerta') !== null && dichos(g, 'lejos') !== null && !dijo(dichos(g, 'sala'), 'Una pared de espuma'), 'si cede la bodega, la antesala se abre al vacío');
  // salen todos: nadie pregunta por la tarjeta, y el capitán miente igual
  ok(g.hechos.pudo && dichos(g, 'tarjeta') === null && dichos(g, 'adentro') === null && dijo(dichos(g, 'retirada'), '¿No había manera de pararla?') && dichos(g, 'retirada').includes('Quiroga: No.') && dijo(dichos(g, 'retirada'), 'Se lleva las columnas, el carro, la cubierta y al perforador.'), `si salen todos, el capitán dice que no se podía: ${dichos(g, 'retirada')}`);
  // quedan dos adentro
  e.seis.noemi = 'adentro'; e.seis.maidana = 'adentro';
  g = de(e);
  const apertura = g.bloques.find(b => b.id === 'tarjeta').lineas.find(l => l.clave === 'apertura');
  ok(apertura.dicha && apertura.elegida === 'dejar' && apertura.nota === 'Quedan adentro: Maidana y Noemí.' && apertura.opciones.length === 2, `se le pregunta al capitán: ${apertura.nota}`);
  ok(dijo(dichos(g, 'adentro'), 'Noemí: Esta noche va a querer repasarlo, capitán.') && dijo(dichos(g, 'adentro'), 'Maidana: Anóteme en la lista') && !dijo(dichos(g, 'adentro'), 'Greta:') && dijo(dichos(g, 'adentro'), 'el capitán guarda la tarjeta') && dichos(g, 'frenada') === null, 'hablan solo los que quedan adentro, y el capitán guarda la tarjeta');
  ok(dijo(dichos(g, 'retirada'), 'Y a Maidana y Noemí.') && dijo(dichos(g, 'retirada'), 'Media cubierta y dos personas, capitán.') && dijo(dichos(g, 'retirada'), 'Quiroga: Ya no.') && !dijo(dichos(g, 'retirada'), 'Noemí:'), 'y afuera pregunta alguien, y el capitán contesta «Ya no»');
  // sale el capitán muerto, o se queda: nadie pudo
  e.seis.quiroga = 'adentro';
  g = de(e);
  ok(!g.hechos.pudo && dichos(g, 'tarjeta') === null && dijo(dichos(g, 'adentro'), 'Quiroga: Que la bodega siga cerrada.') && !dijo(dichos(g, 'adentro'), 'guarda la tarjeta') && dijo(dichos(g, 'retirada'), 'La antesala se soltó sola.'), 'si el capitán tampoco sale, nadie la pudo detener');
  for (const id of g.hechos.quedan) for (const k of ['seis', 'tropa']) if (id in e[k]) e[k][id] = 'adentro';
  g = de(e);
  ok(dichos(g, 'retirada') === null && g.bloques.find(b => b.id === 'retirada').porque === 'no sale nadie: la partida se pierde', 'y si no sale nadie, se pierde');
  // la detiene
  e = nuevo();
  e.fin = 'detenida';
  g = de(e);
  ok(g.bloques.find(b => b.id === 'tarjeta').lineas[0].elegida === 'detener' && dijo(dichos(g, 'frenada'), 'Quiroga: Tarjeta del capitán. Cancelar la apertura.') && dichos(g, 'pared') !== null && dichos(g, 'adentro') === null && dichos(g, 'retirada') === null && dijo(dichos(g, 'final'), 'La de adentro es más gruesa. Y pide lo mismo: su tarjeta.') && dijo(dichos(g, 'final'), 'La paró, capitán.'), 'si la detiene, matan al perforador contra la segunda puerta');
  e.seis.quiroga = 'sala';
  ok(de(e).hechos.fin === 'bodega', 'sin el capitán en pie no se puede detener');
  // la puerta se parte antes de que el carro llegue a la sala
  e = nuevo();
  e.fin = 'temprano';
  g = de(e);
  ok(dichos(g, 'vencida') === null && dichos(g, 'sala') === null && dichos(g, 'lejos') !== null && dijo(dichos(g, 'retirada'), 'La puerta de la bodega cede.') && !dijo(dichos(g, 'retirada'), '¿No había manera de pararla?') && dijo(dichos(g, 'retirada'), 'El capitán no contesta.'), 'si la puerta cede con el carro en el túnel, no hay cuenta');
  e = nuevo();
  e = nuevo();
  Object.assign(e, { grietas: 4, lejos: true, espuma: 0 });
  ok(dijo(dichos(de(e), 'final'), 'Greta: Cuatro grietas sin sellar.'), 'las grietas que quedan');
  e.fin = 'carro'; e.carro = ['greta', 'nico', 'maidana'];
  g = de(e);
  ok(dichos(g, 'sala') === null && g.bloques.filter(b => b.tipo === 'caida').length === 4 && dijo(dichos(g, 'retirada'), 'Desde el carro ya no contesta nadie.') && dijo(dichos(g, 'retirada'), 'Quiroga: La orden fue mía.'), 'si se pierde el carro, hablan los que quedaron arriba');
  e = nuevo();
  for (const id of ['greta', 'maidana', 'quiroga']) e.seis[id] = 'tunel';
  e.tropa.clara = 'tunel';
  g = de(e);
  ok(g.hechos.fin === 'carro' && dichos(g, 'radio') === null && dichos(g, 'retirada') !== null, 'si caen los cuatro del carro, se pierde aunque se elija otro final');
  // quien no va en el carro no puede caer en el túnel: cae en la sala
  e = nuevo();
  e.seis.noemi = 'tunel';
  g = de(e);
  ok(String(g.hechos.caenSala) === 'noemi' && dijo(dichos(g, 'sala'), 'Noemí: Pero respira.') && !dijo(dichos(g, 'final'), 'Noemí:'), 'quien no iba en el carro cae en la sala');
  // con cuatro o menos no se pregunta quién sube
  e = nuevo();
  for (const id of ['quiroga', 'noemi', 'greta']) e.seis[id] = 'antes';
  e.tropa.dante = 'muerta';
  g = de(e);
  ok(!g.bloques[0].lineas.find(l => l.clave === 'carro').dicha && String(g.hechos.suben) === 'clara,nico,maidana,amparo' && dijo(dichos(g, 'intro'), 'Nico: Está masticando las cuadernas.'), 'si caben todos, no se pregunta');

  let armadas = 0;
  const A = AJUSTES.tunel, seis = Object.keys(e.seis), tropa = Object.keys(e.tropa);
  const E = ESTADOS.tunel;
  for (let m = 0; m < 5 ** 6 * 216; m += 977) {
    const x = nuevo();
    seis.forEach((id, k) => { x.seis[id] = E.seis[Math.floor(m / 5 ** k) % 5]; });
    tropa.forEach((id, k) => { x.tropa[id] = E.tropa[Math.floor(m / (5 ** 6 * 6 ** k)) % 6]; });
    x.relevos.vera = E.relevos[m % E.relevos.length];
    x.carro = [seis[m % 6], tropa[m % 3], seis[(m + 2) % 6]];
    Object.keys(A).forEach((k, i) => { x[k] = A[k][(m + i * 5) % A[k].length]; });
    try {
      const gx = de(x), hx = gx.hechos;
      exclusivas(gx);
      if (gx.bloques.some(b => b.tipo === 'escena' && b.ocurre && b.lineas.some(l => l.dicha && ((l.texto || '') + (l.nota || '')).includes('{')))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      // nadie que duerma habla si nadie lo despertó
      const duerme = tropa.filter(id => x.tropa[id] === 'dormida' && !hx.despiertan.includes(id));
      if (gx.bloques.some(b => b.ocurre && b.lineas?.some(l => l.dicha && duerme.includes(l.quien)))) { ok(false, `habla alguien que duerme con ${JSON.stringify(x)}`); break; }
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.stack}`); break; }
  }
  ok(armadas > 1500, `se arman ${armadas} partidas del capítulo 4 sin que nada reviente`);
}

// --- el capítulo 5: los mismos casos que revisa godot/tests/mesa.gd ---
{
  const charlas = DATOS.capitulos[4].charlas;
  for (const ch of charlas) {
    for (const l of ch.lineas) {
      for (const cond of l.si || []) {
        let texto = '';
        try { texto = motivo(cond, DATOS); } catch { texto = ''; }
        ok(texto !== '', `condición conocida en una conversación: ${cond}`);
      }
    }
  }
  // sin partida anterior: Greta calla, Ibarra lee una terminal y vuelve a tiempo
  const e = estadoInicial(DATOS).nave3;
  e.tropa.robles = 'despierta'; e.tropa.clara = 'dormida';       // una partida de antes: los que despertaban eran el teniente y el infante
  Object.assign(e, { despensa: 3, racion: 'media', raciones: 1, botiquin: 1, otras: 0, abiertas: 4, pruebas: 1, tarjeta: 'calla', destino: 'retirado' });
  let g = guion(DATOS, 'nave3', e);
  let h3 = g.hechos;
  ok(h3.intruso === 'ibarra' && h3.operador === 'greta' && h3.turnos === 20 && h3.modo === 'decide' && !h3.descubierto, 'sin partida anterior: se la lleva Ibarra, Greta está en la consola y son doce turnos');
  let intro = dichos(g, 'intro');
  ok(dijo(intro, 'Maidana: Sopa de sobre. Y la mesa completa.') && dijo(intro, 'Greta: La sala trasera sellada y la de relevo en pie.') && dijo(intro, 'Quiroga: Turno franco hasta el cambio de guardia.'), 'la mesa completa');
  ok(dijo(intro, 'Vera: Tres cajas de comida: es lo que queda en la despensa.') && dijo(intro, 'Vera: Media ración. Alcanza para estar de pie.') && g.bloques[0].lineas.some(l => l.tipo === 'decision' && l.clave === 'racion' && l.dicha && l.opciones.length === 3 && !l.nota.includes('{')), 'Vera reparte la comida');
  {
    const v = { ...structuredClone(e), despensa: 0 }, u = { ...structuredClone(e), despensa: 1, racion: 'entera', raciones: 0 };
    const gv = guion(DATOS, 'nave3', v), gu = guion(DATOS, 'nave3', u);
    ok(dijo(dichos(gv, 'intro'), 'Vera: La despensa está vacía.') && dijo(dichos(gv, 'intro'), 'Vera: Hoy no se come.') && !gv.bloques[0].lineas.some(l => l.clave === 'racion' && l.dicha), 'con la despensa vacía no se pregunta');
    ok(gu.hechos.racion === 'media' && gu.bloques[0].lineas.find(l => l.clave === 'racion').opciones.length === 2 && dijo(dichos(gu, 'final'), 'Vera: Nadie trajo raciones. Y la despensa está vacía.'), 'con una sola caja, la ración entera no se ofrece');
  }
  ok(dijo(intro, 'Ibarra: Con permiso, capitán. Voy a revisar las guardias de proa.') && dijo(intro, 'Quiroga: No tarde, Ibarra.') && dijo(intro, 'Ibarra se levanta de la mesa y sale del comedor.'), 'Ibarra se levanta de la mesa');
  ok(dijo(dichos(g, 'llegada'), 'Ibarra: La tarjeta del capitán. Veinte años sin soltarla'), 'y llega al pasillo de servicio');
  let tar = dichos(g, 'tarjeta');
  ok(dijo(tar, 'Greta: El registro de compuertas marca una apertura') && dijo(tar, 'Greta: …Un error del registro. Lo dejo correr.') && !dijo(tar, 'Anule esa tarjeta'), 'Greta lo ve y calla');
  ok(dichos(g, 'anulada') === null && dijo(dichos(g, 'prueba_radio'), 'Ibarra: No se rompió en el abordaje.') && dichos(g, 'prueba_cartas') === null, 'lee una terminal, con la tarjeta todavía valiendo');
  ok(dijo(dichos(g, 'retirada'), 'Ibarra: Suficiente. Si vuelvo a la mesa antes del cambio de guardia, esto no pasó.') && dichos(g, 'tarde') === null, 'y se retira a tiempo');
  let fin = dichos(g, 'final');
  ok(dijo(fin, 'Noemí: Dos cajas en el comedor.') && dijo(fin, 'Vera: Las raciones, a la despensa. Con esto tenemos tres cajas de comida.') && dijo(fin, 'Noemí: Hay botiquín.') && dijo(fin, 'Greta: Quedaron cuatro compuertas sin cerrar.'), 'el final cuenta lo que hay en el comedor y lo que quedó abierto');
  ok(dijo(fin, 'Ibarra vuelve a su silla. Nadie pregunta.') && dijo(fin, 'Quiroga: Llega tarde, Ibarra.') && dijo(fin, 'Desde la consola, Greta lo mira a él. Los dos saben.') && dijo(fin, 'Quiroga: Se terminó el descanso. A sus puestos.'), 'nadie sabe nada, salvo Greta');
  ok(!g.bloques.some(b => b.tipo === 'escena' && b.lineas.some(l => l.tipo === 'decision' && l.clave === 'juicio' && l.dicha)), 'y no hay juicio');
  ok(!fin.some(l => l.includes('{')) && !intro.some(l => l.includes('{')), 'sin datos sin completar');
  // las conversaciones de la mesa
  const conv = id => g.bloques.find(b => b.id === `charla_${id}`);
  ok(conv('robles_capitan').ocurre && conv('robles_capitan').opcional && conv('robles_capitan').deja.includes('Robles gana lealtad al capitán') && conv('robles_capitan').lineas.some(l => l.dicha && l.texto.includes('La tropa son usted y el infante')), 'el teniente y el capitán pueden conversar');
  ok(!conv('clara_capitan').ocurre && conv('clara_capitan').porque === 'falta Clara', 'con Clara sin despertar, sus conversaciones no ocurren');
  ok(g.bloques.filter(b => b.opcional).every(b => b.lineas.every(l => !l.estrella)), 'y las conversaciones no llevan estrellas');
  // lo de quien se lleva la tarjeta no es exclusivo de nadie: se la puede llevar otro
  ok(!estrella(g, 'llegada', 'Tengo hasta el cambio de guardia') && !estrella(g, 'prueba_radio', 'No se rompió en el abordaje'), 'lo que dice quien lleva la tarjeta no es exclusivo: sin él, lo diría otro');

  // Greta avisa, Ibarra no vuelve y el capitán lo lanza al espacio
  Object.assign(e, { tarjeta: 'avisa', destino: 'tarde', juicio: 'espacio', pruebas: 3, raciones: 0, botiquin: 0, otras: 0, abiertas: 0 });
  g = guion(DATOS, 'nave3', e);
  h3 = g.hechos;
  ok(h3.revocada && h3.descubierto && h3.seJuzga && h3.pruebas === 1 && h3.juicio === 'espacio', 'si Greta avisa, la tarjeta queda anulada: solo alcanza una terminal');
  tar = dichos(g, 'tarjeta');
  ok(dijo(tar, 'Greta: Capitán. Alguien está usando su tarjeta') && dijo(tar, 'Quiroga: …Anule esa tarjeta. Ahora.') && dijo(tar, 'Nadie contesta. Todos miran la silla de Ibarra.'), 'el capitán manda anularla');
  ok(dijo(dichos(g, 'anulada'), 'Ibarra: La tarjeta ya no responde.') && dichos(g, 'prueba_cartas') === null && dichos(g, 'retirada') === null, 'Ibarra lo nota y ya no abre nada');
  ok(dijo(dichos(g, 'tarde'), 'Maidana: Cambio de guardia. Falta Ibarra.') && dijo(dichos(g, 'tarde'), 'Quiroga: …Y falta mi tarjeta.'), 'no vuelve, y lo echan en falta');
  fin = dichos(g, 'final');
  ok(dijo(fin, 'No trajimos nada.') && dijo(fin, 'Quiroga: Mi tarjeta, Ibarra.') && dijo(fin, 'Ibarra: Su tarjeta, capitán. Y sus puertas. Leí un registro.'), 'el capitán lo enfrenta');
  ok(dijo(fin, 'Quiroga: El reglamento tiene una sola pena para esto. Esclusa de babor.') && dijo(fin, 'Noemí: No. Capitán, no.') && dijo(fin, 'La esclusa de babor se abre una vez y se cierra.') && dijo(fin, 'Greta: Yo di el aviso. No pensé que…') && dijo(fin, 'Quiroga: Ahora lo saben. A sus puestos.') && !dijo(fin, 'Se terminó el descanso'), 'y lo lanza al espacio');
  ok(estrella(g, 'final', 'Yo di el aviso'), 'lo de Greta es exclusivo');
  e.juicio = 'preso';
  fin = dichos(guion(DATOS, 'nave3', e), 'final');
  ok(dijo(fin, 'Quiroga: Maidana. Al calabozo.') && dijo(fin, 'Ibarra: Pregúntenle por la radio. Pregúntenle adónde vamos.') && dijo(fin, 'Noemí: Nos quedan pocas manos, capitán.') && dijo(fin, 'Se terminó el descanso. A sus puestos.'), 'o lo encierra');
  e.juicio = 'nada';
  fin = dichos(guion(DATOS, 'nave3', e), 'final');
  ok(dijo(fin, 'Quiroga: Devuelva la tarjeta. Queda amonestado, delante de todos.') && dijo(fin, 'Capitán… con respeto: lo vieron todos.'), 'o lo deja pasar');

  // sin Greta y con popa perdida: Nico en la consola, y el capitán sin prestigio
  const e2 = estadoInicial(DATOS).nave3;
  Object.assign(e2, { popa: true, destino: 'tarde', juicio: 'espacio' });
  e2.seis.greta = 'antes';
  g = guion(DATOS, 'nave3', e2);
  h3 = g.hechos;
  ok(h3.operador === 'nico' && h3.intruso === 'ibarra' && h3.modo === 'avisa' && h3.turnos === 18 && !h3.prestigioAlto && !h3.seJuzga, 'sin Greta la consola es de Nico; con popa perdida son diez turnos y no hay castigo');
  intro = dichos(g, 'intro');
  ok(dijo(intro, 'Hay una silla vacía. Nadie la corre de su lugar.') && dijo(intro, 'Greta. Que alguien sirva su plato igual.') && dijo(intro, 'Perdimos la sala trasera. Y el mamparo de babor quedó trabado') && dijo(intro, 'Quiroga: Turno franco, y más corto de lo que quisiera'), 'una silla vacía y un descanso más corto');
  ok(dijo(intro, 'Nico: Greta me enseñó la consola de compuertas.'), 'Nico explica la consola');
  tar = dichos(g, 'tarjeta');
  ok(g.bloques.find(b => b.id === 'tarjeta').version === 'tarjetaNico' && dijo(tar, 'Nico: Capitán… la consola dice que su tarjeta') && dijo(tar, 'Quiroga: …Anule esa tarjeta, grumete. Ahora.') && dijo(tar, 'Maidana: Tú no. Mira qué silla está vacía.'), 'Nico lo dice en voz alta');
  fin = dichos(g, 'final');
  ok(dijo(fin, 'El capitán mira la mesa. Nadie se mueve para respaldarlo.') && dijo(fin, 'Quiroga: …Devuélvala. Y que no se repita.') && dijo(fin, 'Ibarra: No va a hacer falta repetirlo.') && !dijo(fin, 'Esclusa de babor'), 'sin prestigio, el capitán solo puede pedir la tarjeta de vuelta');

  // sin capitán: la consola lo sigue, y al final lo cuenta a todos
  const e3 = estadoInicial(DATOS).nave3;
  e3.seis.quiroga = 'antes';
  g = guion(DATOS, 'nave3', e3);
  ok(g.hechos.modo === 'mando' && g.hechos.sigue && !g.hechos.descubierto && g.bloques.find(b => b.id === 'tarjeta').version === 'tarjetaMando', 'sin capitán no hay a quién avisarle');
  ok(dijo(dichos(g, 'tarjeta'), 'Greta: La tarjeta del capitán abrió el pasillo de servicio de babor. Es Ibarra.') && dijo(dichos(g, 'llegada'), 'Ibarra: La tarjeta del capitán. Ya no la necesita. Yo sí.'), 'la consola lo sigue');
  ok(dijo(dichos(g, 'final'), 'Ibarra: Abrí las puertas del capitán. Leí dos registros.') && dijo(dichos(g, 'final'), 'Maidana: El capitán tenía sus razones.'), 'y al final lo cuenta a todos');

  // quién se lleva la tarjeta cuando Ibarra no está
  const e4 = estadoInicial(DATOS).nave3;
  e4.seis.ibarra = 'antes'; e4.tropa.clara = 'dormida';
  ok(hechos(DATOS, 'nave3', e4).intruso === 'dante', 'sin Ibarra, y con Clara dormida, se la lleva Dante');
  e4.tropa.clara = 'despierta';
  g = guion(DATOS, 'nave3', e4);
  ok(g.hechos.intruso === 'clara' && dijo(dichos(g, 'llegada'), 'Clara: La tarjeta del capitán. Dicen que la radio dejó de responder sola.') && dijo(dichos(g, 'intro'), 'Clara: No tengo hambre. Voy a caminar un poco.'), 'con Clara despierta, se la lleva ella');
  ok(!g.bloques.find(b => b.id === 'charla_clara_capitan').ocurre, 'y no está en la mesa para conversar');
  e4.tropa.clara = 'dormida'; e4.tropa.dante = 'muerta'; e4.seis.greta = 'antes';
  ok(hechos(DATOS, 'nave3', e4).intruso === 'noemi' && hechos(DATOS, 'nave3', e4).operador === 'nico', 'con Nico en la consola, la siguiente es Noemí');
  e4.seis.noemi = 'antes';
  g = guion(DATOS, 'nave3', e4);
  ok(g.hechos.intruso === null && dichos(g, 'llegada') === null && dichos(g, 'tarjeta') === null && dijo(dichos(g, 'final'), 'Se terminó el descanso'), 'y si no queda nadie, nadie se la lleva');

  // Clara murió: Vera tomó su puesto (como en godot/tests/oficio.gd)
  const c3 = estadoInicial(DATOS).cosecha;
  ok(!dijo(dichos(guion(DATOS, 'cosecha', c3), 'final'), 'proyector'), 'con Clara viva, en la cosecha nadie habla del proyector');
  c3.tropa.clara = 'muerta';
  g = guion(DATOS, 'cosecha', c3);
  ok(g.hechos.suplente?.quien === 'vera' && dijo(dichos(g, 'final'), 'Vera: Y otra cosa. El proyector de la operadora sigue en su estuche') && dijo(dichos(g, 'final'), 'Quiroga: Acaba de decir que no sabe pelear.') && dijo(dichos(g, 'final'), 'Vera se cuelga el proyector.'), 'al final de la cosecha Vera lo pide');
  c3.tropa.clara = 'adentro';
  ok(dijo(dichos(guion(DATOS, 'cosecha', c3), 'final'), 'Vera se cuelga el proyector.'), 'también si Clara muere en la cosecha');
  c3.tropa.clara = 'dormida';
  ok(!dijo(dichos(guion(DATOS, 'cosecha', c3), 'final'), 'Vera se cuelga el proyector.'), 'dormida no es muerta');
  const e5 = estadoInicial(DATOS).nave3;
  ok(guion(DATOS, 'nave3', e5).hechos.suplente === null && dichos(guion(DATOS, 'nave3', e5), 'proyector') === null, 'en el 5, con Clara en pie, no hay relevo');
  e5.tropa.clara = 'muerta';
  g = guion(DATOS, 'nave3', e5);
  ok(g.hechos.suplente.desde === 'antes' && dijo(dichos(g, 'intro'), 'Maidana: Vera. ¿Ya sabe usar el proyector de Clara?') && dijo(dichos(g, 'intro'), 'Vera: Ayer alumbré la pared.') && dichos(g, 'proyector') === null, 'si Clara murió antes, le preguntan por el proyector');
  e5.relevos.vera = 'asedio';
  g = guion(DATOS, 'nave3', e5);
  ok(g.bloques.some(b => b.tipo === 'caida' && b.id === 'vera' && b.ultima.includes('Las semillas')) && !dijo(dichos(g, 'final'), 'Vera:') && dijo(dichos(g, 'final'), 'Y falta quien lleve la cuenta.'), 'si cae, la comida la cuenta otro');
  e5.relevos.vera = 'vivo'; e5.tropa.clara = 'asedio';
  g = guion(DATOS, 'nave3', e5);
  const orden = g.bloques.map(b => b.id);
  ok(dijo(dichos(g, 'proyector'), 'Vera: Su proyector sigue encendido.') && orden.indexOf('proyector') === orden.indexOf('clara') + 1 && dijo(dichos(g, 'final'), 'Vera: Las raciones, a la despensa.'), 'si Clara cae en el descanso, Vera se levanta de la mesa');
  e5.seis.ibarra = 'antes';
  g = guion(DATOS, 'nave3', e5);
  const orden2 = g.bloques.map(b => b.id);
  ok(g.hechos.intruso === 'clara' && g.hechos.destino === 'cayo' && orden2.indexOf('proyector') === orden2.indexOf('clara') + 1 && orden2.indexOf('proyector') > orden2.indexOf('llegada'), 'y si era ella quien llevaba la tarjeta, cuando cae en el pasillo');

  // lo que dejó la garganta: las grietas sin sellar, o la antesala perdida
  const e6 = estadoInicial(DATOS).nave3;
  ok(e6.tropa.robles === 'despierta' && !dijo(dichos(guion(DATOS, 'nave3', e6), 'intro'), 'grietas sin sellar ahí abajo'), 'sin partida anterior Robles está a la mesa, y no quedaron grietas');
  e6.grietas = 2;
  ok(dijo(dichos(guion(DATOS, 'nave3', e6), 'intro'), 'ya encontró uno de los conductos de esta cubierta.'), 'con dos grietas, el enjambre encontró un conducto');
  e6.grietas = 4;
  ok(dijo(dichos(guion(DATOS, 'nave3', e6), 'intro'), 'los de las dos bandas.'), 'con cuatro, los de las dos bandas');
  e6.antesala = 'perdida';
  g = guion(DATOS, 'nave3', e6);
  ok(g.hechos.turnos === 10 && dijo(dichos(g, 'intro'), 'De la antesala de la bodega no quedó nada.') && dijo(dichos(g, 'intro'), 'Turno franco, y más corto de lo que quisiera') && !dijo(dichos(g, 'intro'), 'grietas sin sellar'), 'si se perdió la antesala, el descanso dura la mitad');
  ok(!dijo(dichos(g, 'prueba_radio'), 'Se cancela con la tarjeta del capitán'), 'si nadie llegó a ella, no hay nada que leer');
  // se abrió, y el capitán había salido: queda escrito en la primera terminal
  e6.antesala = 'abierta';
  g = guion(DATOS, 'nave3', e6);
  ok(g.hechos.pudo && dijo(dichos(g, 'prueba_radio'), 'Se cancela con la tarjeta del capitán') && dijo(dichos(g, 'prueba_radio'), 'Ibarra: Dijo que no se podía parar. Salimos todos, sí.') && !dijo(dichos(g, 'intro'), 'Del otro lado del vidrio'), 'quien se lleva la tarjeta lo lee en la primera terminal');
  e6.seis.noemi = 'antesala'; e6.tropa.dante = 'antesala';
  g = guion(DATOS, 'nave3', e6);
  ok(dijo(dichos(g, 'intro'), 'Noemí y Dante. Del otro lado del vidrio.') && dijo(dichos(g, 'intro'), 'Quiroga: Lo sé. Estaba ahí.') && dijo(dichos(g, 'prueba_radio'), 'Ibarra: Noemí y Dante. Del otro lado del vidrio. Y él la tenía en el bolsillo.') && g.hechos.bajas.length === 2, 'con muertos, pesa más');
  e6.seis.quiroga = 'antes';
  ok(!dijo(dichos(guion(DATOS, 'nave3', e6), 'prueba_radio'), 'Se cancela con la tarjeta del capitán'), 'si el capitán no había salido, no hay a quién reprochárselo');
  const rota = estadoInicial(DATOS).nave3;
  rota.antesala = 'rota';
  g = guion(DATOS, 'nave3', rota);
  ok(g.hechos.turnos === 20 && dijo(dichos(g, 'intro'), 'La puerta de la bodega quedó partida.') && !dijo(dichos(g, 'intro'), 'no quedó nada'), 'si la detuvo, la sala sigue en pie y el descanso dura lo de siempre');

  // todas las combinaciones se pueden armar sin que nada reviente
  let armadas = 0;
  const seis = DATOS.capitulos[4].tripulacion;
  const A = AJUSTES.nave3;
  for (let m = 0; m < 4 ** seis.length * 125; m += 191) {
    const x = estadoInicial(DATOS).nave3;
    seis.forEach((id, k) => { x.seis[id] = ESTADOS.nave3.seis[Math.floor(m / 4 ** k) % 4]; });
    ['robles', 'dante', 'clara'].forEach((id, k) => { x.tropa[id] = ESTADOS.nave3.tropa[Math.floor(m / (4 ** seis.length * 5 ** k)) % 5]; });
    x.relevos.vera = ESTADOS.nave3.relevos[m % 4];
    Object.keys(A).forEach((k, i) => { x[k] = A[k][(m + i * 5) % A[k].length]; });
    try {
      const gx = guion(DATOS, 'nave3', x);
      exclusivas(gx);
      const textos = gx.bloques.filter(b => b.tipo === 'escena' && b.ocurre).flatMap(b => b.lineas.filter(l => l.dicha).map(l => l.texto || ''));
      if (textos.some(tx => tx.includes('{'))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.message}`); break; }
  }
  ok(armadas > 1500, `se arman ${armadas} partidas del capítulo 5 sin que nada reviente`);
}

// --- el capítulo 6: los mismos casos que revisan godot/tests/casco.gd y exterior.gd ---
{
  const nuevo = () => estadoInicial(DATOS).casco;
  const de = e => guion(DATOS, 'casco', e);
  let e = nuevo();
  let g = de(e);
  let h6 = g.hechos;
  ok(h6.contra.antes === 'ibarra' && h6.atados && String(h6.parejas[0]) === 'quiroga,ibarra' && JSON.stringify(h6.parejas.slice(1)) === '[["maidana","greta"],["robles","noemi"],["nico","clara"],["dante"]]', `el capitán va atado con Ibarra; los demás, de a dos, y al que sobra no lo ata nadie: ${JSON.stringify(h6.parejas)}`);
  let intro = dichos(g, 'intro');
  ok(dijo(intro, 'Y el cable da para siete pasos, no más.') && dijo(intro, 'Somos impares: uno sale sin cable.') && dijo(intro, 'Y por cada uno que cae sube otro'), 'se dice cuánto da el cable, que uno va suelto y que el enjambre no se termina');
  ok(dijo(intro, 'Greta: Dos grietas nuevas en el casco de la bodega.') && dijo(intro, 'Quiroga: Ibarra, conmigo. El mismo cable.') && dijo(intro, 'Ibarra: Como en los viejos tiempos, capitán.'), 'salen atados');
  ok(!dijo(intro, 'Hay alguien ahí') && !dijo(intro, 'A lo lejos, despacio') && dijo(intro, 'Detrás de la nave, hasta donde alcanza la vista, viene el enjambre.') && dijo(intro, 'hay un planeta, rojo y morado') && dijo(intro, 'Uno solo casi parte la nave en dos.'), 'sin nadie a la deriva no se ven cuerpos; el enjambre y el planeta, sí');
  ok(dijo(dichos(g, 'charla1'), 'Ibarra: Capitán. Ya que estamos en el mismo cable y con el canal abierto') && dijo(dichos(g, 'charla1'), 'Quiroga: La apagué yo.') && dijo(dichos(g, 'charla1'), 'Noemí y Clara confían más en el capitán. Greta, menos.'), 'si confiesa, se cuenta a quién le gana la confianza');
  ok(h6.cambios.planeta.maidana === undefined && h6.lealtad.maidana === 5, 'y nadie pasa del tope: Maidana ya no puede confiar más');
  ok(dijo(dichos(g, 'charla3'), 'Quiroga: No les puedo contar todo. Les cuento esto: nuestra misión tiene un fin.') && dijo(dichos(g, 'antena'), 'Ibarra: Está encendida. Y no apunta a ninguna colonia.') && dijo(dichos(g, 'antena'), 'Ibarra: Ya nos encontraron, capitán.'), 'la misión tiene un fin, y la antena apunta hacia atrás');
  ok(hechos(DATOS, 'casco', { ...e, previa: 'baja' }).cambios.planeta.maidana === 2, 'si llega con menos confianza, la misión se la devuelve');
  let fin = dichos(g, 'final');
  ok(dijo(fin, 'Tres grietas cerradas y nadie quedó afuera.') && dijo(fin, 'Ibarra y el capitán son los últimos') && dijo(fin, 'Los que salen del compartimiento salen con el capitán. Ibarra se queda mirando la puerta, casi a solas.') && dichos(g, 'retirada') === null, 'con todo bien hecho, la mayoría está con el capitán');

  // miente, y tienen el registro
  Object.assign(e, { radio: 'niega', carga: 'niega', planeta: 'seguir', antena: 'suelta', previa: 'media' });
  g = de(e);
  ok(dijo(dichos(g, 'charla1'), 'El parte lo leí. Dice «apagado desde el puente».') && g.bloques.find(b => b.id === 'charla1').lineas.find(l => l.clave === 'radio').nota.endsWith('Ibarra tiene el registro que lo desmiente.'), 'negarlo con el registro a la vista');
  ok(!dijo(dichos(g, 'final'), 'Con ese capitán salgo otra vez mañana') && g.hechos.cambios.radio.clara === -2 && dijo(dichos(g, 'charla3'), 'Ibarra abre el mosquetón.') && dijo(dichos(g, 'final'), 'El mosquetón del capitán cuelga vacío.') && dijo(dichos(g, 'final'), 'Detrás de él, casi nadie se mueve. Esperan a Ibarra.'), 'y con la tripulación desconfiando, esperan a Ibarra');

  // le dice que no: se suelta igual, y va
  e = nuevo();
  e.antena = 'no';
  g = de(e);
  ok(dijo(dichos(g, 'charla3'), 'Ibarra: Entonces no estemos en este cable.') && dijo(dichos(g, 'charla3'), 'Ibarra abre el mosquetón.') && g.hechos.revisa === 'ibarra' && dijo(dichos(g, 'antena'), 'Ibarra: Está encendida.') && dijo(dichos(g, 'final'), 'El mosquetón del capitán cuelga vacío.') && !dijo(dichos(g, 'final'), 'Afuera no me soltó'), 'si le dice que no, Ibarra se suelta y la ve igual');
  e.revisa = 'nadie';
  ok(dijo(dichos(de(e), 'final'), 'Ibarra: No llegué a la antena, capitán.'), 'y si no llega, la ve desde la esclusa');
  // desconfía mucho, y al capitán le queda poco prestigio: no espera
  Object.assign(e, { previa: 'baja', popa: true, planeta: 'seguir', revisa: 'contra' });
  g = de(e);
  ok(g.hechos.harto && g.hechos.dichos.antena === 'harto' && dijo(dichos(g, 'charla3'), 'Ibarra: No le estaba preguntando, capitán.') && dijo(dichos(g, 'charla3'), 'Ibarra: Voy a ver a quién le estamos hablando.') && !g.bloques.find(b => b.id === 'charla3').lineas.some(l => l.clave === 'antena' && l.dicha), 'con una sala perdida y sin confianza, se suelta sin preguntar');
  e.popa = false;
  ok(!de(e).hechos.harto, 'con un capitán que conserva su prestigio, pregunta');
  // pares: nadie va suelto
  e = nuevo();
  e.seis.nico = 'antes';
  g = de(e);
  ok(g.hechos.parejas.every(p => p.length === 2) && !dijo(dichos(g, 'intro'), 'Somos impares'), 'si son pares, van todos atados');

  // Nico se lo llevó la racha
  e = nuevo();
  e.seis.nico = 'vacio';
  g = de(e);
  intro = dichos(g, 'intro');
  ok(dijo(intro, 'Dante: Es Nico.') && dijo(intro, 'Dante: Nos viene siguiendo.') && dijo(intro, 'Todos pierden un punto de lealtad al capitán.') && estrella(g, 'intro', 'Es Nico.'), 'si a Nico se lo llevó la racha, lo ve su hermano');
  ok(g.hechos.lados.contra.includes('dante'), 'y Dante no le perdona nada al capitán');
  // dos, y uno salió con la sala verde
  e.seis.maidana = 'barrido';
  intro = dichos(de(e), 'intro');
  ok(dijo(intro, 'A lo lejos, despacio, giran unos trajes.') && dijo(intro, 'Dante: Es Nico.') && dijo(intro, 'Todos los que se llevó el vacío.') && dijo(intro, 'Maidana. Del otro lado de la compuerta') && !dijo(intro, 'Eso fue una orden suya'), 'con más de uno, están todos, y se dice cómo llegó cada cual');
  e.seis.maidana = 'vivo';
  e.seis.greta = 'vacio'; e.seis.nico = 'antes'; e.trato = 'sabe';
  intro = dichos(de(e), 'intro');
  ok(dijo(intro, 'Noemí: Greta. Los anoté como perdidos.') && dijo(intro, 'Quiroga: Ibarra, conmigo. Quiero saber siempre dónde está.'), 'si es otro, lo nombra Noemí');
  e.trato = 'preso';
  intro = dichos(de(e), 'intro');
  ok(dijo(intro, 'Quiroga: Ibarra sale con nosotros. Hacen falta manos.') && dijo(intro, 'Ibarra: Del calabozo al vacío.') && !dijo(intro, 'Siempre la bodega'), 'si está preso, sale atado');

  // Ibarra fue al espacio: discute otra
  e = nuevo();
  e.seis.ibarra = 'lanzado'; e.pruebas = 0;
  g = de(e);
  ok(g.hechos.contra.antes === 'clara' && dijo(dichos(g, 'intro'), 'Clara: Ese era el lugar de Ibarra, capitán.') && dijo(dichos(g, 'intro'), 'Clara: Ibarra. Eso fue una orden suya, capitán. Y ahí sigue.') && dijo(dichos(g, 'charla1'), 'Clara: Capitán, ya que estamos en el mismo cable: la radio de largo alcance no contesta'), 'sin Ibarra discute Clara');
  // Ibarra cae al salir: otra toma la palabra, sin cable
  e = nuevo();
  e.seis.ibarra = 'asedio'; e.pruebas = 0;
  g = de(e);
  ok(g.hechos.contra.asedio === 'clara' && !g.hechos.atados && dijo(dichos(g, 'charla1'), 'Clara: Capitán, con el canal abierto:') && dijo(dichos(g, 'charla3'), 'Quiroga: Vaya. Y después vuelve.') && g.hechos.dichos.antena === 'libre' && dijo(dichos(g, 'final'), 'Cayó Ibarra. Por tres grietas.'), 'si Ibarra cae, Clara toma la palabra, pero no el cable');

  // sin capitán no hay discusión
  e = nuevo();
  e.seis.quiroga = 'antes';
  g = de(e);
  ok(g.hechos.contra.antes === '' && dijo(dichos(g, 'charla1'), 'El capitán se murió sin decir qué le pasó.') && !g.bloques.some(b => b.tipo === 'escena' && b.ocurre && b.lineas.some(l => l.clave === 'radio' && l.dicha)) && dijo(dichos(g, 'final'), 'Ibarra: Descansen. Mañana cambio el rumbo'), 'sin capitán manda Ibarra, y no se pregunta nada');

  // quedan grietas abiertas
  e = nuevo();
  e.cerradas = 1; e.seis.maidana = 'final';
  g = de(e);
  ok(dichos(g, 'charla2') === null && dichos(g, 'charla3') === null && dichos(g, 'antena') === null && dichos(g, 'final') === null && dichos(g, 'tercera') === null && dijo(dichos(g, 'retirada'), 'hay una grieta sin cerrar') && dijo(dichos(g, 'retirada'), 'Cayó Maidana. Y las grietas siguen ahí.'), 'si se vuelve antes, la bodega se pierde');

  // Clara murió antes: la espuma la lleva Vera, que sale con los demás
  e = nuevo();
  e.tropa.clara = 'muerta';
  g = de(e);
  ok(g.hechos.suplente.desde === 'antes' && g.hechos.aBordo.includes('vera') && dijo(dichos(g, 'intro'), 'Vera: La espuma la llevo yo.'), 'sin Clara, sale Vera con la espuma');

  // queda uno solo: no tiene a quién atarse, y arma un robot con el carro
  for (const quien of ['quiroga', 'maidana']) {
    e = nuevo();
    for (const id of Object.keys(e.seis)) if (id !== quien) e.seis[id] = 'antes';
    for (const id of Object.keys(e.tropa)) e.tropa[id] = 'muerta';
    for (const id of Object.keys(e.relevos)) e.relevos[id] = 'antes';
    g = de(e);
    intro = dichos(g, 'intro');
    ok(g.hechos.aBordo.length === 1 && dijo(intro, 'El carro de la cosecha sigue en la antesala') && dijo(intro, 'Cuatro ruedas, una batería, un cabrestante.') && dijo(intro, 'Lo desarma en el piso del taller.') && !dijo(intro, 'El mismo cable.'), `${quien}, a solas, arma el robot`);
    ok(dijo(dichos(g, 'vacia'), 'Vacía. La otra la lleva el robot.') && dichos(g, 'mochilas') === null && dijo(dichos(g, 'final'), 'El robot queda afuera'), 'la segunda mochila la lleva el robot, que queda afuera');
    e.antesala = true;
    ok(!dijo(dichos(de(e), 'intro'), 'El carro de la cosecha sigue') && dijo(dichos(de(e), 'intro'), 'En el taller quedaron sus repuestos.'), 'sin la antesala no hay carro: quedan los repuestos');
  }
  ok(dichos(de(nuevo()), 'vacia') === null && !dijo(dichos(de(nuevo()), 'intro'), 'Cuatro ruedas'), 'y con más gente no hay robot');

  // sin quien suelde: salen todos con espuma, o la sacan cuando caen los dos
  e = nuevo();
  ok(dichos(de(e), 'mochilas') === null, 'con Greta y Nico, se suelda');
  e.seis.greta = 'asedio'; e.seis.nico = 'asedio';
  g = de(e);
  ok(dijo(dichos(g, 'mochilas'), 'Aquí afuera ya no queda nadie que sepa soldar.') && dijo(dichos(g, 'mochilas'), 'Cada traje lleva espuma'), 'si caen los dos afuera, todos echan la espuma del traje');
  e.seis.greta = 'antes'; e.seis.nico = 'antes';
  g = de(e);
  ok(dijo(dichos(g, 'intro'), 'que cada uno lleve la espuma de su traje') && dichos(g, 'mochilas') === null, 'y si murieron antes, se dice al salir');

  // la antesala se abrió con gente adentro: sus cuerpos también están ahí afuera
  e = nuevo();
  e.antesala = true; e.seis.maidana = 'antesala'; e.tropa.clara = 'muerta'; e.relevos.vera = 'antesala';
  g = de(e);
  ok(String(g.hechos.cuerpos) === 'maidana,vera' && dijo(dichos(g, 'intro'), 'Maidana y Vera. De cuando se abrió la antesala.') && !g.hechos.aBordo.includes('vera'), 'los que quedaron en la antesala siguen a la nave');
  // y quien discute, si leyó en la terminal de la radio que se podía detener
  e = nuevo();
  e.antesala = true; e.cerradas = 3; e.radio = 'niega';
  ok(de(e).hechos.leyo === 'ibarra' && g.bloques.length > 0 && dijo(dichos(de(e), 'charla1'), 'Y eso no es lo único que leí, capitán. Lo otro lo hablamos adentro.'), 'quien discute deja lo de la antesala para después');
  e.pruebas = 0;
  ok(!dijo(dichos(de(e), 'charla1'), 'Y eso no es lo único que leí'), 'si no lo leyó, no lo dice');

  let armadas = 0;
  const A = AJUSTES.casco, E = ESTADOS.casco, seis = Object.keys(e.seis), tropa = Object.keys(e.tropa);
  for (let m = 0; m < 8 ** 6 * 512; m += 32771) {
    const x = nuevo();
    seis.forEach((id, k) => { x.seis[id] = E.seis[Math.floor(m / 8 ** k) % 8]; });
    tropa.forEach((id, k) => { x.tropa[id] = E.tropa[Math.floor(m / (8 ** 6 * 8 ** k)) % 8]; });
    x.relevos.vera = E.relevos[m % E.relevos.length];
    Object.keys(A).forEach((k, i) => { x[k] = A[k][(m + i * 5 + Math.floor(m / 7)) % A[k].length]; });
    try {
      const gx = de(x);
      exclusivas(gx);
      if (gx.bloques.some(b => b.tipo === 'escena' && b.ocurre && b.lineas.some(l => l.dicha && ((l.texto || '') + (l.nota || '') + (l.opciones || []).map(o => o.text).join('')).match(/[{}]|undefined/)))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      const duerme = tropa.filter(id => x.tropa[id] === 'dormida');
      if (gx.bloques.some(b => b.ocurre && b.lineas?.some(l => l.dicha && duerme.includes(l.quien)))) { ok(false, `habla alguien que duerme con ${JSON.stringify(x)}`); break; }
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.stack}`); break; }
  }
  ok(armadas > 2000, `se arman ${armadas} partidas del capítulo 6 sin que nada reviente`);
}

// --- el capítulo 7: los mismos casos que revisan godot/tests/helada.gd y cubierta.gd ---
{
  const nuevo = () => estadoInicial(DATOS).helada;
  const de = e => guion(DATOS, 'helada', e);
  let e = nuevo();
  let g = de(e);
  let h7 = g.hechos;
  ok(String(h7.bajan) === 'maidana,nico' && h7.eligeGrupo && !h7.elegibles.includes('quiroga') && !h7.elegibles.includes('ibarra') && !h7.elegibles.includes('vera'), `bajan dos, y ni el capitán, ni Ibarra, ni Vera: ${h7.bajan}`);
  let intro = dichos(g, 'intro');
  ok(dijo(intro, 'Quiroga: Bajo yo.') && dijo(intro, 'Ibarra: Yo tampoco se lo dejo a usted.') && dijo(intro, 'Maidana: Bajan dos.') && dijo(intro, 'Vera: Tres cajas de comida en la despensa.'), 'se quedan los dos en el puente, y Vera reparte la comida');
  ok(dijo(intro, 'La última cuna la vaciamos nosotros.') && !dijo(intro, 'hay que buscar también'), 'en la sala de relevo ya no queda nadie');
  ok(g.bloques[0].lineas.filter(l => l.tipo === 'decision' && l.dicha).length === 2, 'se elige quiénes bajan y cuánto se come');
  ok(!dichos(g, 'galeria').some(l => /^(Quiroga|Ibarra|Clara|Vera|Robles|Dante):/.test(l)), 'abajo no habla nadie que se haya quedado arriba');
  ok(dijo(dichos(g, 'despierta_duarte'), 'Maidana: No, contramaestre. Arriba.') && dijo(dichos(g, 'despierta_duarte'), 'Eso es por el capitán.') && dijo(dichos(g, 'despierta_duarte'), 'Sigo trabajando para él.'), 'a Duarte lo despierta Maidana, que confía en el capitán');
  ok(dijo(dichos(g, 'galeria'), 'Duarte: Queda una plancha sana') && dijo(dichos(g, 'despierta_amparo'), 'Tengo cuatro.') && dijo(dichos(g, 'despierta_lucio'), 'Maidana: Porque no alcanzamos.') && dijo(dichos(g, 'despierta_lucio'), 'Mientras él viva, no lo abro.'), 'los tres despiertan, cada uno con lo suyo');
  let fin = dichos(g, 'final');
  ok(dijo(fin, 'Vuelven todos.') && dijo(fin, 'Lucio: Capitán. Me alegra no tener que hacer mi trabajo.') && dijo(fin, 'Duarte: Yo mismo cerré esa bodega, capitán') && dijo(fin, '¿Nos va a decir qué llevamos') && dijo(fin, 'Quiroga: Mañana, en esta mesa.') && dijo(fin, 'se oye algo que camina por afuera del casco'), 'y en la mesa el capitán promete contestar mañana');

  // con la tripulación desconfiada, la versión contraria; y quien ya lo contó, más corto
  e.previa = 'baja'; e.bajan = ['greta', 'nico']; e.por = { duarte: 'greta', amparo: 'greta', lucio: 'duarte' };
  g = de(e);
  ok(g.hechos.version.duarte === 'contra' && g.hechos.otraVez.amparo && !g.hechos.otraVez.duarte && dijo(dichos(g, 'despierta_duarte'), 'Greta: Nos abordaron, y todo lo que se rompe está al lado de la bodega.') && dijo(dichos(g, 'despierta_amparo'), 'Greta: Se lo cuento igual que al otro'), 'Greta desconfía, y a la segunda lo cuenta más corto');
  ok(g.hechos.version.lucio === 'contra' && dijo(dichos(g, 'despierta_lucio'), 'Duarte: Hay enjambre, y murió gente por la carga.') && dijo(dichos(g, 'final'), 'Amparo: Capitán, ¿qué encendí?'), 'Duarte, recién despierto, pasa lo que le contaron');

  // sin el capitán no hay versiones: murió
  e = nuevo(); e.seis.quiroga = 'antes';
  g = de(e);
  ok(g.hechos.version.duarte === 'sola' && dijo(dichos(g, 'intro'), 'Ibarra: Yo me quedo con el timón.') && dijo(dichos(g, 'despierta_lucio'), 'Lucio: Lucio. Soy su reemplazo.') && dijo(dichos(g, 'final'), 'Lucio: Está sentado en mi lugar, Ibarra.'), 'sin el capitán, Lucio encuentra a Ibarra en su lugar');
  e = nuevo(); e.preso = true;
  ok(dijo(dichos(de(e), 'intro'), 'y a quien está en el calabozo.') && !dijo(dichos(de(e), 'intro'), 'Ibarra:'), 'con Ibarra en el calabozo, el capitán lo cuida');

  // la tropa que seguía durmiendo: su cuna está abajo, y puede despertar o no
  e = nuevo(); e.tropa.dante = 'rescatada'; e.tropa.robles = 'dormida'; e.relevo = true; e.por.dante = 'nico';
  g = de(e);
  ok(dijo(dichos(g, 'intro'), 'el riel bajó solo las cunas') && dijo(dichos(g, 'intro'), 'hay que buscar también a Dante y Robles') && dijo(dichos(g, 'despierta_dante'), 'Dante: ¿Y esa espada?') && dichos(g, 'despierta_robles') === null, 'Dante y Robles dormían abajo; Nico despierta a su hermano');
  e = nuevo(); e.tropa.clara = 'muerta';
  g = de(e);
  ok(g.hechos.elegibles.includes('vera') && g.hechos.suplente.quien === 'vera', 'sin Clara, Vera puede bajar');
  // si no queda nadie más, baja Ibarra; y si tampoco está, el capitán
  e = nuevo();
  for (const id of ['noemi', 'greta', 'maidana', 'nico']) e.seis[id] = 'antes';
  for (const id of ['dante', 'robles']) e.tropa[id] = 'muerta';
  e.tropa.clara = 'dormida';
  ok(String(hechos(DATOS, 'helada', e).bajan) === 'amparo', 'si solo queda Amparo, baja ella');
  e.tropa.amparo = 'dormida';
  ok(String(hechos(DATOS, 'helada', e).bajan) === 'ibarra', 'si no queda nadie más, baja Ibarra');
  e.seis.ibarra = 'antes';
  g = de(e);
  ok(String(g.hechos.bajan) === 'quiroga' && dijo(dichos(g, 'intro'), 'Nadie se queda en el puente.') && g.hechos.version.duarte === 'capitan' && dijo(dichos(g, 'despierta_lucio'), 'Quiroga: Yo, no.'), 'y si tampoco está, baja el capitán');
  // Amparo, despierta desde el capítulo 2: su cuna está vacía y ella es una más
  e = nuevo(); e.seis.noemi = 'antes'; e.bajan = ['nico', 'amparo'];
  g = de(e);
  h7 = g.hechos;
  ok(String(h7.nuevos) === 'duarte,lucio' && String(h7.despiertos) === 'duarte,lucio' && h7.elegibles.includes('amparo') && h7.cupo === 3 && h7.bajan.length === 3 && h7.bajan.includes('nico') && h7.bajan.includes('amparo'), `con Amparo a bordo quedan dos cunas y bajan tres: ${h7.nuevos} · ${h7.bajan}`);
  intro = dichos(g, 'intro');
  ok(dijo(intro, 'de donde subimos a Amparo.') && dijo(intro, 'El tablero marca otras dos cunas con corriente.') && !dijo(intro, 'tres cunas') && dijo(intro, 'Amparo: Yo no sabía que hubiera nadie más.'), 'el tablero marca dos, y ella se entera ahí');
  // en el capítulo 2 el capitán dijo que no había nadie más fuera de la lista: aquí se descubre
  ok(dijo(intro, 'Se lo preguntamos el primer día, capitán.') && dijo(intro, 'Quiroga: Les dije que no.') && dijo(intro, 'Subió a bordo ya dormido.') && dijo(intro, 'Todos pierden medio punto de lealtad al capitán.') && !dijo(intro, '¿Otro más?'), 'y el capitán mintió');
  ok(dijo(dichos(g, 'final'), 'Duarte: Esa bodega no tiene refrigeración.') && dijo(dichos(g, 'final'), 'El capitán no levanta la vista del plato.'), 'y Duarte desmiente la refrigeración');
  ok(dijo(dichos(g, 'fondo'), 'Amparo: Aquí estaba la mía.') && dichos(g, 'despierta_amparo') === null && !dijo(dichos(g, 'pasillo'), 'Amparo: Un pasillo. Bien.') && dijo(dichos(g, 'final'), 'Amparo: Hay caldo.'), 'al fondo de la galería está el hueco de su cuna: la subió el riel');
  e.por = { duarte: 'amparo', lucio: 'duarte' };
  ok(dijo(dichos(de(e), 'despierta_duarte'), 'Amparo: Nos abordaron. Yo curo, que no es lo mío'), 'y cuenta lo que vio ella, no lo que le contaron');
  e.tropa.amparo = 'dormida';
  ok(String(de(e).hechos.nuevos) === 'duarte,amparo,lucio' && dichos(de(e), 'despierta_amparo') !== null, 'si no la subieron, está en su cuna');
  e.tropa.amparo = 'muerta';
  ok(String(de(e).hechos.nuevos) === 'duarte,lucio' && dichos(de(e), 'despierta_amparo') === null && !dijo(dichos(de(e), 'final'), 'Amparo:'), 'y si murió, no aparece');
  // la pared del fondo no da a ninguna puerta
  e = nuevo();
  g = de(e);
  ok(dijo(dichos(g, 'deposito'), 'Duarte: Entraron por este lado y llegaron hasta donde pudieron.') && !dijo(dichos(g, 'deposito'), 'puerta') && !dijo(dichos(g, 'final'), 'sello'), 'el enjambre llegó hasta una pared que no pudo tirar');
  // las dos maneras de pasar el depósito, al lado del control de la calefacción
  e = nuevo();
  g = de(e);
  let entrada = dichos(g, 'entrada');
  ok(dijo(entrada, 'Duarte: Ese control es la calefacción del depósito.') && dijo(entrada, 'Lucio: Entonces conviene pelear aquí') && dijo(entrada, 'yo cubro con el escudo') && dijo(entrada, 'Amparo: Y cuando se amontonen, una carga.') && dijo(entrada, 'O no encendemos nada.') && dijo(entrada, 'El día que algo los caliente, suben por nosotros.'), `en la entrada se dicen las dos maneras: ${entrada}`);
  ok(dijo(dichos(g, 'calefaccion'), 'Están despertando. Todos.') && dichos(g, 'montacargas') === null, 'y si se enciende, despiertan todos; el montacargas no calienta nada');
  e.nuevos.duarte = 'luego'; e.nuevos.lucio = 'luego';
  entrada = dichos(de(e), 'entrada');
  ok(dijo(entrada, 'Este control es la calefacción del depósito.') && !dijo(entrada, 'Duarte:') && !dijo(entrada, 'escudo') && dijo(entrada, 'Entonces conviene pelear aquí'), `sin Duarte ni Lucio lo dicen otros, y del escudo no se habla: ${entrada}`);
  // quien despierta al final falta en el camino
  e = nuevo(); e.nuevos.duarte = 'luego';
  g = de(e);
  ok(dijo(dichos(g, 'galeria'), 'Hay que dar la vuelta.') && !dijo(dichos(g, 'galeria'), 'Duarte:') && g.bloques.findIndex(b => b.id === 'despierta_duarte') > g.bloques.findIndex(b => b.id === 'deposito'), 'si a Duarte lo despiertan al final, en la galería no está');

  let armadas = 0;
  const A = AJUSTES.helada, E = ESTADOS.helada, seis = Object.keys(e.seis), tropa = Object.keys(e.tropa), cunas = Object.keys(e.nuevos);
  const todos = [...seis, ...tropa, ...cunas, 'vera'];
  for (let m = 0; m < 4 ** 6 * 216; m += 401) {
    const x = nuevo();
    seis.forEach((id, k) => { x.seis[id] = E.seis[Math.floor(m / 4 ** k) % 4]; });
    tropa.forEach((id, k) => { x.tropa[id] = E.tropa[Math.floor(m / (4 ** 6 * 6 ** k)) % 6]; });
    cunas.forEach((id, k) => { x.nuevos[id] = E.nuevos[Math.floor(m / 3 ** k) % 3]; });
    x.relevos.vera = E.relevos[m % E.relevos.length];
    [...cunas, ...tropa].forEach((id, k) => { x.por[id] = todos[(m + k * 3) % todos.length]; });
    x.bajan = [todos[m % todos.length], todos[(m + 5) % todos.length], todos[(m + 3) % todos.length]];
    Object.keys(A).forEach((k, i) => { x[k] = A[k][(m + i * 5 + Math.floor(m / 7)) % A[k].length]; });
    try {
      const gx = de(x);
      exclusivas(gx);
      if (gx.bloques.some(b => !b)) { ok(false, `falta una escena con ${JSON.stringify(x)}`); break; }
      if (gx.bloques.some(b => b.tipo === 'escena' && b.ocurre && b.lineas.some(l => l.dicha && ((l.texto || '') + (l.nota || '') + (l.opciones || []).map(o => o.text).join('')).match(/[{}]|undefined/)))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      const duerme = tropa.filter(id => x.tropa[id] === 'dormida' && !cunas.includes(id));
      if (gx.bloques.some(b => b.ocurre && b.lineas?.some(l => l.dicha && duerme.includes(l.quien)))) { ok(false, `habla alguien que duerme con ${JSON.stringify(x)}`); break; }
      const arriba = gx.hechos.arriba;
      if (gx.bloques.some(b => b.ocurre && b.momento === 'asedio' && b.lineas?.some(l => l.dicha && l.quien && (arriba.includes(l.quien) || gx.hechos.bajas.includes(l.quien))))) { ok(false, `abajo habla quien no está con ${JSON.stringify(x)}`); break; }
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.stack}`); break; }
  }
  ok(armadas > 2000, `se arman ${armadas} partidas del capítulo 7 sin que nada reviente`);
}

// --- el capítulo 8: los mismos casos que revisan godot/tests/sacudida.gd y vuelcos.gd ---
{
  const nuevo = () => estadoInicial(DATOS).sacudida;
  const de = e => guion(DATOS, 'sacudida', e);
  const con = f => { const e = nuevo(); f(e); return de(e); };
  const ocurre = (g, id) => !!g.bloques.find(b => b.id === id && b.tipo === 'escena')?.ocurre;
  const ultima = (g, id) => g.bloques.find(b => b.id === id && b.tipo === 'caida')?.ultima;
  const caen = (e, ids) => ids.forEach(id => { if (id in e.seis) e.seis[id] = 'antes'; else if (id in e.relevos) e.relevos[id] = 'antes'; else e.tropa[id] = 'muerta'; });
  const SEIS = Object.keys(nuevo().seis), TROPA = Object.keys(nuevo().tropa);

  // con todos
  let g = de(nuevo());
  let d = dichos(g, 'intro');
  ok(dijo(d, 'Vera: Esto es todo lo que queda en la despensa: tres cajas de comida.') && dijo(d, 'La mesa se va de costado') && dijo(d, 'en cuatro racimos'), 'la mesa, y el vuelco');
  ok(dijo(d, 'El capitán deja el vaso y apoya las dos manos en la mesa.') && dijo(d, 'Lo que llevamos en la bodega…'), 'lo interrumpe justo antes de contestar');
  ok(dijo(d, 'Ibarra: Voy al control.') && dijo(d, 'tiene una compuerta de carga') && dijo(d, 'todos a una agarradera') && dijo(d, 'Cuiden a quien esté en el control de la gravedad.'), 'y cómo se sale de esta');
  ok(dijo(dichos(g, 'compuerta'), 'Ibarra: Avísenme cuándo la quieren abajo'), 'Ibarra está en el control cuando se abre la primera');
  d = dichos(g, 'racimo');
  ok(dijo(d, 'El racimo se desprende entero') && dijo(d, 'Abra la bodega y que se lo lleven.') && dijo(d, 'Quiroga: No.'), 'se suelta el primero, y el capitán no abre la bodega');
  ok(dijo(d, 'Por lo menos esta vez no nos está mintiendo.') && g.hechos.cambios.bodega.maidana === -1 && g.hechos.cambios.bodega.noemi === 1, 'lo que admite mueve la lealtad');
  ok(dijo(dichos(g, 'libre'), 'Ibarra: Todavía no. Los motores están a fondo'), 'el último: la nave está por arrancar');
  d = dichos(g, 'final');
  ok(dijo(d, 'Ibarra: Pudo haberme soltado, capitán.') && dijo(d, 'Quiroga: Sí, y nadie se habría enterado.') && dijo(d, 'está el planeta que habían visto'), 'el capitán sostuvo a Ibarra, y adelante está el planeta');
  ok(g.hechos.racimos === 4 && g.hechos.libres && !ocurre(g, 'perdido'), 'cuatro racimos, y no se perdió a nadie');
  ok(con(e => { e.sostiene = 'nadie'; }).hechos.lealtad.ibarra === g.hechos.lealtad.ibarra - 2, 'que lo sostenga el capitán suma dos puntos');

  // lo que contesta de la bodega
  g = con(e => { e.bodega = 'orden'; });
  ok(dijo(dichos(g, 'racimo'), 'es una orden. El que la toque responde ante mí.') && dijo(dichos(g, 'racimo'), 'Maidana: Ya lo oyeron.') && g.hechos.cambios.bodega.maidana === 1 && g.hechos.cambios.bodega.greta === -1, 'si da una orden');
  g = con(e => { e.bodega = 'mentira'; });
  ok(dijo(dichos(g, 'racimo'), 'Son animales, no buscan nada.') && dijo(dichos(g, 'racimo'), 'Greta: Hace meses que arreglo lo que rompen') && g.hechos.cambios.bodega.greta === -2, 'si miente, Greta lo sabe');
  g = con(e => { e.bodega = 'mentira'; caen(e, ['greta']); });
  ok(dijo(dichos(g, 'racimo'), 'Duarte: Un animal que no busca nada'), 'sin Greta, lo sabe Duarte');

  // sin el capitán
  g = con(e => caen(e, ['quiroga']));
  ok(dijo(dichos(g, 'racimo'), 'Lucio saca el sobre') && dijo(dichos(g, 'racimo'), 'Lucio: La bodega no se abre.') && !dijo(dichos(g, 'racimo'), 'Quiroga:'), 'sin el capitán, lo prohíbe Lucio, que abre el sobre');
  ok(dijo(dichos(g, 'final'), 'Ibarra: Entonces mañana vamos a tener un problema, Lucio.') && !Object.keys(g.hechos.cambios).length, 'y a nadie le cambia la lealtad');
  g = con(e => caen(e, ['quiroga', 'lucio']));
  ok(dijo(dichos(g, 'racimo'), 'Si supiera cómo abrirla') && dijo(dichos(g, 'racimo'), 'no le dijo a nadie cómo') && !dijo(dichos(g, 'racimo'), 'Lucio'), 'sin ninguno de los dos, nadie sabe cómo abrirla');

  // uno solo
  g = con(e => { caen(e, [...SEIS.filter(id => id !== 'quiroga'), ...TROPA, 'vera']); e.piloto = 'quiroga'; });
  ok(g.hechos.solo && g.hechos.racimos === 2 && dijo(dichos(g, 'intro'), 'Quiroga: Bitácora del capitán.') && dijo(dichos(g, 'racimo'), 'Yo sé qué es lo que quieren') && dijo(dichos(g, 'final'), 'Corrijo el rumbo.'), 'el capitán solo');
  ok(g.bloques.every(b => !b.ocurre || !b.lineas?.some(l => l.dicha && l.quien && l.quien !== 'quiroga')), 'y no habla nadie más');

  // Ibarra preso, o muerto
  g = con(e => { e.preso = true; });
  ok(dijo(dichos(g, 'intro'), 'La única silla vacía es la de Ibarra') && dijo(dichos(g, 'intro'), 'Abran el calabozo.') && dijo(dichos(g, 'intro'), 'Ibarra: Cada vez que la nave se rompe'), 'a Ibarra lo sueltan para esto');
  g = con(e => { caen(e, ['ibarra']); e.piloto = 'nadie'; });
  ok(dijo(dichos(g, 'intro'), 'Cualquiera de nosotros puede elegir para qué lado') && !dijo(dichos(g, 'compuerta'), 'Avísenme') && !dijo(dichos(g, 'final'), 'Ibarra:'), 'sin Ibarra, el control lo toma cualquiera');

  // quien no llega a agarrarse
  g = con(e => { e.seis.nico = 'espacio'; });
  ok(dijo(dichos(g, 'perdido'), 'Nico sale de la nave por la compuerta.') && ultima(g, 'nico') === '¡Dante! ¡Dante, no llego!' && dijo(dichos(g, 'final'), 'Cayó Nico.'), 'Nico sale por una compuerta');
  ok(ultima(con(e => { e.seis.nico = 'espacio'; e.tropa.dante = 'muerta'; }), 'nico') === 'Estaba agarrado… creí que estaba agarrado.', 'y si Dante ya no está, no lo llama');
  g = con(e => { e.tropa.robles = 'caida'; });
  ok(dijo(dichos(g, 'perdido'), 'Robles no se levanta.') && !dijo(dichos(g, 'final'), 'Robles:'), 'a Robles lo mata la caída');
  g = con(e => { e.seis.noemi = 'final'; });
  ok(!ocurre(g, 'perdido') && ultima(g, 'noemi') === 'No vengan a buscarme. Es una orden médica.' && dijo(dichos(g, 'final'), 'Cayó Noemí.'), 'y a Noemí se la lleva la pared del fondo');
  g = con(e => { e.sueltan = 2; });
  ok(!g.hechos.libres && !ocurre(g, 'libre') && !ocurre(g, 'final'), 'si quedan racimos, no hay final');
  g = con(e => { e.sueltan = 0; });
  ok(!ocurre(g, 'racimo') && !g.hechos.discuten, 'y sin soltar ninguno, no vuelve la pregunta');
  ok(!JSON.stringify(DATOS).match(/\b(sierra|sellos? (cortado|de la bodega))\b/i), 'de la sierra y del sello no queda nada');

  let armadas = 0;
  const A = AJUSTES.sacudida, E = ESTADOS.sacudida;
  let semilla = 29;
  const azar = () => (semilla = (semilla * 1103515245 + 12345) % 2147483648) / 2147483648;
  const uno = a => a[Math.floor(azar() * a.length)];
  for (let n = 0; n < 2400; n++) {
    const x = nuevo(), p = uno([0, .2, .5, .8]);
    for (const id of SEIS) x.seis[id] = azar() < p ? 'vivo' : uno(E.seis);
    for (const id of TROPA) x.tropa[id] = azar() < p ? 'despierta' : uno(E.tropa);
    x.relevos.vera = uno(E.relevos);
    for (const k in A) x[k] = uno(A[k]);
    try {
      const gx = de(x);
      exclusivas(gx);
      if (gx.bloques.some(b => !b)) { ok(false, `falta una escena con ${JSON.stringify(x)}`); break; }
      if (gx.bloques.some(b => b.tipo === 'escena' && b.ocurre && b.lineas.some(l => l.dicha && ((l.texto || '') + (l.nota || '') + (l.opciones || []).map(o => o.text).join('')).match(/[{}]|undefined/)))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      const faltan = [...gx.hechos.bajas, ...gx.hechos.duermen];
      if (gx.bloques.some(b => b.ocurre && b.lineas?.some(l => l.dicha && faltan.includes(l.quien)))) { ok(false, `habla quien no está con ${JSON.stringify(x)}`); break; }
      if (gx.hechos.sueltan > gx.hechos.racimos) { ok(false, `cuentas mal hechas con ${JSON.stringify(x)}`); break; }
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.stack}`); break; }
  }
  ok(armadas === 2400, `se arman ${armadas} partidas del capítulo 8 sin que nada reviente`);
}

// --- el capítulo 9: los mismos casos que revisan godot/tests/motin.gd y bandos.gd ---
{
  const nuevo = () => estadoInicial(DATOS).motin;
  const de = e => guion(DATOS, 'motin', e);
  const con = f => { const e = nuevo(); f(e); return de(e); };
  const ocurre = (g, id) => !!g.bloques.find(b => b.id === id)?.ocurre;
  const caen = (e, ids, como) => ids.forEach(id => { if (id in e.seis) e.seis[id] = como || 'antes'; else if (id in e.relevos) e.relevos[id] = como || 'antes'; else e.tropa[id] = como || 'muerta'; });
  const SEIS = Object.keys(nuevo().seis), TROPA = Object.keys(nuevo().tropa);
  const por = (g, id) => `${g.hechos.reparto[id]?.lado} ${g.hechos.reparto[id]?.por}`;

  // con todos, y la verdad: cada uno elige por lo que cree
  let g = de(nuevo()), d = dichos(g, 'intro');
  ok(dijo(d, 'Ibarra: Capitán. Abra la bóveda.') && dijo(d, 'Quiroga: No.') && dijo(d, 'mantener encendido'), 'Ibarra pide que se abra, con los registros en la mano');
  ok(dijo(d, 'Lucio: Hice la cuenta.') && dijo(d, 'Lucio: Con dos.'), 'Lucio hizo la cuenta, y ya lo sabía');
  ok(dijo(d, 'Somos la carnada') && dijo(d, 'El timón está en el puente'), 'la verdad, y el timón');
  ok(g.hechos.modo === 'timon' && g.hechos.mision.join() === 'quiroga,maidana,noemi,greta,lucio,robles,amparo' && g.hechos.planeta.join() === 'ibarra,nico,dante,clara,duarte', 'quién va con quién, si se dice la verdad');
  ok(por(g, 'nico') === 'planeta dante_vive' && por(g, 'maidana') === 'mision causa' && por(g, 'amparo') === 'mision baliza' && por(g, 'greta') === 'mision cuenta' && por(g, 'clara') === 'planeta carnada', 'y por qué');
  const b = con(e => { e.desconfian = SEIS.concat(TROPA); });
  ok(JSON.stringify(b.hechos.reparto) === JSON.stringify(g.hechos.reparto), 'la confianza en el capitán no cuenta si se dice la verdad');

  // y si se calla, cuenta solo eso
  g = con(e => { e.respuesta = 'calla'; });
  ok(g.hechos.modo === 'boveda' && por(g, 'maidana') === 'mision confia' && g.hechos.planeta.includes('ibarra'), 'si se calla, se pelea por la bóveda');
  ok(!dijo(dichos(g, 'intro'), 'baliza. Llama al enjambre'), 'y no dice lo que hay adentro');
  g = con(e => { e.respuesta = 'calla'; e.desconfian = ['maidana']; });
  ok(por(g, 'maidana') === 'planeta desconfia', 'quien no confía se va, aunque crea en la misión');
  g = con(e => { e.respuesta = 'calla'; e.previa = 'alta'; });
  ok(g.hechos.modo === 'hablar' && g.hechos.planeta.join() === 'ibarra' && dijo(dichos(g, 'final'), 'Quiroga: Ibarra. Deje eso un momento.'), 'si todos confían no hay motín: Ibarra va solo, y hay que hablar con él');
  ok(!ocurre(g, 'cruces') && g.hechos.gana === 'nadie' && g.hechos.entran.length === 12, 'sin pelea entre ellos, entran todos');
  g = con(e => { e.respuesta = 'calla'; e.previa = 'alta'; e.charla = 'tarde'; });
  ok(dijo(dichos(g, 'final'), 'Ibarra murió con la mano en la cerradura.') && dijo(dichos(g, 'final'), 'Quiroga: Nunca le contesté.') && !g.hechos.entran.includes('ibarra'), 'o se llega tarde');

  // los motivos dependen de lo que pasó
  ok(por(con(e => { e.tropa.dante = 'muerta'; }), 'nico') === 'mision dante_murio' && por(con(e => { e.seis.nico = 'antes'; }), 'dante') === 'mision nico_murio', 'si uno de los hermanos murió, el otro se queda');
  g = con(e => { e.antesala = true; e.tropa.robles = 'antesala'; });
  ok(por(g, 'maidana') === 'planeta antesala' && dijo(dichos(g, 'intro'), 'Se cancelaba con la tarjeta del capitán') && dijo(dichos(g, 'intro'), 'Maidana: Por esa baliza me quedaría. Por usted, ya no. Robles, del otro lado'), 'Maidana se va solo por la antesala');
  ok(por(con(e => { e.antesala = true; e.tropa.robles = 'antesala'; e.pruebas = 0; }), 'maidana') === 'mision causa', 'y solo si se sabe');
  ok(por(con(e => caen(e, ['greta', 'maidana', 'robles', 'dante'])), 'noemi') === 'planeta muertos', 'con cuatro muertos, Noemí quiere bajar');
  ok(por(con(e => { e.seis.noemi = 'antes'; }), 'duarte') === 'mision deuda' && por(con(e => { e.saco = 'greta'; }), 'duarte') === 'planeta contrato', 'Duarte le debe algo a quien lo despertó, si murió');
  ok(por(con(e => { e.pruebas = 4; }), 'clara') === 'mision pruebas', 'con los cuatro registros, a Clara le cierra todo');
  ok(con(e => { e.tropa.clara = 'muerta'; }).hechos.reparto.vera?.por === 'puesto', 'sin Clara, Vera toma partido');
  ok(por(con(e => { caen(e, ['greta', 'nico']); e.despensa = 0; }), 'lucio') === 'planeta cuenta' && por(con(e => { caen(e, ['greta']); e.despensa = 0; }), 'lucio') === 'mision causa', 'a Lucio solo lo mueve la cuenta: sin comida, ni Greta, ni Nico');

  // quién encabeza cada lado
  g = con(e => { e.seis.ibarra = 'antes'; e.respuesta = 'calla'; });
  ok(g.hechos.contra.despues === 'clara' && g.hechos.modo === 'boveda' && !dijo(dichos(g, 'intro'), 'Ibarra:'), 'sin Ibarra, lo encabeza quien menos confía en el capitán');
  g = con(e => caen(e, ['quiroga']));
  ok(g.hechos.manda === 'lucio' && g.hechos.contra.antes === 'ibarra' && !dijo(dichos(g, 'intro'), 'Quiroga:'), 'sin el capitán, es Lucio quien no quiere abrir');
  g = con(e => caen(e, ['quiroga', 'lucio']));
  ok(g.hechos.modo === 'abrir' && g.hechos.respuesta === '' && g.hechos.destinos.join() === 'sigue,baja', 'sin ninguno de los dos no hay motín: se decide qué se hace con ella');
  ok(g.bloques.every(x => !x.lineas?.some(l => l.dicha && ['quiroga', 'lucio'].includes(l.quien))), 'y ninguno de los dos habla');
  g = con(e => caen(e, [...SEIS.filter(id => id !== 'quiroga'), ...TROPA, 'vera']));
  ok(g.hechos.modo === 'abrir' && g.hechos.entran.join() === 'quiroga' && dijo(dichos(g, 'mira_baliza'), 'Murieron todos, y sigue encendida.'), 'el capitán solo entra solo');
  g = con(e => { e.preso = true; });
  ok(dijo(dichos(g, 'intro'), 'calabozo'), 'a Ibarra preso lo traen a la mesa');

  // al cruzarse
  g = de(nuevo());
  ok(ocurre(g, 'cruces') && dijo(dichos(g, 'cruces'), 'Ibarra: Todavía puede venir con nosotros.') && dijo(dichos(g, 'cruces'), 'Maidana: Vuelve atrás, chico.'), 'lo que se dicen cuando se pegan');
  ok(!dijo(dichos(con(e => { e.respuesta = 'calla'; }), 'cruces'), 'Todavía puede venir con nosotros.'), 'y es otra cosa si el capitán se calló');
  for (const r of AJUSTES.motin.respuesta) ok(con(e => { e.tropa.dante = 'muerta'; e.respuesta = r; }).bloques.find(x => x.id === 'cruces').lineas.every(l => l.quien !== 'dante'), 'nadie se cruza con quien ya no está');

  // a la mesa llegan solo dos: es un duelo, y nadie les habla en plural
  const solos = [...SEIS.filter(id => id !== 'quiroga' && id !== 'ibarra'), ...TROPA, 'vera'];
  for (const r of AJUSTES.motin.respuesta) for (const f of ['reducido', 'llegan', 'nadie']) {
    for (const x of ['perdona', 'baliza', 'encierra', 'espacio']) {
      const d = con(e => { caen(e, solos); e.respuesta = r; e.fin = f; e.destino = x; });
      const t = d.bloques.filter(b => b.ocurre && b.lineas).flatMap(b => b.lineas.filter(l => l.dicha).map(l => l.texto || ''));
      ok(d.hechos.duelo && d.hechos.modo === (r === 'verdad' ? 'timon' : 'boveda') && d.hechos.fin === (f === 'reducido' ? 'reducido' : 'nadie') && d.hechos.caidos.length === 1, `duelo, ${r}, ${f}: termina cuando cae uno`);
      const mal = t.filter(l => /los demás|Átense|No se muevan|Caminen|Entre varios|con nosotros|Todos, a su puesto|venga conmigo|Bajan todos|Levantan a|Pregúntenle/.test(l));
      ok(mal.length === 0, `duelo, ${r}, ${f}, ${x}: nadie habla de los demás (${mal.join(' / ')})`);
    }
  }
  ok(!con(e => caen(e, solos.filter(id => id !== 'vera' && id !== 'clara').concat('ibarra'))).hechos.duelo, 'con Vera mirando desde la puerta no es un duelo');

  // los que caen
  g = de(nuevo());
  ok(!ocurre(g, 'caido') && !ocurre(g, 'comido') && g.hechos.fin === 'reducido' && g.hechos.como.ibarra === 'cae', 'cuando cae quien los encabeza, termina');
  g = con(e => { e.seis.nico = 'cae'; });
  ok(ocurre(g, 'caido') && !ocurre(g, 'mordido') && g.hechos.entran.includes('nico'), 'quien queda en el suelo se levanta al final');
  g = con(e => { e.seis.nico = 'comido'; });
  ok(ocurre(g, 'mordido') && ocurre(g, 'comido') && !g.hechos.entran.includes('nico'), 'salvo que lo encuentre el enjambre');
  g = con(e => { e.seis.greta = 'rematado'; });
  ok(!ocurre(g, 'rematado') && g.hechos.como.greta === 'cae', 'si se dijo la verdad, nadie remata a nadie');
  g = con(e => { e.seis.maidana = 'rematado'; e.respuesta = 'calla'; });
  ok(ocurre(g, 'rematado') && g.hechos.reparto[g.hechos.remata.maidana].lado === 'planeta', 'si se calló, lo puede rematar alguien del otro lado');

  // los finales, y quiénes ven la baliza
  g = con(e => { e.respuesta = 'calla'; });
  ok(g.hechos.entran.join() === 'quiroga' && dijo(dichos(g, 'final'), 'baja a la bóveda sin avisarle a nadie') && dijo(dichos(g, 'mira_baliza'), 'sale, y vuelve a cerrar'), 'si se calló y ganó, entra solo, y nadie se entera');
  g = con(e => { e.respuesta = 'calla'; e.seis.quiroga = 'comido'; });
  ok(!g.hechos.conManda && g.hechos.entran.length > 5 && dijo(dichos(g, 'mira_baliza'), 'Quiroga murió para que siguiera encendida.'), 'si además murió, ya no hay quien guarde el secreto');
  for (const [x, quien] of [['perdona', true], ['encierra', false], ['espacio', false]]) {
    g = con(e => { e.destino = x; });
    ok(g.hechos.entran.includes('ibarra') === quien && g.hechos.destino === x, `gana el capitán, y a Ibarra: ${x}`);
  }
  g = con(e => { e.fin = 'llegan'; e.destino = 'baliza'; });
  ok(g.hechos.gana === 'planeta' && g.hechos.razon === 'timon' && g.hechos.entran[0] === 'ibarra' && g.hechos.entran.length === 12, 'si gana Ibarra, la ven todos');
  ok(g.hechos.guardianes.join() === 'maidana,robles,amparo' && dijo(dichos(g, 'mira_baliza'), 'Maidana'), 'y hay quien se queda a cuidarla con el capitán');
  g = con(e => { e.fin = 'nadie'; });
  ok(g.hechos.razon === 'nadie' && g.hechos.gana === 'planeta' && ocurre(g, 'caido'), 'o porque del otro lado no queda nadie en pie');
  ok(ocurre(g, 'adentro') && ['placa', 'carga', 'rumbo', 'enjambre', 'baliza'].every(x => ocurre(g, `mira_${x}`)), 'y en la bóveda se puede mirar todo');

  let armadas = 0;
  const A = AJUSTES.motin, E = ESTADOS.motin;
  let semilla = 41;
  const azar = () => (semilla = (semilla * 1103515245 + 12345) % 2147483648) / 2147483648;
  const uno = a => a[Math.floor(azar() * a.length)];
  const vistos = new Set();
  for (let n = 0; n < 2400; n++) {
    const x = nuevo(), p = uno([0, .2, .5, .8]);
    for (const id of SEIS) x.seis[id] = azar() < p ? 'vivo' : uno(E.seis);
    for (const id of TROPA) x.tropa[id] = azar() < p ? 'despierta' : uno(E.tropa);
    x.relevos.vera = uno(E.relevos);
    for (const k in A) x[k] = uno(A[k]);
    x.desconfian = [...SEIS, ...TROPA].filter(() => azar() < .2);
    try {
      const gx = de(x), hx = gx.hechos;
      exclusivas(gx);
      if (gx.bloques.some(y => !y)) { ok(false, `falta una escena con ${JSON.stringify(x)}`); break; }
      if (gx.bloques.some(y => y.tipo === 'escena' && y.ocurre && y.lineas.some(l => l.dicha && ((l.texto || '') + (l.titulo || '') + (l.nota || '') + (l.opciones || []).map(o => o.name + o.text).join('')).match(/[{}]|undefined/)))) { ok(false, `queda un dato sin completar con ${JSON.stringify(x)}`); break; }
      const faltan = [...hx.bajas, ...hx.duermen];
      if (gx.bloques.some(y => y.ocurre && y.lineas?.some(l => l.dicha && faltan.includes(l.quien)))) { ok(false, `habla quien no está con ${JSON.stringify(x)}`); break; }
      if (gx.bloques.some(y => y.ocurre && y.momento === 'final' && y.lineas?.some(l => l.dicha && hx.murieron.includes(l.quien)))) { ok(false, `habla quien murió en la pelea con ${JSON.stringify(x)}`); break; }
      if (gx.bloques.some(y => y.ocurre && y.boveda && !y.lineas.some(l => l.dicha && l.texto))) { ok(false, `en la bóveda no se dice nada con ${JSON.stringify(x)}`); break; }
      if (hx.aBordo.length && !hx.pierde && !hx.entran.length) { ok(false, `no entra nadie en la bóveda con ${JSON.stringify(x)}`); break; }
      if (Object.entries(hx.remata).some(([a, b2]) => [a, b2].sort().join() === 'dante,nico' || hx.reparto[a].lado === hx.reparto[b2].lado)) { ok(false, `remata quien no debe con ${JSON.stringify(x)}`); break; }
      vistos.add(`${hx.modo} ${hx.gana}`);
      armadas++;
    } catch (err) { ok(false, `revienta con ${JSON.stringify(x)}: ${err.stack}`); break; }
  }
  ok(armadas === 2400 && vistos.size === 6, `se arman ${armadas} partidas del capítulo 9 sin que nada reviente, y salen los ${vistos.size} finales`);
}

// --- con cualquier elenco: nadie se contesta solo, ni le habla a quien ya no está ---
{
  let semilla = 11;
  const azar = () => (semilla = (semilla * 1103515245 + 12345) % 2147483648) / 2147483648;
  const uno = a => a[Math.floor(azar() * a.length)];
  // preguntas que no esperan respuesta: las dice quien sigue hablando
  const RETORICAS = ['¿Y si es por mí?', 'te apura, ¿no?', '¿quién me debe el sueldo?', '¿Se soltó de verdad?', '¿Dónde estamos en esa cuenta?'];
  const nombres = Object.entries(DATOS.elenco).map(([id, x]) => [x.nombre, id]);
  const malas = new Set();
  let dichas = 0;
  for (const cap of DATOS.capitulos.map(c => c.id)) for (let n = 0; n < 500; n++) {
    const e = estadoInicial(DATOS)[cap], E = ESTADOS[cap], A = AJUSTES[cap] || {}, p = uno([.15, .3, .5, .8]);
    for (const id in e.seis) e.seis[id] = azar() < p ? 'vivo' : cap === 'nave1' ? 'cae' : azar() < .7 ? 'antes' : uno(E.seis);
    for (const id in e.tropa) if (cap !== 'nave2') e.tropa[id] = azar() < p ? 'despierta' : uno(E.tropa);
    for (const id in e.nuevos || {}) e.nuevos[id] = azar() < .7 ? 'vivo' : uno(E.nuevos);
    for (const id in e.relevos || {}) e.relevos[id] = azar() < .7 ? 'vivo' : uno(E.relevos);
    for (const k in A) if (azar() < .6) e[k] = uno(A[k]);
    if (!Object.values(e.seis).includes('vivo')) e.seis.quiroga = 'vivo';
    for (const b of guion(DATOS, cap, e).bloques) {
      if (b.tipo !== 'escena' || !b.ocurre) continue;
      const L = b.lineas.filter(l => l.dicha && (l.texto || l.tipo === 'decision'));
      const hablan = new Set(L.map(l => l.quien));
      dichas += L.length;
      L.forEach((l, i) => {
        if (!l.quien || l.tipo === 'decision') return;
        const t = l.texto, sigue = L[i + 1];
        if (/\{|undefined|NaN/.test(t)) malas.add(`${cap}/${b.id}: sin completar: ${t}`);
        if (/\?$/.test(t) && sigue?.quien === l.quien && !RETORICAS.some(r => t.endsWith(r))) malas.add(`${cap}/${b.id}: ${l.quien} se contesta: ${t} // ${sigue.texto}`);
        if (/, capitán[.,?!…]|^Capitán[,.… ]/.test(t) && !hablan.has('quiroga') && e.seis.quiroga !== 'vivo' && !(cap === 'sacudida' && ['caida', 'espacio', 'final'].includes(e.seis.quiroga) && b.id !== 'final')) malas.add(`${cap}/${b.id}: le habla al capitán, que no está: ${t}`);
        if (nombres.filter(([nom]) => t.includes(nom)).length === 1) for (const [nom, id] of nombres)
          if (new RegExp(`, ${nom}[.?!…]`).test(t) && id !== l.quien && !hablan.has(id)) malas.add(`${cap}/${b.id}: le habla a ${nom}, que no está: ${t}`);
      });
    }
  }
  ok(malas.size === 0, `los diálogos tienen sentido sea quien sea que quede: ${[...malas].slice(0, 6).join('\n         ')}`);
  ok(dichas > 50000, `se leyeron ${dichas} líneas`);
}

// --- el simulador: cada línea que se dice tiene su paso, con fondo, retratos y nombre propio ---
{
  const { datos } = conCambios(DATOS, []), hay = ruta => existsSync(new URL(`../../docs/guion/${ruta}`, import.meta.url));
  for (const cap of datos.capitulos) {
    const e = estadoInicial(datos)[cap.id], g = guion(datos, cap.id, e), P = pasos(datos, cap.id, e, g);
    const dichas = g.bloques.filter(b => b.tipo === 'escena' && b.ocurre).flatMap(b => b.lineas).filter(l => l.dicha && (l.tipo === 'decision' || l.texto) && l.k).map(l => l.k);
    const pasa = new Set(P.map(p => p.k));
    ok(dichas.every(k => pasa.has(k)), `${cap.id}: todo lo que se dice pasa por la pantalla`);
    ok(P.at(-1).tipo === 'fin' && P[0].tipo === 'rotulo', `${cap.id}: empieza por el título de la escena y termina en el final`);
    ok(new Set(P.map(p => p.id)).size === P.length, `${cap.id}: cada paso tiene su nombre`);
    const faltan = new Set(P.flatMap(p => [!hay(`fondos/${p.ve.fondo}.webp`) && p.ve.fondo, ...p.ve.caras.map(c => c && !hay(`retratos/grande/${c}.webp`) && c)]).filter(Boolean));
    ok(!faltan.size, `${cap.id}: están todos los fondos y los retratos (${[...faltan]})`);
    ok(P.every(p => p.ve.habla < 0 || p.ve.caras[p.ve.habla]), `${cap.id}: quien habla tiene su retrato encendido`);
    ok(hay(`fondos/${PORTADA[cap.id]}.webp`), `${cap.id}: tiene foto en la primera pantalla`);
  }
  // si la partida cambia, se sigue mirando la misma línea
  const e = estadoInicial(datos).nave3, antes = pasos(datos, 'nave3', e, guion(datos, 'nave3', e)), i = antes.findIndex(p => p.texto?.startsWith('La sala trasera sellada'));
  e.seis.nico = 'antes';
  const luego = pasos(datos, 'nave3', e, guion(datos, 'nave3', e));
  ok(i > 0 && luego[reubicar(luego, antes[i], antes)].k === antes[i].k, 'al cambiar la partida se sigue en la misma línea');
}

// --- el simulador: armar la partida en que se dice una línea ---
{
  const { datos, textos } = conCambios(DATOS, []);
  for (const [capId, texto] of [['nave1', 'Sabía que esto iba a ir a más'], ['nave1', 'No pienso salir de esta nave'], ['nave2', '¿Y ahora? ¿Seguimos igual'], ['nave3', 'Tú no. Mira qué silla'], ['helada', 'Nos abordaron. El capitán murió.'], ['motin', 'Dígame una palabra, una sola']]) {
    const t = [...textos.values()].find(x => x.cap === capId && x.obj.text?.startsWith(texto));
    const x = t && await armar(datos, capId, estadoInicial(datos)[capId], t.k, { escena: t.escena, condiciones: t.obj.si || [], quien: [].concat(t.obj.who || []).filter(id => id in DATOS.elenco) });
    ok(x && guion(datos, capId, x).bloques.some(b => b.tipo === 'caida' ? b.ultima && b.k === t.k : b.ocurre && b.lineas.some(l => l.dicha && l.k === t.k)), `se encuentra una partida en que se dice «${texto}»`);
  }
}

// --- los cambios: se ven en el guion, se guardan y llegan al código del juego ---
{
  const { textos } = conCambios(DATOS, []), busca = (cap, inicio) => [...textos.values()].find(t => t.cap === cap && (leer(t) || t.obj.titulo || '').startsWith(inicio));
  const greta = busca('nave1', 'Greta, ingeniera.'), anotado = busca('nave1', 'Anotado. Ibarra'), junto = [...textos.values()].find(t => t.copias.length > 1), pregunta = [...textos.values()].find(t => t.cap === 'motin' && t.obj.elige === 'respuesta');
  const edita = cambioDe(greta, { campos: { text: "El casco cruje. Y 'aguanta'." } }, 1), quita = cambioDe(anotado, { quita: true }, 2), nueva = lineaNueva(greta, 'nico', 'Yo no escucho nada.', 3);
  const varias = cambioDe(junto, { campos: { text: 'Lo mismo en todos lados.' } }, 4), decide = cambioDe(pregunta, { campos: { opcion_verdad_name: 'Contarlo todo' } }, 5), nota = cambioDe(busca('nave2', 'El casco está cerrado'), { apunte: 'más seco' }, 6);
  const cambios = [edita, quita, nueva, varias, decide, nota], con = conCambios(DATOS, cambios);
  const dice = (capId, texto) => JSON.stringify(con.datos.capitulos.find(c => c.id === capId).guion).includes(texto);
  const sale = guion(con.datos, 'nave1', estadoInicial(con.datos).nave1).bloques.find(b => b.id === 'intro').lineas.filter(l => l.dicha).map(l => l.texto);
  ok(sale.includes("El casco cruje. Y 'aguanta'.") && sale.indexOf('Yo no escucho nada.') === sale.indexOf("El casco cruje. Y 'aguanta'.") + 1, 'la línea cambiada se dice, y la nueva va después');
  ok(!sale.some(x => x.startsWith('Anotado. Ibarra')), 'la línea quitada no se dice');
  ok(con.textos.get(junto.k).copias.every(o => o.text === 'Lo mismo en todos lados.'), 'lo que está escrito una vez cambia en todas las escenas');
  ok(dice('motin', 'Contarlo todo'), 'una opción de una decisión también se cambia');
  ok(cambios.every(c => con.estados.get(c.id).estado === 'puesto'), 'los cambios quedan puestos');
  ok(cambioDe({ ...greta, cambio: edita }, { campos: { text: leer(greta) } }, 7) === null, 'volver a escribir lo de antes no deja ningún cambio');
  ok(JSON.stringify(DATOS).includes('Greta, ingeniera. El motor está estable y el casco no tiene daños.'), 'los datos del juego no se tocan');
  const ida = leerCambios(enTexto(cambios, DATOS.elenco, c => c.k));
  ok(JSON.stringify(ida) === JSON.stringify(cambios), 'lo que se copia para el chat se vuelve a leer igual');
  const { archivos, puestos, sueltos } = preparar(DATOS, cambios);
  ok(puestos.length === 5 && [...archivos.keys()].sort().join() === ['helada', 'motin', 'nave1'].join(), `los cinco cambios de texto se pueden escribir en el código (${puestos.length}: ${[...archivos.keys()]})`);
  const codigo = archivos.get('nave1') || '';
  ok(codigo.includes("text: 'El casco cruje. Y \\'aguanta\\'.'") && codigo.includes("{ who: 'nico', text: 'Yo no escucho nada.' },") && !codigo.includes('Anotado. Ibarra'), 'en el código queda la línea cambiada, la nueva y no la quitada');
  ok(sueltos.length === 1 && sueltos[0][1] === 'nota: más seco', 'la nota para Claude se lista aparte');
  // todos los textos del guion se pueden encontrar en el código del juego
  const todos = [...textos.values()].filter(t => leer(t) || t.obj.titulo).map((t, n) => cambioDe(t, { campos: Object.fromEntries(camposDe(t).map(([c]) => [c, `${leer(t, c)} ·`])) }, n));
  const mal = preparar(DATOS, todos).sueltos.filter(([, que]) => !que.startsWith('dice «'));
  ok(todos.length > 2000 && !mal.length, `los ${todos.length} textos del guion se pueden cambiar desde el simulador (${mal.slice(0, 3).map(([c]) => c.k)})`);
  ok(voseo('Ustedes no tenés idea') === 'Ustedes' && !voseo('Tú no tienes idea'), 'avisa cuando se escapa el voseo');
  ok(suelta(con.datos, 'nave2', textos.get(nota.k)).texto.startsWith('El casco está cerrado'), 'una línea que no se dice se puede leer suelta');
}

console.log(`\nvisor del guion: ${cuenta} comprobaciones, ${fallas} fallas`);
process.exit(fallas ? 1 : 0);
