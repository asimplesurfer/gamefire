// Los logros: los de pasar cada capítulo, y maneras poco comunes de jugar un capítulo o la
// campaña entera. No dan nada: son un desafío para quien ya los conoce.
//
//   campaign   en qué campaña
//   dificultad de 1 a 4: van en ese orden, y cuanto más alta, más larga es la música con que
//              se avisa durante la partida
//              (logro1 a logro4, en tools/sonido/sonidos.py), y más grande es su insignia
//              El lugar en el plano se lo busca sola (tools/godot/plano.mjs). La insignia la hace
//              tools/arte/logros.py, con el id del logro
//   pista      lo único que se lee de los que faltan, y recién cuando ya se pasó la campaña (antes dicen
//              «Sin descubrir»). Que dé ganas de probar algo, no que explique qué hay que hacer
//   text       qué se hizo, entero: se lee cuando ya se consiguió
//   corrido    solo vale en una partida que pasó por todos los capítulos, desde el primero
//   steps      lo que tiene que cumplirse, todo en la misma partida (ver godot/src/core/logros.gd):
//     kind 'pasar'   se terminó el capítulo chapter, ganado o en retirada: alcanza con que siga la historia
//     kind 'cuenta'  lo que el capítulo chapter contó como que llegó a n (ver «lo que se cuenta
//                    aparte» en game.gd). Si se cuenta por persona, alcanza con una. gana: además hay
//                    que ganar el capítulo
//     kind 'solo'    lo mismo, pero lo que se contó es de who y de nadie más
//     kind 'puesto'  who terminó el capítulo chapter siendo de la clase cls
//     kind 'comida'  el capítulo chapter terminó con n cajas de comida a salvo
//     kind 'cajas'   el capítulo chapter terminó con n cajas de suministros en el comedor
//     kind 'registros' en el capítulo chapter se leyeron n registros, y el capitán no se enteró
//     kind 'choque'  en el capítulo chapter, el perforador mayor cayó habiéndose estrellado n
//                    veces como mucho
//     kind 'columnas' en el capítulo chapter, el perforador mayor cayó sin romper ninguna
//     kind 'carnada' en el capítulo chapter, el perforador mayor cayó habiendo embestido solo a la
//                    operadora, rociada por ella misma
//     kind 'deriva'  el capítulo chapter empieza con who como único sobreviviente y con n
//                    cuerpos a la deriva
//     kind 'duelo'   en el capítulo chapter se pelean los dos de who, y no queda nadie más a bordo.
//                    mira: quién está a bordo sin pelear (desde qué capítulo, y mientras viva de)
//     kind 'remates' en el capítulo chapter, nadie más que who derribó a nadie en el turno de la
//                    tripulación; lo que cae al contraatacar no cuenta
//     kind 'quietos' el capítulo chapter se ganó sin que despertara ninguno de los congelados;
//                    enteros: y sin romper a ninguno
//     kind 'hermanos' en el capítulo chapter, los dos de who quedaron en bandos distintos, y los
//                    dos terminaron en pie
//     kind 'bando'   en el capítulo chapter, todos van con who (quiroga o ibarra), y son n o más,
//                    sin contarlo. calla: solo vale si el capitán no dijo la verdad
//     kind 'capsulas' se despertó a todos los de who, en el capítulo que sea hasta chapter: nadie
//                    murió dormido ni siguió durmiendo. Lo que les pase después no cuenta
//     kind 'ayuno'   desde el capítulo desde hasta chapter no se sirvió ninguna ración, y quedan n
//                    cajas o más en la despensa
//     kind 'decide'  en lo que dejó el capítulo chapter, clave vale alguno de es
//     kind 'gana'    en el capítulo chapter se jugó del lado de bando ('mision', el que manda, o
//                    'planeta', quien se levanta contra él), y ganó. quien: quién iba al frente de ese lado
//     kind 'final'   se llegó a un final de la campaña con todos los de los otros pasos vivos

// Los que empiezan la campaña dormidos.
const DURMIENTES = ['clara', 'dante', 'robles', 'duarte', 'amparo', 'lucio'];

// Uno por capítulo. Con todos, la campaña está pasada (ver pasada, en logros.gd).
const CAMINO = [
  ['popaCerrada', 'Sala trasera cerrada', 'nave1', 'El quinto golpe'],
  ['buenosDias', 'Buenos días', 'nave2', 'Deshielo'],
  ['adiosAlArbol', 'Adiós al árbol', 'cosecha', 'La última cosecha'],
  ['finDelTunel', 'Fin del túnel', 'tunel', 'La garganta'],
  ['todosALaMesa', 'Todos a la mesa', 'nave3', 'Puertas adentro'],
  ['nadieSuelta', 'Nadie suelta', 'casco', 'El mismo cable'],
  ['deVueltaArriba', 'De vuelta arriba', 'helada', 'Todos arriba'],
  ['patasArriba', 'Patas arriba', 'sacudida', 'La sacudida'],
  ['luzEncendida', 'Luz encendida', 'motin', 'Mantener encendido']
].map(([id, name, chapter, titulo]) => ({
  id, campaign: 'cimbel', dificultad: 1, name,
  text: `Terminar «${titulo}».`,
  steps: [{ kind: 'pasar', chapter }]
}));

// De cada grupo, del más fácil al más difícil. En la pantalla van todos mezclados.
export const LOGROS = [
  ...CAMINO,

  // ---------- de un capítulo ----------
  {
    // n: dos cajas por cada cantero que no empieza infestado (ver cosecha.map.js)
    id: 'cosechaCompleta', campaign: 'cimbel', dificultad: 1, name: 'Cosecha completa',
    pista: 'Seis canteros todavía dan de comer. Cada uno tiene su momento.',
    text: 'Dejar en la antesala las doce cajas que puede dar «La última cosecha»: dos de trigo, de tomates, de papas, de espinaca, de calabazas y de zanahorias.',
    steps: [{ kind: 'comida', chapter: 'cosecha', n: 12 }]
  },
  {
    id: 'boquete', campaign: 'cimbel', dificultad: 2, name: 'Boquete',
    pista: 'El casco aguanta hasta cierto punto. La tripulación, un poco más.',
    text: 'Ganar «El quinto golpe» después de que el casco cediera y una de las aberturas se hiciera un boquete.',
    steps: [{ kind: 'cuenta', chapter: 'nave1', que: 'boquete', n: 1, gana: true }]
  },
  {
    // n: todos los canteros que hay
    id: 'tierraQuemada', campaign: 'cimbel', dificultad: 2, name: 'Tierra quemada',
    pista: 'Si no es para la tripulación, no es para nadie.',
    text: 'En «La última cosecha», dejar que el enjambre tome los ocho canteros y prenderles fuego a todos, sin salvar ni una caja.',
    steps: [{ kind: 'cuenta', chapter: 'cosecha', que: 'quemados', n: 8 }]
  },
  {
    id: 'licenciaDeConducir', campaign: 'cimbel', dificultad: 2, name: 'Licencia de conducir',
    pista: 'El freno está de adorno. Las paredes, no.',
    text: 'Cruzar el túnel de «La garganta» siempre a velocidad 5 o más, sin que el carro choque ni una vez.',
    steps: [{ kind: 'cuenta', chapter: 'tunel', que: 'cruzo', n: 1 }]
  },
  {
    id: 'unSoloChoque', campaign: 'cimbel', dificultad: 2, name: 'De un solo choque',
    pista: 'Una sola oportunidad puede alcanzar, si están todos en su lugar.',
    text: 'En «La garganta», matar al perforador mayor la primera vez que abre la coraza: que se estrelle una sola vez y que caiga en ese mismo turno.',
    steps: [{ kind: 'choque', chapter: 'tunel', n: 1 }]
  },
  {
    id: 'bajoElArbol', campaign: 'cimbel', dificultad: 2, name: 'Bajo el árbol',
    pista: 'Lo más grande del enjambre no mira a quién pisa.',
    text: 'Que el perforador mayor aplaste a cuatro o más de los suyos al cruzar la sala de «La última cosecha».',
    steps: [{ kind: 'cuenta', chapter: 'cosecha', que: 'arrollados', n: 4 }]
  },
  {
    id: 'niUnaColumna', campaign: 'cimbel', dificultad: 2, name: 'Ni una columna',
    pista: 'Hay cosas más blandas contra las que estrellarse.',
    text: 'En «La garganta», matar al perforador mayor sin que rompa ninguna columna ni tire la puerta de la bodega: solo se puede estrellar contra la espuma o contra el carro.',
    steps: [{ kind: 'columnas', chapter: 'tunel' }]
  },
  {
    id: 'coartadaPerfecta', campaign: 'cimbel', dificultad: 2, name: 'Coartada perfecta',
    pista: 'Volver a la mesa como si nada, y con todo leído.',
    text: 'En «Puertas adentro», que Ibarra lea los cuatro registros y vuelva sin que el capitán se entere.',
    steps: [{ kind: 'registros', chapter: 'nave3', n: 4 }]
  },
  {
    id: 'llevameAMi', campaign: 'cimbel', dificultad: 3, name: 'Llévame a mí',
    pista: 'El señuelo también le queda bien a quien lo lleva.',
    text: 'En «La garganta», que el perforador mayor caiga habiendo embestido solo a la operadora, Clara o Vera, y siempre porque se roció el señuelo ella misma.',
    steps: [{ kind: 'carnada', chapter: 'tunel' }]
  },
  {
    id: 'yoyo', campaign: 'cimbel', dificultad: 3, name: 'Yoyó',
    pista: 'Lo bueno de un cable es que trae de vuelta.',
    text: 'En «El mismo cable», que la misma persona salga despedida al vacío y vuelva a la nave cinco veces.',
    steps: [{ kind: 'cuenta', chapter: 'casco', que: 'vueltas', n: 5 }]
  },
  {
    id: 'elAprendiz', campaign: 'cimbel', dificultad: 3, name: 'El aprendiz',
    pista: 'El más joven quiere demostrar algo. Hay que dejarle lugar.',
    text: 'Ganar «El quinto golpe» sin que nadie más que Nico derribe a un enemigo en el turno de la tripulación, y que Nico salga vivo. Los que caen al contraatacar no cuentan.',
    steps: [{ kind: 'remates', who: 'nico', chapter: 'nave1' }]
  },
  {
    id: 'piesDePlomo', campaign: 'cimbel', dificultad: 3, name: 'Pies de plomo',
    pista: 'Lo que duerme, mejor que siga durmiendo.',
    text: 'Terminar «Todos arriba» sin que se despierte ninguno de los congelados. Romperlos mientras duermen no los despierta.',
    steps: [{ kind: 'quietos', chapter: 'helada' }]
  },
  {
    // que se pueda lo prueba el recorrido grabado de tests/helada.gd
    id: 'noMolestar', campaign: 'cimbel', dificultad: 4, name: 'No molestar',
    pista: 'Se puede cruzar una sala llena sin que nadie se entere.',
    text: 'Terminar «Todos arriba» sin despertar ni romper a ninguno de los congelados. Solo pueden caer los que ya estaban despiertos.',
    steps: [{ kind: 'quietos', chapter: 'helada', enteros: true }]
  },
  {
    // n: al jugador automático casi siempre le salen cuatro; cinco, una de cada setenta, sin buscarlo
    id: 'cargaViva', campaign: 'cimbel', dificultad: 3, name: 'Carga viva',
    pista: 'Si hay que soltar peso, que sea del que muerde.',
    text: 'En «La sacudida», que en una misma descarga salgan por la compuerta cinco o más del enjambre, y nadie de la tripulación.',
    steps: [{ kind: 'cuenta', chapter: 'sacudida', que: 'de_carga', n: 5 }]
  },
  {
    // n: todas las cajas que hay
    id: 'mudanza', campaign: 'cimbel', dificultad: 4, name: 'Mudanza',
    pista: 'En el comedor todavía queda lugar.',
    text: 'Llevar al comedor las ocho cajas de suministros de «Puertas adentro».',
    steps: [{ kind: 'cajas', chapter: 'nave3', n: 8 }]
  },

  // ---------- de toda la campaña ----------
  {
    id: 'todosArriba', campaign: 'cimbel', dificultad: 2, name: 'Todos arriba', corrido: true,
    pista: 'Nadie subió a esta nave para pasarse el viaje durmiendo.',
    text: 'Abrir, en una misma campaña, las seis cápsulas: las de Clara, Dante, Robles, Duarte, Amparo y Lucio.',
    steps: [{ kind: 'capsulas', who: DURMIENTES, chapter: 'helada' }]
  },
  {
    id: 'elQueLasHace', campaign: 'cimbel', dificultad: 2, name: 'El que las hace las paga', corrido: true,
    pista: 'Hay una sola sentencia que no deja a nadie a quien perdonar después.',
    text: 'Lanzar al espacio a quien robó la tarjeta en «Puertas adentro», y lanzar también a quien pierde en «Mantener encendido».',
    steps: [
      { kind: 'decide', chapter: 'nave3', clave: 'juicio', es: ['espacio'] },
      { kind: 'decide', chapter: 'motin', clave: 'motin.destino', es: ['espacio'] }
    ]
  },
  {
    id: 'delCalabozoAlTimon', campaign: 'cimbel', dificultad: 2, name: 'Del calabozo al timón', corrido: true,
    pista: 'Una celda da mucho tiempo para pensar.',
    text: 'Encerrar a Ibarra en «Puertas adentro», y ganar de su lado en «Mantener encendido».',
    steps: [
      { kind: 'decide', chapter: 'nave3', clave: 'juicio', es: ['preso'] },
      { kind: 'gana', chapter: 'motin', bando: 'planeta', quien: 'ibarra' }
    ]
  },
  {
    // n: todos menos Clara, que es la primera en despertar y nunca llega dormida hasta ahí
    id: 'cincoBajoCero', campaign: 'cimbel', dificultad: 3, name: 'Cinco bajo cero',
    pista: 'Cuantos menos despiertan arriba, más esperan abajo.',
    text: 'Despertar a cinco en la cubierta helada de «Todos arriba»: a Duarte, a Amparo y a Lucio, y también a Dante y a Robles, que tienen que llegar dormidos hasta ahí.',
    steps: [{ kind: 'cuenta', chapter: 'helada', que: 'cunas', n: 5 }]
  },
  {
    // n: los diez que pueden despertar en la campaña antes de salir al casco, además del capitán
    id: 'menteFria', campaign: 'cimbel', dificultad: 3, name: 'Mente fría',
    pista: 'Un capitán, un casco, y toda su gente del lado de afuera.',
    text: 'Llegar a «El mismo cable» con Quiroga como único sobreviviente y con los otros diez a la deriva: a todos se los llevó el vacío.',
    steps: [{ kind: 'deriva', who: 'quiroga', chapter: 'casco', n: 10 }]
  },
  {
    id: 'nemesis', campaign: 'cimbel', dificultad: 3, name: 'Némesis',
    pista: 'Una mesa larga, y solo dos sillas ocupadas.',
    text: 'Que a «Mantener encendido» lleguen solo Quiroga e Ibarra, cada uno en su bando.',
    steps: [{ kind: 'duelo', who: ['quiroga', 'ibarra'], chapter: 'motin', mira: { id: 'vera', de: 'clara' } }]
  },
  {
    id: 'hermanos', campaign: 'cimbel', dificultad: 3, name: 'Hermanos',
    pista: 'La sangre no siempre se sienta del mismo lado de la mesa.',
    text: 'Que Nico y Dante peleen en bandos distintos en «Mantener encendido», ganar, y que los dos terminen en pie.',
    steps: [{ kind: 'hermanos', who: ['nico', 'dante'], chapter: 'motin' }]
  },
  {
    id: 'capitanDeNadie', campaign: 'cimbel', dificultad: 3, name: 'Capitán de nadie',
    pista: 'Se puede perder a toda la tripulación sin que muera nadie.',
    text: 'Que en «Mantener encendido» Quiroga se quede solo, y que con Ibarra vayan cinco o más.',
    steps: [{ kind: 'bando', who: 'ibarra', n: 5, chapter: 'motin' }]
  },
  {
    id: 'bocaCerrada', campaign: 'cimbel', dificultad: 3, name: 'Boca cerrada', corrido: true,
    pista: 'Nunca es buen momento para contestar.',
    text: 'Que Quiroga esquive todas las preguntas, las tres de «El mismo cable», la de «La sacudida» y la de «Mantener encendido», y que gane igual.',
    steps: [
      { kind: 'decide', chapter: 'casco', clave: 'dichos.radio', es: ['calla'] },
      { kind: 'decide', chapter: 'casco', clave: 'dichos.carga', es: ['calla'] },
      { kind: 'decide', chapter: 'casco', clave: 'dichos.planeta', es: ['seguir', 'despues'] },
      { kind: 'decide', chapter: 'sacudida', clave: 'dichos.bodega', es: ['orden'] },
      { kind: 'decide', chapter: 'motin', clave: 'motin.respuesta', es: ['calla'] },
      { kind: 'gana', chapter: 'motin', bando: 'mision', quien: 'quiroga' }
    ]
  },
  {
    // n: lo que da la cosecha, entera
    id: 'huelgaDeHambre', campaign: 'cimbel', dificultad: 3, name: 'Huelga de hambre', corrido: true,
    pista: 'La comida se cuenta, se cuida y no se toca.',
    text: 'Terminar «La sacudida» con doce cajas o más en la despensa, sin haber servido ni una ración en toda la campaña.',
    steps: [{ kind: 'ayuno', desde: 'tunel', chapter: 'sacudida', n: 12 }]
  },
  {
    id: 'ultimoGrumete', campaign: 'cimbel', dificultad: 3, name: 'El último grumete',
    pista: 'Alguien tiene que abrir esa puerta, aunque sea a quien nadie le explicó nada.',
    text: 'Que Nico entre en la bóveda de «Mantener encendido» sin nadie más.',
    steps: [{ kind: 'solo', chapter: 'motin', que: 'boveda', who: 'nico' }]
  },
  {
    // n: toda la gente de la nave
    id: 'listaCompleta', campaign: 'cimbel', dificultad: 4, name: 'Lista completa', corrido: true,
    pista: 'Que al pasar lista contesten todos.',
    text: 'Llegar a la bóveda con los trece vivos, en una misma campaña.',
    steps: [{ kind: 'cuenta', chapter: 'motin', que: 'a_bordo', n: 13 }]
  },
  {
    id: 'nadieLoSigue', campaign: 'cimbel', dificultad: 4, name: 'Nadie lo sigue',
    pista: 'Callar, y que confíen igual.',
    text: 'Llegar a «Mantener encendido» con ocho o más además de Quiroga e Ibarra, no decir la verdad en la mesa, y que todos se queden con el capitán.',
    steps: [{ kind: 'bando', who: 'quiroga', n: 8, calla: true, chapter: 'motin' }]
  },
  {
    id: 'nuevoOficio', campaign: 'cimbel', dificultad: 4, name: 'Nuevo oficio', corrido: true,
    pista: 'Las herramientas no se entierran con quien las usaba.',
    text: 'Terminar la campaña con Nico en el puesto de Greta, Amparo en el de Noemí y Vera en el de Clara, cada uno desde el primer capítulo en que puede tomarlo.',
    steps: [
      { kind: 'puesto', who: 'nico', cls: 'relevo', chapter: 'nave1' },
      { kind: 'puesto', who: 'amparo', cls: 'socorrista', chapter: 'nave2' },
      { kind: 'puesto', who: 'vera', cls: 'radista', chapter: 'cosecha' },
      { kind: 'final' }
    ]
  }
];
