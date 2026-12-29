// El guion de Cimbel según quién esté: qué líneas se dicen, quién dice cada una y cuáles
// son exclusivas de un personaje. Sigue las reglas del juego (godot/src/main.gd: scene,
// _cumple, _voz, _version, _con_datos y _con_legado). No toca la página: lo usan vista.js
// y la prueba (tools/guion/prueba.mjs).

export const SEIS = ['quiroga', 'ibarra', 'noemi', 'greta', 'maidana', 'nico'];

// Los momentos de un capítulo, en orden. Quien cae en uno falta en todos los que siguen.
export const MOMENTOS = ['antes', 'asedio', 'despertar', 'final'];

// Qué escenas tiene cada capítulo, en qué orden y cuándo ocurre cada una. Eso no está en
// el guion sino en el flujo del juego (godot/src/main.gd).
export const ESCENAS = {
  nave1: [
    { id: 'racha', titulo: 'El aviso de la primera racha', momento: 'asedio',
      cuando: 'Al empezar el turno en que va a soplar la primera racha. Después se encienden los anclajes.',
      versiones: ['racha', 'rachaSinGreta', 'rachaSinCapitan', 'rachaSolo'] }
  ],
  nave2: [
    { id: 'intro', titulo: 'Antes de entrar', momento: 'antes',
      cuando: 'Antes del nivel: el recuento en el pasillo de popa, las decisiones y la llegada a la sala de relevo.' },
    { id: 'registro', titulo: 'El registro del piso', momento: 'asedio',
      cuando: 'Al empezar el turno {avisa}, si quien puede notarlo sigue en la sala.' },
    { id: 'ruido', titulo: 'Un ruido', momento: 'asedio',
      cuando: 'Al empezar el turno {avisa}, si nadie puede notar lo que pasa bajo el registro.' },
    { id: 'capsulas', titulo: 'Todas las cápsulas rotas', momento: 'asedio',
      cuando: 'Cuando se rompe la última cápsula de la tarima. La sala se da por perdida.' },
    { id: 'despertar', titulo: 'Se abren las cápsulas', momento: 'despertar',
      cuando: 'Al terminar el deshielo, con al menos una cápsula entera.' },
    { id: 'final', titulo: 'Con la sala limpia', momento: 'final',
      cuando: 'Cuando, ya terminado el deshielo, no queda enjambre en la sala.' }
  ]
};

// Los estados posibles de cada personaje.
//   Los seis, capítulo 1:  vivo · cae (antes de la primera racha)
//   Los seis, capítulo 2:  vivo · antes (cayó en popa) · asedio (cae al empezar el asedio)
//                          · final (cae después del deshielo, antes de la última escena)
//   La tropa, capítulo 2:  despierta · rota (se rompe su cápsula) · final (despierta y cae)
export const ESTADOS = {
  nave1: { seis: ['vivo', 'cae'] },
  nave2: { seis: ['vivo', 'antes', 'asedio', 'final'], tropa: ['despierta', 'rota', 'final'] }
};

const NUMEROS = ['ninguno', 'uno', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve', 'diez'];

export function capitulo(datos, capId) {
  return datos.capitulos.find(c => c.id === capId);
}

// La partida de la que se parte: todos vivos, la sala de popa asegurada, el protocolo.
export function estadoInicial(datos) {
  const e = {};
  for (const c of datos.capitulos) {
    e[c.id] = { seis: Object.fromEntries(c.tripulacion.map(id => [id, 'vivo'])) };
    if (c.capsulas) {
      e[c.id].tropa = Object.fromEntries(c.capsulas.map(p => [p.quien, 'despierta']));
      e[c.id].perdida = false;
      e[c.id].capsulas = c.protocolo;
      e[c.id].deshielo = 'normal';
      e[c.id].senuelo = false;
    }
  }
  return e;
}

// "A", "A y B", "A, B y C" (como _lista en el juego).
export function lista(nombres) {
  if (nombres.length <= 1) return nombres[0] || '';
  return `${nombres.slice(0, -1).join(', ')} y ${nombres[nombres.length - 1]}`;
}

function mayuscula(t) {
  return t.charAt(0).toUpperCase() + t.slice(1);
}

// Lo que se deduce de un estado: quién cayó antes, cuántas cápsulas hay en la tarima, cómo
// termina la sala. e es el estado de ese capítulo.
export function hechos(datos, capId, e) {
  const cap = capitulo(datos, capId);
  const h = { cap, bajas: [], enTarima: [], rotas: [], abiertas: [], dormidos: [], salaPerdida: false, seDecide: false };
  if (!cap.capsulas) return h;
  h.bajas = cap.tripulacion.filter(id => e.seis[id] === 'antes');
  h.seDecide = h.bajas.length > 1;                    // con varias bajas se puede saltar el protocolo
  h.nCapsulas = h.seDecide ? e.capsulas : cap.protocolo;
  // sin quien el mapa nombra (la médica, caída en popa) el orden en que se traen es otro:
  // primero quien cubre
  h.ordenCambiado = !!cap.orden && e.seis[cap.orden.sin] === 'antes';
  h.orden = (h.ordenCambiado ? cap.orden.capsulas.map(id => cap.capsulas.find(p => p.id === id)) : cap.capsulas).map(p => p.quien);
  h.enTarima = h.orden.slice(0, h.nCapsulas);
  h.dormidos = h.orden.slice(h.nCapsulas);
  // con pocas cápsulas la sala entibia menos y sale menos enjambre
  h.menosEnjambre = !!cap.calor && h.nCapsulas <= cap.calor.capsulas;
  h.rotas = h.enTarima.filter(id => e.tropa[id] === 'rota');
  h.abiertas = h.enTarima.filter(id => e.tropa[id] !== 'rota');
  h.salaPerdida = h.abiertas.length === 0;
  h.turnos = cap.deshielo[e.deshielo];
  // el registro solo llega a reventar si el deshielo dura lo suficiente
  h.registroRevienta = !!cap.registro && cap.registro.revienta <= h.turnos - 1;
  return h;
}

function antesDe(momento, otro) {
  return MOMENTOS.indexOf(momento) < MOMENTOS.indexOf(otro);
}

// Quién está en la sala en un momento del capítulo, quién murió ya, y lo que se sabe de la
// partida (las condiciones que no dependen de quién esté).
export function contexto(datos, capId, e, momento) {
  const cap = capitulo(datos, capId);
  const h = hechos(datos, capId, e);
  const presentes = new Set();
  const muertos = new Set();
  for (const id of cap.tripulacion) {
    const est = e.seis[id];
    if (est === 'vivo') presentes.add(id);
    else if (est === 'cae' || est === 'antes') muertos.add(id);
    else if (antesDe(momento, est)) presentes.add(id);     // cae más adelante: todavía está
    else muertos.add(id);
  }
  for (const id of h.enTarima) {
    const est = e.tropa[id];
    if (est === 'rota') { if (momento !== 'antes') muertos.add(id); }
    else if (momento === 'despertar' || (momento === 'final' && est === 'despierta')) presentes.add(id);
    else if (momento === 'final') muertos.add(id);
  }
  const c = { cap, h, momento, presentes, muertos, flags: {}, elige: {}, decididas: {}, enTarima: h.enTarima.length };
  if (cap.capsulas) {
    const estaba = id => e.seis[id] !== 'antes';
    c.flags = {
      perdida: !!e.perdida,
      bajas: h.bajas.length > 0,
      una_baja: h.bajas.length === 1,
      varias_bajas: h.bajas.length > 1,
      desprestigio: !!e.perdida,                       // el capitán pierde prestigio por cada sala que cede
      relevo: !estaba('greta') && estaba('nico'),      // sin ingeniera, Nico llega con el soplete
      oficio: false,
      adrenalina: !estaba('noemi'),                    // sin médica desde antes, se autoriza la adrenalina
      senuelo: !!e.senuelo && h.enTarima.includes('clara') && e.tropa.clara !== 'rota'
    };
    c.elige = { capsulas: e.capsulas, deshielo: e.deshielo };
    c.decididas = { deshielo: e.deshielo };
    if (h.seDecide) c.decididas.capsulas = e.capsulas;
  }
  return c;
}

// Una condición de una línea (ver src/data/nave2.js). Con ! adelante, lo contrario.
function cumple(cond, c, p) {
  if (cond.startsWith('!')) return !cumple(cond.slice(1), c, p);
  if (cond.startsWith('con:')) return c.presentes.has(cond.slice(4));
  if (cond.startsWith('sin:')) return !c.presentes.has(cond.slice(4));
  if (cond.startsWith('murio:')) return c.muertos.has(cond.slice(6));
  if (cond.startsWith('dec:')) {
    const [clave, valor = ''] = cond.slice(4).split('=');
    return String(p.dec[clave] ?? '') === valor;
  }
  if (cond.startsWith('capsulas:')) return p.enTarima === Number(cond.slice(9));
  if (cond.startsWith('trae:')) return p.tarima.includes(cond.slice(5));
  if (cond === 'debiles') return p.dec.deshielo === 'corto';
  if (cond in c.flags) return c.flags[cond];
  throw new Error(`condición que el visor no conoce: ${cond}`);
}

// Por qué no se dice una línea: la condición que falla, en palabras.
export function motivo(cond, datos) {
  const no = cond.startsWith('!');
  const k = no ? cond.slice(1) : cond;
  const nombre = id => datos.elenco[id]?.nombre || id;
  if (k.startsWith('con:')) return no ? `solo sin ${nombre(k.slice(4))}` : `falta ${nombre(k.slice(4))}`;
  if (k.startsWith('sin:')) return no ? `falta ${nombre(k.slice(4))}` : `solo si falta ${nombre(k.slice(4))}`;
  if (k.startsWith('murio:')) return no ? `solo si ${nombre(k.slice(6))} no murió` : `solo si ${nombre(k.slice(6))} murió`;
  if (k.startsWith('dec:')) {
    const [clave, valor] = k.slice(4).split('=');
    const que = clave === 'capsulas'
      ? `se decide despertar ${valor === '1' ? 'una cápsula' : `${NUMEROS[Number(valor)]} cápsulas`}`
      : `se elige el ciclo ${valor === 'corto' ? 'cortado' : 'completo'}`;
    return no ? `solo si no ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('capsulas:')) {
    const n = Number(k.slice(9));
    return `solo con ${n === 1 ? 'una cápsula' : `${NUMEROS[n]} cápsulas`} en la tarima`;
  }
  if (k.startsWith('trae:')) {
    return no ? `solo si la cápsula de ${nombre(k.slice(5))} no se trae a la tarima` : `solo si se trae la cápsula de ${nombre(k.slice(5))}`;
  }
  const textos = {
    perdida: ['solo si la sala de popa se perdió', 'solo si la sala de popa se aseguró'],
    bajas: ['solo con bajas en popa', 'solo sin bajas en popa'],
    una_baja: ['solo con una única baja en popa', 'solo si no hubo exactamente una baja'],
    varias_bajas: ['solo con dos bajas o más en popa', 'solo con menos de dos bajas en popa'],
    desprestigio: ['solo si el capitán perdió prestigio', 'solo si el capitán conserva su prestigio'],
    relevo: ['solo si Nico lleva el soplete', 'solo si Nico no lleva el soplete'],
    oficio: ['solo si Nico ya aprendió el oficio', 'solo si Nico no aprendió el oficio'],
    adrenalina: ['solo sin médica desde antes', 'solo con médica'],
    senuelo: ['solo si Clara usó el señuelo', 'solo si nadie usó el señuelo'],
    debiles: ['solo con el ciclo cortado', 'solo con el ciclo completo']
  };
  if (!textos[k]) throw new Error(`condición que el visor no conoce: ${cond}`);
  return textos[k][no ? 1 : 0];
}

// Cómo nombra quien da la orden las cápsulas de la tarima (como _capsulas_dichas en el
// juego): por su número y por quién duerme adentro; si están todas, solo los números.
function capsulasDichas(cap, tarima) {
  const en = cap.capsulas.filter(x => tarima.includes(x.quien));
  if (!en.length) return 'Ninguna cápsula';
  const dicho = `${en.length === 1 ? 'Cápsula' : 'Cápsulas'} ${lista(en.map(x => NUMEROS[x.numero]))}`;
  if (en.length === cap.capsulas.length) return dicho;
  return `${dicho}: ${cap.apodos?.[en.map(x => x.quien).join('+')] ?? lista(en.map(x => x.rol))}`;
}

// Lo que una línea dice de esta partida y de la anterior (los {…} del texto).
function conDatos(texto, c, p, datos) {
  if (!texto || !texto.includes('{')) return texto || '';
  const cap = c.cap;
  if (cap.capsulas) {
    const turnos = cap.deshielo[p.dec.deshielo || 'normal'];
    const frios = cap.dormidos - p.enTarima;
    texto = texto
      .replace('{capsulas}', capsulasDichas(cap, p.tarima))
      .replace('{minutos}', mayuscula(NUMEROS[turnos] ?? String(turnos)))
      .replace('{turnos}', NUMEROS[turnos] ?? String(turnos))
      .replace('{frios}', frios === 1 ? 'un dormido' : `${NUMEROS[frios] ?? frios} dormidos`);
  }
  const caidos = c.h.bajas.map(id => datos.elenco[id].nombre);
  const salieron = cap.tripulacion.length - caidos.length;
  return texto
    .replace('{salieron}', salieron === 1 ? 'Salí yo' : `Salimos ${NUMEROS[salieron] ?? salieron}`)
    .replace('{caidos}', lista(caidos))
    .replace('{quedaron}', caidos.length === 1 ? 'se quedó' : 'se quedaron');
}

// Las líneas de una escena, una por una y en orden: si se dice, quién la dice y por qué no.
// Las decisiones se toman al llegar a ellas: lo que sigue puede depender de lo decidido.
// decidido: lo que ya se decidió antes de esta escena; null si las decisiones se toman en
// ella (hasta que se decide, la tarima está como manda el protocolo).
export function decir(datos, lineas, c, decidido = null) {
  const p = { dec: { ...(decidido || {}) }, enTarima: c.enTarima, tarima: c.h.enTarima };
  if (decidido === null && c.cap.capsulas) {
    p.tarima = c.h.orden.slice(0, c.cap.protocolo);
    p.enTarima = p.tarima.length;
  }
  const out = [];
  lineas.forEach((l, i) => {
    const falla = (l.si || []).find(cond => !cumple(cond, c, p));
    const porFalta = (l.si || []).filter(cond => cond.startsWith('sin:')).map(cond => cond.slice(4));
    if (l.elige) {
      const elegida = c.elige[l.elige];
      if (!falla) {
        p.dec[l.elige] = elegida;
        if (l.elige === 'capsulas') {
          p.tarima = c.h.orden.slice(0, elegida);
          p.enTarima = p.tarima.length;
        }
      }
      out.push({ i, tipo: 'decision', dicha: !falla, motivo: falla ? motivo(falla, datos) : '', clave: l.elige,
        titulo: l.titulo, nota: l.nota, opciones: l.opciones, elegida });
      return;
    }
    const candidatos = l.who ? [].concat(l.who) : null;
    const voz = candidatos ? candidatos.find(id => c.presentes.has(id)) || null : null;
    const sinVoz = !!candidatos && !voz;
    let porque = '';
    if (falla) porque = motivo(falla, datos);
    else if (sinVoz) porque = candidatos.length === 1 ? `falta ${datos.elenco[candidatos[0]].nombre}` : 'no queda quién lo diga';
    out.push({
      i, tipo: l.text ? 'linea' : 'efecto', dicha: !falla && !sinVoz, motivo: porque,
      quien: voz || (candidatos ? candidatos[0] : null),
      fijo: typeof l.who === 'string',                       // una sola voz posible
      enLugarDe: voz && candidatos[0] !== voz ? candidatos[0] : null,
      porFalta: !falla && !sinVoz ? porFalta : [],
      texto: conDatos(l.text, c, p, datos), fx: l.fx || '', lugar: l.lugar || '', estrella: false
    });
  });
  return out;
}

// De las versiones de una escena, la primera que se puede decir entera, con todas sus
// voces en la sala (como _version en el juego). '' si ninguna.
function version(cap, nombres, c) {
  for (const nombre of nombres) {
    const lineas = cap.guion[nombre] || [];
    if (lineas.length && lineas.every(l => !l.who || [].concat(l.who).some(id => c.presentes.has(id)))) return nombre;
  }
  return '';
}

// Si la escena ocurre en esta partida, y si no, por qué.
function ocurre(datos, capId, e, esc, c) {
  const cap = c.cap;
  const h = c.h;
  if (capId === 'nave1') return c.presentes.size > 0 ? '' : 'no queda nadie en la sala';
  const percibe = cap.registro?.percibe || '';
  const nombre = percibe ? datos.elenco[percibe].nombre : '';
  switch (esc.id) {
    case 'registro':
      if (!h.registroRevienta) return 'con el ciclo cortado el deshielo termina antes de que el registro reviente: nadie avisa de nada';
      if (percibe && !c.presentes.has(percibe)) return `${nombre} no está en la sala: nadie nota lo que empuja desde abajo`;
      return '';
    case 'ruido':
      if (!h.registroRevienta) return 'con el ciclo cortado el registro no llega a reventar';
      if (!percibe || c.presentes.has(percibe)) return `${nombre} está en la sala y avisa del registro`;
      return '';
    case 'capsulas':
      return h.salaPerdida ? '' : 'queda al menos una cápsula entera';
    case 'despertar':
      return h.salaPerdida ? 'no quedó ninguna cápsula por abrir: la sala se pierde' : '';
    case 'final':
      return h.salaPerdida ? 'la sala se pierde: no hay escena final' : '';
  }
  return '';
}

// Una escena con sus líneas, en el estado e.
function escena(datos, capId, e, esc) {
  const cap = capitulo(datos, capId);
  const c = contexto(datos, capId, e, esc.momento);
  const nombre = esc.versiones ? version(cap, esc.versiones, c) : esc.id;
  const lineas = cap.guion[nombre] || cap.guion[esc.versiones?.[0] ?? esc.id] || [];
  // las decisiones se toman en la escena de entrada; las demás ya las encuentran tomadas
  const decidido = esc.momento === 'antes' ? null : c.decididas;
  const porque = ocurre(datos, capId, e, esc, c);
  return {
    tipo: 'escena', id: esc.id, version: nombre, titulo: esc.titulo, momento: esc.momento,
    cuando: esc.cuando.replace('{avisa}', cap.registro?.avisa ?? ''),
    ocurre: !porque, porque, lineas: decir(datos, lineas, c, decidido)
  };
}

// El estado e, con id fuera de la sala desde justo antes de ese momento.
function sin(capId, e, id, momento) {
  const o = structuredClone(e);
  if (id in o.seis) {
    if (capId === 'nave1') o.seis[id] = 'cae';
    else o.seis[id] = { antes: 'antes', asedio: 'asedio', despertar: 'asedio', final: 'final' }[momento];
  } else if (o.tropa && id in o.tropa) {
    o.tropa[id] = momento === 'final' ? 'final' : 'rota';
  }
  return o;
}

// Marca con estrella las líneas exclusivas de un personaje: las que dice él y, si él
// faltara, no diría nadie en su lugar. Se prueba sacándolo de la sala: si junto a su línea
// aparece otra que antes no se decía (dicha por alguien), es un reemplazo y no lleva
// estrella. Una acotación ("Nadie le contesta.") no cuenta como reemplazo.
function estrellas(datos, capId, e, esc, base) {
  const fijos = new Set(base.lineas.filter(l => l.tipo === 'linea' && l.dicha && l.fijo).map(l => l.quien));
  for (const id of fijos) {
    const otra = escena(datos, capId, sin(capId, e, id, esc.momento), esc);
    if (otra.version !== base.version) continue;              // sin él se dice otra versión entera
    // lo que se ve en una u otra: las líneas dichas con él o sin él, en orden
    const vista = base.lineas.map((l, i) => ({ antes: l, ahora: otra.lineas[i] }))
      .filter(x => x.antes.dicha || x.ahora.dicha);
    const cambia = x => x.antes.dicha !== x.ahora.dicha;
    vista.forEach((x, k) => {
      const l = x.antes;
      if (!(l.tipo === 'linea' && l.dicha && l.fijo && l.quien === id)) return;
      let a = k, b = k;
      while (a > 0 && cambia(vista[a - 1])) a--;
      while (b < vista.length - 1 && cambia(vista[b + 1])) b++;
      const reemplazo = vista.slice(a, b + 1).some(y => !y.antes.dicha && y.ahora.dicha && y.ahora.tipo === 'linea' && y.ahora.quien);
      l.estrella = !reemplazo;
    });
  }
}

// Lo que pasa cuando alguien cae: lo último que dice, quién reacciona y qué deja.
function caida(datos, capId, e, id, momento, como) {
  const el = datos.elenco[id];
  const c = contexto(datos, capId, e, momento === 'final' ? 'final' : momento);
  const b = { tipo: 'caida', id, momento, como, ultima: como === 'cae' ? el.cae : '', duelo: [], nota: '' };
  const d = el.duelo;
  if (d) {
    b.nota = d.nota || '';
    // reacciona quien sigue en el tablero; después se lo reprocha al capitán, si también sigue
    if (d[como] && c.presentes.has(d.who)) {
      b.duelo.push({ quien: d.who, texto: d[como] });
      if (d.reproche && d.reproche.a !== d.who && c.presentes.has(d.reproche.a)) b.duelo.push({ quien: d.who, texto: d.reproche.text, a: d.reproche.a });
    }
  }
  return b;
}

// El guion entero de un capítulo en el estado e: las escenas en orden y, entre ellas, las
// caídas. Cada escena dice si ocurre; sus líneas, si se dicen.
export function guion(datos, capId, e) {
  const cap = capitulo(datos, capId);
  const h = hechos(datos, capId, e);
  const bloques = [];
  const escenas = ESCENAS[capId].map(esc => {
    const b = escena(datos, capId, e, esc);
    if (b.ocurre) estrellas(datos, capId, e, esc, b);
    return b;
  });
  const de = id => escenas.find(b => b.id === id);
  if (capId === 'nave1') {
    for (const id of cap.tripulacion) if (e.seis[id] === 'cae') bloques.push(caida(datos, capId, e, id, 'asedio', 'cae'));
    bloques.push(...escenas);
  } else {
    bloques.push(de('intro'));
    for (const id of cap.tripulacion) if (e.seis[id] === 'asedio') bloques.push(caida(datos, capId, e, id, 'asedio', 'cae'));
    bloques.push(de('registro'), de('ruido'));
    for (const id of h.rotas) bloques.push(caida(datos, capId, e, id, 'asedio', 'capsula'));
    bloques.push(de('capsulas'), de('despertar'));
    if (!h.salaPerdida) {
      for (const id of cap.tripulacion) if (e.seis[id] === 'final') bloques.push(caida(datos, capId, e, id, 'final', 'cae'));
      for (const id of h.enTarima) if (e.tropa[id] === 'final') bloques.push(caida(datos, capId, e, id, 'final', 'cae'));
    }
    bloques.push(de('final'));
  }
  return { cap, hechos: h, bloques };
}

// Cuántas líneas exclusivas tiene cada personaje en lo que se dice.
export function exclusivas(g) {
  const n = {};
  for (const b of g.bloques) {
    if (b.tipo !== 'escena' || !b.ocurre) continue;
    for (const l of b.lineas) if (l.estrella) n[l.quien] = (n[l.quien] || 0) + 1;
  }
  return n;
}
