// Campaña de la nave, capítulo 1: El quinto golpe, en la sala trasera. El mapa (casillas, unidades y
// aberturas) está en nave1.map.js. La tripulación habla en español neutro.
//
// Las escenas son dos: la entrada (el informe de los puestos en el puente: quiénes son, qué
// llevan, adónde van, y el golpe que lo corta) y el aviso de la primera descompresión, en sus
// versiones. Aparte va lo último que dice cada uno si cae acá. Se escriben como en nave2.js. En la entrada están siempre los seis.
//
// kind: 'brecha' elige las reglas del capítulo (ver godot/src/core/game.gd): aberturas
// que hay que sellar, enjambre que entra por ellas, racha y retirada por las flechas.

import map from './nave1.map.js';

export const nave1 = {
  id: 'nave1',
  number: 1,
  campaign: 'Cimbel',
  title: 'El quinto golpe',
  place: 'Sala trasera de la Candelaria',
  kind: 'brecha',
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    // Antes del nivel. Es lo primero que se ve de la campaña. De acá salen varias cosas que
    // después pesan: las cuatro veces que el enjambre golpeó la nave, y la quinta (cap. 3); la
    // orden que el capitán no explica; el hermano de Nico, que duerme al lado; y la espada de
    // Nico (cap. 7). { fx: 'golpe' } es el golpe, sin nada escrito: se oye, se sacude y suena
    // la alarma.
    intro: [
      { fx: 'telon', lugar: 'Puente de mando' },
      { text: 'Una nave de carga lleva casi un año cruzando el espacio. Seis personas la mantienen en marcha mientras el resto de la tripulación duerme congelada.' },
      { who: 'quiroga', text: 'Bitácora del capitán de la Candelaria, registro 128, día 312. Faltan once semanas para llegar a la colonia.' },
      { who: 'quiroga', text: 'La bodega sigue sellada y la carga intacta, el oxígeno está estable y nos queda un cuarenta por ciento de energía.' },
      { who: 'quiroga', text: 'Tripulación de guardia, informen su estado.' },
      { who: 'ibarra', text: 'Ibarra, primer oficial. Adelante no hay nada a la vista, y atrás nos siguen los de siempre.' },
      { who: 'quiroga', text: 'Ibarra, en su puesto.' },
      { who: 'greta', text: 'Greta, ingeniera. El motor está estable y el casco no tiene daños.' },
      { who: 'quiroga', text: 'Greta, en su puesto.' },
      { who: 'noemi', text: 'Noemí, médica. No hay ningún herido y los que duermen siguen estables.' },
      { who: 'quiroga', text: 'Noemí, en su puesto.' },
      { who: 'maidana', text: 'Maidana, artillero. Las armas están listas y bastante aburridas, ojalá sigan así, capitán.' },
      { who: 'quiroga', text: 'Maidana, en su puesto.' },
      { who: 'nico', text: 'Nico, grumete. Ya terminé de limpiar la sala de relevo, capitán.' },
      { who: 'quiroga', text: 'Nico, en su puesto.' },
      { who: 'quiroga', text: 'Anotado. Ibarra, ¿cuántos son hoy?' },
      { who: 'ibarra', text: 'Son más que ayer, capitán. Ya golpearon la nave cuatro veces y siempre se terminan soltando, pero tarde o temprano van a dejar de hacerlo.' },
      { who: 'nico', text: '¿Y qué quieren de nosotros?' },
      { who: 'maidana', text: 'Comernos, grumete, ¿qué van a querer?' },
      { who: 'quiroga', text: 'Mientras sigan afuera, no importa. Tenemos una orden que cumplir y el mapa indica once semanas más hasta la colonia, así que seguimos el protocolo.' },
      { text: 'Ibarra parece querer decir algo, pero se ve interrumpido.' },
      { fx: 'golpe' },
      { who: 'ibarra', text: '…' },
      { who: 'nico', text: '¿Cinco?' },
      { who: 'greta', text: 'No, este es distinto, no se está soltando. Hay perforaciones en el casco de la sala trasera y están entrando.' },
      { who: 'noemi', text: 'Capitán, la sala de relevo está justo al lado, y ahí hay gente durmiendo.' },
      { who: 'nico', text: 'Mi hermano está ahí.' },
      { who: 'quiroga', text: 'Entonces no pueden pasar de la sala trasera. Tomen sus armas y diríjanse hacia allí.' },
      { who: 'maidana', text: 'Por fin algo de trabajo.' },
      { who: 'nico', text: '¿Yo también voy, capitán?' },
      { who: 'quiroga', text: 'Usted también, grumete. Es una orden.' },
      { text: 'Nico toma su espada por primera vez, intentando ocultar sus nervios.' },
      { fx: 'mapa', who: 'greta', text: 'Hay cuatro aberturas en el casco. Puedo soldarlas, aunque la del fondo me va a llevar un poco más de tiempo.' },
      { who: 'maidana', text: 'Y mientras sigan abiertas van a seguir entrando.' },
      { who: 'greta', text: 'Entonces movámonos rápido, porque la del fondo es la más grande y puede ceder en cualquier momento.' },
      { who: 'quiroga', text: 'Bien, avanzamos juntos y vamos una por una.' }
    ],

    // Al empezar el turno de la primera descompresión (en el código, la racha). Después se
    // encienden los anclajes. Hay una versión para cada caso, porque cualquiera puede haber caído
    // antes: se dice la primera que tenga a todas sus voces en la sala (ver _aviso_de_racha en
    // main.gd). Si "who" es una lista, habla el primero de la lista que siga en la sala; con
    // otro: true, alguien distinto del que acaba de hablar. en_sala_max:2, si quedan dos o menos.
    racha: [
      { who: 'greta', text: 'Capitán, la sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas.' },
      { who: 'quiroga', text: '¿Cuánto tiempo tenemos?' },
      { who: 'greta', text: 'Segundos. Las botas magnéticas se van a imantar a los anclajes del piso, pero fuera de ellos la presión nos lleva hacia las aberturas.' },
      { who: 'quiroga', si: ['!en_sala_max:2'], text: 'Todos a los anclajes, que nadie quede suelto. Quien esté demasiado cerca de una abertura va a salir de la nave.' },
      { who: 'quiroga', si: ['en_sala_max:2'], text: 'Entonces vamos a los anclajes, y lejos de las aberturas.' }
    ],
    // Sin Greta: otro tripulante avisa al capitán.
    rachaSinGreta: [
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: 'Capitán, la alarma de descompresión.' },
      { who: 'quiroga', si: ['!en_sala_max:2'], text: 'Todos a los anclajes del piso, que nadie quede suelto. Quien esté demasiado cerca de una abertura va a salir de la nave.' },
      { who: 'quiroga', si: ['en_sala_max:2'], text: 'Entonces vamos a los anclajes, y lejos de las aberturas.' }
    ],
    // Sin el capitán: Greta avisa y otro da la orden.
    rachaSinCapitan: [
      { who: 'greta', text: 'La sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: '¿Cuánto tiempo tenemos?' },
      { who: 'greta', text: 'Segundos. Las botas magnéticas se van a imantar a los anclajes del piso, pero fuera de ellos la presión nos lleva hacia las aberturas.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], si: ['!en_sala_max:2'], text: 'Todos a los anclajes, que nadie quede suelto. Quien esté demasiado cerca de una abertura va a salir de la nave.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], si: ['en_sala_max:2'], text: 'Entonces vamos a los anclajes, y lejos de las aberturas.' }
    ],
    // Sin ninguno de los dos, pero con dos o más en la sala.
    rachaSinLosDos: [
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: 'Es la alarma de descompresión, la sala está por ceder.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], otro: true, text: '¡Vamos a los anclajes, y lejos de las aberturas!' }
    ],
    // Uno solo en la sala.
    rachaSoloQuiroga: [
      { who: 'quiroga', text: 'No pienso salir de esta nave por un agujero, tengo que llegar a un anclaje.' }
    ],
    rachaSoloNico: [
      { who: 'nico', text: 'Esa alarma… sí, creo que la escuché en los entrenamientos. ¡Tengo que llegar a los anclajes!' }
    ],
    rachaSolo: [
      { who: ['greta', 'ibarra', 'maidana', 'noemi'], text: 'Es la alarma de descompresión, tengo que llegar a los anclajes ya mismo.' }
    ],

    // Lo último que dice cada uno si cae en este capítulo: la primera línea que corresponda. Quien
    // no tiene una escena cae-<id> en su capítulo dice la de elenco.js.
    'cae-quiroga': [
      { who: 'quiroga', text: 'Mantengan el orden y los protocolos… la misión sigue en pie.' }
    ],
    'cae-ibarra': [
      { who: 'ibarra', si: ['murio:quiroga'], text: 'Sabía que esto iba a ir a más… y no insistí.' },
      { who: 'ibarra', text: 'Se lo advertí, capitán… sabía que un día no se iban a soltar.' }
    ],
    'cae-greta': [
      { who: 'greta', si: ['murio:nico'], text: 'No llegué a cerrarlas… Van a tener que evacuar, esta sala ya no tiene esperanza.' },
      { who: 'greta', text: 'Creí que iba a tener más tiempo… Denle el soplete a Nico, él va a saber qué hacer.' }
    ],
    'cae-maidana': [
      { who: 'maidana', text: 'Ja… Ja… Díganle a Robles que ya no le debo esa botella.' }
    ],
    'cae-noemi': [
      { who: 'noemi', text: 'Todavía no… todavía quedan heridos.' }
    ],
    'cae-nico': [
      { who: 'nico', text: 'Que Dante sepa… que no me escondí.' }
    ]
  },
  ...map
};
