// Los logros: maneras poco comunes de jugar una campaña o un capítulo. No dan nada: son un
// desafío para quien ya los conoce. Cada uno tiene sus pasos, que se cumplen en la misma
// partida (ver godot/src/core/logros.gd).
//
//   campaign   en qué campaña
//   dificultad de 1 a 4: van en ese orden, y cuanto más alta, más larga es la música con que
//              se avisa durante la partida
//              (logro1 a logro4, en tools/sonido/sonidos.py), y más grande es su insignia
//   tablero    en qué pizarra cuelga (TABLEROS): los de un solo capítulo o los de toda la
//              campaña. El lugar se lo busca sola (godot/src/ui/tablero_logros.gd), y si no
//              entran más, se abre otra. La insignia la hace tools/arte/logros.py, con el id
//              del logro
//   steps      los pasos, en orden:
//     kind 'puesto'  who terminó el capítulo chapter siendo de la clase cls
//     kind 'comida'  el capítulo chapter terminó con n cajas de comida a salvo
//     kind 'choque'  en el capítulo chapter, el perforador mayor cayó habiéndose estrellado n
//                    veces como mucho
//     kind 'deriva'  el capítulo chapter empieza con who como único sobreviviente y con n
//                    cuerpos a la deriva
//     kind 'duelo'   en el capítulo chapter se pelean los dos de who, y no queda nadie más a bordo.
//                    mira: quién está a bordo sin pelear (desde qué capítulo, y mientras viva de)
//     kind 'remates' en el capítulo chapter, nadie más que who derribó a nadie en el turno de la
//                    tripulación; lo que cae al contraatacar no cuenta
//     kind 'aplasta' en el capítulo chapter, el perforador mayor aplastó a n del enjambre
//     kind 'columnas' en el capítulo chapter, el perforador mayor cayó sin romper ninguna
//     kind 'quietos' el capítulo chapter se ganó sin que despertara ninguno de los congelados
//     kind 'carga'   en el capítulo chapter se soltó una sala con n del enjambre adentro y nadie
//                    de la tripulación
//     kind 'hermanos' en el capítulo chapter, los dos de who quedaron en bandos distintos, y los
//                    dos terminaron en pie
//     kind 'bando'   en el capítulo chapter, todos van con who (quiroga o ibarra), y son n o más,
//                    sin contarlo. calla: solo vale si el capitán no dijo la verdad
//     kind 'capsulas' se despertó a todos los de who, en el capítulo que sea hasta chapter: nadie
//                    murió dormido ni siguió durmiendo. Lo que les pase después no cuenta. Solo vale en
//                    una partida que pasó por todos los capítulos
//     kind 'cunas'   en el capítulo chapter se despertó a n de los de who
//     kind 'final'   se llegó a un final de la campaña con todos los de los otros pasos vivos
//     text           lo que hay que hacer          done   lo que se dice al cumplirlo

// Las pizarras, en orden.
export const TABLEROS = [
  { id: 'capitulo', name: 'De un capítulo' },
  { id: 'campania', name: 'De toda la campaña' }
];

// Los que empiezan la campaña dormidos.
const DURMIENTES = ['clara', 'dante', 'robles', 'duarte', 'amparo', 'lucio'];

// De cada pizarra, en el orden en que van: del más fácil al más difícil.
export const LOGROS = [
  {
    // n: dos cajas por cada cantero que no empieza infestado (ver cosecha.map.js)
    id: 'cosechaCompleta', campaign: 'cimbel', dificultad: 1, name: 'Cosecha completa',
    tablero: 'capitulo',
    text: 'Salvar toda la comida posible en «La última cosecha».',
    steps: [
      { kind: 'comida', chapter: 'cosecha', n: 12,
        text: 'Cosechar en su punto el trigo, los tomates, las papas, la espinaca, las calabazas y las zanahorias, y dejar las doce cajas en la antesala.',
        done: 'Las doce cajas de comida están a salvo.' }
    ]
  },
  {
    id: 'unSoloChoque', campaign: 'cimbel', dificultad: 2, name: 'De un solo choque',
    tablero: 'capitulo',
    text: 'Matar al perforador mayor la primera vez que abre la garganta.',
    steps: [
      { kind: 'choque', chapter: 'tunel', n: 1,
        text: 'En «La garganta», hacer que se estrelle una sola vez y quitarle toda la vida en ese mismo turno. No importa en qué turno sea.',
        done: 'El perforador mayor cayó la primera vez que abrió la garganta.' }
    ]
  },
  {
    id: 'bajoElArbol', campaign: 'cimbel', dificultad: 2, name: 'Bajo el árbol',
    tablero: 'capitulo',
    text: 'Que el perforador mayor aplaste a su propio enjambre.',
    steps: [
      { kind: 'aplasta', chapter: 'cosecha', n: 4,
        text: 'En «La última cosecha», que haya cuatro o más del enjambre en su camino cuando el perforador mayor cruza la sala.',
        done: 'El perforador mayor les pasó por encima a los suyos.' }
    ]
  },
  {
    id: 'niUnaColumna', campaign: 'cimbel', dificultad: 2, name: 'Ni una columna',
    tablero: 'capitulo',
    text: 'Matar al perforador mayor sin que rompa ninguna columna.',
    steps: [
      { kind: 'columnas', chapter: 'tunel',
        text: 'En «La garganta», que se estrelle solo contra la espuma o contra el carro, y que caiga antes de tirar la puerta de la bodega.',
        done: 'El perforador mayor cayó, y las columnas siguen todas en pie.' }
    ]
  },
  {
    id: 'elAprendiz', campaign: 'cimbel', dificultad: 3, name: 'El aprendiz',
    tablero: 'capitulo',
    text: 'Que Nico se encargue de todos en «La sala de popa».',
    steps: [
      { kind: 'remates', who: 'nico', chapter: 'nave1',
        text: 'Defender la sala sin que nadie más que Nico derribe a un enemigo en el turno de la tripulación, y que Nico salga vivo. Los que caen al contraatacar no cuentan.',
        done: 'En «La sala de popa», ningún otro derribó a nadie en su turno.' }
    ]
  },
  {
    id: 'piesDePlomo', campaign: 'cimbel', dificultad: 3, name: 'Pies de plomo',
    tablero: 'capitulo',
    text: 'Salir del depósito helado sin despertar a ningún congelado.',
    steps: [
      { kind: 'quietos', chapter: 'helada',
        text: 'Terminar «Todos arriba» sin que se despierte ninguno de los que están en el hielo. Romperlos mientras duermen no los despierta.',
        done: 'En el depósito helado no se despertó ninguno.' }
    ]
  },
  {
    // n: lo que le sale a un jugador automático que usa a alguien de carnada
    id: 'cargaViva', campaign: 'cimbel', dificultad: 3, name: 'Carga viva',
    tablero: 'capitulo',
    text: 'Soltar una sala llena de enemigos.',
    steps: [
      { kind: 'carga', chapter: 'peso', n: 4,
        text: 'En «Peso muerto», soltar una sala con cuatro o más del enjambre adentro y nadie de la tripulación.',
        done: 'La sala se fue con todo lo que tenía adentro.' }
    ]
  },
  {
    id: 'todosArriba', campaign: 'cimbel', dificultad: 2, name: 'Todos arriba',
    tablero: 'campania',
    text: 'Despertar, en una misma campaña, a todos los que duermen en la nave.',
    steps: [
      { kind: 'capsulas', who: DURMIENTES, chapter: 'helada',
        text: 'Abrir las seis cápsulas: las de Clara, Dante, Robles, Duarte, Amparo y Lucio. Lo que pase con ellos después no importa, pero nadie puede morir dormido.',
        done: 'Se abrieron las seis cápsulas: ya no queda nadie durmiendo.' }
    ]
  },
  {
    // n: todos menos Clara, que es la primera en despertar y nunca llega dormida hasta ahí
    id: 'cincoBajoCero', campaign: 'cimbel', dificultad: 3, name: 'Cinco bajo cero',
    tablero: 'campania',
    text: 'Despertar a la mayor cantidad de gente posible en el hielo.',
    steps: [
      { kind: 'cunas', who: DURMIENTES, chapter: 'helada', n: 5,
        text: 'Llegar a la cubierta de carga con Dante y Robles todavía dormidos, y despertar ahí abajo a los cinco: a ellos dos, a Duarte, a Amparo y a Lucio.',
        done: 'En el hielo despertaron cinco. No podían ser más.' }
    ]
  },
  {
    // n: los diez que pueden despertar en la campaña antes de salir al casco, además del capitán
    id: 'menteFria', campaign: 'cimbel', dificultad: 3, name: 'Mente fría',
    tablero: 'campania',
    text: 'Que Quiroga salga solo al casco, y que los otros diez estén ahí afuera.',
    steps: [
      { kind: 'deriva', who: 'quiroga', chapter: 'casco', n: 10,
        text: 'Llegar a «El mismo cable» con Quiroga como único sobreviviente y con diez trajes a la deriva: a todos los demás se los tiene que llevar el vacío.',
        done: 'Quiroga sale solo al casco. Los otros diez están a la deriva.' }
    ]
  },
  {
    id: 'nemesis', campaign: 'cimbel', dificultad: 3, name: 'Némesis',
    tablero: 'campania',
    text: 'Que a «Mantener encendido» lleguen solo Quiroga e Ibarra, cada uno en su bando.',
    steps: [
      { kind: 'duelo', who: ['quiroga', 'ibarra'], chapter: 'motin', mira: { id: 'vera', de: 'clara', desde: 'cosecha' },
        text: 'Terminar «Peso muerto» con Quiroga e Ibarra como únicos sobrevivientes. Vera también cuenta: si cae Clara, toma su puesto.',
        done: 'No queda nadie más a bordo: Quiroga contra Ibarra.' }
    ]
  },
  {
    id: 'hermanos', campaign: 'cimbel', dificultad: 3, name: 'Hermanos',
    tablero: 'campania',
    text: 'Que Nico y Dante peleen en bandos distintos, y que los dos terminen en pie.',
    steps: [
      { kind: 'hermanos', who: ['nico', 'dante'], chapter: 'motin',
        text: 'Llegar a «Mantener encendido» con uno que confíe en el capitán y otro que no, callar la verdad en la mesa, y ganar sin que caiga ninguno de los dos.',
        done: 'Nico y Dante pelearon en bandos distintos, y los dos siguen en pie.' }
    ]
  },
  {
    id: 'capitanDeNadie', campaign: 'cimbel', dificultad: 3, name: 'Capitán de nadie',
    tablero: 'campania',
    text: 'Que toda la tripulación se vaya con Ibarra.',
    steps: [
      { kind: 'bando', who: 'ibarra', n: 5, chapter: 'motin',
        text: 'En «Mantener encendido», que Quiroga se quede solo y que con Ibarra vayan cinco o más.',
        done: 'Nadie se quedó con Quiroga.' }
    ]
  },
  {
    id: 'nadieLoSigue', campaign: 'cimbel', dificultad: 4, name: 'Nadie lo sigue',
    tablero: 'campania',
    text: 'Que el capitán calle la verdad, y que aun así nadie se vaya con Ibarra.',
    steps: [
      { kind: 'bando', who: 'quiroga', n: 8, calla: true, chapter: 'motin',
        text: 'Llegar a «Mantener encendido» con ocho o más además de Quiroga e Ibarra, no decir la verdad en la mesa, y que todos se queden con el capitán.',
        done: 'Quiroga no dijo la verdad, y toda la tripulación se quedó con él.' }
    ]
  },
  {
    id: 'nuevoOficio', campaign: 'cimbel', dificultad: 4, name: 'Nuevo oficio',
    tablero: 'campania',
    text: 'Terminar la campaña con Nico en el puesto de Greta, Amparo en el de Noemí y Vera en el de Clara, cada uno desde el primer capítulo en que puede tomarlo.',
    steps: [
      { kind: 'puesto', who: 'nico', cls: 'relevo', chapter: 'nave1',
        text: 'Greta cae en «La sala de popa», y Nico toma su soplete.',
        done: 'Nico se queda con el soplete de Greta.' },
      { kind: 'puesto', who: 'amparo', cls: 'socorrista', chapter: 'nave2',
        text: 'Noemí cae en «La sala de popa», y en «Deshielo» despierta Amparo, que toma su botiquín.',
        done: 'Amparo se queda con el botiquín de Noemí.' },
      { kind: 'puesto', who: 'vera', cls: 'radista', chapter: 'cosecha',
        text: 'Clara cae antes de que termine «La última cosecha», y Vera toma su proyector.',
        done: 'Vera se queda con el proyector de Clara.' },
      { kind: 'final',
        text: 'Nico, Amparo y Vera llegan vivos a un final de la campaña.',
        done: 'Nico, Amparo y Vera llegan vivos al final.' }
    ]
  }
];
