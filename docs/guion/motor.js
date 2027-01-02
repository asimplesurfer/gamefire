// El guion de Cimbel según quién esté: qué líneas se dicen, quién dice cada una y cuáles
// son exclusivas de un personaje. Sigue las reglas del juego (godot/src/main.gd: scene,
// _cumple, _voz, _version, _con_datos y _con_legado). No toca la página: lo usan vista.js
// y la prueba (tools/guion/prueba.mjs).

export const SEIS = ['quiroga', 'ibarra', 'noemi', 'greta', 'maidana', 'nico'];

// Los momentos de un capítulo, en orden. Quien cae en uno falta en todos los que siguen.
// En el capítulo 3, «asedio» es desde que tiembla el piso; en el 4, el túnel («despertar» es
// la sala grande, y «final», lo que se dice cuando termina la pelea); en el 5, el descanso; en
// el 6, las dos primeras grietas («despertar» es la tercera, y «final», con la esclusa cerrada);
// en el 7, la cubierta de carga («final» es la mesa); en el 8, la nave en corte («despertar» es
// cuando alguien se va con una sala, o con la boca, y «final», la nave ya suelta); en el 9, la
// pelea («final» es desde que termina, también adentro de la bóveda).
export const MOMENTOS = ['antes', 'asedio', 'despertar', 'final'];

// Qué escenas tiene cada capítulo, en qué orden y cuándo ocurre cada una. Eso no está en
// el guion sino en el flujo del juego (godot/src/main.gd).
export const ESCENAS = {
  nave1: [
    { id: 'intro', titulo: 'Lo de siempre', momento: 'antes',
      cuando: 'Es lo primero de la campaña: el informe de los puestos en el puente, el abordaje y la llegada a la sala trasera. Están los seis.' },
    { id: 'racha', titulo: 'El aviso de la primera descompresión', momento: 'asedio',
      cuando: 'Al empezar el turno de la primera descompresión. Después se encienden los anclajes.',
      versiones: ['racha', 'rachaSinGreta', 'rachaSinCapitan', 'rachaSinLosDos', 'rachaSoloQuiroga', 'rachaSoloNico', 'rachaSolo'] }
  ],
  nave2: [
    { id: 'intro', titulo: 'Antes de entrar', momento: 'antes',
      cuando: 'Antes del nivel: el recuento en el pasillo de la sala trasera, las decisiones y la llegada a la sala de relevo.' },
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
  ],
  cosecha: [
    { id: 'intro', titulo: 'La alarma de Vera', momento: 'antes',
      cuando: 'Antes del nivel: en el puente, Ibarra lleva la cuenta de las alarmas y el capitán no contesta. Los corta Vera, desde la sala de agricultura.' },
    { id: 'temblor', titulo: 'Tiembla el piso', momento: 'asedio',
      cuando: 'Al empezar el turno {avisa}, o antes si ya no queda ningún cantero que cuidar.',
      versiones: ['temblor', 'temblorTemprano'], cual: c => c.h.temprano ? 'temblorTemprano' : 'temblor' },
    { id: 'coloso', titulo: 'Se abre el casco', momento: 'asedio',
      cuando: 'Dos turnos después: el perforador rompe el casco y se asoma. Al final de ese turno cruza la sala.' },
    { id: 'caida', titulo: 'Cae el árbol', momento: 'asedio',
      cuando: 'Cuando el perforador terminó de cruzar. Quedan {cierra} turnos para volver a la antesala.' },
    { id: 'final', titulo: 'La compuerta cerrada', momento: 'final',
      cuando: 'Cuando se cierra la compuerta, si alguien llegó a la antesala: la cuenta de la comida y la rama del árbol.' }
  ],
  tunel: [
    { id: 'intro', titulo: 'Al borde del hoyo', momento: 'antes',
      cuando: 'Antes del nivel: la tripulación se asoma al hoyo que quedó donde estaba el árbol. Se reparte la comida y se decide quiénes suben al carro.' },
    { id: 'aerosol_tunel', titulo: 'Alguien más carga con la mochila', momento: 'asedio', versiones: ['aerosol'], cual: () => 'aerosol',
      cuando: 'Cuando cae en el túnel quien llevaba el señuelo y la espuma, si Vera no puede tomar su puesto.' },
    { id: 'radio', titulo: 'Voy por refuerzos', momento: 'asedio',
      cuando: 'Al empezar el turno en que el carro ya pasó la mitad del túnel: por radio, quien se quedó arriba avisa por dónde va a bajar, y con quiénes.' },
    { id: 'lejos', titulo: 'Un golpe, más adelante', momento: 'asedio',
      cuando: 'La primera vez que el perforador golpea la puerta de la bodega con el carro todavía en el túnel.' },
    { id: 'proyector', titulo: 'Vera toma el proyector', momento: 'despertar',
      cuando: 'Cuando cae Clara. Si cayó en el túnel, Vera la reemplaza al llegar a la sala; si cayó en la sala, enseguida.' },
    { id: 'sala', titulo: 'La sala grande', momento: 'despertar',
      cuando: 'Cuando todos los del carro llegaron a la antesala de la bodega. Por la compuerta de servicio entran los que se habían quedado arriba.' },
    { id: 'abierto', titulo: 'La garganta a la vista', momento: 'despertar',
      cuando: 'La primera vez que el perforador se estrella contra una columna, el carro o una pared de espuma.' },
    { id: 'furia', titulo: 'Los llama', momento: 'despertar',
      cuando: 'Cuando le queda la mitad de la vida. Desde entonces entra el doble de enjambre por la boca del túnel.' },
    { id: 'puerta', titulo: 'La puerta se dobla', momento: 'despertar',
      cuando: 'Cuando a la puerta de la bodega le quedan tres golpes o menos.' },
    { id: 'aerosol', titulo: 'Alguien más carga con la mochila', momento: 'final',
      cuando: 'Cuando cae en la sala quien llevaba el señuelo y la espuma, si Vera no puede tomar su puesto.' },
    { id: 'vencida', titulo: 'La puerta se parte', momento: 'final',
      cuando: 'Cuando la puerta de la bodega no aguanta más: el perforador la atraviesa con la cabeza y queda trabado contra otra. Desde ahí corren {cuenta} turnos para salir por la compuerta de servicio.' },
    { id: 'tarjeta', titulo: 'La tarjeta del capitán', momento: 'final',
      cuando: 'Cuando el capitán llega a la compuerta de servicio y va a salir, si todavía queda gente adentro.' },
    { id: 'frenada', titulo: 'La segunda puerta', momento: 'final',
      cuando: 'Enseguida, si el capitán detiene la apertura. Quedan {frena} turnos para matar al perforador antes de que tire la segunda puerta: si la tira, se pierde la partida.' },
    { id: 'pared', titulo: 'Un golpe más', momento: 'final',
      cuando: 'Cuando a la segunda puerta le queda un turno, si el perforador sigue vivo.' },
    { id: 'adentro', titulo: 'Del otro lado del vidrio', momento: 'final',
      cuando: 'Cuando se termina la cuenta, si alguien no llegó a salir: lo último que dicen por la radio.' },
    { id: 'limpiar', titulo: 'Los que quedan', momento: 'final',
      cuando: 'Cuando cae el perforador y todavía hay enjambre en la sala. Ya no llega más, y falta limpiarla.' },
    { id: 'final', titulo: 'Quería entrar', momento: 'final',
      cuando: 'Cuando cayó el perforador y no queda enjambre: las grietas que quedaron, y la pregunta por la bodega.' },
    { id: 'retirada', titulo: 'La antesala se abre al vacío', momento: 'final',
      cuando: 'Si la puerta de la bodega no aguanta y nadie detiene la apertura, o si caen todos los que iban en el carro. La sala se pierde y la campaña sigue.' }
  ],
  nave3: [
    { id: 'intro', titulo: 'La mesa', momento: 'antes',
      cuando: 'Antes del nivel: la primera comida caliente desde el abordaje. Quien se lleva la tarjeta del capitán se levanta y se va.' },
    { id: 'proyector', titulo: 'Vera toma el proyector', momento: 'asedio',
      cuando: 'Cuando cae Clara: Vera, que repartía la comida, deja la mesa y toma su puesto.' },
    { id: 'llegada', titulo: 'El pasillo de servicio', momento: 'asedio',
      cuando: 'Al empezar el turno {llega}: quien se llevó la tarjeta aparece, solo, en el pasillo de servicio de babor.' },
    { id: 'tarjeta', titulo: 'La tarjeta, en el registro', momento: 'asedio',
      cuando: 'Apenas llega, si hay alguien sentado a la consola de compuertas. Qué se dice depende de quién sea.',
      versiones: ['tarjeta', 'tarjetaNico', 'tarjetaMando'], cual: c => c.h.escenaTarjeta },
    { id: 'anulada', titulo: 'La tarjeta, anulada', momento: 'asedio',
      cuando: 'Enseguida, si el capitán mandó anular la tarjeta.' },
    { id: 'prueba_radio', titulo: 'Primera terminal: la radio', momento: 'asedio', prueba: 1,
      cuando: 'Cuando quien lleva la tarjeta registra la terminal del cuarto de radio.' },
    { id: 'prueba_cartas', titulo: 'Segunda terminal: las cartas', momento: 'asedio', prueba: 2,
      cuando: 'Cuando registra la terminal del cuarto de cartas.' },
    { id: 'prueba_manifiesto', titulo: 'Tercera terminal: el manifiesto', momento: 'asedio', prueba: 3,
      cuando: 'Cuando registra la terminal del sobrecargo.' },
    { id: 'prueba_orden', titulo: 'Cuarta terminal: la orden de zarpe', momento: 'asedio', prueba: 4,
      cuando: 'Cuando registra la terminal del archivo del capitán.' },
    { id: 'retirada', titulo: 'La retirada', momento: 'asedio',
      cuando: 'Cuando quien lleva la tarjeta sale por la compuerta por donde entró, antes del cambio de guardia.' },
    { id: 'tarde', titulo: 'Lo echan en falta', momento: 'final',
      cuando: 'Si el descanso termina y sigue en el pasillo de servicio.' },
    { id: 'final', titulo: 'Cambio de guardia', momento: 'final',
      cuando: 'Al final del último turno: lo que se trajo, lo que quedó abierto y, si el capitán lo sabe, qué hace con quien le robó.' }
  ],
  casco: [
    { id: 'intro', titulo: 'Del otro lado de la puerta', momento: 'antes',
      cuando: 'Antes del nivel: la esclusa, quién va atado con quién y lo que se ve al salir. Los cuerpos, si los hay; después, el enjambre entero; después, el planeta.' },
    { id: 'mochilas', titulo: 'Nadie que sepa soldar', momento: 'asedio',
      cuando: 'Cuando caen afuera los dos que saben soldar y todavía quedan grietas: desde ahí, todos pueden cerrarlas con la espuma de su traje.' },
    { id: 'charla1', titulo: 'Primera grieta: la radio', momento: 'asedio', grieta: 1,
      cuando: 'Al cerrar la primera grieta, sea cual sea. Con el canal abierto: lo que se dice lo oyen todos.' },
    { id: 'tercera', titulo: 'Se abre la tercera', momento: 'asedio', grieta: 2,
      cuando: 'Al salir hay dos grietas a la vista. Al cerrar la de arriba a la izquierda, sea la primera o la segunda, se abre otra junto a la antena.' },
    { id: 'charla2', titulo: 'Segunda grieta: la carga', momento: 'asedio', grieta: 2,
      cuando: 'Al cerrar la segunda.' },
    { id: 'charla3', titulo: 'Tercera grieta: el planeta', momento: 'despertar', grieta: 3,
      cuando: 'Al cerrar la tercera. Desde ahí el enjambre sube por todos los bordes y hay que volver.' },
    { id: 'antena', titulo: 'La antena de popa', momento: 'despertar',
      cuando: 'Si alguien llega hasta la antena y la revisa. Quien le discute al capitán no entra sin verla.' },
    { id: 'final', titulo: 'Los que entran', momento: 'final',
      cuando: 'Con las tres grietas cerradas y la esclusa también: quién sale con el capitán y quién espera a quien le discute.' },
    { id: 'retirada', titulo: 'Quedan grietas abiertas', momento: 'final',
      cuando: 'Si se vuelve a la esclusa con alguna sin cerrar. La bodega se pierde y la campaña sigue.' }
  ],
  // cuna: a quién se despierta ahí; tras: a quiénes ya despertaron al llegar a esa parte
  helada: [
    { id: 'intro', titulo: 'No alcanzamos', momento: 'antes',
      cuando: 'Antes del nivel: en el puente se decide quiénes bajan. El capitán y el primer oficial se quedan, cada uno por no dejarle el timón al otro. Después, la cubierta de carga, a oscuras.' },
    { id: 'encendida', titulo: 'La primera cuna', momento: 'asedio',
      cuando: 'Cuando alguien enciende la primera cuna. Abrirla lleva otra acción, en otro turno.' },
    { id: 'despiertan', titulo: 'Se quedan sin hielo', momento: 'asedio',
      cuando: 'La primera vez que el calor de la tripulación despierta a un bicho congelado.' },
    { id: 'despierta_duarte', titulo: 'Duarte', momento: 'asedio', cuna: 'duarte',
      cuando: 'Cuando alguien abre su cuna, en el dormitorio de carga. Quien lo hace le cuenta lo que pasó.' },
    { id: 'despierta_dante', titulo: 'Dante', momento: 'asedio', cuna: 'dante',
      cuando: 'Si todavía dormía: su cuna está en el dormitorio de carga, y despertarlo no hace falta para terminar.' },
    { id: 'despierta_robles', titulo: 'Robles', momento: 'asedio', cuna: 'robles',
      cuando: 'Si todavía dormía: su cuna está en el dormitorio de carga, y despertar a Robles no hace falta para terminar.' },
    { id: 'despierta_clara', titulo: 'Clara', momento: 'asedio', cuna: 'clara',
      cuando: 'Si todavía dormía: su cuna está en el dormitorio de carga, y despertarla no hace falta para terminar.' },
    { id: 'galeria', titulo: 'La galería rota', momento: 'asedio', tras: ['duarte'],
      cuando: 'La primera vez que alguien pisa la galería.' },
    { id: 'fondo', titulo: 'Detrás de la carga', momento: 'asedio', tras: ['duarte'],
      cuando: 'Al llegar al fondo de la galería: aparece una cuna que no estaba en la lista.' },
    { id: 'despierta_amparo', titulo: 'Amparo', momento: 'asedio', cuna: 'amparo',
      cuando: 'Cuando alguien abre su cuna, al fondo de la galería.' },
    { id: 'pasillo', titulo: 'El pasillo', momento: 'asedio', tras: ['duarte', 'amparo'],
      cuando: 'La primera vez que alguien pisa el pasillo angosto.' },
    { id: 'puerta', titulo: 'La cuna sin número', momento: 'asedio', tras: ['duarte', 'amparo'],
      cuando: 'Al final del pasillo: aparece la tercera cuna.' },
    { id: 'despierta_lucio', titulo: 'Lucio', momento: 'asedio', cuna: 'lucio',
      cuando: 'Cuando alguien abre su cuna, a la salida del pasillo.' },
    { id: 'entrada', titulo: 'El control de la calefacción', momento: 'asedio', tras: ['duarte', 'amparo', 'lucio'],
      cuando: 'Al llegar a la entrada del depósito, al lado del control: las dos maneras de pasar.' },
    { id: 'calefaccion', titulo: 'Despiertan todos', momento: 'asedio', tras: ['duarte', 'amparo', 'lucio'],
      cuando: 'Si alguien la enciende: se derrite todo el hielo del depósito y despiertan todos a la vez.' },
    { id: 'deposito', titulo: 'El depósito', momento: 'asedio', tras: ['duarte', 'amparo', 'lucio'],
      cuando: 'La primera vez que alguien pisa el depósito. Al fondo hay una pared ciega, hasta ahí llegó el enjambre, y en el rincón está el montacargas: la única forma de subir.' },
    { id: 'final', titulo: '¿Quién abrió la bodega?', momento: 'final',
      cuando: 'Con los tres despiertos, todos en la plataforma del montacargas y nadie del enjambre despierto: de vuelta en el comedor. Los que sigan congelados no lo impiden.' }
  ],
  peso: [
    { id: 'intro', titulo: 'En la mesa', momento: 'antes',
      cuando: 'Antes del nivel: la mañana siguiente, en el comedor. El capitán va a contestar lo que le preguntan, y la nave se frena de golpe.' },
    { id: 'helados', titulo: 'Los de abajo', momento: 'asedio',
      cuando: 'Si en el capítulo anterior quedaron bichos congelados: cuando empiezan a subir por la cubierta de carga.' },
    { id: 'primera', titulo: 'La que no se suelta', momento: 'asedio',
      cuando: 'Cuando se va la primera sala. Alguien hace la cuenta: la bodega pesa más que las seis salas juntas.' },
    { id: 'mordida', titulo: 'Esa no cuenta', momento: 'asedio',
      cuando: 'La primera vez que la boca alcanza una sala que nadie soltó.' },
    { id: 'sello', titulo: 'Quién cortó el sello', momento: 'asedio',
      cuando: 'Cuando alguien levanta un fardo del dormitorio, o llega hasta la palanca del fondo: aparece la sierra con que cortaron el sello de la bodega.' },
    { id: 'perdido', titulo: 'No hubo tiempo', momento: 'despertar',
      cuando: 'La primera vez que alguien se va con una sala, o que la boca se cierra sobre alguien.' },
    { id: 'final', titulo: 'Media nave', momento: 'final',
      cuando: 'Cuando se va la cuarta sala: la nave se suelta, y el gigante queda atrás.' }
  ],
  motin: [
    { id: 'intro', titulo: 'Abra la bóveda', momento: 'antes',
      cuando: 'Antes del nivel: la noche anterior, en el camarote del capitán, y después en la mesa. Ahí se contesta, cada uno elige un lado, y quien juega elige a quién seguir.' },
    { id: 'caido', titulo: 'Alguien en el suelo', momento: 'asedio',
      cuando: 'La primera vez que alguien de la tripulación cae. Nadie muere de una vez: queda en el suelo.' },
    { id: 'mordido', titulo: 'Uno de ellos lo encontró', momento: 'asedio',
      cuando: 'La primera vez que el enjambre alcanza a alguien que está en el suelo. Quedan unos turnos para quitárselo de encima.' },
    { id: 'comido', titulo: 'No llegó nadie', momento: 'asedio',
      cuando: 'La primera vez que el enjambre termina con alguien que estaba en el suelo.' },
    { id: 'rematado', titulo: 'Ya estaba en el suelo', momento: 'asedio',
      cuando: 'La primera vez que alguien termina con quien estaba en el suelo. Solo se puede si el capitán se calló.' },
    { id: 'final', titulo: 'La puerta se abre', momento: 'final',
      cuando: 'Cuando termina la pelea, gane quien gane: de ahí, hasta la puerta de la bóveda.' },
    { id: 'adentro', titulo: 'Adentro', momento: 'final', boveda: true,
      cuando: 'Al entrar en la bóveda. Desde aquí no hay turnos: se camina, y se mira lo que hay.' },
    { id: 'mira_placa', titulo: 'El atril', momento: 'final', boveda: true, opcional: true,
      cuando: 'Opcional: si alguien mira de cerca la chapa que está delante de la baliza.' },
    { id: 'mira_carga', titulo: 'Los cajones', momento: 'final', boveda: true, opcional: true,
      cuando: 'Opcional: si alguien mira de cerca los suministros para la colonia.' },
    { id: 'mira_rumbo', titulo: 'El mapa', momento: 'final', boveda: true, opcional: true,
      cuando: 'Opcional: si alguien mira de cerca el mapa de luz.' },
    { id: 'mira_enjambre', titulo: 'El enjambre', momento: 'final', boveda: true, opcional: true,
      cuando: 'Opcional: si alguien camina hasta la pared del fondo.' },
    { id: 'mira_baliza', titulo: 'Mantener encendido', momento: 'final', boveda: true,
      cuando: 'Cuando alguien se acerca a la baliza. Con esta escena termina el capítulo.' }
  ]
};

// Los estados posibles de cada personaje.
//   Los seis, capítulo 1:  vivo · cae (antes de la primera racha)
//   Los seis, capítulo 2:  vivo · antes (cayó en popa) · asedio (cae al empezar el asedio)
//                          · final (cae después del deshielo, antes de la última escena)
//   La tropa, capítulo 2:  despierta · rota (se rompe su cápsula) · final (despierta y cae)
//   Los seis, capítulo 3:  vivo · antes (cayó en una sala anterior) · asedio (cae antes de
//                          que tiemble el piso) · adentro (queda del otro lado de la
//                          compuerta: muere cuando se cierra)
//   La tropa, capítulo 3:  despierta · dormida (no se despertó a nadie en su cápsula) ·
//                          muerta (murió antes) · asedio · adentro
//   Los seis, capítulo 4:  vivo · antes (cayó en una sala anterior) · tunel (cae en el
//                          túnel; solo quien va en el carro) · sala (cae en la sala grande)
//   La tropa, capítulo 4:  despierta · dormida · muerta · tunel · sala · adentro
//   Los relevos, capítulo 4: vivo · tunel · sala · adentro
//                          (adentro: no sale a tiempo y se lo lleva el vacío; solo si la
//                          antesala se abre, fin 'bodega')
//   Los seis, capítulo 5:  vivo · antes (cayó en una sala anterior) · asedio (cae durante el
//                          descanso: está en la mesa de entrada y falta después)
//   La tropa, capítulo 5:  despierta · dormida · muerta · asedio
//   Los relevos, capítulo 5: quien tomó el puesto de otro (Vera, el de Clara). vivo ·
//                          antes (lo tomó, y cayó en un capítulo anterior) · asedio
//   En el 5 y en el 6, todos: antesala (quedó en la antesala cuando se abrió al vacío; solo
//                          si se abrió)
//   Los seis, capítulo 6:  vivo · antes (cayó en una sala anterior) · vacio (se lo llevó una
//                          racha: su cuerpo sigue a la nave) · barrido (salió con la sala de
//                          agricultura) · lanzado (lo mandó al vacío el capitán) · asedio (cae
//                          antes de cerrar la primera grieta) · final (cae al volver a la esclusa)
//   La tropa, capítulo 6:  despierta · dormida · muerta · vacio · barrido · asedio · final
//   Los relevos, capítulo 6: vivo · antes · asedio · final
//   Los seis, capítulo 7:  vivo · antes · asedio (cae abajo, antes de despertar a nadie) ·
//                          final (cae en el depósito). Solo cae quien baja.
//   La tropa, capítulo 7:  despierta · dormida (sigue en su cuna) · rescatada (dormía, y
//                          alguien abre su cuna abajo) · muerta · asedio · final
//   Los relevos, capítulo 7: vivo · antes · asedio · final
//   Los nuevos, capítulo 7: vivo · luego (lo despiertan al final, después de los demás) ·
//                          final (cae en el depósito)
//   Todos, capítulo 8:     vivo o despierta · antes o muerta · asedio (cae peleando, antes de
//                          soltar la primera sala) · sala (se va con una sala) · boca (se lo lleva
//                          el gigante) · final (cae antes de que se vaya la cuarta). Duarte, Amparo
//                          y Lucio ya no pueden estar dormidos
//   Todos, capítulo 9:     vivo o despierta · antes o muerta · antesala (quedó en la antesala cuando
//                          se abrió, en el capítulo 4) · cae (queda en el suelo, y se levanta al
//                          terminar) · comido (lo encuentra el enjambre) · rematado (en el suelo, y
//                          no fue el enjambre)
//   Amparo es de los nuevos, salvo que Noemí haya muerto en la sala de popa: entonces la
//   despiertan en el capítulo 2, y de ahí en más es de la tropa (en el 7, si no está dormida,
//   su cuna está vacía).
export const ESTADOS = {
  nave1: { seis: ['vivo', 'cae'] },
  nave2: { seis: ['vivo', 'antes', 'asedio', 'final'], tropa: ['despierta', 'rota', 'final'] },
  cosecha: { seis: ['vivo', 'antes', 'asedio', 'adentro'], tropa: ['despierta', 'dormida', 'muerta', 'asedio', 'adentro'] },
  tunel: { seis: ['vivo', 'antes', 'tunel', 'sala', 'adentro'], tropa: ['despierta', 'dormida', 'muerta', 'tunel', 'sala', 'adentro'], relevos: ['vivo', 'tunel', 'sala', 'adentro'] },
  nave3: { seis: ['vivo', 'antes', 'asedio', 'antesala'], tropa: ['despierta', 'dormida', 'muerta', 'asedio', 'antesala'], relevos: ['vivo', 'antes', 'asedio', 'antesala'] },
  casco: { seis: ['vivo', 'antes', 'vacio', 'barrido', 'lanzado', 'antesala', 'asedio', 'final'], tropa: ['despierta', 'dormida', 'muerta', 'vacio', 'barrido', 'antesala', 'asedio', 'final'], relevos: ['vivo', 'antes', 'antesala', 'asedio', 'final'] },
  helada: { seis: ['vivo', 'antes', 'asedio', 'final'], tropa: ['despierta', 'dormida', 'rescatada', 'muerta', 'asedio', 'final'], relevos: ['vivo', 'antes', 'asedio', 'final'], nuevos: ['vivo', 'luego', 'final'] },
  peso: { seis: ['vivo', 'antes', 'asedio', 'sala', 'boca', 'final'], tropa: ['despierta', 'dormida', 'muerta', 'asedio', 'sala', 'boca', 'final'], relevos: ['vivo', 'antes', 'asedio', 'sala', 'boca', 'final'] },
  motin: { seis: ['vivo', 'antes', 'antesala', 'cae', 'comido', 'rematado'], tropa: ['despierta', 'dormida', 'muerta', 'antesala', 'cae', 'comido', 'rematado'], relevos: ['vivo', 'antes', 'antesala', 'cae', 'comido', 'rematado'] }
};

// Qué le pasa a cada sala en el capítulo 8: se queda con la nave, se suelta o se la lleva la boca.
const SALA = ['queda', 'suelta', 'mordida'];

// Lo demás que se puede tocar en los capítulos 3 a 9, con los valores que admite.
// (Quiénes suben al carro, en el 4, quiénes bajan, en el 7, quién despierta a quién y quiénes
// desconfían del capitán, en el 9, van aparte.)
export const AJUSTES = {
  cosecha: { comida: [0, 2, 5, 8], rama: ['comida', 'medicina', 'aire'], temprano: [false, true] },
  tunel: {
    despensa: [0, 1, 3, 6], racion: ['entera', 'media', 'ayuno'],
    popa: [false, true], lejos: [false, true], espuma: [0, 1, 2, 4], apuro: [false, true], grietas: [0, 1, 2, 4],
    fin: ['mayor', 'detenida', 'bodega', 'temprano', 'carro']
  },
  nave3: {
    despensa: [0, 1, 3, 6], racion: ['entera', 'media', 'ayuno'],
    popa: [false, true], relevo: [false, true], antesala: ['no', 'rota', 'abierta', 'perdida'], grietas: [0, 1, 2, 4],
    raciones: [0, 1, 2], botiquin: [0, 1, 2], otras: [0, 1, 2, 3, 4], abiertas: [0, 1, 2, 4],
    tarjeta: ['calla', 'avisa'], pruebas: [0, 1, 2, 3, 4], destino: ['retirado', 'tarde', 'cayo'],
    juicio: ['nada', 'preso', 'espacio']
  },
  casco: {
    despensa: [0, 1, 3, 6], racion: ['entera', 'media', 'ayuno'],
    popa: [false, true], relevo: [false, true], antesala: [false, true], pruebas: [0, 1, 2, 3, 4], trato: ['nada', 'sabe', 'preso'],
    previa: ['alta', 'media', 'baja'],
    radio: ['confiesa', 'calla', 'niega'], carga: ['confiesa', 'calla', 'niega'], planeta: ['mision', 'seguir', 'despues'],
    antena: ['juntos', 'suelta', 'no'], revisa: ['nadie', 'contra', 'capitan'],
    cerradas: [0, 1, 2, 3]
  },
  helada: {
    despensa: [0, 1, 3, 6], racion: ['entera', 'media', 'ayuno'],
    relevo: [false, true], antesala: ['no', 'rota', 'perdida'], bodega: [false, true], preso: [false, true], previa: ['alta', 'media', 'baja'],
    carga: ['confiesa', 'calla', 'niega']
  },
  peso: {
    despensa: [0, 1, 3, 6], racion: ['entera', 'media', 'ayuno'],
    perdida: [false, true], heladas: [false, true], preso: [false, true], previa: ['alta', 'media', 'baja'],
    planeta: ['mision', 'seguir', 'despues'], carga: ['confiesa', 'calla', 'niega'],
    sala_carga: SALA, sala_taller: SALA, sala_enfermeria: SALA, sala_despensa: SALA, sala_dormitorio: SALA, sala_comedor: SALA,
    salvo_repuestos: [0, 1, 2], salvo_botiquin: [0, 1, 2], salvo_comida: [0, 1, 2], salvo_recuerdos: [0, 1, 2],
    halla: ['nadie', 'noemi', 'greta', 'maidana', 'nico', 'dante', 'robles', 'clara', 'duarte', 'amparo', 'lucio', 'vera', 'ibarra', 'quiroga'],
    bodega: ['orden', 'mentira', 'admite'], sello: ['expone', 'calla']
  },
  motin: {
    despensa: [0, 2, 4], previa: ['suelta', 'alta', 'media', 'baja'], pruebas: [0, 1, 2, 3, 4],
    antesala: [false, true], perdida: [false, true], comedor: [false, true], preso: [false, true],
    saco: ['quiroga', 'ibarra', 'noemi', 'greta', 'maidana', 'nico', 'dante', 'robles', 'clara'],
    respuesta: ['verdad', 'calla'], bando: ['mision', 'planeta'], fin: ['reducido', 'llegan', 'nadie'], charla: ['habla', 'tarde'],
    destino: ['perdona', 'encierra', 'espacio', 'baliza', 'sigue', 'baja']
  }
};

// Cuánto se movió la lealtad de cada uno en los capítulos anteriores, según cómo llegan; y sus
// extremos, y lo que cuesta un capítulo sin comer (LEAL_TOPE y LEAL_AYUNO, en
// godot/src/core/game.gd).
const PREVIA = { alta: 3, media: 0, baja: -4 };
const LEAL_TOPE = 5, LEAL_AYUNO = -1;

// Cuántas cajas gasta cada ración (RACIONES, en godot/src/core/game.gd).
const RACIONES = { entera: 2, media: 1, ayuno: 0 };

// A quiénes sube el juego al carro si no se elige (SUBEN_PRIMERO, en godot/src/core/game.gd):
// primero quien sabe soldar, y después en este orden.
const SUBEN_PRIMERO = ['greta', 'maidana', 'quiroga', 'dante', 'robles', 'nico', 'noemi', 'amparo', 'ibarra'];

const NUMEROS = ['ninguno', 'uno', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve', 'diez'];
const NUMERAS = ['ninguna', 'una', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve', 'diez'];

export function capitulo(datos, capId) {
  return datos.capitulos.find(c => c.id === capId);
}

// Quiénes llegan despiertos sin partida anterior: los del protocolo. Quien toma el puesto de otro
// (Amparo, el de Noemí) solo cuenta si ese otro falta desde el principio: ver tropaDe.
function tropaInicial(c) {
  return Object.fromEntries(c.tropa.map(x => [x.id, x.protocolo || x.sin ? 'despierta' : 'dormida']));
}

// ¿Pudo morir en la sala de popa? De quien «cayó antes» no se sabe cuándo: se da por hecho.
function faltoEnPopa(e, id) {
  return ['antes', 'vacio'].includes(e.seis[id]);
}

// Los que pueden haber despertado en la sala de relevo, en esta partida.
function tropaDe(cap, e) {
  return cap.tropa.filter(x => !x.sin || faltoEnPopa(e, x.sin)).map(x => x.id);
}

// La partida de la que se parte: todos vivos, la sala de popa asegurada, el protocolo.
export function estadoInicial(datos) {
  const e = {};
  for (const c of datos.capitulos) {
    e[c.id] = { seis: Object.fromEntries(c.tripulacion.map(id => [id, 'vivo'])) };
    if (c.capsulas) {
      e[c.id].tropa = Object.fromEntries([...c.capsulas, ...Object.values(c.capsulasSin).flat()].map(p => [p.quien, 'despierta']));
      e[c.id].perdida = false;
      e[c.id].capsulas = c.protocolo;
      e[c.id].deshielo = 'normal';
      e[c.id].senuelo = false;
    }
    if (c.cosecha) {
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        comida: 5, rama: 'comida', temprano: false
      });
    }
    if (c.tunel) {
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        relevos: { [c.suplente.quien]: 'vivo' }, carro: [],
        despensa: 3, racion: 'media', popa: false, lejos: false, espuma: 2, apuro: false, grietas: 0, fin: 'mayor'
      });
    }
    if (c.descanso) {
      // sin partida anterior: despiertos los del protocolo, las salas en pie
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        despensa: 3, racion: 'media', popa: false, relevo: false, antesala: 'no', grietas: 0, raciones: 2, botiquin: 1, otras: 1, abiertas: 0,
        tarjeta: 'calla', pruebas: 2, destino: 'retirado', juicio: 'nada'
      });
      if (c.suplente) e[c.id].relevos = { [c.suplente.quien]: 'vivo' };
    }
    if (c.casco) {
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        relevos: { [c.suplente.quien]: 'vivo' },
        despensa: 3, racion: 'media', popa: false, relevo: false, antesala: false, pruebas: 2, trato: 'nada', previa: 'alta',
        radio: 'confiesa', carga: 'confiesa', planeta: 'mision', antena: 'juntos', revisa: 'contra', cerradas: 3
      });
    }
    if (c.helada) {
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        relevos: { [c.suplente.quien]: 'vivo' }, nuevos: Object.fromEntries(c.helada.cunas.map(id => [id, 'vivo'])),
        bajan: [], por: { duarte: 'maidana', amparo: 'nico', lucio: 'noemi' },
        despensa: 3, racion: 'media', relevo: false, antesala: 'no', bodega: false, preso: false, previa: 'alta', carga: 'calla'
      });
    }
    if (c.peso) {
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        relevos: { [c.suplente.quien]: 'vivo' },
        despensa: 3, racion: 'media', perdida: false, heladas: true, preso: false, previa: 'media', planeta: 'despues', carga: 'calla',
        sala_carga: 'mordida', sala_taller: 'suelta', sala_enfermeria: 'suelta', sala_despensa: 'suelta', sala_dormitorio: 'suelta', sala_comedor: 'queda',
        salvo_repuestos: 0, salvo_botiquin: 1, salvo_comida: 2, salvo_recuerdos: 1,
        halla: 'noemi', bodega: 'admite', sello: 'calla'
      });
    }
    if (c.motin) {
      // sin partida anterior: todos a la mesa, con la confianza que trae el capítulo suelto
      Object.assign(e[c.id], {
        tropa: tropaInicial(c),
        relevos: { [c.suplente.quien]: 'vivo' }, desconfian: [],
        despensa: 2, previa: 'suelta', pruebas: 3, antesala: false, perdida: false, comedor: false, preso: false, saco: c.motin.saco,
        respuesta: 'verdad', bando: 'mision', fin: 'reducido', charla: 'habla', destino: 'perdona'
      });
    }
  }
  return e;
}

// "A", "A y B", "A, B y C"; antes de Ibarra, "e" (como _lista en el juego).
export function lista(nombres) {
  if (nombres.length <= 1) return nombres[0] || '';
  const ultimo = nombres[nombres.length - 1];
  return `${nombres.slice(0, -1).join(', ')} ${/^h?i(?!e)/i.test(ultimo) ? 'e' : 'y'} ${ultimo}`;
}

function mayuscula(t) {
  return t.charAt(0).toUpperCase() + t.slice(1);
}

// Lo que se deduce de un estado: quién cayó antes, cuántas cápsulas hay en la tarima, cómo
// termina la sala. e es el estado de ese capítulo.
export function hechos(datos, capId, e) {
  const cap = capitulo(datos, capId);
  const h = { cap, bajas: [], enTarima: [], rotas: [], abiertas: [], dormidos: [], salaPerdida: false, seDecide: false };
  h.duermen = (cap.tropa || []).filter(x => !x.sin && e.tropa[x.id] === 'dormida').map(x => x.id);      // nadie los despertó todavía
  if (cap.cosecha) return hechosDeLaCosecha(cap, e, h);
  if (cap.tunel) return hechosDelTunel(cap, e, h);
  if (cap.descanso) return hechosDelDescanso(cap, e, h);
  if (cap.casco) return hechosDelCasco(datos, cap, e, h);
  if (cap.helada) return hechosDeLaHelada(datos, cap, e, h);
  if (cap.peso) return hechosDelPeso(datos, cap, e, h);
  if (cap.motin) return hechosDelMotin(datos, cap, e, h);
  if (!cap.capsulas) return h;
  h.bajas = cap.tripulacion.filter(id => e.seis[id] === 'antes');
  h.seDecide = h.bajas.length > 1;                    // con varias bajas se puede saltar el protocolo
  h.nCapsulas = h.seDecide ? e.capsulas : cap.protocolo;
  // sin Noemí, la segunda es la de Amparo, que no duerme en esta sala
  const falta = Object.keys(cap.capsulasSin).find(id => e.seis[id] === 'antes');
  h.capsulas = falta ? cap.capsulasSin[falta] : cap.capsulas;
  h.orden = h.capsulas.map(p => p.quien);             // el orden en que se traen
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

// Lo que se deduce de un estado de la sala de agricultura: quién llega, quién cae en ella,
// quién queda del otro lado de la compuerta y cuánta comida se salva.
function hechosDeLaCosecha(cap, e, h) {
  const tropa = tropaDe(cap, e);
  h.enTarima = tropa;                                   // en la página, ninguno queda «en su cuna»
  h.orden = tropa;
  const estado = id => e.seis[id] ?? e.tropa[id];
  const todos = [...cap.tripulacion, ...tropa];
  h.bajas = todos.filter(id => ['antes', 'muerta'].includes(estado(id)));
  h.aBordo = todos.filter(id => !['antes', 'muerta', 'dormida'].includes(estado(id)));
  h.caen = todos.filter(id => estado(id) === 'asedio');
  h.adentro = todos.filter(id => estado(id) === 'adentro');
  h.salen = h.aBordo.filter(id => !h.caen.includes(id) && !h.adentro.includes(id));
  // si murió quien tenía el puesto, al terminar lo toma su relevo
  const sup = cap.suplente;
  h.suplente = sup && [...h.bajas, ...h.caen, ...h.adentro].includes(sup.de) ? { ...sup, desde: 'final' } : null;
  h.temprano = !!e.temprano;
  h.comida = e.comida;
  h.rama = e.rama;
  return h;
}

// Lo que se deduce de un estado del capítulo 4: quién sube al carro, quién va por refuerzos y
// a quiénes despierta, quién lleva el señuelo en cada momento, quién cae y cómo termina. Son
// las reglas de «la garganta» en godot/src/core/game.gd (riders, _quien_rescata,
// _pasar_aerosol, _llegan_los_refuerzos y _check_tunel).
function hechosDelTunel(cap, e, h) {
  const tropa = tropaDe(cap, e);
  const T = cap.tunel;
  const sup = cap.suplente;
  h.enTarima = tropa;                                   // en la página, ninguno queda «en su cuna»
  h.orden = tropa;
  const estado = id => id === sup.quien ? e.relevos[id] : e.seis[id] ?? e.tropa[id];
  h.bajas = [...cap.tripulacion, ...tropa].filter(id => ['antes', 'muerta'].includes(estado(id)));
  h.aBordo = [...cap.tripulacion, ...tropa].filter(id => !['antes', 'muerta', 'dormida'].includes(estado(id)));
  if (h.bajas.includes(sup.de)) h.aBordo.push(sup.quien);       // la operadora murió antes: su relevo ya es una más
  // quién va por refuerzos, y a quiénes va a despertar (a todos): nadie que duerma aparece solo
  h.rescata = h.aBordo.length > 1 ? T.rescata.find(id => h.aBordo.includes(id)) || '' : '';
  h.despiertan = h.rescata ? T.despierta.filter(id => e.tropa[id] === 'dormida') : [];
  // con el prestigio intacto, se lo pide al capitán; si no, lo despierta por su cuenta (asks_leave)
  h.salas = [e.popa && 'nave1'].filter(Boolean);
  h.permiso = h.aBordo.includes('quiroga') && !h.salas.length && h.bajas.length < T.bajas;
  // quién lleva el señuelo y la espuma: la operadora, su relevo o quien carga con su mochila
  const oficio = id => id === sup.de || id === sup.quien;
  const cargan = entre => T.aerosol.filter(id => entre.includes(id));
  h.fijo = h.aBordo.find(oficio) || cargan(h.aBordo).find(id => id !== h.rescata) || cargan(h.aBordo)[0] || '';
  h.oficio = oficio(h.fijo);
  // quiénes van en el carro: quien lleva el señuelo, los elegidos y, si faltan, los que subiría el juego
  h.elegibles = h.aBordo.filter(id => id !== h.fijo && id !== h.rescata);
  const suelda = id => id === 'greta' || (id === 'nico' && !h.aBordo.includes('greta'));
  const peso = id => suelda(id) ? 0 : 1 + SUBEN_PRIMERO.indexOf(id);
  const elegidos = [...new Set((e.carro || []).filter(id => h.elegibles.includes(id)))];
  for (const id of [...h.elegibles].sort((a, b) => peso(a) - peso(b))) if (!elegidos.includes(id)) elegidos.push(id);
  h.elegidos = elegidos.slice(0, T.lugares - 1);
  h.suben = [h.fijo, ...h.elegidos].filter(Boolean);
  h.reserva = h.aBordo.filter(id => !h.suben.includes(id));
  h.relevoNico = !h.aBordo.includes('greta') && h.aBordo.includes('nico');
  h.sella = h.aBordo.includes('greta') || h.aBordo.includes('nico');
  // quien cae en el túnel; quien no iba en el carro solo puede caer en la sala
  h.caenTunel = h.suben.filter(id => estado(id) === 'tunel');
  h.vanEnCarro = h.suben.filter(id => !h.caenTunel.includes(id));
  // cómo termina: cae el perforador ('mayor'); la puerta de la bodega se parte y el capitán
  // detiene la apertura ('detenida'), o no la detiene nadie ('bodega'); la puerta se parte con el
  // carro todavía en el túnel ('temprano': no hay cuenta, y no hay nadie en la sala); o se pierde
  // el carro
  h.fin = h.vanEnCarro.length ? e.fin : 'carro';
  h.caenCarro = h.fin === 'carro' ? h.vanEnCarro : [];          // se pierde el carro con todos los que quedaban
  // el señuelo, cuando cae quien lo lleva: si es la operadora, lo toma su relevo al llegar a
  // la sala; si no, carga con él el primero que siga en pie
  const pasa = (de, entre) => cargan(entre.filter(id => id !== de)).find(id => id !== h.rescata) || cargan(entre.filter(id => id !== de))[0] || '';
  const caeFijo = h.caenTunel.includes(h.fijo);
  h.rociaTunel = !caeFijo ? h.fijo : h.fijo === sup.de ? '' : pasa(h.fijo, h.vanEnCarro);
  h.pasaEnTunel = caeFijo && h.fijo !== sup.de && !!h.rociaTunel;
  // la sala: los del carro, los que quedaron arriba, quien despertó y, si hace falta, Vera
  h.sala = !['carro', 'temprano'].includes(h.fin);
  h.enSala = h.sala ? [...h.vanEnCarro, ...h.reserva, ...h.despiertan, h.caenTunel.includes(sup.de) && sup.quien].filter(Boolean) : [];
  h.rociaSala = h.caenTunel.includes(sup.de) ? sup.quien : h.rociaTunel;
  h.caenSala = h.enSala.filter(id => ['tunel', 'sala'].includes(estado(id)));
  // para detenerla hace falta el capitán, y que quede alguien más adentro
  if (h.fin === 'detenida' && (!h.enSala.includes('quiroga') || h.caenSala.includes('quiroga') || h.enSala.length < 2)) h.fin = 'bodega';
  const entraEnLaPelea = h.caenSala.includes(sup.de);
  if (entraEnLaPelea && estado(sup.quien) === 'sala') h.caenSala.push(sup.quien);
  h.quedan = [...h.enSala, entraEnLaPelea && sup.quien].filter(id => id && !h.caenSala.includes(id));
  // quien tenga el señuelo cuando cae, al final (Vera, si la operadora cayó y ella no)
  const ultimo = entraEnLaPelea ? sup.quien : h.rociaSala;
  h.rociaFinal = h.caenSala.includes(ultimo) ? pasa(ultimo, h.quedan) : ultimo;
  h.pasaEnSala = h.sala && h.caenSala.includes(ultimo) && !!h.rociaFinal;
  // la cuenta: quiénes no llegan a salir, y si el capitán, desde afuera, pudo haberla detenido
  h.cuenta = ['detenida', 'bodega'].includes(h.fin);
  h.adentro = h.fin === 'bodega' ? h.quedan.filter(id => estado(id) === 'adentro') : [];
  h.salen = h.fin === 'temprano' ? [...h.vanEnCarro, ...h.reserva] : h.quedan.filter(id => !h.adentro.includes(id));
  h.pudo = h.fin === 'bodega' && h.salen.includes('quiroga');
  // si la detiene y al final queda solo, los demás cayeron después de eso
  h.caenDespues = h.fin === 'detenida' && h.quedan.length === 1 ? h.caenSala : [];
  h.siguenAdentro = h.fin === 'detenida' ? [...h.quedan, ...h.caenDespues].filter(id => id !== 'quiroga') : h.adentro;
  h.hayRetirada = h.fin === 'temprano' || (h.fin === 'bodega' && h.salen.length > 0) || (h.fin === 'carro' && h.reserva.length > 0);
  h.suplente = h.bajas.includes(sup.de) ? { ...sup, desde: 'antes' }
    : h.caenTunel.includes(sup.de) && h.sala ? { ...sup, desde: 'tunel' }
      : entraEnLaPelea ? { ...sup, desde: 'sala' } : null;
  h.apuro = h.sala && (e.apuro || h.cuenta);
  h.lejos = !!e.lejos || h.fin === 'temprano';
  h.espuma = e.espuma;
  h.grietas = e.grietas;
  // la despensa: con ella vacía no se come, y la ración entera pide dos cajas
  h.racion = e.despensa < 1 ? 'ayuno' : e.racion === 'entera' && e.despensa < RACIONES.entera ? 'media' : e.racion;
  h.despensa = e.despensa;
  h.quedanCajas = e.despensa - RACIONES[h.racion];
  return h;
}

// Lo que se deduce de un estado del capítulo 5: quién está a bordo, quién maneja la
// consola, quién se lleva la tarjeta, quién la ve en el registro y cómo termina todo. Son
// las reglas de «el descanso» en godot/src/core/game.gd.
function hechosDelDescanso(cap, e, h) {
  const tropa = tropaDe(cap, e);
  const todos = [...cap.tripulacion, ...tropa];
  h.enTarima = tropa;                                   // en la página, ninguno queda «en su cuna»
  h.orden = tropa;
  const estado = id => e.seis[id] ?? e.tropa[id];
  h.bajas = [...cap.tripulacion.filter(id => ['antes', 'antesala'].includes(e.seis[id])), ...tropa.filter(id => ['muerta', 'antesala'].includes(e.tropa[id]))];
  h.aBordo = [...cap.tripulacion, ...tropa.filter(id => ['despierta', 'asedio'].includes(e.tropa[id]))].filter(id => !h.bajas.includes(id));
  // la antesala de la bodega: en pie ('no'), en pie con la puerta rota porque el capitán detuvo
  // la apertura ('rota'), abierta al vacío ('abierta', con quienes quedaran adentro) o perdida
  // sin que nadie llegara a ella ('perdida')
  const abierta = e.antesala === 'abierta', perdida = abierta || e.antesala === 'perdida';
  h.rota = e.antesala === 'rota';
  h.adentro = abierta ? h.bajas.filter(id => estado(id) === 'antesala') : [];
  h.pudo = abierta && h.aBordo.includes('quiroga');      // salió, y no la detuvo
  h.salas = [e.popa && 'nave1', e.relevo && 'nave2', perdida && 'tunel'].filter(Boolean);
  h.grietas = perdida ? 0 : e.grietas;                  // la antesala se perdió entera: no quedó nada que rajar
  h.turnos = Math.max(cap.descanso.min, cap.descanso.turnos - cap.descanso.menos * h.salas.length);
  if (perdida) h.turnos = Math.min(h.turnos, cap.descanso.tunel);
  // la consola es de quien la sabe manejar; la tarjeta se la lleva el primero de la lista
  // que no sea quien está en la consola
  h.operador = cap.consola.find(id => h.aBordo.includes(id)) || null;
  h.intruso = cap.intruso.quien.find(id => h.aBordo.includes(id) && id !== h.operador) || null;
  // quien cae durante el descanso falta en todo lo que sigue; si es quien lleva la
  // tarjeta, llega al pasillo y cae ahí
  h.caen = todos.filter(id => estado(id) === 'asedio' && id !== h.intruso);
  h.enMesa = h.aBordo.filter(id => id !== h.intruso && !h.caen.includes(id));
  h.capitan = h.enMesa.includes(cap.capitan);
  h.enConsola = h.intruso ? cap.consola.find(id => h.enMesa.includes(id)) || null : null;
  h.modo = !h.enConsola ? '' : !h.capitan ? 'mando' : cap.tarjeta.decide.includes(h.enConsola) ? 'decide' : 'avisa';
  h.escenaTarjeta = { decide: 'tarjeta', avisa: 'tarjetaNico', mando: 'tarjetaMando' }[h.modo] || 'tarjeta';
  h.revocada = h.modo === 'avisa' || (h.modo === 'decide' && e.tarjeta === 'avisa');
  h.sigue = h.modo === 'mando' || (h.modo === 'decide' && e.tarjeta === 'calla');
  // con la tarjeta anulada solo alcanza la terminal del cuarto que ya había abierto
  h.maxPruebas = !h.intruso ? 0 : h.revocada ? 1 : cap.terminales.length;
  h.pruebas = Math.min(e.pruebas, h.maxPruebas);
  h.intrusoCae = !!h.intruso && estado(h.intruso) === 'asedio';
  h.destino = !h.intruso ? '' : h.intrusoCae ? 'cayo' : e.destino;
  // si murió quien tenía el puesto, su relevo es uno más: desde antes, o desde que cae
  const sup = cap.suplente;
  const cayoAhora = sup && (h.caen.includes(sup.de) || (h.intruso === sup.de && h.destino === 'cayo'));
  h.suplente = sup && (h.bajas.includes(sup.de) || cayoAhora) ? { ...sup, desde: cayoAhora ? 'asedio' : 'antes' } : null;
  h.suplenteCae = !!h.suplente && e.relevos?.[sup.quien] === 'asedio';
  if (h.suplente?.desde === 'antes' && ['antes', 'antesala'].includes(e.relevos?.[sup.quien])) {      // tomó el puesto, y cayó en un capítulo anterior
    h.bajas.push(sup.quien);
    if (abierta && e.relevos[sup.quien] === 'antesala') h.adentro.push(sup.quien);
  }
  h.descubierto = h.revocada || (h.destino === 'tarde' && h.capitan);
  h.prestigioAlto = -h.salas.length >= (cap.juicio.prestigio || 0);   // cada sala perdida le costó uno
  h.seJuzga = h.descubierto && h.capitan && h.destino !== 'cayo' && h.prestigioAlto;
  h.juicio = h.seJuzga ? e.juicio : '';
  h.trajo = { raciones: e.raciones, botiquin: e.botiquin, otras: e.otras };
  h.cajas = e.raciones + e.botiquin + e.otras;
  // la despensa: con ella vacía no se come, y la ración entera pide dos cajas
  h.racion = e.despensa < 1 ? 'ayuno' : e.racion === 'entera' && e.despensa < RACIONES.entera ? 'media' : e.racion;
  h.despensa = e.despensa;
  h.quedan = e.despensa - RACIONES[h.racion] + e.raciones;      // lo que hay al final, con lo que se trajo
  h.puertas = e.abiertas;
  // con todo hecho, el descanso termina sin esperar (rest_done, en el juego; las conversaciones se dan por tenidas)
  h.temprano = !e.abiertas && h.destino !== 'tarde' && h.cajas === Object.values(cap.cajas).reduce((n, k) => n + k.hay, 0);
  h.todos = todos;
  return h;
}

// Lo que se deduce de un estado del capítulo 6: quién sale y quién cae, quién le discute al
// capitán, si siguen en el mismo cable, qué se decide de verdad y a quién le cambia la
// lealtad cada respuesta. Son las reglas de «el casco» en godot/src/core/game.gd
// (_crear_casco, _revisar_quien_discute, _responder, fed_up, antenna_open, sides y loyalties).
function hechosDelCasco(datos, cap, e, h) {
  const C = cap.casco, sup = cap.suplente;
  const tropa = tropaDe(cap, e);
  const todos = [...cap.tripulacion, ...tropa];
  h.enTarima = tropa;                                   // en la página, ninguno queda «en su cuna»
  h.orden = tropa;
  const estado = id => id === sup.quien ? e.relevos[id] : e.seis[id] ?? e.tropa[id];
  const afuera = { racha: 'vacio', sala: 'barrido', antesala: 'antesala', lanzado: 'lanzado' };       // cómo llegó cada uno al vacío
  const muertos = ['antes', 'muerta', ...Object.values(afuera)];
  // Vera solo pudo quedar en la antesala con el puesto de la operadora, que murió antes
  const conVera = muertos.includes(estado(sup.de)) && estado(sup.quien) === 'antesala' ? [...todos, sup.quien] : todos;
  h.vacio = Object.fromEntries(Object.entries(afuera).map(([como, est]) => [como, conVera.filter(id => estado(id) === est && (est !== 'antesala' || e.antesala))]));
  h.cuerpos = conVera.filter(id => Object.values(h.vacio).some(ids => ids.includes(id)));
  h.bajas = todos.filter(id => muertos.includes(estado(id)));
  h.aBordo = todos.filter(id => !h.bajas.includes(id) && estado(id) !== 'dormida');
  // la operadora murió antes: su relevo sale con los demás, si no cayó también en un capítulo anterior
  if (h.bajas.includes(sup.de)) (['antes', 'antesala'].includes(estado(sup.quien)) ? h.bajas : h.aBordo).push(sup.quien);
  h.salas = [e.popa && 'nave1', e.relevo && 'nave2', e.antesala && 'tunel'].filter(Boolean);
  h.sella = h.aBordo.includes('greta') || h.aBordo.includes('nico');
  h.cerradas = e.cerradas;
  h.grietas = Math.max(C.grietas - C.tardias, e.cerradas > 1 ? C.grietas : 0) - e.cerradas;      // la tercera se abre después
  // quién cae afuera, y cuándo; Vera entra cuando cae Clara, así que solo puede caer después
  h.caen = h.aBordo.filter(id => estado(id) === 'asedio');
  const deClara = h.caen.includes(sup.de) ? 'asedio' : h.aBordo.includes(sup.de) && estado(sup.de) === 'final' ? 'final' : '';
  h.suplente = h.bajas.includes(sup.de) ? { ...sup, desde: 'antes' } : deClara ? { ...sup, desde: deClara } : null;
  h.afuera = h.aBordo.filter(id => !h.caen.includes(id));
  if (deClara === 'asedio') h.afuera.push(sup.quien);
  h.caenFinal = h.afuera.filter(id => estado(id) === 'final' || (id === sup.quien && deClara === 'asedio' && estado(id) === 'asedio'));
  h.quedan = h.afuera.filter(id => !h.caenFinal.includes(id));
  if (deClara === 'final') h.quedan.push(sup.quien);
  h.cayeron = [...h.caen, ...h.caenFinal];
  // quién discute: Ibarra; si no está, quien se haya llevado la tarjeta (si leyó algo), o el
  // primero de la lista. Si cae a mitad de camino, otro toma la palabra, pero no el cable.
  const capitan = 'quiroga';
  const operador = C.consola.find(id => h.aBordo.includes(id));
  const ladron = e.pruebas > 0 ? C.intruso.find(id => h.aBordo.includes(id) && id !== operador) : null;
  const primero = h.aBordo.includes(capitan) ? ['ibarra', ladron, ...C.contra].find(id => id && h.aBordo.includes(id)) || '' : '';
  const sigue = (id, estan) => !id || estan.includes(id) ? id : C.contra.find(x => estan.includes(x)) || '';
  const segundo = sigue(primero, h.afuera);
  h.contra = { antes: primero, asedio: segundo, despertar: segundo, final: sigue(segundo, h.quedan) };
  h.atados = !!primero && segundo === primero && h.afuera.includes(capitan);
  h.pruebas = h.aBordo.includes(primero) ? C.pruebas.slice(0, e.pruebas) : [];
  // y si leyó en la primera terminal que la apertura de la antesala se cancelaba con la tarjeta
  h.leyo = e.antesala && h.pruebas.includes('radio') && h.aBordo.includes(capitan) ? primero : '';
  h.preso = e.trato === 'preso' && h.aBordo.includes('ibarra') ? 'ibarra' : '';
  h.descubierto = e.trato !== 'nada';
  // lo que se decide de verdad: sin capitán, o sin nadie enfrente, no hay a quién contestarle
  const discuten = h.afuera.includes(capitan) && !!segundo;
  const dicho = {};
  if (discuten && h.cerradas > 0) dicho.radio = e.radio;
  if (discuten && h.cerradas > 1) dicho.carga = e.carga;
  if (discuten && h.cerradas > 2) dicho.planeta = e.planeta;
  if (h.cerradas > 2 && (discuten || !h.afuera.includes(capitan))) dicho.antena = discuten && h.atados ? e.antena : 'libre';      // o 'harto': ver abajo
  h.dichos = dicho;
  h.discuten = discuten;
  // la despensa: con ella vacía no se come, y la ración entera pide dos cajas
  h.racion = e.despensa < 1 ? 'ayuno' : e.racion === 'entera' && e.despensa < RACIONES.entera ? 'media' : e.racion;
  h.despensa = e.despensa;
  h.quedanCajas = e.despensa - RACIONES[h.racion];
  // la lealtad: cómo llega cada uno, lo que le mueven los cuerpos, la comida y cada respuesta
  const L = id => datos.elenco[id].lealtad;
  const tope = n => Math.max(-LEAL_TOPE, Math.min(LEAL_TOPE, n));
  const siguen = [...new Set([...h.aBordo, ...h.quedan])].filter(id => id !== capitan && L(id));
  const nivel = Object.fromEntries(siguen.map(id => [id, tope((L(id).base || 0) + PREVIA[e.previa])]));
  // en el orden en que pasa, y sin pasarse nunca de los extremos
  const mover = (id, n) => { if (id in nivel) nivel[id] = tope(nivel[id] + n); };
  const duelo = m => {
    const d = datos.elenco[m].duelo;
    if (d && 'queda' in d && nivel[d.who] > d.queda) nivel[d.who] = d.queda;
  };
  const mueren = muertos => {
    for (const m of muertos) {
      duelo(m);
      for (const id of siguen) mover(id, L(id).baja || 0);
    }
  };
  h.bajas.forEach(duelo);
  const alCapitan = h.aBordo.includes(capitan);
  if (alCapitan) {
    for (const id of siguen) {
      if (h.cuerpos.length) mover(id, C.cuerpos);
      if (h.racion === 'ayuno') mover(id, LEAL_AYUNO);
    }
  }
  mueren(h.caen);
  h.cambios = {};
  h.harto = false;
  for (const clave of ['radio', 'carga', 'planeta', 'antena']) {
    // si desconfía mucho del capitán, y al capitán le queda poco prestigio, se suelta sin esperar
    if (clave === 'antena' && discuten && h.atados && h.cerradas > 2) {
      h.harto = nivel[segundo] <= C.harto && (h.salas.length > 0 || h.bajas.length + h.caen.length > 1);
      if (h.harto) dicho.antena = 'harto';
    }
    const r = dicho[clave] && C.respuestas[clave][dicho[clave]];
    h.cambios[clave] = {};
    if (!r || !discuten) continue;
    const pilla = pillado(cap, h, clave) ? r.pillado || {} : {};
    for (const id of h.afuera) {
      if (id === capitan || !L(id)) continue;
      const antes = nivel[id];
      mover(id, r.lealtad?.[id] || 0);
      mover(id, pilla[id] || 0);
      const n = nivel[id] - antes;
      if (n) h.cambios[clave][id] = n;
    }
  }
  // quién llega a la antena: quien discute (sea lo que sea que le contesten) o, si van los dos, el
  // capitán; sin capitán, cualquiera
  h.solto = ['suelta', 'no', 'harto'].includes(dicho.antena);
  h.revisa = !dicho.antena || e.revisa === 'nadie' ? ''
    : !discuten ? [...C.contra, sup.quien].find(id => h.afuera.includes(id)) || ''
      : h.solto || e.revisa === 'contra' ? segundo : capitan;
  mueren(h.caenFinal);
  if (!h.cayeron.length && h.cerradas === C.grietas) for (const id of siguen) mover(id, L(id).limpio ?? 1);
  // al final, de qué lado queda cada uno (sin contar a los dos que discuten); con menos de un
  // punto para un lado, todavía duda
  h.lados = { capitan: [], contra: [], dudan: [] };
  h.lealtad = {};
  if (h.quedan.includes(capitan)) {
    for (const id of h.quedan) {
      if (id === capitan || !L(id)) continue;
      const n = h.lealtad[id] = nivel[id];
      if (id !== h.contra.final) h.lados[n >= 1 ? 'capitan' : n <= -1 ? 'contra' : 'dudan'].push(id);
    }
  }
  h.parejas = parejas(h.aBordo, primero ? [capitan, primero] : null);
  return h;
}

// Lo que se deduce de un estado del capítulo 7: quiénes pueden bajar y quiénes bajan, en qué
// orden se abren las cunas, quién abre cada una y qué le cuenta. Son las reglas de «la helada»
// en godot/src/core/game.gd (can_go, set_down, act_wake y version_of).
function hechosDeLaHelada(datos, cap, e, h) {
  const H = cap.helada, sup = cap.suplente, capitan = 'quiroga';
  h.enTarima = h.orden = tropaDe(cap, e);               // en la página, ninguno queda «en su cuna»
  // Amparo: si la despertaron en el capítulo 2, es una más y su cuna está vacía
  const enCuna = id => H.cunas.includes(id) && (!h.orden.includes(id) || ['dormida', 'rescatada'].includes(e.tropa[id]));
  h.nuevos = H.cunas.filter(enCuna);
  const tropa = h.orden.filter(id => !enCuna(id));
  const todos = [...cap.tripulacion, ...tropa];
  const estado = id => id === sup.quien ? e.relevos[id] : h.nuevos.includes(id) ? e.nuevos[id] : e.seis[id] ?? e.tropa[id];
  h.bajas = todos.filter(id => ['antes', 'muerta'].includes(estado(id)));
  h.preso = e.preso && e.seis.ibarra !== 'antes' && e.seis[capitan] !== 'antes' ? 'ibarra' : '';
  h.aBordo = todos.filter(id => !h.bajas.includes(id) && !['dormida', 'rescatada'].includes(estado(id)) && id !== h.preso);
  // Vera baja solo si tomó el puesto de Clara; si no, habla en el puente y en la mesa
  h.suplente = h.bajas.includes(sup.de) ? { ...sup, desde: 'antes' } : null;
  if (h.suplente) (estado(sup.quien) === 'antes' ? h.bajas : h.aBordo).push(sup.quien);
  h.salas = [e.relevo && 'nave2', e.antesala === 'perdida' && 'tunel', e.bodega && 'casco'].filter(Boolean);
  h.rota = e.antesala === 'rota';                       // el capitán detuvo la apertura: quedó la puerta rota
  // quiénes pueden bajar, y quiénes bajan: los elegidos y, si faltan, los que propone el juego
  h.elegibles = H.orden.filter(id => h.aBordo.includes(id));
  if (!h.elegibles.length) h.elegibles = H.arriba.filter(id => h.aBordo.includes(id)).slice(-1);
  h.cupo = H.cupo + H.cunas.length - h.nuevos.length;   // si Amparo ya había despertado, baja uno más
  h.elegidos = [...new Set([...(e.bajan || []).filter(id => h.elegibles.includes(id)), ...h.elegibles])].slice(0, h.cupo);
  h.bajan = h.elegidos;
  h.arriba = h.aBordo.filter(id => !h.bajan.includes(id));
  h.eligeGrupo = h.elegibles.length > h.cupo;
  h.caen = h.bajan.filter(id => estado(id) === 'asedio');
  h.abajo = h.bajan.filter(id => !h.caen.includes(id));
  // las cunas, en el orden en que se las encuentra; quien queda para el final, después de todos
  h.dormidos = H.tropa.filter(id => ['dormida', 'rescatada'].includes(estado(id)));      // sus cunas están abajo
  const rescatados = h.dormidos.filter(id => estado(id) === 'rescatada');
  const enOrden = [h.nuevos[0], ...rescatados, ...h.nuevos.slice(1)];
  h.luego = enOrden.filter(id => estado(id) === 'luego');
  h.cunas = [...enOrden.filter(id => !h.luego.includes(id)), ...h.luego];
  h.duermen = h.dormidos;
  // la lealtad con que bajan: cómo llega cada uno, la comida y los que cayeron abajo
  const L = id => datos.elenco[id].lealtad;
  const tope = n => Math.max(-LEAL_TOPE, Math.min(LEAL_TOPE, n));
  h.capitan = h.aBordo.includes(capitan) && !h.caen.includes(capitan);
  h.racion = e.despensa < 1 ? 'ayuno' : e.racion === 'entera' && e.despensa < RACIONES.entera ? 'media' : e.racion;
  h.despensa = e.despensa;
  const nivel = {};
  for (const id of h.aBordo) if (id !== capitan && L(id)) nivel[id] = tope((L(id).base || 0) + PREVIA[e.previa]);
  const duelo = m => {
    const d = datos.elenco[m].duelo;
    if (d && 'queda' in d && nivel[d.who] > d.queda) nivel[d.who] = d.queda;
  };
  h.bajas.forEach(duelo);
  // el cuaderno de Noemí: había alguien más fuera de la lista, y el capitán había dicho que no
  h.cuaderno = faltoEnPopa(e, 'noemi');
  h.carga = e.carga;
  if (h.cuaderno && h.aBordo.includes(capitan) && h.aBordo.some(id => LEYERON.includes(id))) for (const id in nivel) nivel[id] = tope(nivel[id] + H.mentira);
  if (h.racion === 'ayuno') for (const id in nivel) nivel[id] = tope(nivel[id] + LEAL_AYUNO);
  for (const m of h.caen) {
    duelo(m);
    for (const id in nivel) nivel[id] = tope(nivel[id] + (L(id).baja || 0));
  }
  // quién abre cada cuna (cualquiera que esté abajo, también los que acaban de despertar), y qué
  // le cuenta a cada uno de los tres
  const version = id => !h.capitan ? 'sola' : id === capitan ? 'capitan' : nivel[id] >= 1 ? 'capitan' : nivel[id] <= -1 ? 'contra' : 'duda';
  h.por = {}; h.pueden = {}; h.version = {}; h.otraVez = {};
  const hay = [...h.abajo];
  for (const id of h.cunas) {
    if (!hay.length) break;
    h.pueden[id] = [...hay];
    const por = h.por[id] = hay.includes(e.por?.[id]) ? e.por[id] : hay[0];
    if (h.nuevos.includes(id)) {
      h.version[id] = version(por);
      h.otraVez[id] = h.nuevos.some(o => o !== id && o in h.version && h.por[o] === por);
      nivel[id] = tope((L(id)?.base || 0) + (H.versiones[h.version[id]] || 0));
    } else nivel[id] = tope(L(id)?.base || 0);
    hay.push(id);
  }
  h.despiertos = h.cunas.filter(id => id in h.por);
  h.todosAbajo = hay;
  h.caenFinal = hay.filter(id => estado(id) === 'final');
  h.vuelven = hay.filter(id => !h.caenFinal.includes(id));
  h.cayeron = [...h.caen, ...h.caenFinal];
  h.lealtad = nivel;
  return h;
}

// Quién le pregunta al capitán en la mesa: el primero que esté (PREGUNTAN, en game.gd). Y en qué orden
// se busca a quien cortó el sello: con la misma desconfianza, el primero.
const PREGUNTAN = ['ibarra', 'duarte', 'greta', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'nico', 'amparo', 'lucio', 'vera'];
const SOSPECHAN = ['maidana', 'robles', 'dante', 'nico', 'greta', 'amparo', 'noemi', 'clara', 'vera'];

// Lo que se deduce de un estado del capítulo 8: quién cae y cómo, qué salas se van, de quién es la
// sierra con que cortaron el sello y a quién le cambia la lealtad cada cosa. Son las reglas de «peso
// muerto» en godot/src/core/game.gd (_crear_peso, seal_cutter, _responder y _perder_la_sala).
function hechosDelPeso(datos, cap, e, h) {
  const P = cap.peso, sup = cap.suplente, capitan = 'quiroga';
  const tropa = tropaDe(cap, e);
  const todos = [...cap.tripulacion, ...tropa];
  h.enTarima = h.orden = tropa;                         // en la página, ninguno queda «en su cuna»
  const estado = id => id === sup.quien ? e.relevos[id] : e.seis[id] ?? (e.tropa[id] === 'dormida' && P.nuevos.includes(id) ? 'despierta' : e.tropa[id]);
  h.duermen = h.duermen.filter(id => !P.nuevos.includes(id));
  h.bajas = todos.filter(id => ['antes', 'muerta'].includes(estado(id)));
  h.aBordo = todos.filter(id => !h.bajas.includes(id) && estado(id) !== 'dormida');
  if (h.bajas.includes(sup.de)) (estado(sup.quien) === 'antes' ? h.bajas : h.aBordo).push(sup.quien);
  // quién cae, y cuándo; Vera entra cuando cae Clara, así que solo puede caer después
  const pierde = ['sala', 'boca'];
  h.caen = h.aBordo.filter(id => estado(id) === 'asedio');
  const deClara = !h.aBordo.includes(sup.de) ? '' : { asedio: 'asedio', sala: 'despertar', boca: 'despertar', final: 'final' }[estado(sup.de)] || '';
  h.suplente = h.bajas.includes(sup.de) ? { ...sup, desde: 'antes' } : deClara ? { ...sup, desde: deClara } : null;
  h.afuera = h.aBordo.filter(id => !h.caen.includes(id));
  if (deClara === 'asedio') h.afuera.push(sup.quien);
  h.pierde = h.afuera.filter(id => pierde.includes(estado(id)));
  h.como = Object.fromEntries(h.pierde.map(id => [id, estado(id)]));
  h.siguen = h.afuera.filter(id => !h.pierde.includes(id));
  if (deClara === 'despertar') h.siguen.push(sup.quien);
  h.caenFinal = h.siguen.filter(id => estado(id) === 'final' || (id === sup.quien && deClara && estado(id) === 'asedio'));
  h.quedan = h.siguen.filter(id => !h.caenFinal.includes(id));
  if (deClara === 'final') h.quedan.push(sup.quien);
  h.cayeron = [...h.caen, ...h.pierde, ...h.caenFinal];
  // la escena es una sola: la de los primeros que se pierden
  const primero = h.pierde.length ? h.como[h.pierde[0]] : '';
  h.perdido = { como: primero, quienes: h.pierde.filter(id => h.como[id] === primero) };
  // las salas: con la cuarta que se suelta termina el capítulo, así que no puede haber más
  h.modulos = {};
  h.sueltas = []; h.mordidas = [];
  for (const r of P.salas) {
    const como = e[`sala_${r.id}`] === 'suelta' && h.sueltas.length >= P.hacen_falta ? 'queda' : e[`sala_${r.id}`];
    h.modulos[r.id] = como;
    if (como === 'suelta') h.sueltas.push(r.id);
    if (como === 'mordida') h.mordidas.push(r.id);
  }
  h.libres = h.sueltas.length >= P.hacen_falta;
  h.salvo = Object.fromEntries(P.salas.filter(r => r.fardo).map(r => [r.fardo, h.modulos[r.id] === 'queda' ? 2 : e[`salvo_${r.fardo}`]]));
  h.perdida = !!e.perdida;
  h.heladas = !!e.heladas;
  h.preso = e.preso && h.aBordo.includes('ibarra') && h.aBordo.includes(capitan) ? 'ibarra' : '';
  h.planeta = e.planeta;
  h.carga = e.carga;
  h.racion = e.despensa < 1 ? 'ayuno' : e.racion === 'entera' && e.despensa < RACIONES.entera ? 'media' : e.racion;
  h.despensa = e.despensa;
  const pregunta = estan => PREGUNTAN.find(id => estan.includes(id)) || '';
  h.contra = { antes: pregunta(h.aBordo), asedio: pregunta(h.afuera), despertar: pregunta(h.siguen), final: pregunta(h.quedan) };
  // la lealtad: cómo llega cada uno, la comida, los que caen, cada respuesta y cada sala, en ese orden
  const L = id => datos.elenco[id].lealtad;
  const tope = n => Math.max(-LEAL_TOPE, Math.min(LEAL_TOPE, n));
  const lleva = [...new Set([...h.aBordo, ...h.quedan])].filter(id => id !== capitan && L(id));
  const nivel = Object.fromEntries(lleva.map(id => [id, tope((L(id).base || 0) + PREVIA[e.previa])]));
  const mover = (id, n) => { if (id in nivel) nivel[id] = tope(nivel[id] + n); };
  const duelo = m => {
    const d = datos.elenco[m].duelo;
    if (d && 'queda' in d && nivel[d.who] > d.queda) nivel[d.who] = d.queda;
  };
  const mueren = quienes => { for (const m of quienes) { duelo(m); for (const id of lleva) mover(id, L(id).baja || 0); } };
  h.bajas.forEach(duelo);
  if (h.aBordo.includes(capitan) && h.racion === 'ayuno') for (const id of lleva) mover(id, LEAL_AYUNO);
  mueren(h.caen);
  const manda = h.afuera.includes(capitan);
  h.discuten = manda && !!h.contra.asedio && h.sueltas.length > 0;
  h.cambios = {};
  const responde = (clave, valor, culpable = '') => {
    const r = P.respuestas[clave][valor], antes = { ...nivel };
    for (const id of h.afuera) if (id !== capitan && L(id)) mover(id, id === culpable ? r.culpable : r.lealtad[id] || 0);
    h.cambios[clave] = Object.fromEntries(h.afuera.filter(id => id in nivel && nivel[id] !== antes[id]).map(id => [id, nivel[id] - antes[id]]));
  };
  h.dichos = {};
  if (h.discuten) { h.dichos.bodega = e.bodega; responde('bodega', e.bodega); }
  // la sierra: aparece al levantar un fardo del dormitorio o al bajar su palanca del fondo, así que
  // si esa sala se soltó, alguien la encontró
  const buscan = h.afuera;
  const nadie = e.halla === 'nadie' && h.modulos.dormitorio !== 'suelta';
  const quien = nadie || !buscan.length ? '' : buscan.includes(e.halla) ? e.halla : buscan[0];
  h.pudieron = buscan;
  h.sello = null;
  const pudo = id => id !== capitan && id !== 'ibarra' && (!P.nuevos.includes(id) || (id === 'amparo' && faltoEnPopa(e, 'noemi')));
  if (quien) {
    const orden = SOSPECHAN.filter(id => h.afuera.includes(id) && pudo(id) && id in nivel);
    const menos = orden.reduce((a, b) => a && nivel[a] <= nivel[b] ? a : b, '');
    const muerto = [...h.bajas, ...h.caen].filter(pudo).at(-1) || '';
    const de = menos && nivel[menos] <= -1 ? [menos, 'desconfia'] : muerto ? [muerto, 'muerto'] : menos ? [menos, 'apenas'] : null;
    if (de) h.sello = { id: de[0], como: de[1], halla: quien };
  }
  h.solo = h.afuera.length === 1;
  if (h.sello && manda && !h.solo) { h.dichos.sello = e.sello; responde('sello', e.sello, h.sello.id); }
  // lo que se pierde con cada sala
  if (manda) {
    for (const r of P.salas) {
      if (h.modulos[r.id] === 'queda' || !r.lealtad) continue;
      const n = r.cada ? r.lealtad * (2 - h.salvo[r.fardo]) : r.lealtad;
      for (const id of lleva) mover(id, n);
    }
  }
  mueren([...h.pierde, ...h.caenFinal]);
  if (!h.cayeron.length && h.libres) for (const id of lleva) mover(id, L(id).limpio ?? 1);
  h.lados = { capitan: [], contra: [], dudan: [] };
  h.lealtad = {};
  if (h.quedan.includes(capitan)) {
    for (const id of h.quedan) {
      if (id === capitan || !L(id)) continue;
      const n = h.lealtad[id] = nivel[id];
      if (id !== h.contra.final) h.lados[n >= 1 ? 'capitan' : n <= -1 ? 'contra' : 'dudan'].push(id);
    }
  }
  return h;
}

// Lo que se deduce en el capítulo 9: quién manda y quién le pide que abra, para dónde va cada uno
// según lo que se conteste, qué se pelea, quién cae, cómo termina y quiénes entran en la bóveda. Son
// las reglas de «el motín» en godot/src/core/game.gd (_quien_manda, split_if, _contesta,
// _check_motin, who_enters y keepers).
const SE_QUEDAN = ['causa', 'dante_murio', 'nico_murio', 'baliza'];
function hechosDelMotin(datos, cap, e, h) {
  const M = cap.motin, sup = cap.suplente, capitan = 'quiroga';
  const tropa = tropaDe(cap, e);
  const todos = [...cap.tripulacion, ...tropa];
  h.enTarima = h.orden = tropa;
  const estado = id => id === sup.quien ? e.relevos[id] : e.seis[id] ?? (e.tropa[id] === 'dormida' && M.nuevos.includes(id) ? 'despierta' : e.tropa[id]);
  const antes = ['antes', 'muerta', 'antesala'];
  h.duermen = h.duermen.filter(id => !M.nuevos.includes(id));
  h.bajas = todos.filter(id => antes.includes(estado(id)));
  h.aBordo = todos.filter(id => !h.bajas.includes(id) && estado(id) !== 'dormida');
  // sin la operadora, Vera se sienta a la mesa en su lugar; con ella viva, mira desde la puerta
  h.suplente = h.bajas.includes(sup.de) ? { ...sup, desde: 'antes' } : null;
  if (h.suplente) (antes.includes(estado(sup.quien)) ? h.bajas : h.aBordo).push(sup.quien);
  h.adentro = e.antesala ? h.bajas.filter(id => estado(id) === 'antesala' && !M.nuevos.includes(id)) : [];
  h.salas = e.perdida ? ['casco'] : [];
  h.sinComedor = !!e.comedor;
  h.despensa = e.despensa;
  const vive = id => h.aBordo.includes(id);
  // quién leyó los registros del capitán: Ibarra o, si no está, quien se llevó la tarjeta
  const operador = M.consola.find(vive);
  h.lector = e.pruebas > 0 ? ['ibarra', ...M.intruso.filter(id => id !== operador)].find(vive) || '' : '';
  h.pruebas = h.lector ? M.pruebas.slice(0, e.pruebas) : [];
  h.sabenAntesala = !!h.lector && h.adentro.length > 0;
  h.preso = e.preso && vive('ibarra') && vive(capitan) ? 'ibarra' : '';
  h.saco = e.saco;
  // la confianza en el capitán: la que se trae; quien desconfía a mano, desconfía
  const L = id => datos.elenco[id].lealtad;
  const tope = n => Math.max(-LEAL_TOPE, Math.min(LEAL_TOPE, n));
  const nivel = {};
  for (const id of h.aBordo) if (id !== capitan && L(id)) nivel[id] = tope((L(id).base || 0) + (e.previa === 'suelta' ? M.lealtad[id] || 0 : PREVIA[e.previa]));
  for (const m of h.bajas) {
    const d = datos.elenco[m].duelo;
    if (d && 'queda' in d && nivel[d.who] > d.queda) nivel[d.who] = d.queda;
  }
  for (const id of e.desconfian) if (id in nivel) nivel[id] = Math.min(nivel[id], -3);
  h.lealtad = nivel;
  // quién habla por cada lado
  h.manda = [capitan, 'lucio'].find(vive) || '';
  const menos = ids => PREGUNTAN.filter(id => ids.includes(id) && id in nivel).reduce((a, b) => a && nivel[a] <= nivel[b] ? a : b, '');
  const otros = h.aBordo.filter(id => id !== h.manda && id !== 'lucio');
  const pide = otros.includes('ibarra') ? 'ibarra' : menos(otros) || (vive('lucio') && h.manda !== 'lucio' ? 'lucio' : '');
  // quién va con quién, si se dice la verdad o si se la calla: id -> { lado, por }
  const repartir = (verdad, gente, muertos) => {
    const out = {}, dudan = [], murio = id => muertos.includes(id);
    for (const id of gente) {
      if (id === h.manda) out[id] = ['mision', 'manda'];
      else if (id === 'ibarra') out[id] = ['planeta', 'encabeza'];
      else if (!h.manda) out[id] = ['planeta', 'nadie'];
      else if (id === 'lucio') out[id] = !gente.includes('greta') && !gente.includes('nico') && h.despensa <= 0 ? ['planeta', 'cuenta'] : ['mision', 'causa'];
      else if (verdad) {
        const por = {
          nico: () => murio('dante') ? ['mision', 'dante_murio'] : ['planeta', 'dante_vive'],
          dante: () => murio('nico') ? ['mision', 'nico_murio'] : ['planeta', 'nico_vive'],
          maidana: () => h.sabenAntesala ? ['planeta', 'antesala'] : ['mision', 'causa'],
          robles: () => murio('dante') ? ['planeta', 'dante_murio'] : ['mision', 'causa'],
          noemi: () => muertos.length >= M.muchos ? ['planeta', 'muertos'] : ['mision', 'mundos'],
          amparo: () => faltoEnPopa(e, 'noemi') ? ['planeta', 'medica'] : ['mision', 'baliza'],
          duarte: () => murio(h.saco) ? ['mision', 'deuda'] : ['planeta', 'contrato'],
          clara: () => h.pruebas.length >= M.pruebas.length ? ['mision', 'pruebas'] : ['planeta', 'carnada'],
          vera: () => ['mision', 'puesto']
        }[id];
        if (por) out[id] = por(); else dudan.push(id);      // Greta va con los que sean más
      } else if (nivel[id] >= 1) out[id] = ['mision', 'confia'];
      else if (nivel[id] <= -1 || h.manda !== capitan) out[id] = ['planeta', 'desconfia'];
      else dudan.push(id);
    }
    const del = lado => Object.keys(out).filter(id => out[id][0] === lado);
    if (out.lucio?.[0] === 'planeta' && Object.keys(out).length > 2 && del('planeta').length === 1) out.lucio = ['mision', 'causa'];
    const m = del('mision').length, p = del('planeta').length;
    const lado = (!verdad && p === 0) || m > p || (m === p && !verdad) ? 'mision' : 'planeta';
    for (const id of dudan) out[id] = [lado, verdad ? 'cuenta' : 'duda'];
    return Object.fromEntries(gente.map(id => [id, { lado: out[id][0], por: out[id][1] }]));
  };
  const seVan = r => Object.keys(r).filter(id => r[id].lado === 'planeta' && id !== pide).length;
  const siHabla = repartir(true, h.aBordo, h.bajas), siCalla = repartir(false, h.aBordo, h.bajas);
  h.van = { verdad: seVan(siHabla), calla: seVan(siCalla) };
  // la respuesta, y lo que sale de ella
  h.pregunta = !!h.manda && !!pide && pide !== 'lucio';
  h.respuesta = pide === 'lucio' ? 'verdad' : h.pregunta ? e.respuesta : '';
  h.reparto = h.respuesta === 'verdad' ? siHabla : siCalla;
  const de = lado => h.aBordo.filter(id => h.reparto[id].lado === lado);
  h.mision = de('mision');
  h.planeta = de('planeta');
  const encabeza = vive('ibarra') ? 'ibarra' : menos(h.planeta) || (h.planeta.includes('lucio') ? 'lucio' : '') || pide;
  h.contra = { antes: pide, despues: encabeza };
  h.modo = !h.planeta.length || !h.manda ? 'abrir' : h.planeta.length === 1 && h.planeta[0] === 'ibarra' && h.mision.length > 1 ? 'hablar' : h.respuesta === 'verdad' ? 'timon' : 'boveda';
  const pelean = ['timon', 'boveda'].includes(h.modo);
  const mira = vive(sup.de) && !antes.includes(e.relevos[sup.quien]);      // Vera, mientras viva Clara
  h.duelo = pelean && h.aBordo.length === 2 && !mira;       // uno contra el otro: termina cuando cae uno
  h.pelean = pelean;
  h.bando = pelean ? e.bando : h.manda ? 'mision' : 'planeta';
  // quién queda en el suelo, y quién no se levanta
  h.como = {};
  for (const id of h.aBordo) if (['cae', 'comido', 'rematado'].includes(estado(id))) h.como[id] = estado(id);
  const hermanos = (a, b) => [a, b].sort().join() === 'dante,nico';
  const verdugo = id => {
    const cand = [...M.frente, 'ibarra', capitan].filter(x => vive(x) && h.reparto[x].lado !== h.reparto[id].lado && !hermanos(x, id));
    return cand.find(x => !h.como[x]) || cand[0] || '';
  };
  h.remata = {};
  for (const id in h.como) {
    if (h.como[id] !== 'rematado') continue;
    const por = h.modo === 'boveda' ? verdugo(id) : '';     // solo si el capitán se calló, y solo los del otro lado
    if (por) h.remata[id] = por; else h.como[id] = 'cae';
  }
  const enPie = ids => ids.filter(id => !h.como[id]);
  h.pierde = false;
  h.abrio = '';
  if (pelean) {
    const contra = encabeza;
    if (h.duelo) {                                        // el primero que cae pierde: no hay quien llegue a nada, ni a quién rematar
      const cae = h.como[contra] || (!h.como[h.manda] && e.fin === 'reducido') ? contra : h.manda;
      h.como = { [cae]: 'cae' };
      h.remata = {};
    }
    if (h.como[contra]) h.como[contra] = 'cae';           // apenas cae, termina: nadie lo encuentra en el suelo
    if (!h.como[contra] && enPie(h.mision).length && e.fin === 'reducido') h.como[contra] = 'cae';
    if (!h.como[contra] && enPie(h.mision).length && e.fin === 'nadie') for (const id of enPie(h.mision)) h.como[id] = 'cae';
    h.fin = h.como[contra] ? 'reducido' : enPie(h.mision).length ? 'llegan' : 'nadie';
    h.gana = h.fin === 'reducido' ? 'mision' : 'planeta';
    h.razon = h.fin === 'llegan' ? h.modo : h.fin;
    h.abrio = h.fin === 'llegan' ? contra : '';
  } else {
    h.gana = 'nadie';
    if (h.modo === 'hablar' && e.charla === 'tarde') h.como.ibarra = 'comido';
    h.razon = h.modo !== 'hablar' ? 'boveda' : h.como.ibarra === 'comido' ? 'tarde' : 'habla';
    h.abrio = enPie([h.manda, ...h.aBordo.filter(id => h.modo !== 'hablar' || id !== 'ibarra')].filter(Boolean))[0] || '';
    h.pierde = !h.abrio;                                  // cayeron todos: nadie los levanta
  }
  const con = como => h.aBordo.filter(id => h.como[id] === como);
  h.caidos = h.aBordo.filter(id => h.como[id]);
  // con la última caída termina la pelea: nadie alcanza a decir nada
  const ultima = h.fin === 'reducido' ? encabeza : h.fin === 'nadie' ? h.mision[h.mision.length - 1] : '';
  h.antesDelFin = h.caidos.filter(id => id !== ultima);
  h.cayeron = con('cae');
  h.comidos = con('comido');
  h.rematados = con('rematado');
  h.murieron = h.aBordo.filter(id => h.comidos.includes(id) || h.rematados.includes(id));
  h.quedan = h.aBordo.filter(id => !h.murieron.includes(id));
  // lo que se decide al final: con quien perdió o, si no queda quien mande, con la baliza
  const conManda = h.quedan.includes(h.manda), conContra = h.quedan.includes(encabeza);
  h.conManda = conManda;
  const puede = h.gana === 'mision' ? conManda && conContra ? ['perdona', 'encierra', 'espacio'] : []
    : h.gana === 'planeta' ? conManda ? ['perdona', 'baliza', 'encierra', 'espacio'] : []
      : conManda ? [] : ['sigue', 'baja'];
  h.destinos = puede;
  h.destino = !puede.length ? '' : puede.includes(e.destino) ? e.destino : puede[0];
  h.reo = h.gana === 'mision' ? encabeza : h.gana === 'planeta' ? h.manda : '';
  // quiénes entran, con quien los guía primero
  const guia = h.gana === 'planeta' || !h.manda ? encabeza : h.manda;
  const falta = !h.quedan.includes(guia);
  const primero = falta ? h.quedan.includes(h.abrio) ? h.abrio : h.quedan[0] : guia;
  const fuera = h.gana === 'mision' && ['encierra', 'espacio'].includes(h.destino) ? [encabeza] : [];
  h.entran = h.pierde || !primero ? [] : h.gana === 'mision' && h.respuesta !== 'verdad' && !falta ? [primero] : [primero, ...h.quedan.filter(id => id !== primero && !fuera.includes(id))];
  // sabiendo lo que es, quiénes se quedarían a cuidarla
  const ahora = repartir(true, h.quedan, [...h.bajas, ...h.murieron]);
  h.guardianes = h.quedan.filter(id => ahora[id].lado === 'mision' && SE_QUEDAN.includes(ahora[id].por) && id !== h.manda && id !== 'lucio');
  return h;
}

// ¿quien le discute al capitán leyó el registro que lo desmiente en esto? (caught, en el juego)
function pillado(cap, h, clave) {
  return (cap.casco?.respuestas[clave]?.prueba || []).some(p => h.pruebas.includes(p));
}

// Las parejas que propone el juego (default_pairs): la fija y, del resto, uno que aguanta con
// uno que no. Si son impares, el que más aguanta va sin cable, al final (en el juego depende de
// la vida y la defensa con que llegue cada uno; acá, del que más tiene de entrada).
function parejas(aBordo, fija) {
  const out = fija ? [fija] : [];
  const fuertes = [], otros = [];
  const libres = aBordo.filter(id => !fija?.includes(id));
  const suelto = aBordo.length % 2 && aBordo.length > 1 ? ['dante', 'maidana', 'robles', 'ibarra', 'quiroga', 'clara', 'noemi', 'amparo', 'vera'].find(id => libres.includes(id)) || libres[0] : '';
  for (const id of ['dante', 'maidana', 'robles', 'nico', 'ibarra', 'noemi', 'amparo', 'greta', 'clara', 'vera']) {
    if (!aBordo.includes(id) || fija?.includes(id) || id === suelto) continue;
    (['dante', 'maidana', 'robles', 'ibarra'].includes(id) ? fuertes : otros).push(id);
  }
  if (otros.includes('nico') && otros.length > fuertes.length + 1) fuertes.push(...otros.splice(otros.indexOf('nico'), 1));
  const orden = ['greta', 'noemi', 'amparo', 'clara', 'vera', 'nico'];
  otros.sort((a, b) => orden.indexOf(a) - orden.indexOf(b));
  while (fuertes.length && otros.length) out.push([fuertes.shift(), otros.shift()]);
  const quedan = [...fuertes, ...otros];
  while (quedan.length > 1) out.push([quedan.shift(), quedan.shift()]);
  if (suelto) quedan.push(suelto);
  for (const id of quedan) out.push([id]);
  return out;
}

function antesDe(momento, otro) {
  return MOMENTOS.indexOf(momento) < MOMENTOS.indexOf(otro);
}

// Quién está en la sala en un momento del capítulo, quién murió ya, y lo que se sabe de la
// partida (las condiciones que no dependen de quién esté).
export function contexto(datos, capId, e, momento, esc = null) {
  const cap = capitulo(datos, capId);
  const h = hechos(datos, capId, e);
  if (cap.cosecha) return contextoDeLaCosecha(cap, h, momento);
  if (cap.tunel) return contextoDelTunel(cap, h, momento, esc?.id);
  if (cap.descanso) return contextoDelDescanso(cap, e, h, momento);
  if (cap.casco) return contextoDelCasco(cap, e, h, momento);
  if (cap.helada) return contextoDeLaHelada(cap, h, momento, esc);
  if (cap.peso) return contextoDelPeso(cap, h, momento);
  if (cap.motin) return contextoDelMotin(cap, h, momento, esc);
  const presentes = new Set();
  const muertos = new Set();
  for (const id of cap.tripulacion) {
    const est = e.seis[id];
    if (est === 'vivo') presentes.add(id);
    else if (est === 'cae' && momento === 'antes') presentes.add(id);      // cae en el capítulo 1: en el puente todavía está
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

// La sala de agricultura. Vera habla siempre: no está en el tablero, y no puede caer.
function contextoDeLaCosecha(cap, h, momento) {
  const faltan = momento === 'antes' ? [] : momento === 'final' ? [...h.caen, ...h.adentro] : h.caen;
  const presentes = new Set(h.aBordo.filter(id => !faltan.includes(id)));
  return {
    cap, h, momento, presentes, muertos: new Set([...h.bajas, ...faltan]), hablan: new Set([...presentes, ...cap.voces]),
    flags: { relevo: !h.aBordo.includes('greta') && h.aBordo.includes('nico'), quedaron: h.adentro.length > 0 },
    elige: { rama: h.rama }, decididas: {}, enTarima: 0
  };
}

// El capítulo 4. presentes: quién está en el mapa (en la escena de entrada, todos; desde que
// se elige, solo los del carro); vivos: también quien se quedó arriba, que puede hablar por
// radio; rocia: quién lleva el señuelo en ese momento.
function contextoDelTunel(cap, h, momento, esc = '') {
  const sup = cap.suplente;
  const muertos = new Set(h.bajas);
  let presentes, vivos, rocia;
  if (momento === 'antes') {
    presentes = h.aBordo; vivos = h.aBordo; rocia = h.fijo;
  } else {
    for (const id of h.caenTunel) muertos.add(id);
    if (momento === 'asedio') { presentes = h.vanEnCarro; vivos = [...h.vanEnCarro, ...h.reserva]; rocia = h.rociaTunel; }
    else if (!h.sala) { for (const id of h.caenCarro) muertos.add(id); presentes = h.fin === 'temprano' ? h.vanEnCarro : []; vivos = h.fin === 'temprano' ? h.salen : h.reserva; rocia = ''; }
    else if (momento === 'despertar') { presentes = h.enSala; vivos = h.enSala; rocia = h.rociaSala; }
    else {
      // mientras no la detenga, siguen en pie los que caen después
      const todavia = ['vencida', 'tarjeta', 'frenada'].includes(esc) ? h.caenDespues : [];
      for (const id of h.caenSala) if (!todavia.includes(id)) muertos.add(id);
      presentes = vivos = [...h.quedan, ...todavia]; rocia = h.rociaFinal;
      if (esc === 'adentro') presentes = h.adentro;      // en la sala quedan ellos; del otro lado, los que salieron
      if (esc === 'retirada') { for (const id of h.adentro) muertos.add(id); presentes = vivos = h.salen; }
    }
  }
  presentes = new Set(presentes);
  vivos = new Set(vivos);
  // Vera es una voz más mientras no tenga que tomar el puesto de Clara; desde ahí, puede caer
  const voces = cap.voces.filter(id => !muertos.has(id));
  const enSala = ['despertar', 'final'].includes(momento) && h.sala;
  return {
    cap, h, momento, presentes, muertos, vivos, rocia,
    hablan: new Set([...presentes, ...voces]), radio: new Set([...vivos, ...voces]),
    flags: {
      relevo: h.relevoNico, sella: h.sella, permiso: h.permiso && vivos.has('quiroga'), varias_bajas: h.bajas.length > 1,
      cuenta: h.cuenta, pudo: h.pudo, antesala_muertos: h.adentro.length > 0, puerta_rota: h.fin === 'detenida'
    },
    marcas: {
      refuerzos: enSala && (h.reserva.length > 0 || h.despiertan.length > 0),
      desperto_robles: enSala && h.despiertan.includes('robles'),
      desperto_dante: enSala && h.despiertan.includes('dante')
    },
    elige: { racion: h.racion, carro: h.elegidos, apertura: h.fin === 'detenida' ? 'detener' : 'dejar' }, decididas: { racion: h.racion }, enTarima: 0, suplente: sup.quien
  };
}

// El capítulo 5. presentes: quién está en el tablero (los que cuentan para con:, sin: y
// para elegir la voz entre varios); hablan: quién puede decir una línea que es solo suya,
// aunque no esté en el tablero (quien se llevó la tarjeta, antes de llegar al pasillo y
// después de salir de él).
function contextoDelDescanso(cap, e, h, momento) {
  const presentes = new Set();
  const muertos = new Set(h.bajas);
  const hablan = new Set(cap.voces.filter(id => !muertos.has(id)));
  if (momento === 'antes') {
    for (const id of h.aBordo) { hablan.add(id); if (id !== h.intruso) presentes.add(id); }
  } else {
    for (const id of h.enMesa) { presentes.add(id); hablan.add(id); }
    for (const id of h.caen) muertos.add(id);
    if (h.intruso) {
      if (momento === 'asedio') { presentes.add(h.intruso); hablan.add(h.intruso); }
      else if (h.destino === 'cayo') muertos.add(h.intruso);
      else hablan.add(h.intruso);                       // volvió, o lo fueron a buscar: no está en el tablero
    }
  }
  const final = momento === 'final';
  if (h.suplente) {                                     // está en el tablero; si cae, cae sobre el final del descanso
    const id = h.suplente.quien;
    if (final && h.suplenteCae) { muertos.add(id); hablan.delete(id); }
    else if (!antesDe(momento, h.suplente.desde) && !muertos.has(id)) presentes.add(id);
  }
  const c = { cap, h, momento, presentes, muertos, hablan, flags: {}, elige: {}, decididas: {}, enTarima: 0 };
  c.flags = {
    bajas: h.bajas.length > 0,
    una_baja: h.bajas.length === 1,
    varias_bajas: h.bajas.length > 1,
    intruso: !!h.intruso,
    abiertas: h.puertas > 0,
    prestigio_alto: h.prestigioAlto,
    pudo: h.pudo,
    antesala_muertos: h.adentro.length > 0,
    puerta_rota: h.rota
  };
  c.marcas = {
    corto: h.salas.length > 0,
    llego: !!h.intruso && momento !== 'antes',
    sigue: h.sigue && momento !== 'antes',
    revocada: h.revocada && momento !== 'antes',
    descubierto: momento !== 'antes' && (final ? h.descubierto : h.revocada),
    tarde: final && h.destino === 'tarde',
    retirado: final && h.destino === 'retirado',
    cayo: final && h.destino === 'cayo',
    temprano: final && h.temprano
  };
  c.elige = { racion: h.racion, tarjeta: e.tarjeta, juicio: e.juicio };
  if (h.modo === 'decide' && momento !== 'antes') c.decididas.tarjeta = e.tarjeta;
  return c;
}

// El capítulo 6. Vera es una voz más, a cargo de la esclusa, mientras no tenga que tomar el
// puesto de Clara; desde ahí está en el casco, y puede caer.
function contextoDelCasco(cap, e, h, momento) {
  const presentes = new Set(momento === 'antes' ? h.aBordo : momento === 'final' ? h.quedan : h.afuera);
  const muertos = new Set([...h.bajas, ...(momento === 'antes' ? [] : momento === 'final' ? h.cayeron : h.caen)]);
  const contra = h.contra[momento];
  return {
    cap, h, momento, presentes, muertos, contra,
    hablan: new Set([...presentes, ...cap.voces.filter(id => !muertos.has(id))]),
    marcas: { descubierto: h.descubierto, antena: !!h.revisa && momento === 'final', solo: h.aBordo.length === 1, solto: h.solto, ir_antena: !!h.dichos.antena },
    flags: {
      sella: h.sella,
      atados: h.atados && momento !== 'antes' && momento !== 'final',
      harto: h.harto,
      leyo_antesala: !!h.leyo && contra === h.leyo,
      mismo_cable: h.atados && !h.solto && presentes.has('quiroga') && !!contra && presentes.has(contra) && contra === h.contra.antes,
      impares: presentes.size % 2 === 1,
      cuerpos: h.cuerpos.length > 0,
      cuerpos_varios: h.cuerpos.length > 1,
      cayeron: h.cayeron.length > 0,
      con_capitan: presentes.has('quiroga'),
      con_contra: !!contra && presentes.has(contra),
      mayoria: h.lados.capitan.length > h.lados.contra.length,
      contra_mayoria: h.lados.contra.length > h.lados.capitan.length
    },
    elige: { racion: h.racion, radio: e.radio, carga: e.carga, planeta: e.planeta, antena: e.antena },
    decididas: { racion: h.racion, ...h.dichos }, enTarima: 0
  };
}

// El capítulo 7. Con el telón bajo (el puente, la mesa) habla cualquiera que esté a bordo; en la
// cubierta de carga, solo los que bajaron y los que ya despertaron ahí (conTelon, y el efecto
// «mapa» en medio de la primera escena).
function contextoDeLaHelada(cap, h, momento, esc) {
  const despiertos = esc?.cuna ? h.despiertos.slice(0, h.despiertos.indexOf(esc.cuna) + 1)
    : esc?.tras ? h.despiertos.filter(id => !h.luego.includes(id) && (esc.tras.includes(id) || h.dormidos.includes(id)))
      : momento === 'final' ? h.despiertos : [];
  const enMapa = momento === 'antes' ? h.bajan : momento === 'final' ? h.vuelven : [...h.abajo, ...despiertos];
  const muertos = new Set([...h.bajas, ...(momento === 'antes' ? [] : momento === 'final' ? h.cayeron : h.caen)]);
  const vera = cap.voces.filter(id => !muertos.has(id));
  const conTelon = new Set([...h.arriba, ...enMapa, ...vera]);
  const telon = momento !== 'asedio';
  const presentes = telon ? conTelon : new Set(enMapa);
  return {
    cap, h, momento, presentes, muertos, conTelon, enMapa: new Set(enMapa), hablan: presentes,
    vivos: new Set([...conTelon, h.preso].filter(Boolean)), ultimo: esc?.cuna || '',
    flags: {
      elige_grupo: h.eligeGrupo, solo_uno: (momento === 'antes' ? h.bajan : enMapa).length === 1, nadie_arriba: h.arriba.length === 0,
      con_capitan: h.capitan && !muertos.has('quiroga'), bajas: h.bajas.length > 0, cayeron: momento === 'final' ? h.cayeron.length > 0 : muertos.size > h.bajas.length,
      otra_vez: !!h.otraVez[esc?.cuna], puerta_rota: h.rota
    },
    elige: { racion: h.racion, bajan: h.elegidos }, decididas: { racion: h.racion }, enTarima: 0
  };
}

// El capítulo 8. Están todos, en la mesa y en el pasillo. Vera habla desde el puente, mientras no
// tenga que tomar el puesto de Clara.
function contextoDelPeso(cap, h, momento) {
  const presentes = new Set({ antes: h.aBordo, asedio: h.afuera, despertar: h.siguen, final: h.quedan }[momento]);
  const cayeron = { antes: [], asedio: h.caen, despertar: [...h.caen, ...h.pierde], final: h.cayeron }[momento];
  const muertos = new Set([...h.bajas, ...cayeron]);
  const contra = h.contra[momento];
  return {
    cap, h, momento, presentes, muertos, contra, cayeron,
    hablan: new Set([...presentes, ...cap.voces.filter(id => !muertos.has(id))]),
    flags: {
      cayeron: cayeron.length > 0, con_capitan: presentes.has('quiroga'), con_contra: !!contra && presentes.has(contra),
      mayoria: h.lados.capitan.length > h.lados.contra.length, contra_mayoria: h.lados.contra.length > h.lados.capitan.length,
      bodega_perdida: h.perdida, sello: !!h.sello
    },
    elige: { racion: h.racion, bodega: h.dichos.bodega, sello: h.dichos.sello },
    decididas: { racion: h.racion, ...h.dichos }, enTarima: 0
  };
}

// El capítulo 9. Hasta que se contesta no hay bandos: lo que sale de la respuesta se suma en decir.
function contextoDelMotin(cap, h, momento, esc) {
  const id = esc?.id || '';
  const suceso = { caido: h.antesDelFin[0], mordido: h.comidos[0], comido: h.comidos[0], rematado: h.rematados[0] }[id] || '';
  const estan = momento === 'antes' ? h.aBordo : esc?.boveda ? h.entran : momento === 'final' ? h.quedan : h.aBordo.filter(x => x !== suceso);
  const presentes = new Set(estan);
  const muertos = new Set([...h.bajas, ...(momento === 'final' ? h.murieron : ['comido', 'rematado'].includes(id) ? [suceso] : [])]);
  const trasResponder = { contra: h.contra.despues, reparto: h.reparto, modo: h.modo };
  return {
    cap, h, momento, presentes, muertos, suceso, trasResponder,
    ...(momento === 'antes' ? { contra: h.contra.antes, reparto: {}, modo: '' } : trasResponder),
    hablan: new Set([...presentes, ...cap.voces.filter(x => !muertos.has(x))]),
    vivos: new Set(momento === 'final' ? h.quedan : h.aBordo),
    flags: {
      bajas: h.bajas.length > 0, bodega_perdida: h.salas.includes('casco'), entra_uno: h.entran.length === 1,
      cayeron: h.cayeron.length > 0, murieron: h.murieron.length > 0, remataron: h.rematados.length > 0
    },
    elige: { respuesta: h.respuesta, bando: h.bando, destino: h.destino },
    decididas: { ...(h.respuesta ? { respuesta: h.respuesta } : {}), bando: h.bando, ...(esc?.boveda && h.gana === 'mision' && h.destino ? { destino: h.destino } : {}) },
    enTarima: 0
  };
}

// Las condiciones propias del capítulo 9 (ver src/data/motin.js); null si cond no es una de ellas.
function cumpleElMotin(cond, c, p) {
  const { h } = c;
  const [que, id = ''] = cond.split(':');
  const condenado = ejecutado(c, p);
  const sigue = quien => !!quien && c.vivos.has(quien) && quien !== condenado;
  const pasa = { verdad: h.van.verdad, calla: h.van.calla };
  const [de, cual] = id.split('=');
  switch (que) {
    case 'hay_manda': return !!h.manda;
    case 'manda': return !!h.manda && h.manda === id;
    case 'hay_contra': return !!c.contra;
    case 'contra': return !!c.contra && c.contra === id;
    case 'con_manda': return sigue(h.manda);
    case 'con_contra': return sigue(c.contra);
    case 'conviene': return id === (pasa.calla === pasa.verdad ? 'igual' : pasa.calla < pasa.verdad ? 'calla' : 'verdad');
    case 'lector': return !!h.lector && (!id || h.lector === id);
    case 'saben_antesala': return h.sabenAntesala;
    case 'va': return cual ? c.reparto[de]?.por === cual : Object.values(c.reparto).some(x => x.por === id);
    case 'lado': return c.reparto[de]?.lado === cual;
    case 'separados': return sigue('nico') && sigue('dante') && c.reparto.nico?.lado !== c.reparto.dante?.lado;
    case 'modo': return c.modo === id;
    case 'bando': return h.bando === id;
    case 'gana': return h.gana === id;
    case 'razon': return h.razon === id;
    case 'guardianes': return h.guardianes.length > 0;
    case 'guardian': return h.guardianes.includes(id);
    case 'falta': return id === 'comedor' && h.sinComedor;
    case 'prueba': return h.pruebas.includes(id);
    case 'preso': return h.preso === id;
    case 'duelo': return h.duelo;
    case 'sin_mision': return !h.mision.some(x => x !== h.manda);
    case 'sin_planeta': return !h.planeta.some(x => x !== c.contra);
    case 'caido': return c.suceso === id;
    case 'abrio': return h.abrio === id;
    case 'solo': return [...c.vivos].filter(x => x !== condenado).length === 1;
    case 'dos': return cuantosViven(c, condenado) === 2;
  }
  return null;
}

// Cuántos quedan con vida, contando a quien mira sin pelear (Vera, mientras viva Clara).
function cuantosViven(c, condenado = '') {
  return new Set([...c.vivos, ...c.cap.voces.filter(id => !c.muertos.has(id))].filter(id => id !== condenado)).size;
}

// A quien acaban de condenar en esta escena: no opina más; si además lo lanzaron, ya no está.
function condenado(c, p) {
  return c.cap.motin && ['encierra', 'espacio'].includes(p.dec.destino) ? c.h.reo : '';
}
function ejecutado(c, p) {
  return p.dec.destino === 'espacio' ? condenado(c, p) : '';
}

// Quien puede hablar en la sala: los que están en el tablero y las voces de siempre (Vera).
function esta(id, c) {
  return c.presentes.has(id) || ((c.cap.voces || []).includes(id) && !!c.hablan?.has(id));
}

// Cuántos siguen despiertos y con vida, estén donde estén. Vera solo cuenta si es una pieza más.
function despiertos(c) {
  const quienes = new Set([...(c.conTelon || c.presentes), ...(c.cap.tunel ? c.vivos : [])]);
  if (c.cap.descanso && c.h.intruso && c.hablan.has(c.h.intruso)) quienes.add(c.h.intruso);
  if (c.cap.helada && !c.h.aBordo.includes('vera')) quienes.delete('vera');
  return quienes;
}

// Cuántos siguen en sus cunas frías: los de la sala de relevo que no se trajeron a la tarima
// (Amparo no cuenta: no duerme ahí).
function frios(cap, p) {
  return cap.dormidos - p.tarima.filter(id => !cap.relevo[id]).length;
}

// ¿Sigue ahí alguien que leyó el cuaderno de Noemí en el capítulo 2? (notebook, en el juego)
const LEYERON = ['ibarra', 'maidana', 'greta', 'nico'];
function leyeron(c) {
  return c.h.cuaderno && LEYERON.some(id => c.conTelon.has(id));
}

// Una condición de una línea (ver src/data/nave2.js, cosecha.js, tunel.js, nave3.js, casco.js, helada.js, peso.js y motin.js).
// Con ! adelante, lo contrario.
function cumple(cond, c, p) {
  if (cond.startsWith('!')) return !cumple(cond.slice(1), c, p);
  if (c.cap.motin) {
    const va = cumpleElMotin(cond, c, p);
    if (va !== null) return va;
  }
  if (cond.startsWith('sala:')) return (c.h.salas || []).includes(cond.slice(5));
  if (cond.startsWith('intruso:')) return c.h.intruso === cond.slice(8);
  if (cond.startsWith('flag:')) return !!c.marcas?.[cond.slice(5)];
  if (cond.startsWith('vive:')) return c.vivos.has(cond.slice(5));
  if (cond === 'rescata') return !!c.h.rescata;
  if (cond.startsWith('rescata:')) return c.h.rescata === cond.slice(8);
  if (cond === 'va_solo') return c.h.reserva.length <= 1;
  if (cond === 'llega_solo') return c.h.reserva.length <= 1 && !c.h.despiertan.length;
  if (cond === 'despierta') return c.h.despiertan.length > 0;
  if (cond === 'despiertan_dos') return c.h.despiertan.length > 1;
  if (cond.startsWith('despierta:')) return c.h.despiertan.includes(cond.slice(10));
  // queda alguien dormido: en las cunas de la sala de relevo, o en la que se perdió
  if (cond === 'dormidos') return c.cap.capsulas ? frios(c.cap, p) > 0 : c.h.duermen.length > 0;
  if (cond.startsWith('rocia:')) return !!c.rocia && (c.rocia === c.cap.suplente.de || c.rocia === c.cap.suplente.quien) === (cond.slice(6) === 'oficio');
  if (cond.startsWith('espuma:')) return c.h.espuma === Number(cond.slice(7));
  if (cond.startsWith('grietas_min:')) return (c.h.grietas || 0) >= Number(cond.slice(12));
  if (cond.startsWith('grietas:')) return (c.h.grietas || 0) === Number(cond.slice(8));
  if (cond.startsWith('razon:')) return { bodega: ['bodega', 'temprano'], carro: ['carro'] }[cond.slice(6)].includes(c.h.fin);
  if (cond.startsWith('pruebas_min:')) return (c.h.pruebas || 0) >= Number(cond.slice(12));
  if (cond.startsWith('pruebas:')) return (c.h.pruebas || 0) === Number(cond.slice(8));
  if (cond.startsWith('cajas:')) return (c.h.cajas || 0) === Number(cond.slice(6));
  if (cond.startsWith('trajo:')) return (c.h.trajo?.[cond.slice(6)] || 0) > 0;
  if (cond.startsWith('comida_min:')) return (c.h.comida || 0) >= Number(cond.slice(11));
  if (cond.startsWith('comida:')) return (c.h.comida || 0) === Number(cond.slice(7));
  if (cond.startsWith('despensa_min:')) return (c.cap.descanso && c.momento === 'final' ? c.h.quedan - c.h.trajo.raciones : c.h.despensa) >= Number(cond.slice(13));
  if (cond.startsWith('sirvio:')) return c.h.racion === cond.slice(7);
  if (cond.startsWith('con:')) return esta(cond.slice(4), c);
  if (cond.startsWith('sin:')) return !esta(cond.slice(4), c);
  if (cond.startsWith('murio:')) return c.muertos.has(cond.slice(6));
  if (cond.startsWith('dec:')) {
    const [clave, valor = ''] = cond.slice(4).split('=');
    return String(p.dec[clave] ?? '') === valor;
  }
  if (cond.startsWith('capsulas:')) return p.enTarima === Number(cond.slice(9));
  if (cond.startsWith('trae:')) return p.tarima.includes(cond.slice(5));
  if (cond === 'debiles') return p.dec.deshielo === 'corto';
  if (cond === 'solo') return despiertos(c).size === 1;
  if (cond === 'queda_uno') return c.cap.tripulacion.filter(id => c.presentes.has(id)).length === 1;
  if (cond.startsWith('en_sala_max:')) return c.cap.tripulacion.filter(id => c.presentes.has(id)).length <= Number(cond.slice(12));
  if (cond.startsWith('despiertos_max:')) return despiertos(c).size <= Number(cond.slice(15));
  if (cond.startsWith('suben_min:')) return (c.h.elegibles || []).length >= Number(cond.slice(10));
  if (c.cap.casco) {
    // quien discute, si están los dos: el capitán y él
    if (cond === 'contra' || cond.startsWith('contra:')) return !!c.contra && esta(c.contra, c) && esta('quiroga', c) && (cond === 'contra' || c.contra === cond.slice(7));
    if (cond.startsWith('prueba:')) return c.h.pruebas.includes(cond.slice(7));
    if (cond.startsWith('pilla:')) return pillado(c.cap, c.h, cond.slice(6));
    if (cond.startsWith('vacio:')) return c.h.vacio[cond.slice(6)].length > 0;
    if (cond.startsWith('cuerpo:')) return c.h.cuerpos.includes(cond.slice(7));
    if (cond.startsWith('preso:')) return c.h.preso === cond.slice(6);
    if (cond.startsWith('cambio:')) return p.dicho === cond.slice(7) && Object.keys(c.h.cambios[p.dicho]).length > 0;
    if (cond.startsWith('antena:')) return c.h.revisa === cond.slice(7);
    if (cond.startsWith('adentro:')) return c.presentes.has(cond.slice(8));
  }
  if (c.cap.peso) {
    const { sello, perdido, modulos } = c.h;
    if (cond === 'contra') return !!c.contra && esta(c.contra, c) && esta('quiroga', c);
    if (cond.startsWith('dicho:planeta=')) return c.h.planeta === cond.slice(14);
    if (cond.startsWith('dicho:carga=')) return c.h.carga === cond.slice(12);
    if (cond.startsWith('preso:')) return c.h.preso === cond.slice(6);
    if (cond.startsWith('cambio:')) return p.dicho === cond.slice(7) && Object.keys(c.h.cambios[p.dicho] || {}).length > 0;
    if (cond.startsWith('suelta:')) return modulos[cond.slice(7)] === 'suelta';
    if (cond.startsWith('mordida:')) return modulos[cond.slice(8)] === 'mordida';
    if (cond.startsWith('falta:')) return modulos[cond.slice(6)] !== 'queda';
    if (cond.startsWith('salvo:')) return c.h.salvo[cond.slice(6)] > 0;
    if (cond.startsWith('sello:')) return sello?.id === cond.slice(6);
    if (cond.startsWith('como:')) return sello?.como === cond.slice(5);
    if (cond.startsWith('halla:')) return !!sello && sello.halla === (cond === 'halla:sello' ? sello.id : cond.slice(6));
    if (cond.startsWith('perdido:')) return perdido.como === cond.slice(8) || perdido.quienes.includes(cond.slice(8));
  }
  if (c.cap.helada) {
    if (cond === 'cuaderno') return leyeron(c);
    if (cond === 'mintio') return leyeron(c) && c.conTelon.has('quiroga');
    if (cond.startsWith('dicho:carga=')) return c.h.carga === cond.slice(12);
    if (cond.startsWith('encerrado:')) return c.h.preso === cond.slice(10);
    if (cond.startsWith('por:')) return c.h.por[c.ultimo] === cond.slice(4);
    if (cond.startsWith('cuenta:')) return c.h.version[c.ultimo] === cond.slice(7);
    if (cond.startsWith('baja:')) return c.h.bajan.includes(cond.slice(5));
    if (cond.startsWith('desperto:')) return c.h.despiertos.includes(cond.slice(9)) && (c.presentes.has(cond.slice(9)) || c.muertos.has(cond.slice(9)));      // en este capítulo
    if (cond.startsWith('cuna:')) return c.h.cunas.includes(cond.slice(5));
    if (cond.startsWith('hielo:')) return true;                                    // nadie lo despertó antes de llegar
    if (cond.startsWith('cree:')) {
      const [id, cual] = cond.slice(5).split('=');
      return c.h.version[id] === cual;
    }
  }
  if (cond in c.flags) return c.flags[cond];
  throw new Error(`condición que el visor no conoce: ${cond}`);
}

// Por qué elige cada uno su lado en el capítulo 9 (ver split_if en godot/src/core/game.gd).
export const PORQUES = {
  manda: () => 'es quien manda', encabeza: () => 'es quien lo pide', nadie: () => 'no queda quien mande',
  confia: () => 'confía en el capitán', desconfia: () => 'no confía en quien manda', duda: () => 'no sabe a quién creerle, y va con los más',
  causa: () => 'cree en la misión', cuenta: () => 'hizo la cuenta',
  dante_murio: n => `${n('dante')} murió`, dante_vive: n => `${n('dante')} vive`, nico_murio: n => `${n('nico')} murió`, nico_vive: n => `${n('nico')} vive`,
  antesala: () => 'sabe que el capitán dejó abrirse la antesala', mundos: () => 'son más los de los otros mundos', muertos: () => 'ya enterró a demasiados',
  deuda: () => 'murió quien lo despertó', contrato: () => 'firmó para llevar la carga, y nada más',
  baliza: () => 'la encendió, y la cuida', medica: () => 'le toca que vivan',
  pruebas: () => 'los cuatro registros encajan', carnada: () => 'nadie le preguntó', puesto: () => 'tomó el puesto de quien murió ahí'
};

// Una línea que alguien quitó en el simulador (ver cambios.js) no se dice nunca.
const QUITADA = '(quitada)';

// Por qué no se dice una línea: la condición que falla, en palabras.
export function motivo(cond, datos) {
  if (cond === QUITADA) return 'se quitó';
  const no = cond.startsWith('!');
  const k = no ? cond.slice(1) : cond;
  const nombre = id => datos.elenco[id]?.nombre || id;
  if (k.startsWith('con:')) return no ? `solo sin ${nombre(k.slice(4))}` : `falta ${nombre(k.slice(4))}`;
  if (k.startsWith('sin:')) return no ? `falta ${nombre(k.slice(4))}` : `solo si falta ${nombre(k.slice(4))}`;
  if (k.startsWith('murio:')) return no ? `solo si ${nombre(k.slice(6))} no murió` : `solo si ${nombre(k.slice(6))} murió`;
  if (k.startsWith('sala:')) {
    const sala = { nave1: 'la sala trasera', nave2: 'la sala de relevo', tunel: 'la antesala de la bodega', casco: 'la bodega' }[k.slice(5)];
    return no ? `solo si ${sala} no se perdió` : `solo si ${sala} se perdió`;
  }
  if (k.startsWith('vive:')) return no ? `solo si ${nombre(k.slice(5))} no está con vida` : `solo si ${nombre(k.slice(5))} sigue con vida`;
  if (k.startsWith('contra:')) return no ? `solo si quien discute no es ${nombre(k.slice(7))}` : `solo si quien discute es ${nombre(k.slice(7))}`;
  if (k.startsWith('prueba:')) {
    const que = { radio: 'el registro de la radio', cartas: 'las cartas', manifiesto: 'el manifiesto', orden: 'la orden de zarpe' }[k.slice(7)];
    return no ? `solo si nadie leyó ${que}` : `solo si quien discute leyó ${que}`;
  }
  if (k.startsWith('manda:')) return no ? `solo si no manda ${nombre(k.slice(6))}` : `solo si manda ${nombre(k.slice(6))}`;
  if (k.startsWith('lector:')) return no ? `solo si los registros no los leyó ${nombre(k.slice(7))}` : `solo si los registros los leyó ${nombre(k.slice(7))}`;
  if (k.startsWith('conviene:')) {
    const que = { calla: 'con la verdad se van más que con el silencio', verdad: 'con el silencio se van más que con la verdad', igual: 'se van los mismos, se diga o no la verdad' }[k.slice(9)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('va:')) {
    const [id, por] = k.slice(3).split('=');
    const que = PORQUES[por]?.(nombre) || '';
    if (!que) throw new Error(`condición que el visor no conoce: ${cond}`);
    return no ? `solo si ${nombre(id)} no elige por esto: ${que}` : `solo si ${nombre(id)} elige por esto: ${que}`;
  }
  if (k.startsWith('lado:')) {
    const [id, lado] = k.slice(5).split('=');
    const que = { mision: 'se queda con la misión', planeta: 'se va con quien quiere bajar' }[lado];
    return no ? `solo si ${nombre(id)} no ${que}` : `solo si ${nombre(id)} ${que}`;
  }
  if (k.startsWith('modo:')) {
    const que = { timon: 'se pelea por el timón', boveda: 'se pelea por la bóveda', hablar: 'a Ibarra no lo sigue nadie', abrir: 'nadie se levanta en contra' }[k.slice(5)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('gana:')) {
    const que = { mision: 'gana quien cuida la misión', planeta: 'gana quien quiere bajar', nadie: 'no hubo pelea entre ellos' }[k.slice(5)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('guardian:')) return no ? `solo si ${nombre(k.slice(9))} no se quedaría a cuidarla` : `solo si ${nombre(k.slice(9))} se quedaría a cuidarla`;
  if (k.startsWith('abrio:')) return no ? `solo si quien llega a la puerta no es ${nombre(k.slice(6))}` : `solo si quien llega a la puerta es ${nombre(k.slice(6))}`;
  if (k.startsWith('caido:')) return no ? `solo si quien está en el suelo no es ${nombre(k.slice(6))}` : `solo si quien está en el suelo es ${nombre(k.slice(6))}`;
  if (k.startsWith('pilla:')) return no ? 'solo si no hay registro que lo desmienta' : 'solo si quien discute tiene el registro que lo desmiente';
  if (k.startsWith('cuerpo:')) return no ? `solo si el cuerpo no es el de ${nombre(k.slice(7))}` : `solo si uno de los cuerpos es el de ${nombre(k.slice(7))}`;
  if (k.startsWith('vacio:')) {
    const que = { racha: 'a alguien se lo llevó una descompresión', sala: 'alguien salió al vacío con la sala de agricultura', lanzado: 'el capitán lanzó a alguien al espacio', antesala: 'alguien quedó en la antesala cuando se abrió al vacío' }[k.slice(6)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('preso:')) return no ? `solo si ${nombre(k.slice(6))} no está en el calabozo` : `solo si ${nombre(k.slice(6))} sale del calabozo`;
  if (k.startsWith('cambio:')) return no ? 'solo si la respuesta no le cambia la lealtad a nadie' : 'solo si la respuesta le cambia la lealtad a alguien';
  if (k.startsWith('antena:')) return no ? `solo si la antena no la revisa ${nombre(k.slice(7))}` : `solo si la antena la revisa ${nombre(k.slice(7))}`;
  if (k.startsWith('adentro:')) return no ? `solo si ${nombre(k.slice(8))} no volvió` : `solo si ${nombre(k.slice(8))} volvió`;
  if (k.startsWith('encerrado:')) return no ? `solo si ${nombre(k.slice(10))} no está en el calabozo` : `solo si ${nombre(k.slice(10))} sigue en el calabozo`;
  if (k.startsWith('baja:')) return no ? `solo si ${nombre(k.slice(5))} no baja` : `solo si baja ${nombre(k.slice(5))}`;
  if (k.startsWith('por:')) return no ? `solo si no lo despierta ${nombre(k.slice(4))}` : `solo si quien abre la cuna es ${nombre(k.slice(4))}`;
  if (k.startsWith('cuenta:')) {
    const que = { capitan: 'quien abre la cuna confía en el capitán', contra: 'quien abre la cuna desconfía del capitán', duda: 'quien abre la cuna no termina de confiar ni de desconfiar', sola: 'el capitán murió' }[k.slice(7)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('cree:')) {
    const [id, cual] = k.slice(5).split('=');
    const que = { capitan: 'le contaron la versión del capitán', contra: 'le contaron la versión contraria', duda: 'le contaron las dos versiones', sola: 'se enteró de que el capitán murió' }[cual];
    return no ? `solo si no es cierto que a ${nombre(id)} ${que}` : `solo si a ${nombre(id)} ${que}`;
  }
  if (k.startsWith('en_sala_max:')) {
    const n = Number(k.slice(12));
    return no ? `solo si quedan más de ${NUMEROS[n]} en la sala` : `solo si quedan ${NUMEROS[n]} en la sala, o menos`;
  }
  if (k.startsWith('despiertos_max:')) {
    const n = Number(k.slice(15));
    return no ? `solo si quedan más de ${NUMEROS[n]} con vida` : `solo si quedan ${NUMEROS[n]} con vida, o menos`;
  }
  if (k.startsWith('suben_min:')) {
    const n = Number(k.slice(10));
    return no ? `solo si quedan menos de ${NUMEROS[n]} para subir` : `solo si quedan ${NUMEROS[n]} o más para subir`;
  }
  if (k.startsWith('dicho:planeta=')) {
    const que = { mision: 'habló en el casco de la misión', seguir: 'contestó en el casco con una orden', despues: 'prometió en el casco hablarlo en la mesa' }[k.slice(14)];
    return no ? `solo si el capitán no ${que}` : `solo si el capitán ${que}`;
  }
  if (/^(suelta|mordida|falta):/.test(k)) {
    const [que, id] = k.split(':');
    const sala = datos.capitulos.find(c => c.peso).peso.salas.find(r => r.id === id).nombre.toLowerCase();
    const el = /^(taller|dormitorio|comedor)$/.test(id) ? 'el' : 'la';
    const dicho = { suelta: `se soltó ${el} ${sala}`, mordida: `la boca se llevó ${el} ${sala}`, falta: `se perdió ${el} ${sala}` }[que];
    return no ? `solo si no ${dicho}` : `solo si ${dicho}`;
  }
  if (k.startsWith('salvo:')) {
    const que = { repuestos: 'los repuestos', botiquin: 'el botiquín', comida: 'la comida', recuerdos: 'las cosas del dormitorio' }[k.slice(6)];
    return no ? `solo si no se salvó nada de ${que}`.replace('de el ', 'del ') : `solo si se salvó algo de ${que}`.replace('de el ', 'del ');
  }
  if (k.startsWith('sello:')) return no ? `solo si el sello no lo cortó ${nombre(k.slice(6))}` : `solo si el sello lo cortó ${nombre(k.slice(6))}`;
  if (k.startsWith('como:')) {
    const que = { desconfia: 'quien cortó el sello desconfía del capitán', muerto: 'quien cortó el sello ya murió', apenas: 'nadie desconfía del capitán' }[k.slice(5)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k === 'halla:sello') return no ? 'solo si la sierra la encuentra otra persona' : 'solo si la sierra la encuentra quien cortó el sello';
  if (k.startsWith('halla:')) return no ? `solo si la sierra no la encuentra ${nombre(k.slice(6))}` : `solo si la sierra la encuentra ${nombre(k.slice(6))}`;
  if (k.startsWith('perdido:')) {
    const que = { sala: 'alguien se va con una sala', boca: 'la boca se cierra sobre alguien' }[k.slice(8)] || `a quien se pierde es ${nombre(k.slice(8))}`;
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('dicho:carga=')) {
    const que = { confiesa: 'contó en el casco lo que podía decir de la carga', calla: 'no quiso hablar de la carga', niega: 'repitió que la carga son suministros' }[k.slice(12)];
    return no ? `solo si el capitán no ${que}` : `solo si el capitán ${que}`;
  }
  if (k.startsWith('hielo:')) return no ? 'solo si ese ya no está congelado ahí' : 'solo si ese sigue congelado ahí';
  if (k.startsWith('cuna:')) return no ? `solo si ${nombre(k.slice(5))} ya estaba a bordo` : `solo si ${nombre(k.slice(5))} todavía dormía abajo`;
  if (k.startsWith('desperto:')) return no ? `solo si ${nombre(k.slice(9))} todavía duerme` : `solo si ${nombre(k.slice(9))} ya despertó`;
  if (k === 'rescata') return no ? 'solo si nadie fue por refuerzos' : 'solo si alguien fue por refuerzos';
  if (k.startsWith('rescata:')) return no ? `solo si no va ${nombre(k.slice(8))} por refuerzos` : `solo si va ${nombre(k.slice(8))} por refuerzos`;
  if (k === 'despiertan_dos') return no ? 'solo si no va a despertar a dos' : 'solo si va a despertar a dos';
  if (k === 'dormidos') return no ? 'solo si no queda nadie dormido' : 'solo si queda alguien dormido';
  if (k === 'despierta') return no ? 'solo si no hay a quién despertar' : 'solo si va a despertar a alguien';
  if (k.startsWith('despierta:')) return no ? `solo si no va a despertar a ${nombre(k.slice(10))}` : `solo si va a despertar a ${nombre(k.slice(10))}`;
  if (k.startsWith('rocia:')) {
    return (k.slice(6) === 'oficio') !== no ? 'solo si el señuelo lo lleva la operadora, o Vera en su puesto' : 'solo si no queda operadora y alguien más carga con su mochila';
  }
  if (k.startsWith('espuma:')) {
    const n = Number(k.slice(7));
    if (n === 0) return no ? 'solo si queda alguna carga de espuma' : 'solo si no queda espuma';
    return no ? `solo si no quedan ${NUMERAS[n]} cargas de espuma` : `solo si quedan ${NUMERAS[n]} cargas de espuma`;
  }
  if (k.startsWith('grietas_min:')) {
    const n = Number(k.slice(12));
    return no ? (n === 1 ? 'solo sin grietas abiertas' : `solo con menos de ${NUMERAS[n]} grietas abiertas`) : (n === 1 ? 'solo con alguna grieta abierta' : `solo con ${NUMERAS[n]} grietas abiertas o más`);
  }
  if (k.startsWith('grietas:')) {
    const n = Number(k.slice(8));
    const que = n === 0 ? 'no quedó ninguna grieta abierta' : `quedaron ${NUMERAS[n]} grietas abiertas`;
    return no ? (n === 0 ? 'solo con alguna grieta abierta' : `solo si no es cierto que ${que}`) : `solo si ${que}`;
  }
  if (k.startsWith('razon:')) {
    const que = { bodega: 'cedió la puerta de la bodega', carro: 'se perdió el carro', reducido: 'cae quien los encabeza', timon: 'llegan al timón', boveda: 'abren la bóveda', nadie: 'del otro lado no queda nadie en pie', habla: 'llegan a hablar con Ibarra', tarde: 'llegan tarde a hablar con Ibarra' }[k.slice(6)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('intruso:')) return no ? `solo si la tarjeta no se la lleva ${nombre(k.slice(8))}` : `solo si la tarjeta se la lleva ${nombre(k.slice(8))}`;
  if (k.startsWith('flag:')) {
    const marcas = {
      corto: ['solo si se perdió alguna sala', 'solo sin salas perdidas'],
      llego: ['solo si ya entró al pasillo de servicio', 'solo antes de que entre al pasillo de servicio'],
      sigue: ['solo si la consola sigue la tarjeta', 'solo si la consola no la sigue'],
      revocada: ['solo si le anularon la tarjeta', 'solo si la tarjeta sigue valiendo'],
      descubierto: ['solo si el capitán lo sabe', 'solo si el capitán no lo sabe'],
      tarde: ['solo si no volvió a tiempo', 'solo si volvió a tiempo'],
      retirado: ['solo si se retiró a tiempo', 'solo si no se retiró'],
      temprano: ['solo si no quedaba nada por hacer', 'solo si quedaba algo por hacer'],
      cayo: ['solo si cayó en el pasillo de servicio', 'solo si no cayó en el pasillo'],
      refuerzos: ['solo si llegan refuerzos', 'solo si no llega nadie más'],
      desperto_robles: ['solo si alguien despertó a Robles', 'solo si nadie despertó a Robles'],
      desperto_dante: ['solo si alguien despertó a Dante', 'solo si nadie despertó a Dante'],
      antena: ['solo si alguien revisó la antena', 'solo si nadie revisó la antena'],
      ir_antena: ['solo si se habló de la antena', 'solo si no se habló de la antena'],
      solto: ['solo si quien discute se soltó del cable', 'solo si no se soltó nadie'],
      solo: ['solo si sale uno solo', 'solo si salen dos o más']
    };
    if (!marcas[k.slice(5)]) throw new Error(`condición que el visor no conoce: ${cond}`);
    return marcas[k.slice(5)][no ? 1 : 0];
  }
  if (k.startsWith('pruebas_min:')) {
    const n = Number(k.slice(12));
    return no ? `solo con menos de ${n === 1 ? 'un registro leído' : `${NUMEROS[n]} registros leídos`}` : `solo con ${n === 1 ? 'algún registro leído' : `${NUMEROS[n]} registros leídos o más`}`;
  }
  if (k.startsWith('pruebas:')) {
    const n = Number(k.slice(8));
    const que = n === 0 ? 'no leyó ningún registro' : `leyó ${n === 1 ? 'un registro' : `${NUMEROS[n]} registros`}`;
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('cajas:')) {
    const n = Number(k.slice(6));
    const que = n === 0 ? 'no hay ninguna caja en el comedor' : `hay ${n === 1 ? 'una caja' : `${NUMERAS[n]} cajas`} en el comedor`;
    return no ? (n === 0 ? 'solo si hay alguna caja en el comedor' : `solo si no ${que}`) : `solo si ${que}`;
  }
  if (k.startsWith('trajo:')) {
    const tipo = { raciones: 'raciones', botiquin: 'botiquín', celulas: 'células', chapas: 'chapas' }[k.slice(6)] || k.slice(6);
    return no ? `solo si no hay ${tipo} en el comedor` : `solo si hay ${tipo} en el comedor`;
  }
  if (k.startsWith('comida_min:') || k.startsWith('despensa_min:')) {
    const n = Number(k.split(':')[1]);
    const donde = k.startsWith('comida') ? 'a salvo' : 'en la despensa';
    const que = n === 1 ? 'alguna caja' : `${NUMERAS[n]} cajas o más`;
    return no ? (n === 1 ? `solo sin ninguna caja ${donde}` : `solo con menos de ${NUMERAS[n]} cajas ${donde}`) : `solo con ${que} ${donde}`;
  }
  if (k.startsWith('comida:')) {
    const n = Number(k.slice(7));
    const que = n === 0 ? 'no se salvó ninguna caja' : n === 1 ? 'se salvó una caja' : `se salvaron ${NUMERAS[n]} cajas`;
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('sirvio:')) {
    const que = { entera: 'se reparte la ración entera', media: 'se reparte media ración', ayuno: 'no se come' }[k.slice(7)];
    return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
  }
  if (k.startsWith('dec:')) {
    const [clave, valor] = k.slice(4).split('=');
    if (clave === 'rama') {
      const que = { comida: 'dé fruto', medicina: 'dé medicina', aire: 'dé aire' }[valor];
      return no ? `solo si no se decide que la rama ${que}` : `solo si se decide que la rama ${que}`;
    }
    if (clave === 'tarjeta') {
      const que = valor === 'calla' ? 'Greta calla lo de la tarjeta' : 'Greta avisa al capitán';
      return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
    }
    if (clave === 'juicio') {
      const que = { nada: 'lo deja pasar', preso: 'lo encierra', espacio: 'lo lanza al espacio' }[valor];
      return no ? `solo si el capitán no ${que}` : `solo si el capitán ${que}`;
    }
    const responde = {
      radio: { confiesa: 'admite que la apagó', calla: 'ordena silencio', niega: 'lo niega' },
      carga: { confiesa: 'cuenta lo que se puede decir', calla: 'dice que es asunto suyo', niega: 'repite que son suministros' },
      planeta: { mision: 'habla de la misión', seguir: 'da una orden', despues: 'promete hablarlo adentro' },
      bodega: { orden: 'contesta que es una orden', mentira: 'dice que la nave se partiría', admite: 'admite que no lo puede decir' },
      sello: { expone: 'dice delante de todos quién cortó el sello', calla: 'se guarda quién cortó el sello' },
      respuesta: { verdad: 'dice la verdad', calla: 'no explica nada' }
    }[clave]?.[valor];
    if (responde) return no ? `solo si el capitán no ${responde}` : `solo si el capitán ${responde}`;
    if (clave === 'antena') {
      const que = { juntos: 'van los dos', suelta: 'el capitán suelta el cable', no: 'el capitán dice que no', harto: 'se suelta sin esperar respuesta' }[valor];
      return no ? `solo si no es cierto que ${que}` : `solo si ${que}`;
    }
    if (clave === 'destino') {
      const que = { '': 'no se decide nada', perdona: 'se decide perdonar', encierra: 'se decide encerrar', espacio: 'se decide lanzarlo al espacio', baliza: 'se decide que se quede con la baliza', sigue: 'se decide mantenerla encendida', baja: 'se decide soltarla y bajar' }[valor];
      return no ? `solo si no ${que}`.replace('no no se decide nada', 'se decide algo') : `solo si ${que}`;
    }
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
    solo: ['solo si queda una sola persona con vida', 'solo si queda alguien más con vida'],
    queda_uno: ['solo si de los seis de guardia queda uno', 'solo si de los seis de guardia quedan dos o más'],
    va_solo: ['solo si quien va por refuerzos no tiene a nadie más arriba', 'solo si arriba quedó alguien más'],
    llega_solo: ['solo si quien va por refuerzos llega sin nadie', 'solo si quien va por refuerzos llega con alguien más'],
    cuaderno: ['solo si sigue alguien que leyó el cuaderno de Noemí', 'solo si no queda nadie que leyera el cuaderno de Noemí'],
    mintio: ['solo si el capitán dijo que no había nadie más fuera de la lista', 'solo si el capitán no le mintió a nadie que siga aquí'],
    perdida: ['solo si la sala trasera se perdió', 'solo si la sala trasera se aseguró'],
    bajas: ['solo con bajas anteriores', 'solo sin bajas anteriores'],
    una_baja: ['solo con una única baja anterior', 'solo si no hubo exactamente una baja'],
    varias_bajas: ['solo con dos bajas anteriores o más', 'solo con menos de dos bajas anteriores'],
    desprestigio: ['solo si el capitán perdió prestigio', 'solo si el capitán conserva su prestigio'],
    relevo: ['solo si Nico lleva el soplete', 'solo si Nico no lleva el soplete'],
    oficio: ['solo si Nico ya aprendió el oficio', 'solo si Nico no aprendió el oficio'],
    adrenalina: ['solo sin médica desde antes', 'solo con médica'],
    senuelo: ['solo si Clara usó el señuelo', 'solo si nadie usó el señuelo'],
    debiles: ['solo con el ciclo cortado', 'solo con el ciclo completo'],
    intruso: ['solo si alguien se lleva la tarjeta', 'solo si nadie se lleva la tarjeta'],
    sella: ['solo si queda quien sepa soldar', 'solo si no queda quien sepa soldar'],
    quedaron: ['solo si alguien quedó del otro lado de la compuerta', 'solo si no quedó nadie adentro'],
    abiertas: ['solo si quedó alguna compuerta sin cerrar', 'solo con todas las compuertas cerradas'],
    permiso: ['solo si el capitán vive y llega sin salas perdidas y con menos de dos bajas', 'solo si se perdió una sala, hubo dos bajas o más o falta el capitán'],
    prestigio_alto: ['solo si el capitán conserva su prestigio', 'solo si el capitán perdió prestigio'],
    contra: ['solo si el capitán y quien le discute siguen en pie', 'solo si falta el capitán, o quien le discuta'],
    atados: ['solo si siguen en el mismo cable', 'solo si ya no van en el mismo cable'],
    harto: ['solo si quien discute desconfía mucho y al capitán le queda poco prestigio', 'solo si todavía espera una respuesta'],
    mismo_cable: ['solo si vuelven en el mismo cable', 'solo si no vuelven en el mismo cable'],
    impares: ['solo si son impares', 'solo si son pares'],
    cuerpos: ['solo si hay cuerpos a la deriva', 'solo si no hay cuerpos a la deriva'],
    cuerpos_varios: ['solo si hay más de un cuerpo a la deriva', 'solo si no hay más de un cuerpo a la deriva'],
    cayeron: ['solo si alguien cayó', 'solo si volvieron todos'],
    con_capitan: ['solo si el capitán sigue en pie', 'solo sin el capitán'],
    otra_vez: ['solo si quien abre la cuna ya se lo contó a otro de los tres', 'solo la primera vez que lo cuenta'],
    elige_grupo: ['solo si hay más gente de la que puede bajar', 'solo si bajan todos los que pueden'],
    solo_uno: ['solo si baja uno solo', 'solo si bajan dos o más'],
    nadie_arriba: ['solo si no queda nadie en el puente', 'solo si alguien se queda en el puente'],
    con_contra: ['solo si quien le discute sigue ahí', 'solo si quien le discute ya no está'],
    mayoria: ['solo si la mayoría está con el capitán', 'solo si la mayoría no está con el capitán'],
    bodega_perdida: ['solo si la bodega se perdió desde el casco', 'solo si la bodega no se perdió desde el casco'],
    sello: ['solo si alguien encontró la sierra', 'solo si nadie encontró la sierra'],
    cuenta: ['solo si la puerta cedió con la tripulación en la sala', 'solo si la puerta cedió con el carro todavía en el túnel'],
    pudo: ['solo si el capitán salió y no detuvo la apertura', 'solo si el capitán no llegó a salir de la antesala'],
    antesala_muertos: ['solo si alguien quedó en la antesala cuando se abrió', 'solo si no quedó nadie en la antesala'],
    puerta_rota: ['solo si el capitán detuvo la apertura con la puerta ya rota', 'solo si la puerta de la bodega no se rompió'],
    leyo_antesala: ['solo si quien discute leyó que la apertura se podía cancelar', 'solo si quien discute no leyó lo de la antesala'],
    contra_mayoria: ['solo si la mayoría está en contra del capitán', 'solo si la mayoría no está en contra del capitán'],
    hay_manda: ['solo si queda quien mande', 'solo si no queda quien mande'],
    con_manda: ['solo si sigue con vida quien mandaba', 'solo si no queda quien mandaba'],
    hay_contra: ['solo si alguien pide que se abra', 'solo si no queda quien pida que se abra'],
    lector: ['solo si alguien leyó los registros del capitán', 'solo si nadie leyó los registros del capitán'],
    saben_antesala: ['solo si se sabe lo que pasó en la antesala', 'solo si no se sabe lo que pasó en la antesala'],
    separados: ['solo si Nico y Dante quedan uno de cada lado', 'solo si Nico y Dante no quedan uno de cada lado'],
    murieron: ['solo si alguien murió en la pelea', 'solo si no murió nadie en la pelea'],
    remataron: ['solo si alguien terminó con quien estaba en el suelo', 'solo si nadie terminó con quien estaba en el suelo'],
    guardianes: ['solo si alguien se quedaría a cuidar la baliza', 'solo si nadie se quedaría a cuidar la baliza'],
    entra_uno: ['solo si a la bóveda entra una sola persona', 'solo si a la bóveda entran varios'],
    dos: ['solo si quedan dos con vida', 'solo si quedan más de dos con vida'],
    duelo: ['solo si a la mesa llegan dos, uno de cada lado', 'solo si a la mesa llegan más de dos'],
    sin_mision: ['solo si con quien manda no se queda nadie', 'solo si alguien se queda con quien manda'],
    sin_planeta: ['solo si no se va nadie más', 'solo si se va alguien más']
  };
  if (!textos[k]) throw new Error(`condición que el visor no conoce: ${cond}`);
  return textos[k][no ? 1 : 0];
}

// Cómo nombra quien da la orden las cápsulas de la tarima (como _capsulas_dichas en el
// juego): por su número y por quién duerme adentro; si están todas, solo los números.
function capsulasDichas(capsulas, tarima) {
  const en = capsulas.filter(x => tarima.includes(x.quien));
  if (!en.length) return 'Ninguna cápsula';
  const dicho = `${en.length === 1 ? 'Cápsula' : 'Cápsulas'} ${lista(en.map(x => NUMEROS[x.numero]))}`;
  if (en.length === capsulas.length) return dicho;
  return `${dicho}: ${lista(en.map(x => x.rol))}`;
}

// Lo que una línea dice de esta partida y de la anterior (los {…} del texto).
function conDatos(texto, c, p, datos) {
  if (!texto || !texto.includes('{')) return texto || '';
  const cap = c.cap;
  if (cap.capsulas) {
    const turnos = cap.deshielo[p.dec.deshielo || 'normal'];
    const quedan = frios(cap, p);
    texto = texto
      .replace('{capsulas}', capsulasDichas(c.h.capsulas, p.tarima))
      .replace('{minutos}', mayuscula(NUMEROS[turnos] ?? String(turnos)))
      .replace('{turnos}', NUMEROS[turnos] ?? String(turnos))
      .replace('{frios}', quedan === 1 ? 'un dormido' : `${NUMEROS[quedan] ?? quedan} dormidos`);
  }
  const cajas = n => n === 0 ? 'ninguna caja' : n === 1 ? 'una caja' : `${NUMERAS[n] ?? n} cajas`;
  if (cap.cosecha) texto = texto.replace('{comida}', mayuscula(cajas(c.h.comida)));
  if (cap.despensa) {
    const hay = `${cajas(c.momento === 'final' ? c.h.quedan : c.h.despensa)} de comida`;
    texto = texto.replace('{despensa}', texto.startsWith('{despensa}') ? mayuscula(hay) : hay);
  }
  if (cap.tunel) {
    const h = c.h;
    const quien = id => id ? datos.elenco[id].nombre : '';
    texto = texto
      .replace('{rescata}', quien(h.rescata)).replace('{despierta}', lista(h.despiertan.map(quien))).replace('{rocia}', quien(c.rocia))
      .replace('{casco}', NUMERAS[cap.tunel.casco])
      .replace('{adentro}', lista(h.siguenAdentro.map(quien))).replace('{cuantos_adentro}', h.siguenAdentro.length === 1 ? 'una persona' : `${NUMEROS[h.siguenAdentro.length]} personas`)
      .replace('{espuma}', NUMERAS[c.momento === 'antes' ? cap.tunel.cargas : h.espuma])
      .replace('{grietas}', h.grietas === 1 ? 'Una grieta' : `${mayuscula(NUMERAS[h.grietas])} grietas`);
  }
  if (cap.casco) {
    const nombres = ids => lista(ids.map(id => datos.elenco[id].nombre));
    texto = texto
      .replace('{contra}', c.contra ? datos.elenco[c.contra].nombre : '').replace('{cambio}', cambioDicho(datos, cap, c.h.cambios[p.dicho] || {}))
      .replace('{cuerpos}', nombres(c.h.cuerpos)).replace('{barridos}', nombres(c.h.vacio.sala)).replace('{lanzado}', nombres(c.h.vacio.lanzado)).replace('{de_la_antesala}', nombres(c.h.vacio.antesala))
      .replace('{cayeron}', `${c.h.cayeron.length === 1 ? 'Cayó' : 'Cayeron'} ${nombres(c.h.cayeron)}`)
      .replace('{abiertas}', c.h.grietas === 1 ? 'una grieta' : `${NUMERAS[c.h.grietas]} ${c.h.grietas ? 'grietas' : 'grieta'}`);
  }
  if (cap.helada) {
    const nombres = ids => lista(ids.map(id => datos.elenco[id].nombre));
    texto = texto
      .replace('{bajan}', NUMEROS[c.h.bajan.length]).replace('{por}', c.h.por[c.ultimo] ? datos.elenco[c.h.por[c.ultimo]].nombre : '')
      .replace('{dormidos}', nombres(c.h.dormidos)).replace('{cargas}', NUMERAS[cap.helada.cargas])
      .replace('{cayeron}', `${c.h.cayeron.length === 1 ? 'Cayó' : 'Cayeron'} ${nombres(c.h.cayeron)}`);
  }
  if (cap.peso) {
    const nombres = ids => lista(ids.map(id => datos.elenco[id].nombre));
    const { sello, perdido, mordidas } = c.h;
    texto = texto
      .replace('{contra}', c.contra ? datos.elenco[c.contra].nombre : '').replace('{cambio}', cambioDicho(datos, cap, c.h.cambios[p.dicho] || {}))
      .replaceAll('{sello}', sello ? datos.elenco[sello.id].nombre : '').replace('{halla}', sello ? datos.elenco[sello.halla].nombre : '')
      .replace('{perdido}', nombres(perdido.quienes)).replace('{mordida}', mordidas.length ? cap.peso.salas.find(r => r.id === mordidas[0]).nombre : '')
      .replace('{cayeron}', `${c.cayeron.length === 1 ? 'Cayó' : 'Cayeron'} ${nombres(c.cayeron)}`);
  }
  if (cap.motin) {
    const { h } = c;
    const quien = id => id ? datos.elenco[id].nombre : '';
    const nombres = ids => lista(ids.map(quien));
    const van = n => n === 0 ? 'no se va nadie' : n === 1 ? 'se va uno' : `se van ${NUMEROS[n] ?? n}`;
    const cuantos = n => n === 11 ? 'once' : n === 12 ? 'doce' : n === 13 ? 'trece' : NUMEROS[n] ?? String(n);
    texto = texto
      .replaceAll('{manda}', quien(h.manda)).replaceAll('{contra}', quien(c.contra)).replace('{lector}', quien(h.lector))
      .replace('{van_calla}', van(h.van.calla)).replace('{van_verdad}', van(h.van.verdad))
      .replace('{mision}', nombres(h.mision.filter(id => id !== h.manda))).replace('{planeta}', nombres(h.planeta.filter(id => id !== c.contra)))
      .replace('{vivos}', cuantos(cuantosViven(c))).replace('{muertos}', cuantos(c.muertos.size)).replace('{desperto}', quien(h.saco))
      .replace('{guardianes}', nombres(h.guardianes)).replace('{adentro}', nombres(h.adentro))
      .replaceAll('{caido}', quien(c.suceso)).replace('{remata}', quien(h.remata[c.suceso])).replace('{murieron}', nombres(h.murieron));
  }
  const caidos = c.h.bajas.map(id => datos.elenco[id].nombre);
  const salieron = cap.tripulacion.length - caidos.length;
  if (cap.descanso) {
    const h = c.h;
    texto = texto
      .replace('{cajas}', h.cajas === 1 ? 'Una caja' : `${mayuscula(NUMERAS[h.cajas] ?? String(h.cajas))} cajas`)
      .replace('{abiertas}', h.puertas === 1 ? 'una compuerta' : `${NUMERAS[h.puertas] ?? h.puertas} compuertas`)
      .replace('{npruebas}', h.pruebas === 1 ? 'un registro' : `${h.pruebas > 0 ? NUMEROS[h.pruebas] : 'cero'} registros`)
      .replace('{adentro}', lista(h.adentro.map(id => datos.elenco[id].nombre)))
      .replace('{intruso}', h.intruso ? datos.elenco[h.intruso].nombre : 'Alguien')
      .replace('{sillas}', caidos.length === 1 ? 'Hay una silla vacía' : `Hay ${NUMERAS[caidos.length] ?? caidos.length} sillas vacías`);
  }
  return texto
    .replace('{salieron}', salieron === 1 ? 'Salí yo' : `Salimos ${NUMEROS[salieron] ?? salieron}`)
    .replace('{caidos}', lista(caidos))
    .replace('{quedaron}', caidos.length === 1 ? 'se quedó' : 'se quedaron');
}

// "Maidana y Noemí confían más en el capitán. Greta, menos." (como _con_casco en el juego).
export function cambioDicho(datos, cap, cambio) {
  const de = mas => [...cap.tripulacion, ...cap.tropa.map(x => x.id), cap.suplente.quien].filter(id => mas ? cambio[id] > 0 : cambio[id] < 0).map(id => datos.elenco[id].nombre);
  const mas = de(true), menos = de(false);
  const confian = l => l.length === 1 ? 'confía' : 'confían';
  const dicho = mas.length ? `${lista(mas)} ${confian(mas)} más en el capitán.` : '';
  if (!menos.length) return dicho;
  return dicho ? `${dicho} ${lista(menos)}, menos.` : `${lista(menos)} ${confian(menos)} menos en el capitán.`;
}

// Las líneas de una escena, una por una y en orden: si se dice, quién la dice y por qué no.
// Las decisiones se toman al llegar a ellas: lo que sigue puede depender de lo decidido.
// decidido: lo que ya se decidió antes de esta escena; null si las decisiones se toman en
// ella (hasta que se decide, la tarima está como manda el protocolo).
export function decir(datos, lineas, c, decidido = null) {
  c = { ...c };                                            // elegir quién sube al carro cambia quién está
  const p = { dec: { ...(decidido || {}) }, enTarima: c.enTarima, tarima: c.h.enTarima };
  if (decidido === null && c.cap.capsulas) {
    p.tarima = c.h.orden.slice(0, c.cap.protocolo);
    p.enTarima = p.tarima.length;
  }
  const out = [];
  lineas.forEach((l, i) => {
    if (c.conTelon && ['telon', 'mapa'].includes(l.fx)) c.presentes = c.hablan = l.fx === 'telon' ? c.conTelon : c.enMapa;
    const falla = l.quitada ? QUITADA : (l.si || []).find(cond => !cumple(cond, c, p));
    const porFalta = (l.si || []).filter(cond => cond.startsWith('sin:')).map(cond => cond.slice(4));
    if (l.elige) {
      if (l.solo) {                                        // no se pregunta: queda decidido así
        if (!falla) { p.dec[l.elige] = l.solo; p.dicho = l.elige; if (l.elige === 'respuesta') Object.assign(c, c.trasResponder); }
        return;
      }
      if (l.parejas) {                                     // no cambia nada de lo que se dice
        const hay = (c.h.contra.antes ? c.h.parejas.slice(1) : c.h.parejas).flat().length > 2;
        out.push({ i, k: l.k, tipo: 'decision', dicha: !falla && hay, motivo: falla ? motivo(falla, datos) : hay ? '' : 'con una sola pareja no hay nada que elegir', clave: l.elige,
          titulo: l.titulo, nota: l.nota, elegida: '', opciones: [], parejas: c.h.parejas });
        return;
      }
      const elegida = c.elige[l.elige];
      // en el carro cabe lo que cabe: si suben todos, el juego no pregunta
      const todosSuben = l.varios && c.h.elegibles.length <= c.h.elegidos.length;
      const porque = falla ? motivo(falla, datos) : todosSuben ? 'caben todos los que quedan' : '';
      const enGrupo = l.varios || l.bajan;                 // se eligen personas: quiénes suben, o quiénes bajan
      const varios = enGrupo ? { varios: true, opciones: c.h.elegibles.map(id => ({ v: id, name: datos.elenco[id].nombre, text: datos.elenco[id].cargo })) } : {};
      if (!falla) {
        p.dec[l.elige] = elegida;
        p.dicho = l.elige;
        if (l.elige === 'respuesta') Object.assign(c, c.trasResponder);      // cada uno elige su lado
        if (l.varios) {                                    // desde aquí, en el mapa solo están los del carro
          c.presentes = new Set(c.h.suben);
          c.hablan = new Set([...c.h.suben, ...c.cap.voces]);
          c.radio = new Set([...c.vivos, ...c.cap.voces]);
        }
        if (l.elige === 'capsulas') {
          p.tarima = c.h.orden.slice(0, elegida);
          p.enTarima = p.tarima.length;
        }
      }
      out.push({ i, k: l.k, tipo: 'decision', dicha: !porque, motivo: porque, clave: l.elige,
        titulo: conDatos(l.titulo, c, p, datos), elegida,
        nota: conDatos(l.nota, c, p, datos).replace('{pilla}', c.contra && pillado(c.cap, c.h, l.elige) ? `${datos.elenco[c.contra].nombre} tiene el registro que lo desmiente.` : '').trim(),
        opciones: (l.opciones || []).filter(o => (o.si || []).every(cond => cumple(cond, c, p))).map(o => ({ ...o, name: conDatos(o.name, c, p, datos), text: conDatos(o.text, c, p, datos) })), ...varios });
      return;
    }
    // una voz sola habla aunque no esté en el tablero, mientras siga viva; '@intruso' es
    // quien se llevó la tarjeta, sea quien sea; '@rescata', quien va por refuerzos, y '@rocia',
    // quien lleva el señuelo; '@contra', quien le discute al capitán, y '@antena', quien la
    // revisa; '@por', quien abrió la cuna; '@sello', quien lo cortó, y '@halla', quien lo descubre;
    // en el motín, '@manda', '@lector', '@abrio' y '@remata' (ver src/data/motin.js). Por radio habla también quien no va en el carro.
    const sola = typeof l.who === 'string';
    const papel = sola && l.who[0] === '@' ? { '@intruso': c.h.intruso, '@rescata': c.h.rescata, '@rocia': c.rocia, '@contra': c.contra, '@antena': c.h.revisa, '@por': c.h.por?.[c.ultimo], '@sello': c.h.sello?.id, '@halla': c.h.sello?.halla,
      '@manda': c.h.manda, '@lector': c.h.lector, '@abrio': c.h.abrio, '@remata': c.h.remata?.[c.suceso] }[l.who] || '' : null;
    const candidatos = !l.who ? null : papel !== null ? (papel ? [papel] : []) : [].concat(l.who);
    // otro: true, a lo que se acaba de decir contesta alguien más: nadie se contesta solo
    const otro = l.otro ? c.hablo : '';
    const puede = l.radio && c.radio ? id => c.radio.has(id) : sola && c.hablan ? id => c.hablan.has(id) : id => esta(id, c);
    const reo = sola ? '' : condenado(c, p);              // a quien acaban de condenar no le toca opinar
    const voz = candidatos ? candidatos.find(id => id !== otro && id !== reo && puede(id)) || null : null;
    if (!falla && voz) c.hablo = voz;
    const sinVoz = !!candidatos && !voz;
    let porque = '';
    if (falla) porque = motivo(falla, datos);
    else if (sinVoz) porque = !candidatos.length ? { '@intruso': 'nadie se llevó la tarjeta', '@rescata': 'nadie fue por refuerzos', '@rocia': 'nadie lleva el señuelo', '@contra': 'no queda quien le discuta', '@antena': 'nadie revisa la antena', '@por': 'nadie abre la cuna', '@sello': 'nadie encontró la sierra', '@halla': 'nadie encontró la sierra', '@manda': 'no queda quien mande', '@lector': 'nadie leyó los registros', '@abrio': 'nadie llega a la puerta', '@remata': 'nadie termina con quien está en el suelo' }[l.who] : l.otro && candidatos.some(puede) ? 'no queda otro que lo diga' : candidatos.length === 1 ? `falta ${datos.elenco[candidatos[0]].nombre}` : 'no queda quién lo diga';
    out.push({
      i, k: l.k, tipo: l.text ? 'linea' : 'efecto', dicha: !falla && !sinVoz, motivo: porque,
      quien: voz || (candidatos ? candidatos[0] || null : null),
      faltan: falla || sinVoz ? (l.si || []).filter(cond => !cumple(cond, c, p)).length + (sinVoz ? 1 : 0) : 0,      // qué tan lejos está de decirse
      fijo: sola && papel === null,                          // una sola voz posible
      enLugarDe: voz && candidatos[0] !== voz ? candidatos[0] : null,
      porFalta: !falla && !sinVoz ? porFalta : [],
      texto: conDatos(l.text, c, p, datos), fx: l.fx || '', lugar: l.lugar || '', estrella: false,
      ...(l.cara ? { cara: l.cara } : {}), ...(l.at ? { en: l.at } : {}), ...(l.nueva ? { nueva: true } : {}),
      ...(l.radio && voz && !c.presentes.has(voz) ? { radio: true } : {}),
      ...(l.fx === 'pasa' && voz && c.reparto?.[voz] ? { con: c.reparto[voz].lado === 'mision' ? c.h.manda : c.contra } : {})
    });
  });
  return out;
}

// De las versiones de una escena, la primera que se puede decir entera, con todas sus
// voces en la sala (como _version en el juego). '' si ninguna.
function version(cap, nombres, c) {
  for (const nombre of nombres) {
    const lineas = (cap.guion[nombre] || []).filter(l => !l.quitada && !l.nueva);
    let hablo = '';
    if (lineas.length && lineas.every(l => !l.who || (hablo = [].concat(l.who).find(id => c.presentes.has(id) && !(l.otro && id === hablo))))) return nombre;
  }
  return '';
}

// Si la escena ocurre en esta partida, y si no, por qué.
function ocurre(datos, capId, e, esc, c) {
  const cap = c.cap;
  const h = c.h;
  if (capId === 'nave1') return c.presentes.size > 0 ? '' : 'no queda nadie en la sala';
  if (cap.cosecha) {
    if (c.presentes.size > 0) return '';
    return esc.id === 'final' ? 'nadie llega a la antesala: la partida se pierde' : 'no queda nadie en la sala: la partida se pierde';
  }
  if (cap.tunel) return ocurreEnElTunel(datos, h, esc, c);
  if (cap.casco) {
    if (!h.aBordo.length) return 'no queda nadie a bordo';
    if (esc.id === 'intro') return '';
    if (!h.afuera.length) return 'no queda nadie afuera: la partida se pierde';
    if (esc.grieta) return h.cerradas >= esc.grieta ? '' : 'esa grieta queda abierta';
    switch (esc.id) {
      case 'mochilas':
        return !h.sella ? 'ya salieron todos con su espuma' : h.afuera.includes('greta') || h.afuera.includes('nico') ? 'afuera queda quien sabe soldar' : '';
      case 'antena':
        if (h.revisa) return '';
        return h.cerradas < cap.casco.grietas ? 'nadie va mientras queden grietas abiertas' : 'nadie llega a revisarla';
      case 'final':
        if (h.cerradas < cap.casco.grietas) return 'quedan grietas abiertas';
        return h.quedan.length ? '' : 'no vuelve nadie: la partida se pierde';
      case 'retirada':
        if (h.cerradas >= cap.casco.grietas) return 'se cierran las tres grietas';
        return h.quedan.length ? '' : 'no vuelve nadie: la partida se pierde';
    }
    return '';
  }
  if (cap.helada) {
    if (!h.aBordo.length) return 'no queda nadie a bordo';
    if (esc.id === 'intro') return '';
    if (!h.abajo.length) return 'no queda nadie abajo: la partida se pierde';
    if (esc.cuna) {
      if (h.despiertos.includes(esc.cuna)) return '';
      const el = datos.elenco[esc.cuna].nombre;
      return h.dormidos.includes(esc.cuna) ? `nadie abre la cuna: ${el} sigue durmiendo ahí abajo` : h.bajas.includes(esc.cuna) ? `${el} murió antes` : `${el} ya está a bordo`;
    }
    if (esc.id === 'final') return h.vuelven.length ? '' : 'no vuelve nadie: la partida se pierde';
    return '';
  }
  if (cap.peso) {
    if (!h.aBordo.length) return 'no queda nadie a bordo';
    if (esc.id === 'intro') return '';
    if (!h.afuera.length) return 'no queda nadie: la partida se pierde';
    switch (esc.id) {
      case 'helados': return h.heladas ? '' : 'en el capítulo anterior no quedó nadie en el hielo';
      case 'primera': return h.sueltas.length ? '' : 'no se suelta ninguna sala';
      case 'mordida': return h.mordidas.length ? '' : 'la boca no alcanza ninguna sala';
      case 'sello': return h.sello ? '' : e.halla === 'nadie' ? 'nadie revisa el dormitorio' : 'no hay de quién sospechar';
      case 'perdido': return !h.pierde.length ? 'nadie se va con una sala ni con la boca' : h.siguen.length ? '' : 'no queda nadie: la partida se pierde';
      case 'final': return !h.quedan.length ? 'no queda nadie: la partida se pierde' : h.libres ? '' : 'se sueltan menos de cuatro salas: el gigante llega al puente y la partida se pierde';
    }
    return '';
  }
  if (cap.motin) {
    if (!h.aBordo.length) return 'no queda nadie a bordo';
    if (esc.id === 'intro') return '';
    switch (esc.id) {
      case 'caido': return h.antesDelFin.length ? '' : h.caidos.length ? `con la caída de ${datos.elenco[h.caidos[0]].nombre} ya termina la pelea` : 'nadie queda en el suelo';
      case 'mordido':
      case 'comido': return h.comidos.length ? '' : 'el enjambre no alcanza a nadie en el suelo';
      case 'rematado': return h.rematados.length ? '' : h.modo !== 'boveda' ? 'aquí nadie termina con quien está en el suelo' : 'nadie termina con quien está en el suelo';
    }
    return h.pierde ? 'no queda nadie en pie: la partida se pierde' : '';
  }
  if (cap.descanso) {
    const nadie = 'no queda nadie que pueda llevarse la tarjeta';
    if (esc.prueba) {
      if (!h.intruso) return nadie;
      if (h.pruebas >= esc.prueba) return '';
      return h.revocada && esc.prueba > 1 ? 'con la tarjeta anulada ya no puede abrir ese cuarto' : 'no llega a registrar esa terminal';
    }
    switch (esc.id) {
      case 'proyector': {
        const de = datos.elenco[cap.suplente.de].nombre;
        if (!h.suplente) return h.aBordo.includes(cap.suplente.de) ? `${de} sigue en pie` : `${de} no está a bordo`;
        return h.suplente.desde === 'asedio' ? '' : `${de} murió antes: ${datos.elenco[h.suplente.quien].nombre} ya tomó su puesto`;
      }
      case 'llegada': return h.intruso ? '' : nadie;
      case 'tarjeta':
        if (!h.intruso) return nadie;
        return h.enConsola ? '' : 'no hay nadie en la consola de compuertas: nadie ve el registro';
      case 'anulada':
        if (!h.intruso) return nadie;
        if (h.revocada) return '';
        return h.modo === 'decide' ? 'Greta calla: la tarjeta sigue valiendo' : h.modo === 'mando' ? 'sin capitán, nadie anula la tarjeta' : 'nadie vio el registro: la tarjeta sigue valiendo';
      case 'retirada':
        if (!h.intruso) return nadie;
        return h.destino === 'retirado' ? '' : h.destino === 'cayo' ? 'cae en el pasillo de servicio' : 'no llega a salir antes del cambio de guardia';
      case 'tarde':
        if (!h.intruso) return nadie;
        return h.destino === 'tarde' ? '' : h.destino === 'cayo' ? 'cayó en el pasillo de servicio' : 'volvió a tiempo';
    }
    return '';
  }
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

// Lo mismo, en el capítulo 4.
function ocurreEnElTunel(datos, h, esc, c) {
  const nombre = id => datos.elenco[id].nombre;
  const sup = c.cap.suplente;
  if (!h.aBordo.length) return 'no queda nadie a bordo';
  if (esc.id === 'intro') return '';
  const lleva = id => id ? `${nombre(id)} sigue en pie, con el señuelo y la espuma` : 'nadie lleva el señuelo';
  if (esc.id === 'aerosol_tunel') {
    if (h.pasaEnTunel) return '';
    return !h.caenTunel.includes(h.fijo) ? lleva(h.fijo) : h.fijo === sup.de ? `el puesto de ${nombre(sup.de)} es para ${nombre(sup.quien)}` : 'no queda nadie en el carro';
  }
  if (['radio', 'lejos'].includes(esc.id)) {
    if (!h.vanEnCarro.length) return 'no queda nadie en el carro';
    if (esc.id === 'lejos') return h.lejos ? '' : 'el carro llega a la sala antes que el perforador a la puerta';
    return h.rescata ? '' : 'no queda quién vaya por refuerzos';
  }
  if (esc.id === 'retirada') {
    if (h.hayRetirada) return '';
    return h.fin === 'mayor' || h.fin === 'detenida' ? 'cae el perforador' : h.fin === 'bodega' ? 'no sale nadie: la partida se pierde' : 'no queda nadie arriba: la partida se pierde';
  }
  if (h.fin === 'temprano') return 'la puerta cede con el carro todavía en el túnel: nadie llega a la sala';
  if (!h.sala) return 'se pierde el carro: nadie llega a la sala';
  const cede = h.fin === 'bodega' ? 'cede la puerta de la bodega' : '', aguanta = 'la puerta de la bodega aguanta', nadie = 'no queda nadie en la sala: la partida se pierde';
  switch (esc.id) {
    case 'proyector':
      if (h.suplente && h.suplente.desde !== 'antes') return '';
      return h.bajas.includes(sup.de) ? `${nombre(sup.de)} murió antes: ${nombre(sup.quien)} ya tomó su puesto`
        : h.aBordo.includes(sup.de) ? `${nombre(sup.de)} sigue en pie` : `${nombre(sup.de)} no está a bordo`;
    case 'vencida': return !h.cuenta ? aguanta : h.quedan.length ? '' : nadie;
    case 'tarjeta':
      if (!h.cuenta) return aguanta;
      if (h.fin === 'detenida') return '';
      return !h.quedan.includes('quiroga') ? 'el capitán no está: nadie puede detenerla' : !h.pudo ? 'el capitán no llega a la compuerta' : h.adentro.length ? '' : 'el capitán sale último: no queda nadie adentro';
    case 'frenada':
    case 'pared': return !h.cuenta ? aguanta : h.fin === 'detenida' ? '' : 'nadie detiene la apertura';
    case 'adentro': return !h.cuenta ? aguanta : h.fin === 'detenida' ? 'el capitán detiene la apertura' : h.adentro.length ? '' : 'salen todos a tiempo';
    case 'limpiar': return cede || (h.quedan.length ? '' : nadie);
    case 'puerta': return h.apuro ? '' : 'a la puerta le quedan más de tres golpes';
    case 'aerosol': return h.pasaEnSala ? '' : h.quedan.length ? lleva(h.rociaFinal) : 'no queda nadie en la sala';
    case 'final': return cede || (h.quedan.length ? '' : nadie);
  }
  return '';
}

// Una escena con sus líneas, en el estado e.
function escena(datos, capId, e, esc) {
  const cap = capitulo(datos, capId);
  const c = contexto(datos, capId, e, esc.momento, esc);
  const nombre = esc.cual ? esc.cual(c) : esc.versiones ? version(cap, esc.versiones, c) : esc.id;
  const lineas = cap.guion[nombre] || cap.guion[esc.versiones?.[0] ?? esc.id] || [];
  // las decisiones se toman en la escena de entrada; las demás ya las encuentran tomadas
  // (en los capítulos 3 a 9 cada una se toma en su escena)
  const decidido = esc.momento === 'antes' ? null : nombre === 'tarjeta' ? {} : c.decididas;
  let porque = ocurre(datos, capId, e, esc, c);
  const dichas = decir(datos, lineas, c, decidido);
  if (!porque && (cap.descanso || cap.tunel || cap.casco || cap.helada || cap.peso || cap.motin) && !dichas.some(l => l.dicha)) porque = 'no queda quién diga nada';
  return {
    tipo: 'escena', id: esc.id, version: nombre, titulo: esc.titulo, momento: esc.momento, ...(esc.opcional ? { opcional: true, rotulo: 'En la bóveda' } : {}), ...(esc.boveda ? { boveda: true } : {}),
    cuando: esc.cuando.replace('{avisa}', cap.registro?.avisa ?? cap.cosecha?.avisa ?? '').replace('{cierra}', NUMEROS[cap.cosecha?.turnos] ?? '').replace('{llega}', cap.intruso?.llega ?? '')
      .replace('{cuenta}', NUMEROS[cap.tunel?.apertura?.turnos] ?? '').replace('{frena}', NUMEROS[cap.tunel?.apertura?.pared] ?? ''),
    ocurre: !porque, porque, lineas: dichas
  };
}

// Lo que deja una conversación de la mesa, en palabras: el primer efecto cuya condición
// se cumpla (como _efecto en el juego).
function dejaLaCharla(datos, ch, c) {
  const efecto = Array.isArray(ch.efecto)
    ? ch.efecto.find(x => !x.si || cumple(x.si, c, { dec: {} })) || {}
    : ch.efecto || {};
  const partes = [];
  if (efecto.xp) partes.push(`${efecto.xp} de experiencia para cada uno`);
  for (const [id, n] of Object.entries(efecto.lealtad || {})) {
    partes.push(`${datos.elenco[id].nombre} ${n > 0 ? 'gana' : 'pierde'} lealtad al capitán`);
  }
  return partes.join(' · ');
}

// Una conversación de la mesa: ocurre si el jugador sienta a los dos a conversar. No lleva
// estrellas: de dos que hablan, todo lo que dice cada uno es suyo.
function charla(datos, capId, e, ch) {
  const c = contexto(datos, capId, e, 'asedio');
  const faltan = ch.entre.filter(id => !c.h.enMesa.includes(id));
  let porque = '';
  if (faltan.length) {
    porque = faltan.map(id => id === c.h.intruso ? `${datos.elenco[id].nombre} no está en la mesa: se llevó la tarjeta` : `falta ${datos.elenco[id].nombre}`).join(' y ');
  }
  return {
    tipo: 'escena', id: `charla_${ch.id}`, version: ch.id, titulo: ch.titulo, momento: 'asedio', opcional: true,
    cuando: `Opcional: si ${lista(ch.entre.map(id => datos.elenco[id].nombre))} se sientan a conversar. Le gasta el turno solo a quien la empieza y ocurre una sola vez.`,
    ocurre: !porque, porque, lineas: decir(datos, ch.lineas, c, c.decididas), deja: porque ? '' : dejaLaCharla(datos, ch, c)
  };
}

// Lo que se dicen dos de la tripulación la primera vez que se pegan, en el capítulo 9: una tanda por
// cada par que quedó de lados distintos y, al final, lo que dice quien no tiene nada propio que
// decirle a otro (_se_cruzan, en el juego).
function cruces(datos, capId, e) {
  const c = contexto(datos, capId, e, 'asedio'), { h, cap } = c;
  const como = h.respuesta === 'verdad' ? 'verdad' : 'calla';
  const lineas = [], gritan = new Set();
  if (h.pelean) {
    for (let i = 0; i < h.aBordo.length; i++) for (const b of h.aBordo.slice(i + 1)) {
      const a = h.aBordo[i], par = [a, b].sort();
      if (h.reparto[a].lado === h.reparto[b].lado || par.join() === 'dante,nico') continue;      // entre hermanos no se pegan
      const suyas = cap.motin.cruces[par.join('|')]?.[como];
      if (!suyas) { gritan.add(a).add(b); continue; }
      const estan = new Set(par);
      lineas.push({ tipo: 'efecto', dicha: true, motivo: '', quien: null, texto: `${lista(par.map(id => datos.elenco[id].nombre))}.`, fx: '', porFalta: [], estrella: false });
      lineas.push(...decir(datos, suyas, { ...c, presentes: estan, hablan: estan }, c.decididas));
    }
    if (gritan.size) {
      lineas.push({ tipo: 'efecto', dicha: true, motivo: '', quien: null, texto: 'Con quien no tiene nada propio que decirle, una sola vez.', fx: '', porFalta: [], estrella: false });
      for (const id of h.aBordo) if (gritan.has(id)) lineas.push(...decir(datos, [{ k: `motin.grito-${id}-${como}`, who: id, text: cap.motin.gritos[id][como] }], c, c.decididas));
    }
  }
  return {
    tipo: 'escena', id: 'cruces', version: 'cruces', titulo: 'Cuando se cruzan', momento: 'asedio', opcional: true, rotulo: 'En la pelea',
    cuando: 'Opcional: la primera vez que dos que quedaron de lados distintos se pegan. Cada par se dice lo suyo una sola vez.',
    ocurre: lineas.length > 0, porque: lineas.length ? '' : 'no hay pelea entre ellos', lineas
  };
}

// El estado e, con id fuera de la sala desde justo antes de ese momento.
function sin(datos, cap, e, id, momento, intruso = null) {
  const capId = cap.id;
  const o = structuredClone(e);
  // quien toma su puesto no aparece por sacarlo a él: se mira qué dicen los mismos de antes
  for (const x of cap.tropa || []) if (x.sin === id && !faltoEnPopa(e, id)) o.tropa[x.id] = 'dormida';
  if (capId === 'cosecha') {
    if (id in o.seis) o.seis[id] = momento === 'antes' ? 'antes' : 'asedio';
    else if (id in o.tropa) o.tropa[id] = momento === 'antes' ? 'dormida' : 'asedio';
    return o;
  }
  if (capId === 'tunel') {
    // en el túnel solo cae quien va en el carro: a los demás hay que sacarlos desde antes
    const h = hechos({ capitulos: [cap] }, capId, e);
    const como = momento === 'final' ? 'sala' : momento !== 'antes' && h.suben.includes(id) ? 'tunel' : 'antes';
    if (id in o.seis) o.seis[id] = como;
    else if (id in o.tropa) o.tropa[id] = como === 'antes' ? 'muerta' : como;
    return o;
  }
  if (capId === 'nave3') {
    // sin quien se llevó la tarjeta, se la lleva otro: hay que sacarlo desde antes
    if (id in o.seis) o.seis[id] = momento === 'antes' || id === intruso ? 'antes' : 'asedio';
    else if (id in o.relevos) o.relevos[id] = 'antes';
    else if (id in o.tropa) o.tropa[id] = 'dormida';
    return o;
  }
  if (capId === 'motin') {
    const como = momento === 'antes' ? 'antes' : 'comido';
    if (id in o.seis) o.seis[id] = como;
    else if (id in o.relevos) o.relevos[id] = como;
    else if (id in o.tropa) o.tropa[id] = como === 'antes' ? 'muerta' : como;
    return o;
  }
  if (capId === 'casco' || capId === 'peso') {
    const como = momento === 'antes' ? 'antes' : momento === 'final' ? 'final' : 'asedio';
    if (id in o.seis) o.seis[id] = como;
    else if (id in o.relevos) o.relevos[id] = como;
    else if (id in o.tropa) o.tropa[id] = como === 'antes' ? 'muerta' : como;
    return o;
  }
  if (capId === 'helada') {
    // abajo solo cae quien baja: a los demás hay que sacarlos desde antes; y quien duerme ahí
    // abajo no falta: lo despiertan más tarde
    const h = hechos(datos, capId, e);
    const como = momento === 'final' ? 'final' : momento !== 'antes' && h.bajan.includes(id) ? 'asedio' : 'antes';
    if (h.nuevos.includes(id)) o.nuevos[id] = momento === 'final' ? 'final' : 'luego';
    else if (id in o.relevos) o.relevos[id] = como;
    else if (id in o.seis) o.seis[id] = como === 'final' && !h.bajan.includes(id) ? 'antes' : como;
    else if (o.tropa[id] === 'rescatada') o.tropa[id] = momento === 'final' ? 'final' : 'dormida';
    else o.tropa[id] = como === 'antes' || (como === 'final' && !h.bajan.includes(id)) ? 'muerta' : como;
    return o;
  }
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
  if (esc.cuna) return;                                    // de dos que hablan, todo lo que dice cada uno es suyo
  const fijos = new Set(base.lineas.filter(l => l.tipo === 'linea' && l.dicha && l.fijo).map(l => l.quien));
  for (const id of capitulo(datos, capId).voces || []) if (!hechos(datos, capId, e).bajan?.includes(id)) fijos.delete(id);     // Vera no puede faltar
  const intruso = hechos(datos, capId, e).intruso || null;
  for (const id of fijos) {
    const otra = escena(datos, capId, sin(datos, capitulo(datos, capId), e, id, esc.momento, intruso), esc);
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
  // lo propio del capítulo (cae-<id>), la primera línea que corresponda; si no tiene, la del elenco
  const propia = (c.cap.guion[`cae-${id}`] || []).find(l => !l.quitada && (l.si || []).every(cond => cumple(cond, c, { dec: {} })));
  const b = { tipo: 'caida', id, momento, como, ultima: como !== 'cae' ? '' : propia ? propia.text : el.cae, k: propia ? propia.k : `elenco.${id}.cae`, duelo: [], nota: '' };
  const d = el.duelo;
  if (d) {
    b.nota = d.nota || '';
    // reacciona quien sigue en el tablero; después se lo reprocha al capitán, si también sigue
    if (d[como] && c.presentes.has(d.who)) {
      b.duelo.push({ quien: d.who, texto: d[como], k: `elenco.${id}.duelo-${como}` });
      if (d.reproche && d.reproche.a !== d.who && c.presentes.has(d.reproche.a)) b.duelo.push({ quien: d.who, texto: d.reproche.text, a: d.reproche.a, k: `elenco.${id}.reproche` });
    }
  }
  return b;
}

// El guion entero de un capítulo en el estado e: las escenas en orden y, entre ellas, las
// caídas. Cada escena dice si ocurre; sus líneas, si se dicen.
// Una sola escena (o una conversación de la mesa), por el nombre con que está en el guion: para
// probar muchas partidas sin armar el capítulo entero. null si no es de las que van así.
export function unaEscena(datos, capId, e, nombre) {
  const esc = ESCENAS[capId].find(x => x.id === nombre || x.versiones?.includes(nombre));
  if (esc) return escena(datos, capId, e, esc);
  const ch = nombre.startsWith('charla-') && capitulo(datos, capId).charlas?.find(x => `charla-${x.id}` === nombre);
  return ch ? charla(datos, capId, e, ch) : null;
}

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
  if (cap.cosecha) {
    bloques.push(de('intro'));
    for (const id of h.caen) bloques.push(caida(datos, capId, e, id, 'asedio', 'cae'));
    bloques.push(de('temblor'), de('coloso'), de('caida'));
    for (const id of h.adentro) bloques.push(caida(datos, capId, e, id, 'final', 'cae'));
    bloques.push(de('final'));
  } else if (cap.tunel) {
    const cae = (id, momento) => bloques.push(caida(datos, capId, e, id, momento, 'cae'));
    bloques.push(de('intro'));
    for (const id of h.caenTunel) cae(id, 'asedio');
    bloques.push(de('aerosol_tunel'), de('radio'), de('lejos'));
    for (const id of h.caenCarro) cae(id, 'asedio');
    const alLlegar = h.suplente?.desde !== 'sala';        // Vera, al llegar a la sala o en medio de la pelea
    if (alLlegar) bloques.push(de('proyector'));
    bloques.push(de('sala'), de('abierto'), de('furia'), de('puerta'));
    const cuenta = ['vencida', 'tarjeta', 'frenada'].map(de);
    if (h.caenDespues.length) bloques.push(...cuenta);
    for (const id of h.caenSala) if (id !== cap.suplente.quien || h.suplente?.desde !== 'sala') cae(id, 'final');
    if (!alLlegar) {
      bloques.push(de('proyector'));
      if (h.caenSala.includes(cap.suplente.quien)) cae(cap.suplente.quien, 'final');
    }
    bloques.push(de('aerosol'), ...(h.caenDespues.length ? [] : cuenta), de('pared'), de('adentro'), de('limpiar'), de('final'), de('retirada'));
  } else if (cap.descanso) {
    bloques.push(de('intro'));
    for (const id of h.caen) bloques.push(caida(datos, capId, e, id, 'asedio', 'cae'));
    const enElPasillo = h.suplente?.desde === 'asedio' && h.intruso === h.suplente.de;    // cae ahí, y más tarde
    if (!enElPasillo) bloques.push(de('proyector'));
    bloques.push(de('llegada'), de('tarjeta'), de('anulada'));
    bloques.push(...escenas.filter(b => b.id.startsWith('prueba_')));
    bloques.push(...cap.charlas.map(ch => charla(datos, capId, e, ch)));
    if (h.intrusoCae) bloques.push(caida(datos, capId, e, h.intruso, 'asedio', 'cae'));
    if (enElPasillo) bloques.push(de('proyector'));
    if (h.suplenteCae) bloques.push(caida(datos, capId, e, h.suplente.quien, 'asedio', 'cae'));
    bloques.push(de('retirada'), de('tarde'), de('final'));
  } else if (cap.casco) {
    const caen = (ids, momento) => { for (const id of ids) bloques.push(caida(datos, capId, e, id, momento, 'cae')); };
    bloques.push(de('intro'));
    caen(h.caen, 'asedio');
    for (const id of ['mochilas', 'charla1', 'tercera', 'charla2', 'charla3', 'antena']) bloques.push(de(id));
    caen(h.caenFinal, 'final');
    bloques.push(de('final'), de('retirada'));
  } else if (cap.helada) {
    // las cunas de la tropa solo aparecen si alguien dormía; las de los tres, en el orden en que se abren
    const caen = (ids, momento) => { for (const id of ids) bloques.push(caida(datos, capId, e, id, momento, 'cae')); };
    const cuna = id => de(`despierta_${id}`);
    const tarde = id => h.nuevos.includes(id) && e.nuevos[id] === 'luego';
    const alFinal = h.nuevos.filter(tarde).map(cuna);
    const enSuLugar = id => tarde(id) ? [] : [cuna(id)];
    bloques.push(de('intro'));
    caen(h.caen, 'asedio');
    bloques.push(de('encendida'), de('despiertan'), ...enSuLugar('duarte'), ...h.dormidos.map(cuna), de('galeria'), de('fondo'),
      ...enSuLugar('amparo'), de('pasillo'), de('puerta'), ...enSuLugar('lucio'), de('entrada'), de('calefaccion'), de('deposito'), ...alFinal);
    caen(h.caenFinal, 'final');
    bloques.push(de('final'));
  } else if (cap.peso) {
    const caen = (ids, momento) => { for (const id of ids) bloques.push(caida(datos, capId, e, id, momento, 'cae')); };
    bloques.push(de('intro'));
    caen(h.caen, 'asedio');
    for (const id of ['helados', 'primera', 'mordida', 'sello']) bloques.push(de(id));
    for (const id of h.pierde) bloques.push({ ...caida(datos, capId, e, id, 'despertar', 'cae'), cuando: h.como[id] === 'sala' ? 'se va con una sala' : 'se lo lleva la boca' });
    bloques.push(de('perdido'));
    caen(h.caenFinal, 'final');
    bloques.push(de('final'));
  } else if (cap.motin) {
    bloques.push(de('intro'), cruces(datos, capId, e), ...escenas.slice(1));
  } else if (capId === 'nave1') {
    bloques.push(de('intro'));
    for (const id of cap.tripulacion) if (e.seis[id] === 'cae') bloques.push(caida(datos, capId, e, id, 'asedio', 'cae'));
    bloques.push(de('racha'));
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
