// El elenco: lo que se sabe de cada personaje, por su id. Lo usa la ficha de detalle
// (cargo y lore) y el juego cuando alguien cae (cae: lo último que dice). Quien no está acá
// (el enjambre, la Guardia, los vecinos sin nombre propio) muestra la nota de su clase y
// cae sin decir nada. La tripulación de la nave habla en español neutro.
//
// duelo: a quién le pega esa muerte. who es quien reacciona, si su pieza sigue en el
// tablero: dice cae (si el otro cayó peleando) o capsula (si murió en su cápsula sin llegar
// a despertar), y después reproche, si a (el capitán) también sigue ahí. lealtad es lo que
// esa muerte le cambia a la lealtad de who hacia el capitán, para el resto de la campaña
// (ver legado en el juego): vale aunque who no esté en la sala, o siga dormido. nota es lo
// que cuenta de eso la pantalla del final.

export const ELENCO = {
  // Cimbel
  quiroga: { cargo: 'Capitán',
    lore: 'Treinta años de servicio y ninguna nave perdida. Es el único a bordo que leyó la orden completa, y la cumple sin explicarla.',
    cae: 'La orden… sigue en pie. Lleven la carga.' },
  ibarra: { cargo: 'Segundo de a bordo',
    lore: 'La tripulación le cuenta a él lo que no se anima a decirle al capitán. Obedece, pero pregunta, y cada vez pregunta más.',
    cae: 'Díganle al capitán… que alguien tenía que preguntar.' },
  noemi: { cargo: 'Médica',
    lore: 'Lleva la cuenta de cada herida de a bordo y de cuánto le queda a cada uno. No discute las órdenes: discute cuánta gente cuestan.',
    cae: 'Todavía no… todavía quedan heridos.' },
  greta: { cargo: 'Ingeniera',
    lore: 'Conoce el casco chapa por chapa y hace las cuentas que nadie quiere oír. Si dice que algo no aguanta, no aguanta.',
    cae: 'El soplete… que no se pierda el soplete.' },
  maidana: { cargo: 'Artillero',
    lore: 'Veterano de dos abordajes. Para él una orden se cumple y después, si queda tiempo, se entiende.',
    cae: 'Anoten mi nombre… en la lista.' },
  nico: { cargo: 'Grumete',
    lore: 'El más joven de a bordo: se embarcó detrás de su hermano Dante. Todavía verde, pero aprende más rápido que nadie.',
    cae: 'Que Dante sepa… que no me escondí.',
    duelo: { who: 'dante', lealtad: -1,
      cae: 'Lo sé, Nico. Lo sé.',
      reproche: { a: 'quiroga', text: 'Era un grumete, capitán. Y usted lo puso en la primera línea.' },
      nota: 'Dante no le perdona al capitán la muerte de su hermano: el capitán ya no cuenta con su lealtad.' } },
  robles: { cargo: 'Teniente de infantería',
    lore: 'Se durmió en el puerto de salida y despertó en medio de un abordaje. No conoce a esta tripulación: conoce el reglamento.',
    cae: 'Teniente Robles… sin novedad que reportar.' },
  dante: { cargo: 'Infante',
    lore: 'Hermano mayor de Nico. Se enroló para que el chico no viajara solo. Con la coraza puesta, es el que más aguanta.',
    cae: 'Mi hermano… ¿dónde está mi hermano?',
    duelo: { who: 'nico', lealtad: -1,
      cae: 'Aquí, Dante. Estoy aquí… Estoy aquí.',
      capsula: 'Dante… No. Ni siquiera llegó a abrir los ojos.',
      reproche: { a: 'quiroga', text: 'Usted ordenó despertarlo, capitán. No lo voy a olvidar.' },
      nota: 'Nico no le perdona al capitán la muerte de su hermano: el capitán ya no cuenta con su lealtad.' } },
  clara: { cargo: 'Operadora de radio',
    lore: 'Se durmió con la radio de largo alcance funcionando. No pelea: cubre. Lleva un proyector de campo y el aerosol con que se marca la carga, y nadie le explicó por qué el enjambre lo persigue.',
    cae: 'Sigo transmitiendo… ¿me copian?' },

  // no sale al tablero salvo que tenga que tomar el puesto de Clara (stand, en los mapas)
  vera: { cargo: 'Agrónoma',
    lore: 'Nunca durmió: alguien tenía que cuidar lo que se come. Conoce cada planta de la nave por su nombre y hace años que no conoce a casi nadie más.',
    cae: 'Las semillas… están en el cajón de abajo.' },

  // Lastre
  lena: { cargo: 'Cartógrafa',
    lore: 'Conoce el Borde plano por plano y camina por las pasarelas donde nadie más se anima. Tiene la llave de la casa de compuertas.',
    cae: 'El plano… no decía nada de esto.' },
  cayo: { cargo: 'Líder de la Amarra',
    lore: 'Los vecinos del Borde lo siguen porque nunca dejó a nadie atrás. Hoy tiene que sacarlos antes de que se suelte el suelo.',
    cae: 'Sigan… no se paren por mí.' },
  pia: { cargo: 'Curandera',
    lore: 'Cura con lo que encuentra y no pregunta de qué lado está el herido.',
    cae: 'Que alguien… se lleve mi bolso.' },
  urraca: { cargo: 'Ladrona',
    lore: 'No hay puerta en el Borde que no haya abierto alguna vez. Esta vez las abre para que pasen otros.',
    cae: 'Me agarraron… por primera vez.' }
};
