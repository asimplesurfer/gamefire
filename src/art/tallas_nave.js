// Las piezas 3D de la campaña de la nave: la tripulación de la Candelaria, en traje de
// astronauta sobre peana clara, y el enjambre que la aborda, en quitina oscura.
// Cada módulo lo genera tools/tallas/nave.py (el robot, tools/tallas/robot.py).

import * as amparo from './tallas/amparo.js';
import * as capsula from './tallas/capsula.js';
import * as capsulaFria from './tallas/capsulaFria.js';
import * as clara from './tallas/clara.js';
import * as cortador from './tallas/cortador.js';
import * as dante from './tallas/dante.js';
import * as duarte from './tallas/duarte.js';
import * as greta from './tallas/greta.js';
import * as ibarra from './tallas/ibarra.js';
import * as lucio from './tallas/lucio.js';
import * as maidana from './tallas/maidana.js';
import * as nico from './tallas/nico.js';
import * as noemi from './tallas/noemi.js';
import * as perforador from './tallas/perforador.js';
import * as quiroga from './tallas/quiroga.js';
import * as robles from './tallas/robles.js';
import * as robot from './tallas/robot.js';
import * as roedor from './tallas/roedor.js';
import * as mosquito from './tallas/mosquito.js';
import * as vera from './tallas/vera.js';
import * as veraCasco from './tallas/veraCasco.js';

// look -> módulo de la pieza. capsula es la cápsula de sueño en deshielo (una pieza con
// vida, del lado de la tripulación) y capsulaFria la blindada, que es solo un adorno. Vera
// mira los canteros desde la antesala, a cara descubierta; veraCasco es ella en los capítulos
// que siguen, donde ya no hay plantas que hagan aire. robot es lo que arma quien sale solo al
// casco, con partes del carro de la cosecha.
export const TALLAS_NAVE = { quiroga, ibarra, noemi, greta, maidana, nico, robles, dante, clara, vera, veraCasco, duarte, amparo, lucio, cortador, perforador, roedor, mosquito, robot, capsula, capsulaFria };
