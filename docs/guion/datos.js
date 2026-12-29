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
  },
  {
   "id": "nave3",
   "numero": 3,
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
      "text": "Comedor de la cubierta central. La primera comida caliente desde el abordaje."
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
      "who": [
       "noemi",
       "maidana"
      ],
      "si": [
       "varias_bajas",
       "con:nico"
      ],
      "text": "Come igual. Es una orden médica."
     },
     {
      "who": "greta",
      "si": [
       "!sala:nave1",
       "!sala:nave2"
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
       "quiroga"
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
       "quiroga"
      ],
      "si": [
       "!sala:nave1",
       "sala:nave2"
      ],
      "text": "Perdimos la sala de relevo, con gente dormida adentro. Y el mamparo de estribor quedó trabado: no cierra."
     },
     {
      "who": [
       "greta",
       "nico",
       "maidana",
       "noemi",
       "quiroga"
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
       "noemi",
       "clara",
       "dante",
       "nico"
      ],
      "si": [
       "sala:nave2"
      ],
      "text": "Quedó gente dormida ahí adentro. ¿Alguien piensa volver por ella?"
     },
     {
      "who": "quiroga",
      "si": [
       "sala:nave2"
      ],
      "text": "Cuando haya con qué. Hoy no."
     },
     {
      "who": "quiroga",
      "si": [
       "!sala:nave1",
       "!sala:nave2"
      ],
      "text": "Turno franco hasta el cambio de guardia. Coman. Y quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene."
     },
     {
      "who": "quiroga",
      "si": [
       "flag:corto"
      ],
      "text": "Turno franco, y más corto de lo que quisiera: con una cubierta que no cierra no hay tiempo para más. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas."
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
       "ibarra"
      ],
      "si": [
       "sin:quiroga"
      ],
      "text": "Turno franco hasta el cambio de guardia. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene."
     },
     {
      "who": "noemi",
      "text": "Raciones, primero. Con hambre no se pelea igual."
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
       "dante"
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
      "text": "Con permiso, capitán. Voy a revisar las guardias de proa. Coman sin mí."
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
      "text": "Coman sin mí. Hay puertas en esta nave que solo abría el capitán, y ahora la tarjeta la tengo yo. Quiero saber qué guardaba."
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
      "text": "{intruso} deja el plato a medio terminar y sale del comedor."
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
       "nico"
      ],
      "at": [
       1,
       1
      ],
      "text": "La despensa, a babor y a popa. Ahí están las raciones."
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
        "text": "Greta no dice nada y sigue esa tarjeta desde la consola: desde ahora puede abrirle y cerrarle compuertas a quien la lleva. El capitán no se entera. Greta pierde lealtad al capitán.",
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
      "text": "Nada. Vuelvo con las manos vacías, pero vuelvo a tiempo."
     },
     {
      "who": "@intruso",
      "si": [
       "flag:descubierto"
      ],
      "text": "Vuelvo. Que me lo pregunten mirándome a la cara."
     },
     {
      "who": "@intruso",
      "si": [
       "sin:quiroga"
      ],
      "text": "Suficiente por hoy. Esto lo tiene que oír el resto."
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
       "greta"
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
    "final": [
     {
      "fx": "telon",
      "lugar": "Comedor"
     },
     {
      "text": "Cambio de guardia. Termina el turno franco."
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
      "text": "No trajimos nada. Comimos, y nada más."
     },
     {
      "who": "noemi",
      "si": [
       "hambre"
      ],
      "text": "Faltan raciones. La próxima vez que haya que pelear, se va a pelear con hambre."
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
       "hambre",
       "sin:noemi"
      ],
      "text": "Faltan raciones. Se va a pelear con hambre."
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
       "sin:noemi"
      ],
      "text": "Hay botiquín. Sin médica, es lo único que tenemos."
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
       "flag:corto"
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
       "clara"
      ],
      "si": [
       "flag:cayo"
      ],
      "text": "{intruso} no volvió. Dijo adónde iba, y ahí no está."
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
      "text": "{intruso} no toca el plato. Mira al capitán como si lo viera por primera vez."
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
       "nico"
      ],
      "si": [
       "!dec:juicio=espacio"
      ],
      "text": "Se terminó el descanso. A sus puestos."
     }
    ]
   },
   "tropa": [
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
     "protocolo": false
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
       }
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
      }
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
       }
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
       "text": "Once semanas, dice el capitán. Yo cuento en vendas, y las vendas no alcanzan para once semanas."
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
      }
     },
     "lineas": [
      {
       "who": "robles",
       "text": "Artillero. Me dormí con una tripulación y desperté con otra. ¿A quién se obedece en esta nave?"
      },
      {
       "who": "maidana",
       "text": "Al capitán. Mientras haya capitán, no hay más pregunta."
      },
      {
       "who": "robles",
       "text": "El reglamento dice lo mismo. Pero el reglamento no dice nada de un enjambre."
      },
      {
       "who": "maidana",
       "text": "El enjambre no cambia quién manda. Cambia cuánto dura."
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
       "text": "Lo sé. Me lo contaron tres personas distintas. No lo cuentes más: se te va a notar que tuviste miedo."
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
      }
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
       "text": "La radio de largo alcance no responde. Eso dice el capitán."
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
      }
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
      }
     },
     "lineas": [
      {
       "who": "robles",
       "text": "Capitán. Teniente Robles, a sus órdenes. Solicito el estado de la tropa."
      },
      {
       "who": "quiroga",
       "si": [
        "con:dante"
       ],
       "text": "La tropa son usted y el infante. Y un grumete con una espada."
      },
      {
       "who": "quiroga",
       "si": [
        "sin:dante"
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
    "turnos": 12,
    "menos": 2,
    "min": 5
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
     }
    },
    "calla": {
     "lealtad": {
      "greta": -1
     }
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
     }
    },
    "espacio": {
     "lealtad": {
      "maidana": 0,
      "robles": -1,
      "resto": -2
     }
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
     "texto": "Con dos cajas, la tripulación empieza el capítulo que sigue con la vida entera. Por cada caja que falte, todos empiezan con 3 de vida menos.",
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
     "texto": "Cada caja es un parche: en el capítulo que sigue, una abertura que pida varias pasadas de soplete se cierra en una sola.",
     "hay": 2
    }
   },
   "hambre": {
    "need": 2,
    "hp": 3
   },
   "compuertas": 16
  }
 ]
};
