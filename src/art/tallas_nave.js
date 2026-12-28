// Las piezas 3D de la campaña de la nave: la tripulación de la Buena Fe, en traje de
// astronauta sobre peana clara, y el enjambre que la aborda, en quitina oscura.
// Cada módulo lo genera tools/tallas/nave.py.

import * as cortador from './tallas/cortador.js';
import * as greta from './tallas/greta.js';
import * as ibarra from './tallas/ibarra.js';
import * as maidana from './tallas/maidana.js';
import * as nico from './tallas/nico.js';
import * as noemi from './tallas/noemi.js';
import * as perforador from './tallas/perforador.js';
import * as quiroga from './tallas/quiroga.js';

// look -> módulo de la pieza.
export const TALLAS_NAVE = { quiroga, ibarra, noemi, greta, maidana, nico, cortador, perforador };
