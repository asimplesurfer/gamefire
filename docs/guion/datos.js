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
   "cargo": "Segundo de a bordo",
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
   "titulo": "La sala de popa",
   "lugar": "Popa de la Buena Fe",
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
      "text": "Una nave de carga cruza el vacío, sola, lejos de cualquier puerto. Adentro, seis personas de guardia. Casi todos los demás duermen en el hielo hasta que les toque el relevo."
     },
     {
      "who": "quiroga",
      "text": "Bitácora del capitán. Faltan once semanas para la colonia. La bodega, sellada. La carga, intacta. Informe de los puestos."
     },
     {
      "who": "ibarra",
      "text": "Segundo de a bordo. Rumbo firme, sin novedad a proa. A popa, lo de siempre."
     },
     {
      "who": "greta",
      "text": "Ingeniería. El casco cruje, pero cruje entero."
     },
     {
      "who": "noemi",
      "cara": "alegre",
      "text": "Enfermería vacía, que es como me gusta. Y los que duermen, duermen. Los tengo anotados en el cuaderno, uno por uno."
     },
     {
      "who": "maidana",
      "text": "Artillería lista. Y aburrida. Que dure, capitán."
     },
     {
      "who": "nico",
      "text": "Grumete. Limpié la sala de relevo. Mi hermano sigue dormido. Nunca lo vi tan callado."
     },
     {
      "who": "quiroga",
      "text": "Anotado. Segundo: ¿qué es «lo de siempre»?"
     },
     {
      "who": "ibarra",
      "text": "El enjambre, capitán. Nos sigue desde hace semanas. Cuatro veces tocó el casco, y las cuatro se soltó."
     },
     {
      "who": "nico",
      "text": "¿Y qué quiere de nosotros?"
     },
     {
      "who": "maidana",
      "text": "Comer, grumete. Un enjambre no quiere otra cosa."
     },
     {
      "who": "quiroga",
      "text": "Mientras siga afuera, no es asunto nuestro. Nuestro asunto es la bodega: suministros para una colonia. Se entregan cerrados y se entregan a tiempo. Esa es la orden."
     },
     {
      "text": "Ibarra levanta la vista del tablero. Está por preguntar algo."
     },
     {
      "sound": "alarma",
      "text": "No llega. Un golpe sacude la nave de punta a punta y se enciende la alarma."
     },
     {
      "who": "ibarra",
      "text": "Cinco."
     },
     {
      "who": "greta",
      "text": "Este no se suelta. Está abriendo el casco en la sala de popa. Tengo cuatro agujeros y la presión baja."
     },
     {
      "who": "noemi",
      "text": "De popa a la sala de relevo hay un pasillo, capitán. Y ahí duerme gente."
     },
     {
      "who": "quiroga",
      "text": "Nos están abordando. Cascos, y todos a popa. Greta sella las aberturas y el resto le cubre la espalda. De esa sala no pasan."
     },
     {
      "who": "maidana",
      "text": "Dos abordajes llevo encima. Con este, tres."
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
      "text": "Nico descuelga la espada que adorna la pared del puente. Nadie le dice que la deje."
     },
     {
      "fx": "mapa",
      "text": "La sala de popa. El aire silba hacia afuera por cuatro aberturas, y por las mismas aberturas entran ellos."
     },
     {
      "who": "greta",
      "text": "Puedo soldarlas, una por una. La del fondo lleva más. Necesito tiempo, y que nadie me muerda."
     },
     {
      "who": "maidana",
      "text": "Detrás de mí, entonces."
     },
     {
      "who": "quiroga",
      "text": "Que nadie se separe. A sus puestos."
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
      "text": "Segundos. Los anclajes del piso sujetan las botas magnéticas. Fuera de ellos, la racha arrastra a cualquiera hacia el casco."
     },
     {
      "who": "quiroga",
      "text": "Todos a los anclajes, ahora. Que nadie quede suelto: a quien la racha arrastre hasta una abertura, lo saca de la nave."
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
      "text": "Capitán, suena la alarma de presión. La sala está por ceder."
     },
     {
      "who": "quiroga",
      "text": "Entonces quedan segundos. Cuando ceda, todo el aire saldrá de golpe por las aberturas."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "¿Qué hacemos?"
     },
     {
      "who": "quiroga",
      "text": "Todos a los anclajes del piso, ahora: sujetan las botas magnéticas. Fuera de ellos, la racha arrastra hacia el casco, y a quien acerque a una abertura lo saca de la nave."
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
      "text": "Segundos. Los anclajes del piso sujetan las botas magnéticas. Fuera de ellos, la racha arrastra a cualquiera hacia el casco."
     },
     {
      "who": [
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "Todos a los anclajes, ahora. Que nadie quede suelto: a quien la racha arrastre hasta una abertura, lo saca de la nave."
     }
    ],
    "rachaSolo": [
     {
      "who": [
       "quiroga",
       "greta",
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "La alarma de presión. La sala está por ceder, y cuando ceda todo el aire saldrá de golpe por las aberturas."
     },
     {
      "who": [
       "quiroga",
       "greta",
       "ibarra",
       "maidana",
       "noemi",
       "nico"
      ],
      "text": "A los anclajes del piso: sujetan las botas magnéticas. Fuera de ellos, la racha arrastra hacia el casco, y a quien acerque a una abertura lo saca de la nave."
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
      "lugar": "Pasillo de popa"
     },
     {
      "text": "Pasillo de popa, minutos después."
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
      "text": "Movimiento en los conductos. Los que escaparon no se quedaron en popa: van hacia la sala de relevo."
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
      "text": "Movimiento en los conductos. Lo que dejamos en popa no se quedó en popa: va hacia la sala de relevo."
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
      "text": "No la conozco, y en la lista de a bordo no está. Alguien la borró. El único que podía explicarlo murió en popa."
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
      "text": "Ibarra, segundo de a bordo. El capitán cayó. Hay enjambre a bordo, teniente."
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
      "text": "Capitán, repasé el registro de alarmas. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de popa, nueve."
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
      "text": "Capitán, alguien tenía que llevar la cuenta de las alarmas, y la llevé yo. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de popa, nueve."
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
      "text": "Bitácora. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de popa, nueve. Cada vez son más seguidas."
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
      "text": "Repasé la bitácora del capitán. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de popa, van nueve. Y cada vez más seguidas."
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
      "text": "Y yo terminé las cuentas que le prometí, Ibarra. A este ritmo, el casco aguanta cuatro semanas. El viaje dura once."
     },
     {
      "who": "greta",
      "si": [
       "sin:ibarra"
      ],
      "text": "Terminé las cuentas. A este ritmo, el casco aguanta cuatro semanas. El viaje dura once."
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
      "text": "Y el señuelo. Lo rocío sobre alguien y todo lo que muerde va detrás. Ese también: con el olor en la cola, afloja el paso para buscarlo."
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
      "text": "Con la mía. Con la suya ya perdimos la sala de popa."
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
      "text": "Con la mía. Con la suya ya perdimos la sala de popa y a demasiada gente."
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
      "text": "Un golpe de verdad se lo puede dar él solo. Con el señuelo encima, va a correr hacia esa persona en línea recta. Si en el medio hay una columna, peor para él."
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
      "text": "Popa sellada y la sala de relevo en pie. La nave está entera. Por ahora."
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
      "text": "Popa sellada y la sala de relevo en pie. La nave está entera."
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
      "text": "Perdimos popa. Y el mamparo de babor quedó trabado: no cierra. Lo que hay del otro lado va a seguir entrando."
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
      "text": "Perdimos popa y perdimos la sala de relevo. Hay dos mamparos trabados, uno a cada banda. Esta cubierta ya no se cierra del todo."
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
      "text": "Pasillo de servicio de babor. Cerrado con la llave del capitán desde el día de la salida."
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
      "text": "También probé la de la bodega. Con la tarjeta no alcanza: pide además una llave, y no sé quién la tiene."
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
      "text": "Era su segundo."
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
       "text": "Su hermano se enroló para cuidarlo. Por lo que vi en popa, va a terminar siendo al revés."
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
       "flag:solo"
      ],
      "text": "No queda nadie a quien atarse. Ato el cable a la esclusa. Tendrá que alcanzar."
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
      "text": "Y el otro era popa. La que cedimos. Hay algo moviéndose adentro."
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
      "text": "En la zanja hay de dónde sujetarse. Todo lo demás es chapa lisa."
     },
     {
      "who": "vera",
      "si": [
       "!murio:clara"
      ],
      "text": "Yo cuido la esclusa. Cuando los tenga encima, la cierro. No me hagan cerrarla con alguien afuera."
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
       "!cayeron"
      ],
      "text": "La esclusa se cierra con todos adentro. Un momento después, algo empieza a golpear del otro lado. Después, muchos."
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
       "elige_grupo"
      ],
      "text": "Bajan {bajan}. Más gente es más calor, y ahí abajo el calor los despierta. El resto cuida los pasillos."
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
      "text": "Mejor no acercarse de más. El cuerpo calienta, y un láser calienta más. Un rato al lado no es nada. Dos ratos seguidos ya es otra cosa."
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
      "who": [
       "greta",
       "lucio",
       "robles",
       "noemi",
       "maidana",
       "clara",
       "dante",
       "nico",
       "vera",
       "duarte",
       "amparo",
       "ibarra",
       "quiroga"
      ],
      "text": "Ese motor va a calentar todo el depósito. En cuanto arranque empiezan a despertar. Y si queda uno solo, sube detrás de nosotros por el hueco."
     },
     {
      "who": "amparo",
      "si": [
       "con:duarte"
      ],
      "text": "Son muchos. ¿Son muchos? Son muchos. Y nosotros también, que es el problema."
     },
     {
      "who": [
       "maidana",
       "dante",
       "robles",
       "nico",
       "lucio",
       "greta",
       "noemi"
      ],
      "text": "Se puede limpiar de a uno y encenderlo al final. O encenderlo ya, y que vengan todos juntos."
     }
    ],
    "montacargas": [
     {
      "text": "El motor tose, se para y arranca. El calor sale por la rejilla y cruza todo el depósito."
     },
     {
      "who": [
       "duarte",
       "greta",
       "robles",
       "lucio",
       "maidana",
       "noemi",
       "clara",
       "amparo",
       "nico",
       "dante",
       "vera",
       "ibarra",
       "quiroga"
      ],
      "text": "Funciona. Cuando aquí no quede ninguno, subimos todos."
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
      "text": "Si baja el segundo en persona, la cosa está fea."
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
      "text": "Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán pelea adelante. No necesito saber más."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Peleamos. Arriba discuten."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Los demás seguimos."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Abordaje. El capitán cayó en su puesto. El mando quedó en discusión."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor."
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?"
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo."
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
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo."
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
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió, y por eso estoy despierto."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:capitan",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:contra",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:duda",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:sola",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y el capitán murió."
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
      "text": "La puerta de la bodega pide dos cosas: la tarjeta del capitán y mi llave. Es la única. Duermo con ella puesta."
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
      "text": "No está en la lista. Yo tampoco. No se preocupe."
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
      "text": "Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán pelea adelante. No necesito saber más."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Peleamos. Arriba discuten."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Los demás seguimos."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Abordaje. El capitán cayó en su puesto. El mando quedó en discusión."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor."
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?"
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo."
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
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo."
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
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió, y por eso estoy despierto."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:capitan",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:contra",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:duda",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:sola",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y el capitán murió."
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
      "text": "Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio."
     },
     {
      "who": "noemi",
      "si": [
       "por:noemi",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué."
     },
     {
      "who": "greta",
      "si": [
       "por:greta",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino."
     },
     {
      "who": "maidana",
      "si": [
       "por:maidana",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas."
     },
     {
      "who": "nico",
      "si": [
       "por:nico",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique."
     },
     {
      "who": "clara",
      "si": [
       "por:clara",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán pelea adelante. No necesito saber más."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Peleamos. Arriba discuten."
     },
     {
      "who": "dante",
      "si": [
       "por:dante",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió. Los demás seguimos."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí."
     },
     {
      "who": "robles",
      "si": [
       "por:robles",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Abordaje. El capitán cayó en su puesto. El mando quedó en discusión."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión."
     },
     {
      "who": "vera",
      "si": [
       "por:vera",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él."
     },
     {
      "who": "ibarra",
      "si": [
       "por:ibarra",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor."
     },
     {
      "who": "quiroga",
      "si": [
       "por:quiroga",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega."
     },
     {
      "who": "duarte",
      "si": [
       "por:duarte",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:contra",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "cuna:amparo"
      ],
      "text": "Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?"
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:capitan",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo."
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
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo."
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
      "text": "Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:duda",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan."
     },
     {
      "who": "amparo",
      "si": [
       "por:amparo",
       "cuenta:sola",
       "!otra_vez",
       "!cuna:amparo"
      ],
      "text": "Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:capitan",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:contra",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:duda",
       "!otra_vez"
      ],
      "text": "Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera."
     },
     {
      "who": "lucio",
      "si": [
       "por:lucio",
       "cuenta:sola",
       "!otra_vez"
      ],
      "text": "Nos abordaron. El capitán murió, y por eso estoy despierto."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:capitan",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:contra",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:duda",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa."
     },
     {
      "who": "@por",
      "si": [
       "cuenta:sola",
       "otra_vez"
      ],
      "text": "Se lo cuento igual que al otro: nos abordaron, y el capitán murió."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:capitan"
      ],
      "text": "Es lo que esperaba oír de él. Mientras esté al mando, me pongo a sus órdenes. Es lo que haría él conmigo."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:contra"
      ],
      "text": "Un capitán puede callar. No puede perder a su gente y seguir callando. Tomo nota."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:duda"
      ],
      "text": "Me cuenta lo que vio, y no lo que opina. Se lo agradezco. Voy a hacer lo mismo hasta hablar con él."
     },
     {
      "who": "lucio",
      "si": [
       "cuenta:sola"
      ],
      "text": "Entonces hay alguien sentado en su lugar. Ya hablaremos de eso arriba."
     },
     {
      "who": "lucio",
      "si": [
       "con_capitan"
      ],
      "text": "Traigo un sobre con órdenes sobre la carga. Está sellado. Mientras el capitán viva, no lo abro. Ni me lo pidan."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan"
      ],
      "text": "Traigo un sobre sellado, con órdenes sobre la carga. Ahora me toca abrirlo. Lo voy a abrir arriba, delante de todos. No aquí."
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
      "text": "¿Quién te dio una espada?"
     },
     {
      "who": "nico",
      "si": [
       "por:nico"
      ],
      "text": "Nadie. La agarré."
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
      "text": "Capitán. Me alegra no tener que hacer mi trabajo."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "con:lucio"
      ],
      "text": "Un reemplazo. Trajo un reemplazo y no se lo dijo a su segundo."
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
      "text": "Una pregunta. ¿Quién abrió la bodega?"
     },
     {
      "who": [
       "quiroga",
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
       "con:duarte"
      ],
      "text": "Nadie. Hace falta la llave, y la tiene usted."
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
      "who": "duarte",
      "si": [
       "puerta_rota"
      ],
      "text": "Por eso pregunto. Al subir pasé por la antesala. La puerta de afuera está partida al medio, y eso lo hizo aquel bicho grande. Pero el sello de la de adentro está cortado. Con herramienta, y con paciencia."
     },
     {
      "who": "duarte",
      "si": [
       "!sala:tunel",
       "!puerta_rota"
      ],
      "text": "Por eso pregunto. Al subir pasé por la antesala. Los golpes de ese bicho grande los vi, y son golpes. Pero el sello de la cerradura está cortado. Con herramienta, y con paciencia."
     },
     {
      "who": "duarte",
      "si": [
       "sala:tunel"
      ],
      "text": "Por eso pregunto. Lo que quedó de la puerta se ve por el vidrio del pasillo. Los golpes de ese bicho grande son golpes. Pero el sello de la cerradura está cortado. Con herramienta, y con paciencia."
     },
     {
      "si": [
       "con:duarte",
       "con:quiroga",
       "con:ibarra"
      ],
      "text": "El capitán mira a Ibarra. Ibarra mira al capitán. Es la primera vez en semanas que se miran sin saber."
     },
     {
      "si": [
       "con:duarte",
       "con:quiroga",
       "sin:ibarra"
      ],
      "text": "El capitán deja el vaso en la mesa. No contesta, y esta vez no parece que lo esté callando."
     },
     {
      "si": [
       "con:duarte",
       "sin:quiroga"
      ],
      "text": "Se miran unos a otros. Alguien en esta mesa, o alguien que ya no está."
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
   "id": "peso",
   "numero": 8,
   "titulo": "Peso muerto",
   "lugar": "Nave",
   "tripulacion": [
    "quiroga",
    "ibarra",
    "maidana",
    "nico",
    "greta",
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
      "text": "Comedor. Es de mañana, o lo que esta nave llama mañana."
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
      "text": "La despensa: {despensa}. Siéntense. Hoy se come en la mesa."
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
      "text": "No queda nada en la despensa. Hay agua caliente. Siéntense igual."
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
      "text": "Bitácora. Puse un plato. Prometí contestar unas preguntas en esta mesa, y ya no queda nadie que las haga."
     },
     {
      "who": "ibarra",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Trece sillas. Hoy pongo el rumbo a ese planeta. No hace falta votarlo."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Me despertaron para reemplazar a un capitán. No me dijeron que también a la tripulación."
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
      "text": "Bitácora. Me siento siempre en la misma silla. No sé por qué, si están todas libres."
     },
     {
      "who": "duarte",
      "si": [
       "!solo"
      ],
      "text": "Buenos días. Supongo que nadie se acordó durante la noche de haber cortado mi sello."
     },
     {
      "si": [
       "con:duarte",
       "!solo"
      ],
      "text": "Nadie levanta la vista del plato."
     },
     {
      "si": [
       "preso:ibarra",
       "con:quiroga"
      ],
      "text": "La silla de Ibarra está vacía. Ibarra está dos cubiertas más abajo, y todos miran la silla."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "dicho:planeta=despues"
      ],
      "text": "Dio su palabra, capitán. «En la mesa, con todos sentados». Estamos sentados."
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
      "text": "Dio su palabra, capitán. «En la mesa, con todos sentados». Falta uno, pero estamos sentados."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dicho:planeta=despues"
      ],
      "text": "La di."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "dicho:planeta=mision"
      ],
      "text": "Dijo que hay gente que está viva porque vamos hacia ese punto. ¿Quiénes, capitán? Un nombre. Uno solo."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!preso:ibarra",
       "!dicho:planeta=mision",
       "!dicho:planeta=despues"
      ],
      "text": "Ese planeta sigue ahí, capitán. Ya no hay una grieta ni una guardia de por medio. Hablemos."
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
      "text": "No le pregunté por el rumbo. Le pregunté por qué."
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
      "text": "Lo que preguntaba Ibarra lo preguntamos todos, capitán. ¿Por qué no podemos ir a ese planeta?"
     },
     {
      "si": [
       "contra"
      ],
      "text": "El capitán apoya las dos manos en la mesa. Todos dejan de comer. Va a contestar."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Hoy fijo el rumbo a ese planeta. Si alguien tiene algo que decir, que sea ahora."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Antes, el sobre. Dije que lo abría en esta mesa."
     },
     {
      "si": [
       "!con_capitan",
       "con:lucio",
       "!solo"
      ],
      "text": "Lucio pone el sobre al lado del plato. Lo miran todos. Él también."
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
      "text": "Alguien tiene que fijar un rumbo. ¿Quién sabe hacerlo?"
     },
     {
      "fx": "sacudon",
      "text": "La nave se frena de golpe. Los platos siguen de largo."
     },
     {
      "text": "Después, un ruido que viene de popa. Metal que se dobla despacio."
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
      "text": "¿Chocamos?"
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
      "text": "No hay nada con qué chocar."
     },
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "duarte",
       "robles",
       "maidana",
       "noemi",
       "dante",
       "amparo",
       "vera",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "El motor está al máximo y perdemos velocidad. Algo nos tiene agarrados."
     },
     {
      "text": "La cámara de popa no muestra el espacio. Muestra dientes."
     },
     {
      "who": [
       "clara",
       "dante",
       "robles",
       "noemi",
       "maidana",
       "nico",
       "vera",
       "amparo",
       "duarte",
       "greta",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Es uno de los grandes. De los que se veían desde el casco. Tiene la popa entera en la boca."
     },
     {
      "who": [
       "robles",
       "maidana",
       "clara",
       "dante",
       "noemi",
       "vera",
       "ibarra",
       "greta",
       "nico",
       "lucio",
       "duarte",
       "amparo",
       "quiroga"
      ],
      "text": "Y los demás vienen detrás. A esta velocidad nos alcanzan hoy."
     },
     {
      "who": [
       "greta",
       "nico",
       "clara",
       "robles",
       "maidana",
       "noemi",
       "dante",
       "amparo",
       "vera",
       "lucio",
       "ibarra",
       "quiroga",
       "duarte"
      ],
      "text": "Al motor no se le puede pedir más. Hay que pesar menos."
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
      "text": "Esta nave se armó por partes. Cada sala cuelga del pasillo con su propio acople. Se pueden soltar. Con cuatro de las seis, alcanza."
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
      "text": "Cada una tiene dos palancas: una en el pasillo, al lado de la puerta, y otra adentro, al fondo. Hay que bajar las dos. Quien baje la de adentro tiene dos turnos para salir, o se va con la sala."
     },
     {
      "who": [
       "greta",
       "nico",
       "duarte",
       "clara",
       "robles",
       "maidana",
       "noemi",
       "dante",
       "amparo",
       "vera",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Una por vez. Con dos sueltas a la vez, el pasillo se quiebra. Y la que muerda él no cuenta: la tiene agarrada, y sigue pesando."
     },
     {
      "who": "noemi",
      "si": [
       "!solo"
      ],
      "text": "Una de las seis es la enfermería."
     },
     {
      "who": "vera",
      "si": [
       "!solo"
      ],
      "text": "Otra es la despensa."
     },
     {
      "who": [
       "clara",
       "nico",
       "dante",
       "amparo",
       "maidana"
      ],
      "si": [
       "!solo"
      ],
      "text": "Y el dormitorio. Lo que tenemos está ahí."
     },
     {
      "who": [
       "maidana",
       "dante",
       "robles",
       "greta",
       "nico",
       "noemi",
       "duarte"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "Y esta mesa."
     },
     {
      "who": "quiroga",
      "si": [
       "preso:ibarra"
      ],
      "text": "Que alguien abra el calabozo. Hoy hacen falta todos."
     },
     {
      "who": "ibarra",
      "si": [
       "preso:ibarra",
       "con:quiroga"
      ],
      "text": "Cada vez que la nave se rompe me dejan salir, capitán. Voy a empezar a desearlo."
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
       "!solo"
      ],
      "text": "Lo que puedan sacar en brazos, lo sacan. Lo demás son cosas."
     },
     {
      "fx": "mapa",
      "text": "El pasillo central. Hacia popa, las luces se apagan una por una."
     },
     {
      "who": [
       "dante",
       "maidana",
       "nico",
       "robles",
       "clara",
       "noemi",
       "greta",
       "duarte",
       "amparo",
       "vera",
       "ibarra",
       "lucio",
       "quiroga"
      ],
      "text": "Está entrando enjambre por la popa. Salen de la boca."
     },
     {
      "who": [
       "greta",
       "noemi",
       "robles",
       "duarte",
       "clara",
       "maidana",
       "vera",
       "nico",
       "amparo",
       "dante",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Cada vez que muerde, avanza. Cuando el suelo se oscurezca, hay que salir de ahí."
     }
    ],
    "helados": [
     {
      "text": "Algo se arrastra en la cubierta de carga. Deja un rastro de agua."
     },
     {
      "who": [
       "dante",
       "nico",
       "vera",
       "maidana",
       "clara",
       "noemi",
       "robles",
       "amparo",
       "greta",
       "duarte",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Son los de abajo. Los que dejamos en el hielo. Se están descongelando."
     },
     {
      "who": [
       "greta",
       "duarte",
       "robles",
       "maidana",
       "noemi",
       "clara",
       "nico",
       "dante",
       "vera",
       "amparo",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Suben por la cubierta de carga. Si esa sala se va, no sube ninguno más."
     }
    ],
    "primera": [
     {
      "text": "La sala se suelta con un crujido largo. Por la ventanilla de la puerta se la ve alejarse, entera, con las luces encendidas."
     },
     {
      "who": "greta",
      "text": "Una. Faltan tres… Un momento. Hice la cuenta con todo lo que llevamos. La bodega pesa más que las seis salas juntas."
     },
     {
      "who": "duarte",
      "si": [
       "sin:greta"
      ],
      "text": "Una. Faltan tres. Y hay algo que nadie está diciendo. Esa bodega la cargué yo. Pesa más que las seis salas juntas."
     },
     {
      "who": [
       "nico",
       "robles",
       "clara",
       "noemi",
       "maidana",
       "dante",
       "amparo",
       "vera",
       "lucio",
       "ibarra"
      ],
      "si": [
       "sin:greta",
       "sin:duarte",
       "!solo"
      ],
      "text": "Una. Faltan tres. Pero miren el tablero: la bodega pesa más que las seis salas juntas."
     },
     {
      "who": [
       "duarte",
       "nico",
       "robles",
       "noemi",
       "clara",
       "maidana",
       "dante",
       "vera",
       "amparo",
       "ibarra"
      ],
      "si": [
       "!solo"
      ],
      "otro": true,
      "text": "También tiene acople. Se maneja desde el puente. Si se suelta la bodega, no hace falta soltar nada más."
     },
     {
      "who": "@contra",
      "si": [
       "contra"
      ],
      "text": "Entonces ya está. Suéltela, capitán."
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
      "text": "La dimos por perdida hace días. Está llena de ellos. ¿Qué estamos cuidando?"
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!bodega_perdida",
       "dicho:carga=confiesa"
      ],
      "text": "Un solo bulto, dijo. Que no se puede apagar. No dijo que tampoco se puede soltar."
     },
     {
      "who": "@contra",
      "si": [
       "contra",
       "!bodega_perdida",
       "dicho:carga=niega"
      ],
      "text": "Suministros, dijo. ¿Vamos a tirar la enfermería para salvar unos suministros?"
     },
     {
      "si": [
       "contra"
      ],
      "text": "Nadie más habla. Se oye el metal, que sigue cediendo."
     },
     {
      "elige": "bodega",
      "si": [
       "contra"
      ],
      "titulo": "¿Qué contesta el capitán?",
      "nota": "La bodega no se suelta. Lo que se elige es cómo decirlo.",
      "opciones": [
       {
        "v": "orden",
        "name": "Es una orden",
        "text": "La bodega no se suelta, y no se discute."
       },
       {
        "v": "mentira",
        "name": "La nave se parte",
        "text": "Decir que la bodega sostiene toda la estructura. No es cierto, y quien entienda de naves lo va a notar."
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
      "text": "La bodega no se suelta. Es una orden. Quien toque ese acople responde ante mí."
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
      "text": "Ya lo oyeron. A las palancas."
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
      "text": "Cuatro salas a cambio de una puerta cerrada. Quería oírlo en voz alta."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:bodega=mentira"
      ],
      "text": "No se puede. Todo el casco cuelga de la bodega. Si se suelta, la nave se parte al medio."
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
      "text": "Entonces, las salas. Vamos."
     },
     {
      "who": "greta",
      "si": [
       "contra",
       "dec:bodega=mentira"
      ],
      "text": "Yo soldé ese casco, capitán. De ahí no cuelga nada."
     },
     {
      "who": "duarte",
      "si": [
       "contra",
       "dec:bodega=mentira",
       "sin:greta"
      ],
      "text": "Esa bodega entró con una grúa y se puede sacar con una grúa, capitán. No sostiene nada."
     },
     {
      "who": "quiroga",
      "si": [
       "contra",
       "dec:bodega=admite"
      ],
      "text": "No. Hay un motivo, y no puedo decirlo. Sé cómo suena. Suelten las salas, y después piensen de mí lo que quieran."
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
      "text": "Por lo menos no nos miente."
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
      "text": "No hacía falta dar explicaciones, capitán."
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
      "text": "Bitácora. Una. Faltan tres. La bodega pesa más que las seis juntas, y tiene su palanca en el puente. No la voy a tocar. Que conste que lo pensé."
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
      "text": "Se suelta la bodega, entonces. Aquí ya no queda nadie que lo prohíba."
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
       "con:lucio"
      ],
      "text": "Lucio rompe el sobre. Lee la hoja. La lee otra vez. La dobla en cuatro y se la guarda."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "La bodega no se suelta."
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
      "text": "¿Qué dice ese papel?"
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Que la bodega no se suelta."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Una. Faltan tres. La bodega pesa más que las seis juntas. No se suelta. Ojalá no hubiera abierto el sobre."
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
      "text": "Suéltenla. Ahora."
     },
     {
      "si": [
       "!con_capitan",
       "sin:lucio",
       "!solo"
      ],
      "text": "Alguien baja la palanca de la bodega en el puente. No pasa nada. La baja otra vez."
     },
     {
      "who": [
       "greta",
       "nico",
       "duarte",
       "clara",
       "robles",
       "noemi",
       "maidana",
       "dante",
       "amparo",
       "vera",
       "ibarra"
      ],
      "si": [
       "!con_capitan",
       "sin:lucio",
       "!solo"
      ],
      "text": "No está roto. Está desconectado. Y el polvo que tiene encima es de antes de salir de puerto."
     },
     {
      "who": [
       "ibarra",
       "noemi",
       "duarte",
       "clara",
       "robles",
       "maidana",
       "dante",
       "nico",
       "amparo",
       "vera",
       "greta"
      ],
      "si": [
       "!con_capitan",
       "sin:lucio",
       "!solo"
      ],
      "otro": true,
      "text": "Alguien sabía que un día íbamos a querer soltarla. Las salas, entonces."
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
      "text": "Bitácora. Una. Faltan tres. La bodega pesa más que las seis juntas. Bajé su palanca y no pasó nada: la desconectaron antes de salir de puerto."
     }
    ],
    "mordida": [
     {
      "text": "{mordida}: las paredes se doblan hacia adentro, y la sala desaparece."
     },
     {
      "who": [
       "greta",
       "duarte",
       "nico",
       "robles",
       "clara",
       "maidana",
       "noemi",
       "dante",
       "amparo",
       "vera",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Esa no cuenta. La tiene entre los dientes, y sigue colgando de nosotros."
     },
     {
      "who": [
       "robles",
       "noemi",
       "maidana",
       "clara",
       "duarte",
       "dante",
       "greta",
       "nico",
       "vera",
       "amparo",
       "lucio",
       "ibarra",
       "quiroga"
      ],
      "text": "Podemos perder una más. Con la tercera ya no quedan cuatro para soltar."
     }
    ],
    "sello": [
     {
      "text": "Entre las mantas cae una sierra de hilo, de las que se enrollan y entran en un puño. En los dientes quedó plomo. Es el plomo del sello de la bodega."
     },
     {
      "si": [
       "halla:sello"
      ],
      "text": "{sello} la tapa con la mano. Tarde."
     },
     {
      "who": "@halla",
      "si": [
       "!halla:sello",
       "como:muerto",
       "!solo"
      ],
      "text": "Estaba en la litera de {sello}. Nadie había tocado sus cosas."
     },
     {
      "who": "@halla",
      "si": [
       "!halla:sello",
       "!como:muerto",
       "con:quiroga",
       "!halla:quiroga"
      ],
      "text": "Capitán, por el canal privado. Encontré con qué cortaron el sello. Estaba entre las cosas de {sello}."
     },
     {
      "who": "@halla",
      "si": [
       "!halla:sello",
       "como:muerto",
       "con:quiroga",
       "!halla:quiroga"
      ],
      "text": "Es con lo que cortaron el sello, capitán. Se lo digo solo a usted."
     },
     {
      "si": [
       "halla:quiroga",
       "!solo"
      ],
      "text": "El capitán reconoce la litera. Es la de {sello}."
     },
     {
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Encontré la sierra con que cortaron el sello. Era de {sello}. Ya no tengo nada que reprocharle."
     },
     {
      "elige": "sello",
      "si": [
       "con:quiroga",
       "!solo"
      ],
      "titulo": "¿Qué hace el capitán con lo que sabe?",
      "nota": "La sierra era de {sello}.",
      "opciones": [
       {
        "v": "expone",
        "name": "Decirlo delante de todos",
        "text": "Que la tripulación sepa quién cortó el sello. Quien lo hizo no se lo va a perdonar, y a varios no les va a gustar."
       },
       {
        "v": "calla",
        "name": "Guardársela",
        "text": "No decir nada. Quien lo hizo va a saber que el capitán lo sabe, y que calló.",
        "si": [
         "!como:muerto"
        ],
        "marca": true
       },
       {
        "v": "calla",
        "name": "Guardársela",
        "text": "No decir nada. Ya no puede defenderse.",
        "si": [
         "como:muerto"
        ],
        "marca": true
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "dec:sello=expone",
       "!como:muerto"
      ],
      "text": "A todos. El sello de la bodega lo cortó {sello}. Prefiero que lo sepan por mí."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:sello=expone",
       "como:muerto"
      ],
      "text": "A todos. El sello de la bodega lo cortó {sello}. Ya no hay a quién preguntarle. Dejen de mirarse unos a otros."
     },
     {
      "who": "noemi",
      "si": [
       "dec:sello=expone",
       "sello:noemi"
      ],
      "text": "Sí. Quería saber por qué estoy cosiendo gente. Es una pregunta médica, capitán."
     },
     {
      "who": "greta",
      "si": [
       "dec:sello=expone",
       "sello:greta"
      ],
      "text": "El sello, sí. La puerta no pude. Está mejor hecha que el resto de la nave."
     },
     {
      "who": "maidana",
      "si": [
       "dec:sello=expone",
       "sello:maidana"
      ],
      "text": "Fui yo, señor. Es lo único que le oculté en todos estos años. No volví a dormir bien."
     },
     {
      "who": "nico",
      "si": [
       "dec:sello=expone",
       "sello:nico"
      ],
      "text": "Fui yo. Esperé semanas a que alguien preguntara. A mí no me preguntó nadie."
     },
     {
      "who": "dante",
      "si": [
       "dec:sello=expone",
       "sello:dante"
      ],
      "text": "Fui yo. Me despertaron para cuidar esa puerta. Quise saber qué cuidaba."
     },
     {
      "who": "robles",
      "si": [
       "dec:sello=expone",
       "sello:robles"
      ],
      "text": "Fui yo. Acepto lo que corresponda, señor. Y volvería a hacerlo."
     },
     {
      "who": "clara",
      "si": [
       "dec:sello=expone",
       "sello:clara"
      ],
      "text": "Fui yo. La radio no contesta y usted tampoco. Fui a preguntarle a la puerta."
     },
     {
      "who": "vera",
      "si": [
       "dec:sello=expone",
       "sello:vera"
      ],
      "text": "Fui yo. Perdí una sala entera por esa bodega. Quería verle la cara."
     },
     {
      "who": "amparo",
      "si": [
       "dec:sello=expone",
       "sello:amparo"
      ],
      "text": "Fui yo. Encendí algo ahí adentro y nadie me dice qué. ¿Usted podría dormir? Yo no podía dormir."
     },
     {
      "who": [
       "noemi",
       "clara",
       "vera",
       "amparo",
       "nico"
      ],
      "si": [
       "dec:sello=expone",
       "como:muerto"
      ],
      "text": "No hacía falta, capitán. No puede defenderse."
     },
     {
      "who": "duarte",
      "si": [
       "dec:sello=expone"
      ],
      "text": "Gracias, capitán. Solo quería dejar de dormir con un ojo abierto."
     },
     {
      "si": [
       "dec:sello=calla",
       "!como:muerto"
      ],
      "text": "El capitán enrolla la sierra, se la guarda y no dice nada. {sello} lo ve hacerlo."
     },
     {
      "si": [
       "dec:sello=calla",
       "como:muerto"
      ],
      "text": "El capitán enrolla la sierra, se la guarda y no dice nada."
     },
     {
      "who": "duarte",
      "si": [
       "dec:sello=calla",
       "!sello:duarte"
      ],
      "text": "Usted ya sabe quién fue, capitán. Se le nota en lo rápido que dejó de buscar."
     },
     {
      "si": [
       "cambio:sello"
      ],
      "text": "{cambio}"
     },
     {
      "who": "@halla",
      "si": [
       "!con_capitan",
       "!halla:sello",
       "!como:muerto",
       "!solo"
      ],
      "text": "Estaba entre las cosas de {sello}. Con esto cortaron el sello."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Todos nos hicimos la misma pregunta. {sello} fue a buscar la respuesta con una sierra."
     },
     {
      "who": "duarte",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Entonces ya sé quién fue. Y la puerta sigue cerrada."
     },
     {
      "who": [
       "ibarra",
       "lucio",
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
       "solo",
       "!como:muerto"
      ],
      "text": "Bitácora. Esto es mío. El sello lo corté yo. Ya no queda nadie a quien le importe."
     },
     {
      "who": [
       "ibarra",
       "lucio",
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
       "solo",
       "como:muerto"
      ],
      "text": "Bitácora. Era de {sello}. El sello lo cortó {sello}, y nunca lo dijo."
     }
    ],
    "perdido": [
     {
      "si": [
       "perdido:sala"
      ],
      "text": "La sala se aleja con {perdido} adentro. Por la radio se oye respirar, cada vez más lejos."
     },
     {
      "si": [
       "perdido:boca"
      ],
      "text": "La boca se cierra sobre {perdido}. No se oye nada."
     },
     {
      "who": "nico",
      "si": [
       "perdido:dante"
      ],
      "text": "¡Dante! ¡Dante, contesta! ¡Dante!"
     },
     {
      "who": "dante",
      "si": [
       "perdido:nico"
      ],
      "text": "Nico. No. Nico, contéstame."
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
       "nico",
       "dante",
       "maidana"
      ],
      "si": [
       "!perdido:nico",
       "!perdido:dante"
      ],
      "text": "No hubo tiempo."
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
      "otro": true,
      "text": "Sigan. Todavía nos tiene agarrados."
     }
    ],
    "final": [
     {
      "fx": "salto",
      "text": "La cuarta sala se va, y la nave salta hacia adelante como si la hubieran empujado."
     },
     {
      "text": "El gigante queda atrás, cada vez más chico, con la popa en la boca."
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
      "lugar": "Puente",
      "si": [
       "falta:comedor"
      ]
     },
     {
      "si": [
       "!falta:comedor",
       "!solo"
      ],
      "text": "El comedor sigue en su sitio. Hay platos en el suelo. Se sientan sin levantarlos."
     },
     {
      "si": [
       "falta:comedor",
       "!solo"
      ],
      "text": "Ya no hay mesa. Se sientan en el suelo del puente, con la espalda contra la pared."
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
      "text": "{cayeron}."
     },
     {
      "who": "nico",
      "si": [
       "con:maidana",
       "falta:comedor",
       "!solo"
      ],
      "text": "Nos sentábamos siempre en el mismo lugar. Me doy cuenta ahora."
     },
     {
      "who": "greta",
      "si": [
       "!solo"
      ],
      "text": "El motor responde. Quedó media nave, pero responde."
     },
     {
      "who": [
       "duarte",
       "robles",
       "clara",
       "dante",
       "maidana"
      ],
      "si": [
       "sin:greta",
       "!solo"
      ],
      "text": "Quedó media nave. Pero anda."
     },
     {
      "who": "noemi",
      "si": [
       "falta:enfermeria",
       "!salvo:botiquin"
      ],
      "text": "No me quedó ni una venda. La próxima herida la coso con lo que encuentre."
     },
     {
      "who": "noemi",
      "si": [
       "falta:enfermeria",
       "salvo:botiquin"
      ],
      "text": "Tenía una enfermería. Ahora tengo lo que entró en dos brazos."
     },
     {
      "who": "vera",
      "si": [
       "falta:despensa",
       "!salvo:comida",
       "!solo"
      ],
      "text": "No hay comida. No digo que quede poca."
     },
     {
      "who": "vera",
      "si": [
       "falta:despensa",
       "salvo:comida",
       "!solo"
      ],
      "text": "Algo de comida se salvó. Voy a tener que contar las porciones una por una."
     },
     {
      "who": [
       "clara",
       "dante",
       "noemi",
       "robles",
       "amparo"
      ],
      "si": [
       "falta:dormitorio",
       "!salvo:recuerdos",
       "!solo"
      ],
      "text": "Tenía una foto debajo de la almohada. Nada, una foto."
     },
     {
      "who": [
       "nico",
       "clara",
       "dante",
       "amparo",
       "robles"
      ],
      "si": [
       "falta:dormitorio",
       "salvo:recuerdos",
       "!solo"
      ],
      "text": "Saqué del dormitorio lo que pude. No sé de quién es cada cosa. Vengan a buscar."
     },
     {
      "who": "duarte",
      "si": [
       "!sello",
       "falta:dormitorio",
       "!solo"
      ],
      "text": "Y quien cortó mi sello está de suerte. Si había algo en las literas, ya no está."
     },
     {
      "si": [
       "con_capitan",
       "con_contra"
      ],
      "text": "{contra} mira el plano de la nave en el tablero. Mira lo que falta. Se toma su tiempo."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra"
      ],
      "text": "Cuatro salas, capitán. Cuatro, para no soltar una."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "dec:bodega=admite"
      ],
      "text": "Ya le dije que no puedo decirlo."
     },
     {
      "who": "quiroga",
      "si": [
       "con_capitan",
       "con_contra",
       "!dec:bodega=admite"
      ],
      "text": "Estamos vivos."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "mayoria",
       "!falta:comedor"
      ],
      "text": "Mañana hay que abrir esa bodega. Prefiero que la abra usted."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "mayoria",
       "falta:comedor"
      ],
      "text": "Mañana se abre la bodega. Ojalá la abra usted."
     },
     {
      "who": "@contra",
      "si": [
       "con_capitan",
       "con_contra",
       "!mayoria"
      ],
      "text": "Mañana se abre la bodega. No se lo estoy pidiendo."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "mayoria",
       "!despiertos_max:2"
      ],
      "text": "Nadie más lo repite. Pero nadie dice que no."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "!mayoria",
       "!contra_mayoria",
       "!despiertos_max:2"
      ],
      "text": "Unos miran al capitán, otros a {contra}. Por ahora nadie se cambia de lugar."
     },
     {
      "si": [
       "con_capitan",
       "con_contra",
       "contra_mayoria",
       "!despiertos_max:2"
      ],
      "text": "Uno por uno, se van levantando. Ninguno se queda del lado del capitán."
     },
     {
      "who": "ibarra",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "Mañana se abre la bodega."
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
      "text": "Mañana se abre esa bodega. La tendríamos que haber abierto hace mucho."
     },
     {
      "who": "lucio",
      "si": [
       "!con_capitan",
       "!solo"
      ],
      "text": "No, mientras yo tenga este papel."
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
      "who": "quiroga",
      "si": [
       "solo"
      ],
      "text": "Bitácora. Solté cuatro salas para no soltar una. Ya no queda nadie que me lo reproche."
     },
     {
      "who": "lucio",
      "si": [
       "solo"
      ],
      "text": "Bitácora. La bodega sigue en su sitio, como decía el papel. Yo también."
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
      "text": "Bitácora. Media nave, y la bodega entera. Mañana la abro. No queda nadie que me lo prohíba."
     }
    ]
   },
   "tropa": [
    {
     "id": "robles",
     "protocolo": true
    },
    {
     "id": "lucio",
     "protocolo": true
    },
    {
     "id": "dante",
     "protocolo": true
    },
    {
     "id": "duarte",
     "protocolo": true
    },
    {
     "id": "amparo",
     "protocolo": true
    },
    {
     "id": "clara",
     "protocolo": true
    }
   ],
   "peso": {
    "nuevos": [
     "duarte",
     "amparo",
     "lucio"
    ],
    "salas": [
     {
      "id": "carga",
      "nombre": "Cubierta de carga",
      "cuesta": "No hay nada que se pierda con ella",
      "fardo": "",
      "lealtad": 0,
      "cada": false
     },
     {
      "id": "taller",
      "nombre": "Taller",
      "cuesta": "Con ella se van cargas de Amparo y usos de la burbuja y el señuelo",
      "fardo": "repuestos",
      "lealtad": 0,
      "cada": false
     },
     {
      "id": "enfermeria",
      "nombre": "Enfermería",
      "cuesta": "Sin ella, las curas rinden menos",
      "fardo": "botiquin",
      "lealtad": 0,
      "cada": false
     },
     {
      "id": "despensa",
      "nombre": "Despensa",
      "cuesta": "Con ella se va la comida",
      "fardo": "comida",
      "lealtad": 0,
      "cada": false
     },
     {
      "id": "dormitorio",
      "nombre": "Dormitorio",
      "cuesta": "Con ella se van las cosas de todos: baja la lealtad al capitán",
      "fardo": "recuerdos",
      "lealtad": -0.5,
      "cada": true
     },
     {
      "id": "comedor",
      "nombre": "Comedor",
      "cuesta": "Es la mesa de todos: perderla baja la lealtad más que ninguna",
      "fardo": "",
      "lealtad": -2,
      "cada": false
     }
    ],
    "hacen_falta": 4,
    "cuenta": 2,
    "avanza": 3,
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
       "por": "El capitán prohibió soltar la bodega y dijo que era una orden"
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
       "por": "El capitán dijo que sin la bodega la nave se partía"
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
       "por": "El capitán admitió que no podía decir por qué no soltaba la bodega"
      }
     },
     "sello": {
      "expone": {
       "lealtad": {
        "maidana": 1,
        "robles": 1,
        "duarte": 1,
        "lucio": 1,
        "noemi": -1,
        "clara": -1,
        "vera": -1,
        "amparo": -1
       },
       "culpable": -2,
       "por": "El capitán contó delante de todos quién cortó el sello",
       "por_culpable": "El capitán dijo su nombre delante de todos"
      },
      "calla": {
       "lealtad": {
        "duarte": -1
       },
       "culpable": 2,
       "por": "El capitán supo quién cortó el sello, y no lo dijo",
       "por_culpable": "El capitán supo quién cortó el sello, y no dijo su nombre"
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
  }
 ]
};
