// Las casillas del mapa: una letra por casilla. Esta tabla es la única fuente de qué se
// puede pisar, qué tapa la vista y a qué altura queda cada cosa; la usan las reglas, el
// dibujo y el editor de mapas.
//
//   walk    se puede pisar            opaque  tapa la línea de tiro
//   exit    desde ahí se escapa       wall    forma parte de un edificio
//   h       altura del piso, en casillas (un edificio toma la suya de BUILDING_H)

export const TERRAIN = {
  '.': { name: 'Calle', group: 'Suelo', walk: true, h: 0, hint: 'Suelo de la avenida.' },
  r: { name: 'Vías', group: 'Suelo', walk: true, h: 0, hint: 'Calle con las vías del tranvía. Se pisa igual que la calle.' },
  p: { name: 'Chapa', group: 'Suelo', walk: true, h: 0, hint: 'Suelo de chapa del callejón. Se pisa igual que la calle.' },
  g: { name: 'Galería', group: 'Suelo', walk: true, h: 0.4, hint: 'Piso interior de un edificio, un escalón más alto que la calle. Acá se paran los arqueros de galería.' },
  t: { name: 'Escalera', group: 'Suelo', walk: true, h: 0.5, hint: 'Medio piso de alto: une la calle con la pasarela.' },
  w: { name: 'Pasarela', group: 'Suelo', walk: true, h: 1, hint: 'Pasarela elevada, un piso por encima de la calle. Por acá anda Lena.' },
  E: { name: 'Salida', group: 'Objetivos', walk: true, exit: true, h: 0, hint: 'Por acá escapan Cayo y los vecinos.' },
  e: { name: 'Salida alta', group: 'Objetivos', walk: true, exit: true, h: 1, hint: 'Salida de la pasarela. La busca Lena.' },
  L: { name: 'Palanca', group: 'Objetivos', opaque: true, h: 1, hint: 'Lena la acciona desde una casilla de al lado y vuelca el acueducto.' },
  '#': { name: 'Edificio', group: 'Muros', opaque: true, wall: true, h: 1.5, hint: 'No se pisa y tapa los disparos.' },
  s: { name: 'Aspillera', group: 'Muros', wall: true, h: 0.95, hint: 'Murete con ranura: no se pisa, pero deja pasar los disparos.' },
  D: { name: 'Puerta', group: 'Muros', opaque: true, wall: true, h: 1.25, hint: 'Cerrada. La abre Urraca desde una casilla de al lado.' },
  d: { name: 'Puerta abierta', group: 'Muros', walk: true, wall: true, h: 0, hint: 'Una puerta que ya arranca abierta.' },
  a: { name: 'Acueducto', group: 'Agua', opaque: true, h: 0.7, hint: 'El tubo de cobre sobre su muro. No se pisa.' },
  o: { name: 'Aliviadero', group: 'Agua', opaque: true, h: 0.7, hint: 'Boca del acueducto: por acá sale el agua cuando Lena tira de la palanca.' }
};

export const TILE_CHARS = Object.keys(TERRAIN);
const set = prop => new Set(TILE_CHARS.filter(ch => TERRAIN[ch][prop]));
export const WALKABLE = set('walk');
export const OPAQUE = new Set([...set('opaque'), ' ']);   // ' ' es fuera del mapa
export const EXITS = set('exit');
export const WALLS = set('wall');

// De una casilla a la de al lado no se sube ni se baja más que esto.
export const MAX_STEP = 0.6;
export const heightOf = ch => TERRAIN[ch]?.h ?? 0;

// Alturas posibles de un edificio; cada manzana toma una, siempre la misma.
export const BUILDING_H = [1.35, 1.55, 1.75];
