// Prueba del visor del guion (docs/guion/): que los datos estén al día con el guion del
// juego, que el visor conozca todas las condiciones que el guion usa y que, en unos casos
// conocidos, diga lo mismo que dice el juego (los mismos que revisa godot/tests/relevo.gd).
//   node tools/guion/prueba.mjs

import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { DATOS } from '../../docs/guion/datos.js';
import { ESCENAS, ESTADOS, estadoInicial, guion, exclusivas, hechos, motivo } from '../../docs/guion/motor.js';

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
  for (const [nombre, lineas] of Object.entries(cap.guion)) {
    ok(conocidas.has(nombre), `el visor muestra la escena ${cap.id}.${nombre}`);
    for (const l of lineas) {
      for (const cond of l.si || []) {
        let texto = '';
        try { texto = motivo(cond, DATOS); } catch (e) { texto = ''; }
        ok(texto !== '', `condición conocida: ${cond}`);
      }
      for (const id of l.who ? [].concat(l.who) : []) ok(!!DATOS.elenco[id], `habla alguien que existe: ${id}`);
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
    ok(m === 63 ? !b.ocurre : b.lineas.every(l => l.dicha), `capítulo 1, combinación ${m}: la versión ${b.version} se dice entera`);
    armadas++;
  }
  ok(armadas > 600, `se armaron ${armadas} partidas`);
}

// --- capítulo 1: las cuatro versiones del aviso ---
{
  const e = estadoInicial(DATOS);
  let g = guion(DATOS, 'nave1', e.nave1);
  ok(g.bloques.find(x => x.id === 'racha').version === 'racha' && dijo(dichos(g, 'racha'), 'Greta: Capitán, la sala está perdiendo presión'), 'con todos, avisa Greta');
  ok(Object.keys(exclusivas(g)).length === 0, 'y nada es exclusivo: cada versión dice lo mismo con otras voces');
  e.nave1.seis.greta = 'cae';
  g = guion(DATOS, 'nave1', e.nave1);
  ok(g.bloques.find(x => x.id === 'racha').version === 'rachaSinGreta' && dijo(dichos(g, 'racha'), 'Ibarra: Capitán, suena la alarma de presión'), 'sin Greta, da la alarma Ibarra');
  ok(g.bloques[0].tipo === 'caida' && g.bloques[0].id === 'greta' && g.bloques[0].ultima.includes('soplete'), 'y antes, lo último que dice Greta');
  e.nave1.seis.greta = 'vivo'; e.nave1.seis.quiroga = 'cae';
  ok(guion(DATOS, 'nave1', e.nave1).bloques.find(x => x.id === 'racha').version === 'rachaSinCapitan', 'sin el capitán, su versión');
  e.nave1.seis.greta = 'cae';
  ok(guion(DATOS, 'nave1', e.nave1).bloques.find(x => x.id === 'racha').version === 'rachaSolo', 'sin los dos, la de quien quede');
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
  ok(dijo(intro, 'Quiroga: Greta, inicie el relevo. Cápsulas uno y dos: la tropa.') && dijo(intro, 'Greta: Iniciado. Ocho minutos de deshielo.'), 'el relevo se inicia con dos cápsulas y ocho minutos');
  ok(dijo(intro, 'El ciclo completo. Si despiertan, que despierten enteros.') && dijo(intro, 'Ibarra: ¿Solo dos?') && dijo(intro, 'Ibarra: A la orden.'), 'el ciclo completo, e Ibarra pregunta por qué solo dos');
  ok(dijo(dichos(g, 'registro'), 'Greta: Cuatro minutos, no más.') && dichos(g, 'ruido') === null, 'del registro avisa Greta');
  ok(dichos(g, 'capsulas') === null && dijo(dichos(g, 'despertar'), 'Robles: Teniente Robles.') && dijo(dichos(g, 'despertar'), 'Nico: Aquí, Dante. Estoy entero.'), 'despiertan los dos');
  const fin = dichos(g, 'final');
  ok(dijo(fin, 'Greta: Las cápsulas ya están frías') && dijo(fin, 'Quiroga: La bodega. Carga para la colonia.') && !dijo(fin, 'Clara') && !dijo(fin, 'hermano'), 'al final Greta pregunta por el piso');
  // las estrellas: lo de Greta y lo de Ibarra
  ok(estrella(g, 'registro', 'está vibrando') && estrella(g, 'registro', 'Cuatro minutos') && estrella(g, 'final', 'rascando el piso'), 'lo que nota Greta lleva estrella');
  ok(estrella(g, 'intro', 'Pidamos ayuda') && estrella(g, 'intro', '¿Solo dos?') && estrella(g, 'intro', 'Me gustaría verlas'), 'los comentarios de Ibarra llevan estrella');
  ok(!estrella(g, 'intro', 'Once semanas. La orden no cambió') && !estrella(g, 'intro', '¿cuánto falta para la colonia?') && !estrella(g, 'intro', 'Una cosa más, antes de entrar') && !estrella(g, 'final', 'La bodega. Carga'), 'lo que otro diría en su lugar, no');
  ok(!estrella(g, 'intro', 'Las soldaduras son feas'), 'ni el parte del casco: sin Greta lo da Nico');
  ok(!estrella(g, 'intro', 'Movimiento en los conductos') && !estrella(g, 'intro', 'Suena la alarma'), 'ni lo que dice cualquiera, ni las acotaciones');
  const n = exclusivas(g);
  ok(n.ibarra >= 3 && n.greta >= 4 && n.robles === 2, `cuántas tiene cada uno: ${JSON.stringify(n)}`);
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
  ok(dijo(intro, 'Quiroga: Y cambia el orden del relevo.') && dijo(intro, 'Ibarra: La operadora de radio. Tal vez ella sí consiga que alguien nos escuche.'), 'sin médica cambia el orden del relevo');
  ok(g.bloques[0].lineas.filter(l => l.tipo === 'decision' && l.dicha && l.clave === 'capsulas').map(l => l.opciones[0].name).join() === 'Una sola: Clara', 'y la pregunta ofrece primero a Clara');
  ok(dijo(intro, 'Quiroga: Una sola: la operadora de radio. El infante y el teniente siguen en sus cunas.') && dijo(intro, 'Nico: ¿Mi hermano se queda dormido?') && dijo(intro, 'Cápsula tres: la operadora de radio.'), `una sola cápsula, la de Clara: ${intro}`);
  ok(dijo(intro, 'Nico: El casco está cerrado, creo.') && dijo(intro, 'autorizo la adrenalina') && dijo(intro, 'Quiroga: Inicien el relevo.'), 'Nico lleva el soplete y se autoriza la adrenalina');
  ok(dichos(g, 'registro') === null && dijo(dichos(g, 'ruido'), '¿Oyeron eso? Un golpe sordo. Vino de abajo.'), 'sin Greta se oye un ruido y nada más');
  const fin = dichos(g, 'final');
  ok(!dijo(fin, 'rascando el piso') && !dijo(fin, 'La bodega') && !dijo(fin, 'murió en esta sala'), `al final nadie pregunta por el piso, ni Nico da por muerto a Dante: ${fin}`);
  const hch = hechos(DATOS, 'nave2', e.nave2);
  ok(hch.ordenCambiado && hch.enTarima.join() === 'clara' && hch.dormidos.join() === 'dante,robles' && hch.menosEnjambre, `en la tarima, Clara; Dante y Robles siguen dormidos: ${hch.enTarima} · ${hch.dormidos}`);
  const desp = dichos(g, 'despertar');
  ok(dijo(desp, 'Clara: Clara, operadora de radio.') && dijo(desp, 'Y ya no hay médica a bordo. Va a hacer falta quien cubra.') && !dijo(desp, 'Dante') && !dijo(desp, 'Teniente Robles'), `despierta Clara, y nadie más: ${desp}`);
}

// --- capítulo 2, sin médica y nada más: el protocolo despierta a Clara y a Dante ---
{
  const e = estadoInicial(DATOS);
  e.nave2.seis.noemi = 'antes';
  const g = guion(DATOS, 'nave2', e.nave2);
  const hch = hechos(DATOS, 'nave2', e.nave2);
  const intro = dichos(g, 'intro');
  ok(!hch.seDecide && hch.ordenCambiado && hch.orden.join() === 'clara,dante,robles' && hch.enTarima.join() === 'clara,dante' && hch.dormidos.join() === 'robles' && !hch.menosEnjambre,
    `sin médica el protocolo trae a Clara y a Dante: ${hch.enTarima} · ${hch.dormidos}`);
  ok(dijo(intro, 'Quiroga: Y cambia el orden del relevo.') && dijo(intro, 'Greta, inicie el relevo. Cápsulas dos y tres: el infante y la operadora de radio.'), `la orden las nombra: ${intro}`);
  ok(dijo(intro, 'Ibarra: ¿Solo dos?') && dijo(intro, 'Quiroga: El protocolo despierta de a dos. Esta vez, quien cubre y quien pelea.') && !dijo(intro, 'Primero, quienes saben pelear.'), 'y el capitán responde otra cosa');
  ok(!g.bloques[0].lineas.some(l => l.tipo === 'decision' && l.dicha && l.clave === 'capsulas'), 'con una sola baja no se pregunta cuántas');
  const desp = dichos(g, 'despertar');
  ok(dijo(desp, 'Clara: Clara, operadora de radio.') && dijo(desp, 'Dante: ¿Dónde está Nico?') && !dijo(desp, 'Teniente Robles'), 'despiertan Clara y Dante; Robles sigue en su cuna');
  // si la médica cae durante el asedio, el orden no cambia
  const e2 = estadoInicial(DATOS);
  e2.nave2.seis.noemi = 'asedio';
  const h2 = hechos(DATOS, 'nave2', e2.nave2);
  ok(!h2.ordenCambiado && h2.enTarima.join() === 'robles,dante', 'si la médica cae en el asedio, vale el orden de siempre');
  // las tres rotas con una sola cápsula, sin médica: se nombra a la operadora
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
  ok(dijo(intro, 'Quiroga: Tres. Que traigan también la cápsula de la operadora de radio.') && dijo(intro, 'Que se corte el ciclo.') && dijo(intro, 'Noemí: Queda anotado que lo advertí.'), 'tres cápsulas y el ciclo cortado');
  ok(dijo(intro, 'Greta, inicie el relevo. Cápsulas uno, dos y tres.') && dijo(intro, 'Iniciado. Cinco minutos de deshielo.') && !dijo(intro, '¿Solo dos?'), 'el relevo se inicia con lo decidido');
  ok(dichos(g, 'registro') === null && dichos(g, 'ruido') === null, 'con el ciclo cortado nadie avisa del registro');
  const d = dichos(g, 'despertar');
  ok(dijo(d, 'Clara: Clara, operadora de radio.') && dijo(d, 'Me pesan los brazos.') && dijo(d, 'Noemí: Menos de lo que debía. Lo que le falta ya no vuelve.'), 'despierta Clara, y el ciclo cortado se nota');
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
  e.nave2.seis.nico = 'vivo'; e.nave2.tropa.dante = 'rota'; e.nave2.tropa.robles = 'rota';
  g = guion(DATOS, 'nave2', e.nave2);
  ok(dijo(dichos(g, 'capsulas'), 'Las dos cápsulas están rotas.') && dijo(dichos(g, 'capsulas'), 'Quedan tres dormidos en las cunas frías.') && dichos(g, 'despertar') === null && dichos(g, 'final') === null, 'con las dos rotas, la sala se pierde');
}

console.log(`\nvisor del guion: ${cuenta} comprobaciones, ${fallas} fallas`);
process.exit(fallas ? 1 : 0);
