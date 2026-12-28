// Clases y armas. Los números son los del capítulo 1; se ajustan con tools/simulate.mjs.

export const CLASSES = {
  cartografa: { name: 'Cartógrafa', hp: 16, str: 0, skl: 5, spd: 7, def: 2, mov: 5, weapon: null, lever: true,
    note: 'No combate. Tiene la llave de la casa de compuertas.' },
  lider: { name: 'Líder de la Amarra', hp: 24, str: 7, skl: 8, spd: 9, def: 5, mov: 5, weapon: 'sable',
    note: 'Los civiles lo siguen: se quedan detrás de él.' },
  curandera: { name: 'Curandera', hp: 15, str: 1, skl: 4, spd: 7, def: 2, mov: 5, weapon: null, heal: 10,
    note: 'Cura 10 PV a un aliado adyacente.' },
  ladrona: { name: 'Ladrona', hp: 18, str: 5, skl: 10, spd: 12, def: 3, mov: 6, weapon: 'daga', opens: true,
    note: 'Abre puertas cerradas desde una casilla adyacente.' },
  civil: { name: 'Civil', hp: 12, str: 1, skl: 2, spd: 3, def: 1, mov: 4, weapon: null,
    note: 'No pelea. Sigue a Cayo y escapa en cuanto puede.' },
  miliciano: { name: 'Miliciano', hp: 20, str: 7, skl: 5, spd: 5, def: 4, mov: 5, weapon: 'llave',
    note: 'Pelea solo. Busca al enemigo más cercano.' },
  lancero: { name: 'Lancero', hp: 20, str: 6, skl: 6, spd: 4, def: 6, mov: 4, weapon: 'lanza', wall: true,
    note: 'Muro de escudos: +2 Def por lancero adyacente (máx. +4) de frente; la mitad por la espalda.' },
  arquero: { name: 'Arquero', hp: 15, str: 5, skl: 7, spd: 5, def: 2, mov: 4, weapon: 'arco',
    note: 'Arco corto: solo alcanza a 2 casillas justas. No responde cuerpo a cuerpo.' },
  arqueroGaleria: { name: 'Arquero de galería', hp: 11, str: 4, skl: 6, spd: 3, def: 1, mov: 0, weapon: 'arcoLargo',
    note: 'Encerrado en la galería. Tira con arco largo por las aspilleras, hasta 8 casillas, y no se mueve.' },

  // La tripulación de la Buena Fe (campaña de la nave).
  capitan: { name: 'Capitán', hp: 26, str: 7, skl: 8, spd: 7, def: 6, mov: 5, weapon: 'lanzaLaser',
    note: 'Manda la nave. Lanza láser: buena contra las garras del enjambre.' },
  segundo: { name: 'Segundo de a bordo', hp: 25, str: 7, skl: 8, spd: 8, def: 5, mov: 5, weapon: 'lanzaLaser',
    note: 'Segundo al mando. Lanza láser: buena contra las garras del enjambre.' },
  medica: { name: 'Médica', hp: 17, str: 3, skl: 7, spd: 7, def: 2, mov: 5, weapon: 'pistolaLaser', heal: 10,
    note: 'Cura 10 PV a quien tenga al lado, o dispara a 1 o 2 casillas: una cosa por turno.' },
  ingeniera: { name: 'Ingeniera', hp: 19, str: 5, skl: 5, spd: 5, def: 4, mov: 5, weapon: 'soplete', seals: true,
    note: 'Sella las aberturas del casco desde la casilla de al lado. El turno que sella no ataca.' },
  artillero: { name: 'Artillero', hp: 24, str: 8, skl: 6, spd: 4, def: 6, mov: 4, weapon: 'lanzaAbordaje',
    note: 'Su lanza atraviesa dos casillas en línea recta y golpea a todo lo que haya, también a un compañero.' },
  grumete: { name: 'Grumete', hp: 15, str: 4, skl: 6, spd: 9, def: 2, mov: 6, weapon: 'espada',
    note: 'Todavía verde: pega poco y aguanta poco, pero es quien más rápido aprende. El único con espada.' },
  // El relevo de la ingeniera: si Greta cae, Nico deja la espada y toma su soplete (ver
  // relief en nave1.map.js). Conserva sus números; lo que cambia es el arma y el oficio.
  relevo: { name: 'Ingeniero de relevo', hp: 15, str: 4, skl: 6, spd: 9, def: 2, mov: 6, weapon: 'soplete', seals: true,
    note: 'Tomó el soplete de Greta. Sella las aberturas, pero le lleva el doble de pasadas.' },
  // El enjambre.
  cortador: { name: 'Cortador', hp: 14, str: 5, skl: 5, spd: 6, def: 2, mov: 5, weapon: 'garras',
    note: 'Enjambre común. Entra por las aberturas del casco mientras sigan abiertas.' },
  perforador: { name: 'Perforador', hp: 30, str: 8, skl: 4, spd: 2, def: 6, mov: 3, weapon: 'mandibula',
    note: 'El que abrió el casco. Lento y acorazado: su mandíbula le gana a las lanzas.' }
};

export const WEAPONS = {
  // icon: el símbolo con que la interfaz muestra el arma, al lado de la vida (las piezas no
  // la llevan tallada).
  sable: { name: 'Sable', type: 'espada', icon: 'sable', mt: 5, hit: 90, min: 1, max: 1 },
  daga: { name: 'Daga', type: 'espada', icon: 'daga', mt: 3, hit: 95, min: 1, max: 1 },
  llave: { name: 'Llave de fragua', type: 'hacha', icon: 'llave', mt: 6, hit: 75, min: 1, max: 1 },
  lanza: { name: 'Lanza', type: 'lanza', icon: 'lanza', mt: 5, hit: 80, min: 1, max: 1 },
  arco: { name: 'Arco', type: 'arco', icon: 'arco', mt: 4, hit: 80, min: 2, max: 2 },
  arcoLargo: { name: 'Arco largo', type: 'arco', icon: 'arcoLargo', mt: 3, hit: 62, min: 2, max: 8 },

  // Campaña de la nave. tiro: dispara sin que importe el desnivel. pierce: la lanza sigue
  // de largo y golpea las dos casillas de la línea (a la segunda, la mitad).
  lanzaLaser: { name: 'Lanza láser', type: 'lanza', icon: 'lanzaLaser', mt: 6, hit: 85, min: 1, max: 1 },
  lanzaAbordaje: { name: 'Lanza de abordaje', type: 'lanza', icon: 'lanzaDoble', mt: 7, hit: 75, min: 1, max: 2, pierce: true },
  pistolaLaser: { name: 'Pistola láser', type: 'tiro', icon: 'pistola', mt: 4, hit: 90, min: 1, max: 2, tiro: true },
  soplete: { name: 'Soplete de plasma', type: 'hacha', icon: 'soplete', mt: 8, hit: 70, min: 1, max: 1 },
  espada: { name: 'Espada', type: 'espada', icon: 'espada', mt: 5, hit: 90, min: 1, max: 1 },
  garras: { name: 'Garras', type: 'espada', icon: 'garras', mt: 4, hit: 80, min: 1, max: 1 },
  mandibula: { name: 'Mandíbula', type: 'hacha', icon: 'mandibula', mt: 7, hit: 75, min: 1, max: 1 }
};

// espada > hacha > lanza > espada
const BEATS = { espada: 'hacha', hacha: 'lanza', lanza: 'espada' };
export function triangle(wa, wd) {
  if (!wa || !wd) return 0;
  if (BEATS[wa.type] === wd.type) return 1;
  if (BEATS[wd.type] === wa.type) return -1;
  return 0;
}
