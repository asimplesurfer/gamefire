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
    note: 'Encerrado en la galería. Tira con arco largo por las aspilleras, hasta 8 casillas, y no se mueve.' }
};

export const WEAPONS = {
  sable: { name: 'Sable', type: 'espada', mt: 5, hit: 90, min: 1, max: 1 },
  daga: { name: 'Daga', type: 'espada', mt: 3, hit: 95, min: 1, max: 1 },
  llave: { name: 'Llave de fragua', type: 'hacha', mt: 6, hit: 75, min: 1, max: 1 },
  lanza: { name: 'Lanza', type: 'lanza', mt: 5, hit: 80, min: 1, max: 1 },
  arco: { name: 'Arco', type: 'arco', mt: 4, hit: 80, min: 2, max: 2 },
  arcoLargo: { name: 'Arco largo', type: 'arco', mt: 3, hit: 62, min: 2, max: 8 }
};

// espada > hacha > lanza > espada
const BEATS = { espada: 'hacha', hacha: 'lanza', lanza: 'espada' };
export function triangle(wa, wd) {
  if (!wa || !wd) return 0;
  if (BEATS[wa.type] === wd.type) return 1;
  if (BEATS[wd.type] === wa.type) return -1;
  return 0;
}
