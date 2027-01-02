// Las casillas del mapa: una letra por casilla. Esta tabla es la única fuente de qué se
// puede pisar, qué tapa la vista y a qué altura queda cada cosa; la usan las reglas, el
// dibujo y el editor de mapas.
//
//   walk    se puede pisar            opaque  tapa la línea de tiro
//   exit    desde ahí se escapa       wall    forma parte de un edificio
//   h       altura del piso, en casillas (la de un edificio la decide el dibujo: relieve.js)
//   grip    anclaje: las botas imantadas agarran y la descompresión no mueve a quien esté encima
//   nave    casilla de la campaña de la nave (otro juego de papeles: limpio y claro)

export const TERRAIN = {
  '.': { name: 'Cubierta', group: 'Suelo', walk: true, h: 0, hint: 'Cubierta de la avenida: chapa de casco remendada.' },
  r: { name: 'Rejilla', group: 'Suelo', walk: true, h: 0, hint: 'Rejilla sobre la maquinaria de abajo. Se pisa igual que la cubierta.' },
  p: { name: 'Chapa', group: 'Suelo', walk: true, h: 0, hint: 'Chapa estriada del callejón de servicio. Se pisa igual que la cubierta.' },
  g: { name: 'Galería', group: 'Suelo', walk: true, h: 0.4, hint: 'Piso interior de un puesto de guardia, un escalón más alto que la calle. Acá se paran los arqueros de galería.' },
  t: { name: 'Escalera', group: 'Suelo', walk: true, h: 0.5, hint: 'Medio piso de alto: une la calle con la pasarela.' },
  w: { name: 'Pasarela', group: 'Suelo', walk: true, h: 1, hint: 'Pasarela de servicio, un piso por encima de la calle. Por acá anda Lena.' },
  E: { name: 'Salida', group: 'Objetivos', walk: true, exit: true, h: 0, hint: 'Por acá escapan Cayo y los vecinos.' },
  e: { name: 'Salida alta', group: 'Objetivos', walk: true, exit: true, h: 1, hint: 'Salida de la pasarela. La busca Lena.' },
  L: { name: 'Palanca', group: 'Objetivos', opaque: true, h: 1, hint: 'Lena la acciona desde una casilla de al lado y vuelca el acueducto.' },
  '#': { name: 'Edificio', group: 'Muros', opaque: true, wall: true, h: 1.5, hint: 'No se pisa y tapa los disparos. Son contenedores apilados; pegado a un puesto de guardia, chapa blindada.' },
  c: { name: 'Chatarra', group: 'Muros', opaque: true, wall: true, h: 0.4, hint: 'Montón de chatarra. No se pisa y tapa los disparos, igual que un edificio.' },
  s: { name: 'Aspillera', group: 'Muros', wall: true, h: 0.95, hint: 'Muro blindado con ranura: no se pisa, pero deja pasar los disparos.' },
  D: { name: 'Puerta', group: 'Muros', opaque: true, wall: true, h: 1.25, hint: 'Cerrada. La abre Urraca desde una casilla de al lado.' },
  d: { name: 'Puerta abierta', group: 'Muros', walk: true, wall: true, h: 0, hint: 'Una puerta que ya arranca abierta.' },
  a: { name: 'Acueducto', group: 'Agua', opaque: true, h: 0.7, hint: 'El caño maestro de cobre sobre su zócalo. No se pisa.' },
  o: { name: 'Aliviadero', group: 'Agua', opaque: true, h: 0.7, hint: 'Boca del acueducto: por acá sale el agua cuando Lena tira de la palanca.' },

  // La nave: la sala trasera de la Candelaria.
  n: { name: 'Foso', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Piso bajo de la sala. Panel liso: la descompresión arrastra a quien esté encima.' },
  j: { name: 'Anclaje del foso', group: 'Nave', nave: true, walk: true, grip: true, h: 0, hint: 'Punto de anclaje del piso bajo: las botas agarran y la descompresión no mueve.' },
  m: { name: 'Repisa', group: 'Nave', nave: true, walk: true, h: 0.5, hint: 'Piso medio, a la entrada. De acá se baja al foso o se sube a las pasarelas.' },
  q: { name: 'Anclaje de la repisa', group: 'Nave', nave: true, walk: true, grip: true, h: 0.5, hint: 'Punto de anclaje del piso medio: las botas agarran.' },
  k: { name: 'Pasarela', group: 'Nave', nave: true, walk: true, h: 1, hint: 'Piso alto. Panel liso: la descompresión arrastra a quien esté encima.' },
  y: { name: 'Anclaje de la pasarela', group: 'Nave', nave: true, walk: true, grip: true, h: 1, hint: 'Punto de anclaje del piso alto: las botas agarran.' },
  u: { name: 'Escalera de la sala', group: 'Nave', nave: true, walk: true, h: 0.5, hint: 'Une el foso con la pasarela. No es un anclaje: la descompresión arrastra a quien esté encima.' },
  f: { name: 'Pasillo', group: 'Nave', nave: true, walk: true, grip: true, h: 0.5, hint: 'El pasillo por donde entra la tripulación. Acá no llega la descompresión.' },
  X: { name: 'Umbral', group: 'Nave', nave: true, walk: true, grip: true, h: 0.5, hint: 'La puerta de la sala, abierta.' },
  F: { name: 'Retirada', group: 'Nave', nave: true, walk: true, exit: true, grip: true, h: 0.5, hint: 'Por aquí se retira la tripulación. Si se van todos, la sala se da por perdida.' },
  H: { name: 'Mamparo', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.6, hint: 'Casco y mamparos de la nave. No se pisa y tapa los disparos.' },
  B: { name: 'Abertura', group: 'Nave', nave: true, opaque: true, wall: true, h: 0, hint: 'Un tajo en el casco. Mientras siga abierto entra enjambre; la ingeniera lo sella desde al lado.' },
  b: { name: 'Abertura sellada', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.6, hint: 'Una abertura ya soldada.' },
  M: { name: 'Maquinaria', group: 'Nave', nave: true, opaque: true, wall: true, h: 0.75, hint: 'Un bloque de maquinaria. No se pisa y tapa los disparos.' },

  // La nave: la sala de relevo, el dormitorio donde duerme el resto de la tripulación. Otro
  // juego de papeles que la sala de popa: cubierta de pizarra, a oscuras (ver «la penumbra»
  // en godot/src/render/tablero.gd).
  i: { name: 'Cubierta del dormitorio', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El piso del dormitorio: placas oscuras, a media luz.' },
  T: { name: 'Tarima de deshielo', group: 'Nave', nave: true, walk: true, grip: true, h: 0.4, hint: 'La tarima del centro del dormitorio, donde se paran las cápsulas para despertarlas.' },
  Q: { name: 'Cuna ocupada', group: 'Nave', nave: true, wall: true, h: 0, hint: 'Una cuna cerrada y fría: adentro duerme alguien. No se pisa, deja pasar los disparos y al enjambre no le interesa.' },
  K: { name: 'Cuna vacía', group: 'Nave', nave: true, wall: true, h: 0, hint: 'La cuna de una cápsula que ya no está: la de alguien que está despierto. No se pisa, pero deja pasar los disparos.' },
  W: { name: 'Mamparo del dormitorio', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.6, hint: 'Los mamparos del dormitorio, forrados de aislante. No se pisa y tapa los disparos.' },
  R: { name: 'Compuerta de salida', group: 'Nave', nave: true, walk: true, exit: true, grip: true, h: 0, hint: 'Por aquí se retira la tripulación. Si se van todos, la sala se da por perdida.' },
  V: { name: 'Conducto', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.6, hint: 'La rejilla de un conducto de aire. Mientras siga abierta sale enjambre por ella; la ingeniera la suelda desde al lado.' },
  v: { name: 'Conducto soldado', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.6, hint: 'Un conducto ya soldado.' },
  G: { name: 'Registro del piso', group: 'Nave', nave: true, h: 0, hint: 'La tapa de un registro que da a la cubierta de abajo. No se pisa. Algo grande puede reventarla; soldada, aguanta.' },
  O: { name: 'Registro reventado', group: 'Nave', nave: true, h: -0.5, hint: 'Un boquete en el piso, donde estaba la tapa del registro. No se pisa.' },
  Z: { name: 'Registro soldado', group: 'Nave', nave: true, h: 0, hint: 'La tapa del registro, soldada al piso. No se pisa.' },
  C: { name: 'Cápsula blindada', group: 'Nave', nave: true, opaque: true, wall: true, h: 0.14, hint: 'Una cápsula de sueño cerrada y fría, con el blindaje puesto. No se pisa, tapa los disparos y al enjambre no le interesa.' },
  P: { name: 'Muelle de cápsula', group: 'Nave', nave: true, walk: true, grip: true, h: 0.4, hint: 'El muelle de la tarima donde se para una cápsula para despertarla.' },
  // Suministros: quien se pare encima puede recoger una dosis de adrenalina (ver «la
  // adrenalina» en godot/src/core/game.gd). Sirve una sola vez: después queda vacía (z).
  S: { name: 'Suministros', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Un armario de suministros. Quien se pare encima puede recoger una dosis de adrenalina. Sirve una sola vez.' },
  z: { name: 'Suministros vacíos', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Un armario de suministros que ya se vació.' },

  // La nave: la cubierta central, donde la tripulación descansa (capítulo 3). El comedor
  // en el medio, los depósitos en las esquinas y, entre unos y otros, mamparos con
  // compuertas que se abren y se cierran (ver «el descanso» en godot/src/core/game.gd).
  // El pasillo de servicio usa los papeles del dormitorio (i, W, R, V).
  x: { name: 'Cubierta central', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Los pasillos y los depósitos de la cubierta central.' },
  h: { name: 'Comedor', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El piso del comedor. Las cajas que queden en el comedor cuando termine el descanso son las que cuentan.' },
  l: { name: 'Asiento', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Un asiento de la mesa del comedor. Dos que estén sentados pueden conversar; también cuenta como comedor.' },
  A: { name: 'Mesa', group: 'Nave', nave: true, wall: true, h: 0.36, hint: 'La mesa larga del comedor. No se pisa, pero deja pasar los disparos.' },
  I: { name: 'Compuerta', group: 'Nave', nave: true, opaque: true, wall: true, h: 0.7, hint: 'Una compuerta cerrada: no la pasa nadie, ni la tripulación ni el enjambre. Se abre desde la consola o a mano, desde al lado.' },
  J: { name: 'Compuerta abierta', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Una compuerta abierta. Se cierra desde la consola o a mano, si no hay nadie en el umbral.' },
  Y: { name: 'Compuerta trabada', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Una compuerta dañada, trabada a medio abrir: ya no cierra.' },
  U: { name: 'Consola de compuertas', group: 'Nave', nave: true, wall: true, h: 0.62, hint: 'Desde la casilla de al lado, quien sepa usarla abre y cierra las compuertas de la cubierta.' },
  N: { name: 'Terminal', group: 'Nave', nave: true, wall: true, h: 0.62, hint: 'Una terminal del pasillo de servicio. Se registra desde la casilla de al lado.' },

  // La nave: la sala de agricultura (La última cosecha). Cultivos alrededor de un árbol
  // enorme, a plena luz. Con las letras agotadas, estas casillas van con números y signos.
  // Los canteros cambian de casilla según cómo estén (ver «la cosecha» en
  // godot/src/core/game.gd); el tronco, el hoyo y el piso roto son lo que deja el perforador.
  0: { name: 'Sendero', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Los senderos de la sala de agricultura.' },
  1: { name: 'Cantero sano', group: 'Nave', nave: true, walk: true, h: 0.1, hint: 'Un cultivo sano. Se puede cosechar parándose encima. Con alguien de la tripulación adentro, la plaga no prende.' },
  2: { name: 'Cantero infestado', group: 'Nave', nave: true, walk: true, h: 0.1, hint: 'Un cantero tomado por la plaga: de aquí nace enjambre. Puede quemarlo cualquiera, mejor desde al lado: el fuego lastima a quien esté encima.' },
  3: { name: 'Cantero cosechado', group: 'Nave', nave: true, walk: true, h: 0.1, hint: 'Tierra removida: ya se cosechó. La plaga no prende donde no hay nada plantado.' },
  4: { name: 'Cantero perdido', group: 'Nave', nave: true, walk: true, h: 0.1, hint: 'Un cantero quemado o arrasado. Ya no da nada, ni comida ni enjambre.' },
  5: { name: 'El árbol', group: 'Nave', nave: true, opaque: true, h: 0.34, hint: 'El árbol de la sala: la mitad del aire de la nave sale de sus hojas. No se pisa y tapa los disparos.' },
  6: { name: 'Tronco caído', group: 'Nave', nave: true, h: 0, hint: 'El árbol, caído. No se pisa, pero deja pasar los disparos.' },
  7: { name: 'Hoyo', group: 'Nave', nave: true, h: -1.1, hint: 'El túnel que dejó el perforador. Baja hacia la bodega. Por aquí sube enjambre.' },
  8: { name: 'Antesala', group: 'Nave', nave: true, walk: true, h: 0, hint: 'La antesala de la sala de agricultura. El enjambre no pasa el arco: las cajas que queden aquí, en el piso o en brazos, están a salvo.' },
  9: { name: 'Arco de descontaminación', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El umbral donde baja la compuerta. El enjambre no lo cruza, pero todavía no es la antesala: aquí no se puede dejar comida, y quien quede aquí cuando se cierre no se salva.' },
  '+': { name: 'Torre de cultivo', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'Una torre de bandejas con brotes. No se pisa y tapa los disparos.' },
  '*': { name: 'Piso roto', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Por aquí pasó el perforador. Se pisa igual que un sendero.' },
  '!': { name: 'Perforador mayor', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'Ocupa todo el ancho de la grieta. Nada de lo que lleva la tripulación le hace daño.' },
  '?': { name: 'Puesto de agronomía', group: 'Nave', nave: true, wall: true, h: 0.62, hint: 'El tablero desde donde Vera vigila cada cantero.' },
  '&': { name: 'Vera', group: 'Nave', nave: true, h: 0, hint: 'Vera, la agrónoma. No pelea: vigila los canteros desde la antesala.' },

  // La nave: la garganta (capítulo 4). El túnel del perforador mayor, y la antesala de la
  // bodega, adonde lleva (ver «la garganta» en godot/src/core/game.gd).
  '~': { name: 'Túnel', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El piso del túnel: cubierta masticada y cables. Solo el carro anda por aquí.' },
  '=': { name: 'Pared del túnel', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Lo que el perforador empujó a los costados. No se pisa y tapa los disparos.' },
  '^': { name: 'La nave, entera', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Entrepisos, caños y vigas. Aquí todavía no hay túnel: lo va abriendo el perforador a medida que avanza.' },
  '%': { name: 'Escombro', group: 'Nave', nave: true, h: 0, hint: 'Un pedazo de cubierta caído. Si el carro lo choca, queda clavado y lastima a quienes van arriba.' },
  '<': { name: 'Grieta del casco', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'El casco, rajado. Mientras siga abierta entra enjambre, y con demasiadas a la vez la nave se parte.' },
  '>': { name: 'Grieta sellada', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Una grieta que ya se selló.' },
  ',': { name: 'Cubierta de carga', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El piso de la antesala de la bodega.' },
  '{': { name: 'Mamparo de carga', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Los mamparos de la antesala de la bodega. No se pisa y tapa los disparos.' },
  '|': { name: 'Columna', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'Una columna de carga. Si el perforador se estrella contra ella, se derrumba, y donde se apoyaba el casco se raja.' },
  ';': { name: 'Columna derribada', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Lo que quedó de una columna. Se puede pasar por encima, y ya no frena a nadie.' },
  '[': { name: 'Puerta de la bodega', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'La puerta de la bodega. Está cerrada, y solo la abre el capitán.' },
  ']': { name: 'Puerta vencida', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'La puerta de la bodega, vencida.' },
  ':': { name: 'Boca del túnel', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Por aquí entró el perforador, y por aquí sigue entrando enjambre.' },
  '}': { name: 'Compuerta de servicio', group: 'Nave', nave: true, opaque: true, wall: true, h: 0.7, hint: 'Por aquí llegan los que no iban en el carro.' },
  Ë: { name: 'Compuerta de servicio, abierta', group: 'Nave', nave: true, walk: true, exit: true, grip: true, h: 0, hint: 'La salida, mientras dure la cuenta. El enjambre no la pisa.' },
  '@': { name: 'El carro', group: 'Nave', nave: true, wall: true, h: 0, hint: 'El carro de carga, donde quedó. No se pisa, pero deja pasar los disparos. El perforador también puede estrellarse contra él, una vez.' },
  '$': { name: 'Pared de espuma', group: 'Nave', nave: true, h: 0, hint: 'Espuma de sellado, dura y pegajosa. Nadie la pasa mientras dure, y al perforador lo frena como una columna.' },

  // La nave: afuera, sobre el casco (capítulo 6; ver «el casco» en godot/src/core/game.gd).
  // vacio: quien es empujado ahí sale despedido. grip, en la zanja: ningún golpe empuja a
  // quien esté adentro.
  '/': { name: 'Vacío', group: 'Nave', nave: true, vacio: true, h: -9, hint: 'Nada, hasta donde se ve. Un golpe junto al borde manda ahí a cualquiera, y solo el cable trae de vuelta.' },
  _: { name: 'Casco', group: 'Nave', nave: true, walk: true, h: 0, hint: 'La chapa de la nave, por fuera. Las botas magnéticas sujetan, pero no contra un golpe.' },
  '-': { name: 'Zanja', group: 'Nave', nave: true, walk: true, grip: true, h: -0.34, hint: 'El surco que dejó el perforador mayor. A quien está adentro, ningún golpe lo empuja.' },
  '(': { name: 'Grieta del casco', group: 'Nave', nave: true, h: 0, hint: 'Una grieta del casco de la bodega. Se suelda desde la casilla de al lado, con el soplete o con espuma.' },
  ')': { name: 'Grieta soldada', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Una grieta que ya se soldó.' },
  á: { name: 'Esclusa', group: 'Nave', nave: true, walk: true, exit: true, h: 0, hint: 'La única entrada. Quien entra ya no vuelve a salir. El enjambre no la pisa.' },
  é: { name: 'Superestructura', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'Toberas, depósitos y respiraderos. No se pisa, tapa los disparos y frena a quien sale empujado.' },
  í: { name: 'Hueco en el casco', group: 'Nave', nave: true, vacio: true, h: -9, hint: 'Aquí el casco ya no está. Quien es empujado adentro sale despedido.' },
  ó: { name: 'Antena de popa', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'La antena de popa. Apunta hacia atrás.' },

  // La nave: la cubierta helada (capítulo 7; ver «la helada» en godot/src/core/game.gd). Sin
  // calefacción, con el enjambre congelado donde lo encontró el frío.
  ñ: { name: 'Cubierta helada', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Piso escarchado. Se pisa igual que cualquier cubierta.' },
  ú: { name: 'Hueco del piso', group: 'Nave', nave: true, h: -1.2, hint: 'Aquí el piso cedió. No se pisa, y quien es arrastrado adentro no vuelve a subir.' },
  Í: { name: 'Plancha', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Una plancha del piso que todavía aguanta: por aquí se cruza.' },
  ü: { name: 'Mamparo helado', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Los mamparos de la cubierta de carga, cubiertos de escarcha. No se pisa y tapa los disparos.' },
  É: { name: 'Carga', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'Cajones de carga, atados al piso. No se pisa y tapa los disparos.' },
  Ú: { name: 'Cuna escarchada', group: 'Nave', nave: true, h: 0, hint: 'Adentro duerme alguien. Se despierta desde la casilla de al lado, en dos turnos. Al enjambre no le interesa.' },
  Ü: { name: 'Cuna vacía', group: 'Nave', nave: true, h: 0, hint: 'Una cuna abierta, sin nadie adentro. No se pisa, pero deja pasar los disparos.' },
  Á: { name: 'Compuerta helada', group: 'Nave', nave: true, opaque: true, wall: true, h: 0.7, hint: 'La compuerta por donde se bajó. El hielo la trabó: por aquí no se vuelve.' },
  Ó: { name: 'Montacargas', group: 'Nave', nave: true, walk: true, h: 0.08, hint: 'La plataforma del montacargas, la única salida de la cubierta. Sube cuando están todos encima y no queda ningún bicho despierto.' },
  Ñ: { name: 'Mando del montacargas', group: 'Nave', nave: true, h: 0, hint: 'El mando del montacargas. Sube cuando están todos en la plataforma y no queda ningún bicho despierto.' },
  å: { name: 'Calefacción del depósito', group: 'Nave', nave: true, h: 0, hint: 'Se enciende desde la casilla de al lado. Derrite todo el hielo del depósito, y despiertan todos a la vez.' },

  // La nave en corte (capítulo 9; ver «el motín» en godot/src/core/game.gd): el pasillo central, las
  // salas y el puente.
  à: { name: 'Pasillo', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El pasillo que une todas las salas.' },
  â: { name: 'Sala', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El piso de una sala.' },
  è: { name: 'Puerta de la sala', group: 'Nave', nave: true, walk: true, h: 0, hint: 'El umbral queda del lado del pasillo.' },
  û: { name: 'Puerta sellada', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Detrás no hay nada.' },
  ù: { name: 'Mamparo', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Los mamparos de la nave. No se pisa y tapa los disparos.' },
  ê: { name: 'Mueble', group: 'Nave', nave: true, h: 0, hint: 'No se pisa, pero deja pasar los disparos.' },
  ô: { name: 'Mueble alto', group: 'Nave', nave: true, opaque: true, h: 0, hint: 'No se pisa y tapa los disparos.' },
  ä: { name: 'Ventanal', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'El ventanal del puente.' },

  // La nave: el motín (capítulo 9; ver «el motín» en godot/src/core/game.gd). La bóveda y el puente, una
  // en cada punta.
  ç: { name: 'Puerta de la sala', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Se cierra sola: el enjambre no la pasa. Quien esté en el piso ahí adentro está a salvo.' },
  Ç: { name: 'Puerta de la bóveda', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'La puerta blindada de la bodega. Se abre con la tarjeta del capitán.' },
  ð: { name: 'La bóveda', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Lo que había detrás de la puerta.' },
  Þ: { name: 'La baliza', group: 'Nave', nave: true, h: 0, hint: 'Mantener encendido.' },
  Ð: { name: 'El timón', group: 'Nave', nave: true, h: 0, hint: 'Desde aquí se cambia el rumbo.' },

  // La nave que gira (capítulo 8; ver src/data/sacudida.map.js y godot/src/core/cruz.gd). El tablero se
  // arma solo, con lo que quedó de piso en cada giro: estas letras no se dibujan en ningún plano.
  ā: { name: 'Sala', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Ahora es el piso. En otro giro, una pared o el techo.' },
  ē: { name: 'Agarradera', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Sostiene a una persona: quien está aquí no se cae cuando la nave gira.' },
  ī: { name: 'Manivela', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Abre la compuerta de esta sala, y sostiene a quien la mueve.' },
  ō: { name: 'Timón', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Quien lo toma queda atado: elige hacia qué lado gira la nave, y nada más.' },
  ă: { name: 'Compuerta', group: 'Nave', nave: true, walk: true, h: 0, hint: 'Cerrada, se camina por encima. Abierta, da al espacio.' },
  ū: { name: 'Pozo', group: 'Nave', nave: true, h: -1.2, hint: 'Lo que cae por aquí no para hasta la última sala. Si la compuerta de abajo está abierta, sale al espacio.' },
  ĕ: { name: 'Mueble', group: 'Nave', nave: true, h: 0.6, hint: 'Atornillado. No se pisa.' },
  ĭ: { name: 'Mamparo', group: 'Nave', nave: true, opaque: true, wall: true, h: 1.5, hint: 'Separa dos salas.' },
  ŏ: { name: 'Pared', group: 'Nave', nave: true, h: 0, hint: 'Ahora es una pared o el techo. En otro giro, el piso.' }
};

export const TILE_CHARS = Object.keys(TERRAIN);
const set = prop => new Set(TILE_CHARS.filter(ch => TERRAIN[ch][prop]));
export const WALKABLE = set('walk');
export const OPAQUE = new Set([...set('opaque'), ' ']);   // ' ' es fuera del mapa
export const EXITS = set('exit');
export const WALLS = set('wall');
export const GRIP = set('grip');
export const NAVE = set('nave');

// De una casilla a la de al lado no se sube ni se baja más que esto.
export const MAX_STEP = 0.6;
export const heightOf = ch => TERRAIN[ch]?.h ?? 0;

