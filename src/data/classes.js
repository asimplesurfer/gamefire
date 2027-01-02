// Clases y armas. Los números son los del capítulo 1; se ajustan con tools/simulate.mjs.

export const CLASSES = {
  cartografa: { name: 'Cartógrafa', hp: 16, str: 0, skl: 5, spd: 7, def: 2, mov: 5, weapon: null, lever: true,
    note: 'No combate. Tiene la llave de la casa de compuertas.' },
  lider: { name: 'Líder de la Amarra', hp: 24, str: 7, skl: 8, spd: 9, def: 5, mov: 5, weapon: 'sable',
    note: 'Los civiles lo siguen: se quedan detrás de él.' },
  curandera: { name: 'Curandera', hp: 15, str: 1, skl: 4, spd: 7, def: 2, mov: 5, weapon: null, heal: 10,
    note: 'Cura 10 PV a un aliado adyacente.' },
  ladrona: { name: 'Ladrona', hp: 18, str: 5, skl: 10, spd: 12, def: 3, mov: 6, weapon: 'daga', opens: true,
    note: 'Abre puertas cerradas desde una casilla adyacente.' },
  civil: { name: 'Civil', hp: 12, str: 1, skl: 2, spd: 3, def: 1, mov: 4, weapon: null,
    note: 'No pelea. Sigue a Cayo y escapa en cuanto puede.' },
  miliciano: { name: 'Miliciano', hp: 20, str: 7, skl: 5, spd: 5, def: 4, mov: 5, weapon: 'llave',
    note: 'Pelea solo. Busca al enemigo más cercano.' },
  lancero: { name: 'Lancero', hp: 20, str: 6, skl: 6, spd: 4, def: 6, mov: 4, weapon: 'lanza', wall: true,
    note: 'Muro de escudos: +2 Def por lancero adyacente (máx. +4) de frente; la mitad por la espalda.' },
  arquero: { name: 'Arquero', hp: 15, str: 5, skl: 7, spd: 5, def: 2, mov: 4, weapon: 'arco',
    note: 'Arco corto: solo alcanza a 2 casillas justas. No responde cuerpo a cuerpo.' },
  arqueroGaleria: { name: 'Arquero de galería', hp: 11, str: 4, skl: 6, spd: 3, def: 1, mov: 0, weapon: 'arcoLargo',
    note: 'Encerrado en la galería. Tira con arco largo por las aspilleras, hasta 8 casillas, y no se mueve.' },

  // La tripulación de la Candelaria (campaña de la nave). Con experiencia (ver «la experiencia»
  // en game.gd): lvl es el nivel con que arranca; grow, cuánto sube cada número al subir de
  // nivel (en %: 85 es casi siempre un punto, 130 sería uno seguro y a veces dos; nunca suben
  // menos de dos puntos en total); skills,
  // las tres elecciones de la clase, cada una entre dos habilidades de SKILLS (hechas las tres,
  // cada nivel vuelve a ofrecer las que se dejaron de lado); sabe, las que ya trae aprendidas
  // desde el principio (si es una de esas elecciones, cuenta como ya hecha). Los veteranos
  // arrancan con más nivel, así que el enjambre del principio casi no les deja experiencia.
  capitan: { name: 'Capitán', hp: 26, str: 7, skl: 8, spd: 7, def: 6, mov: 5, weapon: 'lanzaLaser',
    lvl: 4, grow: { hp: 50, str: 35, skl: 35, spd: 30, def: 30 },
    skills: [['mando', 'guardia'], ['temple', 'aplomo'], ['avance', 'vigor']],
    note: 'Manda la nave. Lanza láser: buena contra las garras del enjambre.' },
  segundo: { name: 'Primer oficial', hp: 25, str: 7, skl: 8, spd: 8, def: 5, mov: 5, weapon: 'lanzaLaser',
    lvl: 3, grow: { hp: 45, str: 40, skl: 35, spd: 40, def: 25 }, sabe: ['anticipo'],
    skills: [['anticipo', 'cobertura'], ['empuje', 'zancada'], ['remate', 'punteria']],
    note: 'Sigue al capitán en el mando. Lanza láser: buena contra las garras del enjambre.' },
  medica: { name: 'Médica', hp: 17, str: 3, skl: 7, spd: 7, def: 2, mov: 5, weapon: 'pistolaLaser', heal: 10,
    lvl: 2, grow: { hp: 40, str: 25, skl: 40, spd: 45, def: 20 },
    skills: [['curaPropia', 'curaFuerte'], ['curaYPaso', 'cuidado'], ['alcance', 'reflejos']],
    note: 'Cura 10 PV a quien tenga al lado (también a una cápsula), o dispara a 1 o 2 casillas: una cosa por turno.' },
  // consola: cuántas órdenes por turno da desde una consola de compuertas (ver «el descanso»).
  ingeniera: { name: 'Ingeniera', hp: 19, str: 5, skl: 5, spd: 5, def: 4, mov: 5, weapon: 'soplete', seals: true, consola: 2,
    lvl: 2, grow: { hp: 45, str: 40, skl: 35, spd: 25, def: 35 },
    skills: [['llama', 'pulso'], ['blindaje', 'puesta'], ['fogonazo', 'vigor']],
    note: 'Sella las aberturas del casco desde la casilla de al lado. El turno que sella no ataca.' },
  artillero: { name: 'Artillero', hp: 24, str: 8, skl: 6, spd: 4, def: 6, mov: 4, weapon: 'lanzaAbordaje',
    lvl: 3, grow: { hp: 55, str: 45, skl: 30, spd: 15, def: 35 },
    skills: [['tiroLimpio', 'perforante'], ['linea3', 'plantado'], ['blindaje', 'punteria']],
    note: 'Su lanza atraviesa dos casillas en línea recta y golpea a todo lo que haya, también a un compañero, al atacar y al contraatacar.' },
  // Nico arranca en nivel 1, flojo de fuerza, y crece cerca del doble que el resto.
  grumete: { name: 'Grumete', hp: 15, str: 2, skl: 6, spd: 7, def: 2, mov: 6, weapon: 'espada', consola: 1,
    lvl: 1, grow: { hp: 100, str: 95, skl: 90, spd: 95, def: 80 }, sabe: ['arremetida', 'aprendiz'],
    skills: [['escurridizo', 'pasoLigero'], ['golpeYFuga', 'dobleFilo'], ['ensanado', 'zancada']],
    note: 'Todavía verde: pega poco y aguanta poco, pero es quien más rápido aprende. El único con espada.' },
  // El relevo de la ingeniera: si Greta cae, Nico deja la espada y toma su soplete (ver
  // relief en nave1.map.js). Conserva sus números, su nivel y lo que ya aprendió; pierde la
  // espada y los crecimientos de grumete, y lo que le quede por elegir sale del oficio nuevo.
  // primero: la primera vez que sube de nivel con el soplete no elige entre dos: aprende esa
  // habilidad (Oficio: deja de tardar el doble). No le gasta ninguna de sus tres elecciones.
  relevo: { name: 'Ingeniero de relevo', hp: 15, str: 2, skl: 6, spd: 7, def: 2, mov: 6, weapon: 'soplete', seals: true, consola: 1,
    lvl: 1, grow: { hp: 40, str: 25, skl: 35, spd: 35, def: 25 }, sabe: ['arremetida', 'aprendiz'],
    primero: 'oficio',
    skills: [['llama', 'pulso'], ['blindaje', 'puesta'], ['fogonazo', 'vigor']],
    note: 'Tomó el soplete de Greta. Sella las aberturas, pero le lleva el doble de turnos hasta que aprende el oficio.' },
  // El enjambre. Su nivel (lvl) es lo que cuenta para la experiencia que deja. crece: cuánto
  // sube cada número (en %) por cada nivel que lleve de más donde el mapa lo pida (level_up,
  // en game.gd): del capítulo 6 en adelante.
  cortador: { name: 'Cortador', hp: 14, str: 5, skl: 5, spd: 6, def: 2, mov: 5, weapon: 'garras', lvl: 1, crece: { hp: 60, str: 20, skl: 20, spd: 10, def: 0 },
    note: 'Enjambre común. Entra por las aberturas del casco mientras sigan abiertas.' },
  perforador: { name: 'Perforador', hp: 30, str: 8, skl: 4, spd: 2, def: 6, mov: 3, weapon: 'mandibula', lvl: 4, crece: { hp: 350, str: 90, skl: 70, spd: 35, def: 60 },
    note: 'El que abrió el casco. Lento y acorazado: su mandíbula le gana a las lanzas.' },
  // Chico y veloz: cae de un golpe. No pelea: va derecho a lo que esté caliente (ver "roe"
  // en ai.gd) y lo muerde hasta romperlo. Sin nada caliente a la vista, muerde lo que tenga cerca.
  roedor: { name: 'Roedor', hp: 6, str: 2, skl: 4, spd: 10, def: 0, mov: 6, weapon: 'dientes', lvl: 1, xp: 50, crece: { hp: 20, str: 0, skl: 0, spd: 0, def: 0 },
    note: 'Chico y veloz: cae de un golpe. No busca pelea: va derecho a lo que vino a roer, sean cápsulas calientes o cultivos.' },
  // Vuela: los nuestros no le cierran el paso. Es la misma habilidad que puede aprender Nico
  // (sabe: las que trae su clase; en la ficha salen como las de la tripulación). Lo que muerde se lo lleva:
  // recupera de vida lo que hace de daño (drena, en su arma). Contra una burbuja no hace daño
  // y, entonces, no recupera nada.
  mosquito: { name: 'Mosquito', hp: 8, str: 3, skl: 5, spd: 9, def: 0, mov: 8, weapon: 'aguijon', lvl: 1, xp: 70, crece: { hp: 20, str: 0, skl: 0, spd: 0, def: 0 }, sabe: ['pasoLigero'],
    note: 'Rápido y molesto: vuela por encima de todos y recupera de vida lo que hace de daño. Contra una burbuja láser no saca nada.' },
  // La cabeza del perforador mayor (ver «la garganta» en godot/src/core/game.gd): lo único de
  // él a lo que se le puede pegar, y solo mientras está aturdido.
  mayor: { name: 'Perforador mayor', hp: 150, str: 14, skl: 0, spd: 0, def: 4, mov: 0, weapon: null, lvl: 8, jefe: true,
    note: 'Su coraza no deja pasar ningún golpe. Solo queda la garganta a la vista cuando se estrella contra algo y se aturde.' },

  // La tropa, que despierta en la sala de relevo.
  teniente: { name: 'Teniente de infantería', hp: 24, str: 7, skl: 9, spd: 6, def: 5, mov: 5, weapon: 'fusil',
    lvl: 4, grow: { hp: 50, str: 40, skl: 45, spd: 30, def: 30 },
    skills: [['punteria', 'plantado'], ['mando', 'aplomo'], ['remate', 'vigor']],
    note: 'Dispara su fusil a 2 o 3 casillas, sin que importe el desnivel. A quien tiene pegado no puede tirarle.' },
  infante: { name: 'Infante', hp: 30, str: 8, skl: 5, spd: 5, def: 8, mov: 4, weapon: 'maza',
    lvl: 3, grow: { hp: 60, str: 40, skl: 30, spd: 25, def: 45 },
    skills: [['guardia', 'cobertura'], ['blindaje', 'temple'], ['empuje', 'vigor']],
    note: 'Coraza pesada y maza de asalto: el que más aguanta. Lento.' },
  // La operadora de radio: de apoyo, no cura. Con su proyector mete a un compañero (o a
  // una cápsula) en una burbuja láser, o lo rocía con el señuelo: una cosa por turno (ver
  // «el apoyo» en game.gd). apoyo: hasta cuántas casillas llega.
  operadora: { name: 'Operadora de radio', hp: 18, str: 3, skl: 8, spd: 8, def: 3, mov: 5, weapon: 'pistolaLaser', apoyo: 5,
    lvl: 2, grow: { hp: 45, str: 25, skl: 45, spd: 45, def: 25 },
    skills: [['largoAlcance', 'reserva'], ['dobleCapa', 'rebote', 'paredLarga'], ['apoyoYPaso', 'enlace']],
    note: 'De apoyo. A 5 casillas o menos mete a un compañero o a una cápsula en una burbuja láser (el próximo ataque no le hace nada), o rocía a un compañero con el señuelo (todo bicho que lo tenga a su alcance lo ataca a él). Duran hasta su turno siguiente. O dispara a 1 o 2 casillas: una cosa por turno.' },

  // El relevo de la operadora: si Clara muere, Vera, que no peleaba, se hace cargo de su
  // proyector (ver stand en cosecha.map.js y «los relevos» en game.gd). Llega a menos
  // casillas hasta que aprende el oficio (oficioRadio), igual que Nico con el soplete.
  radista: { name: 'Operadora de relevo', hp: 18, str: 2, skl: 5, spd: 5, def: 3, mov: 5, weapon: 'pistolaLaser', apoyo: 3, espuma: 1,      // espuma: cuántas casillas más lejos llega la de sellado
    lvl: 1, grow: { hp: 55, str: 25, skl: 50, spd: 40, def: 30 },
    primero: 'oficioRadio',
    skills: [['largoAlcance', 'reserva'], ['dobleCapa', 'rebote', 'paredLarga'], ['apoyoYPaso', 'enlace']],
    note: 'Tomó el proyector de Clara. Pone la misma burbuja y el mismo señuelo, pero solo a 3 casillas o menos hasta que aprende el oficio. La espuma de sellado la tira una casilla más lejos.' },

  // El relevo de la médica: si Noemí no llega viva a la sala de relevo, a quien se despierta con
  // Clara es a Amparo, la técnica de carga, y se hace cargo del botiquín (ver pods_sin en
  // nave2.map.js). Cura la mitad hasta que aprende el oficio (oficioMedico).
  socorrista: { name: 'Médica de relevo', hp: 18, str: 3, skl: 7, spd: 7, def: 2, mov: 5, weapon: 'pistolaLaser', heal: 5,
    lvl: 2, grow: { hp: 40, str: 25, skl: 35, spd: 40, def: 20 },
    primero: 'oficioMedico',
    skills: [['curaPropia', 'curaFuerte'], ['curaYPaso', 'cuidado'], ['alcance', 'reflejos']],
    note: 'Tomó el botiquín de Noemí. Cura a quien tenga al lado (también a una cápsula), pero solo 5 PV hasta que aprende el oficio. O dispara a 1 o 2 casillas: una cosa por turno.' },

  // Los tres del relevo que duermen más abajo, en la cubierta de carga (capítulo 7, «Todos arriba»).
  // Cada uno trae lo suyo, lo despierte quien lo despierte: nivel, números, arma y oficio.
  //   gancho   su arma llega a tres casillas en línea recta y trae a quien engancha, enemigo o
  //            compañero, esa cantidad de casillas hacia él (ver «el gancho» en game.gd)
  //   bomba    la carga que lanza y estalla en el acto (ver «la carga de Amparo»): cuántas lleva por
  //            capítulo, hasta dónde llega, cuánto hiere en el centro y alrededor, y cuántas
  //            casillas empuja hacia afuera a los de alrededor
  //   escudo   recibe él los golpes dirigidos a quien tenga al lado (ver «el escudo»)
  contramaestre: { name: 'Contramaestre de bodega', hp: 29, str: 9, skl: 7, spd: 4, def: 6, mov: 5, weapon: 'gancho', gancho: 2,
    lvl: 5, grow: { hp: 55, str: 45, skl: 30, spd: 20, def: 35 },
    skills: [['cadenaLarga', 'tironFuerte'], ['blindaje', 'plantado'], ['remate', 'vigor']],
    note: 'Su gancho llega a 3 casillas en línea recta y trae 2 casillas hacia él a quien engancha: un enemigo o un compañero.' },
  tecnica: { name: 'Técnica de carga', hp: 20, str: 5, skl: 10, spd: 9, def: 3, mov: 5, weapon: 'remachadora', bomba: { lleva: 4, lejos: 4, centro: 15, lado: 8, empuja: 2 },
    lvl: 4, grow: { hp: 40, str: 35, skl: 45, spd: 45, def: 20 },
    skills: [['cargaDoble', 'cargasExtra'], ['cargaYPaso', 'reflejos'], ['cargaAmiga', 'pulso']],
    note: 'Lanza una carga a 4 casillas o menos, que estalla en el acto: hiere más a quien esté en el centro, y a los de alrededor los empuja 2 casillas hacia afuera. O dispara a 1 o 2 casillas: una cosa por turno.' },
  reemplazo: { name: 'Capitán de reemplazo', hp: 28, str: 6, skl: 9, spd: 6, def: 7, mov: 5, weapon: 'escudo', escudo: true,
    lvl: 5, grow: { hp: 55, str: 30, skl: 40, spd: 30, def: 50 },
    skills: [['escudoFirme', 'contragolpe'], ['aplomo', 'vigor'], ['mando', 'guardia']],
    note: 'Con su escudo recibe él los golpes dirigidos a los compañeros que tenga al lado.' },

  // Una cápsula de sueño en pleno deshielo. No es gente: es una cosa (cosa: true). No se
  // mueve, no pelea y nadie pasa por su casilla; lo que la golpea no falla ni pega dos
  // veces. Está del lado de la tripulación: el enjambre la puede romper, y la médica la
  // repara igual que cura a un compañero.
  capsula: { name: 'Cápsula en deshielo', hp: 12, str: 0, skl: 0, spd: 0, def: 3, mov: 0, weapon: null, cosa: true,
    note: 'Adentro duerme un tripulante. Si el enjambre la rompe antes de que termine el deshielo, quien duerme adentro muere.' },

  // La carga suelta de «La sacudida»: cae con todo lo demás, y pesa. Cualquiera la empuja.
  bulto: { name: 'Carga suelta', hp: 30, str: 0, skl: 0, spd: 0, def: 99, mov: 0, weapon: null, cosa: true,
    note: 'Un contenedor que se soltó de la cubierta. Se empuja una casilla desde al lado. Cuando la nave gira, cae con todo lo demás.' },

  // Lo que arma quien sale solo en «El mismo cable», con partes del carro de la cosecha. Tampoco
  // es gente: no pelea, no le pegan, y cualquiera pasa por su casilla (robot: ver «el robot», en
  // godot/src/core/game.gd).
  robot: { name: 'Robot', hp: 1, str: 0, skl: 0, spd: 0, def: 0, mov: 3, weapon: null, cosa: true, robot: true,
    note: 'Un carro desarmado y vuelto a armar. Lanza su cable a quien salió despedido y lo trae, y lleva una mochila de espuma de repuesto. El enjambre no le hace caso.' }
};

// Las habilidades que se eligen al subir de nivel. Todas son pasivas y usan solo lo que hay
// en cualquier mapa (daño, golpe, defensa, velocidad, curación, movimiento y alcance): nada
// de lo propio de un nivel. Lo que hace cada una está en game.gd, buscando su clave.
// tipo: de qué color es el esmalte de su insignia (la dibuja tools/arte/insignias.mjs).
export const SKILLS = {
  // capitán
  mando: { tipo: 'apoyo', name: 'Voz de mando', text: 'Los aliados de al lado tienen +10 de golpe.' },
  guardia: { tipo: 'defensa', name: 'Guardia', text: '+2 de defensa mientras tenga un aliado al lado.' },
  temple: { tipo: 'ataque', name: 'Temple', text: '+2 de daño con media vida o menos.' },
  aplomo: { tipo: 'defensa', name: 'Aplomo', text: 'Ningún enemigo lo golpea dos veces en un mismo combate.' },
  avance: { tipo: 'apoyo', name: 'Orden de avance', text: 'Los aliados que empiezan el turno a su lado tienen +1 de movimiento.' },
  vigor: { tipo: 'defensa', name: 'Vigor', text: '+3 de vida.' },
  // segundo
  anticipo: { tipo: 'ataque', name: 'Anticipo', text: 'Cuando lo atacan, golpea primero.' },
  cobertura: { tipo: 'defensa', name: 'Cobertura', text: 'Los aliados de al lado reciben 2 menos de daño.' },
  empuje: { tipo: 'ataque', name: 'Empuje', text: 'Al golpear, corre al enemigo una casilla.' },
  zancada: { tipo: 'movimiento', name: 'Zancada', text: '+1 de movimiento.' },
  remate: { tipo: 'ataque', name: 'Remate', text: 'Si derriba a un enemigo, puede atacar otra vez sin moverse (una vez por turno).' },
  punteria: { tipo: 'ataque', name: 'Puntería', text: '+15 de golpe.' },
  // médica
  curaPropia: { tipo: 'apoyo', name: 'Cura propia', text: 'Puede curarse a sí misma.' },
  curaFuerte: { tipo: 'apoyo', name: 'Cura fuerte', text: 'Cura un 50% más.' },
  curaYPaso: { tipo: 'apoyo', name: 'Cura y sigue', text: 'Después de curar se mueve lo que le quedaba.' },
  cuidado: { tipo: 'apoyo', name: 'Cuidados', text: 'Los aliados de al lado recuperan 2 de vida al empezar el turno.' },
  alcance: { tipo: 'ataque', name: 'Tiro largo', text: '+1 de alcance con la pistola.' },
  reflejos: { tipo: 'movimiento', name: 'Reflejos', text: '+2 de velocidad.' },
  // ingeniera
  llama: { tipo: 'ataque', name: 'Llama larga', text: 'El soplete ataca desde lejos: llega a 2 casillas.' },
  pulso: { tipo: 'ataque', name: 'Pulso firme', text: 'Acierta más: +20 de golpe.' },
  blindaje: { tipo: 'defensa', name: 'Blindaje', text: '+2 de defensa.' },
  puesta: { tipo: 'apoyo', name: 'Puesta a punto', text: 'Los aliados de al lado hacen +1 de daño.' },
  fogonazo: { tipo: 'ataque', name: 'Fogonazo', text: 'Al golpear aturde al enemigo: pierde su próximo turno.' },
  // operadora
  largoAlcance: { tipo: 'apoyo', name: 'Largo alcance', text: 'La burbuja y el señuelo llegan 2 casillas más lejos.' },
  reserva: { tipo: 'apoyo', name: 'Cargas extra', text: 'Un uso más de la burbuja y uno más del señuelo en cada capítulo.' },
  enlace: { tipo: 'apoyo', name: 'Enlace', text: 'Los aliados a 2 casillas o menos tienen +10 de golpe.' },
  dobleCapa: { tipo: 'defensa', name: 'Doble capa', text: 'La burbuja aguanta dos ataques.' },
  rebote: { tipo: 'defensa', name: 'Rebote', text: 'Quien golpea una burbuja suya recibe 4 de daño.' },
  paredLarga: { tipo: 'defensa', name: 'Pared larga', text: 'Sus paredes de espuma ocupan cinco casillas en lugar de tres, y duran un turno más.' },
  apoyoYPaso: { tipo: 'apoyo', name: 'Apoyo y sigue', text: 'Después de poner una burbuja o un señuelo se mueve lo que le quedaba.' },
  // ingeniero de relevo
  oficio: { tipo: 'oficio', name: 'Oficio', text: 'Ya no tarda el doble: suelda y sella al ritmo de una ingeniera.' },
  // operadora de relevo
  oficioRadio: { tipo: 'oficio', name: 'Oficio', text: 'La burbuja y el señuelo llegan 2 casillas más lejos, igual que los de una operadora.' },
  // médica de relevo
  oficioMedico: { tipo: 'oficio', name: 'Oficio', text: 'Cura 5 de vida más, igual que una médica.' },
  // artillero
  tiroLimpio: { tipo: 'ataque', name: 'Tiro limpio', text: 'La lanza no hiere a los compañeros que queden en la línea.' },
  perforante: { tipo: 'ataque', name: 'Perforante', text: '+2 de daño a los que la lanza alcanza después del primero.' },
  linea3: { tipo: 'ataque', name: 'Línea de tres', text: 'La lanza atraviesa tres casillas.' },
  plantado: { tipo: 'ataque', name: 'Plantado', text: '+3 de daño si no se movió ese turno.' },
  // grumete
  escurridizo: { tipo: 'defensa', name: 'Escurridizo', text: 'Los enemigos tienen −15 de golpe contra él.' },
  pasoLigero: { tipo: 'movimiento', name: 'Paso ligero', text: 'Pasa entre los enemigos.' },
  golpeYFuga: { tipo: 'ataque', name: 'Golpe y fuga', text: 'Después de atacar se mueve lo que le quedaba.' },
  dobleFilo: { tipo: 'ataque', name: 'Doble filo', text: 'Ataca dos veces con 3 de velocidad de ventaja, en lugar de 4.' },
  ensanado: { tipo: 'ataque', name: 'Ensañado', text: '+3 de daño a enemigos heridos.' },
  arremetida: { tipo: 'ataque', name: 'Arremetida', text: 'Cuando le toca golpear dos veces, da los dos golpes seguidos, antes de la respuesta.' },
  aprendiz: { tipo: 'oficio', name: 'Buen aprendiz', text: 'Todo lo que hace le deja una vez y media la experiencia (×1,5).' },
  // contramaestre
  cadenaLarga: { tipo: 'ataque', name: 'Cadena larga', text: 'El gancho llega una casilla más lejos.' },
  tironFuerte: { tipo: 'ataque', name: 'Tirón fuerte', text: 'El gancho trae 3 casillas en lugar de 2.' },
  // técnica
  cargaDoble: { tipo: 'ataque', name: 'Carga doble', text: 'Sus cargas hacen 5 más de daño.' },
  cargasExtra: { tipo: 'apoyo', name: 'Bolsillos llenos', text: 'Dos cargas más en cada capítulo.' },
  cargaYPaso: { tipo: 'movimiento', name: 'Lanza y sigue', text: 'Después de lanzar una carga se mueve lo que le quedaba.' },
  cargaAmiga: { tipo: 'apoyo', name: 'Mecha segura', text: 'Sus cargas no hieren ni empujan a los compañeros.' },
  // capitán de reemplazo
  escudoFirme: { tipo: 'defensa', name: 'Escudo firme', text: 'Recibe 3 menos de daño cuando cubre a un compañero.' },
  contragolpe: { tipo: 'defensa', name: 'Contragolpe', text: 'Quien golpea su escudo cuerpo a cuerpo recibe 3 de daño.' }
};

export const WEAPONS = {
  // icon: el símbolo con que la interfaz muestra el arma, al lado de la vida (las piezas no
  // la llevan tallada).
  sable: { name: 'Sable', type: 'espada', icon: 'sable', mt: 5, hit: 90, min: 1, max: 1 },
  daga: { name: 'Daga', type: 'espada', icon: 'daga', mt: 3, hit: 95, min: 1, max: 1 },
  llave: { name: 'Llave de fragua', type: 'hacha', icon: 'llave', mt: 6, hit: 75, min: 1, max: 1 },
  lanza: { name: 'Lanza', type: 'lanza', icon: 'lanza', mt: 5, hit: 80, min: 1, max: 1 },
  arco: { name: 'Arco', type: 'arco', icon: 'arco', mt: 4, hit: 80, min: 2, max: 2 },
  arcoLargo: { name: 'Arco largo', type: 'arco', icon: 'arcoLargo', mt: 3, hit: 62, min: 2, max: 8 },

  // Campaña de la nave. calor: el golpe calienta lo que haya cerca (solo importa donde hay hielo;
  // ver «la helada» en game.gd). tiro: dispara sin que importe el desnivel. pierce: la lanza sigue
  // de largo y golpea las dos casillas de la línea (a la segunda, la mitad).
  lanzaLaser: { name: 'Lanza láser', type: 'lanza', icon: 'lanzaLaser', mt: 6, hit: 85, min: 1, max: 1, calor: true },
  lanzaAbordaje: { name: 'Lanza de abordaje', type: 'lanza', icon: 'lanzaDoble', mt: 7, hit: 75, min: 1, max: 2, pierce: true },
  pistolaLaser: { name: 'Pistola láser', type: 'tiro', icon: 'pistola', mt: 4, hit: 90, min: 1, max: 2, tiro: true, calor: true },
  soplete: { name: 'Soplete de plasma', type: 'hacha', icon: 'soplete', mt: 8, hit: 70, min: 1, max: 1, calor: true },
  espada: { name: 'Espada', type: 'espada', icon: 'espada', mt: 5, hit: 90, min: 1, max: 1 },
  garras: { name: 'Garras', type: 'espada', icon: 'garras', mt: 4, hit: 80, min: 1, max: 1 },
  mandibula: { name: 'Mandíbula', type: 'hacha', icon: 'mandibula', mt: 7, hit: 75, min: 1, max: 1 },
  dientes: { name: 'Dientes', type: 'diente', icon: 'dientes', mt: 4, hit: 90, min: 1, max: 1 },
  aguijon: { name: 'Aguijón', type: 'diente', icon: 'aguijon', mt: 4, hit: 85, min: 1, max: 1, drena: true },
  // La tropa. El fusil no sirve contra quien está pegado (min: 2).
  fusil: { name: 'Fusil de pulso', type: 'tiro', icon: 'fusil', mt: 5, hit: 85, min: 2, max: 3, tiro: true, calor: true },
  maza: { name: 'Maza de asalto', type: 'hacha', icon: 'maza', mt: 7, hit: 80, min: 1, max: 1 },
  // Los del relevo. recta: solo alcanza en línea recta, sin nada en el medio. La remachadora
  // dispara remaches: suena y calienta como un arma de fuego.
  gancho: { name: 'Gancho de carga', type: 'hacha', icon: 'gancho', mt: 6, hit: 85, min: 1, max: 3, recta: true },
  remachadora: { name: 'Remachadora', type: 'tiro', icon: 'remachadora', mt: 5, hit: 85, min: 1, max: 2, tiro: true, calor: true },
  escudo: { name: 'Escudo de abordaje', type: 'escudo', icon: 'escudo', mt: 5, hit: 90, min: 1, max: 1 }
};

// espada > hacha > lanza > espada
const BEATS = { espada: 'hacha', hacha: 'lanza', lanza: 'espada' };
export function triangle(wa, wd) {
  if (!wa || !wd) return 0;
  if (BEATS[wa.type] === wd.type) return 1;
  if (BEATS[wd.type] === wa.type) return -1;
  return 0;
}
