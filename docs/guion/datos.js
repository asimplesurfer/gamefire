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
   "cae": "Díganle al capitán… que alguien tenía que preguntar."
  },
  "maidana": {
   "nombre": "Maidana",
   "cargo": "Artillero",
   "cae": "Anoten mi nombre… en la lista."
  },
  "nico": {
   "nombre": "Nico",
   "cargo": "Grumete",
   "cae": "Que Dante sepa… que no me escondí.",
   "duelo": {
    "who": "dante",
    "lealtad": -1,
    "cae": "Lo sé, Nico. Lo sé.",
    "reproche": {
     "a": "quiroga",
     "text": "Era un grumete, capitán. Y usted lo puso en la primera línea."
    },
    "nota": "Dante no le perdona al capitán la muerte de su hermano: el capitán ya no cuenta con su lealtad."
   }
  },
  "noemi": {
   "nombre": "Noemí",
   "cargo": "Médica",
   "cae": "Todavía no… todavía quedan heridos."
  },
  "greta": {
   "nombre": "Greta",
   "cargo": "Ingeniera",
   "cae": "El soplete… que no se pierda el soplete."
  },
  "robles": {
   "nombre": "Robles",
   "cargo": "Teniente de infantería",
   "cae": "Teniente Robles… sin novedad que reportar."
  },
  "dante": {
   "nombre": "Dante",
   "cargo": "Infante",
   "cae": "Mi hermano… ¿dónde está mi hermano?",
   "duelo": {
    "who": "nico",
    "lealtad": -1,
    "cae": "Aquí, Dante. Estoy aquí… Estoy aquí.",
    "capsula": "Dante… No. Ni siquiera llegó a abrir los ojos.",
    "reproche": {
     "a": "quiroga",
     "text": "Usted ordenó despertarlo, capitán. No lo voy a olvidar."
    },
    "nota": "Nico no le perdona al capitán la muerte de su hermano: el capitán ya no cuenta con su lealtad."
   }
  },
  "clara": {
   "nombre": "Clara",
   "cargo": "Operadora de radio",
   "cae": "Sigo transmitiendo… ¿me copian?"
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
       "bajas"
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
      "text": "Capitán… ¿cuánto falta para la colonia?"
     },
     {
      "who": "noemi",
      "si": [
       "con:quiroga",
       "sin:nico"
      ],
      "text": "Capitán, ¿cuánto falta para la colonia? Necesito saber cuánto tiene que durar esta gente."
     },
     {
      "who": "quiroga",
      "text": "Once semanas. La orden no cambió: la carga llega a destino."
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
       "sin:ibarra"
      ],
      "text": "Nadie le contesta."
     },
     {
      "who": [
       "nico",
       "noemi",
       "greta"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "¿Cuánto falta para la colonia?"
     },
     {
      "who": "ibarra",
      "si": [
       "sin:quiroga"
      ],
      "text": "Once semanas, según la bitácora del capitán. Probé la radio de largo alcance: no responde nadie."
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
       "sin:quiroga"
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
      "text": "Movimiento en los conductos. Los que se nos escaparon no se quedaron en popa: van hacia la sala de relevo."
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
       "maidana"
      ],
      "text": "Ahí duermen cinco personas."
     },
     {
      "who": "quiroga",
      "si": [
       "adrenalina"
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
       "sin:quiroga"
      ],
      "text": "Sin médica a bordo, queda autorizada la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más."
     },
     {
      "who": "quiroga",
      "si": [
       "sin:noemi"
      ],
      "text": "Y cambia el orden del relevo. Sin médica nadie va a curar a nadie: la primera cápsula es la de la operadora de radio, que puede cubrir. Después, el infante. El teniente espera."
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
       "sin:noemi",
       "sin:quiroga"
      ],
      "text": "Y cambia el orden del relevo. Sin médica nadie va a curar a nadie: primero la operadora de radio, que puede cubrir. Después, el infante. El teniente espera."
     },
     {
      "who": "ibarra",
      "si": [
       "sin:noemi",
       "con:quiroga"
      ],
      "text": "La operadora de radio. Tal vez ella sí consiga que alguien nos escuche."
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
       "varias_bajas"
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
       "varias_bajas"
      ],
      "text": "La tarima tiene un tercer muelle. Tres cápsulas son tres pares de manos más… y tres cosas que cuidar a la vez."
     },
     {
      "who": [
       "maidana",
       "noemi",
       "nico",
       "greta",
       "ibarra",
       "quiroga"
      ],
      "si": [
       "varias_bajas"
      ],
      "text": "O una sola. Somos pocos para cuidar dos puntos, y una sola cápsula entibia menos la sala: vendrían menos. Mejor asegurar una que perder las dos."
     },
     {
      "si": [
       "varias_bajas",
       "con:noemi"
      ],
      "elige": "capsulas",
      "titulo": "¿Cuántas cápsulas se despiertan?",
      "nota": "Cada cápsula en la tarima hay que cuidarla hasta que termine el deshielo: si se rompe, quien duerme adentro muere. Quien se queda en su cuna fría no corre peligro.",
      "opciones": [
       {
        "v": 1,
        "name": "Una sola: Robles",
        "text": "Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. Dante sigue dormido en su cuna y despertará más adelante."
       },
       {
        "v": 2,
        "name": "Dos: el protocolo",
        "text": "Robles y Dante. Dos cápsulas que cuidar, una a cada lado de la consola.",
        "marca": true
       },
       {
        "v": 3,
        "name": "Tres: saltarse el protocolo",
        "text": "Robles, Dante y Clara, la operadora de radio. Tres pares de manos al final, y tres cápsulas que cuidar a la vez."
       }
      ]
     },
     {
      "si": [
       "varias_bajas",
       "sin:noemi"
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
        "text": "Clara y Dante. Dos cápsulas que cuidar. Robles sigue dormido en su cuna y despertará más adelante.",
        "marca": true
       },
       {
        "v": 3,
        "name": "Tres: saltarse el protocolo",
        "text": "Clara, Dante y Robles. Tres pares de manos al final, y tres cápsulas que cuidar a la vez."
       }
      ]
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=1",
       "trae:robles"
      ],
      "text": "Una sola. El teniente primero: el infante sigue en su cuna."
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
       "trae:robles",
       "sin:quiroga"
      ],
      "text": "Una sola, entonces. El teniente primero."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=1",
       "trae:clara"
      ],
      "text": "Una sola: la operadora de radio. El infante y el teniente siguen en sus cunas."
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
       "trae:clara",
       "sin:quiroga"
      ],
      "text": "Una sola, entonces: la operadora de radio."
     },
     {
      "who": "nico",
      "si": [
       "dec:capsulas=1"
      ],
      "text": "¿Mi hermano se queda dormido? …Mejor. Ahí adentro no lo tocan."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=2",
       "trae:robles"
      ],
      "text": "El protocolo se cumple. Dos cápsulas: la tropa."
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
       "trae:robles",
       "sin:quiroga"
      ],
      "text": "Dos, como manda el protocolo. La tropa."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=2",
       "!trae:robles"
      ],
      "text": "Dos, como manda el protocolo: la operadora de radio y el infante. El teniente sigue en su cuna."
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
       "!trae:robles",
       "sin:quiroga"
      ],
      "text": "Dos, como manda el protocolo: la operadora de radio y el infante."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=3",
       "con:noemi"
      ],
      "text": "Tres. Que traigan también la cápsula de la operadora de radio."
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
       "con:noemi",
       "sin:quiroga"
      ],
      "text": "Tres, entonces. La tropa y la operadora de radio."
     },
     {
      "who": "ibarra",
      "si": [
       "dec:capsulas=3",
       "con:noemi",
       "con:quiroga"
      ],
      "text": "La operadora de radio. Tal vez ella sí consiga que alguien nos escuche."
     },
     {
      "who": "quiroga",
      "si": [
       "dec:capsulas=3",
       "sin:noemi"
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
       "sin:noemi",
       "sin:quiroga"
      ],
      "text": "Tres, entonces. La operadora de radio y la tropa."
     },
     {
      "who": "noemi",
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
        "text": "Hay que aguantar solo cinco turnos. Quien despierta pierde una cuarta parte de su vida, fuerza, habilidad, velocidad y defensa, para toda la campaña."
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
       "dec:deshielo=corto"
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
      "text": "Entonces ya se habló bastante. En marcha."
     },
     {
      "fx": "mapa",
      "text": "Sala de relevo. Las luces están encendidas y las cunas, frías. La tripulación sube a la tarima de deshielo."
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
       "sin:greta"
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
       "sin:quiroga"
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
      "text": "Iniciado. {minutos} minutos de deshielo."
     },
     {
      "who": "ibarra",
      "si": [
       "con:quiroga",
       "!varias_bajas"
      ],
      "text": "¿Solo dos? Hay cinco personas ahí adentro, y nos faltan manos."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!varias_bajas",
       "trae:robles"
      ],
      "text": "El protocolo despierta de a dos. Primero, quienes saben pelear."
     },
     {
      "who": "quiroga",
      "si": [
       "con:ibarra",
       "!varias_bajas",
       "!trae:robles"
      ],
      "text": "El protocolo despierta de a dos. Esta vez, quien cubre y quien pelea."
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
       "sin:ibarra"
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
       "sin:quiroga"
      ],
      "text": "Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa."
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
      "text": "Cuatro minutos, no más. Puedo soldarlo, pero son dos pasadas y queda lejos de la luz."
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
      "text": "¿Oyeron eso? Un golpe sordo. Vino de abajo."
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
       "con:clara"
      ],
      "text": "Nadie. Hay enjambre a bordo."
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
       "sin:noemi"
      ],
      "text": "Y ya no hay médica a bordo. Va a hacer falta quien cubra."
     },
     {
      "who": "clara",
      "text": "Entonces cubro. Llevo el proyector de campo: una burbuja, y a quien esté adentro no le entra un golpe. Y el aerosol con que se marcó la carga… No sé por qué, pero el enjambre lo sigue."
     },
     {
      "who": [
       "robles",
       "dante",
       "clara"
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
       "capsulas:1",
       "trae:robles"
      ],
      "text": "La cápsula está rota. El teniente no sobrevivió al corte del ciclo."
     },
     {
      "who": [
       "greta",
       "maidana",
       "ibarra",
       "nico",
       "quiroga"
      ],
      "si": [
       "capsulas:1",
       "trae:clara"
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
       "sin:quiroga"
      ],
      "text": "Fuera todos. Hay que sellar la puerta por fuera."
     },
     {
      "who": [
       "noemi",
       "greta",
       "ibarra",
       "maidana",
       "nico"
      ],
      "text": "Quedan {frios} en las cunas frías. Al enjambre no le interesan: mientras sigan frías, aguantan."
     },
     {
      "who": "quiroga",
      "text": "Entonces volveremos por ellos. Hoy no."
     },
     {
      "who": [
       "ibarra",
       "maidana"
      ],
      "si": [
       "con:quiroga"
      ],
      "text": "Es otra sala que cedemos, capitán. Y esta vez con gente adentro."
     }
    ],
    "final": [
     {
      "fx": "telon",
      "lugar": "Sala de relevo"
     },
     {
      "who": "greta",
      "text": "Las cápsulas ya están frías: no queda calor que los atraiga. ¿Por qué siguen rascando el piso?"
     },
     {
      "who": [
       "ibarra",
       "robles",
       "dante",
       "noemi",
       "nico",
       "clara"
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
     }
    ]
   },
   "capsulas": [
    {
     "id": "capsula1",
     "quien": "robles",
     "rol": "el teniente",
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
     "quien": "clara",
     "rol": "la operadora de radio",
     "numero": 3
    }
   ],
   "protocolo": 2,
   "orden": {
    "sin": "noemi",
    "capsulas": [
     "capsula3",
     "capsula2",
     "capsula1"
    ]
   },
   "apodos": {
    "robles+dante": "la tropa"
   },
   "calor": {
    "capsulas": 1,
    "mas": 1,
    "cls": [
     "roedor"
    ]
   },
   "dormidos": 5,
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
  }
 ]
};
