// Mapa del capítulo 2 de la campaña de la nave: la sala de relevo, el dormitorio donde
// duerme el resto de la tripulación. Casillas, unidades, conductos y cápsulas. La leyenda
// de las casillas está en src/data/terrain.js (grupo «Nave»).
//
// No se parece a la sala de popa a propósito. Allá se entra por una puerta y se avanza
// hacia las aberturas, en una sala blanca y abierta. Acá la tripulación ya está adentro,
// en el centro, y aguanta: la sala es larga, queda a oscuras, y el enjambre sale de las dos
// puntas (por el mamparo y por los costados) y pasa entre las cunas.
//
//   arriba (fila 0) está la punta de popa del dormitorio; abajo, la de proa
//   T: la tarima de deshielo, en el centro, con las dos cápsulas paradas en sus muelles P
//      y la consola M entre las dos. Cada cápsula tiene los cuatro costados libres.
//   K: las cunas vacías (las de quienes están despiertos o ya en la tarima) y Q: la que
//      todavía tiene a alguien dormido. Son bajas: cortan el paso y arman pasillos, pero se dispara por encima
//   V: los conductos por donde sale el enjambre: tres en el mamparo de popa, dos en el de
//      proa y uno a cada costado de cada punta · G: el registro del piso, al fondo de proa,
//      a una casilla del mamparo: pegado a él, el muro de adelante lo taparía
//   No hay salida: de esta sala nadie se retira.

export default {
  rows: [
    'WWWVWWWWVWWWWVWWW',
    'WiiiiiiiiiiiiiiiW',
    'ViiiiiiiiiiiiiiiV',
    'WiiKiQiiKiiKiKiiW',
    'WiiKiQiiKiiKiKiiW',
    'WiiiiiiiiiiiiiiiW',
    'WiiiiiiiiiiiiiiiW',
    'WiiiiiiiiiiiiiiiW',
    'WiiiiTTTTTTTiiiiW',
    'WiiiiTPTMTPTiiiiW',
    'WiiiiTTTTTTTiiiiW',
    'WiiiiiiiiiiiiiiiW',
    'WiiiiiiiiiiiiiiiW',
    'WiiiiiiiiiiiiiiiW',
    'WiiKiKiiiiiKiKiiW',
    'WiiKiKiiiiiKiKiiW',
    'ViiiiiiiGiiiiiiiV',
    'WiiiiiiiiiiiiiiiW',
    'WWWVWWWWWWWWWVWWW'
  ],
  // Los conductos. Mientras dura el deshielo, de cada uno que siga abierto sale un bicho
  // cada every turnos, al final del turno, empezando por el turno first; cls dice cuáles,
  // en orden y en rueda. La ingeniera los suelda desde la casilla de al lado (need: cuántas
  // pasadas lleva), y un conducto soldado no suelta nada más. No es obligatorio: sin nadie
  // que suelde, el nivel es más duro pero se puede.
  //   En cada punta, los dos conductos del mamparo se alternan (un roedor por turno entre
  //   los dos) y los de los costados sueltan uno cada tres turnos. Por el del medio de popa
  //   salen cortadores. Las bocas quedan a diez u once pasos de una cápsula: un roedor
  //   tarda dos turnos en llegar a morderla, pero llegan de cuatro lados.
  //   El registro del piso (floor), al fondo de proa, no suelta nada hasta que, al final
  //   del turno burst, lo revienta un perforador que sale a cazar. Se avisa desde el turno
  //   warn. Soldado antes (dos pasadas), el registro aguanta.
  breaches: [
    { x: 3, y: 0, need: 1, cls: ['roedor'], first: 1, every: 2 },
    { x: 13, y: 0, need: 1, cls: ['roedor'], first: 2, every: 2 },
    { x: 8, y: 0, need: 2, cls: ['cortador'], first: 1, every: 3 },
    { x: 0, y: 2, need: 1, cls: ['roedor'], first: 2, every: 3 },
    { x: 16, y: 2, need: 1, cls: ['roedor'], first: 3, every: 3 },
    { x: 3, y: 18, need: 1, cls: ['roedor'], first: 1, every: 2 },
    { x: 13, y: 18, need: 1, cls: ['roedor'], first: 2, every: 2 },
    { x: 0, y: 16, need: 1, cls: ['roedor', 'cortador'], first: 3, every: 3 },
    { x: 16, y: 16, need: 1, cls: ['roedor'], first: 2, every: 3 },
    { x: 8, y: 16, need: 2, cls: ['perforador'], burst: 5, warn: 2, floor: true, sense: 'greta' }
  ],

  // max: el tope de enjambre en la sala. calor: el enjambre viene al calor de las
  // cápsulas. Con capsulas o menos en la tarima la sala entibia menos y los conductos que
  // sueltan alguna de las clases de cls (los roedores, que son los que roen las cápsulas)
  // tardan mas turnos más entre un bicho y el siguiente (y lento veces, si se pone): en
  // todo el deshielo salen 17 roedores en lugar de 21. Los cortadores y el registro del
  // piso no cambian. Medido con el bot, sin Ibarra ni Maidana y con una sola cápsula: sin
  // esta regla asegura la sala el 14% de las veces; con mas: 1, el 60%; con mas: 2, el 84%.
  spawn: { max: 14, calor: { capsulas: 1, mas: 1, cls: ['roedor'] } },
  dark: true,                               // la sala queda a oscuras (ver «la penumbra» en tablero.gd)
  // Lejos de la luz de la tarima se apunta peor: a free casillas o menos de ella no se
  // pierde nada; de ahí, per puntos de puntería por casilla, hasta max. Solo a la
  // tripulación, y solo mientras dura el deshielo (ver gloom_at en game.gd).
  gloom: { free: 2, per: 6, max: 30 },
  // Sin médica a bordo, quien manda autoriza la adrenalina (ver «la adrenalina» en game.gd).
  adrenaline: { sin: 'noemi' },
  // El deshielo dura turns turnos: al terminar el último, las cápsulas que sigan enteras
  // se abren y quien dormía adentro sale listo para pelear. Desde ahí no entra más enjambre.
  // corto: el ciclo cortado antes de tiempo, si el jugador lo decide (ver «las decisiones»
  // en game.gd): dura turns turnos y quien despierta pierde merma % de sus números para el
  // resto de la campaña.
  // pods: cuántas cápsulas despierta el protocolo, si el jugador no decide otra cosa.
  thaw: { turns: 8, pods: 2, corto: { turns: 5, merma: 25 } },
  // Las cápsulas en deshielo: cada una es una cosa con vida (clase capsula) parada en su
  // muelle. wakes: quién sale de ella (rol: cómo lo nombra quien da la orden). Se traen a
  // la tarima en este orden: el protocolo despierta a quien cubre (Clara) y a quien pelea
  // (Dante); el teniente sigue dormido y llega más adelante en la campaña, salvo que el
  // jugador decida saltarse el protocolo. Con una sola, Clara. cuna: las casillas de su cuna
  // en el dormitorio, que queda vacía (K) si la cápsula está en la tarima y ocupada (Q) si no.
  pods: [
    { id: 'capsula1', x: 6, y: 9, name: 'Cápsula de Clara', wakes: { id: 'clara', cls: 'operadora', name: 'Clara', look: 'clara', rol: 'la operadora de radio' }, cuna: [[8, 3], [8, 4]] },
    { id: 'capsula2', x: 10, y: 9, name: 'Cápsula de Dante', wakes: { id: 'dante', cls: 'infante', name: 'Dante', look: 'dante', rol: 'el infante' }, cuna: [[11, 3], [11, 4]] },
    { id: 'capsula3', x: 8, y: 8, name: 'Cápsula de Robles', wakes: { id: 'robles', cls: 'teniente', name: 'Robles', look: 'robles', rol: 'el teniente' }, cuna: [[5, 3], [5, 4]] }
  ],
  // Las que se traen si alguien no llegó vivo a este capítulo, en lugar de las de pods. Sin
  // Noemí, con Clara se despierta a Amparo, la técnica de carga, para que se haga cargo del
  // botiquín (clase socorrista, en classes.js). No duerme en esta sala (abajo: su cuna está en la
  // cubierta de carga, y el riel la sube): si no se la trae, sigue ahí hasta el capítulo 7. Dante
  // pasa al tercer lugar y Robles no sale de su cuna.
  pods_sin: {
    noemi: [
      { id: 'capsula1', x: 6, y: 9, name: 'Cápsula de Clara', wakes: { id: 'clara', cls: 'operadora', name: 'Clara', look: 'clara', rol: 'la operadora de radio' }, cuna: [[8, 3], [8, 4]] },
      { id: 'capsula2', x: 10, y: 9, name: 'Cápsula de Amparo', abajo: true, wakes: { id: 'amparo', cls: 'socorrista', name: 'Amparo', look: 'amparo', rol: 'la técnica de carga' } },
      { id: 'capsula3', x: 8, y: 8, name: 'Cápsula de Dante', wakes: { id: 'dante', cls: 'infante', name: 'Dante', look: 'dante', rol: 'el infante' }, cuna: [[11, 3], [11, 4]] }
    ]
  },
  // Los que siguen dormidos en las cunas frías (Q). Al enjambre no le interesan. Si la sala se
  // asegura, los despierta en el capítulo 4 quien va por refuerzos, a todos. Si se pierde quedan
  // adentro, vivos: cuando la sala se queda sin corriente, un riel baja solo las cunas ocupadas a
  // la cubierta de carga, y se los encuentra en el capítulo 7. La gente de la bodega no dormía acá. Quien
  // dormía en una cápsula tibia que se rompe, en cambio, muere en pleno deshielo. (Si a
  // Robles lo traen a la tarima sale de esta lista; si a Dante lo dejan en su cuna, entra.)
  // cuna: la suya, si no la dice su cápsula (pods).
  sleepers: [
    { id: 'robles', name: 'Robles' }
  ],
  // Si cae quien suelda y no queda otro, el relevo toma el soplete (como en la sala de popa).
  relief: { id: 'nico', cls: 'relevo' },
  // Si la sala de popa se perdió, lo que quedó adentro llega antes: esto se suma a units.
  extra: [
    { cls: 'roedor', team: 'enemy', x: 13, y: 1, ai: 'roe' },
    { cls: 'roedor', team: 'enemy', x: 3, y: 17, ai: 'roe' },
    { cls: 'cortador', team: 'enemy', x: 5, y: 16, ai: 'hunt' }
  ],
  // La tripulación arranca en la tarima, de espaldas a la consola: tres mirando a popa y
  // tres a proa (dir). El enjambre ya está en las dos puntas, pero no se lo ve hasta que
  // se corta la luz (ver la escena intro en nave2.js).
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 7, y: 8, look: 'quiroga', dir: [0, -1] },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 7, y: 10, look: 'ibarra', dir: [0, 1] },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 8, y: 8, look: 'maidana', dir: [0, -1] },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 9, y: 8, look: 'nico', dir: [0, -1] },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 8, y: 10, look: 'noemi', dir: [0, 1] },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 9, y: 10, look: 'greta', dir: [0, 1] },
    { cls: 'cortador', team: 'enemy', x: 6, y: 1, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 10, y: 17, ai: 'hunt' }
  ]
};
