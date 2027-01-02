// Generado por tools/guion/datos.mjs a partir de src/data: no se edita a mano.
export const DATOS = {
 "campania": "Cimbel",
 "elenco": {
  "quiroga": {
   "nombre": "Quiroga",
   "cargo": "Capitán",
   "cae": "La orden… sigue en pie. Lleven la carga."
  },
  "ibarra": {
   "nombre": "Ibarra",
   "cargo": "Primer oficial",
   "cae": "Díganle al capitán… que alguien tenía que preguntar.",
   "lealtad": {
    "base": 0,
    "limpio": 0
   }
  },
  "maidana": {
   "nombre": "Maidana",
   "cargo": "Artillero",
   "cae": "Anoten mi nombre… en la lista.",
   "lealtad": {
    "base": 3,
    "frente": 1
   }
  },
  "nico": {
   "nombre": "Nico",
   "cargo": "Grumete",
   "cae": "Que Dante sepa… que no me escondí.",
   "duelo": {
    "who": "dante",
    "queda": -3,
    "cae": "Lo sé, Nico. Lo sé.",
    "reproche": {
     "a": "quiroga",
     "text": "Era un grumete, capitán. Y usted lo puso en la primera línea."
    },
    "nota": "Dante no le perdona al capitán la muerte de su hermano: el capitán ya no cuenta con su lealtad."
   },
   "lealtad": {
    "base": 2,
    "frente": 1
   }
  },
  "noemi": {
   "nombre": "Noemí",
   "cargo": "Médica",
   "cae": "Todavía no… todavía quedan heridos.",
   "lealtad": {
    "base": 1,
    "baja": -1
   }
  },
  "greta": {
   "nombre": "Greta",
   "cargo": "Ingeniera",
   "cae": "El soplete… que no se pierda el soplete.",
   "lealtad": {
    "base": 0
   }
  },
  "clara": {
   "nombre": "Clara",
   "cargo": "Operadora de radio",
   "cae": "Sigo transmitiendo… ¿me copian?",
   "lealtad": {
    "base": 0
   }
  },
  "dante": {
   "nombre": "Dante",
   "cargo": "Infante",
   "cae": "Mi hermano… ¿dónde está mi hermano?",
   "duelo": {
    "who": "nico",
    "queda": -3,
    "cae": "Aquí, Dante. Estoy aquí… Estoy aquí.",
    "capsula": "Dante… No. Ni siquiera llegó a abrir los ojos.",
    "reproche": {
     "a": "quiroga",
     "text": "Usted ordenó despertarlo, capitán. No lo voy a olvidar."
    },
    "nota": "Nico no le perdona al capitán la muerte de su hermano: el capitán ya no cuenta con su lealtad."
   },
   "lealtad": {
    "base": 1,
    "frente": 1
   }
  },
  "robles": {
   "nombre": "Robles",
   "cargo": "Teniente de infantería",
   "cae": "Teniente Robles… sin novedad que reportar.",
   "lealtad": {
    "base": 2,
    "frente": 1
   }
  },
  "amparo": {
   "nombre": "Amparo",
   "cargo": "Técnica de carga",
   "cae": "Yo solo… la encendí. Solo eso.",
   "lealtad": {
    "base": 0
   }
  },
  "vera": {
   "nombre": "Vera",
   "cargo": "Agrónoma",
   "cae": "Las semillas… están en el cajón de abajo.",
   "lealtad": {
    "base": 1
   }
  },
  "duarte": {
   "nombre": "Duarte",
   "cargo": "Contramaestre de bodega",
   "cae": "La paga… que le llegue a mi familia.",
   "lealtad": {
    "base": 1
   }
  },
  "lucio": {
   "nombre": "Lucio",
   "cargo": "Capitán de reemplazo",
   "cae": "El sobre… que no lo abra cualquiera.",
   "lealtad": {
    "base": 0
   }
  }
 },
 "capitulos": [
  {
   "id": "nave1",
   "numero": 1,
   "titulo": "El quinto golpe",
   "lugar": "Sala trasera de la Candelaria",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "nico",
    "noemi",
    "greta"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Puente de mando"
     },
     {
      "text": "Una nave de carga lleva casi un año cruzando el espacio. Seis personas la mantienen en marcha mientras el resto de la tripulación duerme congelada."
     },
     {
      "who": "quiroga",
      "text": "Bitácora del capitán de la Candelaria, registro 128, día 312. Faltan once semanas para llegar a la colonia."
     },
     {
      "who": "quiroga",
      "text": "La bodega sigue sellada y la carga intacta, el oxígeno está estable y nos queda un cuarenta por ciento de energía."
     },
     {
      "who": "quiroga",
      "text": "Tripulación de guardia, informen su estado."
     },
     {
      "who": "ibarra",
      "text": "Ibarra, primer oficial. Adelante no hay nada a la vista, y atrás nos siguen los de siempre."
     },
     {
      "who": "quiroga",
      "text": "Ibarra, en su puesto."
     },
     {
      "who": "greta",
      "text": "Greta, ingeniera. El motor está estable y el casco no tiene daños."
     },
     {
      "who": "quiroga",
      "text": "Greta, en su puesto."
     },
     {
      "who": "noemi",
      "text": "Noemí, médica. No hay ningún herido y los que duermen siguen estables."
     },
     {
      "who": "quiroga",
      "text": "Noemí, en su puesto."
     },
     {
      "who": "maidana",
      "text": "Maidana, artillero. Las armas están listas y bastante aburridas, ojalá sigan así, capitán."
     },
     {
      "who": "quiroga",
      "text": "Maidana, en su puesto."
     },
     {
      "who": "nico",
      "text": "Nico, grumete. Ya terminé de limpiar la sala de relevo, capitán."
     },
     {
      "who": "quiroga",
      "text": "Nico, en su puesto."
     },
     {
      "who": "quiroga",
      "text": "Anotado. Ibarra, ¿cuántos son hoy?"
     },
     {
      "who": "ibarra",
      "text": "Son más que ayer, capitán. Ya golpearon la nave cuatro veces y siempre se terminan soltando, pero tarde o temprano van a dejar de hacerlo."
     },
     {
      "who": "nico",
      "text": "¿Y qué quieren de nosotros?"
     },
     {
      "who": "maidana",
      "text": "Comernos, grumete, ¿qué van a querer?"
     },
     {
      "who": "quiroga",
      "text": "Mientras sigan afuera, no importa. Tenemos una orden que cumplir y el mapa indica once semanas más hasta la colonia, así que seguimos el protocolo."
     },
     {
      "text": "Ibarra parece querer decir algo, pero se ve interrumpido."
     },
     {
      "fx": "golpe"
     },
     {
      "who": "ibarra",
      "text": "…"
     },
     {
      "who": "nico",
      "text": "¿Cinco?"
     },
     {
      "who": "greta",
      "text": "No, este es distinto, no se está soltando. Hay perforaciones en el casco de la sala trasera y están entrando."
     },
     {
      "who": "noemi",
      "text": "Capitán, la sala de relevo está justo al lado, y ahí hay gente durmiendo."
     },
     {
      "who": "nico",
      "text": "Mi hermano está ahí."
     },
     {
      "who": "quiroga",
      "text": "Entonces no pueden pasar de la sala trasera. Tomen sus armas y diríjanse hacia allí."
     },
     {
      "who": "maidana",
      "text": "Por fin algo de trabajo."
     },
     {
      "who": "nico",
      "text": "¿Yo también voy, capitán?"
     },
     {
      "who": "quiroga",
      "text": "Usted también, grumete. Es una orden."
     },
     {
      "text": "Nico toma su espada por primera vez, intentando ocultar sus nervios."
     },
     {
      "fx": "mapa",
      "who": "greta",
      "text": "Hay cuatro aberturas en el casco. Puedo soldarlas, aunque la del fondo me va a llevar un poco más de tiempo."
     },
     {
      "who": "maidana",
      "text": "Y mientras sigan abiertas van a seguir entrando."
     },
     {
      "who": "greta",
      "text": "Entonces movámonos rápido, porque la del fondo es la más grande y puede ceder en cualquier momento."
     },
     {
      "who": "quiroga",
      "text": "Bien, avanzamos juntos y vamos una por una."
     }
    ],
    "racha": [
     {
      "who": "greta",
      "text": "Capitán, la sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas."
     },
     {
      "who": "quiroga",
      "text": "¿Cuánto tiempo tenemos?"
     },
     {
      "who": "greta",
      "text": "Segundos. Las botas magnéticas se van a imantar a los anclajes del piso, pero fuera de ellos la presión nos lleva hacia las aberturas."
     },
     {
      "who": "quiroga",
      "si": [
       "!en_sala_max:2"
      ],
      "text": "Todos a los anclajes, que nadie quede suelto. Quien esté demasiado cerca de una abertura va a salir de la nave."
     },
     {
      "who": "quiroga",
      "si": [
       "en_sala_max:2"
      ],
      "text": "Entonces vamos a los anclajes, y lejos de las aberturas."
     }
    ],
    "rachaSinGreta": [
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "Capitán, la alarma de descompresión."
     },
     {
      "who": "quiroga",
      "si": [
       "!en_sala_max:2"
      ],
      "text": "Todos a los anclajes del piso, que nadie quede suelto. Quien esté demasiado cerca de una abertura va a salir de la nave."
     },
     {
      "who": "quiroga",
      "si": [
       "en_sala_max:2"
      ],
      "text": "Entonces vamos a los anclajes, y lejos de las aberturas."
     }
    ],
    "rachaSinCapitan": [
     {
      "who": "greta",
      "text": "La sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "¿Cuánto tiempo tenemos?"
     },
     {
      "who": "greta",
      "text": "Segundos. Las botas magnéticas se van a imantar a los anclajes del piso, pero fuera de ellos la presión nos lleva hacia las aberturas."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "si": [
       "!en_sala_max:2"
      ],
      "text": "Todos a los anclajes, que nadie quede suelto. Quien esté demasiado cerca de una abertura va a salir de la nave."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "si": [
       "en_sala_max:2"
      ],
      "text": "Entonces vamos a los anclajes, y lejos de las aberturas."
     }
    ],
    "rachaSinLosDos": [
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "Es la alarma de descompresión, la sala está por ceder."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "otro": true,
      "text": "¡Vamos a los anclajes, y lejos de las aberturas!"
     }
    ],
    "rachaSoloQuiroga": [
     {
      "who": "quiroga",
      "text": "No pienso salir de esta nave por un agujero, tengo que llegar a un anclaje."
     }
    ],
    "rachaSoloNico": [
     {
      "who": "nico",
      "text": "Esa alarma… sí, creo que la escuché en los entrenamientos. ¡Tengo que llegar a los anclajes!"
     }
    ],
    "rachaSolo": [
     {
      "who": [
       "greta",
       "ibarra",
       "maidana",
       "noemi"
      ],
      "text": "Es la alarma de descompresión, tengo que llegar a los anclajes ya mismo."
     }
    ],
    "cae-quiroga": [
     {
      "who": "quiroga",
      "text": "Mantengan el orden y los protocolos… la misión sigue en pie."
     }
    ],
    "cae-ibarra": [
     {
      "who": "ibarra",
      "si": [
       "murio:quiroga"
      ],
      "text": "Sabía que esto iba a ir a más… y no insistí."
     },
     {
      "who": "ibarra",
      "text": "Se lo advertí, capitán… sabía que un día no se iban a soltar."
     }
    ],
    "cae-greta": [
     {
      "who": "greta",
      "si": [
       "murio:nico"
      ],
      "text": "No llegué a cerrarlas… Van a tener que evacuar, esta sala ya no tiene esperanza."
     },
     {
      "who": "greta",
      "text": "Creí que iba a tener más tiempo… Denle el soplete a Nico, él va a saber qué hacer."
     }
    ],
    "cae-maidana": [
     {
      "who": "maidana",
      "text": "Ja… Ja… Díganle a Robles que ya no le debo esa botella."
     }
    ],
    "cae-noemi": [
     {
      "who": "noemi",
      "text": "Todavía no… todavía quedan heridos."
     }
    ],
    "cae-nico": [
     {
      "who": "nico",
      "text": "Que Dante sepa… que no me escondí."
     }
    ]
   }
  },
  {
   "id": "nave2",
   "numero": 2,
   "titulo": "Deshielo",
   "lugar": "Sala de relevo",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "nico",
    "noemi",
    "greta"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Pasillo de la sala trasera"
     },
     {
      "text": "Pasillo de la sala trasera, minutos después."
     },
     {
      "who": "noemi",
      "cara": "alegre",
      "si": [
       "!bajas"
      ],
      "text": "Entramos seis y salimos seis. Hoy no pido más."
     },
     {
      "who": [
       "noemi",
       "ibarra",
       "maidana",
       "greta",
       "nico",
       "quiroga"
      ],
      "si": [
       "bajas",
       "!solo"
      ],
      "text": "Entramos seis. {salieron}. {caidos} {quedaron} ahí adentro."
     },
     {
      "si": [
       "solo"
      ],
      "text": "En el pasillo hay una sola persona. Se sienta contra la pared y enciende la bitácora, porque no queda nadie más a quien contárselo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "solo"
      ],
      "text": "Entramos seis. {salieron}. {caidos} {quedaron} ahí adentro."
     },
     {
      "who": "maidana",
      "si": [
       "una_baja"
      ],
      "text": "Otro nombre para la lista. Que haya servido de algo."
     },
     {
      "who": "maidana",
      "si": [
       "varias_bajas"
      ],
      "text": "Más nombres para la lista. Que hayan servido de algo."
     },
     {
      "who": "greta",
      "si": [
       "!perdida"
      ],
      "text": "El casco está cerrado. Las soldaduras son feas, pero aguantan."
     },
     {
      "who": "nico",
      "si": [
       "!perdida",
       "sin:greta",
       "relevo"
      ],
      "text": "El casco está cerrado, creo. Hice lo que le vi hacer a Greta."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "quiroga"
      ],
      "si": [
       "!perdida",
       "sin:greta",
       "sin:nico"
      ],
      "text": "El casco está cerrado. La sala aguanta."
     },
     {
      "who": "maidana",
      "si": [
       "!perdida",
       "!bajas"
      ],
      "text": "Aguantan porque nadie soltó su puesto. Que quede anotado."
     },
     {
      "who": "greta",
      "si": [
       "perdida"
      ],
      "text": "La sala está perdida. Sellé la puerta por fuera: lo que quedó adentro, adentro se queda."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "nico",
       "quiroga"
      ],
      "si": [
       "perdida",
       "sin:greta"
      ],
      "text": "La sala está perdida. La puerta quedó sellada por fuera: lo que quedó adentro, adentro se queda."
     },
     {
      "who": "maidana",
      "si": [
       "perdida"
      ],
      "text": "Es la primera sala que cedemos."
     },
     {
      "who": "nico",
      "si": [
       "con:quiroga"
      ],
      "text": "Capitán… ¿seguimos igual? ¿Hasta la colonia?"
     },
     {
      "who": "noemi",
      "si": [
       "con:quiroga",
       "sin:nico"
      ],
      "text": "Capitán, ¿seguimos igual, hasta la colonia? Necesito saber cuánto tiene que durar esta gente."
     },
     {
      "who": [
       "ibarra",
       "greta",
       "maidana"
      ],
      "si": [
       "con:quiroga",
       "sin:nico",
       "sin:noemi"
      ],
      "text": "¿Seguimos, capitán?"
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Faltan once semanas. La orden no cambió: la carga llega a destino."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Faltan once semanas. La orden no cambió: la carga llega a destino. Que conste. No queda nadie que me lo discuta."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Once semanas con eso pegado a la popa. Pidamos ayuda, capitán. Alguien tiene que estar escuchando."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra"
      ],
      "text": "La radio de largo alcance no responde desde antes del abordaje. Estamos solos, y solos vamos a llegar."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "perdida"
      ],
      "text": "Solos, y con una sala menos."
     },
     {
      "si": [
       "con:quiroga",
       "sin:ibarra",
       "!solo"
      ],
      "text": "Nadie le contesta."
     },
     {
      "who": [
       "nico",
       "greta",
       "noemi",
       "maidana",
       "ibarra"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "¿Y ahora? ¿Seguimos igual, hasta la colonia?"
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "Faltan once semanas, según la bitácora del capitán. Probé la radio de largo alcance: no responde nadie."
     },
     {
      "who": "maidana",
      "si": [
       "sin:quiroga"
      ],
      "text": "El capitán murió por esa orden. La orden sigue."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "De la orden hablaremos después. Primero, los que quedan vivos."
     },
     {
      "who": "greta",
      "text": "Once semanas, con este casco. Voy a tener que hacer cuentas."
     },
     {
      "who": "ibarra",
      "si": [
       "con:greta"
      ],
      "text": "Hágalas. Me gustaría verlas."
     },
     {
      "text": "Suena la alarma de los conductos.",
      "sound": "alarma"
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!perdida"
      ],
      "text": "Movimiento en los conductos. Los que escaparon no se quedaron en la sala trasera: van hacia la sala de relevo."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "perdida"
      ],
      "text": "Movimiento en los conductos. Lo que dejamos en la sala trasera no se quedó ahí: va hacia la sala de relevo."
     },
     {
      "who": [
       "noemi",
       "nico",
       "greta",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "text": "Ahí duermen tres personas."
     },
     {
      "who": "quiroga",
      "si": [
       "adrenalina",
       "!solo"
      ],
      "text": "Sin médica a bordo, autorizo la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "adrenalina",
       "sin:quiroga",
       "!solo"
      ],
      "text": "Sin médica a bordo, queda autorizada la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "adrenalina",
       "solo"
      ],
      "text": "Sin médica a bordo, queda autorizada la adrenalina del botiquín de combate. Me toca una dosis: para mí, o para sostener una cápsula. No hay más."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "varias_bajas",
       "!solo"
      ],
      "text": "La situación es desesperada. El protocolo despierta de a dos, pero no contaba con que quedáramos tan pocos. Quizás haya que saltárselo."
     },
     {
      "who": [
       "greta",
       "noemi",
       "nico",
       "ibarra",
       "maidana",
       "quiroga"
      ],
      "si": [
       "varias_bajas",
       "!solo"
      ],
      "text": "La tarima tiene un tercer muelle. Tres cápsulas son tres pares de manos más… y tres cosas que cuidar a la vez."
     },
     {
      "who": [
       "maidana",
       "quiroga",
       "noemi",
       "nico",
       "greta",
       "ibarra"
      ],
      "si": [
       "varias_bajas",
       "!solo"
      ],
      "text": "O una sola. Somos pocos para cuidar dos puntos, y una sola cápsula entibia menos la sala: vendrían menos. Mejor asegurar una que perder las dos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "solo"
      ],
      "text": "El protocolo despierta de a dos. No contaba con que hubiera una sola persona para cuidarlos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "solo"
      ],
      "text": "La tarima tiene un tercer muelle: tres cápsulas serían tres pares de manos más, y tres cosas que cuidar a la vez. Una sola entibia menos la sala, y vendrían menos."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "murio:noemi"
      ],
      "text": "Sin Noemí no queda nadie que sepa coser. Y en la sala de relevo no duerme ningún médico."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "ibarra"
      ],
      "si": [
       "murio:noemi"
      ],
      "text": "Dejó el botiquín en este pasillo, con el cuaderno adentro. Ella durmió a los que están en el hielo, y los anotaba uno por uno. Algo tiene que decir."
     },
     {
      "si": [
       "murio:noemi",
       "!solo"
      ],
      "text": "Abren el cuaderno de Noemí. La letra es chica y pareja, un renglón por persona."
     },
     {
      "si": [
       "murio:noemi",
       "solo",
       "sin:quiroga"
      ],
      "text": "El cuaderno de Noemí. La letra es chica y pareja, un renglón por persona."
     },
     {
      "who": [
       "nico",
       "greta",
       "maidana",
       "ibarra"
      ],
      "si": [
       "murio:noemi"
      ],
      "text": "Aquí hay una. «Amparo. Técnica de carga. Curso de primeros auxilios. Duerme en la cubierta de carga»."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "murio:noemi",
       "con:quiroga"
      ],
      "text": "No la conozco. En el cuaderno de Noemí hay una persona más que en la lista de a bordo, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "murio:noemi",
       "!solo"
      ],
      "text": "No figura porque la saqué yo. Duerme abajo, con la carga. No hace falta que baje nadie: el riel sube la cápsula que se le pida."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "murio:noemi",
       "con:quiroga"
      ],
      "text": "¿Hay alguien más fuera de la lista?"
     },
     {
      "who": "quiroga",
      "si": [
       "murio:noemi",
       "!solo"
      ],
      "text": "No."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "murio:noemi",
       "con:quiroga"
      ],
      "text": "Duarte, el contramaestre, también duerme abajo. ¿Lo subimos a él?"
     },
     {
      "who": "quiroga",
      "si": [
       "murio:noemi",
       "!solo"
      ],
      "text": "Duarte se queda con la carga."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "murio:noemi",
       "sin:quiroga"
      ],
      "text": "No la conozco, y en la lista de a bordo no está. Alguien la borró. El único que podía explicarlo murió en la sala trasera."
     },
     {
      "who": [
       "greta",
       "maidana",
       "nico",
       "ibarra"
      ],
      "si": [
       "murio:noemi",
       "sin:quiroga"
      ],
      "text": "Da lo mismo. Hizo el curso. Y no hace falta que baje nadie: el riel sube la cápsula que se le pida."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "murio:noemi",
       "sin:quiroga"
      ],
      "text": "Abajo también duerme Duarte, el contramaestre. Pero Duarte no cura a nadie, y los muelles son tres."
     },
     {
      "who": "quiroga",
      "si": [
       "murio:noemi",
       "solo"
      ],
      "text": "Sin Noemí no queda quien cure. En la sala de relevo no duerme ningún médico, pero abajo, con la carga, hay alguien que hizo el curso de primeros auxilios. Amparo. No está en la lista porque la saqué yo. El riel puede subir su cápsula."
     },
     {
      "who": "quiroga",
      "si": [
       "murio:noemi",
       "solo"
      ],
      "text": "Abajo también duerme Duarte. Duarte se queda con la carga."
     },
     {
      "si": [
       "varias_bajas",
       "!murio:noemi"
      ],
      "elige": "capsulas",
      "titulo": "¿Cuántas cápsulas se despiertan?",
      "nota": "Cada cápsula en la tarima hay que cuidarla hasta que termine el deshielo: si se rompe, quien duerme adentro muere. Quien se queda en su cuna fría no corre peligro.",
      "opciones": [
       {
        "v": 1,
        "name": "Una sola: Clara",
        "text": "La operadora de radio, que puede cubrir. Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. Dante y Robles siguen dormidos en sus cunas y despertarán más adelante."
       },
       {
        "v": 2,
        "name": "Dos: el protocolo",
        "text": "Clara y Dante. Dos cápsulas que cuidar, una a cada lado de la consola. Robles sigue dormido en su cuna y despertará más adelante.",
        "marca": true
       },
       {
        "v": 3,
        "name": "Tres: saltarse el protocolo",
        "text": "Clara, Dante y Robles, el teniente. Tres pares de manos al final, y tres cápsulas que cuidar a la vez."
       }
      ]
     },
     {
      "si": [
       "varias_bajas",
       "murio:noemi"
      ],
      "elige": "capsulas",
      "titulo": "¿Cuántas cápsulas se despiertan?",
      "nota": "Cada cápsula en la tarima hay que cuidarla hasta que termine el deshielo: si se rompe, quien duerme adentro muere. Quien se queda en su cuna fría no corre peligro.",
      "opciones": [
       {
        "v": 1,
        "name": "Una sola: Clara",
        "text": "La operadora de radio, que puede cubrir. Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. No se sube a Amparo, y la tripulación sigue sin nadie que cure. Dante y Robles despertarán más adelante."
       },
       {
        "v": 2,
        "name": "Dos: el protocolo",
        "text": "Clara y Amparo, que se hace cargo del botiquín de Noemí. Dos cápsulas que cuidar, una a cada lado de la consola. Dante y Robles siguen dormidos en sus cunas y despertarán más adelante.",
        "marca": true
       },
       {
        "v": 3,
        "name": "Tres: saltarse el protocolo",
        "text": "Clara, Amparo y Dante, el infante. Tres pares de manos al final, y tres cápsulas que cuidar a la vez."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=1"
      ],
      "text": "Una sola: la operadora de radio. Los demás siguen en sus cunas."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:capsulas=1",
       "sin:quiroga"
      ],
      "text": "Una sola, entonces: la operadora de radio."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=2",
       "!murio:noemi"
      ],
      "text": "El protocolo se cumple. Dos cápsulas: la operadora de radio y el infante. El teniente espera."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:capsulas=2",
       "!murio:noemi",
       "sin:quiroga"
      ],
      "text": "Dos, como manda el protocolo: la operadora de radio y el infante."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=3",
       "!murio:noemi"
      ],
      "text": "Tres. Que traigan también la cápsula del teniente."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:capsulas=3",
       "!murio:noemi",
       "sin:quiroga"
      ],
      "text": "Tres, entonces. La operadora de radio, el infante y el teniente."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=2",
       "murio:noemi"
      ],
      "text": "Dos cápsulas: la operadora de radio y la técnica de carga. El infante y el teniente esperan."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:capsulas=2",
       "murio:noemi",
       "sin:quiroga"
      ],
      "text": "Dos, como manda el protocolo: la operadora de radio y la técnica de carga."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=3",
       "murio:noemi"
      ],
      "text": "Tres. Que traigan también la cápsula del infante."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:capsulas=3",
       "murio:noemi",
       "sin:quiroga"
      ],
      "text": "Tres, entonces. La operadora de radio, la técnica de carga y el infante."
     },
     {
      "who": "nico",
      "si": [
       "!trae:dante",
       "!solo"
      ],
      "text": "¿Mi hermano se queda dormido? …Mejor. Ahí adentro no lo tocan."
     },
     {
      "who": "nico",
      "si": [
       "!trae:dante",
       "solo"
      ],
      "text": "Mi hermano se queda dormido. Mejor. Ahí adentro no lo tocan."
     },
     {
      "who": "noemi",
      "si": [
       "solo"
      ],
      "text": "Puedo cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad… pero a medias. Lo que el frío no devuelve a tiempo no lo devuelve nunca."
     },
     {
      "who": "noemi",
      "si": [
       "!solo"
      ],
      "text": "Una cosa más, antes de entrar. Puedo cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad… pero a medias. Lo que el frío no devuelve a tiempo no lo devuelve nunca."
     },
     {
      "who": [
       "greta",
       "ibarra",
       "maidana",
       "nico",
       "quiroga"
      ],
      "si": [
       "sin:noemi"
      ],
      "text": "Sin médica, nadie puede sostener una cápsula que se rompe. La consola permite cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad, pero mucho más débiles. Y eso no se recupera."
     },
     {
      "elige": "deshielo",
      "titulo": "¿Cuánto dura el deshielo?",
      "nota": "Mientras dura, el enjambre va derecho a las cápsulas.",
      "opciones": [
       {
        "v": "normal",
        "name": "Ciclo completo: 8 turnos",
        "text": "Quien despierta, despierta entero. Hay que aguantar ocho turnos: el enjambre tiene tiempo de romper una cápsula.",
        "marca": true
       },
       {
        "v": "corto",
        "name": "Ciclo cortado: 5 turnos",
        "text": "Hay que aguantar solo cinco turnos. Quien despierta pierde una cuarta parte de su vida, fuerza, precisión, velocidad y defensa, para toda la campaña."
       }
      ]
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:deshielo=normal"
      ],
      "text": "El ciclo completo. Si despiertan, que despierten enteros."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dec:deshielo=corto"
      ],
      "text": "Que se corte el ciclo. Los necesito despiertos, no perfectos."
     },
     {
      "who": "noemi",
      "si": [
       "dec:deshielo=corto",
       "!solo"
      ],
      "text": "Queda anotado que lo advertí."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "!solo"
      ],
      "text": "Entonces ya se habló bastante. En marcha."
     },
     {
      "si": [
       "solo"
      ],
      "text": "Apaga la bitácora y se pone de pie."
     },
     {
      "fx": "mapa",
      "si": [
       "!solo"
      ],
      "text": "Sala de relevo. Las luces están encendidas y las cunas, frías. La tripulación sube a la tarima de deshielo."
     },
     {
      "fx": "mapa",
      "si": [
       "solo"
      ],
      "text": "Sala de relevo. Las luces están encendidas y las cunas, frías. Una sola persona sube a la tarima de deshielo."
     },
     {
      "who": "quiroga",
      "si": [
       "con:greta"
      ],
      "text": "Greta, inicie el relevo. {capsulas}."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:greta",
       "!solo"
      ],
      "text": "Inicien el relevo. {capsulas}."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Hay que iniciar el relevo. {capsulas}."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "maidana",
       "ibarra"
      ],
      "at": "capsula1",
      "si": [
       "!solo"
      ],
      "text": "Iniciado. {minutos} minutos de deshielo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "at": "capsula1",
      "si": [
       "solo"
      ],
      "text": "{capsulas}. {minutos} minutos de deshielo. Después voy a tener con quién hablar."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "La operadora de radio. Tal vez ella sí consiga que alguien nos escuche."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!varias_bajas",
       "!murio:noemi"
      ],
      "text": "A la operadora la elige el protocolo, no yo. Se despierta de a dos: quien cubre y quien pelea."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!varias_bajas",
       "murio:noemi"
      ],
      "text": "A la operadora la elige el protocolo, no yo. Se despierta de a dos: quien cubre y, hoy, quien cura."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!varias_bajas"
      ],
      "text": "¿Solo dos? En esta sala duermen tres personas, y nos faltan manos. El teniente sabe mandar tropa."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!varias_bajas"
      ],
      "text": "En esta nave ya hay quien manda. El teniente espera."
     },
     {
      "who": "noemi",
      "at": "capsula1",
      "text": "Puedo sostener una cápsula dañada. Pero si se rompe en pleno deshielo, quien duerme adentro no sobrevive."
     },
     {
      "fx": "apagon",
      "sound": "apagon",
      "text": "Se apagan las luces de la sala. En los mamparos, algo roe los cables."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "text": "Cortaron la línea de la sala. Solo queda la luz de la tarima: van a venir a ella como a una lámpara."
     },
     {
      "who": [
       "maidana",
       "ibarra",
       "noemi",
       "nico",
       "greta",
       "quiroga"
      ],
      "text": "Y lejos de la tarima no se ve a qué se le apunta."
     },
     {
      "who": "quiroga",
      "si": [
       "!desprestigio",
       "con:ibarra"
      ],
      "text": "Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: Ibarra, proa. Yo tomo popa. Nadie se aleja de la luz sin avisar."
     },
     {
      "who": "ibarra",
      "si": [
       "!desprestigio",
       "con:quiroga"
      ],
      "text": "A la orden."
     },
     {
      "who": "ibarra",
      "si": [
       "desprestigio",
       "con:quiroga"
      ],
      "text": "Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: yo tomo proa. Capitán, popa es suya."
     },
     {
      "who": "quiroga",
      "si": [
       "desprestigio",
       "con:ibarra"
      ],
      "text": "…A sus puestos."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:ibarra",
       "!solo"
      ],
      "text": "Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa. A sus puestos."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "solo"
      ],
      "text": "Vienen por las dos puntas, y no puedo estar en las dos. Entonces me quedo en la luz. No se rompe ninguna cápsula."
     }
    ],
    "registro": [
     {
      "who": "greta",
      "at": "registro",
      "text": "El registro del piso, al fondo de proa, está vibrando. Algo grande empuja desde abajo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "¿Aguanta?"
     },
     {
      "who": "greta",
      "text": "Cuatro minutos, no más. Puedo soldarlo, pero lleva dos cordones y queda lejos de la luz."
     }
    ],
    "ruido": [
     {
      "who": [
       "nico",
       "noemi",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo"
      ],
      "text": "¿Oyeron eso? Un golpe sordo. Vino de abajo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "si": [
       "solo"
      ],
      "text": "Un golpe sordo. Vino de abajo."
     }
    ],
    "despertar": [
     {
      "text": "Termina el ciclo. La tarima suelta su reserva y la sala vuelve a tener luz."
     },
     {
      "who": "robles",
      "text": "Teniente Robles. ¿Quién está al mando?"
     },
     {
      "who": "quiroga",
      "si": [
       "con:robles"
      ],
      "text": "Capitán Quiroga. Hay enjambre a bordo, teniente. A su puesto."
     },
     {
      "who": "ibarra",
      "si": [
       "con:robles",
       "sin:quiroga"
      ],
      "text": "Ibarra, primer oficial. El capitán cayó. Hay enjambre a bordo, teniente."
     },
     {
      "who": [
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "con:robles",
       "sin:quiroga",
       "sin:ibarra"
      ],
      "text": "Nadie que usted conozca, teniente. Hay enjambre a bordo."
     },
     {
      "who": "robles",
      "text": "A la orden."
     },
     {
      "who": "dante",
      "text": "¿Dónde está Nico?"
     },
     {
      "who": "nico",
      "si": [
       "con:dante"
      ],
      "text": "Aquí, Dante. Estoy entero."
     },
     {
      "si": [
       "con:dante",
       "sin:nico"
      ],
      "text": "Nadie le contesta."
     },
     {
      "who": "clara",
      "text": "Clara, operadora de radio. Me dormí con el transmisor encendido. ¿Quién me relevó?"
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "nico"
      ],
      "si": [
       "con:clara",
       "!queda_uno"
      ],
      "text": "Nadie. Hay enjambre a bordo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "con:clara",
       "queda_uno"
      ],
      "text": "Nadie. Hay enjambre a bordo. De los seis que estábamos de guardia quedo yo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "greta",
       "maidana",
       "nico"
      ],
      "si": [
       "con:clara",
       "sin:noemi",
       "sin:amparo"
      ],
      "text": "Y ya no hay médica a bordo. Va a hacer falta quien cubra."
     },
     {
      "who": "clara",
      "text": "Entonces cubro. Llevo el proyector de campo: una burbuja, y a quien esté adentro no le entra un golpe. Y el aerosol con que se marcó la carga… No sé por qué, pero el enjambre lo sigue."
     },
     {
      "who": "amparo",
      "text": "¿Ya está? ¿Llegamos? Hola. Amparo. ¿Sigue encendida? No la apaguen. ¿O había que apagarla? Perdón, hablo mucho cuando estoy nerviosa."
     },
     {
      "who": [
       "maidana",
       "nico",
       "greta",
       "clara",
       "ibarra",
       "dante"
      ],
      "si": [
       "con:amparo"
      ],
      "text": "¿Encendida qué?"
     },
     {
      "who": "quiroga",
      "si": [
       "con:amparo"
      ],
      "text": "La refrigeración de la carga. Sigue encendida."
     },
     {
      "who": "amparo",
      "si": [
       "con:quiroga"
      ],
      "text": "¿La refrige…? Ah. Sí. Eso. La refrigeración."
     },
     {
      "si": [
       "con:amparo",
       "con:quiroga"
      ],
      "text": "El capitán le sostiene la mirada. Ella baja la suya."
     },
     {
      "who": "amparo",
      "si": [
       "sin:quiroga"
      ],
      "text": "Una máquina, en la bodega. Me dijeron que la dejara encendida. ¿No se lo contó el capitán?"
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "con:amparo",
       "sin:quiroga"
      ],
      "text": "El capitán murió. Y no, no nos contó nada."
     },
     {
      "who": "quiroga",
      "si": [
       "con:amparo"
      ],
      "text": "Este es el botiquín de Noemí, la médica. Desde hoy lo lleva usted."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "con:amparo",
       "sin:quiroga"
      ],
      "text": "Este es el botiquín de Noemí, nuestra médica. Alguien tiene que llevarlo, y usted hizo el curso."
     },
     {
      "who": "amparo",
      "text": "Yo hice un curso de primeros auxilios. Un fin de semana. El segundo día falté."
     },
     {
      "who": [
       "maidana",
       "nico",
       "greta",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "con:amparo"
      ],
      "text": "Entonces empiece por lo que dieron el primero."
     },
     {
      "who": [
       "robles",
       "dante",
       "clara",
       "amparo"
      ],
      "si": [
       "debiles"
      ],
      "text": "Me pesan los brazos. ¿Cuánto duró el ciclo?"
     },
     {
      "who": "noemi",
      "si": [
       "debiles"
      ],
      "text": "Menos de lo que debía. Lo que le falta ya no vuelve."
     },
     {
      "who": [
       "greta",
       "ibarra",
       "maidana",
       "nico",
       "quiroga"
      ],
      "si": [
       "debiles",
       "sin:noemi"
      ],
      "text": "Menos de lo que debía. No había otra manera."
     }
    ],
    "capsulas": [
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "ibarra",
       "nico",
       "quiroga"
      ],
      "si": [
       "capsulas:1"
      ],
      "text": "La cápsula está rota. La operadora de radio no sobrevivió al corte del ciclo."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "ibarra",
       "nico",
       "quiroga"
      ],
      "si": [
       "capsulas:2"
      ],
      "text": "Las dos cápsulas están rotas. Ninguno de los dos sobrevivió al corte del ciclo."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "ibarra",
       "nico",
       "quiroga"
      ],
      "si": [
       "capsulas:3"
      ],
      "text": "Las tres cápsulas están rotas. Ninguno de los tres sobrevivió al corte del ciclo."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Fuera todos. Sellen la puerta por fuera."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Fuera todos. Hay que sellar la puerta por fuera."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "solo"
      ],
      "text": "Una sola persona no puede con todos. Salgo, y sello la puerta por fuera."
     },
     {
      "who": [
       "noemi",
       "greta",
       "ibarra",
       "maidana",
       "nico",
       "quiroga"
      ],
      "si": [
       "dormidos"
      ],
      "text": "En las cunas frías todavía hay {frios}. Al enjambre no le interesan: mientras sigan frías, aguantan."
     },
     {
      "who": "quiroga",
      "si": [
       "dormidos",
       "!solo"
      ],
      "text": "Entonces vamos a volver. Hoy no."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "noemi",
       "greta",
       "nico"
      ],
      "si": [
       "dormidos",
       "solo"
      ],
      "text": "Voy a volver. Hoy no."
     },
     {
      "who": [
       "ibarra",
       "maidana"
      ],
      "si": [
       "con:quiroga",
       "dormidos"
      ],
      "text": "Es otra sala que cedemos, capitán. Y esta vez con gente adentro."
     },
     {
      "who": [
       "ibarra",
       "maidana"
      ],
      "si": [
       "con:quiroga",
       "!dormidos"
      ],
      "text": "Es otra sala que cedemos, capitán. Y esta vez perdimos también a los que dormían en ella."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Sala de relevo"
     },
     {
      "text": "La sala de relevo quedó en silencio. La tarima todavía gotea."
     },
     {
      "who": "greta",
      "text": "Las cápsulas ya están frías: no queda calor que los atraiga. ¿Por qué siguen rascando el piso?"
     },
     {
      "who": [
       "robles",
       "dante",
       "clara",
       "nico",
       "noemi"
      ],
      "si": [
       "con:greta"
      ],
      "text": "¿Qué hay debajo de esta sala?"
     },
     {
      "who": "quiroga",
      "si": [
       "con:greta"
      ],
      "text": "La bodega. Carga para la colonia."
     },
     {
      "who": [
       "maidana",
       "ibarra"
      ],
      "si": [
       "con:greta",
       "sin:quiroga"
      ],
      "text": "La bodega. Carga para la colonia: eso decía el capitán."
     },
     {
      "who": "greta",
      "si": [
       "sin:quiroga",
       "sin:maidana",
       "sin:ibarra"
      ],
      "text": "La bodega. Y el único que sabía qué hay ahí está muerto."
     },
     {
      "who": "clara",
      "si": [
       "senuelo"
      ],
      "text": "Rocié a uno de los nuestros con el aerosol de la carga y se le fueron todos encima. ¿Con qué marcaron esa bodega?"
     },
     {
      "who": "quiroga",
      "si": [
       "senuelo",
       "con:clara"
      ],
      "text": "Con lo que indica el manifiesto. Nada más."
     },
     {
      "who": "clara",
      "text": "La radio de largo alcance. Quiero verla."
     },
     {
      "who": [
       "ibarra",
       "greta",
       "maidana",
       "noemi",
       "nico"
      ],
      "si": [
       "con:clara",
       "sin:quiroga"
      ],
      "text": "No responde desde antes del abordaje. Nadie sabe por qué."
     },
     {
      "who": "clara",
      "si": [
       "sin:quiroga"
      ],
      "text": "Las radios no dejan de responder solas."
     },
     {
      "who": "quiroga",
      "si": [
       "con:clara"
      ],
      "text": "No responde desde antes del abordaje."
     },
     {
      "who": "clara",
      "si": [
       "con:quiroga"
      ],
      "text": "Las radios no dejan de responder solas, capitán."
     },
     {
      "who": "dante",
      "si": [
       "sin:nico"
      ],
      "text": "Mi hermano entró a pelear con una espada y una orden. Quiero saber quién dio la orden."
     },
     {
      "who": "quiroga",
      "si": [
       "con:dante",
       "sin:nico"
      ],
      "text": "Yo."
     },
     {
      "who": "ibarra",
      "si": [
       "con:dante",
       "sin:nico",
       "sin:quiroga"
      ],
      "text": "El capitán. Y el capitán ya no está para responderle."
     },
     {
      "who": "nico",
      "si": [
       "murio:dante"
      ],
      "text": "Mi hermano se embarcó para no dejarme solo. Y murió en esta sala, por una orden."
     },
     {
      "who": "quiroga",
      "si": [
       "con:nico",
       "murio:dante"
      ],
      "text": "La orden fue mía."
     },
     {
      "who": [
       "robles",
       "dante",
       "maidana",
       "amparo",
       "noemi",
       "ibarra",
       "nico",
       "quiroga"
      ],
      "si": [
       "sin:greta",
       "sin:clara"
      ],
      "text": "Se fueron. Por hoy."
     }
    ]
   },
   "capsulas": [
    {
     "id": "capsula1",
     "quien": "clara",
     "rol": "la operadora de radio",
     "numero": 1
    },
    {
     "id": "capsula2",
     "quien": "dante",
     "rol": "el infante",
     "numero": 2
    },
    {
     "id": "capsula3",
     "quien": "robles",
     "rol": "el teniente",
     "numero": 3
    }
   ],
   "capsulasSin": {
    "noemi": [
     {
      "id": "capsula1",
      "quien": "clara",
      "rol": "la operadora de radio",
      "numero": 1
     },
     {
      "id": "capsula2",
      "quien": "amparo",
      "rol": "la técnica de carga",
      "numero": 2
     },
     {
      "id": "capsula3",
      "quien": "dante",
      "rol": "el infante",
      "numero": 3
     }
    ]
   },
   "relevo": {
    "amparo": "noemi"
   },
   "protocolo": 2,
   "calor": {
    "capsulas": 1,
    "mas": 1,
    "cls": [
     "roedor"
    ]
   },
   "dormidos": 3,
   "deshielo": {
    "normal": 8,
    "corto": 5,
    "merma": 25
   },
   "registro": {
    "avisa": 2,
    "revienta": 5,
    "percibe": "greta"
   }
  },
  {
   "id": "cosecha",
   "numero": 3,
   "titulo": "La última cosecha",
   "lugar": "Sala de agricultura",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "noemi",
    "greta",
    "nico"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Puente de mando"
     },
     {
      "text": "Puente de mando. Dos días después."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Capitán, repasé el registro de alarmas. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, nueve."
     },
     {
      "who": [
       "greta",
       "noemi",
       "robles",
       "clara",
       "maidana",
       "dante",
       "nico"
      ],
      "si": [
       "con:quiroga",
       "sin:ibarra"
      ],
      "text": "Capitán, alguien tenía que llevar la cuenta de las alarmas, y la llevé yo. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, nueve."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Sé contar."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Entonces habrá visto que cada vez son más seguidas. Un enjambre persigue, se cansa y busca otra cosa. Este no se cansa. Se apura."
     },
     {
      "who": [
       "greta",
       "noemi",
       "robles",
       "clara",
       "maidana",
       "dante",
       "nico"
      ],
      "si": [
       "con:quiroga",
       "sin:ibarra"
      ],
      "text": "Cada vez son más seguidas. Un enjambre persigue, se cansa y busca otra cosa. Este no se cansa. Se apura."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Anótelo en la bitácora."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Ya está anotado. Le estoy preguntando por qué."
     },
     {
      "si": [
       "con:quiroga",
       "!solo"
      ],
      "text": "El capitán mira la pantalla apagada de la radio. No contesta."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, nueve. Cada vez son más seguidas."
     },
     {
      "si": [
       "con:quiroga",
       "solo"
      ],
      "text": "Al margen anota una palabra, la misma que escribió las otras veces. «Previsto»."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "Repasé la bitácora del capitán. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, van nueve. Y cada vez más seguidas."
     },
     {
      "who": [
       "nico",
       "dante",
       "clara",
       "greta",
       "amparo",
       "noemi",
       "robles",
       "maidana",
       "ibarra"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "¿Dice por qué?"
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "Al margen de cada una de esas cuatro, el capitán escribió la misma palabra. «Previsto»."
     },
     {
      "who": "greta",
      "si": [
       "con:ibarra"
      ],
      "text": "Y yo terminé las cuentas que le prometí, Ibarra. A este ritmo, el casco aguanta cuatro semanas. Y faltan once."
     },
     {
      "who": "greta",
      "si": [
       "sin:ibarra"
      ],
      "text": "Terminé las cuentas. A este ritmo, el casco aguanta cuatro semanas. Y faltan once."
     },
     {
      "text": "Tres tonos largos. Es una de las alarmas principales, y nadie a bordo la había oído nunca.",
      "sound": "alarma"
     },
     {
      "who": "vera",
      "text": "Puente, habla Vera, de agricultura. Tengo plaga en los cultivos. Y esta camina."
     },
     {
      "who": "nico",
      "text": "¿Vera está despierta? Creí que dormía con los demás."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "con:nico"
      ],
      "text": "Nunca durmió. Alguien tiene que cuidar lo que comemos. Desde el abordaje no sale de esa sala: cerró la compuerta por dentro y se quedó con sus plantas."
     },
     {
      "who": [
       "clara",
       "dante",
       "robles",
       "amparo"
      ],
      "si": [
       "sin:nico"
      ],
      "text": "¿Quién es Vera?"
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:nico",
       "!solo"
      ],
      "text": "La agrónoma. Desde el abordaje no sale de esa sala: cerró la compuerta por dentro y se quedó con sus plantas."
     },
     {
      "who": "vera",
      "si": [
       "sin:noemi",
       "sin:greta",
       "sin:maidana",
       "sin:ibarra",
       "sin:quiroga"
      ],
      "text": "La agrónoma. Nunca dormí: alguien tiene que cuidar lo que se come en esta nave. Desde el abordaje no salgo de mi sala. Cerré la compuerta por dentro y me quedé con mis plantas."
     },
     {
      "who": "maidana",
      "text": "¿Una alarma principal por unas lechugas?"
     },
     {
      "who": "vera",
      "si": [
       "con:maidana"
      ],
      "text": "Por lo que usted come, artillero. Y por la mitad de lo que respira."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Agricultura es prioridad. Vamos todos."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Sin esa sala no llega nadie. Vamos todos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "solo"
      ],
      "text": "Sin esa sala no se llega a ninguna parte. Voy hacia allí, Vera. Soy el único refuerzo que hay."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "No terminamos de hablar, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra"
      ],
      "text": "No. No terminamos."
     },
     {
      "fx": "mapa",
      "at": "arbol",
      "text": "Sala de agricultura. Aquí siempre es mediodía. En el centro crece un árbol más viejo que la nave."
     },
     {
      "who": [
       "dante",
       "nico",
       "clara",
       "robles",
       "noemi"
      ],
      "at": "arbol",
      "text": "Es enorme."
     },
     {
      "who": "vera",
      "at": "arbol",
      "text": "Lo plantaron primero. Después armaron la nave alrededor."
     },
     {
      "who": "vera",
      "at": "maiz",
      "text": "El maíz y los frijoles ya no se salvan: de ahí nacen. Los más chicos buscan el cantero sano que tengan más cerca, se meten y muerden. Si nadie los saca, al turno siguiente ese cantero también está infestado."
     },
     {
      "who": "vera",
      "at": "trigo",
      "text": "Con cada cantero hay que elegir. Defenderlo: con alguien parado adentro, la plaga no prende. Cosecharlo: da comida, pero queda vacío. Y si ya está infestado, quemarlo."
     },
     {
      "who": "greta",
      "text": "Quemar es lo mío."
     },
     {
      "who": "vera",
      "at": "maiz",
      "text": "Hoy es lo de todos. Tomen una bengala cada uno y enciéndanlo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.",
      "si": [
       "con:greta",
       "!solo"
      ]
     },
     {
      "who": "vera",
      "at": "maiz",
      "text": "Tomen una bengala cada uno y enciéndanlo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.",
      "si": [
       "sin:greta",
       "!solo"
      ]
     },
     {
      "who": "vera",
      "at": "maiz",
      "text": "Tome una bengala y enciéndalo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.",
      "si": [
       "solo"
      ]
     },
     {
      "who": "vera",
      "at": "calabazas",
      "text": "Lo que está maduro rinde el doble. El trigo ya está. Al resto le faltan unos turnos: cuanto más aguanten, más comida hay."
     },
     {
      "who": "vera",
      "at": [
       11,
       15
      ],
      "text": "No sé pelear, y no voy a fingir que sé. Me quedo en la antesala, mirando los canteros. El enjambre no cruza el arco: cada caja que llegue hasta aquí está a salvo."
     },
     {
      "who": "maidana",
      "si": [
       "!solo"
      ],
      "text": "Quien lleva una caja no pelea. Que nadie camine solo."
     },
     {
      "who": "maidana",
      "si": [
       "solo"
      ],
      "text": "Quien lleva una caja no pelea. Y hoy no hay quien me cubra."
     }
    ],
    "temblor": [
     {
      "fx": "temblor",
      "at": [
       11,
       3
      ],
      "text": "El piso tiembla. Al fondo de la sala, del otro lado del casco, suena algo grande."
     },
     {
      "who": "greta",
      "text": "Eso no viene de adentro. Y sea lo que sea, va a atravesar el casco."
     },
     {
      "who": [
       "nico",
       "dante",
       "clara",
       "robles",
       "noemi",
       "greta"
      ],
      "si": [
       "sin:greta"
      ],
      "text": "¿Qué fue eso? Vino de afuera. Suena como si fuera a atravesar el casco."
     },
     {
      "who": "vera",
      "at": "arbol",
      "text": "Las raíces se están moviendo. Lo que se pueda cosechar, que se coseche."
     }
    ],
    "temblorTemprano": [
     {
      "fx": "temblor",
      "at": [
       11,
       3
      ],
      "text": "El piso tiembla. Al fondo de la sala, del otro lado del casco, suena algo grande."
     },
     {
      "who": "vera",
      "at": "arbol",
      "text": "Las raíces se están moviendo. Algo va a atravesar el casco."
     }
    ],
    "coloso": [
     {
      "at": [
       11,
       2
      ],
      "text": "El casco se abre como si fuera papel. Lo que entra por ahí tarda en terminar de entrar."
     },
     {
      "who": "nico",
      "text": "Es… es un perforador."
     },
     {
      "who": "maidana",
      "si": [
       "con:nico"
      ],
      "text": "Los que matamos eran crías."
     },
     {
      "who": "maidana",
      "si": [
       "sin:nico"
      ],
      "text": "Un perforador. Los que matamos eran crías."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:nico",
       "sin:maidana"
      ],
      "text": "Un perforador. Los que matamos eran crías."
     },
     {
      "who": [
       "robles",
       "ibarra",
       "quiroga",
       "noemi"
      ],
      "si": [
       "!solo"
      ],
      "text": "¡Fuego!"
     },
     {
      "at": [
       11,
       2
      ],
      "text": "Todo le rebota. Ni siquiera gira la cabeza."
     },
     {
      "who": "vera",
      "at": "arbol",
      "fx": "marca",
      "text": "Va hacia el árbol. Si lo golpea desde ahí, cae para el lado de las papas. ¡Fuera del medio!"
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "solo"
      ],
      "text": "Eso no se pelea. Lo que falte cosechar, ahora o nunca."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Eso no se pelea. Despejen el centro. Lo que falte cosechar, ahora o nunca."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Eso no se pelea. ¡Despejen el centro! Lo que falte cosechar, ahora o nunca."
     }
    ],
    "caida": [
     {
      "at": "arbol",
      "text": "El árbol tarda en caer. Después no se oye nada."
     },
     {
      "who": "vera",
      "text": "No…"
     },
     {
      "who": "vera",
      "text": "Cortó el riego y rajó el casco. No queda nada que cosechar."
     },
     {
      "who": "greta",
      "text": "La sala pierde aire. La compuerta se cierra sola en cuatro turnos, y no va a esperar a nadie."
     },
     {
      "who": "vera",
      "si": [
       "sin:greta"
      ],
      "text": "La sala pierde aire. La compuerta se cierra sola en cuatro turnos, y desde aquí no puedo frenarla."
     },
     {
      "who": "vera",
      "si": [
       "solo"
      ],
      "text": "Del arco para adentro, con lo que pueda cargar. Aquí espero."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Todos a la antesala, del arco para adentro. Con lo que puedan cargar."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Todos a la antesala, del arco para adentro. Con lo que puedan cargar."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Antesala de agricultura"
     },
     {
      "text": "La compuerta se cierra. Del otro lado sale el último aire."
     },
     {
      "who": [
       "noemi",
       "ibarra",
       "robles",
       "greta",
       "clara",
       "dante",
       "nico",
       "maidana",
       "quiroga"
      ],
      "si": [
       "quedaron"
      ],
      "text": "Faltan los que quedaron adentro. Todavía golpeaban la puerta."
     },
     {
      "who": "amparo",
      "si": [
       "quedaron"
      ],
      "text": "Tenía las vendas en la mano. Del otro lado de la puerta no sirven de nada."
     },
     {
      "who": "vera",
      "si": [
       "comida:0"
      ],
      "text": "No salió ni una caja. Lo que haya en los bolsillos es todo lo que hay."
     },
     {
      "who": "vera",
      "si": [
       "comida_min:1",
       "!comida_min:4"
      ],
      "text": "{comida}. No alcanza para todos los días. Habrá que elegir cuáles."
     },
     {
      "who": "vera",
      "si": [
       "comida_min:4",
       "!comida_min:7"
      ],
      "text": "{comida}. Con cuidado, alcanza para un tiempo. Con hambre, para un poco más."
     },
     {
      "who": "vera",
      "si": [
       "comida_min:7"
      ],
      "text": "{comida}. Es más de lo que esperaba. Y es menos de lo que hace falta."
     },
     {
      "who": [
       "noemi",
       "greta",
       "ibarra",
       "robles",
       "clara",
       "dante",
       "nico",
       "maidana",
       "amparo",
       "quiroga"
      ],
      "text": "¿Y después?"
     },
     {
      "who": "vera",
      "text": "Después no hay. En esta nave ya no crece nada. La reparto yo, antes de cada salida. No sé pelear, pero sé hacer que alcance."
     },
     {
      "who": "vera",
      "si": [
       "murio:clara"
      ],
      "text": "Y otra cosa. El proyector de la operadora sigue en su estuche, y nadie lo mira de frente. Puedo llevarlo yo."
     },
     {
      "who": [
       "quiroga",
       "maidana",
       "ibarra",
       "noemi",
       "greta",
       "dante",
       "nico",
       "robles",
       "amparo"
      ],
      "si": [
       "murio:clara"
      ],
      "text": "Acaba de decir que no sabe pelear."
     },
     {
      "who": "vera",
      "si": [
       "murio:clara"
      ],
      "text": "Y no sé. Pero llevo años calibrando lámparas. Un proyector es una lámpara con peor carácter."
     },
     {
      "si": [
       "murio:clara"
      ],
      "text": "Vera se cuelga el proyector. La correa todavía tiene la medida de otra persona."
     },
     {
      "who": "vera",
      "text": "Hay algo que no entiendo. Los chicos mordían. Pero ese… cruzó el trigo sin probarlo."
     },
     {
      "who": [
       "dante",
       "nico",
       "clara",
       "robles",
       "maidana",
       "noemi",
       "greta"
      ],
      "si": [
       "!solo"
      ],
      "text": "Nos tuvo delante. Nos hizo a un lado y siguió de largo."
     },
     {
      "who": [
       "dante",
       "nico",
       "clara",
       "robles",
       "maidana",
       "noemi",
       "greta"
      ],
      "si": [
       "solo"
      ],
      "text": "Me tuvo delante. Me hizo a un lado y siguió de largo."
     },
     {
      "who": "greta",
      "si": [
       "con:ibarra"
      ],
      "text": "Siguió hacia abajo."
     },
     {
      "who": "greta",
      "si": [
       "sin:ibarra"
      ],
      "text": "Siguió hacia abajo. Debajo de esto está la bodega."
     },
     {
      "who": "ibarra",
      "si": [
       "con:greta"
      ],
      "text": "Debajo de esto está la bodega."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:greta"
      ],
      "text": "Siguió hacia abajo. Debajo de esto está la bodega."
     },
     {
      "who": [
       "robles",
       "clara",
       "noemi",
       "maidana",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "sin:ibarra",
       "sin:greta"
      ],
      "text": "Siguió hacia abajo. Debajo de esto está la bodega."
     },
     {
      "si": [
       "con:quiroga",
       "!solo"
      ],
      "text": "Todos miran al capitán. El capitán mira el hoyo."
     },
     {
      "who": "vera",
      "si": [
       "con:quiroga",
       "solo"
      ],
      "text": "Siguió hacia abajo. ¿Qué hay debajo de mi sala, capitán?"
     },
     {
      "si": [
       "con:quiroga",
       "solo"
      ],
      "text": "El capitán mira el hoyo. Tarda en contestar."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "La bodega."
     },
     {
      "who": "vera",
      "text": "Del árbol salvé una rama. Con una bandeja, agua y una lámpara, prende. Pero es una sola, y hay que decidir para qué."
     },
     {
      "elige": "rama",
      "titulo": "¿Qué hace Vera con la rama?",
      "nota": "Se decide una sola vez y vale para el resto de la campaña.",
      "opciones": [
       {
        "v": "comida",
        "name": "Que dé fruto",
        "text": "La bandeja da de comer. Antes de cada capítulo, la despensa suma una caja.",
        "marca": true
       },
       {
        "v": "medicina",
        "name": "Que dé medicina",
        "text": "Con la corteza se prepara un estimulante. En cada capítulo, cada tripulante lleva una dosis de adrenalina."
       },
       {
        "v": "aire",
        "name": "Que dé aire",
        "text": "Las hojas van al sistema de ventilación. En los dos primeros turnos de cada capítulo, todos se mueven una casilla más."
       }
      ]
     },
     {
      "who": "vera",
      "si": [
       "dec:rama=comida"
      ],
      "text": "Fruta, entonces. Una por semana, si nadie la mira demasiado."
     },
     {
      "who": "vera",
      "si": [
       "dec:rama=medicina"
      ],
      "text": "Medicina, entonces. Sabe horrible. Funciona."
     },
     {
      "who": "vera",
      "si": [
       "dec:rama=aire"
      ],
      "text": "Aire, entonces. Se va a notar la diferencia al correr."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Capitán. Sigo esperando la respuesta."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra"
      ],
      "text": "Que alguien selle esa puerta."
     }
    ]
   },
   "tropa": [
    {
     "id": "amparo",
     "protocolo": false,
     "sin": "noemi"
    },
    {
     "id": "robles",
     "protocolo": false
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    }
   ],
   "cosecha": {
    "canteros": 8,
    "avisa": 6,
    "sale": 8,
    "turnos": 4
   },
   "voces": [
    "vera"
   ],
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": false
   }
  },
  {
   "id": "tunel",
   "numero": 4,
   "titulo": "La garganta",
   "lugar": "El túnel",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "noemi",
    "greta",
    "nico"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Sala de agricultura"
     },
     {
      "text": "Sala de agricultura. Ya no hay aire. Con los cascos puestos, los que siguen en pie se asoman al hoyo que quedó donde estaba el árbol."
     },
     {
      "who": "vera",
      "text": "¿Hasta dónde baja?"
     },
     {
      "who": [
       "nico",
       "dante",
       "clara",
       "noemi",
       "robles",
       "greta",
       "amparo"
      ],
      "si": [
       "sin:vera",
       "!solo"
      ],
      "text": "¿Hasta dónde baja?"
     },
     {
      "who": "ibarra",
      "text": "Dos cubiertas. Después dobla hacia la bodega. Derecho, como si supiera el camino."
     },
     {
      "who": [
       "maidana",
       "quiroga",
       "amparo",
       "greta",
       "robles",
       "noemi",
       "clara",
       "dante",
       "nico"
      ],
      "si": [
       "sin:ibarra"
      ],
      "text": "Dos cubiertas. Después dobla hacia la bodega. Derecho, como si supiera el camino."
     },
     {
      "si": [
       "con:quiroga"
      ],
      "text": "El capitán ya está calculando la distancia."
     },
     {
      "who": "greta",
      "text": "Lo que mastica no es el piso. Son las cuadernas, lo que mantiene la nave de una pieza. Por donde pasa, el casco se raja. Con {casco} grietas abiertas a la vez nos partimos en dos."
     },
     {
      "who": "greta",
      "text": "Las puedo soldar a la carrera, si alguien me lleva cerca."
     },
     {
      "who": "nico",
      "si": [
       "sin:greta",
       "relevo"
      ],
      "text": "Está masticando las cuadernas. Greta decía que son los huesos de la nave. Con {casco} grietas abiertas a la vez se parte en dos. Puedo soldarlas a la carrera, si alguien me lleva cerca."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "quiroga",
       "robles",
       "dante",
       "clara",
       "amparo"
      ],
      "si": [
       "!sella"
      ],
      "text": "Por donde pasa, el casco se raja. Y no queda nadie que sepa soldarlo. Con {casco} grietas abiertas a la vez nos partimos en dos."
     },
     {
      "who": "quiroga",
      "text": "A pie no lo alcanza nadie."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "nico",
       "greta",
       "amparo"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "A pie no lo alcanza nadie."
     },
     {
      "who": "vera",
      "text": "El carro de la cosecha entra en ese túnel. Lo usaba para el trigo. Lleva a cuatro, y a toda velocidad casi no dobla."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "dante",
       "clara",
       "maidana",
       "robles",
       "ibarra",
       "quiroga",
       "amparo"
      ],
      "si": [
       "sin:vera"
      ],
      "text": "El carro de la cosecha entra en ese túnel. Lleva a cuatro, y a toda velocidad casi no dobla."
     },
     {
      "who": "vera",
      "si": [
       "despensa_min:1"
      ],
      "text": "Antes hay que comer algo. En la despensa hay {despensa}, y no se va a producir más."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "dante",
       "clara",
       "maidana",
       "robles",
       "ibarra",
       "quiroga",
       "amparo"
      ],
      "si": [
       "sin:vera",
       "despensa_min:1"
      ],
      "text": "Antes hay que comer algo. En la despensa hay {despensa}, y no se va a producir más."
     },
     {
      "elige": "racion",
      "titulo": "¿Cuánta comida se reparte?",
      "nota": "Quedan en la despensa: {despensa}. No se produce más.",
      "si": [
       "despensa_min:1"
      ],
      "opciones": [
       {
        "v": "entera",
        "name": "Ración entera",
        "si": [
         "despensa_min:2"
        ],
        "text": "Gasta dos cajas. Todos juegan este capítulo con 3 más de vida."
       },
       {
        "v": "media",
        "name": "Media ración",
        "text": "Gasta una caja. Todos empiezan con su vida de siempre.",
        "marca": true
       },
       {
        "v": "ayuno",
        "name": "Nada",
        "text": "No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán."
       }
      ]
     },
     {
      "who": "clara",
      "text": "El proyector no es lo único que traje. Esto es espuma de sellado. Se infla, se pega y no hay quien la arranque en un buen rato. Tapa una grieta o corta un paso. Hay {espuma} cargas, y son las últimas."
     },
     {
      "who": "clara",
      "text": "Y el señuelo. Lo rocío sobre alguien y todo lo que muerde va detrás. Ese también."
     },
     {
      "who": "vera",
      "si": [
       "murio:clara",
       "rocia:oficio"
      ],
      "text": "En el estuche de Clara había espuma de sellado. Se infla, se pega y no hay quien la arranque en un buen rato. Tapa una grieta o corta un paso. Hay {espuma} cargas."
     },
     {
      "who": "vera",
      "si": [
       "murio:clara",
       "rocia:oficio"
      ],
      "text": "Y el señuelo, que ya sé usar. A quien se lo rocíe lo van a buscar todos, también ese. Mejor que sea alguien que aguante."
     },
     {
      "who": "@rocia",
      "si": [
       "rocia:aerosol"
      ],
      "text": "En la mochila de la operadora quedaron el señuelo y la espuma de sellado. El proyector no sé ni encenderlo, pero esto es apretar un botón. La espuma tapa una grieta o corta un paso. Hay {espuma} cargas."
     },
     {
      "who": "@rocia",
      "si": [
       "rocia:aerosol"
      ],
      "text": "El señuelo llama a todo lo que muerde hacia quien lo lleve encima. Mejor que sea alguien que aguante."
     },
     {
      "who": "quiroga",
      "si": [
       "suben_min:3"
      ],
      "text": "{rocia} va en el carro. Y tres más."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico"
      ],
      "si": [
       "sin:quiroga",
       "suben_min:3"
      ],
      "text": "{rocia} va en el carro. Y tres más."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico"
      ],
      "si": [
       "!suben_min:3",
       "!solo"
      ],
      "text": "{rocia} va en el carro. Lugar, hoy, sobra."
     },
     {
      "who": "ibarra",
      "si": [
       "rescata:ibarra"
      ],
      "text": "Yo no subo. Tiene que haber otra forma de llegar abajo, y voy a buscarla."
     },
     {
      "who": "quiroga",
      "si": [
       "rescata:ibarra"
      ],
      "text": "¿Cuál?"
     },
     {
      "who": "ibarra",
      "si": [
       "rescata:ibarra",
       "con:quiroga"
      ],
      "text": "Se lo digo cuando la encuentre."
     },
     {
      "who": "maidana",
      "si": [
       "rescata:maidana"
      ],
      "text": "Yo no subo. Con esta lanza, en un carro, soy un peligro para los propios. Voy a buscar otra forma de bajar."
     },
     {
      "elige": "carro",
      "varios": true,
      "titulo": "¿Quiénes suben al carro?",
      "nota": "{rocia} va siempre. Quienes no suban llegan más tarde, a la sala grande."
     },
     {
      "fx": "mapa",
      "at": "presa",
      "text": "El túnel. Adelante, algo del ancho de la cubierta arrastra la cola y no se da vuelta."
     },
     {
      "who": "@rocia",
      "text": "Pero huele. Si uso el señuelo ahora, va a ir más lento, buscando de dónde viene el olor. Y si el carro va a fondo, se clava contra la cola."
     },
     {
      "who": "@rocia",
      "text": "No hace falta guardarlo para después. En el carro hay repuesto: al llegar abajo lo cargo de nuevo."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "dante",
       "quiroga",
       "noemi",
       "robles",
       "clara",
       "vera"
      ],
      "text": "Rápido, el carro dobla un carril. Despacio, dos. A los chicos se los puede pisar. A un escombro o a uno de los grandes, no: el carro se clava."
     },
     {
      "who": [
       "maidana",
       "quiroga",
       "robles",
       "dante",
       "noemi",
       "clara",
       "vera",
       "nico",
       "greta"
      ],
      "si": [
       "!solo"
      ],
      "text": "Y que nadie se baje. Quien se baje, se queda."
     }
    ],
    "radio": [
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "!va_solo"
      ],
      "text": "Carro, aquí {rescata}. Encontré por dónde bajar: la escalera de servicio sale a la antesala de la bodega. Llevo a los que quedaron."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "va_solo"
      ],
      "text": "Carro, aquí {rescata}. Encontré por dónde bajar: la escalera de servicio sale a la antesala de la bodega. Por ahí bajo yo."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "permiso",
       "despierta:robles",
       "!despierta:dante"
      ],
      "text": "Pero con los que somos no alcanza. Capitán, Robles sigue dormido en la sala de relevo. Pido autorización para despertarlo."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "permiso",
       "despierta:dante",
       "!despierta:robles"
      ],
      "text": "Pero con los que somos no alcanza. Capitán, Dante sigue dormido en la sala de relevo. Pido autorización para despertarlo."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "!permiso",
       "despierta:robles",
       "!despierta:dante"
      ],
      "text": "Y no alcanza. Antes paso por la sala de relevo y despierto a Robles."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "!permiso",
       "despierta:dante",
       "!despierta:robles"
      ],
      "text": "Y no alcanza. Antes paso por la sala de relevo y despierto a Dante."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "permiso",
       "despierta:robles",
       "despierta:dante"
      ],
      "text": "Pero con los que somos no alcanza. Capitán, Robles y Dante siguen dormidos en la sala de relevo. Pido autorización para despertarlos."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "!permiso",
       "despierta:robles",
       "despierta:dante"
      ],
      "text": "Y no alcanza. Antes paso por la sala de relevo y despierto a los dos que quedan: Robles y Dante."
     },
     {
      "who": "nico",
      "si": [
       "despierta:dante"
      ],
      "text": "¿A Dante? …Dile que voy en el carro. Dile que estoy bien."
     },
     {
      "who": "quiroga",
      "radio": true,
      "si": [
       "permiso",
       "despierta",
       "!despiertan_dos"
      ],
      "text": "Concedida. Despiértelo, y bajen todos juntos."
     },
     {
      "who": "quiroga",
      "radio": true,
      "si": [
       "permiso",
       "despiertan_dos"
      ],
      "text": "Concedida. Que no quede nadie en esa sala. Bajen todos juntos."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "permiso",
       "despierta",
       "!despiertan_dos"
      ],
      "text": "Gracias, capitán. Paso a buscarlo y bajamos."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "permiso",
       "despiertan_dos"
      ],
      "text": "Gracias, capitán. Paso a buscarlos y bajamos."
     },
     {
      "who": "quiroga",
      "radio": true,
      "si": [
       "!permiso",
       "despierta"
      ],
      "text": "¿Con qué autorización?"
     },
     {
      "who": "ibarra",
      "radio": true,
      "si": [
       "rescata:ibarra",
       "!permiso",
       "despierta",
       "vive:quiroga",
       "sala:nave1",
       "!varias_bajas"
      ],
      "text": "Con la mía. Con la suya ya perdimos la sala trasera."
     },
     {
      "who": "ibarra",
      "radio": true,
      "si": [
       "rescata:ibarra",
       "!permiso",
       "despierta",
       "vive:quiroga",
       "!sala:nave1",
       "varias_bajas"
      ],
      "text": "Con la mía. Con la suya ya perdimos a demasiada gente."
     },
     {
      "who": "ibarra",
      "radio": true,
      "si": [
       "rescata:ibarra",
       "!permiso",
       "despierta",
       "vive:quiroga",
       "sala:nave1",
       "varias_bajas"
      ],
      "text": "Con la mía. Con la suya ya perdimos la sala trasera y a demasiada gente."
     },
     {
      "who": "maidana",
      "radio": true,
      "si": [
       "rescata:maidana",
       "!permiso",
       "despierta",
       "vive:quiroga"
      ],
      "text": "Póngalo a mi nombre, capitán. Ya tengo una lista."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "!llega_solo"
      ],
      "text": "Cuando el carro esté en la sala, entramos nosotros. No antes: por esa escalera se pasa de a uno."
     },
     {
      "who": "@rescata",
      "radio": true,
      "si": [
       "llega_solo"
      ],
      "text": "Cuando el carro esté en la sala, entro yo. No antes."
     },
     {
      "who": [
       "maidana",
       "dante",
       "noemi",
       "clara",
       "nico",
       "greta",
       "quiroga",
       "robles",
       "vera"
      ],
      "si": [
       "!llega_solo"
      ],
      "text": "Refuerzos. Solo falta la mitad del túnel."
     },
     {
      "who": [
       "maidana",
       "dante",
       "noemi",
       "clara",
       "nico",
       "greta",
       "quiroga",
       "robles",
       "vera"
      ],
      "si": [
       "llega_solo"
      ],
      "text": "Una persona más. Solo falta la mitad del túnel."
     }
    ],
    "lejos": [
     {
      "text": "Más adelante, un golpe sacude el túnel de punta a punta. Después, otro."
     },
     {
      "who": [
       "greta",
       "quiroga",
       "maidana",
       "nico",
       "noemi",
       "dante",
       "clara",
       "robles",
       "vera"
      ],
      "text": "Llegó a la puerta de la bodega. La está golpeando."
     }
    ],
    "sala": [
     {
      "fx": "mapa",
      "at": "mayor",
      "text": "La antesala de la bodega. El perforador embiste la puerta, retrocede y vuelve a embestir. No mira a nadie."
     },
     {
      "who": "@rescata",
      "si": [
       "!llega_solo"
      ],
      "text": "Dije que venía con gente."
     },
     {
      "who": "@rescata",
      "si": [
       "llega_solo"
      ],
      "text": "Dije que venía."
     },
     {
      "si": [
       "!rescata",
       "flag:refuerzos"
      ],
      "text": "Por la compuerta de servicio, de a uno, llegan los que habían quedado arriba."
     },
     {
      "who": "robles",
      "si": [
       "flag:desperto_robles"
      ],
      "text": "Teniente Robles. Salí del hielo hace media hora. ¿A qué se le dispara?"
     },
     {
      "who": "dante",
      "si": [
       "flag:desperto_dante",
       "!flag:desperto_robles"
      ],
      "text": "Infante Dante. Todavía no siento los pies. ¿A qué se le dispara?"
     },
     {
      "who": "dante",
      "si": [
       "flag:desperto_dante",
       "flag:desperto_robles"
      ],
      "text": "Infante Dante. Todavía no siento los pies."
     },
     {
      "who": "nico",
      "si": [
       "flag:desperto_dante"
      ],
      "text": "Dante…"
     },
     {
      "who": [
       "maidana",
       "noemi",
       "greta",
       "quiroga",
       "nico",
       "ibarra",
       "dante",
       "robles"
      ],
      "text": "A eso no se le dispara: con la coraza cerrada, todo rebota."
     },
     {
      "who": "noemi",
      "text": "Pero respira. Si recibe un golpe de verdad, tiene que abrirla para tomar aire. Ahí se le ve la garganta."
     },
     {
      "who": "amparo",
      "text": "Respira. ¿Lo ven? Respira. Si le dan un golpe de verdad, tiene que abrirla para tomar aire. Perdón. Es lo único que sé mirar: si alguien respira."
     },
     {
      "who": [
       "clara",
       "vera",
       "greta",
       "nico",
       "ibarra",
       "robles"
      ],
      "si": [
       "sin:noemi",
       "sin:amparo"
      ],
      "text": "Pero respira. Si recibe un golpe de verdad, tiene que abrirla para tomar aire. Ahí se le ve la garganta."
     },
     {
      "who": "@rocia",
      "text": "Un golpe de verdad se lo puede dar él solo. El señuelo tiene la carga completa, y a quien lo lleve encima le va a correr derecho. Si en el medio hay una columna, peor para él."
     },
     {
      "who": "@rocia",
      "text": "Y detrás va a ir el resto del enjambre. El señuelo no elige."
     },
     {
      "who": "greta",
      "text": "Son seis columnas, y cada una sostiene un tramo del casco. Aguanta un choque, no dos. Y al caer abre una grieta que alguien va a tener que soldar."
     },
     {
      "who": [
       "nico",
       "ibarra",
       "robles",
       "maidana",
       "quiroga"
      ],
      "si": [
       "sin:greta"
      ],
      "text": "Son seis columnas, y cada una sostiene un tramo del casco. Aguanta un choque, no dos. Y al caer abre una grieta."
     },
     {
      "who": "@rocia",
      "si": [
       "!espuma:0"
      ],
      "text": "Una pared de espuma también lo frena. Le duele menos, pero se puede poner donde haga falta."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Capitán, quiere algo que está ahí adentro. Abra la bodega y saquémoslo antes de que entre a buscarlo."
     },
     {
      "who": [
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera",
       "amparo"
      ],
      "si": [
       "con:quiroga",
       "sin:ibarra"
      ],
      "text": "Capitán, quiere algo que está ahí adentro. ¿Y si abrimos la bodega y lo sacamos antes?"
     },
     {
      "who": "amparo",
      "si": [
       "con:quiroga"
      ],
      "text": "Será la má… La refrigeración. Hace ruido. Digo yo que la oirá."
     },
     {
      "who": "quiroga",
      "si": [
       "con:amparo"
      ],
      "text": "Amparo."
     },
     {
      "who": "amparo",
      "si": [
       "con:quiroga"
      ],
      "text": "Sí. Perdón."
     },
     {
      "who": "amparo",
      "si": [
       "sin:quiroga"
      ],
      "text": "Ahí adentro está la máquina que me hicieron encender. La oigo desde aquí."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Esa puerta no se abre."
     },
     {
      "who": "ibarra",
      "at": "puerta",
      "si": [
       "con:quiroga"
      ],
      "text": "El panel pide una tarjeta. Una sola. No acepta la mía."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra"
      ],
      "text": "No. Pide la mía."
     },
     {
      "who": "ibarra",
      "at": "puerta",
      "si": [
       "sin:quiroga"
      ],
      "text": "Quiere algo que está ahí adentro. Y el panel de la puerta pide una sola tarjeta: la del capitán. La mía no la acepta."
     },
     {
      "who": [
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera"
      ],
      "at": "puerta",
      "si": [
       "sin:quiroga",
       "sin:ibarra"
      ],
      "text": "Quiere algo que está ahí adentro. Y el panel de la puerta pide una sola tarjeta: la del capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Que no la golpee una vez más de las necesarias. A sus puestos."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Esa puerta no se abre. Ni para él, ni para nadie."
     }
    ],
    "abierto": [
     {
      "at": "mayor",
      "text": "La coraza se abre de golpe. Debajo, la garganta sube y baja, buscando aire."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "quiroga",
       "ibarra",
       "nico",
       "greta",
       "noemi"
      ],
      "text": "¡A la garganta! ¡Antes de que la cierre!"
     }
    ],
    "furia": [
     {
      "at": "mayor",
      "text": "El perforador suelta un chillido que no viaja por el aire: se oye en los huesos."
     },
     {
      "who": [
       "clara",
       "vera",
       "noemi",
       "greta",
       "nico",
       "ibarra",
       "robles"
      ],
      "text": "Los está llamando."
     }
    ],
    "limpiar": [
     {
      "at": "mayor",
      "text": "El perforador deja de moverse. El enjambre, no."
     },
     {
      "who": [
       "maidana",
       "robles",
       "quiroga",
       "ibarra",
       "dante",
       "greta",
       "noemi",
       "nico",
       "clara",
       "vera"
      ],
      "text": "Por el túnel ya no llega nada más. Que no quede ninguno en esta sala."
     }
    ],
    "puerta": [
     {
      "at": "puerta",
      "text": "La puerta de la bodega se dobla hacia adentro."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "robles",
       "noemi",
       "ibarra"
      ],
      "text": "No aguanta mucho más."
     },
     {
      "who": "quiroga",
      "text": "Que no entre. Cueste lo que cueste."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Cueste lo que cueste. Lo tendré en cuenta."
     }
    ],
    "vencida": [
     {
      "at": "puerta",
      "text": "La puerta de la bodega se parte. El perforador la atraviesa con la cabeza y choca contra otra, más adentro. El resto del cuerpo no le pasa: está trabado."
     },
     {
      "fx": "alarma",
      "at": "puerta",
      "text": "Suena una alarma que nadie había oído en esta nave. Después, una voz grabada: «Antesala de la bodega. Apertura al vacío en curso. Evacuar la sala»."
     },
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "vera",
       "noemi",
       "dante",
       "robles",
       "maidana",
       "amparo",
       "ibarra"
      ],
      "si": [
       "!solo"
      ],
      "text": "¿Al vacío? ¿Con nosotros adentro?"
     },
     {
      "who": "quiroga",
      "at": "salida",
      "si": [
       "!solo"
      ],
      "text": "Es el protocolo de la bodega. Por la compuerta de servicio. Todos afuera, y rápido."
     },
     {
      "who": "quiroga",
      "at": "salida",
      "si": [
       "solo"
      ],
      "text": "El protocolo de la bodega. Por la compuerta de servicio."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera",
       "amparo"
      ],
      "at": "salida",
      "otro": true,
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "¡A la compuerta de servicio! ¡Todos afuera!"
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera",
       "amparo"
      ],
      "at": "salida",
      "si": [
       "sin:quiroga",
       "solo"
      ],
      "text": "La compuerta de servicio. Ahora."
     }
    ],
    "tarjeta": [
     {
      "elige": "apertura",
      "titulo": "Quiroga puede detener la apertura con su tarjeta",
      "nota": "Quedan adentro: {adentro}.",
      "opciones": [
       {
        "v": "detener",
        "name": "Detener la apertura",
        "text": "La sala no se abre y la compuerta se cierra, con él adentro. Quedan cuatro turnos para matar al perforador antes de que tire la segunda puerta. Si la tira, se pierde la partida."
       },
       {
        "v": "dejar",
        "name": "Dejar que la sala se abra",
        "text": "Sale, y la cuenta sigue corriendo. A quien no llegue a salir se lo lleva el vacío."
       }
      ]
     }
    ],
    "frenada": [
     {
      "who": "quiroga",
      "text": "Tarjeta del capitán. Cancelar la apertura."
     },
     {
      "at": "salida",
      "text": "La voz grabada se corta a mitad de una palabra. La compuerta de servicio se cierra, con el capitán de este lado."
     },
     {
      "who": [
       "ibarra",
       "greta",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "nico",
       "vera",
       "amparo"
      ],
      "text": "¿Eso se podía parar?"
     },
     {
      "who": "quiroga",
      "text": "Una vez. Ahora hay que matarlo."
     },
     {
      "at": "mayor",
      "text": "El perforador empuja contra la segunda puerta. Con cada envión se le separan las placas del lomo, y entre una y otra asoma la carne."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "quiroga",
       "ibarra",
       "nico",
       "greta",
       "noemi"
      ],
      "text": "¡Entre las placas! ¡Por los costados!"
     }
    ],
    "pared": [
     {
      "at": "puerta",
      "text": "La segunda puerta se raja de lado a lado."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "robles",
       "noemi",
       "ibarra",
       "dante",
       "clara",
       "vera",
       "amparo"
      ],
      "text": "¡Otro como ese y entra!"
     },
     {
      "who": "quiroga",
      "text": "No puede entrar. Ahora, con todo."
     }
    ],
    "adentro": [
     {
      "fx": "alarma",
      "at": "salida",
      "text": "La compuerta de servicio se cierra sola."
     },
     {
      "si": [
       "pudo"
      ],
      "at": "salida",
      "text": "Por el vidrio se ve al capitán, del otro lado."
     },
     {
      "who": "nico",
      "si": [
       "pudo"
      ],
      "text": "¿El capitán salió? Bien. Eso es lo que importa."
     },
     {
      "who": "maidana",
      "si": [
       "pudo"
      ],
      "text": "Anóteme en la lista, capitán, con buena letra. Y no ponga nada más. Usted hizo lo que pudo."
     },
     {
      "who": "noemi",
      "si": [
       "pudo"
      ],
      "text": "Esta noche va a querer repasarlo, capitán. No lo haga. No había nada que hacer."
     },
     {
      "who": "greta",
      "si": [
       "pudo"
      ],
      "text": "Es buena compuerta, esa. No le va a entrar nada, capitán. La revisé yo."
     },
     {
      "who": "dante",
      "si": [
       "pudo",
       "vive:nico",
       "sin:nico"
      ],
      "text": "Dígale a Nico que no tuve miedo. A usted le va a creer."
     },
     {
      "who": "dante",
      "si": [
       "pudo",
       "!vive:nico"
      ],
      "text": "Me tocó despertar con usted, capitán. Tuve suerte."
     },
     {
      "who": "dante",
      "si": [
       "pudo",
       "con:nico"
      ],
      "text": "Estoy con mi hermano, capitán. Está bien así."
     },
     {
      "who": "clara",
      "si": [
       "pudo"
      ],
      "text": "Lo oigo respirar por la radio, capitán. No tiene que decir nada. Puede cortar."
     },
     {
      "who": "amparo",
      "si": [
       "pudo"
      ],
      "text": "Ya busqué, capitán. Esta alarma no tiene botón. No es culpa suya."
     },
     {
      "who": "robles",
      "si": [
       "pudo"
      ],
      "text": "Usted habría hecho cualquier cosa por sacarnos, capitán. Eso lo sabemos todos."
     },
     {
      "who": "vera",
      "si": [
       "pudo"
      ],
      "text": "No se quede mirando, capitán. Usted no podía hacer nada."
     },
     {
      "who": "ibarra",
      "si": [
       "pudo"
      ],
      "text": "Discutimos por todo, capitán. Por esto no. Si hubiera una manera, ya la habría usado."
     },
     {
      "si": [
       "pudo"
      ],
      "at": "salida",
      "text": "Del otro lado del vidrio, el capitán guarda la tarjeta."
     },
     {
      "who": "quiroga",
      "si": [
       "!pudo"
      ],
      "text": "Que la bodega siga cerrada. Lo demás ya no es asunto mío."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "clara",
       "nico",
       "vera",
       "amparo"
      ],
      "si": [
       "!pudo"
      ],
      "text": "Por lo menos ese tampoco llega."
     }
    ],
    "proyector": [
     {
      "who": "vera",
      "text": "Su proyector quedó en el carro, todavía encendido. Alguien tiene que sostenerlo."
     }
    ],
    "aerosol": [
     {
      "who": "@rocia",
      "text": "El señuelo y la espuma los llevo yo. La burbuja no: eso no sé hacerlo."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Antesala de la bodega"
     },
     {
      "text": "El enjambre ya no se mueve. Durante un rato, en la sala no se mueve nadie."
     },
     {
      "who": "maidana",
      "text": "En la lista lo anoto como uno solo. Debería valer por treinta."
     },
     {
      "who": "greta",
      "si": [
       "grietas:0"
      ],
      "text": "Y ni una grieta abierta. Que alguien lo ponga por escrito, porque no lo repito."
     },
     {
      "who": "greta",
      "si": [
       "grietas_min:1"
      ],
      "text": "{grietas} sin sellar. Desde aquí no llego a todo. Lo que entre por ahí va a buscar el resto de la nave."
     },
     {
      "who": [
       "nico",
       "ibarra",
       "noemi",
       "robles",
       "maidana",
       "quiroga"
      ],
      "si": [
       "sin:greta",
       "grietas_min:1"
      ],
      "text": "{grietas} sin sellar. Lo que entre por ahí va a buscar el resto de la nave."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "ibarra",
       "maidana",
       "dante",
       "clara",
       "vera",
       "quiroga"
      ],
      "text": "Al pasar partió el riel que va a la cubierta de carga. Por ahí ya no sube ni baja nada."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:desperto_robles",
       "permiso"
      ],
      "text": "Teniente. Lamento haberlo despertado para esto."
     },
     {
      "who": "robles",
      "si": [
       "flag:desperto_robles",
       "permiso",
       "con:quiroga"
      ],
      "text": "Me dijeron que la orden era suya, capitán. Con eso me basta. Dígame qué hace falta."
     },
     {
      "who": "ibarra",
      "si": [
       "flag:desperto_robles",
       "permiso",
       "con:quiroga",
       "rescata:ibarra"
      ],
      "text": "Hizo bien en autorizarlo."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:desperto_robles",
       "!permiso"
      ],
      "text": "Teniente. Nadie autorizó que lo despertaran."
     },
     {
      "who": "robles",
      "si": [
       "flag:desperto_robles",
       "!permiso",
       "con:quiroga"
      ],
      "text": "Despierto o dormido, capitán, sigo en su tripulación. Dígame qué hace falta."
     },
     {
      "who": "ibarra",
      "si": [
       "flag:desperto_robles",
       "!permiso",
       "con:quiroga",
       "rescata:ibarra"
      ],
      "text": "Hacía falta. Ya lo vio."
     },
     {
      "who": [
       "noemi",
       "dante",
       "clara",
       "nico",
       "vera"
      ],
      "si": [
       "!puerta_rota"
      ],
      "text": "Cruzó media nave, pasó de largo por todo lo que se come y murió mirando esa puerta."
     },
     {
      "who": [
       "noemi",
       "dante",
       "clara",
       "nico",
       "vera"
      ],
      "si": [
       "puerta_rota"
      ],
      "text": "Cruzó media nave, pasó de largo por todo lo que se come y murió con la cabeza metida en esa puerta."
     },
     {
      "who": [
       "nico",
       "dante",
       "clara",
       "robles",
       "maidana"
      ],
      "si": [
       "!solo"
      ],
      "text": "Quería salir. ¿No? Como cualquier animal."
     },
     {
      "who": "ibarra",
      "text": "Tenía el casco abierto detrás. No quería salir. Quería entrar."
     },
     {
      "who": [
       "greta",
       "noemi",
       "amparo",
       "vera",
       "maidana",
       "robles",
       "clara",
       "dante",
       "nico"
      ],
      "si": [
       "sin:ibarra",
       "sin:quiroga"
      ],
      "text": "Tenía el casco abierto detrás. No quería salir. Quería entrar."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Capitán. ¿Qué llevamos en la bodega?"
     },
     {
      "who": [
       "noemi",
       "greta",
       "vera",
       "maidana",
       "robles",
       "clara",
       "dante",
       "nico",
       "amparo"
      ],
      "si": [
       "con:quiroga",
       "sin:ibarra"
      ],
      "text": "Tenía el casco abierto detrás, y quería entrar. Capitán, ¿qué llevamos en la bodega?"
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Suministros para una colonia."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!puerta_rota"
      ],
      "text": "Entonces no le molestará que los veamos."
     },
     {
      "who": [
       "greta",
       "maidana",
       "nico",
       "robles",
       "noemi",
       "dante",
       "clara",
       "vera",
       "amparo",
       "ibarra"
      ],
      "si": [
       "puerta_rota",
       "!solo"
      ],
      "at": "puerta",
      "text": "La de adentro es más gruesa. Y pide lo mismo: su tarjeta."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "puerta_rota"
      ],
      "text": "Dos puertas, una alarma y una sala que se tira al vacío. Para cuidar suministros."
     },
     {
      "who": [
       "robles",
       "maidana",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "vera",
       "amparo"
      ],
      "si": [
       "con:quiroga",
       "puerta_rota"
      ],
      "text": "La paró, capitán. Pudo dejarnos aquí, y se quedó. Eso también se anota."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Turno franco. Al comedor, y que alguien caliente algo. Es una orden."
     },
     {
      "si": [
       "con:quiroga",
       "solo",
       "puerta_rota"
      ],
      "text": "El capitán pasa por encima de la puerta rota y apoya una mano en la de adentro. Está entera."
     },
     {
      "si": [
       "con:quiroga",
       "solo",
       "!puerta_rota"
      ],
      "text": "El capitán apoya una mano en la puerta de la bodega. Está abollada."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Aguantó. Con eso alcanza."
     },
     {
      "si": [
       "con:ibarra",
       "con:quiroga"
      ],
      "text": "Ibarra es el último en salir. Antes de irse, mira el panel de la puerta."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "robles",
       "maidana",
       "greta",
       "dante",
       "clara",
       "nico",
       "vera",
       "amparo"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "Esa puerta se va a abrir. Pero hoy no. Hoy se come."
     }
    ],
    "retirada": [
     {
      "fx": "telon",
      "lugar": "Pasillo de servicio"
     },
     {
      "si": [
       "razon:carro"
      ],
      "text": "Desde el carro ya no contesta nadie."
     },
     {
      "si": [
       "razon:bodega",
       "!cuenta"
      ],
      "text": "La puerta de la bodega cede. El perforador mete la cabeza, y no llega a meter el resto."
     },
     {
      "si": [
       "!antesala_muertos"
      ],
      "text": "La antesala entera se abre al vacío. Se lleva las columnas, el carro, la cubierta y al perforador."
     },
     {
      "si": [
       "antesala_muertos"
      ],
      "text": "La antesala entera se abre al vacío. Se lleva las columnas, el carro, la cubierta y al perforador. Y a {adentro}."
     },
     {
      "who": "quiroga",
      "radio": true,
      "si": [
       "!solo"
      ],
      "text": "La orden fue mía."
     },
     {
      "who": "ibarra",
      "radio": true,
      "si": [
       "vive:quiroga",
       "!antesala_muertos"
      ],
      "text": "Media cubierta, capitán. Para que no se acercara a esa puerta."
     },
     {
      "who": "ibarra",
      "radio": true,
      "si": [
       "vive:quiroga",
       "antesala_muertos"
      ],
      "text": "Media cubierta y {cuantos_adentro}, capitán. Para que no se acercara a esa puerta."
     },
     {
      "who": "ibarra",
      "radio": true,
      "si": [
       "vive:quiroga"
      ],
      "text": "Y la secuencia ya estaba cargada. ¿Desde cuándo?"
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera",
       "amparo"
      ],
      "radio": true,
      "si": [
       "!vive:ibarra",
       "vive:quiroga",
       "!antesala_muertos"
      ],
      "text": "Media cubierta. Para que no se acercara a una puerta."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera",
       "amparo"
      ],
      "radio": true,
      "si": [
       "!vive:ibarra",
       "vive:quiroga",
       "antesala_muertos"
      ],
      "text": "Media cubierta y {cuantos_adentro}. Para que no se acercara a una puerta."
     },
     {
      "who": [
       "maidana",
       "greta",
       "robles",
       "noemi",
       "clara",
       "dante",
       "nico",
       "vera",
       "amparo",
       "ibarra"
      ],
      "radio": true,
      "si": [
       "pudo"
      ],
      "text": "¿No había manera de pararla?"
     },
     {
      "who": "quiroga",
      "si": [
       "pudo",
       "!solo",
       "antesala_muertos"
      ],
      "text": "Ya no."
     },
     {
      "who": "quiroga",
      "si": [
       "pudo",
       "!solo",
       "!antesala_muertos"
      ],
      "text": "No."
     },
     {
      "si": [
       "pudo",
       "!solo"
      ],
      "text": "Nadie pregunta nada más. Al otro lado del mamparo, la bodega sigue cerrada."
     },
     {
      "si": [
       "pudo",
       "solo"
      ],
      "text": "El capitán espera un rato en el pasillo de servicio, por si acaso. Después apaga la luz."
     },
     {
      "si": [
       "!pudo",
       "vive:quiroga",
       "vive:ibarra"
      ],
      "text": "El capitán no contesta. Al otro lado del mamparo, la bodega sigue cerrada."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "maidana",
       "robles",
       "greta",
       "dante",
       "nico",
       "clara",
       "vera",
       "amparo"
      ],
      "radio": true,
      "si": [
       "!vive:quiroga"
      ],
      "text": "La antesala se soltó sola. Alguien dejó esa orden cargada antes de salir. Para que no llegaran a la bodega, ni ellos ni nosotros."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "nico",
       "clara"
      ],
      "radio": true,
      "text": "Vamos al comedor. Hoy ya no hay nada más que cerrar."
     }
    ]
   },
   "tropa": [
    {
     "id": "amparo",
     "protocolo": false,
     "sin": "noemi"
    },
    {
     "id": "robles",
     "protocolo": false
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    }
   ],
   "tunel": {
    "lugares": 4,
    "casco": 6,
    "cargas": 4,
    "golpes": 7,
    "rescata": [
     "ibarra",
     "maidana"
    ],
    "despierta": [
     "robles",
     "dante"
    ],
    "bajas": 2,
    "aerosol": [
     "noemi",
     "amparo",
     "nico",
     "dante",
     "greta",
     "quiroga",
     "maidana",
     "robles",
     "ibarra"
    ],
    "apertura": {
     "turnos": 5,
     "pared": 4
    }
   },
   "despensa": {
    "cajas": 4
   },
   "voces": [
    "vera"
   ],
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": true
   }
  },
  {
   "id": "nave3",
   "numero": 5,
   "titulo": "Puertas adentro",
   "lugar": "Cubierta central",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "noemi",
    "greta",
    "nico"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Comedor"
     },
     {
      "text": "Comedor de la cubierta central. Es la primera vez en muchos días que alguien se sienta."
     },
     {
      "who": "maidana",
      "si": [
       "!bajas"
      ],
      "text": "Sopa de sobre. Y la mesa completa. He salido de abordajes peores con mucho menos."
     },
     {
      "who": "nico",
      "si": [
       "!bajas"
      ],
      "text": "¿Siempre se come así después de pelear?"
     },
     {
      "who": [
       "maidana",
       "noemi",
       "quiroga"
      ],
      "si": [
       "!bajas",
       "con:nico"
      ],
      "text": "Casi nunca. Aprovecha."
     },
     {
      "si": [
       "una_baja"
      ],
      "text": "{sillas}. Nadie la corre de su lugar."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "greta",
       "nico",
       "quiroga"
      ],
      "si": [
       "una_baja"
      ],
      "text": "{caidos}. Que alguien sirva su plato igual."
     },
     {
      "who": "maidana",
      "si": [
       "una_baja"
      ],
      "text": "Es la costumbre. Se sirve, y no se toca."
     },
     {
      "si": [
       "varias_bajas"
      ],
      "text": "{sillas}. Nadie toca la comida."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "greta",
       "nico",
       "quiroga"
      ],
      "si": [
       "varias_bajas"
      ],
      "text": "{caidos}. Quiero oír los nombres en voz alta, al menos una vez."
     },
     {
      "who": "maidana",
      "si": [
       "varias_bajas"
      ],
      "text": "Anotados. Todos."
     },
     {
      "who": [
       "robles",
       "dante",
       "clara"
      ],
      "si": [
       "bajas"
      ],
      "text": "Me dormí con esa gente a bordo. Nadie me dijo que no iba a volver a verla."
     },
     {
      "who": "nico",
      "si": [
       "varias_bajas"
      ],
      "text": "No tengo hambre."
     },
     {
      "who": "noemi",
      "si": [
       "varias_bajas",
       "con:nico"
      ],
      "text": "Come igual. Es una orden médica."
     },
     {
      "who": "maidana",
      "si": [
       "varias_bajas",
       "con:nico",
       "sin:noemi"
      ],
      "text": "Come igual, grumete. Ellos no te dejarían levantarte con el plato lleno."
     },
     {
      "who": "greta",
      "si": [
       "!sala:nave1",
       "!sala:nave2",
       "!sala:tunel"
      ],
      "text": "La sala trasera sellada y la de relevo en pie. La nave está entera. Por ahora."
     },
     {
      "who": [
       "nico",
       "maidana",
       "noemi",
       "quiroga"
      ],
      "si": [
       "!sala:nave1",
       "!sala:nave2",
       "!sala:tunel",
       "sin:greta"
      ],
      "text": "La sala trasera sellada y la de relevo en pie. La nave está entera."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "quiroga",
       "robles",
       "ibarra",
       "clara",
       "dante",
       "amparo"
      ],
      "si": [
       "sala:nave1",
       "!sala:nave2"
      ],
      "text": "Perdimos la sala trasera. Y el mamparo de babor quedó trabado: no cierra. Lo que hay del otro lado va a seguir entrando."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "quiroga",
       "robles",
       "ibarra",
       "clara",
       "dante",
       "amparo"
      ],
      "si": [
       "!sala:nave1",
       "sala:nave2",
       "dormidos"
      ],
      "text": "Perdimos la sala de relevo, con gente dormida adentro. Y el mamparo de estribor quedó trabado: no cierra."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "quiroga",
       "robles",
       "ibarra",
       "clara",
       "dante",
       "amparo"
      ],
      "si": [
       "!sala:nave1",
       "sala:nave2",
       "!dormidos"
      ],
      "text": "Perdimos la sala de relevo. Y el mamparo de estribor quedó trabado: no cierra."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "quiroga",
       "robles",
       "ibarra",
       "clara",
       "dante",
       "amparo"
      ],
      "si": [
       "sala:nave1",
       "sala:nave2"
      ],
      "text": "Perdimos la sala trasera y perdimos la de relevo. Hay dos mamparos trabados, uno a cada banda. Esta cubierta ya no se cierra del todo."
     },
     {
      "who": "maidana",
      "si": [
       "sala:nave1",
       "sala:nave2"
      ],
      "text": "Dos salas cedidas. En mi lista eso también se anota."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "maidana",
       "robles"
      ],
      "si": [
       "sala:tunel"
      ],
      "text": "De la antesala de la bodega no quedó nada. Ahora, entre esa puerta y el vacío, hay un solo mamparo."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "greta",
       "robles",
       "nico",
       "clara",
       "dante",
       "vera",
       "amparo",
       "ibarra"
      ],
      "si": [
       "antesala_muertos"
      ],
      "text": "{adentro}. Del otro lado del vidrio."
     },
     {
      "who": "quiroga",
      "si": [
       "antesala_muertos",
       "pudo",
       "!solo"
      ],
      "text": "Lo sé. Estaba ahí."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "quiroga",
       "robles",
       "ibarra",
       "clara",
       "dante",
       "amparo"
      ],
      "si": [
       "puerta_rota",
       "!solo"
      ],
      "text": "La puerta de la bodega quedó partida. La segunda aguanta. Nadie sabía que había una segunda."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "robles",
       "quiroga"
      ],
      "si": [
       "grietas_min:2",
       "!grietas_min:4"
      ],
      "text": "Y dejamos grietas sin sellar ahí abajo. Lo que entró por ellas ya encontró uno de los conductos de esta cubierta."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "robles",
       "quiroga"
      ],
      "si": [
       "grietas_min:4"
      ],
      "text": "Y dejamos grietas sin sellar ahí abajo. Lo que entró por ellas ya encontró los conductos de esta cubierta, los de las dos bandas."
     },
     {
      "who": [
       "noemi",
       "clara",
       "dante",
       "nico",
       "greta",
       "robles",
       "maidana",
       "amparo",
       "ibarra"
      ],
      "si": [
       "sala:nave2",
       "dormidos"
      ],
      "text": "Quedó gente dormida ahí adentro. ¿Alguien piensa volver por ella?"
     },
     {
      "who": "quiroga",
      "si": [
       "sala:nave2",
       "dormidos"
      ],
      "text": "Cuando haya con qué. Hoy no."
     },
     {
      "who": [
       "vera",
       "noemi",
       "amparo",
       "greta",
       "maidana",
       "robles",
       "nico",
       "dante",
       "clara",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "despensa_min:1"
      ],
      "text": "{despensa}: es lo que queda en la despensa. Lo que se sirva hoy no se sirve mañana."
     },
     {
      "who": [
       "vera",
       "noemi",
       "amparo",
       "greta",
       "maidana",
       "robles",
       "nico",
       "dante",
       "clara",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!despensa_min:1"
      ],
      "text": "La despensa está vacía. Hay agua caliente, y no mucho más."
     },
     {
      "elige": "racion",
      "titulo": "¿Cuánta comida se reparte?",
      "nota": "Quedan en la despensa: {despensa}. No se produce más.",
      "si": [
       "despensa_min:1"
      ],
      "opciones": [
       {
        "v": "entera",
        "name": "Ración entera",
        "si": [
         "despensa_min:2"
        ],
        "text": "Gasta dos cajas. Todos juegan este capítulo con 3 más de vida."
       },
       {
        "v": "media",
        "name": "Media ración",
        "text": "Gasta una caja. Todos empiezan con su vida de siempre.",
        "marca": true
       },
       {
        "v": "ayuno",
        "name": "Nada",
        "text": "No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán."
       }
      ]
     },
     {
      "who": "vera",
      "si": [
       "sirvio:entera"
      ],
      "text": "Platos llenos, entonces. Coman despacio."
     },
     {
      "who": "vera",
      "si": [
       "sirvio:media"
      ],
      "text": "Media ración. Alcanza para estar de pie."
     },
     {
      "who": "vera",
      "si": [
       "sirvio:ayuno"
      ],
      "text": "Hoy no se come. No lo hagamos costumbre."
     },
     {
      "who": [
       "maidana",
       "noemi",
       "dante",
       "greta",
       "nico",
       "robles",
       "ibarra",
       "amparo",
       "quiroga"
      ],
      "si": [
       "murio:clara",
       "con:vera"
      ],
      "text": "Vera. ¿Ya sabe usar el proyector de Clara?"
     },
     {
      "who": "vera",
      "si": [
       "murio:clara"
      ],
      "text": "Ayer alumbré la pared. Hoy, casi siempre, a quien apunto."
     },
     {
      "who": "quiroga",
      "si": [
       "!flag:corto",
       "!solo"
      ],
      "text": "Turno franco hasta el cambio de guardia. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:corto",
       "!solo"
      ],
      "text": "Turno franco, y más corto de lo que quisiera: con lo que perdimos, no hay tiempo para más. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Turno franco hasta el cambio de guardia. Me toca salir, y traer lo que pueda a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "ibarra",
       "amparo"
      ],
      "si": [
       "sin:quiroga",
       "!solo"
      ],
      "text": "Turno franco hasta el cambio de guardia. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene."
     },
     {
      "who": "noemi",
      "text": "Raciones, primero. En esta nave ya no crece nada: lo que no se junte hoy, no está."
     },
     {
      "who": "greta",
      "text": "El comedor y los depósitos están en cierre de emergencia desde el abordaje. Los cortes de los dos pasillos largos quedaron abiertos, y por ahí corren. Desde esta consola abro y cierro dos por turno. Un mamparo cerrado no lo pasa nadie: ni nosotros, ni ellos. Y la consola no me dice qué hay detrás: eso se sabe al abrir."
     },
     {
      "who": "greta",
      "text": "Y los que queden abiertos cuando termine el turno, abiertos se quedan. Por ahí va a seguir entrando lo que ande suelto."
     },
     {
      "who": "nico",
      "si": [
       "sin:greta"
      ],
      "text": "Greta me enseñó la consola de compuertas. No soy ella: una orden por turno. Los cortes de los dos pasillos largos quedaron abiertos. Un mamparo cerrado no lo pasa nadie, ni nosotros ni ellos. Y no se sabe qué hay detrás hasta abrirlo."
     },
     {
      "who": [
       "maidana",
       "noemi",
       "robles",
       "quiroga",
       "clara",
       "dante",
       "ibarra",
       "amparo"
      ],
      "si": [
       "sin:greta",
       "sin:nico"
      ],
      "text": "Nadie sabe manejar la consola. Cada compuerta habrá que moverla a mano, desde al lado."
     },
     {
      "who": "ibarra",
      "si": [
       "intruso:ibarra",
       "con:quiroga"
      ],
      "text": "Con permiso, capitán. Voy a revisar las guardias de proa. Sigan sin mí."
     },
     {
      "who": "quiroga",
      "si": [
       "intruso:ibarra"
      ],
      "text": "No tarde, Ibarra."
     },
     {
      "who": "ibarra",
      "si": [
       "intruso:ibarra",
       "sin:quiroga"
      ],
      "text": "Sigan sin mí. Revisé el camarote del capitán, y ahí estaba su tarjeta. Quiero saber qué puertas abría."
     },
     {
      "who": "@intruso",
      "si": [
       "intruso",
       "!intruso:ibarra"
      ],
      "text": "No tengo hambre. Voy a caminar un poco."
     },
     {
      "si": [
       "intruso"
      ],
      "text": "{intruso} se levanta de la mesa y sale del comedor."
     },
     {
      "fx": "mapa",
      "text": "La cubierta central. El comedor está cerrado. En los dos pasillos largos, con los cortes abiertos, se oye rascar."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo",
       "vera"
      ],
      "text": "Con el cierre de emergencia, nadie sabe en qué depósito quedó cada cosa. Habrá que abrir y mirar."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "nico",
       "quiroga"
      ],
      "si": [
       "!solo"
      ],
      "text": "Quien carga una caja no puede pelear. Que nadie salga solo."
     }
    ],
    "llegada": [
     {
      "fx": "pasillo",
      "text": "Pasillo de servicio de babor. Cerrado por orden del capitán desde el día de la salida."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "La tarjeta del capitán. Veinte años sin soltarla, y hoy la dejó en el abrigo mientras servían la sopa."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga"
      ],
      "text": "La tarjeta del capitán. Ya no la necesita. Yo sí."
     },
     {
      "who": "ibarra",
      "text": "Cuatro puertas que solo él abría. Si en esta nave hay respuestas, están detrás de alguna."
     },
     {
      "who": "clara",
      "si": [
       "intruso:clara"
      ],
      "text": "La tarjeta del capitán. Dicen que la radio dejó de responder sola. Quiero ver quién la hizo callar."
     },
     {
      "who": "dante",
      "si": [
       "intruso:dante"
      ],
      "text": "La tarjeta del capitán. En esta nave se muere por órdenes que nadie leyó. Yo quiero leerlas."
     },
     {
      "who": "nico",
      "si": [
       "intruso:nico"
      ],
      "text": "La tarjeta del capitán. No debería tenerla. Pero alguien tiene que mirar qué hay detrás de estas puertas."
     },
     {
      "who": "noemi",
      "si": [
       "intruso:noemi"
      ],
      "text": "La tarjeta del capitán. Llevo la cuenta de los muertos de esta nave. Quiero saber para qué."
     },
     {
      "who": "@intruso",
      "si": [
       "con:quiroga"
      ],
      "text": "Tengo hasta el cambio de guardia. Si para entonces no volví a la mesa, me van a echar en falta."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga"
      ],
      "text": "Tengo hasta el cambio de guardia. Y aquí adentro hay algo que se mueve."
     }
    ],
    "tarjeta": [
     {
      "who": "greta",
      "at": "consola",
      "text": "El registro de compuertas marca una apertura en el pasillo de servicio de babor. Con la tarjeta del capitán."
     },
     {
      "at": "consola",
      "text": "El capitán está en esta cubierta, lejos de babor. Solo Greta mira esa pantalla."
     },
     {
      "elige": "tarjeta",
      "titulo": "La tarjeta del capitán se usó donde el capitán no está",
      "nota": "Lo que Greta haga ahora cambia de qué lado queda.",
      "opciones": [
       {
        "v": "calla",
        "name": "Callar",
        "text": "Greta no dice nada y sigue esa tarjeta desde la consola: desde ahora puede abrirle y cerrarle compuertas a quien la lleva. El capitán no se entera. Greta pierde un punto de lealtad al capitán, y otro por cada compuerta que le abra.",
        "marca": true
       },
       {
        "v": "avisa",
        "name": "Avisar al capitán",
        "text": "El capitán anula la tarjeta: quien la lleva ya no abre nada más y tiene que volver. Greta gana lealtad al capitán, y al terminar el descanso el capitán decide qué hace con quien le robó."
       }
      ]
     },
     {
      "who": "greta",
      "si": [
       "dec:tarjeta=calla"
      ],
      "at": "consola",
      "text": "…Un error del registro. Lo dejo correr."
     },
     {
      "si": [
       "dec:tarjeta=calla"
      ],
      "at": "consola",
      "text": "Greta no borra el aviso. Lo pasa a su pantalla, donde nadie más mira."
     },
     {
      "who": "greta",
      "si": [
       "dec:tarjeta=avisa"
      ],
      "text": "Capitán. Alguien está usando su tarjeta en el pasillo de servicio de babor."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:tarjeta=avisa"
      ],
      "text": "…Anule esa tarjeta. Ahora."
     },
     {
      "who": "greta",
      "si": [
       "dec:tarjeta=avisa"
      ],
      "text": "Anulada."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "dec:tarjeta=avisa"
      ],
      "text": "¿Quién falta en esta mesa?"
     },
     {
      "si": [
       "dec:tarjeta=avisa"
      ],
      "text": "Nadie contesta. Todos miran la silla de {intruso}."
     }
    ],
    "tarjetaNico": [
     {
      "who": "nico",
      "at": "consola",
      "text": "Capitán… la consola dice que su tarjeta acaba de abrir una compuerta en el pasillo de servicio de babor. ¿No la tiene usted?"
     },
     {
      "who": "quiroga",
      "text": "…Anule esa tarjeta, grumete. Ahora."
     },
     {
      "who": "nico",
      "text": "Anulada. ¿Hice algo mal?"
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "text": "Tú no. Mira qué silla está vacía."
     },
     {
      "who": "noemi",
      "si": [
       "sin:maidana",
       "sin:robles",
       "!intruso:noemi"
      ],
      "text": "Tú no. Mira qué silla está vacía."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:maidana",
       "sin:robles",
       "sin:noemi"
      ],
      "text": "Usted no. Mire qué silla está vacía."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:maidana",
       "sin:robles",
       "intruso:noemi"
      ],
      "text": "Usted no. Mire qué silla está vacía."
     }
    ],
    "tarjetaMando": [
     {
      "who": [
       "greta",
       "nico"
      ],
      "at": "consola",
      "text": "La tarjeta del capitán abrió el pasillo de servicio de babor. Es {intruso}."
     },
     {
      "who": [
       "greta",
       "nico"
      ],
      "at": "consola",
      "text": "Lo sigo desde la consola: puedo abrirle y cerrarle compuertas ahí adentro."
     }
    ],
    "anulada": [
     {
      "fx": "pasillo",
      "who": "@intruso",
      "text": "La tarjeta ya no responde. La anularon… Ya lo saben."
     },
     {
      "who": "@intruso",
      "text": "Lo que haya visto hasta aquí es todo lo que me llevo. Hay que volver."
     }
    ],
    "prueba_radio": [
     {
      "text": "Registro de la radio de largo alcance. Último estado: «transmisor apagado desde el puente». La fecha es la del día de la salida."
     },
     {
      "who": "@intruso",
      "text": "No se rompió en el abordaje. La apagaron antes de zarpar. Y al puente llega una sola tarjeta: esta."
     },
     {
      "si": [
       "pudo"
      ],
      "text": "Más abajo, la última entrada: «Antesala de la bodega. Apertura al vacío ordenada desde el puente. Se cancela con la tarjeta del capitán. En espera… en espera… Sin respuesta»."
     },
     {
      "who": "@intruso",
      "si": [
       "pudo",
       "antesala_muertos"
      ],
      "text": "Esperó hasta el final. Esperaba esta tarjeta."
     },
     {
      "who": "@intruso",
      "si": [
       "pudo",
       "antesala_muertos"
      ],
      "text": "{adentro}. Del otro lado del vidrio. Y él la tenía en el bolsillo."
     },
     {
      "who": "@intruso",
      "si": [
       "pudo",
       "!antesala_muertos"
      ],
      "text": "Dijo que no se podía parar. Salimos todos, sí. Pero dijo que no se podía."
     }
    ],
    "prueba_cartas": [
     {
      "text": "Carta de navegación. El rumbo termina en un punto sin nombre: ni colonia, ni estación, ni baliza de puerto."
     },
     {
      "who": "@intruso",
      "text": "Once semanas de viaje hacia un lugar donde las cartas no ponen nada."
     }
    ],
    "prueba_manifiesto": [
     {
      "text": "Manifiesto de carga. Un solo bulto. Sin peso declarado, sin destinatario. Una sola instrucción: «mantener encendido»."
     },
     {
      "who": "@intruso",
      "text": "A una colonia no se le lleva algo que tiene que seguir encendido en la bodega."
     }
    ],
    "prueba_orden": [
     {
      "text": "La orden de zarpe, sellada. Faltan casi todas las hojas. En la que queda se lee: «la tripulación no será informada»."
     },
     {
      "text": "Y arriba, el nombre de la operación. Una sola palabra: CIMBEL."
     },
     {
      "who": "@intruso",
      "text": "No sé qué significa. Pero alguien la eligió con cuidado."
     }
    ],
    "retirada": [
     {
      "who": "@intruso",
      "si": [
       "!flag:descubierto",
       "con:quiroga",
       "pruebas_min:1"
      ],
      "text": "Suficiente. Si vuelvo a la mesa antes del cambio de guardia, esto no pasó."
     },
     {
      "who": "@intruso",
      "si": [
       "!flag:descubierto",
       "con:quiroga",
       "pruebas:0"
      ],
      "text": "No. Si el capitán tiene algo que contarnos, que lo cuente él. Vuelvo a la mesa."
     },
     {
      "who": "@intruso",
      "si": [
       "flag:descubierto",
       "pruebas_min:1"
      ],
      "text": "Vuelvo. Que me lo pregunten mirándome a la cara."
     },
     {
      "who": "@intruso",
      "si": [
       "flag:descubierto",
       "pruebas:0"
      ],
      "text": "Vuelvo sin haber leído nada. Que me lo pregunten mirándome a la cara."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga",
       "pruebas_min:1"
      ],
      "text": "Suficiente por hoy. Esto lo tiene que oír el resto."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga",
       "pruebas:0"
      ],
      "text": "Hoy no. Vuelvo con el resto."
     }
    ],
    "tarde": [
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "nico",
       "dante",
       "clara",
       "greta",
       "amparo",
       "vera"
      ],
      "si": [
       "con:quiroga"
      ],
      "text": "Cambio de guardia. Falta {intruso}."
     },
     {
      "who": "quiroga",
      "text": "…Y falta mi tarjeta."
     }
    ],
    "proyector": [
     {
      "who": "vera",
      "text": "Su proyector sigue encendido. Alguien tiene que sostenerlo."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Comedor"
     },
     {
      "si": [
       "!flag:temprano"
      ],
      "text": "Cambio de guardia. Termina el turno franco."
     },
     {
      "si": [
       "flag:temprano"
      ],
      "text": "Está todo en su lugar, y todavía queda tiempo. El turno franco termina antes."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "greta",
       "nico",
       "dante",
       "clara",
       "quiroga"
      ],
      "si": [
       "!cajas:0"
      ],
      "text": "{cajas} en el comedor."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "greta",
       "nico",
       "dante",
       "clara",
       "quiroga"
      ],
      "si": [
       "cajas:0"
      ],
      "text": "No trajimos nada. Ni una caja."
     },
     {
      "who": "vera",
      "si": [
       "trajo:raciones"
      ],
      "text": "Las raciones, a la despensa. Con esto tenemos {despensa}."
     },
     {
      "who": "vera",
      "si": [
       "!trajo:raciones",
       "despensa_min:1"
      ],
      "text": "Nadie trajo raciones. En la despensa hay {despensa}."
     },
     {
      "who": "vera",
      "si": [
       "!trajo:raciones",
       "!despensa_min:1"
      ],
      "text": "Nadie trajo raciones. Y la despensa está vacía."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "greta",
       "dante",
       "nico",
       "robles",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:vera",
       "trajo:raciones"
      ],
      "text": "Las raciones, a la despensa. Con esto hay {despensa}. Y falta quien lleve la cuenta."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "greta",
       "dante",
       "nico",
       "robles",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:vera",
       "!trajo:raciones"
      ],
      "text": "Nadie trajo raciones. Y Vera era la única que sabía estirar las que quedan."
     },
     {
      "who": "noemi",
      "cara": "alegre",
      "si": [
       "trajo:botiquin"
      ],
      "text": "Hay botiquín. Aunque yo esté para curar, cada uno va a llevar su dosis."
     },
     {
      "who": [
       "maidana",
       "robles",
       "nico",
       "dante",
       "clara",
       "quiroga"
      ],
      "si": [
       "trajo:botiquin",
       "sin:noemi",
       "sin:amparo"
      ],
      "text": "Hay botiquín. Sin médica, es lo único que tenemos."
     },
     {
      "who": "amparo",
      "si": [
       "trajo:botiquin"
      ],
      "text": "Hay botiquín. Trae instrucciones. Las leí dos veces. Igual, que cada uno lleve su dosis, por si no me acuerdo."
     },
     {
      "who": [
       "greta",
       "nico"
      ],
      "si": [
       "!abiertas",
       "!sala:nave1",
       "!sala:nave2"
      ],
      "text": "Todos los mamparos cerrados. Esta cubierta queda limpia."
     },
     {
      "who": [
       "greta",
       "nico"
      ],
      "si": [
       "!abiertas",
       "sala:nave1"
      ],
      "text": "Cerré todo lo que cierra. Lo trabado, trabado queda."
     },
     {
      "who": [
       "greta",
       "nico"
      ],
      "si": [
       "!abiertas",
       "!sala:nave1",
       "sala:nave2"
      ],
      "text": "Cerré todo lo que cierra. Lo trabado, trabado queda."
     },
     {
      "who": [
       "greta",
       "nico"
      ],
      "si": [
       "abiertas"
      ],
      "text": "Quedaron {abiertas} sin cerrar. Por ahí va a seguir entrando lo que ande suelto."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "quiroga"
      ],
      "si": [
       "abiertas",
       "sin:greta",
       "sin:nico"
      ],
      "text": "Quedaron {abiertas} sin cerrar. Por ahí va a seguir entrando lo que ande suelto."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "nico",
       "greta",
       "dante",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:cayo",
       "intruso:ibarra",
       "con:quiroga"
      ],
      "text": "{intruso} no volvió. Dijo adónde iba, y ahí no está."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "nico",
       "greta",
       "dante",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:cayo",
       "!intruso:ibarra"
      ],
      "text": "{intruso} no volvió. Dijo que iba a caminar un poco."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "robles",
       "nico",
       "greta",
       "dante",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:cayo",
       "intruso:ibarra",
       "sin:quiroga"
      ],
      "text": "{intruso} no volvió. Iba a abrir las puertas del capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:cayo",
       "!flag:descubierto"
      ],
      "text": "Mañana se revisa la nave. Hoy, a sus puestos."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:cayo",
       "flag:descubierto"
      ],
      "text": "Sé dónde está. Y sé con qué tarjeta entró."
     },
     {
      "si": [
       "flag:retirado",
       "!flag:descubierto",
       "con:quiroga"
      ],
      "text": "{intruso} vuelve a su silla. Nadie pregunta."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:retirado",
       "!flag:descubierto",
       "intruso:ibarra"
      ],
      "text": "Llega tarde, Ibarra."
     },
     {
      "who": "ibarra",
      "si": [
       "flag:retirado",
       "!flag:descubierto",
       "con:quiroga"
      ],
      "text": "Las guardias de proa, capitán. Sin novedad."
     },
     {
      "si": [
       "flag:retirado",
       "!flag:descubierto",
       "con:quiroga",
       "pruebas_min:2"
      ],
      "text": "{intruso} no dice una palabra. Mira al capitán como si lo viera por primera vez."
     },
     {
      "si": [
       "flag:retirado",
       "!flag:descubierto",
       "con:quiroga",
       "pruebas:0"
      ],
      "text": "{intruso} se queda con los demás. No hace preguntas."
     },
     {
      "si": [
       "flag:retirado",
       "!flag:descubierto",
       "con:quiroga",
       "pruebas_min:1",
       "dec:tarjeta=calla"
      ],
      "text": "Desde la consola, Greta lo mira a él. Los dos saben."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga",
       "pruebas_min:1"
      ],
      "text": "Abrí las puertas del capitán. Leí {npruebas}. Lo que dicen lo tienen que leer todos."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga",
       "pruebas:0"
      ],
      "text": "Abrí las puertas del capitán y no llegué a leer nada. Hay que volver."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga"
      ],
      "text": "También probé la de la bodega. Con la tarjeta no alcanza, pide algo más, y no sé qué es."
     },
     {
      "who": "maidana",
      "si": [
       "sin:quiroga",
       "intruso",
       "pruebas_min:1"
      ],
      "text": "El capitán tenía sus razones. Las tenía."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:descubierto",
       "!flag:cayo"
      ],
      "text": "Mi tarjeta, {intruso}."
     },
     {
      "who": "@intruso",
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "pruebas_min:1"
      ],
      "text": "Su tarjeta, capitán. Y sus puertas. Leí {npruebas}. ¿Quiere que cuente lo que dicen, o lo cuenta usted?"
     },
     {
      "who": "@intruso",
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "pruebas:0"
      ],
      "text": "Su tarjeta, capitán. No llegué a leer nada. Pero ahora sé que hay algo que leer."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "!flag:cayo"
      ],
      "text": "Eso es traición a las órdenes, capitán."
     },
     {
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "!flag:cayo",
       "!prestigio_alto"
      ],
      "text": "El capitán mira la mesa. Nadie se mueve para respaldarlo."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:descubierto",
       "!flag:cayo",
       "!prestigio_alto"
      ],
      "text": "…Devuélvala. Y que no se repita."
     },
     {
      "who": "@intruso",
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "!prestigio_alto"
      ],
      "text": "No va a hacer falta repetirlo."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "!flag:cayo",
       "!prestigio_alto"
      ],
      "text": "Capitán… lo vieron todos."
     },
     {
      "si": [
       "flag:descubierto",
       "con:quiroga",
       "!flag:cayo",
       "prestigio_alto"
      ],
      "elige": "juicio",
      "titulo": "¿Qué hace el capitán con quien le robó la tarjeta?",
      "nota": "El capitán conserva su prestigio: la tripulación va a acatar lo que decida. Cualquier salida le cuesta algo.",
      "opciones": [
       {
        "v": "nada",
        "name": "Dejarlo pasar",
        "text": "Una amonestación delante de todos, y sigue en su puesto. El capitán pierde prestigio: la tripulación vio que se lo puede desobedecer.",
        "marca": true
       },
       {
        "v": "preso",
        "name": "Encerrarlo",
        "text": "Traidor a las órdenes: queda prisionero en el calabozo. La tripulación lo pierde hasta que alguien lo saque de ahí, y quienes confiaban en él le pierden lealtad al capitán."
       },
       {
        "v": "espacio",
        "name": "Lanzarlo al espacio",
        "text": "La pena del reglamento para un motín. Muere, y con él lo que averiguó. Nadie vuelve a robarle al capitán, y casi toda la tripulación le pierde lealtad."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "dec:juicio=nada"
      ],
      "text": "Devuelva la tarjeta. Queda amonestado, delante de todos. La próxima vez no habrá mesa."
     },
     {
      "who": "@intruso",
      "si": [
       "dec:juicio=nada"
      ],
      "text": "A la orden."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "dec:juicio=nada"
      ],
      "text": "Capitán… con respeto: lo vieron todos."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:juicio=preso",
       "con:maidana"
      ],
      "text": "Maidana. Al calabozo. Queda relevado de su puesto por traición a las órdenes."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:juicio=preso",
       "sin:maidana"
      ],
      "text": "Al calabozo. Queda relevado de su puesto por traición a las órdenes."
     },
     {
      "who": "maidana",
      "si": [
       "dec:juicio=preso"
      ],
      "text": "A la orden."
     },
     {
      "who": "@intruso",
      "si": [
       "dec:juicio=preso",
       "pruebas_min:1"
      ],
      "text": "Pregúntenle por la radio. Pregúntenle adónde vamos."
     },
     {
      "who": "@intruso",
      "si": [
       "dec:juicio=preso",
       "pruebas:0"
      ],
      "text": "Pregúntenle qué guarda detrás de esas puertas."
     },
     {
      "who": "noemi",
      "si": [
       "dec:juicio=preso"
      ],
      "text": "Nos quedan pocas manos, capitán. Acaba de encerrar dos."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:juicio=espacio"
      ],
      "text": "El reglamento tiene una sola pena para esto. Esclusa de babor."
     },
     {
      "who": "noemi",
      "si": [
       "dec:juicio=espacio"
      ],
      "text": "No. Capitán, no."
     },
     {
      "who": "maidana",
      "si": [
       "dec:juicio=espacio"
      ],
      "text": "…A la orden."
     },
     {
      "who": "@intruso",
      "si": [
       "dec:juicio=espacio",
       "pruebas_min:1"
      ],
      "text": "Pregúntenle adónde vamos. Pregúntenselo todos los días."
     },
     {
      "who": "@intruso",
      "si": [
       "dec:juicio=espacio",
       "pruebas:0"
      ],
      "text": "Si me mata por abrir una puerta, piensen qué hay detrás."
     },
     {
      "fx": "esclusa",
      "si": [
       "dec:juicio=espacio"
      ],
      "text": "La esclusa de babor se abre una vez y se cierra. En el comedor nadie habla."
     },
     {
      "who": [
       "nico",
       "clara",
       "dante",
       "noemi"
      ],
      "si": [
       "dec:juicio=espacio",
       "intruso:ibarra"
      ],
      "text": "Era su primer oficial."
     },
     {
      "who": "greta",
      "si": [
       "dec:juicio=espacio",
       "dec:tarjeta=avisa"
      ],
      "text": "Yo di el aviso. No pensé que…"
     },
     {
      "who": "quiroga",
      "si": [
       "dec:juicio=espacio"
      ],
      "text": "Ahora lo saben. A sus puestos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!dec:juicio=espacio",
       "!solo"
      ],
      "text": "Se terminó el descanso. A sus puestos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "greta",
       "clara",
       "dante",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Se terminó el descanso."
     }
    ]
   },
   "tropa": [
    {
     "id": "amparo",
     "protocolo": false,
     "sin": "noemi"
    },
    {
     "id": "robles",
     "protocolo": true
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    }
   ],
   "charlas": [
    {
     "id": "capitan_nico",
     "entre": [
      "quiroga",
      "nico"
     ],
     "titulo": "El capitán y el grumete",
     "efecto": [
      {
       "si": "murio:dante",
       "xp": 15
      },
      {
       "xp": 15,
       "lealtad": {
        "nico": 1
       },
       "por": "El capitán lo sentó a su mesa y conversó con él"
      }
     ],
     "lineas": [
      {
       "who": "quiroga",
       "text": "Grumete. Se sienta como si fuera a pedir permiso para comer."
      },
      {
       "who": "nico",
       "text": "Es la primera vez que como en esta mesa, capitán."
      },
      {
       "who": "quiroga",
       "si": [
        "!murio:dante"
       ],
       "text": "Su hermano se enroló para cuidarlo. Por lo que vi en la sala trasera, va a terminar siendo al revés."
      },
      {
       "who": "nico",
       "si": [
        "!murio:dante"
       ],
       "text": "¿Puedo preguntarle qué hay en la colonia, capitán?"
      },
      {
       "who": "quiroga",
       "si": [
        "!murio:dante"
       ],
       "text": "Puede preguntar. Coma."
      },
      {
       "who": "nico",
       "si": [
        "murio:dante"
       ],
       "text": "Usted dio la orden."
      },
      {
       "who": "quiroga",
       "si": [
        "murio:dante"
       ],
       "text": "La di. No le pido que me perdone. Le pido que siga vivo."
      },
      {
       "si": [
        "murio:dante"
       ],
       "text": "Nico no contesta. Tampoco se levanta."
      }
     ]
    },
    {
     "id": "capitan_maidana",
     "entre": [
      "quiroga",
      "maidana"
     ],
     "titulo": "El capitán y el artillero",
     "efecto": {
      "xp": 15,
      "lealtad": {
       "maidana": 1
      },
      "por": "El capitán le dijo cuánto vale la carga"
     },
     "lineas": [
      {
       "who": "maidana",
       "text": "Dos abordajes antes de este, capitán. En ninguno hubo sopa después."
      },
      {
       "who": "quiroga",
       "text": "En ninguno llevábamos esta carga."
      },
      {
       "who": "maidana",
       "si": [
        "bajas"
       ],
       "text": "No pregunto qué es. Pregunto si vale los nombres de mi lista."
      },
      {
       "who": "maidana",
       "si": [
        "!bajas"
       ],
       "text": "No pregunto qué es. Pregunto si vale lo que va a costar."
      },
      {
       "who": "quiroga",
       "text": "Vale más que esta nave. Es todo lo que puedo decirle."
      },
      {
       "who": "maidana",
       "text": "Me alcanza."
      }
     ]
    },
    {
     "id": "noemi_capitan",
     "entre": [
      "noemi",
      "quiroga"
     ],
     "titulo": "La médica y el capitán",
     "efecto": [
      {
       "si": "bajas",
       "xp": 15,
       "lealtad": {
        "noemi": -1
       },
       "por": "Le preguntó al capitán cuántos muertos más, y no contestó"
      },
      {
       "xp": 15
      }
     ],
     "lineas": [
      {
       "who": "noemi",
       "si": [
        "bajas"
       ],
       "text": "Llevo la cuenta, capitán. {caidos}. Necesito saber cuántos más entran en su orden."
      },
      {
       "who": "noemi",
       "si": [
        "!bajas"
       ],
       "text": "Nadie en mi lista todavía, capitán. Quiero que siga así. ¿Cuánto falta, de verdad?"
      },
      {
       "who": "quiroga",
       "text": "Once semanas."
      },
      {
       "who": "noemi",
       "text": "Eso es cuánto falta de viaje. Yo pregunto cuánto falta de esto."
      },
      {
       "who": "quiroga",
       "text": "…Coma, doctora."
      }
     ]
    },
    {
     "id": "noemi_nico",
     "entre": [
      "noemi",
      "nico"
     ],
     "titulo": "La médica y el grumete",
     "efecto": {
      "xp": 15
     },
     "lineas": [
      {
       "who": "noemi",
       "cara": "alegre",
       "text": "Muéstrame ese brazo. …Un rasguño. Tuviste suerte."
      },
      {
       "who": "nico",
       "text": "No fue suerte. Me moví rápido."
      },
      {
       "who": "noemi",
       "text": "Entonces muévete así siempre. No quiero aprender cuánto pesas."
      },
      {
       "who": "nico",
       "text": "¿Cuánto falta para la colonia? De verdad."
      },
      {
       "who": "noemi",
       "si": [
        "murio:quiroga"
       ],
       "text": "Once semanas, decía el capitán. Yo cuento en vendas, y las vendas no alcanzan para once semanas."
      },
      {
       "who": "noemi",
       "si": [
        "!murio:quiroga"
       ],
       "text": "Once semanas, dice el capitán. Yo cuento en vendas, y las vendas no alcanzan para once semanas."
      }
     ]
    },
    {
     "id": "amparo_nico",
     "entre": [
      "amparo",
      "nico"
     ],
     "titulo": "La del botiquín y el grumete",
     "efecto": {
      "xp": 15
     },
     "lineas": [
      {
       "who": "amparo",
       "text": "Muéstrame esa mano. A ver. …Esto lo sé. Esto lo dieron el primer día."
      },
      {
       "who": "nico",
       "text": "¿Y el segundo día qué daban?"
      },
      {
       "who": "amparo",
       "text": "Huesos, creo. No te rompas ninguno hasta que lleguemos."
      },
      {
       "who": "nico",
       "si": [
        "murio:greta"
       ],
       "text": "Mi primera soldadura se abrió a la hora. La segunda, no."
      },
      {
       "who": "nico",
       "si": [
        "!murio:greta"
       ],
       "text": "A mí tampoco me enseñaron a usar la espada. El primer día casi me corto solo."
      },
      {
       "who": "amparo",
       "text": "¿Me estás dando ánimos? Gracias. Me tiemblan las manos, pero después. Mientras coso, no."
      }
     ]
    },
    {
     "id": "maidana_robles",
     "entre": [
      "maidana",
      "robles"
     ],
     "titulo": "El artillero y el teniente",
     "efecto": {
      "xp": 15,
      "lealtad": {
       "robles": 1
      },
      "por": "Maidana le dijo a quién se obedece en esta nave"
     },
     "lineas": [
      {
       "who": "robles",
       "text": "Artillero. Me dormí con una tripulación y desperté con otra. ¿A quién se obedece en esta nave?"
      },
      {
       "who": "maidana",
       "si": [
        "!murio:quiroga"
       ],
       "text": "Al capitán. Mientras haya capitán, no hay más pregunta."
      },
      {
       "who": "robles",
       "si": [
        "!murio:quiroga"
       ],
       "text": "El reglamento dice lo mismo. Pero el reglamento no dice nada de un enjambre."
      },
      {
       "who": "maidana",
       "si": [
        "!murio:quiroga"
       ],
       "text": "El enjambre no cambia quién manda. Cambia cuánto dura."
      },
      {
       "who": "maidana",
       "si": [
        "murio:quiroga"
       ],
       "text": "Al capitán. Está muerto, y la orden sigue en pie: la carga llega a destino."
      },
      {
       "who": "robles",
       "si": [
        "murio:quiroga"
       ],
       "text": "El reglamento no dice nada de obedecer a un muerto."
      },
      {
       "who": "maidana",
       "si": [
        "murio:quiroga"
       ],
       "text": "El reglamento tampoco dice nada de un enjambre."
      }
     ]
    },
    {
     "id": "dante_nico",
     "entre": [
      "dante",
      "nico"
     ],
     "titulo": "Los hermanos",
     "efecto": {
      "xp": 20
     },
     "lineas": [
      {
       "who": "dante",
       "text": "Te dije que te quedaras en el puerto."
      },
      {
       "who": "nico",
       "text": "Y tú te subiste igual."
      },
      {
       "who": "dante",
       "text": "Yo me subí porque tú te subiste. …Come. Estás más flaco."
      },
      {
       "who": "nico",
       "text": "Maté a uno, Dante. Con la espada."
      },
      {
       "who": "dante",
       "text": "Lo sé. Ya me lo contaron. No lo cuentes más: se te va a notar que tuviste miedo."
      },
      {
       "who": "nico",
       "text": "Tuve miedo."
      },
      {
       "who": "dante",
       "text": "Bien. Yo también."
      }
     ]
    },
    {
     "id": "clara_noemi",
     "entre": [
      "clara",
      "noemi"
     ],
     "titulo": "La operadora y la médica",
     "efecto": {
      "xp": 15,
      "lealtad": {
       "noemi": -1
      },
      "por": "Clara le contó que la radio funcionaba"
     },
     "lineas": [
      {
       "who": "clara",
       "si": [
        "bajas"
       ],
       "text": "Doctora. ¿La lista de bajas se transmitió a algún puerto?"
      },
      {
       "who": "clara",
       "si": [
        "!bajas"
       ],
       "text": "Doctora. ¿Alguien avisó a algún puerto de que nos abordaron?"
      },
      {
       "who": "noemi",
       "si": [
        "!murio:quiroga"
       ],
       "text": "La radio de largo alcance no responde. Eso dice el capitán."
      },
      {
       "who": "noemi",
       "si": [
        "murio:quiroga"
       ],
       "text": "La radio de largo alcance no responde. Eso decía el capitán."
      },
      {
       "who": "clara",
       "text": "Yo me dormí con esa radio encendida. Funcionaba."
      },
      {
       "who": "noemi",
       "text": "…¿Qué estás diciendo?"
      },
      {
       "who": "clara",
       "text": "Todavía nada. Que quiero verla."
      }
     ]
    },
    {
     "id": "clara_capitan",
     "entre": [
      "clara",
      "quiroga"
     ],
     "titulo": "La operadora y el capitán",
     "efecto": {
      "xp": 15,
      "lealtad": {
       "clara": -1
      },
      "por": "El capitán no la dejó entrar al cuarto de radio"
     },
     "lineas": [
      {
       "who": "clara",
       "text": "Capitán. Solicito acceso al cuarto de radio."
      },
      {
       "who": "quiroga",
       "text": "Denegado. Está sellado desde el abordaje."
      },
      {
       "who": "clara",
       "text": "Soy la operadora. Es mi puesto."
      },
      {
       "who": "quiroga",
       "text": "Su puesto, hoy, es esa silla. Coma."
      }
     ]
    },
    {
     "id": "robles_capitan",
     "entre": [
      "robles",
      "quiroga"
     ],
     "titulo": "El teniente y el capitán",
     "efecto": {
      "xp": 15,
      "lealtad": {
       "robles": 1
      },
      "por": "El capitán le habló claro de la tropa y de la misión"
     },
     "lineas": [
      {
       "who": "robles",
       "text": "Capitán. Teniente Robles, a sus órdenes. Solicito el estado de la tropa."
      },
      {
       "who": "quiroga",
       "si": [
        "!murio:dante",
        "!murio:nico"
       ],
       "text": "La tropa son usted y el infante. Y un grumete con una espada."
      },
      {
       "who": "quiroga",
       "si": [
        "!murio:dante",
        "murio:nico"
       ],
       "text": "La tropa son usted y el infante."
      },
      {
       "who": "quiroga",
       "si": [
        "murio:dante"
       ],
       "text": "La tropa es usted, teniente."
      },
      {
       "who": "robles",
       "text": "Entendido. ¿Y la misión?"
      },
      {
       "who": "quiroga",
       "text": "Entregar la carga. No cambió."
      },
      {
       "who": "robles",
       "text": "Entonces yo tampoco."
      }
     ]
    },
    {
     "id": "maidana_dante",
     "entre": [
      "maidana",
      "dante"
     ],
     "titulo": "El artillero y el infante",
     "efecto": {
      "xp": 15
     },
     "lineas": [
      {
       "who": "maidana",
       "text": "Infante. Mi lanza atraviesa a dos en fila. No se me ponga delante."
      },
      {
       "who": "dante",
       "text": "Con esta coraza, delante es donde voy."
      },
      {
       "who": "maidana",
       "text": "Entonces no se ponga en la línea. Se lo digo una vez, con sopa. La próxima se lo digo con la lanza."
      },
      {
       "who": "dante",
       "text": "…Me cae bien, artillero."
      }
     ]
    }
   ],
   "descanso": {
    "turnos": 20,
    "menos": 2,
    "min": 10,
    "tunel": 10
   },
   "consola": [
    "greta",
    "nico"
   ],
   "intruso": {
    "quien": [
     "ibarra",
     "clara",
     "dante",
     "nico",
     "noemi"
    ],
    "llega": 3
   },
   "capitan": "quiroga",
   "tarjeta": {
    "decide": [
     "greta"
    ],
    "avisa": {
     "lealtad": {
      "greta": 1
     },
     "por": "Avisó que alguien usaba la tarjeta del capitán"
    },
    "calla": {
     "lealtad": {
      "greta": -1
     },
     "por": "Vio la tarjeta del capitán en uso y no dijo nada"
    }
   },
   "juicio": {
    "prestigio": 0,
    "nada": {
     "prestigio": -1
    },
    "preso": {
     "lealtad": {
      "noemi": -1,
      "clara": -1,
      "nico": -1
     },
     "por": "El capitán encerró a {intruso}"
    },
    "espacio": {
     "lealtad": {
      "maidana": 0,
      "robles": -1,
      "resto": -2
     },
     "por": "El capitán lanzó a {intruso} al espacio"
    }
   },
   "terminales": [
    {
     "id": "radio",
     "nombre": "Registro de la radio"
    },
    {
     "id": "cartas",
     "nombre": "Carta de navegación"
    },
    {
     "id": "manifiesto",
     "nombre": "Manifiesto de carga"
    },
    {
     "id": "orden",
     "nombre": "Orden de zarpe"
    }
   ],
   "cajas": {
    "raciones": {
     "nombre": "Raciones",
     "texto": "Cada caja va a la despensa. Es lo que se reparte antes de cada capítulo: una ración entera gasta dos, y media ración, una. Sin nada que repartir, todos empiezan con 4 de vida menos.",
     "hay": 2
    },
    "botiquin": {
     "nombre": "Botiquín",
     "texto": "Por cada caja, cada tripulante lleva una dosis de adrenalina en el capítulo que sigue, haya o no médica a bordo.",
     "hay": 2
    },
    "celulas": {
     "nombre": "Células",
     "texto": "Por cada caja, las armas de la tripulación hacen 1 más de daño en el capítulo que sigue.",
     "hay": 2
    },
    "chapas": {
     "nombre": "Chapas",
     "texto": "Cada caja es un parche: en el capítulo que sigue, una abertura que lleve varios turnos de soplete se cierra en uno solo.",
     "hay": 2
    }
   },
   "despensa": {
    "cajas": 4
   },
   "compuertas": 16,
   "voces": [
    "vera"
   ],
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": true
   }
  },
  {
   "id": "casco",
   "numero": 6,
   "titulo": "El mismo cable",
   "lugar": "Casco exterior",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "noemi",
    "greta",
    "nico"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Esclusa de servicio"
     },
     {
      "text": "Esclusa de servicio. Detrás de esa puerta no hay aire, ni peso, ni paredes."
     },
     {
      "who": "greta",
      "text": "Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro la soldadura no prende: el frío la parte. Hay que hacerlo por afuera."
     },
     {
      "who": "nico",
      "si": [
       "sin:greta"
      ],
      "text": "Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro la soldadura no prende. Greta habría dicho que hay que hacerlo por afuera."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "clara",
       "dante",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:greta",
       "sin:nico",
       "!flag:solo"
      ],
      "text": "Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro no hay cómo cerrarlas. Y no queda nadie que sepa soldar: que cada uno lleve la espuma de su traje, la de los pinchazos."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "clara",
       "dante",
       "amparo",
       "ibarra",
       "quiroga",
       "vera"
      ],
      "si": [
       "sin:greta",
       "sin:nico",
       "flag:solo"
      ],
      "text": "Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro no hay cómo cerrarlas. Y no queda nadie que sepa soldar. Llevo la espuma del traje, la de los pinchazos."
     },
     {
      "who": "quiroga",
      "si": [
       "!flag:solo"
      ],
      "text": "Salimos, cerramos las dos y volvemos. Nadie se queda mirando el paisaje."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "sin:quiroga",
       "!flag:solo"
      ],
      "text": "Salimos, cerramos las dos y volvemos."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!preso:ibarra"
      ],
      "text": "La bodega. Siempre la bodega, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "preso:ibarra"
      ],
      "text": "Ibarra sale con nosotros. Hacen falta manos."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "nico"
      ],
      "si": [
       "preso:ibarra",
       "con:quiroga"
      ],
      "text": "¿Y si intenta algo, capitán?"
     },
     {
      "who": "quiroga",
      "si": [
       "preso:ibarra"
      ],
      "text": "Va atado conmigo."
     },
     {
      "who": "ibarra",
      "si": [
       "preso:ibarra",
       "con:quiroga"
      ],
      "text": "Del calabozo al vacío. Va mejorando el alojamiento."
     },
     {
      "who": [
       "vera",
       "noemi",
       "amparo",
       "greta",
       "maidana",
       "robles",
       "nico",
       "dante",
       "clara",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "despensa_min:1"
      ],
      "text": "{despensa} en la despensa. Con el traje puesto se come antes, o no se come."
     },
     {
      "who": [
       "vera",
       "noemi",
       "amparo",
       "greta",
       "maidana",
       "robles",
       "nico",
       "dante",
       "clara",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!despensa_min:1"
      ],
      "text": "La despensa está vacía. Hoy se sale con el estómago como esté."
     },
     {
      "elige": "racion",
      "titulo": "¿Cuánta comida se reparte?",
      "nota": "Quedan en la despensa: {despensa}. No se produce más.",
      "si": [
       "despensa_min:1"
      ],
      "opciones": [
       {
        "v": "entera",
        "name": "Ración entera",
        "si": [
         "despensa_min:2"
        ],
        "text": "Gasta dos cajas. Todos juegan este capítulo con 3 más de vida."
       },
       {
        "v": "media",
        "name": "Media ración",
        "text": "Gasta una caja. Todos empiezan con su vida de siempre.",
        "marca": true
       },
       {
        "v": "ayuno",
        "name": "Nada",
        "text": "No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán."
       }
      ]
     },
     {
      "who": [
       "robles",
       "greta",
       "maidana",
       "dante",
       "noemi",
       "clara",
       "nico",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!flag:solo"
      ],
      "text": "De a dos, y atados. Afuera no hay peso: un golpe levanta a cualquiera de la chapa y ya no hay con qué frenar. Mientras el otro tenga los pies en la nave, el cable aguanta. Si salen los dos, se pierden los dos."
     },
     {
      "who": [
       "greta",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!flag:solo"
      ],
      "text": "Y el cable da para siete pasos, no más. Adonde va uno, va el otro: si a uno lo sacan de la nave, el tirón arrastra al que queda. Que no esté parado en el borde."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "noemi",
       "greta",
       "clara",
       "nico",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "impares",
       "!flag:solo"
      ],
      "text": "Somos impares: uno sale sin cable. Que sea alguien que sepa quedarse de pie, porque a ese no lo trae nadie."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:solo",
       "sin:vera"
      ],
      "text": "Al casco no se sale de a uno: alguien tiene que sostener el cable. Y no queda nadie."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:solo",
       "con:vera",
       "murio:clara"
      ],
      "text": "Al casco no se sale de a uno: alguien tiene que sostener el cable. Y no queda nadie."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:solo",
       "con:vera",
       "!murio:clara"
      ],
      "text": "Al casco no se sale de a uno: alguien tiene que sostener el cable. Y Vera hace falta aquí, para abrir la esclusa."
     },
     {
      "si": [
       "flag:solo",
       "!sala:tunel"
      ],
      "text": "El carro de la cosecha sigue en la antesala de la bodega, donde quedó. Ya no hay nada que cosechar."
     },
     {
      "si": [
       "flag:solo",
       "sala:tunel"
      ],
      "text": "El carro de la cosecha se fue al vacío con la antesala. En el taller quedaron sus repuestos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:solo"
      ],
      "text": "Cuatro ruedas, una batería, un cabrestante. Con eso se puede armar algo que tire de un cable."
     },
     {
      "fx": "telon",
      "lugar": "Taller",
      "si": [
       "flag:solo"
      ]
     },
     {
      "si": [
       "flag:solo",
       "!sala:tunel"
      ],
      "text": "Lo desarma en el piso del taller. Unas horas después, eso anda solo. Tiene el faro torcido, un gancho en la punta de un caño y una mochila de espuma atada atrás."
     },
     {
      "si": [
       "flag:solo",
       "sala:tunel"
      ],
      "text": "Unas horas después, eso anda solo. Tiene el faro torcido, un gancho en la punta de un caño y una mochila de espuma atada atrás."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:solo"
      ],
      "text": "Si quedara alguien más, no haría falta. Anda despacio, pero tira fuerte. Si un golpe me saca de la nave, más vale que esté cerca."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "flag:solo"
      ],
      "text": "Y que cargue la otra mochila. Yo llevo la mía, y cuando se vacíe, la lleno con esa."
     },
     {
      "fx": "telon",
      "lugar": "Esclusa de servicio",
      "si": [
       "flag:solo"
      ]
     },
     {
      "who": "clara",
      "text": "Yo llevo la espuma de sellado. Sirve para las grietas. Y para hacer una pared, si a alguien le hace falta una pared."
     },
     {
      "who": "vera",
      "si": [
       "murio:clara"
      ],
      "text": "La espuma la llevo yo. Clara me enseñó a no apuntar a la gente."
     },
     {
      "who": "quiroga",
      "si": [
       "contra:ibarra",
       "flag:descubierto",
       "!preso:ibarra"
      ],
      "text": "Ibarra, conmigo. Quiero saber siempre dónde está."
     },
     {
      "who": "ibarra",
      "si": [
       "contra:ibarra",
       "flag:descubierto",
       "!preso:ibarra"
      ],
      "text": "Yo también quiero saber siempre dónde está usted, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "contra:ibarra",
       "!flag:descubierto",
       "!preso:ibarra"
      ],
      "text": "Ibarra, conmigo. El mismo cable."
     },
     {
      "who": "ibarra",
      "si": [
       "contra:ibarra",
       "!flag:descubierto",
       "!preso:ibarra"
      ],
      "text": "Como en los viejos tiempos, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "!contra:ibarra",
       "contra"
      ],
      "text": "{contra}, conmigo. El mismo cable."
     },
     {
      "who": "@contra",
      "si": [
       "!contra:ibarra",
       "murio:ibarra"
      ],
      "text": "Ese era el lugar de Ibarra, capitán."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "sin:quiroga",
       "!flag:solo"
      ],
      "text": "El capitán no está, y las grietas siguen ahí. Las cerramos igual. Cada uno con su pareja."
     },
     {
      "elige": "parejas",
      "parejas": true,
      "titulo": "¿Quién va atado con quién?",
      "nota": "Quien sale despedido no se pierde mientras su compañero siga en la nave, y el compañero lo trae de vuelta. El cable da siete casillas: ninguno de los dos se aleja más que eso del otro."
     },
     {
      "fx": "mapa",
      "text": "La puerta se abre sin ruido. Afuera, nada hace ruido."
     },
     {
      "who": "nico",
      "si": [
       "!sala:nave1",
       "!sala:nave2"
      ],
      "text": "Es… Nunca la había visto por afuera. Es enorme."
     },
     {
      "who": [
       "greta",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "clara",
       "amparo",
       "vera"
      ],
      "text": "Ese hueco era la sala de agricultura. Y esa zanja es el camino que hizo aquel bicho: abrió la nave de borde a borde antes de entrar."
     },
     {
      "who": [
       "greta",
       "maidana",
       "nico",
       "noemi",
       "robles",
       "dante",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "sala:nave1"
      ],
      "text": "Y el otro era la sala trasera. La que cedimos. Hay algo moviéndose adentro."
     },
     {
      "who": [
       "noemi",
       "clara",
       "dante",
       "nico",
       "greta"
      ],
      "si": [
       "sala:nave2"
      ],
      "text": "Ahí dormía gente. En esa sala. Ahora sale enjambre."
     },
     {
      "who": [
       "nico",
       "noemi",
       "clara",
       "dante",
       "greta",
       "robles",
       "maidana",
       "amparo",
       "vera",
       "ibarra"
      ],
      "si": [
       "cuerpos",
       "!cuerpo:nico"
      ],
      "text": "¿Y eso? Hay alguien ahí. Hay alguien afuera."
     },
     {
      "who": "dante",
      "si": [
       "cuerpo:nico"
      ],
      "text": "Ahí hay alguien. Ahí, detrás del motor. Hay alguien afuera."
     },
     {
      "who": [
       "noemi",
       "clara",
       "greta",
       "robles",
       "maidana",
       "amparo",
       "vera",
       "ibarra"
      ],
      "si": [
       "cuerpo:nico",
       "sin:dante"
      ],
      "text": "¿Y eso? Hay alguien ahí. Hay alguien afuera."
     },
     {
      "fx": "cuerpos",
      "si": [
       "cuerpos",
       "!cuerpos_varios"
      ],
      "text": "A lo lejos, despacio, gira un traje. Tiene el número de esta nave en el hombro."
     },
     {
      "fx": "cuerpos",
      "si": [
       "cuerpos_varios"
      ],
      "text": "A lo lejos, despacio, giran unos trajes. Todos tienen el número de esta nave en el hombro."
     },
     {
      "who": "dante",
      "si": [
       "cuerpo:nico"
      ],
      "text": "Es Nico."
     },
     {
      "who": "dante",
      "si": [
       "cuerpo:nico",
       "con:quiroga"
      ],
      "text": "Nos viene siguiendo. Todo este tiempo. Usted dijo que no se podía hacer nada, y nos viene siguiendo."
     },
     {
      "who": "nico",
      "si": [
       "cuerpo:dante"
      ],
      "text": "Es Dante. Reconozco el traje. Se lo cosí yo."
     },
     {
      "who": "noemi",
      "si": [
       "cuerpos",
       "!cuerpo:nico",
       "!cuerpo:dante"
      ],
      "text": "{cuerpos}. Los anoté como perdidos. No están perdidos. Están ahí."
     },
     {
      "who": [
       "greta",
       "maidana",
       "robles",
       "clara",
       "nico",
       "dante",
       "amparo",
       "vera",
       "ibarra"
      ],
      "si": [
       "cuerpos",
       "!cuerpo:nico",
       "!cuerpo:dante",
       "sin:noemi"
      ],
      "text": "{cuerpos}. Van al mismo paso que nosotros. Todo este tiempo."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "clara"
      ],
      "si": [
       "cuerpos_varios",
       "cuerpo:nico"
      ],
      "text": "{cuerpos}. Todos los que se llevó el vacío. Nadie se quedó atrás."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "clara"
      ],
      "si": [
       "cuerpos_varios",
       "!cuerpo:nico",
       "cuerpo:dante"
      ],
      "text": "{cuerpos}. Todos los que se llevó el vacío. Nadie se quedó atrás."
     },
     {
      "who": [
       "greta",
       "maidana",
       "robles",
       "clara",
       "noemi",
       "nico",
       "dante",
       "amparo",
       "vera"
      ],
      "si": [
       "vacio:sala"
      ],
      "text": "{barridos}. Del otro lado de la compuerta, cuando la sala verde se abrió al espacio. Yo escuché cerrarse esa compuerta."
     },
     {
      "who": [
       "maidana",
       "greta",
       "robles",
       "clara",
       "noemi",
       "nico",
       "dante",
       "amparo",
       "vera",
       "ibarra"
      ],
      "si": [
       "vacio:antesala"
      ],
      "text": "{de_la_antesala}. De cuando se abrió la antesala. Esa alarma se oyó en toda la nave."
     },
     {
      "who": "@contra",
      "si": [
       "vacio:lanzado"
      ],
      "text": "{lanzado}. Eso fue una orden suya, capitán. Y ahí sigue."
     },
     {
      "who": "quiroga",
      "si": [
       "cuerpos",
       "!flag:solo"
      ],
      "text": "No miren. Miren la chapa."
     },
     {
      "who": "quiroga",
      "si": [
       "cuerpos",
       "flag:solo"
      ],
      "text": "{cuerpos}. Primero las grietas."
     },
     {
      "si": [
       "cuerpos",
       "con:quiroga",
       "!flag:solo"
      ],
      "text": "Nadie contesta por la radio. Todos pierden un punto de lealtad al capitán."
     },
     {
      "who": [
       "robles",
       "maidana",
       "clara",
       "nico",
       "dante",
       "greta",
       "noemi",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "text": "Un momento. Eso que hay detrás de la nave… no son estrellas."
     },
     {
      "fx": "estela",
      "text": "Detrás de la nave, hasta donde alcanza la vista, viene el enjambre."
     },
     {
      "who": [
       "clara",
       "nico",
       "noemi",
       "greta",
       "dante"
      ],
      "text": "No se terminan. No veo dónde se terminan."
     },
     {
      "who": "ibarra",
      "text": "Los que peleamos hasta hoy eran los que llegaron primero."
     },
     {
      "who": [
       "maidana",
       "robles",
       "greta",
       "noemi",
       "amparo",
       "vera",
       "clara",
       "dante",
       "nico"
      ],
      "si": [
       "sin:ibarra"
      ],
      "text": "Los que peleamos hasta hoy eran los que llegaron primero."
     },
     {
      "who": [
       "greta",
       "clara",
       "noemi",
       "robles",
       "dante",
       "nico"
      ],
      "text": "Ahí hay más de los grandes. Como el que abrió esta zanja. Cuento cuatro. No, cinco. Y atrás vienen más."
     },
     {
      "who": [
       "maidana",
       "dante",
       "robles",
       "nico",
       "noemi",
       "amparo"
      ],
      "otro": true,
      "text": "Uno. Uno solo casi parte la nave en dos."
     },
     {
      "who": [
       "noemi",
       "nico",
       "clara",
       "dante",
       "greta",
       "amparo",
       "vera"
      ],
      "otro": true,
      "text": "Nos costó todo lo que teníamos. Y era uno."
     },
     {
      "who": [
       "nico",
       "dante",
       "clara",
       "noemi",
       "vera"
      ],
      "si": [
       "!flag:solo"
      ],
      "text": "¿Y cuando lleguen esos?"
     },
     {
      "who": [
       "maidana",
       "robles",
       "greta",
       "ibarra",
       "quiroga",
       "amparo",
       "vera",
       "noemi",
       "clara",
       "dante",
       "nico"
      ],
      "otro": true,
      "text": "Cuando lleguen, hay que estar adentro."
     },
     {
      "who": "greta",
      "text": "Dos grietas. Todo esto por dos grietas. Y ahí atrás hay…"
     },
     {
      "who": "quiroga",
      "text": "Las dos grietas, Greta. Eso es lo que se puede hacer hoy.",
      "si": [
       "con:greta"
      ]
     },
     {
      "fx": "planeta",
      "text": "Del otro lado hay un planeta, rojo y morado, cubierto de tormentas. Los relámpagos se ven desde aquí."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "nico",
       "dante"
      ],
      "text": "Eso no es un lugar. Es una tormenta con un suelo debajo."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Un suelo. Eso no lo mencionó nunca, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra"
      ],
      "text": "No está en nuestro rumbo. Y mírelo bien: ahí no se baja."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga"
      ],
      "text": "Lo miro. Y después miro lo que viene detrás."
     },
     {
      "who": [
       "clara",
       "greta",
       "dante",
       "nico",
       "noemi",
       "amparo",
       "vera",
       "robles",
       "maidana"
      ],
      "si": [
       "sin:ibarra",
       "con:quiroga"
      ],
      "text": "Es horrible, capitán. Pero es un suelo."
     },
     {
      "fx": "mapa",
      "who": [
       "greta",
       "nico",
       "robles",
       "maidana",
       "noemi",
       "clara",
       "dante",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "text": "Una grieta a la derecha de la esclusa. La otra, del otro lado de la zanja, a la izquierda. No podían estar más lejos una de otra."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "ibarra",
       "nico",
       "noemi",
       "greta",
       "clara",
       "amparo",
       "vera",
       "quiroga"
      ],
      "text": "Y ellos, por todo el casco. Ya se dieron vuelta: vienen todos. No buscan morder. Buscan sacar gente de la nave."
     },
     {
      "who": [
       "robles",
       "dante",
       "noemi",
       "greta",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "text": "Y por cada uno que cae sube otro, por la otra punta. A estos no se les gana. Se sueldan las grietas y se vuelve."
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "nico",
       "noemi",
       "greta",
       "clara",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!flag:solo"
      ],
      "text": "En la zanja hay de dónde sujetarse: ahí ningún golpe mueve a nadie. De cada cable, que uno se quede en la zanja mientras el otro trabaja. Si sale despedido, lo traemos."
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "nico",
       "noemi",
       "greta",
       "clara",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "flag:solo"
      ],
      "text": "En la zanja hay de dónde sujetarse. Todo lo demás es chapa lisa. Y conviene tener el robot cerca."
     },
     {
      "who": "vera",
      "si": [
       "!murio:clara",
       "!flag:solo"
      ],
      "text": "Yo cuido la esclusa. Cuando los tenga encima, la cierro. No me hagan cerrarla con alguien afuera."
     },
     {
      "who": "vera",
      "si": [
       "!murio:clara",
       "flag:solo"
      ],
      "text": "Yo cuido la esclusa. Cuando los tenga encima, la cierro. No me haga cerrarla antes de tiempo."
     }
    ],
    "charla1": [
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "vera",
       "noemi",
       "dante",
       "robles",
       "maidana",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Una cerrada. Esa aguanta."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "atados",
       "prueba:radio"
      ],
      "text": "Capitán. Ya que estamos en el mismo cable y con el canal abierto: la radio de largo alcance no se rompió. La apagaron desde el puente. El día que salimos."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!atados",
       "prueba:radio"
      ],
      "text": "Capitán. Que lo oigan todos, ya que el canal está abierto: la radio de largo alcance no se rompió. La apagaron desde el puente. El día que salimos."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!atados",
       "!prueba:radio"
      ],
      "text": "Capitán, con el canal abierto: la radio de largo alcance no contesta desde antes del abordaje. Los equipos están sanos. ¿Qué le pasó?"
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "atados",
       "!prueba:radio"
      ],
      "text": "Capitán, ya que estamos en el mismo cable: la radio de largo alcance no contesta desde antes del abordaje. Los equipos están sanos. ¿Qué le pasó?"
     },
     {
      "who": "clara",
      "si": [
       "contra",
       "!contra:clara",
       "prueba:radio"
      ],
      "text": "¿Cómo que la apagaron? Es mi radio."
     },
     {
      "elige": "radio",
      "si": [
       "contra"
      ],
      "titulo": "¿Qué contesta el capitán?",
      "nota": "La radio está abierta: escuchan todos. {pilla}",
      "opciones": [
       {
        "v": "confiesa",
        "name": "La apagué yo",
        "text": "Admitir que la apagó, y por qué.",
        "marca": true
       },
       {
        "v": "calla",
        "name": "Silencio en el canal",
        "text": "Ordenar que se hable de las grietas y de nada más."
       },
       {
        "v": "niega",
        "name": "Se rompió",
        "text": "Negarlo."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:radio=confiesa"
      ],
      "text": "La apagué yo. El día que salimos. Una señal nuestra se oye desde muy lejos, y no la oyen solo los amigos."
     },
     {
      "who": "clara",
      "si": [
       "contra",
       "dec:radio=confiesa",
       "!prueba:radio"
      ],
      "text": "Llevo días llamando por un micrófono apagado. Gracias por decírmelo, capitán. Aunque sea ahora."
     },
     {
      "who": "clara",
      "si": [
       "contra",
       "dec:radio=confiesa",
       "prueba:radio"
      ],
      "text": "Llevo días llamando por un micrófono apagado. Me lo podía haber dicho el primero, capitán."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi"
      ],
      "si": [
       "contra",
       "dec:radio=confiesa"
      ],
      "text": "Se agradece saberlo."
     },
     {
      "who": "greta",
      "si": [
       "contra",
       "dec:radio=confiesa"
      ],
      "text": "O sea que nadie sabe dónde estamos. No va a venir nadie."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:radio=calla"
      ],
      "text": "En este canal se habla de grietas. De nada más."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "nico",
       "dante"
      ],
      "si": [
       "contra",
       "dec:radio=calla"
      ],
      "text": "Entendido, capitán. No es lo mismo que una respuesta."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:radio=niega"
      ],
      "text": "Se rompió. Yo mismo firmé el parte."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "dec:radio=niega",
       "prueba:radio"
      ],
      "text": "El parte lo leí. Dice «apagado desde el puente». Lleva su firma, eso sí."
     },
     {
      "who": "clara",
      "si": [
       "contra",
       "!contra:clara",
       "dec:radio=niega",
       "prueba:radio"
      ],
      "text": "Pasé noches enteras buscando la falla en los planos, capitán."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "dec:radio=niega",
       "!prueba:radio"
      ],
      "text": "Se habrá roto, entonces."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "leyo_antesala"
      ],
      "text": "Y eso no es lo único que leí, capitán. Lo otro lo hablamos adentro."
     },
     {
      "si": [
       "cambio:radio"
      ],
      "text": "{cambio}"
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "prueba:radio"
      ],
      "text": "La radio de largo alcance la apagó el capitán, el día que salimos. Se murió sin decir por qué."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "!prueba:radio"
      ],
      "text": "La radio de largo alcance no contesta desde antes del abordaje, y los equipos están sanos. El capitán se murió sin decir qué le pasó."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "sin:quiroga",
       "con:ibarra"
      ],
      "text": "Si no lo dijo, tendría un motivo."
     },
     {
      "who": [
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "sin:quiroga",
       "sin:ibarra",
       "!flag:solo"
      ],
      "text": "Ahora, la otra. Y a mirar dónde se pisa."
     }
    ],
    "mochilas": [
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "clara",
       "dante",
       "amparo",
       "ibarra",
       "quiroga",
       "vera"
      ],
      "text": "Aquí afuera ya no queda nadie que sepa soldar."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "robles",
       "maidana",
       "noemi",
       "dante",
       "clara",
       "amparo",
       "vera"
      ],
      "text": "Cada traje lleva espuma para los pinchazos. Hoy el pinchazo es la nave. Hay que usarla toda."
     },
     {
      "who": [
       "clara",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Se echa desde tres pasos y se pega sola. Alcanza para lo que falta. Para mucho más, no."
     }
    ],
    "vacia": [
     {
      "who": [
       "quiroga",
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "text": "Vacía. La otra la lleva el robot."
     }
    ],
    "tercera": [
     {
      "who": [
       "nico",
       "dante",
       "noemi",
       "robles",
       "maidana",
       "clara",
       "greta",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!flag:solo"
      ],
      "text": "¿Sintieron eso? Fue toda la chapa."
     },
     {
      "who": [
       "nico",
       "dante",
       "noemi",
       "robles",
       "maidana",
       "clara",
       "greta",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "flag:solo"
      ],
      "text": "Eso fue toda la chapa."
     },
     {
      "who": "greta",
      "text": "Cerramos esta y la fuerza se fue a la otra punta. Se abrió una más, junto a la antena de popa."
     },
     {
      "who": [
       "clara",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "nico",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:greta"
      ],
      "text": "Se abrió una más. En la otra punta, junto a la antena de popa."
     },
     {
      "who": "quiroga",
      "text": "Entonces son tres. Esa también se cierra."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "Entonces son tres. Vamos."
     }
    ],
    "charla2": [
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "vera",
       "noemi",
       "dante",
       "robles",
       "maidana",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Dos. Falta una."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "prueba:manifiesto",
       "prueba:cartas"
      ],
      "text": "El manifiesto dice un solo bulto. No dice qué es: dice que hay que mantenerlo encendido. Y el rumbo termina en un punto que no tiene nombre. ¿Qué llevamos, capitán? ¿Y a quién?"
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "prueba:manifiesto",
       "!prueba:cartas"
      ],
      "text": "El manifiesto dice un solo bulto. No dice qué es: dice que hay que mantenerlo encendido. ¿Qué colonia pide algo así, capitán?"
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!prueba:manifiesto",
       "prueba:cartas"
      ],
      "text": "Vi las cartas. El rumbo termina en un punto que no tiene nombre. ¿Qué colonia es esa, capitán?"
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!prueba:manifiesto",
       "!prueba:cartas"
      ],
      "text": "Estamos dejando la vida para cerrar una bodega que nadie vio abierta. ¿Qué llevamos ahí, capitán?"
     },
     {
      "who": [
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara"
      ],
      "si": [
       "contra"
      ],
      "otro": true,
      "text": "A mí también me gustaría saberlo."
     },
     {
      "elige": "carga",
      "si": [
       "contra"
      ],
      "titulo": "¿Qué contesta el capitán?",
      "nota": "La radio está abierta: escuchan todos. {pilla}",
      "opciones": [
       {
        "v": "confiesa",
        "name": "Lo que se puede decir",
        "text": "Admitir que es un solo bulto, que no se puede apagar y que el destino es secreto.",
        "marca": true
       },
       {
        "v": "calla",
        "name": "Es asunto mío",
        "text": "Ordenar que se termine la conversación."
       },
       {
        "v": "niega",
        "name": "Suministros",
        "text": "Repetir que son suministros para una colonia."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:carga=confiesa"
      ],
      "text": "Es un solo bulto. No se puede apagar, y el destino no figura en ninguna carta porque así lo pidieron. Firmé que no lo iba a contar. Ya está: lo conté."
     },
     {
      "who": [
       "maidana",
       "noemi",
       "dante",
       "robles"
      ],
      "si": [
       "contra",
       "dec:carga=confiesa"
      ],
      "text": "Eso es más de lo que dijo en todo el viaje, capitán."
     },
     {
      "who": "greta",
      "si": [
       "contra",
       "dec:carga=confiesa"
      ],
      "text": "Encendido. Hay algo encendido ahí abajo, y yo soldando al lado."
     },
     {
      "who": "amparo",
      "si": [
       "contra",
       "dec:carga=confiesa"
      ],
      "text": "Entonces ya puedo decirlo. No era la refrigeración. La encendí yo."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:carga=calla"
      ],
      "text": "Lo que hay en la bodega es asunto mío, y de quien firmó la orden. Queda una grieta."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "nico",
       "dante"
      ],
      "si": [
       "contra",
       "dec:carga=calla"
      ],
      "text": "También es asunto de quien se muere por cuidarla."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:carga=niega"
      ],
      "text": "Suministros para una colonia. Como dije siempre."
     },
     {
      "who": "amparo",
      "si": [
       "contra",
       "dec:carga=niega"
      ],
      "text": "Y la refrigeración. Suministros y… la refrigeración. Sí."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "dec:carga=niega",
       "pilla:carga"
      ],
      "text": "Los suministros no hay que mantenerlos encendidos. Y las colonias tienen nombre."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "nico"
      ],
      "si": [
       "contra",
       "dec:carga=niega",
       "pilla:carga"
      ],
      "otro": true,
      "text": "Capitán… ¿eso es cierto?"
     },
     {
      "who": "maidana",
      "si": [
       "contra",
       "dec:carga=niega",
       "!pilla:carga"
      ],
      "text": "Si es eso, es eso."
     },
     {
      "si": [
       "cambio:carga"
      ],
      "text": "{cambio}"
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga"
      ],
      "text": "Él sabía qué hay en esa bodega. Nosotros vamos a tener que abrirla para enterarnos."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "sin:quiroga",
       "con:ibarra"
      ],
      "text": "Murió para que siguiera cerrada, Ibarra. No lo olvide."
     },
     {
      "who": "amparo",
      "si": [
       "sin:quiroga"
      ],
      "text": "Yo estuve ahí adentro. Vi una palanca y una luz verde. Nada más. Me gustaría haber visto algo más."
     }
    ],
    "charla3": [
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "vera",
       "noemi",
       "dante",
       "robles",
       "maidana",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Tres. Están las tres."
     },
     {
      "who": "@contra",
      "si": [
       "contra"
      ],
      "text": "Ahora mire hacia atrás, capitán. Y después mire ese planeta. Es horrible, ya lo sé. Es lo que nos queda. Con el combustible que hay, ahí se llega. Con eso detrás, a su colonia no llega nadie."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "prueba:orden"
      ],
      "text": "Leí la orden. «La tripulación no será informada.» ¿De qué no hay que informarnos, capitán?"
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara"
      ],
      "si": [
       "contra",
       "prueba:orden"
      ],
      "otro": true,
      "text": "¿Eso dice? ¿Con esas palabras?"
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "nico"
      ],
      "si": [
       "contra",
       "!prueba:orden"
      ],
      "otro": true,
      "text": "No es una locura, capitán. Es un infierno, pero un infierno con suelo."
     },
     {
      "elige": "planeta",
      "si": [
       "contra"
      ],
      "titulo": "¿Qué contesta el capitán?",
      "nota": "La nave no se desvía. Lo que se elige es cómo decirlo.",
      "opciones": [
       {
        "v": "mision",
        "name": "Esto tiene un fin",
        "text": "Contarles lo que puede de la misión: que hay gente que depende de que no se desvíen.",
        "marca": true
       },
       {
        "v": "seguir",
        "name": "Es una orden",
        "text": "La nave sigue su rumbo, y no se discute."
       },
       {
        "v": "despues",
        "name": "Se habla adentro",
        "text": "Prometer que se va a hablar, todos juntos, cuando estén a salvo."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:planeta=mision"
      ],
      "text": "No les puedo contar todo. Les cuento esto: nuestra misión tiene un fin. Hay gente que está viva porque nosotros vamos hacia ese punto y no hacia otro. Si nos desviamos, deja de estarlo."
     },
     {
      "who": "maidana",
      "si": [
       "contra",
       "dec:planeta=mision"
      ],
      "text": "Con eso me alcanza, capitán. Con eso me alcanzaba desde el primer día."
     },
     {
      "who": [
       "robles",
       "dante",
       "nico"
      ],
      "si": [
       "contra",
       "dec:planeta=mision"
      ],
      "text": "Por fin. Entonces no es por nada."
     },
     {
      "who": [
       "greta",
       "noemi"
      ],
      "si": [
       "contra",
       "dec:planeta=mision"
      ],
      "text": "¿Y nosotros, capitán? ¿Dónde estamos en esa cuenta?"
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:planeta=seguir"
      ],
      "text": "La nave no se desvía. Es una orden, y no se vota."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "contra",
       "dec:planeta=seguir"
      ],
      "text": "Ya lo oyeron. Vamos."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "nico",
       "dante"
      ],
      "si": [
       "contra",
       "dec:planeta=seguir"
      ],
      "otro": true,
      "text": "Lo oímos. Todos lo oímos."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:planeta=despues"
      ],
      "text": "Aquí no. Adentro, en la mesa, con todos sentados. Tienen mi palabra."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara"
      ],
      "si": [
       "contra",
       "dec:planeta=despues"
      ],
      "text": "Se la voy a recordar, capitán."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "contra",
       "dec:planeta=despues"
      ],
      "text": "Un rumbo no se conversa en una mesa, capitán."
     },
     {
      "si": [
       "cambio:planeta"
      ],
      "text": "{cambio}"
     },
     {
      "who": "clara",
      "si": [
       "contra",
       "!contra:clara"
      ],
      "text": "Capitán, perdón. La antena de popa está caliente. Mi radio está apagada, pero esa antena está transmitiendo."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!contra:clara",
       "con:clara"
      ],
      "text": "Quiero verla de cerca."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "contra:clara"
      ],
      "text": "Capitán, esa antena de popa está caliente. Mi radio está apagada, pero eso está transmitiendo. Quiero verla de cerca."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "sin:clara"
      ],
      "text": "Esa antena de popa está encendida, capitán. No la encendió ninguno de nosotros. Quiero verla de cerca."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "atados"
      ],
      "text": "Ya cerramos las tres. Volvemos."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "atados",
       "harto"
      ],
      "text": "No le estaba preguntando, capitán. Hace rato que dejé de preguntarle."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "atados",
       "!harto"
      ],
      "text": "Vamos en el mismo cable. O viene conmigo, o me suelto."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "!atados"
      ],
      "text": "Vaya. Y después vuelve. Eso no lo discuto."
     },
     {
      "elige": "antena",
      "si": [
       "contra",
       "!atados"
      ],
      "solo": "libre"
     },
     {
      "elige": "antena",
      "si": [
       "contra",
       "atados",
       "harto"
      ],
      "solo": "harto"
     },
     {
      "elige": "antena",
      "si": [
       "contra",
       "atados",
       "!harto"
      ],
      "titulo": "La antena de popa",
      "nota": "Está en el borde de popa, a la derecha de los motores. {contra} no entra en la nave sin haberla visto.",
      "opciones": [
       {
        "v": "juntos",
        "name": "Van los dos",
        "text": "Siguen atados. Cualquiera de los dos puede revisar la antena.",
        "marca": true
       },
       {
        "v": "suelta",
        "name": "Suelta el cable",
        "text": "{contra} va sin cable, y el capitán también queda suelto. Si un golpe los manda al vacío, nadie los trae."
       },
       {
        "v": "no",
        "name": "No",
        "text": "Ordenarle que vuelva. No es seguro que obedezca."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:antena=juntos"
      ],
      "text": "Vamos los dos. La mira, y volvemos."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:antena=no"
      ],
      "text": "Vuelve conmigo. Mientras estemos en este cable, decido yo."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "dec:antena=no"
      ],
      "text": "Entonces no estemos en este cable."
     },
     {
      "fx": "gancho",
      "si": [
       "contra",
       "flag:solto"
      ],
      "text": "{contra} abre el mosquetón. El cable se recoge solo, hasta la mano del capitán."
     },
     {
      "who": [
       "nico",
       "dante",
       "noemi",
       "clara",
       "greta",
       "maidana",
       "robles",
       "amparo",
       "vera"
      ],
      "si": [
       "contra",
       "flag:solto"
      ],
      "text": "¿Se soltó? ¿Se soltó de verdad?"
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:antena=harto"
      ],
      "text": "¡Vuelva a engancharse! Es una orden."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "dec:antena=harto"
      ],
      "text": "Voy a ver a quién le estamos hablando. Usted haga lo que quiera."
     },
     {
      "si": [
       "cambio:antena"
      ],
      "text": "{cambio}"
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga"
      ],
      "text": "Ya está. Cuando estemos adentro, fijo el rumbo a ese planeta."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "sin:quiroga",
       "con:ibarra"
      ],
      "text": "El capitán murió para que llegáramos adonde íbamos."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "con:maidana"
      ],
      "text": "El capitán murió sin decirnos adónde íbamos, Maidana."
     },
     {
      "who": [
       "clara",
       "greta",
       "noemi",
       "nico",
       "dante",
       "amparo",
       "vera",
       "robles",
       "maidana",
       "ibarra"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "La antena de popa está encendida, y no la encendió nadie de los que quedamos. Habría que verla antes de entrar."
     },
     {
      "elige": "antena",
      "si": [
       "sin:quiroga"
      ],
      "solo": "libre"
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "nico",
       "noemi",
       "greta",
       "clara",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "text": "Suben por todos los bordes. ¡A la esclusa!"
     }
    ],
    "antena": [
     {
      "who": "@antena",
      "text": "Está encendida. Y no apunta a ninguna colonia. Apunta hacia atrás."
     },
     {
      "who": "quiroga",
      "si": [
       "!antena:quiroga"
      ],
      "text": "Es una baliza de posición. Para que nos encuentren, si algo sale mal."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!antena:quiroga"
      ],
      "text": "Ya nos encontraron, capitán."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "antena:quiroga"
      ],
      "text": "¿Para quién transmite, capitán?"
     },
     {
      "who": "quiroga",
      "si": [
       "antena:quiroga",
       "contra"
      ],
      "text": "Es una baliza de posición. Para que nos encuentren, si algo sale mal."
     },
     {
      "who": "@contra",
      "si": [
       "antena:quiroga",
       "contra"
      ],
      "text": "Ya nos encontraron."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "sin:quiroga"
      ],
      "otro": true,
      "text": "Hacia atrás. Hacia ellos."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Esclusa de servicio"
     },
     {
      "si": [
       "!cayeron",
       "!flag:solo"
      ],
      "text": "La esclusa se cierra con todos adentro. Un momento después, algo empieza a golpear del otro lado. Después, muchos."
     },
     {
      "si": [
       "flag:solo"
      ],
      "text": "La esclusa se cierra. El robot queda afuera, con el faro encendido. Un momento después, algo empieza a golpear del otro lado. Después, muchos."
     },
     {
      "si": [
       "cayeron"
      ],
      "text": "La esclusa se cierra. Un momento después, algo empieza a golpear del otro lado. Después, muchos."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante"
      ],
      "si": [
       "con_capitan",
       "!cayeron",
       "!contra_mayoria"
      ],
      "text": "Tres grietas cerradas y nadie quedó afuera. Con ese capitán salgo otra vez mañana."
     },
     {
      "who": [
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "maidana",
       "amparo",
       "vera",
       "robles",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "cayeron"
      ],
      "text": "{cayeron}. Por tres grietas."
     },
     {
      "who": "greta",
      "text": "Las soldaduras aguantan. Si lo de afuera no las muerde."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "mismo_cable"
      ],
      "text": "{contra} y el capitán son los últimos en desengancharse del cable."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "mismo_cable"
      ],
      "text": "Afuera no me soltó, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "mismo_cable"
      ],
      "text": "Afuera, no."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "flag:solto"
      ],
      "text": "El mosquetón del capitán cuelga vacío. {contra} entra por su cuenta y no lo mira."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "flag:antena"
      ],
      "text": "Una baliza que apunta al enjambre. Eso lo vamos a hablar."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "!flag:antena",
       "flag:ir_antena"
      ],
      "text": "No llegué a la antena, capitán. No hizo falta: desde la esclusa se ve adónde apunta. Hacia ellos. Eso lo vamos a hablar."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "dec:planeta=despues"
      ],
      "text": "Di mi palabra. Mañana, en la mesa."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "!dec:planeta=despues"
      ],
      "text": "Esto no se termina con un canal abierto, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "!dec:planeta=despues"
      ],
      "text": "No. Pero hoy sí."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "despiertos_max:2"
      ],
      "text": "El capitán sale por una puerta y {contra} por la otra."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "mayoria",
       "!despiertos_max:2"
      ],
      "text": "Los que salen del compartimiento salen con el capitán. {contra} se queda mirando la puerta, casi a solas."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "contra_mayoria",
       "!despiertos_max:2"
      ],
      "text": "El capitán sale primero. Detrás de él, casi nadie se mueve. Esperan a {contra}."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "!mayoria",
       "!contra_mayoria",
       "!despiertos_max:2"
      ],
      "text": "El capitán sale por una puerta y {contra} por la otra. Los demás tardan en elegir por cuál."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "!con_contra"
      ],
      "text": "Las tres, cerradas. La bodega aguanta. Hoy no se le pide más a esta nave."
     },
     {
      "who": [
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "sin:ibarra",
       "!flag:solo"
      ],
      "text": "Mañana hay que decidir adónde va esta nave. Hoy, a dormir."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan"
      ],
      "text": "Descansen. Mañana cambio el rumbo, y quien no esté de acuerdo me lo dice en la cara."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "!con_capitan",
       "adentro:ibarra"
      ],
      "text": "Mañana, entonces."
     }
    ],
    "retirada": [
     {
      "fx": "telon",
      "lugar": "Esclusa de servicio"
     },
     {
      "text": "La esclusa se cierra. En el casco de la bodega hay {abiertas} sin cerrar."
     },
     {
      "who": [
       "greta",
       "nico",
       "noemi",
       "robles",
       "maidana",
       "clara",
       "dante",
       "amparo",
       "vera"
      ],
      "text": "Los oigo. Ya están entrando por ahí."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan"
      ],
      "text": "Hay que sellar la cubierta de la bodega. Se da por perdida."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra"
      ],
      "text": "Lo único que le importaba de esta nave, capitán. Y ni eso."
     },
     {
      "who": [
       "noemi",
       "maidana",
       "dante",
       "greta"
      ],
      "si": [
       "cayeron"
      ],
      "text": "{cayeron}. Y las grietas siguen ahí."
     },
     {
      "who": [
       "maidana",
       "robles",
       "greta",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "sin:ibarra"
      ],
      "text": "Hay que sellar la cubierta de la bodega. Que se la queden."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan"
      ],
      "text": "La bodega que se quede con ellos. Nosotros tenemos que llegar a ese planeta."
     }
    ]
   },
   "tropa": [
    {
     "id": "amparo",
     "protocolo": false,
     "sin": "noemi"
    },
    {
     "id": "robles",
     "protocolo": true
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    }
   ],
   "casco": {
    "grietas": 3,
    "tardias": 1,
    "contra": [
     "ibarra",
     "clara",
     "noemi",
     "dante",
     "greta",
     "nico",
     "robles",
     "amparo",
     "maidana",
     "vera"
    ],
    "intruso": [
     "ibarra",
     "clara",
     "dante",
     "nico",
     "noemi"
    ],
    "consola": [
     "greta",
     "nico"
    ],
    "pruebas": [
     "radio",
     "cartas",
     "manifiesto",
     "orden"
    ],
    "respuestas": {
     "radio": {
      "prueba": [
       "radio"
      ],
      "confiesa": {
       "lealtad": {
        "maidana": 1,
        "noemi": 1,
        "clara": 1,
        "robles": 1,
        "greta": -1
       },
       "por": "El capitán admitió que apagó la radio"
      },
      "calla": {
       "lealtad": {
        "noemi": -1,
        "greta": -1,
        "clara": -1,
        "nico": -1
       },
       "por": "El capitán prohibió hablar de la radio"
      },
      "niega": {
       "lealtad": {
        "maidana": -1,
        "noemi": -1
       },
       "por": "El capitán dijo que la radio se rompió",
       "pillado": {
        "clara": -2,
        "robles": -1,
        "dante": -1
       },
       "mentira": "El registro mostró que el capitán mentía sobre la radio"
      }
     },
     "carga": {
      "prueba": [
       "manifiesto",
       "cartas"
      ],
      "confiesa": {
       "lealtad": {
        "maidana": 1,
        "noemi": 1,
        "dante": 1,
        "greta": -1
       },
       "por": "El capitán admitió que la carga está encendida y es secreta"
      },
      "calla": {
       "lealtad": {
        "noemi": -1,
        "greta": -1,
        "dante": -1
       },
       "por": "El capitán se negó a hablar de la carga"
      },
      "niega": {
       "lealtad": {
        "maidana": -1,
        "noemi": -1
       },
       "por": "El capitán repitió que la carga son suministros",
       "pillado": {
        "greta": -1,
        "dante": -1,
        "robles": -1
       },
       "mentira": "El registro mostró que el capitán mentía sobre la carga"
      }
     },
     "planeta": {
      "prueba": [
       "orden"
      ],
      "mision": {
       "lealtad": {
        "maidana": 2,
        "robles": 1,
        "nico": 1,
        "dante": 1,
        "greta": -1
       },
       "por": "El capitán contó que la misión tiene un fin"
      },
      "seguir": {
       "lealtad": {
        "maidana": 1,
        "robles": 1,
        "noemi": -1,
        "greta": -1,
        "clara": -1,
        "dante": -1
       },
       "por": "El capitán se negó a desviar la nave, sin dar razones"
      },
      "despues": {
       "lealtad": {
        "noemi": 1,
        "greta": 1,
        "clara": 1,
        "maidana": -1,
        "robles": -1
       },
       "por": "El capitán prometió hablar del planeta en la mesa"
      }
     },
     "antena": {
      "juntos": {
       "lealtad": {
        "noemi": 1,
        "clara": 1,
        "ibarra": 1
       },
       "por": "El capitán aceptó ir a revisar la antena"
      },
      "suelta": {
       "lealtad": {
        "nico": -1,
        "noemi": -1
       },
       "por": "El capitán dejó que {contra} fuera sin cable"
      },
      "no": {
       "lealtad": {
        "ibarra": -1,
        "clara": -1,
        "noemi": -1
       },
       "por": "El capitán no quiso revisar la antena, y {contra} se soltó de su cable"
      },
      "harto": {
       "lealtad": {
        "nico": -1,
        "noemi": -1
       },
       "por": "{contra} se soltó del cable del capitán sin esperar respuesta"
      }
     }
    },
    "cuerpos": -1,
    "harto": -2
   },
   "despensa": {
    "cajas": 4
   },
   "voces": [
    "vera"
   ],
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": true
   }
  },
  {
   "id": "helada",
   "numero": 7,
   "titulo": "Todos arriba",
   "lugar": "Cubierta de carga",
   "tripulacion": [
    "maidana",
    "nico",
    "noemi",
    "greta",
    "quiroga",
    "ibarra"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Puente"
     },
     {
      "si": [
       "!sala:casco"
      ],
      "text": "Puente. Los golpes contra el casco no pararon en toda la noche. Suenan por turnos, como si también ellos descansaran."
     },
     {
      "si": [
       "sala:casco"
      ],
      "text": "Puente. Debajo, del otro lado de la cubierta sellada, algo camina por la bodega. Toda la noche."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora. En la cubierta de carga duermen tres, a un par de salas de la bodega. Dos no figuran en ninguna lista, porque los saqué yo. Hoy los necesito."
     },
     {
      "who": "ibarra",
      "si": [
       "solo"
      ],
      "text": "Bitácora. El tablero marca gente dormida en la cubierta de carga, y la lista de a bordo nombra a uno solo. Hasta los dormidos nos escondía."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Bitácora. El tablero marca cunas con corriente en la cubierta de carga. Ahí abajo hay gente. Voy a buscarla."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "solo"
      ],
      "text": "El riel lo partió el perforador grande, así que se baja a pie. Y por donde se baja no se vuelve: con ese frío, la compuerta se traba. Hay un montacargas al fondo del depósito."
     },
     {
      "who": [
       "noemi",
       "greta",
       "robles",
       "clara",
       "vera",
       "maidana",
       "nico",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo"
      ],
      "text": "No alcanzamos para dos guardias. El que duerme deja un pasillo sin cuidar."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "nico",
       "noemi",
       "greta",
       "ibarra",
       "quiroga",
       "clara",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Entonces hace falta gente."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "vera",
       "nico",
       "greta",
       "amparo",
       "quiroga"
      ],
      "si": [
       "!solo",
       "!dormidos",
       "!sala:nave2"
      ],
      "text": "En la sala de relevo no queda nadie. La última cuna la vaciamos nosotros."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "vera",
       "nico",
       "greta",
       "amparo",
       "quiroga"
      ],
      "si": [
       "!solo",
       "!dormidos",
       "sala:nave2"
      ],
      "text": "La sala de relevo la perdimos. Y ahí ya no queda nadie a quien buscar."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "vera",
       "nico",
       "greta",
       "amparo",
       "quiroga"
      ],
      "si": [
       "!solo",
       "dormidos",
       "!sala:nave2"
      ],
      "text": "En la sala de relevo ya no queda nadie. Con los golpes del perforador grande se quedó sin corriente, y el riel bajó solo las cunas que seguían ocupadas. Después se partió."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "vera",
       "nico",
       "greta",
       "amparo",
       "quiroga"
      ],
      "si": [
       "!solo",
       "dormidos",
       "sala:nave2"
      ],
      "text": "La sala de relevo la perdimos. Pero cuando se quedó sin corriente, el riel bajó solo las cunas ocupadas. Eso fue antes de que lo partiera el perforador grande."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "!dormidos",
       "cuna:amparo",
       "!cuaderno"
      ],
      "text": "Hay otro dormitorio. Abajo, en la cubierta de carga, a un par de salas de la bodega. La gente de la carga no dormía con el resto."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "dormidos",
       "cuna:amparo",
       "!cuaderno"
      ],
      "text": "Las bajó a otro dormitorio, en la cubierta de carga, a un par de salas de la bodega. La gente de la carga no dormía con el resto."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "cuna:amparo",
       "cuaderno"
      ],
      "text": "Queda el dormitorio de la cubierta de carga, el que figura en el cuaderno de Noemí. Está a un par de salas de la bodega."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "!cuna:amparo"
      ],
      "text": "Queda el dormitorio de la cubierta de carga, de donde subimos a Amparo. Está a un par de salas de la bodega."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "!dormidos",
       "cuna:amparo"
      ],
      "text": "El tablero marca tres cunas con corriente."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "dormidos",
       "cuna:amparo"
      ],
      "text": "Sin contar las que bajó el riel, el tablero marca tres cunas con corriente."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "!dormidos",
       "!cuna:amparo"
      ],
      "text": "El tablero marca otras dos cunas con corriente."
     },
     {
      "who": [
       "greta",
       "clara",
       "nico",
       "vera",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "dormidos",
       "!cuna:amparo"
      ],
      "text": "Sin contar las que bajó el riel, el tablero marca otras dos cunas con corriente."
     },
     {
      "who": "amparo",
      "text": "Yo no sabía que hubiera nadie más. Me acosté, vi cajas y cerré los ojos. No se me ocurrió contar."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "cuna:amparo",
       "!cuaderno",
       "sin:noemi"
      ],
      "otro": true,
      "text": "Llevamos semanas aquí arriba. Nadie dijo que hubiera gente ahí abajo."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "!cuna:amparo",
       "!cuaderno"
      ],
      "otro": true,
      "text": "Llevamos semanas aquí arriba. Nadie dijo que quedara más gente ahí abajo."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo"
      ],
      "text": "En la lista de a bordo hay uno solo. Duarte, el contramaestre de bodega."
     },
     {
      "who": "noemi",
      "si": [
       "!solo",
       "cuna:amparo"
      ],
      "text": "Yo dormí a otra persona ahí abajo. Amparo, técnica de carga. No estaba en la lista. Pregunté, y me dijeron que era un error."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "cuna:amparo",
       "con:noemi"
      ],
      "otro": true,
      "text": "¿Y en la tercera?"
     },
     {
      "who": "noemi",
      "si": [
       "!solo",
       "cuna:amparo"
      ],
      "text": "A quien esté en la tercera no lo dormí yo."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "cuna:amparo",
       "con:noemi"
      ],
      "text": "No fue un error. Los otros dos no figuran a propósito."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "!solo",
       "cuaderno",
       "cuna:amparo"
      ],
      "text": "En el cuaderno de Noemí hay otra: Amparo, la técnica de carga que dejamos ahí abajo. De la tercera cuna no dice nada."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "!solo",
       "cuaderno",
       "!cuna:amparo"
      ],
      "text": "Volví a mirar el cuaderno de Noemí. De esa última cuna no dice nada."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "!solo",
       "mintio"
      ],
      "text": "Se lo preguntamos el primer día, capitán. Si había alguien más fuera de la lista. Nos dijo que no."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "mintio"
      ],
      "text": "Les dije que no."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "!solo",
       "mintio"
      ],
      "text": "¿Quién es?"
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "mintio"
      ],
      "text": "Alguien que esperaba no necesitar. Subió a bordo ya dormido. Por eso Noemí no lo anotó."
     },
     {
      "si": [
       "!solo",
       "mintio"
      ],
      "text": "Nadie vuelve a preguntar. Todos pierden medio punto de lealtad al capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "!mintio",
       "sin:noemi",
       "cuna:amparo"
      ],
      "text": "La lista está incompleta. Los otros dos no figuran a propósito."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "!mintio",
       "!cuna:amparo"
      ],
      "text": "La lista está incompleta. El otro no figura a propósito."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "!mintio",
       "con:quiroga",
       "cuna:amparo"
      ],
      "text": "¿Quiénes son, capitán?"
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "!mintio",
       "con:quiroga",
       "!cuna:amparo"
      ],
      "text": "¿Otro más? ¿Quién es, capitán?"
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "!mintio",
       "cuna:amparo"
      ],
      "text": "Gente que esperaba no necesitar."
     },
     {
      "who": "quiroga",
      "si": [
       "!solo",
       "!mintio",
       "!cuna:amparo"
      ],
      "text": "Alguien que esperaba no necesitar."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "sin:quiroga",
       "cuna:amparo"
      ],
      "text": "Tres cunas y un solo nombre. Hasta los dormidos nos escondía el capitán."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "sin:quiroga",
       "!cuna:amparo"
      ],
      "text": "Dos cunas y un solo nombre. Hasta los dormidos nos escondía el capitán."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "dormidos"
      ],
      "text": "Y ahí abajo hay que buscar también a {dormidos}."
     },
     {
      "who": "greta",
      "si": [
       "!solo"
      ],
      "text": "A esa cubierta le corté la calefacción para que las soldaduras del casco no se abrieran. Está bajo cero. Y no estaba vacía: el enjambre ya andaba por ahí."
     },
     {
      "who": [
       "nico",
       "noemi",
       "robles",
       "clara",
       "maidana",
       "vera",
       "dante",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo",
       "sin:greta"
      ],
      "text": "A esa cubierta se le cortó la calefacción para que el casco no terminara de abrirse. Está bajo cero. Y no estaba vacía: el enjambre ya andaba por ahí."
     },
     {
      "who": [
       "nico",
       "dante",
       "clara",
       "vera",
       "amparo",
       "maidana",
       "ibarra",
       "quiroga",
       "noemi",
       "robles",
       "greta"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "¿Y qué les hizo el frío?"
     },
     {
      "who": [
       "noemi",
       "greta",
       "robles",
       "maidana",
       "vera",
       "clara",
       "dante",
       "ibarra",
       "quiroga",
       "nico",
       "amparo"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Los dejó quietos. Quietos no es muertos."
     },
     {
      "who": [
       "nico",
       "clara",
       "vera",
       "dante",
       "amparo",
       "noemi",
       "maidana",
       "ibarra",
       "quiroga",
       "robles",
       "greta"
      ],
      "si": [
       "!solo",
       "!dormidos"
      ],
      "otro": true,
      "text": "¿Y se puede volver a subir? El riel de las cápsulas lo partió el perforador grande."
     },
     {
      "who": [
       "nico",
       "clara",
       "vera",
       "dante",
       "amparo",
       "noemi",
       "maidana",
       "ibarra",
       "quiroga",
       "robles",
       "greta"
      ],
      "si": [
       "!solo",
       "dormidos"
      ],
      "otro": true,
      "text": "¿Y se puede volver a subir, sin riel?"
     },
     {
      "who": [
       "greta",
       "robles",
       "maidana",
       "noemi",
       "ibarra",
       "quiroga",
       "clara",
       "dante",
       "vera",
       "nico",
       "amparo"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Se baja a pie, y por donde se baja no se vuelve: con ese frío la compuerta se traba en cuanto se cierra. Hay un montacargas, pero está en la otra punta, al fondo del depósito."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!baja:ibarra"
      ],
      "text": "Bajo yo."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!baja:ibarra"
      ],
      "text": "¿Y me deja el timón, capitán? ¿Después de lo de ayer?"
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!baja:ibarra"
      ],
      "text": "No."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!baja:ibarra"
      ],
      "text": "Yo tampoco se lo dejo a usted. Así que aquí nos quedamos los dos, mirándonos."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "baja:ibarra"
      ],
      "text": "Somos dos, capitán. Uno baja y el otro cuida el timón. Bajo yo: usted ya sabe quiénes son, y yo quiero verles la cara."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "baja:ibarra"
      ],
      "text": "Vaya. El timón va a estar donde lo dejó."
     },
     {
      "who": "quiroga",
      "si": [
       "encerrado:ibarra",
       "!baja:quiroga"
      ],
      "text": "Yo no puedo bajar. Alguien tiene que cuidar el timón, y a quien está en el calabozo."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:ibarra",
       "!encerrado:ibarra",
       "!baja:quiroga",
       "!solo_uno"
      ],
      "text": "El timón no se queda solo. Yo me quedo. Lo de abajo es cosa suya."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:ibarra",
       "!encerrado:ibarra",
       "!baja:quiroga",
       "solo_uno"
      ],
      "text": "El timón no se queda solo. Yo me quedo. Lo de abajo lo dejo en sus manos."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "!baja:ibarra"
      ],
      "text": "Yo me quedo con el timón. Si alguien quiere venir a discutirme el rumbo, que sea después."
     },
     {
      "si": [
       "nadie_arriba",
       "!solo"
      ],
      "text": "Nadie se queda en el puente. No alcanzan. Traban el timón con una correa y apagan la luz."
     },
     {
      "si": [
       "nadie_arriba",
       "solo"
      ],
      "text": "Nadie se queda en el puente. El timón queda trabado con una correa, y la luz, apagada."
     },
     {
      "who": [
       "clara",
       "vera",
       "greta",
       "nico",
       "noemi",
       "robles",
       "maidana",
       "dante",
       "amparo",
       "quiroga",
       "ibarra"
      ],
      "si": [
       "!nadie_arriba"
      ],
      "text": "La radio no llega hasta esa cubierta. Entre el frío y tanto blindaje, no pasa nada."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!baja:ibarra"
      ],
      "text": "O sea que van a despertar a gente que no sabe nada, y lo que sepa lo va a saber por quien la despierte. Cuéntenles la verdad."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!baja:ibarra"
      ],
      "text": "Cuéntenles lo que saben. No lo que suponen."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "baja:ibarra"
      ],
      "text": "Va a despertar gente que no sabe nada de lo que pasó. Cuénteles lo que sabe, Ibarra. No lo que supone."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "baja:ibarra"
      ],
      "text": "Si supiera más, no tendría que suponer."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:ibarra",
       "!baja:quiroga",
       "!solo_uno"
      ],
      "text": "Van a despertar gente que no sabe nada de lo que pasó. Cuéntenles lo que saben. No lo que suponen."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:ibarra",
       "!baja:quiroga",
       "solo_uno"
      ],
      "text": "Va a despertar gente que no sabe nada de lo que pasó. Cuénteles lo que sabe. No lo que supone."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "!baja:ibarra",
       "!solo_uno"
      ],
      "text": "Van a despertar gente que no sabe nada de lo que pasó. Cuéntenles todo. Que el capitán no está, y por qué."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "!baja:ibarra",
       "solo_uno"
      ],
      "text": "Va a despertar gente que no sabe nada de lo que pasó. Cuénteles todo. Que el capitán no está, y por qué."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "elige_grupo",
       "!con:amparo"
      ],
      "text": "Bajan {bajan}. Más gente es más calor, y ahí abajo el calor los despierta. El resto cuida los pasillos."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "clara",
       "nico",
       "vera"
      ],
      "si": [
       "elige_grupo",
       "con:amparo"
      ],
      "text": "Bajan {bajan}. Amparo ya está de este lado, así que abajo va a despertar uno menos: lo compensa alguien de aquí. Más que eso es demasiado calor, y el calor los despierta. El resto cuida los pasillos."
     },
     {
      "elige": "bajan",
      "si": [
       "elige_grupo"
      ],
      "bajan": true,
      "titulo": "¿Quiénes bajan?",
      "nota": "Bajan {bajan}. Los demás esperan arriba y no se pueden llamar. Quien saque a cada dormido de su cuna le va a contar lo que pasó a su manera: de eso depende en quién confíe."
     },
     {
      "who": [
       "vera",
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "despensa_min:1"
      ],
      "text": "{despensa} en la despensa. Con ese frío, el que baja sin comer lo nota."
     },
     {
      "who": "vera",
      "si": [
       "!despensa_min:1"
      ],
      "text": "La despensa está vacía. Les doy agua caliente. Es lo que hay."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:vera",
       "!despensa_min:1"
      ],
      "text": "La despensa está vacía. Se baja con el estómago como esté."
     },
     {
      "elige": "racion",
      "titulo": "¿Cuánta comida se reparte?",
      "nota": "Quedan en la despensa: {despensa}. No se produce más.",
      "si": [
       "despensa_min:1"
      ],
      "opciones": [
       {
        "v": "entera",
        "name": "Ración entera",
        "si": [
         "despensa_min:2"
        ],
        "text": "Gasta dos cajas. Todos juegan este capítulo con 3 más de vida."
       },
       {
        "v": "media",
        "name": "Media ración",
        "text": "Gasta una caja. Todos empiezan con su vida de siempre.",
        "marca": true
       },
       {
        "v": "ayuno",
        "name": "Nada",
        "text": "No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán."
       }
      ]
     },
     {
      "fx": "mapa",
      "text": "La compuerta se cierra detrás y el hielo la traba. La cubierta está a oscuras, y el aliento se queda flotando."
     },
     {
      "who": [
       "nico",
       "vera",
       "clara",
       "dante",
       "maidana",
       "noemi",
       "greta",
       "robles",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Están todos aquí. Parados, a mitad de un paso."
     },
     {
      "who": [
       "greta",
       "noemi",
       "amparo",
       "robles",
       "maidana",
       "clara",
       "vera",
       "nico",
       "dante",
       "ibarra",
       "quiroga"
      ],
      "text": "Mejor no acercarse de más. El cuerpo calienta, y un láser calienta más. A cuatro pasos casi no lo notan. Al lado, sí."
     },
     {
      "who": [
       "dante",
       "nico",
       "maidana",
       "robles"
      ],
      "otro": true,
      "text": "Se rompen fácil, por lo menos."
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "nico",
       "clara",
       "noemi",
       "greta",
       "vera",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Esos tres del fondo no están quietos. Primero ellos."
     },
     {
      "who": [
       "greta",
       "nico",
       "vera",
       "noemi",
       "clara",
       "amparo",
       "dante",
       "robles",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "text": "Y al fondo hay una cuna con luz. Esa tiene que ser la de Duarte."
     }
    ],
    "encendida": [
     {
      "text": "La cuna zumba y empieza a gotear. Hasta que se abra, calienta todo lo que tiene alrededor."
     }
    ],
    "despiertan": [
     {
      "who": [
       "nico",
       "vera",
       "clara",
       "dante",
       "amparo",
       "noemi",
       "greta",
       "robles",
       "maidana",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo_uno"
      ],
      "text": "Se movió. Ese se movió."
     },
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "greta",
       "noemi",
       "lucio",
       "duarte",
       "clara",
       "nico",
       "vera",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo_uno"
      ],
      "otro": true,
      "text": "Somos nosotros. Lo estamos despertando nosotros."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "solo_uno"
      ],
      "text": "Se movió. Es el calor. Lo estoy despertando yo."
     }
    ],
    "galeria": [
     {
      "who": [
       "greta",
       "robles",
       "noemi",
       "clara",
       "maidana",
       "vera",
       "dante",
       "nico",
       "duarte",
       "amparo",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "El piso cedió. Por ahí se cae a los tanques, y de los tanques no se vuelve."
     },
     {
      "who": "duarte",
      "text": "Queda una plancha sana en cada corte. El resto lo cruzo con el gancho. A los de ellos los tiro. A los nuestros los paso."
     },
     {
      "who": "duarte",
      "at": [
       16,
       4
      ],
      "si": [
       "hielo:16,4"
      ],
      "text": "Ese grande se congeló justo al borde. Desde este lado del hueco, en línea recta, lo engancho y se va abajo."
     },
     {
      "who": [
       "robles",
       "greta",
       "maidana",
       "noemi",
       "nico",
       "dante",
       "clara",
       "vera"
      ],
      "si": [
       "sin:duarte"
      ],
      "text": "Queda una plancha sana en cada corte. Hay que dar la vuelta."
     }
    ],
    "fondo": [
     {
      "who": [
       "clara",
       "greta",
       "vera",
       "nico",
       "noemi",
       "robles",
       "dante",
       "maidana",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "cuna:amparo"
      ],
      "text": "Detrás de la carga hay luz. Es otra cuna. La taparon con cajas."
     },
     {
      "who": "amparo",
      "si": [
       "!cuna:amparo"
      ],
      "text": "Aquí estaba la mía. ¿Siempre tuvo esas cajas delante? Desde adentro no se nota que a una la están escondiendo."
     },
     {
      "who": [
       "clara",
       "greta",
       "vera",
       "nico",
       "robles",
       "dante",
       "maidana",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!cuna:amparo",
       "sin:amparo"
      ],
      "text": "Un hueco con la forma de una cápsula. De aquí subió el riel la de Amparo. La habían tapado con cajas."
     },
     {
      "who": "duarte",
      "text": "Yo cargué esta cubierta. Esas cajas no las puse yo ahí."
     }
    ],
    "pasillo": [
     {
      "who": [
       "maidana",
       "robles",
       "dante",
       "greta",
       "noemi",
       "nico",
       "clara",
       "vera",
       "lucio",
       "duarte",
       "ibarra",
       "quiroga"
      ],
      "text": "Se estrecha. De frente no pasan más de dos. Ni de los nuestros ni de los suyos."
     },
     {
      "who": "amparo",
      "si": [
       "cuna:amparo"
      ],
      "text": "Un pasillo. Bien. Un pasillo es bueno. Ahí van todos juntos, y a mí me gustan juntos. Lo digo por las cargas."
     },
     {
      "who": [
       "robles",
       "noemi",
       "clara",
       "nico",
       "vera",
       "greta",
       "dante",
       "maidana"
      ],
      "text": "Oigo a varios. Los de este lado no se congelaron."
     }
    ],
    "puerta": [
     {
      "who": [
       "noemi",
       "vera",
       "clara",
       "nico",
       "greta",
       "robles",
       "dante",
       "maidana",
       "duarte",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "La tercera cuna. Contra la pared, sin número."
     },
     {
      "who": "duarte",
      "text": "Esa la bajó el capitán en persona. De noche. Yo firmé que no la había visto."
     }
    ],
    "deposito": [
     {
      "who": [
       "robles",
       "greta",
       "noemi",
       "maidana",
       "clara",
       "nico",
       "dante",
       "vera",
       "lucio",
       "amparo",
       "duarte",
       "ibarra",
       "quiroga"
      ],
      "text": "El depósito. Se congelaron todos mirando hacia la misma pared."
     },
     {
      "who": "duarte",
      "text": "Entraron por este lado y llegaron hasta donde pudieron. Esa pared no la pudieron tirar. La bodega está un par de salas más atrás, y se entra por otro lado."
     },
     {
      "who": [
       "greta",
       "robles",
       "maidana",
       "noemi",
       "clara",
       "dante",
       "nico",
       "vera",
       "lucio",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:duarte"
      ],
      "text": "Entraron por este lado y llegaron hasta donde pudieron. Esa pared no la pudieron tirar. La bodega está un par de salas más atrás, y se entra por otro lado."
     },
     {
      "who": "duarte",
      "text": "El montacargas está ahí, en el rincón. Es la única forma de subir. Quedó abajo la última vez que lo usé, y el mando tiene luz."
     },
     {
      "who": [
       "clara",
       "nico",
       "noemi",
       "vera",
       "greta",
       "dante",
       "robles",
       "maidana",
       "lucio",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:duarte"
      ],
      "text": "El montacargas está ahí, en el rincón. Es la única forma de subir. Quedó abajo, y el mando tiene luz."
     },
     {
      "who": "amparo",
      "si": [
       "con:duarte"
      ],
      "text": "Son muchos. ¿Son muchos? Son muchos. Y nosotros también, que es el problema."
     }
    ],
    "entrada": [
     {
      "who": "duarte",
      "text": "Ese control es la calefacción del depósito. Si lo encendemos, se derrite todo el hielo de la sala y despiertan todos a la vez."
     },
     {
      "who": [
       "greta",
       "robles",
       "noemi",
       "clara",
       "maidana",
       "dante",
       "nico",
       "vera",
       "amparo",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:duarte"
      ],
      "text": "Este control es la calefacción del depósito. Si se enciende, se derrite todo el hielo de la sala y despiertan todos a la vez."
     },
     {
      "who": "lucio",
      "si": [
       "!solo_uno"
      ],
      "text": "Entonces conviene pelear aquí, juntos y a cubierto. Por esta entrada no pueden venir muchos a la vez, y yo cubro con el escudo."
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "noemi",
       "greta",
       "clara",
       "nico",
       "duarte",
       "amparo",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "sin:lucio",
       "!solo_uno"
      ],
      "otro": true,
      "text": "Entonces conviene pelear aquí, juntos y a cubierto. Por esta entrada no pueden venir muchos a la vez."
     },
     {
      "who": "amparo",
      "si": [
       "!solo_uno"
      ],
      "text": "Y cuando se amontonen, una carga. Se van a amontonar. Se amontonan siempre. Una carga en el medio."
     },
     {
      "who": [
       "nico",
       "clara",
       "noemi",
       "vera",
       "greta",
       "dante",
       "robles",
       "maidana",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo_uno"
      ],
      "otro": true,
      "text": "O no encendemos nada. Pasamos entre ellos uno a uno, con cuidado, hasta el montacargas, y nos vamos."
     },
     {
      "who": [
       "maidana",
       "greta",
       "dante",
       "robles",
       "duarte",
       "noemi",
       "clara",
       "nico",
       "lucio",
       "vera",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo_uno"
      ],
      "otro": true,
      "text": "También se puede. Pero los que dejemos congelados van a seguir aquí. El día que algo los caliente, suben por nosotros."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "solo_uno"
      ],
      "text": "Puedo encenderlo y esperarlos aquí, a cubierto: por esta entrada no pueden venir muchos a la vez."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "solo_uno"
      ],
      "text": "O pasar entre ellos con cuidado, hasta el montacargas, y dejarlos congelados. Pero el día que algo los caliente, suben por nosotros."
     }
    ],
    "calefaccion": [
     {
      "text": "Los caños golpean dentro de los mamparos. El aire se vuelve tibio, y el hielo del depósito se afloja y cae."
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "duarte",
       "noemi",
       "greta",
       "clara",
       "nico",
       "lucio",
       "vera",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!solo_uno"
      ],
      "text": "Están despertando. Todos. Atrás, a la entrada."
     },
     {
      "who": [
       "nico",
       "vera",
       "noemi",
       "dante",
       "maidana",
       "robles",
       "clara",
       "greta",
       "amparo",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "solo_uno"
      ],
      "text": "Están despertando. Todos. Atrás, a la entrada."
     }
    ],
    "despierta_duarte": [
     {
      "who": "duarte",
      "text": "¿Llegamos?"
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi"
      ],
      "text": "No. Quédese sentado un momento. Mire mi dedo."
     },
     {
      "who": "duarte",
      "si": [
       "por:noemi"
      ],
      "text": "Miro el dedo. ¿Me descuentan los días que dormí?"
     },
     {
      "who": "greta",
      "si": [
       "por:greta"
      ],
      "text": "Ni cerca. Y le aviso que le corté la calefacción. Perdón por eso."
     },
     {
      "who": "duarte",
      "si": [
       "por:greta"
      ],
      "text": "Usted es la que suelda. Me acuerdo. Me rayó una pasarela entera."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana"
      ],
      "text": "No, contramaestre. Arriba."
     },
     {
      "who": "duarte",
      "si": [
       "por:maidana"
      ],
      "text": "Maidana. Si vino usted a buscarme, es que se quedaron sin gente amable."
     },
     {
      "who": "nico",
      "si": [
       "por:nico"
      ],
      "text": "No, señor. Falta… No sabemos cuánto falta."
     },
     {
      "who": "duarte",
      "si": [
       "por:nico"
      ],
      "text": "Mandaron al grumete. Está peor de lo que pensaba."
     },
     {
      "who": "clara",
      "si": [
       "por:clara"
      ],
      "text": "No llegamos. Yo también dormí. Se pasa en un rato, salvo el frío."
     },
     {
      "who": "duarte",
      "si": [
       "por:clara"
      ],
      "text": "Tengo dos hijas de su edad. Dígame que alguien les siguió mandando el sueldo."
     },
     {
      "who": "dante",
      "si": [
       "por:dante"
      ],
      "text": "No. Y arriba hay enjambre. Aquí también."
     },
     {
      "who": "duarte",
      "si": [
       "por:dante"
      ],
      "text": "Así se da una noticia, sí, señor. Sin sentarse."
     },
     {
      "who": "robles",
      "si": [
       "por:robles"
      ],
      "text": "Teniente Robles. No llegamos, y vamos a necesitar ese gancho."
     },
     {
      "who": "duarte",
      "si": [
       "por:robles"
      ],
      "text": "El gancho está incluido en el sueldo, teniente. Lo que hay enfrente, no."
     },
     {
      "who": "vera",
      "si": [
       "por:vera"
      ],
      "text": "No llegamos. Tome, está caliente. No es café, pero está caliente."
     },
     {
      "who": "duarte",
      "si": [
       "por:vera"
      ],
      "text": "Usted es la de las plantas. Yo le subí la tierra. Cuatro toneladas."
     },
     {
      "who": "vera",
      "si": [
       "por:vera"
      ],
      "text": "Ya no queda ninguna planta, Duarte."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo"
      ],
      "text": "No. No llegamos. Hola. No me conoce, yo también dormía, detrás de unas cajas, es largo."
     },
     {
      "who": "duarte",
      "si": [
       "por:amparo"
      ],
      "text": "Yo conozco a todo lo que subió a esta cubierta. A usted, no."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio"
      ],
      "text": "No. Soy el capitán Lucio. Usted habrá firmado que no me vio."
     },
     {
      "who": "duarte",
      "si": [
       "por:lucio"
      ],
      "text": "Y no lo vi, señor. Sigo sin verlo."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra"
      ],
      "text": "No, Duarte. Y no por falta de ganas."
     },
     {
      "who": "duarte",
      "si": [
       "por:ibarra"
      ],
      "text": "Si baja el primer oficial en persona, la cosa está fea."
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga"
      ],
      "text": "No. Lo necesito de pie."
     },
     {
      "who": "duarte",
      "si": [
       "por:quiroga"
      ],
      "text": "De pie, capitán. El sueldo sigue corriendo, supongo."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán pelea adelante. No necesito saber más.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Peleamos. Arriba discuten.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Los demás seguimos.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Abordaje. El capitán cayó en su puesto. El mando quedó en discusión.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor.",
      "junta": true
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "!cuna:amparo",
       "!dicho:carga=confiesa"
      ],
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "!cuna:amparo",
       "dicho:carga=confiesa"
      ],
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió, y por eso estoy despierto.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:capitan",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:contra",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:duda",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:sola",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y el capitán murió.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "cuenta:capitan"
      ],
      "text": "A mí el capitán me pagó por adelantado y no me mintió: me dijo que no preguntara. Con eso comió mi familia. Sigo trabajando para él."
     },
     {
      "who": "duarte",
      "si": [
       "cuenta:contra"
      ],
      "text": "Me pagaron por no preguntar. Nadie me dijo que se iba a morir gente por no preguntar. Eso no estaba en el precio."
     },
     {
      "who": "duarte",
      "si": [
       "cuenta:duda"
      ],
      "text": "O sea que nadie sabe nada. Bien. Yo tampoco: me pagaron para eso."
     },
     {
      "who": "duarte",
      "si": [
       "cuenta:sola"
      ],
      "text": "Muerto. Entonces, ¿quién me debe el sueldo?"
     },
     {
      "who": "duarte",
      "text": "Y este gancho mueve contenedores. Un bicho de esos pesa menos. Uno de los nuestros, también."
     },
     {
      "who": "duarte",
      "text": "¿Bajaron por la compuerta? Entonces ya está trabada. Se vuelve por el montacargas, al fondo de todo."
     }
    ],
    "despierta_amparo": [
     {
      "who": "amparo",
      "text": "La dejé encendida. ¿La apagaron? No la apaguen. ¿O había que apagarla? Perdón. Hola."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi"
      ],
      "text": "Respire. Otra vez. ¿Cómo se llama?"
     },
     {
      "who": "amparo",
      "si": [
       "por:noemi"
      ],
      "text": "Amparo. Técnica de carga. Hablo mucho cuando estoy nerviosa. Estoy nerviosa."
     },
     {
      "who": "greta",
      "si": [
       "por:greta"
      ],
      "text": "¿Encendida qué?"
     },
     {
      "who": "amparo",
      "si": [
       "por:greta"
      ],
      "text": "La máquina de la bodega. ¿Usted es ingeniera? Se le nota, es la primera que pregunta por la máquina y no por mí."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana"
      ],
      "text": "Baje la voz."
     },
     {
      "who": "amparo",
      "si": [
       "por:maidana"
      ],
      "text": "Bajo la voz. Sí. Bajo. ¿Por qué bajo la voz?"
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana"
      ],
      "text": "Mire a su derecha. Despacio."
     },
     {
      "who": "nico",
      "si": [
       "por:nico"
      ],
      "text": "¡Está viva! Perdón. Es que no figuraba en ninguna lista."
     },
     {
      "who": "amparo",
      "si": [
       "por:nico"
      ],
      "text": "¿Cómo que no figuro? Yo firmé un contrato. Lo firmé dos veces."
     },
     {
      "who": "clara",
      "si": [
       "por:clara"
      ],
      "text": "Tranquila. Yo también desperté sin entender nada. Soy Clara, de la radio."
     },
     {
      "who": "amparo",
      "si": [
       "por:clara"
      ],
      "text": "Amparo. Usted me cae bien. ¿Siempre hace tanto frío?"
     },
     {
      "who": "dante",
      "si": [
       "por:dante"
      ],
      "text": "¿Puede caminar?"
     },
     {
      "who": "amparo",
      "si": [
       "por:dante"
      ],
      "text": "Puedo caminar. Puedo hablar. Las dos cosas a la vez también, no sé si es una ventaja."
     },
     {
      "who": "robles",
      "si": [
       "por:robles"
      ],
      "text": "Teniente Robles. Nombre y puesto."
     },
     {
      "who": "amparo",
      "si": [
       "por:robles"
      ],
      "text": "Amparo, técnica de carga. ¿Así, corto? ¿Está bien así?"
     },
     {
      "who": "vera",
      "si": [
       "por:vera"
      ],
      "text": "Tómese esto, despacio. Yo me quedo aquí hasta que deje de temblar."
     },
     {
      "who": "amparo",
      "si": [
       "por:vera"
      ],
      "text": "No es frío. Bueno, es frío. Pero también soy yo."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte"
      ],
      "text": "Duarte, contramaestre. Yo cargué esta cubierta y a usted no la cargué."
     },
     {
      "who": "amparo",
      "si": [
       "por:duarte"
      ],
      "text": "Subí última, de noche, con la máquina. Usted estaba. Firmó un papel sin mirarme."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio"
      ],
      "text": "No está en la lista, Amparo. Yo tampoco. Conviene que nos llevemos bien."
     },
     {
      "who": "amparo",
      "si": [
       "por:lucio"
      ],
      "text": "¿Hay lista? ¿Y quién es usted, si no está en la lista?"
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra"
      ],
      "text": "¿Encendida qué? Dígamelo despacio."
     },
     {
      "who": "amparo",
      "si": [
       "por:ibarra"
      ],
      "text": "La máquina de la bodega. ¿No le contaron? Ay. No le contaron."
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga"
      ],
      "text": "Hizo bien en dejarla encendida, Amparo."
     },
     {
      "who": "amparo",
      "si": [
       "por:quiroga"
      ],
      "text": "Capitán. Qué alivio. ¿Me va a decir ahora qué es?"
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán pelea adelante. No necesito saber más.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Peleamos. Arriba discuten.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Los demás seguimos.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Abordaje. El capitán cayó en su puesto. El mando quedó en discusión.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor.",
      "junta": true
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "!cuna:amparo",
       "!dicho:carga=confiesa"
      ],
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "!cuna:amparo",
       "dicho:carga=confiesa"
      ],
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió, y por eso estoy despierto.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:capitan",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:contra",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:duda",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:sola",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y el capitán murió.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "cuenta:capitan"
      ],
      "text": "Él me hizo bajar a encenderla. Me temblaban las manos y esperó. No me apuró. Uno que te hace hacer algo malo te apura, ¿no?"
     },
     {
      "who": "amparo",
      "si": [
       "cuenta:contra"
      ],
      "text": "Yo la encendí. Me dieron un botón y una hora, y no me dijeron qué era. ¿Y si es por eso que vienen? ¿Y si es por mí?"
     },
     {
      "who": "amparo",
      "si": [
       "cuenta:duda"
      ],
      "text": "Entonces no saben qué es. Yo esperaba que alguien supiera. Llevo dormida no sé cuánto con esa pregunta."
     },
     {
      "who": "amparo",
      "si": [
       "cuenta:sola"
      ],
      "text": "Era el único que sabía qué encendí. Entonces ahora no lo sabe nadie."
     },
     {
      "who": "amparo",
      "text": "Fue lo último que hice antes de dormir. Una palanca, una luz verde y a la cuna. No sé qué es. De verdad no sé."
     },
     {
      "who": "amparo",
      "text": "Sé de cargas, eso sí. De las que explotan. Tengo {cargas}. Las lanzo y explotan ahí mismo: al del medio lo rompen, y a los de al lado los mandan lejos. A los nuestros también, así que avísenme."
     }
    ],
    "despierta_lucio": [
     {
      "who": "lucio",
      "text": "¿Quién murió?"
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "con_capitan"
      ],
      "text": "¿Es lo primero que pregunta?"
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "con_capitan"
      ],
      "text": "Buenos días para usted también."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "con_capitan"
      ],
      "text": "El capitán, no. Si eso es lo que quiere saber."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "con_capitan"
      ],
      "text": "¿Qué? Nadie. Digo, no el capitán. ¿Usted quién es?"
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "con_capitan"
      ],
      "text": "¿Por qué pregunta eso?"
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "con_capitan"
      ],
      "text": "El que manda, no."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "con_capitan"
      ],
      "text": "El capitán Quiroga está al mando. ¿Con quién hablo?"
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "con_capitan"
      ],
      "text": "Qué manera de despertarse. El capitán está vivo."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "con_capitan"
      ],
      "text": "El capitán, no, señor. Me acuerdo de usted. Quiero decir: no me acuerdo."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "con_capitan",
       "!cuna:amparo"
      ],
      "text": "El capitán, no. ¿Siempre se despierta así? Yo pregunté por una máquina."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "con_capitan",
       "cuna:amparo"
      ],
      "text": "Eso pregunté yo. No, yo pregunté por la máquina. El capitán está vivo, me dijeron."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "con_capitan"
      ],
      "text": "Todavía nadie que a usted le importe. ¿Quién es?"
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga"
      ],
      "text": "Yo, no."
     },
     {
      "who": "lucio",
      "si": [
       "con_capitan",
       "!por:quiroga"
      ],
      "text": "Lucio. Soy el reemplazo del capitán. Me despiertan si él muere, y solo si él muere. ¿Por qué estoy despierto?"
     },
     {
      "who": "lucio",
      "si": [
       "por:quiroga"
      ],
      "text": "Entonces no debería estar despierto, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga"
      ],
      "text": "No. Pero somos los que somos."
     },
     {
      "who": "@por",
      "si": [
       "con_capitan",
       "!por:quiroga"
      ],
      "text": "Porque no alcanzamos."
     },
     {
      "who": "@por",
      "si": [
       "!con_capitan"
      ],
      "text": "El capitán."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan"
      ],
      "text": "Lucio. Soy su reemplazo. Dormí todo el viaje para no tener que oír eso."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi"
      ],
      "text": "A usted no lo dormí yo. Me acordaría."
     },
     {
      "who": "lucio",
      "si": [
       "por:noemi"
      ],
      "text": "Me durmieron en puerto. Subí con la tapa cerrada, y se le pidió al capitán que no lo comentara."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio.",
      "junta": true
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué.",
      "junta": true
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino.",
      "junta": true
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas.",
      "junta": true
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique.",
      "junta": true
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán pelea adelante. No necesito saber más.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Peleamos. Arriba discuten.",
      "junta": true
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Los demás seguimos.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí.",
      "junta": true
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Abordaje. El capitán cayó en su puesto. El mando quedó en discusión.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión.",
      "junta": true
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él.",
      "junta": true
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor.",
      "junta": true
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega.",
      "junta": true
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "!cuna:amparo",
       "!dicho:carga=confiesa"
      ],
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "!cuna:amparo",
       "dicho:carga=confiesa"
      ],
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan.",
      "junta": true
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió, y por eso estoy despierto.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:capitan",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:contra",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:duda",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa.",
      "junta": true
     },
     {
      "who": "@por",
      "si": [
       "cuenta:sola",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y el capitán murió.",
      "junta": true
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:capitan",
       "por:quiroga"
      ],
      "text": "A mí no hace falta contármelo, capitán. Dígame cuántos quedan, y cuántos hacen preguntas."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:capitan",
       "!por:quiroga"
      ],
      "text": "Es lo que esperaba oír. Quiroga hace lo que hay que hacer. Estoy con él, y con quien esté con él."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:contra"
      ],
      "text": "Hace bien en preguntar. Nadie debería morir sin saber por qué. Cuente conmigo."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:duda"
      ],
      "text": "Hace bien en no tomar partido. Yo tampoco lo haría, todavía."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:sola"
      ],
      "text": "Entonces hay alguien sentado en su lugar. Cuénteme quién, y qué piensan los demás."
     },
     {
      "si": [
       "!por:quiroga"
      ],
      "text": "Lo dice como si lo hubiera ensayado."
     },
     {
      "who": "lucio",
      "si": [
       "con_capitan"
      ],
      "text": "Traigo un sobre con órdenes, por si el capitán falta. Está sellado. Mientras él viva, no lo abro. Ni me lo pidan."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan"
      ],
      "text": "Traigo un sobre sellado, con órdenes para cuando falte el capitán. Lo voy a abrir arriba. Conviene que lo vean todos."
     },
     {
      "who": "lucio",
      "text": "Y traigo un escudo. El que se pare a mi lado no recibe los golpes: los recibo yo."
     }
    ],
    "despierta_dante": [
     {
      "who": "dante",
      "text": "Dante. Infante. ¿Cuántos son?"
     },
     {
      "who": "nico",
      "si": [
       "por:nico"
      ],
      "text": "Muchos. Hola, Dante."
     },
     {
      "who": "dante",
      "si": [
       "por:nico"
      ],
      "text": "¿Y esa espada?"
     },
     {
      "who": "nico",
      "si": [
       "por:nico"
      ],
      "text": "Es mía."
     },
     {
      "who": "@por",
      "si": [
       "!por:nico"
      ],
      "text": "Muchos. Casi todos, congelados."
     },
     {
      "who": "dante",
      "si": [
       "!por:nico",
       "vive:nico"
      ],
      "text": "¿Mi hermano?"
     },
     {
      "who": "@por",
      "si": [
       "!por:nico",
       "vive:nico",
       "sin:nico"
      ],
      "text": "Vivo. Y crecido. Ya lo va a ver."
     },
     {
      "who": "nico",
      "si": [
       "!por:nico"
      ],
      "text": "Aquí, Dante."
     },
     {
      "who": "dante",
      "si": [
       "murio:nico"
      ],
      "text": "¿Y mi hermano? ¿Dónde está Nico?"
     },
     {
      "si": [
       "murio:nico"
      ],
      "text": "{por} no contesta. Con eso alcanza."
     }
    ],
    "despierta_robles": [
     {
      "who": "robles",
      "text": "Teniente Robles. ¿Situación?"
     },
     {
      "who": "@por",
      "text": "Frío, enjambre congelado y más gente por despertar. Levántese despacio."
     },
     {
      "who": "robles",
      "text": "Despacio, no. ¿Dónde me pongo?"
     }
    ],
    "despierta_clara": [
     {
      "who": "clara",
      "text": "¿Alguien contestó? Soñé que alguien contestaba."
     },
     {
      "who": "@por",
      "text": "Todavía no, Clara. Pero te estábamos buscando."
     },
     {
      "who": "clara",
      "text": "Dame el proyector. Y no me cuentes nada hasta que sienta las manos."
     }
    ],
    "final": [
     {
      "text": "El montacargas sube a los tirones. Nadie habla hasta que se ve luz arriba."
     },
     {
      "fx": "telon",
      "lugar": "Comedor"
     },
     {
      "si": [
       "!cayeron",
       "!bajas"
      ],
      "text": "Vuelven todos. En el comedor hay que traer sillas de otro lado."
     },
     {
      "si": [
       "!cayeron",
       "bajas"
      ],
      "text": "Vuelven todos. En el comedor, algunas de las sillas vacías dejan de estarlo."
     },
     {
      "si": [
       "cayeron"
      ],
      "text": "Comedor. Hay sillas nuevas y sillas vacías, y nadie sabe bien dónde sentarse."
     },
     {
      "who": [
       "noemi",
       "vera",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "cayeron"
      ],
      "text": "{cayeron}. Bajamos a buscar gente."
     },
     {
      "who": "quiroga",
      "si": [
       "con:lucio"
      ],
      "text": "Lucio."
     },
     {
      "who": "lucio",
      "si": [
       "con:quiroga"
      ],
      "text": "Capitán. Me alegra no tener que hacer mi trabajo. Todavía."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "con:lucio"
      ],
      "text": "Un reemplazo. Trajo un reemplazo y no se lo dijo a su primer oficial."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "con:lucio"
      ],
      "text": "Se lo digo ahora."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "con:quiroga",
       "con:lucio",
       "sin:ibarra"
      ],
      "text": "No sabía que hubiera un reemplazo, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "con:lucio",
       "sin:ibarra",
       "!solo"
      ],
      "text": "No lo sabía nadie. Así funciona."
     },
     {
      "who": "lucio",
      "si": [
       "sin:quiroga",
       "con:ibarra"
      ],
      "text": "Está sentado en mi lugar, Ibarra."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga",
       "con:lucio"
      ],
      "text": "Estaba vacío. Y yo no dormía."
     },
     {
      "who": "lucio",
      "si": [
       "sin:quiroga",
       "sin:ibarra"
      ],
      "text": "Esa era la silla del capitán. Por hoy la dejo vacía."
     },
     {
      "who": "lucio",
      "si": [
       "sin:quiroga"
      ],
      "text": "El sobre se abre mañana, en esta mesa. Hoy nadie está para oír órdenes."
     },
     {
      "who": "amparo",
      "si": [
       "con:quiroga",
       "cree:amparo=capitan"
      ],
      "text": "Capitán, sigue encendida. Quería que lo supiera. La dejé como me pidió."
     },
     {
      "who": "amparo",
      "si": [
       "con:quiroga",
       "cree:amparo=contra"
      ],
      "text": "Capitán, ¿qué encendí? Se lo pregunto delante de todos, que si no, me pongo a hablar de otra cosa."
     },
     {
      "who": "quiroga",
      "si": [
       "con:amparo",
       "cree:amparo=contra"
      ],
      "text": "Algo que tiene que seguir encendido."
     },
     {
      "who": "amparo",
      "si": [
       "con:quiroga",
       "desperto:amparo",
       "!cree:amparo=capitan",
       "!cree:amparo=contra"
      ],
      "text": "¿Aquí se come siempre tan callado?"
     },
     {
      "who": "amparo",
      "si": [
       "!cuna:amparo"
      ],
      "text": "Hay caldo. Yo también llegué así, sin entender nada. Se pasa. Bueno, no se pasa, pero hay caldo."
     },
     {
      "who": "amparo",
      "si": [
       "sin:quiroga"
      ],
      "text": "La máquina de la bodega sigue encendida, supongo. Lo digo porque el que sabía para qué era…"
     },
     {
      "who": "amparo",
      "si": [
       "!cuna:amparo",
       "con:quiroga",
       "con:duarte",
       "!dicho:carga=confiesa"
      ],
      "text": "Usted cargó la bodega, ¿no? Entonces la conoce. La refrigeración. La que yo encendí. La refrigeración."
     },
     {
      "who": "duarte",
      "si": [
       "!cuna:amparo",
       "con:quiroga",
       "con:amparo",
       "!dicho:carga=confiesa"
      ],
      "text": "Esa bodega no tiene refrigeración."
     },
     {
      "si": [
       "!cuna:amparo",
       "con:quiroga",
       "con:amparo",
       "con:duarte",
       "!dicho:carga=confiesa"
      ],
      "text": "Amparo mira al capitán. El capitán no levanta la vista del plato."
     },
     {
      "who": "duarte",
      "si": [
       "con:quiroga"
      ],
      "text": "Yo mismo cerré esa bodega, capitán, y usted no me dijo qué había adentro. Tampoco se lo pregunté."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "greta",
       "nico"
      ],
      "si": [
       "mintio",
       "con:duarte"
      ],
      "text": "Por eso no quiso subirlo aquel día, capitán. «Duarte se queda con la carga»."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "con:quiroga",
       "!solo"
      ],
      "text": "Ya estamos todos los que quedamos, capitán. ¿Nos va a decir qué llevamos, y por qué no vamos a ese planeta?"
     },
     {
      "who": "quiroga",
      "si": [
       "!solo"
      ],
      "text": "Mañana, en esta mesa. Hoy coman y duerman, que ya hicieron bastante."
     },
     {
      "si": [
       "con:quiroga",
       "!solo"
      ],
      "text": "Nadie insiste. Pero esa noche, en las literas, nadie habla de otra cosa."
     },
     {
      "text": "Cuando se apagan las luces, se oye algo que camina por afuera del casco. Después se oyen muchos más."
     }
    ]
   },
   "tropa": [
    {
     "id": "amparo",
     "protocolo": false,
     "sin": "noemi"
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "robles",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    }
   ],
   "helada": {
    "cupo": 2,
    "arriba": [
     "quiroga",
     "ibarra"
    ],
    "orden": [
     "maidana",
     "nico",
     "noemi",
     "amparo",
     "greta",
     "dante",
     "robles",
     "clara",
     "vera"
    ],
    "cunas": [
     "duarte",
     "amparo",
     "lucio"
    ],
    "tropa": [
     "dante",
     "robles",
     "clara"
    ],
    "versiones": {
     "capitan": 2,
     "contra": -2,
     "duda": 0
    },
    "mentira": -0.5,
    "cargas": 4
   },
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": false
   },
   "despensa": {
    "cajas": 3
   },
   "voces": [
    "vera"
   ]
  },
  {
   "id": "sacudida",
   "numero": 8,
   "titulo": "La sacudida",
   "lugar": "Nave",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "greta",
    "nico",
    "noemi"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Comedor"
     },
     {
      "si": [
       "!solo"
      ],
      "text": "Es de mañana, o por lo menos eso dice el reloj del comedor. Por primera vez en semanas están todos sentados a la misma mesa."
     },
     {
      "who": [
       "vera",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!solo",
       "despensa_min:1"
      ],
      "text": "Esto es todo lo que queda en la despensa: {despensa}. Siéntense, que hoy se come en la mesa."
     },
     {
      "who": [
       "vera",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!solo",
       "!despensa_min:1"
      ],
      "text": "No queda nada en la despensa, así que hoy hay agua caliente. Siéntense igual."
     },
     {
      "elige": "racion",
      "titulo": "¿Cuánta comida se reparte?",
      "nota": "Quedan en la despensa: {despensa}. No se produce más.",
      "si": [
       "despensa_min:1"
      ],
      "opciones": [
       {
        "v": "entera",
        "name": "Ración entera",
        "si": [
         "despensa_min:2"
        ],
        "text": "Gasta dos cajas. Todos juegan este capítulo con 3 más de vida."
       },
       {
        "v": "media",
        "name": "Media ración",
        "text": "Gasta una caja. Todos empiezan con su vida de siempre.",
        "marca": true
       },
       {
        "v": "ayuno",
        "name": "Nada",
        "text": "No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora del capitán. Les prometí a todos que iba a contestar sus preguntas en esta mesa, y ya no queda nadie que las haga."
     },
     {
      "who": "ibarra",
      "si": [
       "solo"
      ],
      "text": "Bitácora del primer oficial. Hoy pongo rumbo a ese planeta, y por primera vez no tengo que discutirlo con nadie."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Me despertaron por si había que reemplazar al capitán. Nadie me avisó que iba a tener que reemplazarlos a todos."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Bitácora. Me sigo sentando en la misma silla de siempre, aunque ahora estén todas libres."
     },
     {
      "si": [
       "preso:ibarra",
       "con:quiroga"
      ],
      "text": "La única silla vacía es la de Ibarra, que sigue en el calabozo. Nadie lo menciona, pero todos la miran."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "dicho:planeta=despues"
      ],
      "text": "Capitán, usted dio su palabra. Dijo que iba a contestar en la mesa, con todos sentados, y ya estamos todos sentados."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "robles",
       "dante"
      ],
      "si": [
       "contra",
       "preso:ibarra",
       "dicho:planeta=despues"
      ],
      "text": "Capitán, usted dio su palabra. Dijo que iba a contestar en la mesa. Falta Ibarra, pero los demás estamos todos."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dicho:planeta=despues"
      ],
      "text": "Sí, lo dije."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "dicho:planeta=mision"
      ],
      "text": "Capitán, usted dijo que hay gente que sigue viva porque nosotros vamos hacia ese punto. ¿Quiénes son? Díganos aunque sea un nombre."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "!dicho:planeta=mision",
       "!dicho:planeta=despues"
      ],
      "text": "Capitán, desde el casco vimos un planeta al que podemos llegar. Explíquenos por qué no vamos hacia ahí."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "!preso:ibarra",
       "!dicho:planeta=mision",
       "!dicho:planeta=despues"
      ],
      "text": "El rumbo no cambia."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "!dicho:planeta=mision",
       "!dicho:planeta=despues"
      ],
      "text": "No le pregunté si cambia, le pregunté por qué."
     },
     {
      "who": [
       "greta",
       "noemi",
       "clara",
       "dante"
      ],
      "si": [
       "contra",
       "preso:ibarra",
       "!dicho:planeta=despues"
      ],
      "text": "Ibarra no está en la mesa, así que lo pregunto yo, capitán. ¿Por qué no podemos ir a ese planeta?"
     },
     {
      "si": [
       "contra"
      ],
      "text": "El capitán deja el vaso y apoya las dos manos en la mesa. Todos dejan de comer."
     },
     {
      "who": "quiroga",
      "si": [
       "contra"
      ],
      "text": "Está bien, tienen derecho a saberlo. Lo que llevamos en la bodega…"
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Hoy pongo rumbo a ese planeta. Si alguien no está de acuerdo, que lo diga ahora."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Yo, por ejemplo. Antes de tocar el rumbo hay un sobre que tengo que…"
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "sin:ibarra",
       "sin:lucio",
       "!solo"
      ],
      "text": "Alguien tiene que decidir adónde vamos, y yo no sé leer una carta de navegación. ¿Alguno de ustedes sí?"
     },
     {
      "fx": "vuelco",
      "text": "La mesa se va de costado, con los platos y con todos los que estaban sentados, como si la pared fuera el piso. Un segundo después, los platos quedan flotando."
     },
     {
      "who": [
       "nico",
       "vera",
       "amparo",
       "clara",
       "dante",
       "noemi"
      ],
      "si": [
       "!solo"
      ],
      "text": "¿Qué fue eso? ¿Chocamos con algo?"
     },
     {
      "who": [
       "maidana",
       "robles",
       "duarte",
       "dante",
       "noemi",
       "greta",
       "lucio",
       "ibarra"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "No chocamos. Falló la gravedad: tiró para un costado, y después se apagó."
     },
     {
      "who": [
       "clara",
       "greta",
       "robles",
       "dante",
       "noemi",
       "maidana",
       "nico",
       "vera",
       "amparo",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Lo veo en las cámaras de afuera. El enjambre se prendió del casco en {racimos} racimos, en las puntas de la nave, y está rompiendo todo lo que hay debajo."
     },
     {
      "who": [
       "noemi",
       "nico",
       "dante",
       "amparo",
       "vera",
       "maidana",
       "robles",
       "duarte",
       "greta",
       "ibarra",
       "lucio"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Enciendan las botas magnéticas. Sin gravedad se puede caminar por las paredes igual que por el piso, y por el techo también."
     },
     {
      "who": [
       "greta",
       "maidana",
       "robles",
       "nico",
       "clara",
       "dante",
       "noemi",
       "amparo",
       "vera",
       "lucio",
       "ibarra",
       "quiroga",
       "duarte"
      ],
      "si": [
       "!solo"
      ],
      "text": "Desde adentro no les podemos disparar. Para que se suelten hay que pegarles con algo pesado."
     },
     {
      "who": [
       "duarte",
       "greta",
       "robles",
       "nico",
       "maidana",
       "ibarra",
       "quiroga",
       "lucio",
       "clara",
       "dante",
       "noemi",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Entonces hagamos a propósito lo que recién pasó solo. Desde el puente se puede encender la gravedad de golpe, hacia un lado o hacia el otro, y todo lo que esté suelto cae para ahí."
     },
     {
      "who": [
       "nico",
       "greta",
       "clara",
       "dante",
       "duarte",
       "robles",
       "noemi",
       "maidana",
       "amparo",
       "vera",
       "ibarra",
       "lucio",
       "quiroga"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Y cada punta de la nave tiene una compuerta de carga. Los racimos están justo del otro lado. Si la compuerta está abierta cuando todo caiga hacia ahí, lo que salga les pega de lleno."
     },
     {
      "who": [
       "robles",
       "dante",
       "maidana",
       "clara",
       "noemi",
       "nico",
       "greta",
       "amparo",
       "vera",
       "lucio",
       "quiroga",
       "ibarra",
       "duarte"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Y tenemos con qué pegarles. Los que están entrando son pesados: que nos sigan hasta el pasillo que da a esa compuerta, y van a salir por donde vinieron."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Lo que recién pasó solo lo puedo hacer a propósito. En las puntas hay compuertas de carga, y los racimos están justo del otro lado. Si abro una y enciendo la gravedad para ahí, lo que salga les pega de lleno."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Los que ya entraron me van a servir de peso. Abro la compuerta con la manivela, dejo que me sigan hasta el pasillo, y antes de que descargue me agarro yo."
     },
     {
      "who": "quiroga",
      "si": [
       "preso:ibarra"
      ],
      "text": "Abran el calabozo. Ibarra es quien mejor sabe manejar ese control, y lo necesito en el puente."
     },
     {
      "who": "ibarra",
      "si": [
       "preso:ibarra",
       "con:quiroga"
      ],
      "text": "Cada vez que la nave se rompe me dejan salir, capitán. Voy a empezar a desear que se rompa."
     },
     {
      "who": "ibarra",
      "si": [
       "!solo"
      ],
      "text": "Voy al control. Tarda un rato en cargar y después descarga solo, estén listos o no. Lo único que puedo elegir es para qué lado, así que díganme qué compuerta van a abrir."
     },
     {
      "who": "ibarra",
      "si": [
       "solo"
      ],
      "text": "El control tarda un rato en cargar y después descarga solo. Puedo elegir para qué lado, y con eso me tengo que arreglar."
     },
     {
      "who": [
       "greta",
       "clara",
       "robles",
       "nico",
       "duarte",
       "dante",
       "noemi",
       "maidana",
       "amparo",
       "vera",
       "lucio",
       "quiroga"
      ],
      "si": [
       "sin:ibarra",
       "!solo"
      ],
      "text": "El control tarda un rato en cargar y después descarga solo. Cualquiera de nosotros puede elegir para qué lado, pero el único que sabía hacerlo esperar era Ibarra."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo",
       "sin:ibarra"
      ],
      "text": "El control tarda un rato en cargar y después descarga solo. Si llego a tiempo elijo para qué lado, y si no, elige él."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "robles",
       "maidana",
       "noemi",
       "duarte",
       "greta",
       "dante",
       "clara",
       "lucio",
       "amparo",
       "nico",
       "vera"
      ],
      "si": [
       "!solo",
       "!despiertos_max:5"
      ],
      "otro": true,
      "text": "Están entrando por varios lados a la vez, así que nos repartimos. Quiero por lo menos a alguien en cada sala."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "robles",
       "maidana",
       "noemi",
       "duarte",
       "greta",
       "dante",
       "clara",
       "lucio",
       "amparo",
       "nico",
       "vera"
      ],
      "si": [
       "!solo",
       "despiertos_max:5",
       "!despiertos_max:2"
      ],
      "otro": true,
      "text": "No alcanzamos para cubrir toda la nave, pero nos tenemos que repartir igual. Si alguien no puede solo, que vaya hacia el puente."
     },
     {
      "who": [
       "noemi",
       "greta",
       "duarte",
       "robles",
       "ibarra",
       "quiroga",
       "maidana",
       "clara",
       "dante",
       "lucio",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Nosotros también pesamos. Las botas alcanzan para caminar, pero no van a aguantar ese tirón. Antes de cada descarga, todos a una agarradera."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "robles",
       "noemi",
       "maidana",
       "greta",
       "duarte",
       "dante",
       "clara",
       "lucio",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "!despiertos_max:2"
      ],
      "otro": true,
      "text": "Entonces es así. Antes de cada descarga, uno abre la compuerta con la manivela, los demás llevan al enjambre al pasillo, y todos se agarran. Después la compuerta se cierra sola, y hay que empezar de nuevo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "robles",
       "noemi",
       "maidana",
       "greta",
       "duarte",
       "dante",
       "clara",
       "lucio",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "despiertos_max:2"
      ],
      "otro": true,
      "text": "Entonces es así. Antes de cada descarga, uno de los dos abre la compuerta con la manivela, el otro los lleva al pasillo, y los dos nos agarramos. Después la compuerta se cierra sola, y hay que empezar de nuevo."
     },
     {
      "fx": "mapa",
      "who": [
       "clara",
       "greta",
       "dante",
       "robles",
       "maidana",
       "nico",
       "noemi",
       "duarte",
       "amparo",
       "vera",
       "quiroga",
       "ibarra",
       "lucio"
      ],
      "si": [
       "!solo"
      ],
      "text": "Cuiden a quien esté en el control de la gravedad. Los que vuelan no se caen, y van a ir directo para ahí."
     },
     {
      "fx": "mapa",
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Los que vuelan no se caen con la gravedad. De esos me voy a tener que ocupar yo."
     }
    ],
    "primer_giro": [
     {
      "who": [
       "nico",
       "amparo",
       "clara",
       "vera",
       "dante",
       "noemi",
       "maidana",
       "robles",
       "duarte",
       "greta"
      ],
      "si": [
       "!solo"
      ],
      "text": "Se cayó todo para el costado, de golpe. No sé si me voy a acostumbrar."
     },
     {
      "who": [
       "duarte",
       "greta",
       "robles",
       "noemi",
       "quiroga",
       "ibarra",
       "maidana",
       "clara",
       "dante",
       "lucio",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Ya no pesa nada otra vez. El que se agarró y quedó en una pared puede seguir caminando por ahí."
     },
     {
      "who": [
       "greta",
       "robles",
       "quiroga",
       "ibarra",
       "noemi",
       "duarte",
       "maidana",
       "clara",
       "dante",
       "lucio",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Pero enseguida vuelve a descargar, y hacia otra sala. Es lo mismo de nuevo: abrir la compuerta de ahí, llevarlos al pasillo y agarrarse."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Ya no pesa nada otra vez, y dentro de un rato vuelve a caer todo, hacia otra sala. Tengo que abrir esa compuerta antes, y pensar siempre una descarga por adelantado."
     }
    ],
    "compuerta": [
     {
      "who": [
       "duarte",
       "greta",
       "nico",
       "robles",
       "noemi",
       "clara",
       "dante",
       "maidana",
       "amparo",
       "vera",
       "quiroga",
       "ibarra",
       "lucio"
      ],
      "si": [
       "!solo"
      ],
      "text": "La compuerta está abierta, y va a seguir así hasta la próxima descarga. Cuando la gravedad tire para este lado, todo lo que esté en el pasillo sale por ahí, y eso nos incluye a nosotros."
     },
     {
      "who": [
       "robles",
       "maidana",
       "duarte",
       "greta",
       "noemi",
       "dante",
       "clara",
       "quiroga",
       "ibarra",
       "nico",
       "lucio",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Ahora hay que traerlos. No gasten fuerza en matarlos a todos: mientras estén en el pasillo, son el peso que necesitamos."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "La compuerta está abierta, y va a seguir así hasta la próxima descarga. Cuando la gravedad tire para este lado, todo lo que esté en el pasillo sale por ahí, y yo también si me descuido. No me conviene matarlos a todos: son el peso que necesito."
     },
     {
      "who": "ibarra",
      "si": [
       "piloto:ibarra",
       "!solo"
      ],
      "text": "Avísenme cuándo la quieren abajo, que de eso me encargo yo."
     }
    ],
    "racimo": [
     {
      "text": "El racimo se desprende entero y se aleja girando, con todas las patas buscando algo de qué prenderse."
     },
     {
      "who": [
       "nico",
       "amparo",
       "dante",
       "clara",
       "vera",
       "maidana",
       "robles"
      ],
      "si": [
       "!solo"
      ],
      "text": "¡Se soltó! ¡Funciona!"
     },
     {
      "who": [
       "clara",
       "greta",
       "noemi",
       "duarte",
       "robles",
       "vera",
       "dante",
       "maidana",
       "nico",
       "amparo"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Desde aquí se ve la bodega, y no tiene ni uno solo encima. Dan vueltas alrededor y no la tocan. Rompen todo lo demás."
     },
     {
      "who": "@contra",
      "si": [
       "contra"
      ],
      "text": "Es eso lo que quieren, capitán, y no van a parar hasta tenerlo. Abra la bodega y que se lo lleven."
     },
     {
      "who": "quiroga",
      "si": [
       "contra"
      ],
      "text": "No."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "bodega_perdida"
      ],
      "text": "Esa bodega ya la dimos por perdida. ¿Qué es lo que estamos cuidando?"
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!bodega_perdida",
       "dicho:carga=confiesa"
      ],
      "text": "Usted dijo que era un solo bulto y que no se podía apagar. No dijo que tampoco se pudiera soltar."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!bodega_perdida",
       "dicho:carga=niega"
      ],
      "text": "Usted dijo que eran suministros. ¿Nos vamos a matar todos por unos suministros?"
     },
     {
      "elige": "bodega",
      "si": [
       "contra"
      ],
      "titulo": "¿Qué contesta el capitán?",
      "nota": "La bodega no se abre. Lo que se elige es cómo decirlo.",
      "opciones": [
       {
        "v": "orden",
        "name": "Es una orden",
        "text": "La bodega no se abre, y no se discute."
       },
       {
        "v": "mentira",
        "name": "No buscan nada",
        "text": "Decir que son animales, y que rompen lo que encuentran. No es cierto, y quien los conozca lo va a notar."
       },
       {
        "v": "admite",
        "name": "No puedo decir por qué",
        "text": "Admitir que hay un motivo, y que no lo puede contar.",
        "marca": true
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:bodega=orden"
      ],
      "text": "La bodega no se abre, y es una orden. El que la toque responde ante mí."
     },
     {
      "who": [
       "maidana",
       "robles",
       "lucio"
      ],
      "si": [
       "contra",
       "dec:bodega=orden"
      ],
      "text": "Ya lo oyeron. Cada uno a lo suyo."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "duarte"
      ],
      "si": [
       "contra",
       "dec:bodega=orden"
      ],
      "otro": true,
      "text": "Nos estamos tirando contra las paredes por una puerta cerrada. Quería que alguien lo dijera en voz alta."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:bodega=mentira"
      ],
      "text": "Son animales, no buscan nada. Rompen lo que encuentran, y hoy nos encontraron a nosotros."
     },
     {
      "who": [
       "nico",
       "dante",
       "maidana"
      ],
      "si": [
       "contra",
       "dec:bodega=mentira"
      ],
      "text": "Entonces nos los sacamos de encima y listo. Sigamos."
     },
     {
      "who": "greta",
      "si": [
       "contra",
       "dec:bodega=mentira"
      ],
      "text": "Hace meses que arreglo lo que rompen, capitán, y siempre rompen hacia el mismo lado."
     },
     {
      "who": "duarte",
      "si": [
       "contra",
       "dec:bodega=mentira",
       "sin:greta"
      ],
      "text": "Un animal que no busca nada no da vueltas alrededor de una puerta, capitán."
     },
     {
      "who": "lucio",
      "si": [
       "contra",
       "dec:bodega=mentira"
      ],
      "text": "Hace días que nadie duerme bien. Cualquiera ve cosas donde no las hay. Sigamos."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:bodega=admite"
      ],
      "text": "No puedo abrirla. Hay un motivo, y tampoco se los puedo decir. Ya sé cómo suena. Salgamos de esta, y después piensen de mí lo que quieran."
     },
     {
      "who": [
       "noemi",
       "clara",
       "vera",
       "nico",
       "dante",
       "amparo"
      ],
      "si": [
       "contra",
       "dec:bodega=admite"
      ],
      "text": "Por lo menos esta vez no nos está mintiendo."
     },
     {
      "who": [
       "maidana",
       "robles"
      ],
      "si": [
       "contra",
       "dec:bodega=admite"
      ],
      "text": "No hacía falta que diera explicaciones, capitán."
     },
     {
      "si": [
       "cambio:bodega"
      ],
      "text": "{cambio}"
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora del capitán. Se soltó uno. Yo sé qué es lo que quieren, y no se lo voy a dar."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "con:lucio",
       "!solo"
      ],
      "text": "Lo que quieren está en la bodega. Abrámosla y que se lo lleven, que aquí ya no queda nadie que lo prohíba."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Un momento."
     },
     {
      "si": [
       "!con_capitan",
       "con:lucio",
       "!solo"
      ],
      "text": "Lucio saca el sobre, lo abre delante de todos y lee la hoja. Después la dobla en cuatro y se la guarda."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "La bodega no se abre."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "duarte",
       "clara",
       "nico",
       "dante",
       "robles",
       "maidana",
       "amparo",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "con:lucio",
       "!solo"
      ],
      "text": "¿Qué más dice ese papel?"
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Que nadie iba a estar de acuerdo."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Se soltó uno. Van por la bodega, como estaba previsto."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "sin:lucio",
       "!solo"
      ],
      "text": "Lo que quieren está en la bodega. Si supiera cómo abrirla, se lo daba ahora mismo."
     },
     {
      "who": [
       "greta",
       "duarte",
       "nico",
       "robles",
       "clara",
       "noemi",
       "dante",
       "maidana",
       "amparo",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "sin:lucio",
       "!solo"
      ],
      "otro": true,
      "text": "El capitán era el único que podía, y no le dijo a nadie cómo. Sigamos con los que quedan."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Bitácora. Se soltó uno. Dan vueltas alrededor de la bodega y no la tocan. Me gustaría saber qué hay ahí adentro."
     }
    ],
    "perdido": [
     {
      "si": [
       "perdido:espacio",
       "!acelera"
      ],
      "text": "{perdido} sale de la nave por la compuerta. Por la radio se oye su respiración, cada vez más lejos."
     },
     {
      "si": [
       "perdido:caida"
      ],
      "text": "{perdido} no se levanta."
     },
     {
      "who": [
       "noemi",
       "clara",
       "vera",
       "amparo",
       "greta",
       "duarte",
       "robles",
       "maidana",
       "nico",
       "dante",
       "ibarra"
      ],
      "si": [
       "!perdido:nico",
       "!perdido:dante",
       "!solo"
      ],
      "text": "Estaba ahí, al lado nuestro, hace un segundo."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo",
       "!acelera"
      ],
      "otro": true,
      "text": "Ahora no podemos parar. Agárrense bien y sigan."
     }
    ],
    "libre": [
     {
      "text": "El último racimo se desprende, y por primera vez en horas no se oye nada que raspe el casco."
     },
     {
      "who": [
       "nico",
       "vera",
       "amparo",
       "clara",
       "dante",
       "maidana",
       "noemi"
      ],
      "si": [
       "!solo"
      ],
      "text": "¿Ya está? ¿Se terminó?"
     },
     {
      "who": "ibarra",
      "si": [
       "piloto:ibarra",
       "!solo"
      ],
      "text": "Todavía no. Los motores están a fondo desde que empezó esto, para que no nos llevaran, y ahora no hay nada que los frene."
     },
     {
      "who": [
       "greta",
       "duarte",
       "robles",
       "nico",
       "clara",
       "maidana",
       "dante",
       "noemi",
       "ibarra",
       "quiroga",
       "lucio",
       "amparo",
       "vera"
      ],
      "si": [
       "!piloto:ibarra",
       "!solo"
      ],
      "otro": true,
      "text": "Todavía no. Los motores estuvieron a fondo todo este tiempo para que no nos llevaran, y ahora no hay nada que los frene."
     },
     {
      "who": [
       "greta",
       "duarte",
       "robles",
       "nico",
       "clara",
       "maidana",
       "dante",
       "noemi",
       "quiroga",
       "lucio",
       "amparo",
       "vera",
       "ibarra"
      ],
      "si": [
       "!solo"
      ],
      "text": "Cuando la nave arranque, todo lo que esté suelto se va a ir contra el fondo, y esa pared no va a aguantar."
     },
     {
      "who": [
       "quiroga",
       "noemi",
       "robles",
       "dante",
       "maidana",
       "duarte",
       "clara",
       "ibarra",
       "greta",
       "nico",
       "lucio",
       "amparo",
       "vera"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Agárrense de lo que sea. Y el que esté firme, que le dé la mano a alguien."
     },
     {
      "who": [
       "quiroga",
       "ibarra",
       "lucio",
       "robles",
       "maidana",
       "noemi",
       "greta",
       "dante",
       "duarte",
       "clara",
       "nico",
       "amparo",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Los motores están a fondo desde que empezó esto, y ya no hay nada que los frene. Cuando la nave arranque, todo lo que esté suelto se va contra el fondo. Tengo que agarrarme."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Puente"
     },
     {
      "si": [
       "!solo"
      ],
      "text": "La nave deja de temblar. Por la sala trasera entra la luz de las estrellas, porque la pared del fondo ya no está."
     },
     {
      "si": [
       "solo"
      ],
      "text": "La nave deja de temblar. Por la sala trasera entra la luz de las estrellas, porque la pared del fondo ya no está."
     },
     {
      "who": "ibarra",
      "si": [
       "sostiene:quiroga",
       "sostenido:ibarra"
      ],
      "text": "Pudo haberme soltado, capitán."
     },
     {
      "who": "quiroga",
      "si": [
       "sostiene:quiroga",
       "sostenido:ibarra"
      ],
      "text": "Sí, y nadie se habría enterado."
     },
     {
      "who": "quiroga",
      "si": [
       "sostiene:ibarra",
       "sostenido:quiroga"
      ],
      "text": "Pudo haberme soltado, Ibarra."
     },
     {
      "who": "ibarra",
      "si": [
       "sostiene:ibarra",
       "sostenido:quiroga"
      ],
      "text": "Lo pensé, capitán. Un segundo, pero lo pensé."
     },
     {
      "who": "dante",
      "si": [
       "sostiene:dante",
       "sostenido:nico"
      ],
      "text": "A ti no te suelto nunca, ya lo sabes."
     },
     {
      "who": "nico",
      "si": [
       "sostiene:nico",
       "sostenido:dante"
      ],
      "text": "¿Ves? Esta vez te agarré yo."
     },
     {
      "who": "@sostenido",
      "si": [
       "manos",
       "!sostenido:quiroga",
       "!sostenido:ibarra",
       "!sostenido:dante",
       "!sostenido:nico"
      ],
      "text": "Gracias. Creí que me iba con la pared."
     },
     {
      "who": [
       "noemi",
       "robles",
       "maidana",
       "clara",
       "duarte",
       "greta",
       "vera",
       "dante",
       "amparo",
       "nico",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "cayeron",
       "!solo"
      ],
      "text": "{cayeron}. No quiero que nadie se olvide de lo que pasó hoy."
     },
     {
      "who": "greta",
      "si": [
       "!solo"
      ],
      "text": "Ya cerré la puerta de la sala trasera. El aire aguanta y el motor responde, así que por hoy seguimos teniendo nave."
     },
     {
      "who": [
       "duarte",
       "robles",
       "clara",
       "dante",
       "maidana",
       "nico",
       "noemi",
       "amparo",
       "vera"
      ],
      "si": [
       "sin:greta",
       "!solo"
      ],
      "text": "Ya cerré la puerta de la sala trasera. El aire aguanta y el motor responde, así que por hoy seguimos teniendo nave."
     },
     {
      "text": "En la ventana del puente, justo en el centro, está el planeta que habían visto desde el casco."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra"
      ],
      "text": "Mire adónde quedamos apuntando, capitán. Ni siquiera tuve que tocar nada."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra"
      ],
      "text": "Corrija el rumbo."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra"
      ],
      "text": "En la mesa nos iba a decir algo."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "dec:bodega=admite"
      ],
      "text": "Y no pude. Corrija el rumbo, por favor."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "!dec:bodega=admite"
      ],
      "text": "Corrija el rumbo."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "mayoria"
      ],
      "text": "Lo corrijo. Pero mañana, en la mesa, nos va a decir qué hay en esa bodega."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "!mayoria"
      ],
      "text": "Hoy lo corrijo. Mañana se abre esa bodega, y no se lo estoy pidiendo."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "mayoria",
       "!despiertos_max:2"
      ],
      "text": "Los demás vuelven a lo suyo sin decir nada. Pero nadie dijo que no."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "!mayoria",
       "!contra_mayoria",
       "!despiertos_max:2"
      ],
      "text": "Unos miran al capitán, y otros siguen mirando el planeta."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "contra_mayoria",
       "!despiertos_max:2"
      ],
      "text": "Nadie vuelve a lo suyo. Siguen todos mirando el planeta, hasta que deja de verse."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Ahí está. Esta vez no pienso corregir nada."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Hay que volver al rumbo de antes. Es lo que dice el papel."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan",
       "con:lucio"
      ],
      "text": "Entonces mañana vamos a tener un problema, Lucio."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!con_capitan",
       "sin:ibarra",
       "!solo"
      ],
      "otro": true,
      "text": "Mañana decidimos si vamos. Pero antes quiero saber qué hay en esa bodega."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora del capitán. Ahí está el planeta que Ibarra quería, justo adelante. Corrijo el rumbo."
     },
     {
      "who": "ibarra",
      "si": [
       "solo"
      ],
      "text": "Bitácora del primer oficial. Ahí está, justo adelante. Mañana abro esa bodega, y después decido."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Hay un planeta justo adelante. No está en mis órdenes, así que corrijo el rumbo."
     },
     {
      "who": [
       "noemi",
       "greta",
       "maidana",
       "robles",
       "dante",
       "clara",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Bitácora. Hay un planeta justo adelante. Mañana abro esa bodega, que ya no queda nadie que me lo prohíba."
     }
    ],
    "cae-quiroga": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "No abran la bodega. Pase lo que pase, no la abran."
     }
    ],
    "cae-ibarra": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "El control… que alguien tome el control, no dejen que descargue solo."
     }
    ],
    "cae-greta": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "La que soldé yo aguantaba. Era yo la que no llegaba."
     }
    ],
    "cae-maidana": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Así que esto era lo que se veía desde afuera."
     }
    ],
    "cae-noemi": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "No vengan a buscarme. Es una orden médica."
     }
    ],
    "cae-nico": [
     {
      "si": [
       "perdido:espacio",
       "con:dante"
      ],
      "text": "¡Dante! ¡Dante, no llego!"
     },
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Estaba agarrado… creí que estaba agarrado."
     }
    ],
    "cae-dante": [
     {
      "si": [
       "perdido:espacio",
       "con:nico"
      ],
      "text": "Nico, no te sueltes. Tú no te sueltes."
     },
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Cierren esa compuerta. Ya no hace falta que esperen."
     }
    ],
    "cae-robles": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Teniente Robles, fuera de la nave. Sigan con la maniobra."
     }
    ],
    "cae-clara": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "¿Me copian? Desde aquí se ve la nave entera. Es muy chica."
     }
    ],
    "cae-vera": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Planten algo cuando lleguen. Lo que sea, adonde sea."
     }
    ],
    "cae-duarte": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Toda la vida atando cargas, y el que se suelta soy yo."
     }
    ],
    "cae-amparo": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Estoy bien, estoy bien… no, no estoy bien."
     }
    ],
    "cae-lucio": [
     {
      "si": [
       "perdido:espacio"
      ],
      "text": "Había un plan para todo lo que pudiera salir mal. Esto no estaba."
     }
    ]
   },
   "tropa": [
    {
     "id": "clara",
     "protocolo": true
    },
    {
     "id": "duarte",
     "protocolo": true
    },
    {
     "id": "robles",
     "protocolo": true
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "amparo",
     "protocolo": true
    },
    {
     "id": "lucio",
     "protocolo": true
    }
   ],
   "sacudida": {
    "nuevos": [
     "duarte",
     "amparo",
     "lucio"
    ],
    "sabe": "ibarra",
    "racimos": 4,
    "pocos": [
     {
      "crew": 2,
      "racimos": 2
     },
     {
      "crew": 4,
      "racimos": 2
     },
     {
      "crew": 8,
      "racimos": 3
     }
    ],
    "respuestas": {
     "bodega": {
      "orden": {
       "lealtad": {
        "maidana": 1,
        "robles": 1,
        "lucio": 1,
        "noemi": -1,
        "greta": -1,
        "clara": -1,
        "ibarra": -1,
        "duarte": -1
       },
       "por": "El capitán prohibió abrir la bodega y dijo que era una orden"
      },
      "mentira": {
       "lealtad": {
        "nico": 1,
        "dante": 1,
        "maidana": 1,
        "greta": -2,
        "duarte": -2,
        "ibarra": -1
       },
       "por": "El capitán dijo que el enjambre no buscaba nada en la bodega"
      },
      "admite": {
       "lealtad": {
        "noemi": 1,
        "clara": 1,
        "vera": 1,
        "nico": 1,
        "dante": 1,
        "amparo": 1,
        "maidana": -1,
        "robles": -1
       },
       "por": "El capitán admitió que no podía decir por qué no abría la bodega"
      }
     }
    }
   },
   "despensa": {
    "cajas": 3
   },
   "voces": [
    "vera"
   ],
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": true
   }
  },
  {
   "id": "motin",
   "numero": 9,
   "titulo": "Mantener encendido",
   "lugar": "Nave",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "noemi",
    "nico",
    "greta"
   ],
   "guion": {
    "intro": [
     {
      "fx": "telon",
      "lugar": "Camarote del capitán",
      "si": [
       "manda:quiroga",
       "con:lucio",
       "!contra:lucio"
      ]
     },
     {
      "si": [
       "manda:quiroga",
       "con:lucio",
       "!contra:lucio"
      ],
      "text": "Todavía es de noche. Lucio entra en el camarote del capitán sin llamar."
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "Hoy le van a pedir que abra la bóveda. No de buena manera."
     },
     {
      "who": "quiroga",
      "si": [
       "con:lucio",
       "!contra:lucio"
      ],
      "text": "Ya lo sé."
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "Yo sé quién se levanta de la mesa y quién se queda. Hablé con todos, uno por uno. A un recién llegado le cuentan cualquier cosa."
     },
     {
      "who": "quiroga",
      "si": [
       "con:lucio",
       "!contra:lucio"
      ],
      "text": "A cada uno le dijo algo distinto. Eso también me lo contaron."
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "A cada uno le dije lo que necesitaba oír. Funcionó."
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio",
       "conviene:calla"
      ],
      "text": "Hice la cuenta. Si usted se calla, {van_calla}. Si habla, {van_verdad}. Yo no hablaría."
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio",
       "conviene:verdad"
      ],
      "text": "Hice la cuenta. Si usted se calla, {van_calla}. Si habla, {van_verdad}. Por una vez, conviene la verdad."
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio",
       "conviene:igual"
      ],
      "text": "Hice la cuenta. Hable o se calle, {van_calla}. Si da lo mismo, yo no hablaría."
     },
     {
      "who": "quiroga",
      "si": [
       "con:lucio",
       "!contra:lucio"
      ],
      "text": "¿Y qué es lo que no me está diciendo?"
     },
     {
      "who": "lucio",
      "si": [
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "Que si se calla, esa puerta no se puede abrir nunca. Del sobre no se preocupe. Sigue cerrado, y no habla de la carga. De la carga ya sabemos los dos."
     },
     {
      "fx": "telon",
      "lugar": "Camarote del capitán",
      "si": [
       "manda:lucio",
       "!solo"
      ]
     },
     {
      "si": [
       "manda:lucio",
       "!solo"
      ],
      "text": "El camarote del capitán. La cama está hecha. Lucio no durmió en ella."
     },
     {
      "who": "lucio",
      "si": [
       "manda:lucio",
       "!solo",
       "!conviene:igual"
      ],
      "text": "Bitácora. Hoy me van a pedir que abra la bóveda. Hice la cuenta. Si me callo, {van_calla}. Si hablo, {van_verdad}."
     },
     {
      "who": "lucio",
      "si": [
       "manda:lucio",
       "!solo",
       "conviene:igual"
      ],
      "text": "Bitácora. Hoy me van a pedir que abra la bóveda. Hice la cuenta. Hable o me calle, {van_calla}."
     },
     {
      "who": "lucio",
      "si": [
       "manda:lucio",
       "!solo"
      ],
      "text": "Creen que lo que llevamos lo leí en un sobre. Lo sabía antes de subir. Para eso firmé."
     },
     {
      "fx": "telon",
      "lugar": "Comedor",
      "si": [
       "!falta:comedor"
      ]
     },
     {
      "fx": "telon",
      "lugar": "Salón central",
      "si": [
       "falta:comedor"
      ]
     },
     {
      "si": [
       "!falta:comedor",
       "!solo",
       "!dos",
       "hay_manda"
      ],
      "text": "Comedor. Están todos sentados. Nadie sirvió nada."
     },
     {
      "si": [
       "!falta:comedor",
       "dos",
       "hay_manda",
       "!contra:lucio"
      ],
      "text": "Comedor. Dos personas, en una mesa para muchas más. Nadie sirvió nada."
     },
     {
      "si": [
       "falta:comedor",
       "dos",
       "hay_manda",
       "!contra:lucio"
      ],
      "text": "Ya no hay comedor. Dos cajones, uno frente al otro, y nada en medio."
     },
     {
      "si": [
       "falta:comedor",
       "!solo",
       "!dos",
       "hay_manda"
      ],
      "text": "Ya no hay comedor. Pusieron una puerta sobre cuatro cajones, y hace de mesa. Están todos sentados."
     },
     {
      "si": [
       "preso:ibarra",
       "hay_manda"
      ],
      "text": "A Ibarra lo trajeron del calabozo. Nadie dio la orden. Nadie preguntó quién lo hizo."
     },
     {
      "who": "@contra",
      "si": [
       "hay_contra",
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "Capitán. Abra la bóveda."
     },
     {
      "who": "@contra",
      "si": [
       "hay_contra",
       "manda:lucio"
      ],
      "text": "Lucio. Abra la bóveda."
     },
     {
      "who": "@manda",
      "si": [
       "hay_contra",
       "!contra:lucio"
      ],
      "text": "No."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "manda:quiroga"
      ],
      "text": "Entonces cuento yo lo que dicen sus papeles, capitán. Corríjame si me equivoco."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "!contra:lucio",
       "manda:lucio"
      ],
      "text": "Entonces cuento yo lo que decían los papeles del capitán. Usted corríjame, si se atreve."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "prueba:radio"
      ],
      "text": "La radio no se rompió en el abordaje. La apagaron desde el puente el día que salimos."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "prueba:cartas"
      ],
      "text": "El rumbo termina en un punto sin nombre. Ahí no hay colonia, ni estación, ni puerto. Ahí no hay nada."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "prueba:manifiesto"
      ],
      "text": "En la bodega va un solo bulto. No tiene destinatario. Tiene una instrucción: «mantener encendido»."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "prueba:orden"
      ],
      "text": "Y la orden de zarpe dice que la tripulación no será informada. Lo escribieron antes de que subiéramos."
     },
     {
      "who": "@lector",
      "si": [
       "hay_contra",
       "manda:quiroga",
       "!contra:lucio",
       "saben_antesala"
      ],
      "text": "Y una cosa más. La antesala no se abrió sola. Se cancelaba con la tarjeta del capitán. La consola esperó la tarjeta hasta el final. {adentro} también."
     },
     {
      "who": "maidana",
      "si": [
       "manda:quiroga",
       "saben_antesala",
       "!contra:maidana",
       "!lector:maidana"
      ],
      "text": "Señor. Dígame que eso no es cierto."
     },
     {
      "who": "quiroga",
      "si": [
       "saben_antesala",
       "hay_contra",
       "!contra:lucio"
      ],
      "text": "Es cierto."
     },
     {
      "si": [
       "con:maidana",
       "manda:quiroga",
       "saben_antesala",
       "!contra:maidana",
       "!lector:maidana"
      ],
      "text": "Maidana no dice nada más. Se mira las manos."
     },
     {
      "who": "@contra",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "!lector"
      ],
      "text": "No tengo ningún papel que mostrar. Tengo una radio muda, un rumbo que nadie explica y una bodega que, por lo visto, vale más que todos nosotros."
     },
     {
      "who": [
       "noemi",
       "clara",
       "vera",
       "greta",
       "robles",
       "nico",
       "dante",
       "amparo",
       "duarte",
       "maidana"
      ],
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "bajas"
      ],
      "text": "{caidos}. Por lo que hay detrás de esa puerta."
     },
     {
      "who": "amparo",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio"
      ],
      "text": "Lo encendí yo. Nadie me dijo qué era. Me dijeron que no lo apagara."
     },
     {
      "who": "duarte",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio"
      ],
      "text": "Esa puerta la cerré yo. Hasta hoy no pregunté qué cerraba."
     },
     {
      "who": "@contra",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio"
      ],
      "text": "Abra, o diga qué hay adentro. Una de las dos."
     },
     {
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "!dos"
      ],
      "text": "{manda} los mira uno por uno. Se toma su tiempo."
     },
     {
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio",
       "dos"
      ],
      "text": "{manda} mira las sillas vacías, una por una. Se toma su tiempo."
     },
     {
      "elige": "respuesta",
      "si": [
       "hay_contra",
       "hay_manda",
       "!contra:lucio"
      ],
      "titulo": "¿Qué contesta {manda}?",
      "nota": "De la respuesta depende quién se queda y quién se va.",
      "opciones": [
       {
        "v": "verdad",
        "name": "Decir la verdad",
        "text": "Contar qué llevan y para qué. Cada uno elige según si daría la vida por eso. La confianza deja de importar."
       },
       {
        "v": "calla",
        "name": "No explicar nada",
        "text": "La bóveda no se abre. Cada uno elige según la confianza que le quede. Se pelea con rabia: a quien quede en el suelo se lo puede matar.",
        "marca": true
       }
      ]
     },
     {
      "elige": "respuesta",
      "si": [
       "contra:lucio"
      ],
      "solo": "verdad"
     },
     {
      "si": [
       "contra:lucio"
      ],
      "text": "Dos platos. El capitán en una punta, Lucio en la otra."
     },
     {
      "who": "lucio",
      "si": [
       "contra:lucio"
      ],
      "text": "Quedamos los dos que lo sabíamos, capitán. Nadie nos va a pedir explicaciones."
     },
     {
      "who": "quiroga",
      "si": [
       "contra:lucio",
       "modo:abrir"
      ],
      "text": "Entonces vamos a ver si sigue encendida."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Lo voy a decir una sola vez. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=verdad",
       "manda:lucio"
      ],
      "text": "Prefiero que lo sepan por mí y no por una puerta rota. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": "@manda",
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "En la bóveda hay una baliza. Llama al enjambre. Mientras esté encendida, la siguen a ella y a nada más."
     },
     {
      "who": "@manda",
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Detrás de nosotros quedaron mundos habitados. El rumbo se aleja de todos. No termina en ningún puerto porque no hace falta que termine."
     },
     {
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Nadie se mueve. Se oye el motor."
     },
     {
      "who": [
       "clara",
       "noemi",
       "greta",
       "dante",
       "nico",
       "vera",
       "duarte",
       "robles",
       "amparo",
       "maidana",
       "ibarra"
      ],
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Somos la carnada."
     },
     {
      "who": "@manda",
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Sí."
     },
     {
      "who": "amparo",
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Lo que encendí los llama. Los estuve llamando yo."
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=verdad",
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "¿Y cuándo pensaba decirlo?"
     },
     {
      "who": "quiroga",
      "si": [
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Nunca. Quien lo sabe no duerme. Me pareció que con uno alcanzaba."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=verdad",
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "Con dos."
     },
     {
      "si": [
       "dec:respuesta=verdad",
       "manda:quiroga",
       "con:lucio",
       "!contra:lucio"
      ],
      "text": "Todos se vuelven hacia Lucio. Él sigue mirando al capitán."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=verdad",
       "manda:quiroga",
       "!contra:lucio"
      ],
      "text": "Firmé antes de subir. No le mentí a nadie. Nadie me lo preguntó."
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=verdad",
       "manda:lucio"
      ],
      "text": "Usted lo sabía cuando abrió ese sobre delante de todos."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=verdad",
       "manda:lucio"
      ],
      "text": "Lo sabía antes de subir. Quería verles la cara."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:respuesta=calla"
      ],
      "text": "La bóveda no se abre."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=calla",
       "manda:lucio"
      ],
      "text": "La bóveda no se abre. Era la orden del capitán, y es la mía."
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=calla"
      ],
      "text": "¿Por qué?"
     },
     {
      "who": "quiroga",
      "si": [
       "dec:respuesta=calla",
       "!dos"
      ],
      "text": "Prefiero que me odien por callarme. No voy a decir más."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:respuesta=calla",
       "dos"
      ],
      "text": "Prefiero que me odie por callarme. No voy a decir más."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=calla",
       "manda:lucio",
       "!dos"
      ],
      "text": "Porque preferirían no haber preguntado."
     },
     {
      "who": "lucio",
      "si": [
       "dec:respuesta=calla",
       "manda:lucio",
       "dos"
      ],
      "text": "Porque preferiría no haber preguntado."
     },
     {
      "si": [
       "dec:respuesta=calla"
      ],
      "text": "Nadie se mueve. Se oye el motor."
     },
     {
      "fx": "alarma",
      "si": [
       "hay_manda",
       "hay_contra",
       "!contra:lucio"
      ],
      "text": "Y después, la alarma. Nadie pregunta de dónde viene. La popa está abierta desde que la mordieron."
     },
     {
      "who": [
       "clara",
       "robles",
       "nico",
       "dante",
       "greta",
       "vera",
       "noemi",
       "amparo",
       "duarte",
       "maidana"
      ],
      "si": [
       "hay_manda",
       "hay_contra",
       "!contra:lucio"
      ],
      "text": "Están entrando. Por la popa y por los conductos."
     },
     {
      "who": "@contra",
      "si": [
       "hay_manda",
       "!contra:lucio"
      ],
      "text": "Van a entrar siempre. Así es como nos morimos."
     },
     {
      "who": "@manda",
      "si": [
       "hay_contra",
       "!contra:lucio"
      ],
      "text": "Si dejamos de volar, entran en otro lado."
     },
     {
      "who": [
       "noemi",
       "greta",
       "robles",
       "dante",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "dec:respuesta=calla"
      ],
      "text": "¿En qué otro lado?"
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=calla",
       "duelo"
      ],
      "text": "¿En qué otro lado?"
     },
     {
      "si": [
       "dec:respuesta=calla"
      ],
      "text": "{manda} no contesta."
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=verdad",
       "modo:timon"
      ],
      "text": "Hay un planeta al alcance. Soltamos la bóveda con la baliza encendida, y que la sigan a ella. Nosotros bajamos."
     },
     {
      "who": "@manda",
      "si": [
       "dec:respuesta=verdad",
       "modo:timon"
      ],
      "text": "Sin nadie que la cuide se apaga en unos días. Y ese día el enjambre queda suelto."
     },
     {
      "who": "ibarra",
      "si": [
       "dec:respuesta=verdad",
       "modo:timon",
       "contra:ibarra",
       "!duelo"
      ],
      "text": "El timón está en el puente, y nadie más que yo sabe bajar esta nave. Quien venga conmigo, de pie."
     },
     {
      "who": "ibarra",
      "si": [
       "dec:respuesta=verdad",
       "duelo",
       "contra:ibarra"
      ],
      "text": "El timón está en el puente, y sé bajar esta nave. No queda nadie más que elija. Usted o yo."
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=verdad",
       "modo:timon",
       "!contra:ibarra",
       "!duelo"
      ],
      "text": "Nunca bajé una nave. Voy a bajar esta. Quien venga conmigo, de pie."
     },
     {
      "who": "@contra",
      "si": [
       "dec:respuesta=verdad",
       "duelo",
       "!contra:ibarra"
      ],
      "text": "Nunca bajé una nave. Voy a bajar esta. No queda nadie más que elija. Usted o yo."
     },
     {
      "who": "@contra",
      "si": [
       "modo:boveda",
       "manda:quiroga",
       "!duelo"
      ],
      "text": "Entonces la abro yo. Me falta su tarjeta. Quien quiera saber qué cuidamos, de pie."
     },
     {
      "who": "@contra",
      "si": [
       "modo:boveda",
       "manda:lucio",
       "!duelo"
      ],
      "text": "Tengo la tarjeta del capitán, y no le estoy pidiendo permiso. Quien quiera saber qué cuidamos, de pie."
     },
     {
      "who": "@contra",
      "si": [
       "modo:boveda",
       "duelo",
       "manda:quiroga"
      ],
      "text": "Entonces la abro yo. Me falta su tarjeta, y no queda nadie que se ponga en medio."
     },
     {
      "who": "@contra",
      "si": [
       "modo:boveda",
       "duelo",
       "manda:lucio"
      ],
      "text": "Tengo la tarjeta del capitán. No le estoy pidiendo permiso."
     },
     {
      "fx": "mapa",
      "si": [
       "modo:timon"
      ],
      "text": "De un lado de la mesa, el puente. Del otro, la popa. {contra} se pone de pie."
     },
     {
      "fx": "mapa",
      "si": [
       "modo:boveda"
      ],
      "text": "De un lado de la mesa, la bóveda. Del otro, el puente. {contra} se pone de pie."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=dante_murio"
      ],
      "fx": "pasa",
      "text": "Dante murió por esto. Si lo apagamos, murió por nada."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=dante_vive",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Yo no viví casi nada, capitán. Quiero ver qué hay ahí abajo."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=dante_vive",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Yo no viví casi nada. Quiero ver qué hay ahí abajo."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=confia",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Siempre me sacó de donde me metí. Yo le creo."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=confia",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Si el capitán no quería abrirla, sería por algo."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=desconfia"
      ],
      "fx": "pasa",
      "text": "Siempre me dicen que después me explican. Ya es después."
     },
     {
      "who": "nico",
      "si": [
       "va:nico=duda"
      ],
      "fx": "pasa",
      "text": "No entiendo nada. Voy con los demás."
     },
     {
      "who": "dante",
      "si": [
       "va:dante=nico_murio"
      ],
      "fx": "pasa",
      "text": "Quería que Nico llegara a algún lado. Ya no tengo a quién llevar. Que sirva para otros."
     },
     {
      "who": "dante",
      "si": [
       "va:dante=nico_vive"
      ],
      "fx": "pasa",
      "text": "Nico baja vivo de esta nave. Lo demás no es asunto mío."
     },
     {
      "who": "dante",
      "si": [
       "va:dante=confia"
      ],
      "fx": "pasa",
      "text": "Si él dice que no se abre, no se abre."
     },
     {
      "who": "dante",
      "si": [
       "va:dante=desconfia"
      ],
      "fx": "pasa",
      "text": "Me despertaron para cuidar esa puerta. Quiero saber qué hay detrás."
     },
     {
      "who": "dante",
      "si": [
       "va:dante=duda"
      ],
      "fx": "pasa",
      "text": "No sé quién tiene razón. En el medio no me quedo."
     },
     {
      "who": "dante",
      "si": [
       "separados",
       "lado:dante=mision"
      ],
      "text": "Nico. Ven aquí."
     },
     {
      "who": "dante",
      "si": [
       "separados",
       "lado:dante=planeta"
      ],
      "text": "Nico, ven conmigo."
     },
     {
      "who": "nico",
      "si": [
       "separados"
      ],
      "text": "No. Esta vez no."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=causa",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Vi morir gente por mucho menos. Me quedo, señor."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=causa",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Vi morir gente por mucho menos. Me quedo."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=antesala",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Por esa baliza me quedaría. Por usted, ya no. {adentro}, del otro lado de ese vidrio. Y usted, con la tarjeta en el bolsillo."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=antesala",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Por esa baliza me quedaría. Pero ya vi a un capitán dejar gente detrás de un vidrio para cuidarla."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=confia"
      ],
      "fx": "pasa",
      "text": "Serví con él en cosas peores. No me hacen falta explicaciones."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=desconfia",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Le fui leal muchos años, señor. Me habría bastado con una palabra."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=desconfia",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Al capitán le habría creído. A usted no lo conozco."
     },
     {
      "who": "maidana",
      "si": [
       "va:maidana=duda"
      ],
      "fx": "pasa",
      "text": "Nunca me gustó elegir. Elijo."
     },
     {
      "who": "robles",
      "si": [
       "va:robles=causa"
      ],
      "fx": "pasa",
      "text": "Para esto me alisté. Solo faltaba que alguien lo dijera."
     },
     {
      "who": "robles",
      "si": [
       "va:robles=dante_murio"
      ],
      "fx": "pasa",
      "text": "Dante era mi soldado. No pierdo a otro por una luz encendida."
     },
     {
      "who": "robles",
      "si": [
       "va:robles=confia"
      ],
      "fx": "pasa",
      "text": "El mando es el mando."
     },
     {
      "who": "robles",
      "si": [
       "va:robles=desconfia"
      ],
      "fx": "pasa",
      "text": "Yo obedezco órdenes. Esto no es una orden. Es un secreto."
     },
     {
      "who": "robles",
      "si": [
       "va:robles=duda"
      ],
      "fx": "pasa",
      "text": "Cuando la orden no está clara, uno va con el grueso de la tropa."
     },
     {
      "who": "noemi",
      "si": [
       "va:noemi=mundos"
      ],
      "fx": "pasa",
      "text": "Somos {vivos}. Del otro lado hay mundos enteros. Es la cuenta más fácil que hice en mi vida, y la peor."
     },
     {
      "who": "noemi",
      "si": [
       "va:noemi=muertos"
      ],
      "fx": "pasa",
      "text": "Ya enterré a {muertos}. No voy a cerrarles los ojos a todos para que en otro mundo duerman tranquilos."
     },
     {
      "who": "noemi",
      "si": [
       "va:noemi=confia",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Nunca me escondió a un herido. Le creo."
     },
     {
      "who": "noemi",
      "si": [
       "va:noemi=confia",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "El capitán dio su vida por esa puerta. Yo no la abro."
     },
     {
      "who": "noemi",
      "si": [
       "va:noemi=desconfia"
      ],
      "fx": "pasa",
      "text": "Me pide que cosa y que no pregunte. Ya no."
     },
     {
      "who": "noemi",
      "si": [
       "va:noemi=duda"
      ],
      "fx": "pasa",
      "text": "No sé a quién creerle. Sé a quiénes voy a tener que coser."
     },
     {
      "who": "duarte",
      "si": [
       "va:duarte=deuda"
      ],
      "fx": "pasa",
      "text": "{desperto} me sacó del hielo, y ya no está para cobrármelo. Me quedo en su lugar."
     },
     {
      "who": "duarte",
      "si": [
       "va:duarte=contrato"
      ],
      "fx": "pasa",
      "text": "Yo firmé para llevar la carga. No firmé para irme con ella."
     },
     {
      "who": "duarte",
      "si": [
       "va:duarte=confia"
      ],
      "fx": "pasa",
      "text": "Esa puerta la cerré yo. Cerrada se queda, y yo me quedo aquí."
     },
     {
      "who": "duarte",
      "si": [
       "va:duarte=desconfia"
      ],
      "fx": "pasa",
      "text": "Esa puerta la cerré yo. Hoy se abre."
     },
     {
      "who": "duarte",
      "si": [
       "va:duarte=duda"
      ],
      "fx": "pasa",
      "text": "La cerré sin preguntar. Esta vez voy con los demás."
     },
     {
      "who": "amparo",
      "si": [
       "va:amparo=baliza"
      ],
      "fx": "pasa",
      "text": "La encendí yo. Si hay que cuidarla, la cuido yo."
     },
     {
      "who": "amparo",
      "si": [
       "va:amparo=medica"
      ],
      "fx": "pasa",
      "text": "La encendí yo, sí. Pero después me dieron un botiquín. Ahora me toca que vivan."
     },
     {
      "who": "amparo",
      "si": [
       "va:amparo=confia"
      ],
      "fx": "pasa",
      "text": "Me pidió que no la apagara. Si no dice por qué, será por algo."
     },
     {
      "who": "amparo",
      "si": [
       "va:amparo=desconfia"
      ],
      "fx": "pasa",
      "text": "Yo la encendí y no sé qué es. Así no puedo seguir."
     },
     {
      "who": "amparo",
      "si": [
       "va:amparo=duda"
      ],
      "fx": "pasa",
      "text": "Solo quiero que alguien me diga qué encendí."
     },
     {
      "who": "clara",
      "si": [
       "va:clara=pruebas"
      ],
      "fx": "pasa",
      "text": "Cuatro registros, y ahora encajan. Apagaron la radio para que nadie viniera a buscarnos. Para no traérselos a nadie. Me quedo."
     },
     {
      "who": "clara",
      "si": [
       "va:clara=carnada"
      ],
      "fx": "pasa",
      "text": "Si me lo hubieran preguntado, habría dicho que sí. Nadie preguntó."
     },
     {
      "who": "clara",
      "si": [
       "va:clara=confia"
      ],
      "fx": "pasa",
      "text": "Odio que no me conteste. Pero le creo."
     },
     {
      "who": "clara",
      "si": [
       "va:clara=desconfia"
      ],
      "fx": "pasa",
      "text": "Pregunté por las buenas. Muchas veces."
     },
     {
      "who": "clara",
      "si": [
       "va:clara=duda"
      ],
      "fx": "pasa",
      "text": "Que nadie me pida que esté segura."
     },
     {
      "who": "vera",
      "si": [
       "va:vera=puesto"
      ],
      "fx": "pasa",
      "text": "Clara murió en su puesto, y ahora es el mío. No me voy."
     },
     {
      "who": "vera",
      "si": [
       "va:vera=confia",
       "manda:quiroga"
      ],
      "fx": "pasa",
      "text": "Me prometió que iba a volver a plantar. Yo le creo."
     },
     {
      "who": "vera",
      "si": [
       "va:vera=confia",
       "!manda:quiroga"
      ],
      "fx": "pasa",
      "text": "El capitán no quería que se abriera. Para mí alcanza."
     },
     {
      "who": "vera",
      "si": [
       "va:vera=desconfia"
      ],
      "fx": "pasa",
      "text": "Perdí una sala entera por esa puerta. Quiero verla abierta."
     },
     {
      "who": "vera",
      "si": [
       "va:vera=duda"
      ],
      "fx": "pasa",
      "text": "Yo voy donde vayan los demás."
     },
     {
      "who": "vera",
      "si": [
       "modo:timon",
       "!murio:clara"
      ],
      "text": "Yo no peleo con nadie. Pero me gustaría plantar algo en tierra de verdad antes de morirme."
     },
     {
      "who": "vera",
      "si": [
       "modo:boveda",
       "!murio:clara"
      ],
      "text": "Yo no peleo con nadie. Y no pienso sentarme a mirar."
     },
     {
      "who": "lucio",
      "si": [
       "va:lucio=causa",
       "dec:respuesta=verdad"
      ],
      "fx": "pasa",
      "text": "Yo sabía lo que firmaba. No me muevo de aquí."
     },
     {
      "who": "lucio",
      "si": [
       "va:lucio=causa",
       "dec:respuesta=calla"
      ],
      "fx": "pasa",
      "text": "La bóveda no se abre. Yo tampoco la abriría."
     },
     {
      "who": "lucio",
      "si": [
       "va:lucio=cuenta"
      ],
      "fx": "pasa",
      "text": "No me sumo a nadie. Hice la cuenta. No queda quien repare la nave, y no queda comida: el rumbo no se cumple. Prefiero un plan que se pueda cumplir."
     },
     {
      "who": "greta",
      "si": [
       "va:greta=cuenta",
       "lado:greta=mision"
      ],
      "fx": "pasa",
      "text": "Conté cuántos hay de cada lado. Me quedo con los que pueden mantener esto andando."
     },
     {
      "who": "greta",
      "si": [
       "va:greta=cuenta",
       "lado:greta=planeta"
      ],
      "fx": "pasa",
      "text": "No hay motor que aguante para siempre. Conté cuántos hay de cada lado, y voy con los que pueden bajar."
     },
     {
      "who": "greta",
      "si": [
       "va:greta=confia"
      ],
      "fx": "pasa",
      "text": "Me dejó hacer mi trabajo y no me preguntó cómo. Yo tampoco le pregunto."
     },
     {
      "who": "greta",
      "si": [
       "va:greta=desconfia"
      ],
      "fx": "pasa",
      "text": "Esa puerta pesa más que media nave. Quiero saber qué estoy empujando."
     },
     {
      "who": "greta",
      "si": [
       "va:greta=duda"
      ],
      "fx": "pasa",
      "text": "Conté cuántos hay de cada lado. Voy con los más."
     },
     {
      "fx": "mapa",
      "si": [
       "modo:hablar"
      ],
      "text": "Ibarra se pone de pie. Los mira. Nadie más se levanta."
     },
     {
      "who": "ibarra",
      "si": [
       "modo:hablar",
       "dec:respuesta=calla"
      ],
      "text": "Nadie. Está bien. Entonces la abro yo."
     },
     {
      "who": "ibarra",
      "si": [
       "modo:hablar",
       "dec:respuesta=verdad"
      ],
      "text": "Nadie. Está bien. Si me voy a morir por eso, primero quiero verlo."
     },
     {
      "si": [
       "modo:hablar"
      ],
      "text": "Sale por la puerta de popa. Hacia la bóveda. Hacia donde están entrando."
     },
     {
      "who": [
       "robles",
       "noemi",
       "maidana",
       "greta",
       "clara",
       "dante",
       "nico",
       "duarte",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "modo:hablar"
      ],
      "text": "Solo no llega."
     },
     {
      "who": "@manda",
      "si": [
       "modo:hablar"
      ],
      "text": "Voy a buscarlo. No quiero pelear con él. Quiero hablar."
     },
     {
      "fx": "mapa",
      "si": [
       "modo:abrir",
       "hay_manda",
       "hay_contra",
       "!contra:lucio"
      ],
      "text": "Nadie se pone de pie."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "nico",
       "duarte",
       "dante",
       "robles",
       "amparo",
       "vera",
       "maidana"
      ],
      "si": [
       "modo:abrir",
       "hay_manda",
       "dec:respuesta=verdad",
       "!contra:lucio"
      ],
      "text": "Si nos vamos a morir por eso, quiero verlo."
     },
     {
      "who": "@manda",
      "si": [
       "modo:abrir",
       "dec:respuesta=verdad",
       "!contra:lucio",
       "!solo",
       "!dos"
      ],
      "text": "Es lo justo. Vamos todos."
     },
     {
      "who": "@manda",
      "si": [
       "modo:abrir",
       "dec:respuesta=verdad",
       "!contra:lucio",
       "dos"
      ],
      "text": "Es lo justo. Vamos los dos."
     },
     {
      "who": "@manda",
      "si": [
       "modo:abrir",
       "dec:respuesta=calla",
       "!dos"
      ],
      "text": "No me creen. Confían, que no es lo mismo."
     },
     {
      "who": "@manda",
      "si": [
       "modo:abrir",
       "dec:respuesta=calla",
       "!dos"
      ],
      "text": "Vengan. La voy a abrir yo."
     },
     {
      "who": "@manda",
      "si": [
       "modo:abrir",
       "dec:respuesta=calla",
       "dos"
      ],
      "text": "No me cree. Confía, que no es lo mismo. Venga. La voy a abrir yo."
     },
     {
      "fx": "mapa",
      "si": [
       "!hay_manda",
       "!solo"
      ],
      "text": "La silla del capitán está vacía. Se sientan alrededor, y nadie la corre."
     },
     {
      "who": "@contra",
      "si": [
       "!hay_manda",
       "!solo"
      ],
      "text": "Ya no queda nadie que lo prohíba. Tengo la tarjeta del capitán. Hoy se abre."
     },
     {
      "who": [
       "noemi",
       "greta",
       "robles",
       "dante",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "!hay_manda",
       "!solo"
      ],
      "otro": true,
      "text": "¿Y si no nos gusta lo que hay adentro?"
     },
     {
      "who": "@contra",
      "si": [
       "!hay_manda",
       "!solo"
      ],
      "text": "Lo que hay afuera tampoco me gusta."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Puse todos los platos. Hoy bajo a la bóveda. Quiero ver si sigue encendida."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Soy la tripulación. Hoy bajo a la bóveda, a ver si lo que firmé sigue encendido."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "robles",
       "dante",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "solo"
      ],
      "text": "Bitácora. Tengo la tarjeta del capitán. Hoy abro la bóveda. Alguien tiene que saber por qué murieron todos."
     },
     {
      "fx": "mapa",
      "si": [
       "solo"
      ],
      "text": "De camino a la bóveda hay luces apagadas, y ruidos en los conductos."
     },
     {
      "fx": "mapa",
      "si": [
       "contra:lucio",
       "!solo"
      ],
      "text": "De camino a la bóveda hay luces apagadas, y ruidos en los conductos."
     },
     {
      "elige": "bando",
      "si": [
       "modo:timon"
      ],
      "titulo": "¿A quién seguir?",
      "nota": "Desde aquí se juega con un solo bando.",
      "opciones": [
       {
        "v": "mision",
        "name": "{manda}",
        "text": "Con {mision}. Que {contra} no llegue al timón.",
        "marca": true,
        "si": [
         "!sin_mision"
        ]
       },
       {
        "v": "mision",
        "name": "{manda}",
        "text": "Nadie más se queda. Que {contra} no llegue al timón.",
        "marca": true,
        "si": [
         "sin_mision",
         "!duelo"
        ]
       },
       {
        "v": "mision",
        "name": "{manda}",
        "text": "No queda nadie más. Termina cuando {contra} caiga.",
        "marca": true,
        "si": [
         "duelo"
        ]
       },
       {
        "v": "planeta",
        "name": "{contra}",
        "text": "Con {planeta}. Hay que llegar al timón, en la otra punta de la nave.",
        "si": [
         "!sin_planeta"
        ]
       },
       {
        "v": "planeta",
        "name": "{contra}",
        "text": "Nadie más se va. Hay que llegar al timón, en la otra punta de la nave.",
        "si": [
         "sin_planeta",
         "!duelo"
        ]
       },
       {
        "v": "planeta",
        "name": "{contra}",
        "text": "No queda nadie más. Termina cuando {manda} caiga.",
        "si": [
         "duelo"
        ]
       }
      ]
     },
     {
      "elige": "bando",
      "si": [
       "modo:boveda"
      ],
      "titulo": "¿A quién seguir?",
      "nota": "Desde aquí se juega con un solo bando.",
      "opciones": [
       {
        "v": "mision",
        "name": "{manda}",
        "text": "Con {mision}. Que nadie abra la bóveda.",
        "marca": true,
        "si": [
         "!sin_mision"
        ]
       },
       {
        "v": "mision",
        "name": "{manda}",
        "text": "Nadie más se queda. Que nadie abra la bóveda.",
        "marca": true,
        "si": [
         "sin_mision",
         "!duelo"
        ]
       },
       {
        "v": "mision",
        "name": "{manda}",
        "text": "No queda nadie más. Termina cuando {contra} caiga.",
        "marca": true,
        "si": [
         "duelo"
        ]
       },
       {
        "v": "planeta",
        "name": "{contra}",
        "text": "Con {planeta}. Hay que llevar la tarjeta del capitán hasta la bóveda, y abrirla.",
        "si": [
         "!sin_planeta"
        ]
       },
       {
        "v": "planeta",
        "name": "{contra}",
        "text": "Nadie más se va. Hay que llevar la tarjeta del capitán hasta la bóveda, y abrirla.",
        "si": [
         "sin_planeta",
         "!duelo"
        ]
       },
       {
        "v": "planeta",
        "name": "{contra}",
        "text": "No queda nadie más. Termina cuando {manda} caiga.",
        "si": [
         "duelo"
        ]
       }
      ]
     },
     {
      "who": "@manda",
      "si": [
       "modo:timon",
       "!duelo"
      ],
      "text": "Aquí no se mata a nadie. Quien caiga, queda afuera. Nada más."
     },
     {
      "who": "@contra",
      "si": [
       "modo:timon",
       "!duelo"
      ],
      "text": "Nada más."
     },
     {
      "who": "@manda",
      "si": [
       "modo:timon",
       "duelo"
      ],
      "text": "No voy a matar a la última persona que queda a bordo. Quien caiga, perdió. Nada más."
     },
     {
      "who": "@contra",
      "si": [
       "modo:timon",
       "duelo"
      ],
      "text": "Nada más."
     },
     {
      "who": "@contra",
      "si": [
       "modo:boveda"
      ],
      "text": "No quiero matar a nadie."
     },
     {
      "who": "@manda",
      "si": [
       "modo:boveda"
      ],
      "text": "Entonces siéntese."
     },
     {
      "who": [
       "robles",
       "greta",
       "duarte",
       "clara",
       "noemi",
       "maidana",
       "dante",
       "nico",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "modo:timon",
       "!duelo"
      ],
      "text": "El enjambre no distingue bandos. A quien quede en el suelo hay que meterlo en una sala, o no dura."
     },
     {
      "who": [
       "robles",
       "greta",
       "duarte",
       "clara",
       "noemi",
       "maidana",
       "dante",
       "nico",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "modo:boveda",
       "!duelo"
      ],
      "text": "Y el enjambre no distingue bandos. A quien quede en el suelo se lo van a comer."
     }
    ],
    "caido": [
     {
      "text": "{caido} cae, y no se levanta. Respira."
     },
     {
      "who": [
       "noemi",
       "amparo",
       "robles",
       "greta",
       "clara",
       "nico",
       "dante",
       "duarte",
       "vera",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "text": "Hay que llevar a {caido} a una sala y cerrar la puerta. Ahí el enjambre no entra."
     }
    ],
    "mordido": [
     {
      "text": "Uno de ellos encontró a {caido} en el suelo."
     },
     {
      "who": [
       "dante",
       "nico",
       "noemi",
       "robles",
       "clara",
       "greta",
       "duarte",
       "amparo",
       "maidana",
       "vera",
       "ibarra",
       "quiroga",
       "lucio"
      ],
      "text": "¡Que alguien se lo quite de encima!"
     }
    ],
    "comido": [
     {
      "text": "Cuando se apartan, de {caido} no queda nada que levantar."
     },
     {
      "who": "nico",
      "si": [
       "caido:dante"
      ],
      "text": "No. No, no, no. Dante."
     },
     {
      "who": "dante",
      "si": [
       "caido:nico"
      ],
      "text": "Estaba ahí. Estaba ahí y no fui."
     },
     {
      "who": "robles",
      "si": [
       "caido:dante",
       "sin:nico"
      ],
      "text": "Era mi soldado."
     },
     {
      "who": [
       "noemi",
       "clara",
       "greta",
       "robles",
       "duarte",
       "vera",
       "amparo",
       "nico",
       "dante",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!caido:nico",
       "!caido:dante"
      ],
      "text": "Esto no lo quería nadie."
     },
     {
      "who": "lucio",
      "si": [
       "!caido:nico",
       "!caido:dante"
      ],
      "text": "Uno menos que alimentar. Alguien tenía que pensarlo."
     }
    ],
    "rematado": [
     {
      "text": "{remata} no aparta el arma. {caido} no llega a decir nada."
     },
     {
      "who": "nico",
      "si": [
       "caido:dante"
      ],
      "text": "Estaba en el suelo. ¡Estaba en el suelo!"
     },
     {
      "who": "dante",
      "si": [
       "caido:nico"
      ],
      "text": "Estaba en el suelo. Era un chico, y estaba en el suelo."
     },
     {
      "who": [
       "noemi",
       "clara",
       "vera",
       "amparo",
       "greta",
       "robles",
       "duarte",
       "nico",
       "dante",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!caido:nico",
       "!caido:dante"
      ],
      "otro": true,
      "text": "Estaba en el suelo. Ya estaba en el suelo."
     }
    ],
    "final": [
     {
      "si": [
       "gana:mision",
       "!duelo"
      ],
      "text": "{contra} queda en el suelo. Uno por uno, los demás bajan las armas."
     },
     {
      "si": [
       "gana:mision",
       "duelo"
      ],
      "text": "{contra} queda en el suelo. {manda} baja el arma."
     },
     {
      "fx": "telon",
      "lugar": "Puente",
      "si": [
       "gana:mision"
      ]
     },
     {
      "si": [
       "gana:mision",
       "duelo",
       "con_contra",
       "con_manda"
      ],
      "text": "{manda} levanta a {contra}. Nadie dice nada mientras lo hace."
     },
     {
      "si": [
       "gana:mision",
       "cayeron",
       "!duelo"
      ],
      "text": "Levantan a los que quedaron en el suelo, a los de un lado y a los del otro. Nadie dice nada mientras lo hacen."
     },
     {
      "who": [
       "noemi",
       "robles",
       "clara",
       "greta",
       "duarte",
       "vera",
       "dante",
       "nico",
       "amparo",
       "maidana",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "!gana:nadie",
       "murieron"
      ],
      "text": "{murieron}."
     },
     {
      "who": [
       "noemi",
       "clara",
       "vera",
       "robles",
       "greta",
       "amparo",
       "nico",
       "dante",
       "duarte"
      ],
      "si": [
       "!gana:nadie",
       "remataron"
      ],
      "text": "Eso no lo hizo el enjambre. Lo hicimos nosotros."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "con_contra",
       "dec:respuesta=verdad"
      ],
      "text": "Se va a apagar igual. Usted lo sabe."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "con_contra",
       "dec:respuesta=verdad"
      ],
      "text": "Todo se apaga. Que tarde."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "con_contra",
       "con_manda",
       "dec:respuesta=calla"
      ],
      "text": "Ni siquiera ahora lo va a decir."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "con_contra",
       "!con_manda",
       "dec:respuesta=calla"
      ],
      "text": "Se murió sin decirlo. Déjenme verlo, por lo menos."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "con_contra",
       "dec:respuesta=calla"
      ],
      "text": "No."
     },
     {
      "elige": "destino",
      "si": [
       "gana:mision",
       "con_contra",
       "con_manda"
      ],
      "titulo": "¿Qué se hace con {contra}?",
      "nota": "La nave sigue su rumbo. Lo decide {manda}.",
      "opciones": [
       {
        "v": "perdona",
        "name": "Perdonar",
        "text": "Que cada uno vuelva a su puesto, como si no hubiera pasado. Casi todos lo van a agradecer.",
        "marca": true,
        "si": [
         "!duelo"
        ]
       },
       {
        "v": "perdona",
        "name": "Perdonar",
        "text": "Que vuelva a su puesto, como si no hubiera pasado. No queda nadie más para ocuparlo.",
        "marca": true,
        "si": [
         "duelo"
        ]
       },
       {
        "v": "encierra",
        "name": "Encerrar",
        "text": "Al calabozo. No sale a pelear en lo que queda de viaje."
       },
       {
        "v": "espacio",
        "name": "Lanzar al espacio",
        "text": "Que nadie vuelva a intentarlo. Muere, y nadie lo va a olvidar.",
        "si": [
         "!duelo"
        ]
       },
       {
        "v": "espacio",
        "name": "Lanzar al espacio",
        "text": "Muere, y {manda} sigue el viaje a solas.",
        "si": [
         "duelo"
        ]
       }
      ]
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:destino=perdona",
       "!duelo"
      ],
      "text": "Vuelva a su puesto. Todos, a su puesto."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:destino=perdona",
       "duelo"
      ],
      "text": "Vuelva a su puesto."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "dec:destino=perdona"
      ],
      "text": "No le di la razón."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:destino=perdona"
      ],
      "text": "No se la pedí."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:destino=encierra",
       "!duelo"
      ],
      "text": "Al calabozo. Con agua, con comida y con una manta. Y que nadie le hable a través de la puerta."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:destino=encierra",
       "duelo"
      ],
      "text": "Al calabozo. Le voy a llevar agua, comida y una manta. No me hable a través de la puerta."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "dec:destino=encierra"
      ],
      "text": "Va a necesitar a alguien que baje esta nave. Ya sabe dónde encontrarme."
     },
     {
      "si": [
       "gana:mision",
       "dec:destino=espacio",
       "!duelo"
      ],
      "text": "{manda} camina con {contra} hasta la esclusa. Nadie ayuda. Nadie se pone en medio."
     },
     {
      "si": [
       "gana:mision",
       "dec:destino=espacio",
       "duelo"
      ],
      "text": "{manda} camina con {contra} hasta la esclusa. No queda nadie que se ponga en medio."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "dec:destino=espacio",
       "dec:respuesta=verdad"
      ],
      "text": "Una vida contra mundos enteros. Es su cuenta, no la mía. Empiece por aquí."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "dec:destino=espacio",
       "dec:respuesta=calla",
       "!duelo"
      ],
      "text": "Pregúntenle qué hay adentro. Pregúntenselo todos los días."
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "dec:destino=espacio",
       "dec:respuesta=calla",
       "duelo"
      ],
      "text": "Ya no queda nadie a quien ocultárselo. Dígamelo."
     },
     {
      "si": [
       "gana:mision",
       "dec:destino=espacio",
       "dec:respuesta=calla",
       "duelo"
      ],
      "text": "{manda} no contesta."
     },
     {
      "fx": "esclusa",
      "si": [
       "gana:mision",
       "dec:destino=espacio"
      ],
      "text": "La compuerta se abre y se cierra. Dura menos de lo que parece."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "con_manda",
       "!entra_uno",
       "!duelo"
      ],
      "text": "Ya saben lo que llevamos. Ahora quiero que lo vean."
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "con_manda",
       "!entra_uno",
       "duelo"
      ],
      "text": "Ya sabe lo que llevamos. Ahora quiero que lo vea."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "con_manda"
      ],
      "text": "{manda} pasa la tarjeta. La puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "con_manda",
       "con_contra"
      ],
      "text": "De madrugada, {manda} baja a la bóveda sin avisarle a nadie. Pasa la tarjeta."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "con_manda",
       "!con_contra",
       "!duelo"
      ],
      "text": "De madrugada, {manda} baja a la bóveda sin avisarle a nadie. Pasa la tarjeta."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "con_manda",
       "!con_contra",
       "duelo"
      ],
      "text": "De madrugada, {manda} baja a la bóveda. Ya no hay a quién ocultárselo. Pasa la tarjeta."
     },
     {
      "si": [
       "gana:mision",
       "!con_manda"
      ],
      "text": "{manda} no llegó a verlo. Nadie discute lo que hay que hacer. La tarjeta entra, y la puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "razon:timon"
      ],
      "text": "{contra} pone las dos manos en el timón. El suelo se inclina: la nave empieza a girar."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "razon:nadie",
       "!duelo"
      ],
      "text": "Del lado de {manda} no queda nadie de pie. {contra} camina hasta el timón sin apuro, y la nave empieza a girar."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "razon:nadie",
       "duelo"
      ],
      "text": "{manda} queda en el suelo. {contra} camina hasta el timón sin apuro, y la nave empieza a girar."
     },
     {
      "fx": "telon",
      "lugar": "Puente",
      "si": [
       "gana:planeta",
       "modo:timon"
      ]
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "duelo",
       "con_manda"
      ],
      "text": "Después vuelve, y levanta a {manda}."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "cayeron",
       "!duelo"
      ],
      "text": "Levantan a los que quedaron en el suelo, a los de un lado y a los del otro."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "modo:timon"
      ],
      "text": "Antes de soltarla quiero verla. Por esa cosa murió gente."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "entra_uno"
      ],
      "text": "La tarjeta entra, y la puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "!entra_uno",
       "duelo"
      ],
      "text": "Bajan los dos. La tarjeta entra, y la puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:planeta",
       "modo:timon",
       "!entra_uno",
       "!duelo"
      ],
      "text": "Bajan todos. La tarjeta entra, y la puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:planeta",
       "modo:boveda",
       "razon:boveda"
      ],
      "text": "La tarjeta entra. La puerta tarda en abrirse, como si nunca lo hubiera hecho."
     },
     {
      "si": [
       "gana:planeta",
       "modo:boveda",
       "razon:nadie",
       "!duelo"
      ],
      "text": "Del lado de {manda} no queda nadie de pie. {contra} pasa la tarjeta. La puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:planeta",
       "modo:boveda",
       "razon:nadie",
       "duelo"
      ],
      "text": "{manda} queda en el suelo. {contra} pasa la tarjeta. La puerta tarda en abrirse."
     },
     {
      "si": [
       "gana:planeta",
       "modo:boveda",
       "duelo",
       "con_manda"
      ],
      "text": "{contra} vuelve, y levanta a {manda}. Entran los dos."
     },
     {
      "si": [
       "gana:planeta",
       "modo:boveda",
       "cayeron",
       "!duelo"
      ],
      "text": "Levantan a los que quedaron en el suelo. Nadie quiere quedarse afuera, ni los que peleaban para que no se abriera."
     },
     {
      "who": "quiroga",
      "si": [
       "razon:habla",
       "abrio:quiroga"
      ],
      "text": "Ibarra. Deje eso un momento. Míreme."
     },
     {
      "who": "ibarra",
      "si": [
       "razon:habla",
       "dec:respuesta=calla",
       "abrio:quiroga"
      ],
      "text": "Vine a pedirle una sola cosa, capitán. La misma de siempre."
     },
     {
      "who": "quiroga",
      "si": [
       "razon:habla",
       "dec:respuesta=calla",
       "abrio:quiroga"
      ],
      "text": "Lo sé. Hizo bien en pedirla. Hice mal en no contestarle."
     },
     {
      "who": "ibarra",
      "si": [
       "razon:habla",
       "dec:respuesta=verdad",
       "abrio:quiroga"
      ],
      "text": "Ya sé lo que hay adentro. Quería verlo antes de morirme por eso."
     },
     {
      "si": [
       "razon:habla",
       "abrio:quiroga"
      ],
      "text": "El capitán saca la tarjeta del bolsillo, y se la da."
     },
     {
      "who": "@abrio",
      "si": [
       "razon:habla",
       "manda:quiroga",
       "!abrio:quiroga",
       "con:quiroga"
      ],
      "text": "El capitán cayó viniendo a buscarlo. Quería hablar con usted. Ayúdeme a levantarlo."
     },
     {
      "si": [
       "razon:habla",
       "manda:quiroga",
       "!abrio:quiroga",
       "con:quiroga"
      ],
      "text": "Lo levantan entre los dos. El capitán no dice nada. Saca la tarjeta del bolsillo, y se la da a Ibarra."
     },
     {
      "who": "@abrio",
      "si": [
       "razon:habla",
       "manda:quiroga",
       "sin:quiroga"
      ],
      "text": "El capitán murió viniendo a buscarlo. Traía esto. Creo que era para usted."
     },
     {
      "si": [
       "razon:habla",
       "manda:quiroga",
       "sin:quiroga"
      ],
      "text": "Es la tarjeta. Ibarra la mira un rato antes de usarla."
     },
     {
      "who": "lucio",
      "si": [
       "razon:habla",
       "abrio:lucio",
       "manda:lucio"
      ],
      "text": "Ibarra. Espere. Esa puerta no la abre solo."
     },
     {
      "who": "ibarra",
      "si": [
       "razon:habla",
       "dec:respuesta=calla",
       "abrio:lucio",
       "manda:lucio"
      ],
      "text": "Viene a decirme que no, otra vez."
     },
     {
      "who": "lucio",
      "si": [
       "razon:habla",
       "dec:respuesta=calla",
       "abrio:lucio",
       "manda:lucio"
      ],
      "text": "Vengo a decirle que sí. Me sirve más de mi lado que muerto contra una puerta."
     },
     {
      "who": "ibarra",
      "si": [
       "razon:habla",
       "dec:respuesta=verdad",
       "abrio:lucio",
       "manda:lucio"
      ],
      "text": "Ya sé lo que hay adentro. Quería verlo antes de morirme por eso."
     },
     {
      "who": "lucio",
      "si": [
       "razon:habla",
       "dec:respuesta=verdad",
       "abrio:lucio",
       "manda:lucio"
      ],
      "text": "Es razonable. Véalo, y vuelva a la mesa. Lo necesito en el timón."
     },
     {
      "who": "@abrio",
      "si": [
       "razon:habla",
       "manda:lucio",
       "!abrio:lucio",
       "con:lucio"
      ],
      "text": "Lucio cayó viniendo a buscarlo. No sé qué iba a decirle. Yo solo quiero que esto termine."
     },
     {
      "who": "@abrio",
      "si": [
       "razon:habla",
       "manda:lucio",
       "sin:lucio"
      ],
      "text": "Lucio murió viniendo a buscarlo. No sé qué iba a decirle. Yo solo quiero que esto termine."
     },
     {
      "si": [
       "razon:habla",
       "manda:lucio"
      ],
      "text": "La tarjeta entra, y la puerta tarda en abrirse."
     },
     {
      "si": [
       "razon:tarde"
      ],
      "text": "Cuando llegan a la puerta, ya no hay con quién hablar. Ibarra murió con la mano en la cerradura."
     },
     {
      "who": "quiroga",
      "si": [
       "razon:tarde"
      ],
      "text": "Nunca le contesté. Abran. Que alguien vea lo que él quería ver."
     },
     {
      "who": "lucio",
      "si": [
       "razon:tarde",
       "manda:lucio"
      ],
      "text": "Abran. Ya no tiene sentido seguir callándolo."
     },
     {
      "si": [
       "razon:tarde"
      ],
      "text": "La tarjeta entra, y la puerta tarda en abrirse."
     },
     {
      "si": [
       "razon:boveda",
       "gana:nadie",
       "hay_manda",
       "!solo"
      ],
      "text": "{manda} pasa la tarjeta. La puerta tarda en abrirse."
     },
     {
      "si": [
       "razon:boveda",
       "gana:nadie",
       "hay_manda",
       "solo"
      ],
      "text": "La tarjeta entra. Nadie más oye abrirse la puerta."
     },
     {
      "si": [
       "razon:boveda",
       "gana:nadie",
       "!hay_manda"
      ],
      "text": "La tarjeta entra. La puerta tarda en abrirse, como si nunca lo hubiera hecho."
     }
    ],
    "adentro": [
     {
      "fx": "oscuro",
      "text": "No se ve nada. Los pasos tardan en volver."
     },
     {
      "fx": "late",
      "text": "Entonces late."
     },
     {
      "text": "Blindaje de arriba abajo, sin una sola rendija. Adentro no hay nadie. Solo eso, en el medio, encendido."
     },
     {
      "si": [
       "bodega_perdida"
      ],
      "text": "Los que se oían caminar de noche caminaban alrededor, del otro lado del blindaje. Ninguno había entrado."
     },
     {
      "who": [
       "duarte",
       "greta",
       "clara",
       "noemi",
       "robles",
       "vera",
       "dante",
       "maidana",
       "nico",
       "ibarra",
       "amparo"
      ],
      "si": [
       "!entra_uno"
      ],
      "text": "Todo este lugar, para una sola cosa."
     },
     {
      "who": "lucio",
      "si": [
       "entra_uno",
       "gana:mision"
      ],
      "text": "Más grande que en los planos."
     },
     {
      "who": [
       "robles",
       "maidana",
       "dante",
       "clara",
       "greta",
       "noemi",
       "duarte",
       "vera",
       "nico",
       "amparo",
       "ibarra",
       "quiroga",
       "lucio"
      ],
      "si": [
       "!entra_uno"
      ],
      "otro": true,
      "text": "En el pasillo ya no se oyen golpes."
     },
     {
      "fx": "entran",
      "si": [
       "!entra_uno"
      ],
      "text": "La puerta quedó abierta. Entran por ahí, uno atrás de otro, y pasan al lado de la tripulación, rozándola. Ninguno la mira."
     },
     {
      "fx": "entran",
      "si": [
       "entra_uno"
      ],
      "text": "La puerta quedó abierta. Entran por ahí, uno atrás de otro, y pasan rozándole el traje. Ninguno se detiene."
     },
     {
      "who": "quiroga",
      "si": [
       "!entra_uno",
       "dos",
       "manda:quiroga"
      ],
      "text": "No se mueva. No vienen por nosotros. Nunca vinieron por nosotros. Estábamos en el medio."
     },
     {
      "who": "quiroga",
      "si": [
       "!entra_uno",
       "!dos",
       "manda:quiroga"
      ],
      "text": "No se muevan. No vienen por nosotros. Nunca vinieron por nosotros. Estábamos en el medio."
     },
     {
      "who": "lucio",
      "si": [
       "!entra_uno",
       "dos",
       "manda:lucio"
      ],
      "text": "No se mueva. No vienen por nosotros. Para ellos éramos una puerta cerrada."
     },
     {
      "who": "lucio",
      "si": [
       "!entra_uno",
       "!dos",
       "manda:lucio"
      ],
      "text": "No se muevan. No vienen por nosotros. Para ellos éramos una puerta cerrada."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "ibarra",
       "clara",
       "greta",
       "dante",
       "duarte",
       "vera",
       "nico",
       "amparo"
      ],
      "si": [
       "!entra_uno",
       "sin:quiroga",
       "sin:lucio"
      ],
      "text": "No vienen por nosotros. Nunca vinieron por nosotros. Estábamos en el medio."
     },
     {
      "who": "ibarra",
      "si": [
       "!entra_uno",
       "dec:respuesta=verdad",
       "con_manda"
      ],
      "text": "¿Por esto no se podía abrir?"
     },
     {
      "who": [
       "clara",
       "greta",
       "noemi",
       "duarte",
       "robles",
       "maidana",
       "dante",
       "nico",
       "vera",
       "amparo"
      ],
      "si": [
       "!entra_uno",
       "dec:respuesta=verdad",
       "con_manda",
       "sin:ibarra"
      ],
      "text": "¿Por esto no se podía abrir?"
     },
     {
      "who": "@manda",
      "si": [
       "!entra_uno",
       "dec:respuesta=verdad",
       "con_manda"
      ],
      "text": "Cerrada, la sienten a través del blindaje, y nos siguen. Abierta, vienen hasta ella. Si llegan todos, la aplastan."
     },
     {
      "who": "quiroga",
      "si": [
       "!entra_uno",
       "dec:respuesta=calla"
      ],
      "text": "Por esto no se abría. Si llegan todos, la aplastan."
     },
     {
      "who": "lucio",
      "si": [
       "!entra_uno",
       "dec:respuesta=calla",
       "sin:quiroga"
      ],
      "text": "Por esto no se abría. Si llegan todos, la aplastan."
     },
     {
      "fx": "cierra",
      "si": [
       "!entra_uno",
       "dos"
      ],
      "text": "Empujan la puerta entre los dos, antes de que pasen más. Los que entraron ni se enteran."
     },
     {
      "fx": "cierra",
      "si": [
       "!entra_uno",
       "!dos"
      ],
      "text": "Entre varios empujan la puerta, antes de que pasen más. Los que entraron ni se enteran."
     },
     {
      "fx": "cierra",
      "si": [
       "entra_uno"
      ],
      "text": "La puerta se cierra sola, con su propio peso. Los que entraron ni se enteran."
     },
     {
      "fx": "rodean",
      "text": "Bajaron al pozo, treparon por las paredes y la rodearon. Ahora están quietos."
     },
     {
      "who": "nico",
      "si": [
       "!entra_uno"
      ],
      "text": "¿Cuántos son?"
     },
     {
      "who": [
       "robles",
       "maidana",
       "clara",
       "greta",
       "duarte",
       "dante",
       "noemi",
       "ibarra",
       "vera",
       "amparo"
      ],
      "si": [
       "!entra_uno",
       "con:nico"
      ],
      "text": "Mejor no contarlos."
     },
     {
      "who": "quiroga",
      "si": [
       "entra_uno",
       "gana:mision"
      ],
      "text": "Buenas noches."
     },
     {
      "who": "quiroga",
      "si": [
       "!entra_uno",
       "dos",
       "dec:respuesta=verdad",
       "manda:quiroga"
      ],
      "text": "Camine despacio. Mientras la luz lata, para ellos no hay otra cosa."
     },
     {
      "who": "quiroga",
      "si": [
       "!entra_uno",
       "!dos",
       "dec:respuesta=verdad",
       "manda:quiroga"
      ],
      "text": "Caminen despacio. Mientras la luz lata, para ellos no hay otra cosa."
     },
     {
      "who": "lucio",
      "si": [
       "!entra_uno",
       "dos",
       "dec:respuesta=verdad",
       "manda:lucio"
      ],
      "text": "Camine despacio. Mientras la luz lata, para ellos aquí no hay nadie."
     },
     {
      "who": "lucio",
      "si": [
       "!entra_uno",
       "!dos",
       "dec:respuesta=verdad",
       "manda:lucio"
      ],
      "text": "Caminen despacio. Mientras la luz lata, para ellos aquí no hay nadie."
     },
     {
      "who": "@contra",
      "si": [
       "!entra_uno",
       "!dec:respuesta=verdad"
      ],
      "text": "Despacio. Quiero ver qué es eso."
     }
    ],
    "mira_placa": [
     {
      "text": "Una chapa de bronce, con una sola línea: «Mantener encendido»."
     },
     {
      "text": "Debajo está el registro. Hay una sola firma, de la noche en que zarparon: Amparo."
     },
     {
      "who": "amparo",
      "text": "Esa letra es mía. Me temblaba la mano. Se nota, ¿no?"
     },
     {
      "who": [
       "clara",
       "greta",
       "noemi",
       "robles",
       "nico",
       "dante",
       "duarte",
       "vera",
       "maidana",
       "ibarra"
      ],
      "si": [
       "sin:amparo",
       "!entra_uno"
      ],
      "text": "No dice qué es. No dice para quién. Dice qué hay que hacer, y nada más."
     },
     {
      "who": "quiroga",
      "si": [
       "entra_uno"
      ],
      "text": "La primera vez que la leí, pensé que faltaba el resto."
     },
     {
      "who": "lucio",
      "si": [
       "entra_uno"
      ],
      "text": "Dos palabras. No hacían falta más."
     }
    ],
    "mira_carga": [
     {
      "text": "Cajones de la colonia, con su franja verde y su etiqueta. El primero está vacío. El segundo también."
     },
     {
      "text": "El de atrás ni siquiera es un cajón. Es un frente pintado, sostenido con dos listones."
     },
     {
      "who": "duarte",
      "text": "Los subí yo. Pesaban poco, y firmé igual."
     },
     {
      "who": "vera",
      "si": [
       "!entra_uno"
      ],
      "text": "Yo traía semillas para esa gente."
     },
     {
      "who": [
       "greta",
       "noemi",
       "clara",
       "robles",
       "dante",
       "nico",
       "maidana",
       "ibarra",
       "amparo"
      ],
      "si": [
       "sin:duarte",
       "sin:vera",
       "!entra_uno"
      ],
      "text": "Le escribieron un número de serie a cada uno. Se tomaron el trabajo."
     },
     {
      "who": "quiroga",
      "si": [
       "entra_uno"
      ],
      "text": "Nadie los miró dos veces. Con eso contaban."
     },
     {
      "who": "lucio",
      "si": [
       "entra_uno"
      ],
      "text": "Nadie pregunta por lo que ya tiene etiqueta."
     }
    ],
    "mira_rumbo": [
     {
      "text": "Un mapa de luz. La nave es un punto. Muy atrás hay otros, más grandes: cada uno es un mundo con gente."
     },
     {
      "text": "Entre la nave y esos mundos hay una nube que se mueve. Va hacia la nave. Delante de la nave no hay nada."
     },
     {
      "who": [
       "noemi",
       "greta",
       "clara",
       "dante",
       "robles",
       "maidana",
       "duarte",
       "vera",
       "amparo"
      ],
      "si": [
       "!entra_uno"
      ],
      "text": "En ese nací yo."
     },
     {
      "who": [
       "dante",
       "robles",
       "nico",
       "clara",
       "ibarra",
       "maidana",
       "duarte",
       "noemi",
       "vera",
       "greta",
       "amparo"
      ],
      "otro": true,
      "si": [
       "!entra_uno"
      ],
      "text": "Cada día queda más lejos. Ellos también."
     },
     {
      "who": "quiroga",
      "si": [
       "entra_uno"
      ],
      "text": "Cada día quedan más lejos. Es lo único que salió bien."
     },
     {
      "who": "lucio",
      "si": [
       "entra_uno"
      ],
      "text": "Ninguno de esos puntos sabe que existimos. Así se mide que funciona."
     }
    ],
    "mira_enjambre": [
     {
      "text": "Están a un brazo de distancia. Se oye un roce, como de hojas secas. Ninguno se da vuelta."
     },
     {
      "text": "Con cada latido la luz les pasa por los ojos, a todos a la vez."
     },
     {
      "who": "nico",
      "si": [
       "!entra_uno"
      ],
      "text": "Podría tocarlo."
     },
     {
      "who": [
       "dante",
       "greta",
       "robles",
       "maidana",
       "noemi",
       "clara",
       "duarte",
       "vera",
       "amparo",
       "ibarra"
      ],
      "si": [
       "con:nico",
       "!entra_uno"
      ],
      "text": "Ni se te ocurra."
     },
     {
      "who": [
       "clara",
       "vera",
       "noemi",
       "greta",
       "robles",
       "dante",
       "maidana",
       "duarte",
       "amparo",
       "ibarra"
      ],
      "si": [
       "!entra_uno"
      ],
      "otro": true,
      "text": "No están cazando. Están escuchando."
     },
     {
      "who": "quiroga",
      "si": [
       "entra_uno"
      ],
      "text": "En el pasillo nos matan. Aquí parecen dormidos."
     },
     {
      "who": "lucio",
      "si": [
       "entra_uno"
      ],
      "text": "Obedecen mejor que nadie en esta nave."
     }
    ],
    "mira_baliza": [
     {
      "text": "De cerca, el latido se siente en el pecho antes que en los ojos."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:mision",
       "dec:respuesta=calla"
      ],
      "text": "Bitácora. Sigue encendida. La siguen a ella. Mientras la sigan, no llegan a ningún lugar donde haya gente."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:mision",
       "dec:respuesta=calla"
      ],
      "text": "No hay ninguna colonia. Hoy estuve a punto de decirlo."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:mision",
       "dec:respuesta=calla"
      ],
      "text": "Hoy entraron algunos. Que se queden. Si llegaran todos la aplastarían, y los de afuera quedarían sueltos. Por eso no se abre."
     },
     {
      "who": "lucio",
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "manda:lucio"
      ],
      "text": "Bitácora. Sigue encendida, y el enjambre la sigue. Los mundos que dejamos atrás no van a enterarse nunca. Así estaba previsto."
     },
     {
      "who": "lucio",
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "manda:lucio"
      ],
      "text": "Costó más gente de la que había calculado. El resultado es el mismo."
     },
     {
      "who": "lucio",
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "manda:lucio"
      ],
      "text": "Entraron algunos. No alcanzan a dañarla. Todos, sí. Por eso no se abre."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "con_manda"
      ],
      "text": "Se queda un rato mirándola. Después sale, y vuelve a cerrar. Ellos se quedan adentro."
     },
     {
      "who": "amparo",
      "si": [
       "!entra_uno"
      ],
      "text": "Es esta. La encendí yo."
     },
     {
      "who": "nico",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad"
      ],
      "text": "¿Y por esto nos vamos a morir?"
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "con:nico"
      ],
      "text": "Por esto no van a morir ellos. Los del mapa."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "clara",
       "duarte",
       "vera",
       "amparo"
      ],
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "con_manda"
      ],
      "text": "¿Y ahora qué hacemos?"
     },
     {
      "who": "@contra",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "con_manda",
       "duelo",
       "!entra_uno"
      ],
      "text": "¿Y ahora qué hacemos?"
     },
     {
      "who": "@manda",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "!entra_uno"
      ],
      "text": "Lo mismo que ayer. Pero sabiendo."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "entra_uno",
       "duelo"
      ],
      "text": "Bitácora. Sigue encendida. Esta vez lo dije. Me escuchó una sola persona, y no le alcanzó."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "entra_uno",
       "!duelo"
      ],
      "text": "Bitácora. Sigue encendida. Esta vez lo dije. No quedó nadie que quisiera verla conmigo."
     },
     {
      "who": "lucio",
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "entra_uno",
       "manda:lucio"
      ],
      "text": "Bitácora. Sigue encendida. Se dijo en voz alta, y el resultado es el mismo."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "entra_uno"
      ],
      "text": "La luz late despacio. No hay nadie más a quien alcance."
     },
     {
      "who": [
       "clara",
       "greta",
       "duarte",
       "robles",
       "noemi",
       "dante",
       "nico",
       "maidana",
       "vera",
       "ibarra"
      ],
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "!con_manda"
      ],
      "text": "No es una carga. Es una baliza. Los está llamando."
     },
     {
      "who": "lucio",
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "!con_manda"
      ],
      "text": "Para que nos sigan a nosotros, y no vayan a los mundos habitados. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": [
       "noemi",
       "robles",
       "clara",
       "greta",
       "maidana",
       "dante",
       "duarte",
       "nico",
       "vera",
       "amparo",
       "ibarra"
      ],
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "!con_manda",
       "sin:lucio",
       "!entra_uno"
      ],
      "otro": true,
      "text": "Para que nos sigan a nosotros, y no vayan a donde hay gente. Por eso no había ninguna colonia en el mapa."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "duarte",
       "greta",
       "amparo",
       "dante",
       "clara",
       "nico",
       "vera",
       "lucio"
      ],
      "si": [
       "gana:mision",
       "!con_manda"
      ],
      "text": "{manda} murió para que siguiera encendida. Se queda encendida."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "!entra_uno",
       "!dos"
      ],
      "text": "La luz late despacio. Nadie quiere ser el primero en irse."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=verdad",
       "!entra_uno",
       "dos"
      ],
      "text": "La luz late despacio. Ninguno de los dos quiere ser el primero en irse."
     },
     {
      "si": [
       "gana:mision",
       "dec:respuesta=calla",
       "!con_manda",
       "!entra_uno"
      ],
      "text": "La luz late despacio. Nadie quiere ser el primero en irse."
     },
     {
      "who": [
       "clara",
       "greta",
       "duarte",
       "robles",
       "noemi",
       "dante",
       "nico",
       "maidana",
       "vera",
       "ibarra"
      ],
      "si": [
       "gana:planeta",
       "modo:boveda"
      ],
      "text": "No es una carga. Es una baliza. Los está llamando."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:planeta",
       "modo:boveda"
      ],
      "text": "Los aleja de los mundos habitados. Mientras late, la siguen a ella. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": "lucio",
      "si": [
       "gana:planeta",
       "modo:boveda",
       "sin:quiroga"
      ],
      "text": "Los aleja de los mundos habitados. Mientras late, la siguen a ella. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": [
       "noemi",
       "robles",
       "ibarra",
       "clara",
       "greta",
       "maidana",
       "dante",
       "duarte",
       "nico",
       "vera",
       "amparo"
      ],
      "si": [
       "gana:planeta",
       "modo:boveda",
       "sin:quiroga",
       "sin:lucio",
       "!entra_uno"
      ],
      "otro": true,
      "text": "Para que nos sigan a nosotros, y no vayan a donde hay gente. Por eso no había ninguna colonia en el mapa."
     },
     {
      "who": [
       "noemi",
       "clara",
       "dante",
       "nico",
       "greta",
       "robles",
       "vera",
       "duarte",
       "maidana",
       "amparo",
       "ibarra"
      ],
      "si": [
       "gana:planeta",
       "modo:boveda",
       "!entra_uno"
      ],
      "otro": true,
      "text": "Somos la carnada."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "modo:boveda",
       "!entra_uno"
      ],
      "text": "Peleamos por no saber esto. Con decirlo alcanzaba."
     },
     {
      "si": [
       "gana:planeta",
       "modo:boveda",
       "guardianes"
      ],
      "text": "Ahora lo saben todos. Y vuelven a elegir, uno por uno."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta"
      ],
      "text": "La nave baja al planeta. Esto se suelta encendido, con ellos adentro, para que los de afuera lo sigan y no nos sigan a nosotros."
     },
     {
      "who": "amparo",
      "si": [
       "gana:planeta",
       "guardian:amparo"
      ],
      "text": "Se apaga sola en unos días si nadie la mantiene. Yo sé mantenerla."
     },
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "duarte",
       "robles",
       "noemi",
       "dante",
       "maidana",
       "quiroga",
       "lucio"
      ],
      "si": [
       "gana:planeta",
       "!guardian:amparo"
      ],
      "text": "Se apaga sola en unos días si nadie la mantiene."
     },
     {
      "who": "maidana",
      "si": [
       "gana:planeta",
       "guardian:maidana"
      ],
      "text": "Alguien tiene que quedarse, entonces. Yo no tengo a nadie esperándome."
     },
     {
      "who": "robles",
      "si": [
       "gana:planeta",
       "guardian:robles"
      ],
      "text": "Es una guardia. Hice cientos."
     },
     {
      "who": "nico",
      "si": [
       "gana:planeta",
       "guardian:nico"
      ],
      "text": "Dante se habría quedado."
     },
     {
      "who": "dante",
      "si": [
       "gana:planeta",
       "guardian:dante"
      ],
      "text": "A mí abajo no me espera nadie."
     },
     {
      "elige": "destino",
      "si": [
       "gana:planeta",
       "con_manda",
       "manda:quiroga"
      ],
      "titulo": "¿Qué se hace con el capitán?",
      "nota": "La nave baja. Lo decide {contra}.",
      "opciones": [
       {
        "v": "perdona",
        "name": "Perdonar",
        "text": "Baja con los demás. La baliza se suelta encendida, sin nadie que la cuide.",
        "marca": true,
        "si": [
         "!duelo"
        ]
       },
       {
        "v": "perdona",
        "name": "Perdonar",
        "text": "Bajan los dos. La baliza se suelta encendida, sin nadie que la cuide.",
        "marca": true,
        "si": [
         "duelo"
        ]
       },
       {
        "v": "baliza",
        "name": "Dejar que se quede",
        "text": "El capitán se queda solo en la bóveda, manteniendo la baliza encendida. Les da tiempo a los que bajan.",
        "si": [
         "!guardianes",
         "!duelo"
        ]
       },
       {
        "v": "baliza",
        "name": "Dejar que se quede",
        "text": "El capitán se queda solo en la bóveda, manteniendo la baliza encendida. {contra} baja a solas.",
        "si": [
         "duelo"
        ]
       },
       {
        "v": "baliza",
        "name": "Dejar que se quede",
        "text": "El capitán se queda en la bóveda, manteniendo la baliza encendida, y con él {guardianes}. Les dan tiempo a los que bajan.",
        "si": [
         "guardianes"
        ]
       },
       {
        "v": "encierra",
        "name": "Encerrar",
        "text": "Baja como prisionero. La baliza se suelta encendida, sin nadie que la cuide."
       },
       {
        "v": "espacio",
        "name": "Lanzar al espacio",
        "text": "Que pague por todos los que no supieron por qué morían."
       }
      ]
     },
     {
      "elige": "destino",
      "si": [
       "gana:planeta",
       "con_manda",
       "manda:lucio"
      ],
      "titulo": "¿Qué se hace con Lucio?",
      "nota": "La nave baja. Lo decide {contra}.",
      "opciones": [
       {
        "v": "perdona",
        "name": "Perdonar",
        "text": "Baja con los demás. La baliza se suelta encendida, sin nadie que la cuide.",
        "marca": true,
        "si": [
         "!duelo"
        ]
       },
       {
        "v": "perdona",
        "name": "Perdonar",
        "text": "Bajan los dos. La baliza se suelta encendida, sin nadie que la cuide.",
        "marca": true,
        "si": [
         "duelo"
        ]
       },
       {
        "v": "baliza",
        "name": "Dejar que se quede",
        "text": "Lucio se queda en la bóveda, manteniendo la baliza encendida. Les da tiempo a los que bajan.",
        "si": [
         "!guardianes",
         "!duelo"
        ]
       },
       {
        "v": "baliza",
        "name": "Dejar que se quede",
        "text": "Lucio se queda en la bóveda, manteniendo la baliza encendida. {contra} baja a solas.",
        "si": [
         "duelo"
        ]
       },
       {
        "v": "baliza",
        "name": "Dejar que se quede",
        "text": "Lucio se queda en la bóveda, manteniendo la baliza encendida, y con él {guardianes}. Les dan tiempo a los que bajan.",
        "si": [
         "guardianes"
        ]
       },
       {
        "v": "encierra",
        "name": "Encerrar",
        "text": "Baja como prisionero. La baliza se suelta encendida, sin nadie que la cuide."
       },
       {
        "v": "espacio",
        "name": "Lanzar al espacio",
        "text": "Que pague por todos los que no supieron por qué morían."
       }
      ]
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "dec:destino=perdona",
       "manda:quiroga",
       "!duelo"
      ],
      "text": "Baja con nosotros, capitán. Aquí arriba ya no manda. Abajo, ya veremos."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "dec:destino=perdona",
       "manda:quiroga",
       "duelo"
      ],
      "text": "Baja conmigo, capitán. Aquí arriba ya no manda. Abajo, ya veremos."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:planeta",
       "dec:destino=perdona"
      ],
      "text": "Si se apaga, van a saber dónde estamos."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "dec:destino=perdona",
       "manda:lucio",
       "!duelo"
      ],
      "text": "Baja con nosotros, Lucio. Y no vuelva a hablar con nadie a solas."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "dec:destino=perdona",
       "manda:lucio",
       "duelo"
      ],
      "text": "Baja conmigo, Lucio. Y no me cuente nada en el camino."
     },
     {
      "who": "lucio",
      "si": [
       "gana:planeta",
       "dec:destino=perdona",
       "manda:lucio",
       "!duelo"
      ],
      "text": "Como prefiera. Ya hablé con todos."
     },
     {
      "who": "lucio",
      "si": [
       "gana:planeta",
       "dec:destino=perdona",
       "manda:lucio",
       "duelo"
      ],
      "text": "Como prefiera."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:planeta",
       "dec:destino=baliza"
      ],
      "text": "Suéltenla conmigo adentro. Mientras yo esté, no se apaga."
     },
     {
      "who": "maidana",
      "si": [
       "gana:planeta",
       "dec:destino=baliza",
       "manda:quiroga",
       "guardian:maidana"
      ],
      "text": "Dos hacen mejor la guardia que uno, señor."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "dec:destino=baliza",
       "manda:quiroga"
      ],
      "text": "No tiene por qué hacerlo."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:planeta",
       "dec:destino=baliza"
      ],
      "text": "Es lo único que tengo por qué hacer."
     },
     {
      "who": "lucio",
      "si": [
       "gana:planeta",
       "dec:destino=baliza",
       "manda:lucio"
      ],
      "text": "Me quedo con ella. No es un sacrificio. Es lo que firmé."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "dec:destino=encierra"
      ],
      "text": "Baja con las manos atadas. Ahí abajo va a haber tiempo para que conteste todo."
     },
     {
      "who": "@manda",
      "si": [
       "gana:planeta",
       "dec:destino=encierra"
      ],
      "text": "Cuando se apague, no va a haber tiempo para nada."
     },
     {
      "fx": "telon",
      "lugar": "Puente",
      "si": [
       "gana:planeta"
      ]
     },
     {
      "si": [
       "gana:planeta",
       "dec:destino=espacio",
       "!duelo"
      ],
      "text": "Lo llevan hasta la esclusa. Camina solo. No pide nada."
     },
     {
      "si": [
       "gana:planeta",
       "dec:destino=espacio",
       "duelo"
      ],
      "text": "Van los dos hasta la esclusa. {manda} no pide nada."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:planeta",
       "dec:destino=espacio",
       "!duelo"
      ],
      "text": "Cuando se apague, acuérdense de para qué servía."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:planeta",
       "dec:destino=espacio",
       "duelo"
      ],
      "text": "Cuando se apague, acuérdese de para qué servía."
     },
     {
      "who": "lucio",
      "si": [
       "gana:planeta",
       "dec:destino=espacio",
       "manda:lucio"
      ],
      "text": "Es un error. No por mí. Era el único que sabía lo que viene después."
     },
     {
      "fx": "esclusa",
      "si": [
       "gana:planeta",
       "dec:destino=espacio"
      ],
      "text": "La compuerta se abre y se cierra."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "!con_manda",
       "dec:destino="
      ],
      "text": "No tenía que terminar así."
     },
     {
      "si": [
       "gana:planeta",
       "dec:destino=baliza"
      ],
      "text": "La bóveda se suelta cerrada, con la baliza encendida. Desde el puente se ve al enjambre abrirse en dos, y seguirla."
     },
     {
      "si": [
       "gana:planeta",
       "!dec:destino=baliza"
      ],
      "text": "La bóveda se suelta cerrada, con la baliza encendida y los que entraron a rodearla. Afuera, el enjambre se abre en dos y la sigue. Nadie sabe por cuántos días."
     },
     {
      "si": [
       "gana:planeta"
      ],
      "text": "Delante crece un planeta rojo y morado, con tormentas del tamaño de un continente."
     },
     {
      "who": "ibarra",
      "si": [
       "gana:planeta",
       "contra:ibarra",
       "!entra_uno",
       "!duelo"
      ],
      "text": "Átense a algo. Voy a bajar."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "!contra:ibarra",
       "!entra_uno",
       "!duelo"
      ],
      "text": "Átense a algo. Es la primera vez que hago esto."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "duelo",
       "!dec:destino=baliza",
       "!dec:destino=espacio"
      ],
      "text": "Átese a algo. Voy a bajar."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "duelo",
       "dec:destino=baliza"
      ],
      "text": "Bitácora. Soy toda la tripulación. Voy a bajar."
     },
     {
      "who": "@contra",
      "si": [
       "gana:planeta",
       "duelo",
       "dec:destino=espacio"
      ],
      "text": "Bitácora. Soy toda la tripulación. Voy a bajar."
     },
     {
      "who": "quiroga",
      "si": [
       "gana:nadie",
       "dec:respuesta=calla"
      ],
      "text": "Es una baliza. Llama al enjambre, para que nos siga a nosotros y no llegue a los mundos habitados. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": "lucio",
      "si": [
       "gana:nadie",
       "dec:respuesta=calla",
       "sin:quiroga"
      ],
      "text": "Es una baliza. Llama al enjambre, para que nos siga a nosotros y no llegue a los mundos habitados. No hay ninguna colonia. No la hubo nunca."
     },
     {
      "who": [
       "clara",
       "noemi",
       "greta",
       "dante",
       "nico",
       "vera",
       "duarte",
       "robles",
       "amparo",
       "maidana"
      ],
      "si": [
       "gana:nadie",
       "dec:respuesta=calla",
       "!solo"
      ],
      "otro": true,
      "text": "Somos la carnada."
     },
     {
      "who": "ibarra",
      "si": [
       "razon:habla",
       "dec:respuesta=calla",
       "con:quiroga"
      ],
      "text": "Me lo podría haber dicho el primer día."
     },
     {
      "who": "quiroga",
      "si": [
       "razon:habla",
       "dec:respuesta=calla",
       "con:ibarra"
      ],
      "text": "Sí."
     },
     {
      "who": "ibarra",
      "si": [
       "razon:habla",
       "con_manda"
      ],
      "text": "Sigo pensando que hay que bajar. Pero no voy a pelear solo contra todos. El rumbo es suyo."
     },
     {
      "who": [
       "maidana",
       "robles",
       "noemi",
       "greta",
       "dante",
       "nico",
       "clara",
       "duarte",
       "vera"
      ],
      "si": [
       "gana:nadie",
       "con_manda",
       "!solo",
       "!contra:lucio"
      ],
      "text": "¿Y qué hacemos ahora?"
     },
     {
      "who": "@manda",
      "si": [
       "gana:nadie",
       "!solo",
       "!contra:lucio"
      ],
      "text": "Mantenerla encendida."
     },
     {
      "who": "lucio",
      "si": [
       "contra:lucio",
       "gana:nadie"
      ],
      "text": "Sigue encendida. Le dije que no hacía falta mirar."
     },
     {
      "who": "quiroga",
      "si": [
       "contra:lucio",
       "gana:nadie"
      ],
      "text": "A mí me hacía falta."
     },
     {
      "who": "quiroga",
      "si": [
       "solo",
       "gana:nadie"
      ],
      "text": "Bitácora. Sigue encendida. Murieron todos, y sigue encendida. Me siento al lado. Alguien tiene que mantenerla."
     },
     {
      "who": "lucio",
      "si": [
       "solo",
       "gana:nadie"
      ],
      "text": "Bitácora. Sigue encendida. Una sola persona alcanza para mantenerla. Eso también estaba calculado."
     },
     {
      "who": [
       "clara",
       "greta",
       "duarte",
       "robles",
       "noemi",
       "ibarra",
       "dante",
       "nico",
       "maidana",
       "vera",
       "amparo"
      ],
      "si": [
       "gana:nadie",
       "!dec:respuesta=verdad",
       "sin:quiroga",
       "sin:lucio",
       "!solo"
      ],
      "text": "No es una carga. Es una baliza. Los está llamando."
     },
     {
      "who": [
       "noemi",
       "robles",
       "ibarra",
       "clara",
       "greta",
       "maidana",
       "dante",
       "duarte",
       "nico",
       "vera",
       "amparo"
      ],
      "si": [
       "gana:nadie",
       "!dec:respuesta=verdad",
       "sin:quiroga",
       "sin:lucio",
       "!solo"
      ],
      "otro": true,
      "text": "Para que nos sigan a nosotros, y no vayan a donde hay gente. Por eso no había ninguna colonia en el mapa."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "robles",
       "dante",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "solo",
       "gana:nadie"
      ],
      "text": "Bitácora. Es una baliza. Los llama. Nos siguen a nosotros para no ir a donde hay gente. Nadie nos lo dijo."
     },
     {
      "elige": "destino",
      "si": [
       "gana:nadie",
       "!con_manda"
      ],
      "titulo": "¿Qué se hace con la baliza?",
      "nota": "No queda nadie que dé la orden.",
      "opciones": [
       {
        "v": "sigue",
        "name": "Mantenerla encendida",
        "text": "Seguir el rumbo. El enjambre no llega a los mundos habitados.",
        "marca": true
       },
       {
        "v": "baja",
        "name": "Soltarla y bajar",
        "text": "Soltar la bóveda con la baliza encendida, y bajar al planeta antes de que se apague."
       }
      ]
     },
     {
      "who": [
       "ibarra",
       "duarte",
       "greta",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "dec:destino=sigue",
       "!solo",
       "!dec:respuesta=verdad"
      ],
      "text": "El capitán murió sin decirlo. Nosotros lo sabemos. Se queda encendida."
     },
     {
      "who": [
       "ibarra",
       "duarte",
       "greta",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "dec:destino=sigue",
       "!solo",
       "dec:respuesta=verdad"
      ],
      "text": "{manda} la habría mantenido encendida. Se queda encendida."
     },
     {
      "who": [
       "ibarra",
       "duarte",
       "greta",
       "maidana",
       "robles",
       "noemi",
       "dante",
       "clara",
       "nico",
       "amparo",
       "vera",
       "lucio"
      ],
      "si": [
       "dec:destino=baja",
       "!solo"
      ],
      "text": "Que la sigan a ella. Nosotros bajamos."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "robles",
       "dante",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "dec:destino=sigue",
       "solo"
      ],
      "text": "Se queda encendida. Y yo con ella."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "greta",
       "robles",
       "dante",
       "clara",
       "maidana",
       "nico",
       "amparo",
       "duarte",
       "vera"
      ],
      "si": [
       "dec:destino=baja",
       "solo"
      ],
      "text": "Que la sigan a ella. Yo bajo."
     },
     {
      "fx": "telon",
      "lugar": "Puente",
      "si": [
       "dec:destino=baja"
      ]
     },
     {
      "si": [
       "dec:destino=baja"
      ],
      "text": "La bóveda se suelta cerrada, con la baliza encendida y los que entraron a rodearla. Afuera, el enjambre se abre en dos y la sigue."
     },
     {
      "si": [
       "dec:destino=baja"
      ],
      "text": "Delante crece un planeta rojo y morado, con tormentas del tamaño de un continente."
     },
     {
      "si": [
       "gana:nadie",
       "!dec:destino=baja"
      ],
      "text": "La luz late despacio, y los alcanza a todos."
     }
    ]
   },
   "tropa": [
    {
     "id": "lucio",
     "protocolo": true
    },
    {
     "id": "robles",
     "protocolo": true
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "amparo",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    },
    {
     "id": "duarte",
     "protocolo": true
    }
   ],
   "motin": {
    "nuevos": [
     "duarte",
     "amparo",
     "lucio"
    ],
    "intruso": [
     "ibarra",
     "clara",
     "dante",
     "nico",
     "noemi"
    ],
    "consola": [
     "greta",
     "nico"
    ],
    "pruebas": [
     "radio",
     "cartas",
     "manifiesto",
     "orden"
    ],
    "muchos": 4,
    "frente": [
     "maidana",
     "dante",
     "robles",
     "nico",
     "duarte",
     "lucio",
     "greta",
     "amparo",
     "clara",
     "vera",
     "noemi"
    ],
    "lealtad": {
     "noemi": -1,
     "greta": -1.5,
     "clara": -2,
     "duarte": -2.5,
     "robles": -1,
     "amparo": 0.5
    },
    "saco": "noemi",
    "cruces": {
     "maidana|nico": {
      "verdad": [
       {
        "who": "maidana",
        "text": "Vuelve atrás, chico. No quiero ser yo."
       },
       {
        "who": "nico",
        "text": "Entonces déjeme pasar."
       }
      ],
      "calla": [
       {
        "who": "maidana",
        "text": "Baja la espada, chico."
       },
       {
        "who": "nico",
        "text": "Usted me enseñó a no bajarla."
       }
      ]
     },
     "ibarra|quiroga": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Todavía puede venir con nosotros.",
        "si": [
         "!duelo"
        ]
       },
       {
        "who": "ibarra",
        "text": "Todavía puede venir conmigo.",
        "si": [
         "duelo"
        ]
       },
       {
        "who": "quiroga",
        "text": "Y usted todavía puede entenderlo."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Dígame una palabra, una sola, y termina aquí."
       },
       {
        "who": "quiroga",
        "text": "No puedo."
       }
      ]
     },
     "greta|nico": {
      "verdad": [
       {
        "who": "greta",
        "text": "Te enseñé a soldar. No te enseñé esto."
       },
       {
        "who": "nico",
        "text": "También me enseñó a no quedarme mirando."
       }
      ],
      "calla": [
       {
        "who": "greta",
        "text": "Sal del medio, Nico. No te lo digo dos veces."
       },
       {
        "who": "nico",
        "text": "Siempre me lo dice tres."
       }
      ]
     },
     "dante|robles": {
      "verdad": [
       {
        "who": "dante",
        "text": "Teniente, déjeme sacar a Nico de aquí."
       },
       {
        "who": "robles",
        "text": "No puedo, soldado. Ojalá pudiera."
       }
      ],
      "calla": [
       {
        "who": "robles",
        "text": "Soldado. Es una orden."
       },
       {
        "who": "dante",
        "text": "Hoy no, teniente."
       }
      ]
     },
     "amparo|noemi": {
      "verdad": [
       {
        "who": "noemi",
        "text": "La encendiste sin saber qué era. Ahora lo sabes. Suéltala."
       },
       {
        "who": "amparo",
        "text": "Ahora que lo sé es cuando no puedo."
       }
      ],
      "calla": [
       {
        "who": "noemi",
        "text": "Si te lastimo, después te coso yo."
       },
       {
        "who": "amparo",
        "text": "No sé si eso me tranquiliza."
       }
      ]
     },
     "noemi|quiroga": {
      "verdad": [
       {
        "who": "noemi",
        "text": "Los tengo a todos anotados, capitán. Uno por uno."
       },
       {
        "who": "quiroga",
        "text": "Yo también."
       }
      ],
      "calla": [
       {
        "who": "noemi",
        "text": "Curé a todos los que me trajo. Nunca pregunté por qué llegaban así."
       },
       {
        "who": "quiroga",
        "text": "Se lo agradecí siempre."
       },
       {
        "who": "noemi",
        "text": "Hoy pregunto."
       }
      ]
     },
     "maidana|quiroga": {
      "verdad": [
       {
        "who": "maidana",
        "text": "La tenía en el bolsillo, señor."
       },
       {
        "who": "quiroga",
        "text": "Sí."
       },
       {
        "who": "maidana",
        "text": "Defiéndase."
       }
      ],
      "calla": [
       {
        "who": "maidana",
        "text": "No me haga hacer esto, señor."
       },
       {
        "who": "quiroga",
        "text": "Haga lo que tenga que hacer, Maidana."
       }
      ]
     },
     "ibarra|maidana": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Usted sabe cómo termina esto."
       },
       {
        "who": "maidana",
        "text": "Siempre lo supe. Por eso me quedo."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Ni siquiera sabe qué está cuidando."
       },
       {
        "who": "maidana",
        "text": "Sé a quién."
       }
      ]
     },
     "ibarra|lucio": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Ya lo sabía cuando me dijo que yo tenía razón."
       },
       {
        "who": "lucio",
        "text": "La tenía. Y trabajaba mejor creyendo que yo estaba de su lado."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Me dijo que yo tenía razón en preguntar."
       },
       {
        "who": "lucio",
        "text": "La tiene. Nunca le dije que le conviniera."
       }
      ]
     },
     "lucio|nico": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Me dijiste que tenías miedo de morirte sin haber hecho nada. Vas por buen camino."
       },
       {
        "who": "nico",
        "text": "Eso se lo conté a usted solo."
       },
       {
        "who": "lucio",
        "text": "Por eso lo sé."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Me dijiste que tenías miedo de morirte sin haber hecho nada. Vas por buen camino."
       },
       {
        "who": "nico",
        "text": "Eso se lo conté a usted solo."
       },
       {
        "who": "lucio",
        "text": "Por eso lo sé."
       }
      ]
     },
     "dante|lucio": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Te vas a cansar antes que yo. Y cuando te canses, Nico se queda solo.",
        "si": [
         "!murio:nico"
        ]
       },
       {
        "who": "lucio",
        "text": "A Nico tampoco llegaste a tiempo.",
        "si": [
         "murio:nico"
        ]
       },
       {
        "who": "dante",
        "text": "No vuelva a decir su nombre."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Te vas a cansar antes que yo. Y cuando te canses, Nico se queda solo.",
        "si": [
         "!murio:nico"
        ]
       },
       {
        "who": "lucio",
        "text": "A Nico tampoco llegaste a tiempo.",
        "si": [
         "murio:nico"
        ]
       },
       {
        "who": "dante",
        "text": "No vuelva a decir su nombre."
       }
      ]
     },
     "greta|lucio": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Siempre va con los más. Por eso nadie le pregunta qué piensa."
       },
       {
        "who": "greta",
        "text": "Me preguntan cuando algo se rompe. Como ahora."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Siempre va con los más. Por eso nadie le pregunta qué piensa."
       },
       {
        "who": "greta",
        "text": "Me preguntan cuando algo se rompe. Como ahora."
       }
      ]
     },
     "lucio|noemi": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Se le murieron en las manos, doctora. Eso no lo hizo una baliza."
       },
       {
        "who": "noemi",
        "text": "No. Lo hizo gente que saca cuentas como usted."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Se le murieron en las manos, doctora. Eso no lo hizo una puerta cerrada."
       },
       {
        "who": "noemi",
        "text": "No. Lo hizo gente que calla como usted."
       }
      ]
     },
     "clara|lucio": {
      "verdad": [
       {
        "who": "clara",
        "text": "Me mintió."
       },
       {
        "who": "lucio",
        "text": "Te dejé hablar. Lo demás lo pusiste tú."
       }
      ],
      "calla": [
       {
        "who": "clara",
        "text": "Usted sabe qué hay ahí adentro."
       },
       {
        "who": "lucio",
        "text": "Y tú sabes que no te lo voy a decir. Ahorremos tiempo."
       }
      ]
     },
     "duarte|lucio": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Firmó que no me había visto. Le pagaron por eso."
       },
       {
        "who": "duarte",
        "text": "Me pagaron mal. Y lo vi."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Firmó que no me había visto. Le pagaron por eso."
       },
       {
        "who": "duarte",
        "text": "Me pagaron mal. Y lo vi."
       }
      ]
     },
     "lucio|maidana": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Con esa tarjeta en la mano, usted habría hecho lo mismo."
       },
       {
        "who": "maidana",
        "text": "No. Esa es toda la diferencia."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Tantos años obedeciendo, y se cansa justo hoy."
       },
       {
        "who": "maidana",
        "text": "Hoy."
       }
      ]
     },
     "lucio|quiroga": {
      "verdad": [
       {
        "who": "quiroga",
        "text": "Usted firmó lo mismo que yo."
       },
       {
        "who": "lucio",
        "text": "Firmé que se cumpliera. Así ya no se cumple."
       }
      ],
      "calla": [
       {
        "who": "quiroga",
        "text": "Usted firmó lo mismo que yo."
       },
       {
        "who": "lucio",
        "text": "Firmé que se cumpliera. Así ya no se cumple."
       }
      ]
     },
     "lucio|robles": {
      "verdad": [
       {
        "who": "lucio",
        "text": "Ya perdió a su soldado, teniente. Ahora pierde el rango."
       },
       {
        "who": "robles",
        "text": "El rango se lo regalo."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Un teniente que desobedece es un hombre con un fusil, nada más."
       },
       {
        "who": "robles",
        "text": "Alcanza con eso."
       }
      ]
     },
     "amparo|lucio": {
      "verdad": [
       {
        "who": "lucio",
        "text": "La encendiste tú, y ahora la dejas sola."
       },
       {
        "who": "amparo",
        "text": "Alguien tiene que quedar vivo para contarlo."
       }
      ],
      "calla": [
       {
        "who": "lucio",
        "text": "Lo que encendiste nos está matando a todos. Te conviene no saber cómo."
       },
       {
        "who": "amparo",
        "text": "¿Qué? ¿Qué dijo?"
       }
      ]
     },
     "clara|quiroga": {
      "verdad": [
       {
        "who": "clara",
        "text": "Bastaba con preguntar."
       },
       {
        "who": "quiroga",
        "text": "¿Y si decían que no?"
       },
       {
        "who": "clara",
        "text": "Entonces ya tenía su respuesta."
       }
      ],
      "calla": [
       {
        "who": "clara",
        "text": "Nunca me contestó. Ni una sola vez."
       },
       {
        "who": "quiroga",
        "text": "Le contesté. No le gustó la respuesta."
       }
      ]
     },
     "duarte|quiroga": {
      "verdad": [
       {
        "who": "duarte",
        "text": "Me hizo cerrar una puerta sin decirme qué había adentro."
       },
       {
        "who": "quiroga",
        "text": "Y la cerró bien."
       }
      ],
      "calla": [
       {
        "who": "duarte",
        "text": "Deme la tarjeta, capitán. Por las buenas."
       },
       {
        "who": "quiroga",
        "text": "Venga a buscarla."
       }
      ]
     },
     "greta|quiroga": {
      "verdad": [
       {
        "who": "greta",
        "text": "Le mantuve la nave volando por una mentira."
       },
       {
        "who": "quiroga",
        "text": "La mantuvo volando. Eso no fue mentira."
       }
      ],
      "calla": [
       {
        "who": "greta",
        "text": "La próxima grieta la suelda usted."
       },
       {
        "who": "quiroga",
        "text": "Voy a tener que aprender."
       }
      ]
     },
     "nico|quiroga": {
      "verdad": [
       {
        "who": "nico",
        "text": "Usted me dijo que íbamos a llegar."
       },
       {
        "who": "quiroga",
        "text": "Necesitaba que lo creyeras."
       }
      ],
      "calla": [
       {
        "who": "nico",
        "text": "Yo quería creerle."
       },
       {
        "who": "quiroga",
        "text": "Todavía puedes."
       }
      ]
     },
     "dante|quiroga": {
      "verdad": [
       {
        "who": "dante",
        "text": "No meta a Nico en esto."
       },
       {
        "who": "quiroga",
        "text": "Está en esto desde que subió."
       }
      ],
      "calla": [
       {
        "who": "dante",
        "text": "Si a Nico le pasa algo por esa puerta…",
        "si": [
         "!murio:nico"
        ]
       },
       {
        "who": "quiroga",
        "text": "Por eso está cerrada.",
        "si": [
         "!murio:nico"
        ]
       },
       {
        "who": "dante",
        "text": "Nico murió por esa puerta. Dígame qué hay detrás.",
        "si": [
         "murio:nico"
        ]
       },
       {
        "who": "quiroga",
        "text": "No, Dante.",
        "si": [
         "murio:nico"
        ]
       }
      ]
     },
     "quiroga|robles": {
      "verdad": [
       {
        "who": "robles",
        "text": "Dante murió creyendo que íbamos a una colonia."
       },
       {
        "who": "quiroga",
        "text": "Murió cuidando a los suyos. Eso era cierto."
       }
      ],
      "calla": [
       {
        "who": "robles",
        "text": "Con todo respeto, señor."
       },
       {
        "who": "quiroga",
        "text": "Con todo respeto, teniente."
       }
      ]
     },
     "amparo|quiroga": {
      "verdad": [
       {
        "who": "amparo",
        "text": "Me dejó encenderla sin decirme qué era."
       },
       {
        "who": "quiroga",
        "text": "Si te lo hubiera dicho, no la habrías encendido."
       }
      ],
      "calla": [
       {
        "who": "amparo",
        "text": "Dígame qué encendí. Por favor."
       },
       {
        "who": "quiroga",
        "text": "Algo que no se puede apagar."
       }
      ]
     },
     "quiroga|vera": {
      "verdad": [
       {
        "who": "vera",
        "text": "Me habló de una tierra donde plantar."
       },
       {
        "who": "quiroga",
        "text": "Era lo que más me costaba decir."
       }
      ],
      "calla": [
       {
        "who": "vera",
        "text": "Dejé el árbol por usted. ¿Por qué lo dejé?"
       },
       {
        "who": "quiroga",
        "text": "Ojalá pudiera contestarle."
       }
      ]
     },
     "ibarra|noemi": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Usted cura gente. Ahí abajo va a hacer falta."
       },
       {
        "who": "noemi",
        "text": "Y en todos los otros mundos también."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Apártese, doctora. No quiero hacerlo."
       },
       {
        "who": "noemi",
        "text": "Yo tampoco. Y aquí estamos."
       }
      ]
     },
     "ibarra|robles": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Ya sirvió bastante, teniente. Puede parar."
       },
       {
        "who": "robles",
        "text": "Nadie me lo ordenó."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Obedece a un hombre que no le dice qué obedece."
       },
       {
        "who": "robles",
        "text": "Eso es obedecer."
       }
      ]
     },
     "ibarra|nico": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Dante no querría verte morir aquí."
       },
       {
        "who": "nico",
        "text": "Dante no quiere nada. Dante está muerto."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "No tienes que demostrarle nada a nadie, Nico."
       },
       {
        "who": "nico",
        "text": "Usted tampoco, señor."
       }
      ]
     },
     "dante|ibarra": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Nico no vuelve porque te quedes."
       },
       {
        "who": "dante",
        "text": "Tampoco vuelve porque me vaya."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "En unos días Nico podría estar en tierra firme.",
        "si": [
         "!murio:nico"
        ]
       },
       {
        "who": "dante",
        "text": "Está vivo. Con eso me alcanza.",
        "si": [
         "!murio:nico"
        ]
       },
       {
        "who": "ibarra",
        "text": "Ya perdiste a Nico por esto. ¿Y no quieres saber qué es?",
        "si": [
         "murio:nico"
        ]
       },
       {
        "who": "dante",
        "text": "No. No quiero.",
        "si": [
         "murio:nico"
        ]
       }
      ]
     },
     "clara|ibarra": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Te conté lo que decían esos papeles. Creí que ibas a venir."
       },
       {
        "who": "clara",
        "text": "Los entendí mejor que usted."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Nadie quería la verdad más que tú."
       },
       {
        "who": "clara",
        "text": "La sigo queriendo. Así no."
       }
      ]
     },
     "greta|ibarra": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Abajo voy a necesitar a alguien que entienda de motores."
       },
       {
        "who": "greta",
        "text": "Aquí también."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Ayúdeme a abrirla."
       },
       {
        "who": "greta",
        "text": "Esa puerta está mejor hecha que la nave. Por algo será."
       }
      ]
     },
     "duarte|ibarra": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Usted firmó para cargar bultos, no para morirse con ellos."
       },
       {
        "who": "duarte",
        "text": "Le debo algo a alguien que ya no está."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Usted cerró esa puerta, Duarte. ¿Nunca preguntó qué había?"
       },
       {
        "who": "duarte",
        "text": "Me dijeron que no preguntara."
       },
       {
        "who": "ibarra",
        "text": "Y así estamos."
       }
      ]
     },
     "amparo|ibarra": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "No tienes que cargar con eso."
       },
       {
        "who": "amparo",
        "text": "La encendí yo. ¿Quién va a cargar, si no?"
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Tú también quieres saber qué encendiste."
       },
       {
        "who": "amparo",
        "text": "Me da más miedo saberlo."
       }
      ]
     },
     "ibarra|vera": {
      "verdad": [
       {
        "who": "ibarra",
        "text": "Ahí abajo hay tierra, Vera."
       },
       {
        "who": "vera",
        "text": "Ya lo sé. No me lo diga otra vez."
       }
      ],
      "calla": [
       {
        "who": "ibarra",
        "text": "Vera, esto no es lo suyo."
       },
       {
        "who": "vera",
        "text": "Era de Clara. Ahora es lo mío."
       }
      ]
     },
     "maidana|robles": {
      "verdad": [
       {
        "who": "maidana",
        "text": "Nunca pensé que lo iba a tener enfrente, teniente."
       },
       {
        "who": "robles",
        "text": "Yo sí. Esperaba equivocarme."
       }
      ],
      "calla": [
       {
        "who": "maidana",
        "text": "Nunca pensé que lo iba a tener enfrente, teniente."
       },
       {
        "who": "robles",
        "text": "Yo sí. Esperaba equivocarme."
       }
      ]
     },
     "dante|maidana": {
      "verdad": [
       {
        "who": "dante",
        "text": "Apártese. No es con usted."
       },
       {
        "who": "maidana",
        "text": "Lo que pase por esta puerta es conmigo."
       }
      ],
      "calla": [
       {
        "who": "dante",
        "text": "Apártese. No es con usted."
       },
       {
        "who": "maidana",
        "text": "Hoy es con todos."
       }
      ]
     },
     "nico|noemi": {
      "verdad": [
       {
        "who": "noemi",
        "text": "No me obligues a curarte dos veces."
       },
       {
        "who": "nico",
        "text": "Cúreme una, y déjeme pasar."
       }
      ],
      "calla": [
       {
        "who": "noemi",
        "text": "No me obligues a curarte dos veces."
       },
       {
        "who": "nico",
        "text": "Cúreme una, y déjeme pasar."
       }
      ]
     },
     "amparo|duarte": {
      "verdad": [
       {
        "who": "duarte",
        "text": "Dormimos al lado de esa cosa todo el viaje, usted y yo."
       },
       {
        "who": "amparo",
        "text": "Y ninguno de los dos sabía al lado de qué."
       }
      ],
      "calla": [
       {
        "who": "duarte",
        "text": "Dormimos al lado de esa puerta todo el viaje, usted y yo."
       },
       {
        "who": "amparo",
        "text": "Yo todavía sueño con ella."
       }
      ]
     }
    },
    "gritos": {
     "quiroga": {
      "verdad": "No quiero que caiga nadie más.",
      "calla": "No voy a repetirlo."
     },
     "ibarra": {
      "verdad": "Bajamos todos. Hasta los que no quieren.",
      "calla": "Solo quiero ver qué hay detrás de esa puerta."
     },
     "maidana": {
      "verdad": "No es nada personal.",
      "calla": "Ojalá esto fuera contra ellos."
     },
     "robles": {
      "verdad": "Rendirse no es una vergüenza.",
      "calla": "Última advertencia."
     },
     "noemi": {
      "verdad": "Esto también lo voy a tener que coser yo.",
      "calla": "A mí me enseñaron a deshacer esto, no a hacerlo."
     },
     "greta": {
      "verdad": "Esta nave ya no aguanta ni que le griten.",
      "calla": "Esto no lo arregla ninguna soldadura."
     },
     "nico": {
      "verdad": "Yo no quería que fuera así.",
      "calla": "Alguien me va a tener que explicar todo esto."
     },
     "dante": {
      "verdad": "No me hagan elegir otra vez.",
      "calla": "Solo quiero que termine."
     },
     "amparo": {
      "verdad": "Cuidado. Esto explota.",
      "calla": "Cuidado. Esto explota."
     },
     "clara": {
      "verdad": "Ayer comíamos en la misma mesa.",
      "calla": "Nadie contesta nada, y ahora esto."
     },
     "duarte": {
      "verdad": "Toda la vida cargando bultos. Esto pesa más.",
      "calla": "Yo solo vine a llevar la carga."
     },
     "lucio": {
      "verdad": "No gaste fuerzas. Ya hice la cuenta.",
      "calla": "Todos tienen un precio. Lo anoté el primer día."
     },
     "vera": {
      "verdad": "Yo planto cosas. No sé qué hago aquí.",
      "calla": "Yo planto cosas. No sé qué hago aquí."
     }
    }
   },
   "despensa": {
    "cajas": 2
   },
   "voces": [
    "vera"
   ],
   "suplente": {
    "de": "clara",
    "quien": "vera",
    "entra": true
   }
  }
 ]
};
