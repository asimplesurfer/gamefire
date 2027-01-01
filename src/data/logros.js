// Los logros: maneras poco comunes de jugar una campaña o un capítulo. No dan nada: son un
// desafío para quien ya los conoce. Cada uno tiene sus pasos, que se cumplen en la misma
// partida (ver godot/src/core/logros.gd).
//
//   campaign   en qué campaña
//   dificultad de 1 a 4: van en ese orden, y cuanto más alta, más larga es la música con que
//              se avisa durante la partida
//              (logro1 a logro4, en tools/sonido/sonidos.py), y más grande es su insignia
//   lugar      dónde cuelga en el tablero (godot/src/ui/tablero_logros.gd): el centro de su
//              insignia, en la pantalla a lo ancho (160×100) y en el teléfono parado (100×140).
//              La insignia la hace tools/arte/logros.py, con el id del logro
//   steps      los pasos, en orden:
//     kind 'puesto'  who terminó el capítulo chapter siendo de la clase cls
//     kind 'comida'  el capítulo chapter terminó con n cajas de comida a salvo
//     kind 'choque'  en el capítulo chapter, el perforador mayor cayó habiéndose estrellado n
//                    veces como mucho
//     kind 'deriva'  el capítulo chapter empieza con who como único sobreviviente y con n
//                    cuerpos a la deriva
//     kind 'duelo'   en el capítulo chapter se pelean los dos de who, y no queda nadie más a bordo.
//                    mira: quién está a bordo sin pelear (desde qué capítulo, y mientras viva de)
//     kind 'final'   se llegó a un final de la campaña con todos los de los otros pasos vivos
//     text           lo que hay que hacer          done   lo que se dice al cumplirlo

export const LOGROS = [
  {
    // n: dos cajas por cada cantero que no empieza infestado (ver cosecha.map.js)
    id: 'cosechaCompleta', campaign: 'cimbel', dificultad: 1, name: 'Cosecha completa',
    lugar: { ancho: [40, 79], parado: [27, 114] },
    text: 'Salvar toda la comida posible en «La última cosecha».',
    steps: [
      { kind: 'comida', chapter: 'cosecha', n: 12,
        text: 'Cosechar en su punto el trigo, los tomates, las papas, la espinaca, las calabazas y las zanahorias, y dejar las doce cajas en la antesala.',
        done: 'Las doce cajas de comida están a salvo.' }
    ]
  },
  {
    id: 'unSoloChoque', campaign: 'cimbel', dificultad: 2, name: 'De un solo choque',
    lugar: { ancho: [120, 77], parado: [70, 112] },
    text: 'Matar al perforador mayor la primera vez que abre la garganta.',
    steps: [
      { kind: 'choque', chapter: 'tunel', n: 1,
        text: 'En «La garganta», hacer que se estrelle una sola vez y quitarle toda la vida en ese mismo turno. No importa en qué turno sea.',
        done: 'El perforador mayor cayó la primera vez que abrió la garganta.' }
    ]
  },
  {
    // n: los diez que pueden despertar en la campaña antes de salir al casco, además del capitán
    id: 'menteFria', campaign: 'cimbel', dificultad: 3, name: 'Mente fría',
    lugar: { ancho: [134, 35], parado: [73, 81] },
    text: 'Que Quiroga salga solo al casco, y que los otros diez estén ahí afuera.',
    steps: [
      { kind: 'deriva', who: 'quiroga', chapter: 'casco', n: 10,
        text: 'Llegar a «El mismo cable» con Quiroga como único sobreviviente y con diez trajes a la deriva: a todos los demás se los tiene que llevar el vacío.',
        done: 'Quiroga sale solo al casco. Los otros diez están a la deriva.' }
    ]
  },
  {
    id: 'nemesis', campaign: 'cimbel', dificultad: 3, name: 'Némesis',
    lugar: { ancho: [26, 35], parado: [27, 77] },
    text: 'Que a «Mantener encendido» lleguen solo Quiroga e Ibarra, cada uno en su bando.',
    steps: [
      { kind: 'duelo', who: ['quiroga', 'ibarra'], chapter: 'motin', mira: { id: 'vera', de: 'clara', desde: 'cosecha' },
        text: 'Terminar «Peso muerto» con Quiroga e Ibarra como únicos sobrevivientes. Vera también cuenta: si cae Clara, toma su puesto.',
        done: 'No queda nadie más a bordo: Quiroga contra Ibarra.' }
    ]
  },
  {
    id: 'nuevoOficio', campaign: 'cimbel', dificultad: 4, name: 'Nuevo oficio',
    lugar: { ancho: [80, 42], parado: [50, 36] },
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
