// Lo que hay de bulto adentro de la bóveda («Mantener encendido»): la baliza grande con sus aros y sus
// garras, la pasarela, los cajones de la colonia, la mesa del rumbo, el atril y las cuadernas del casco.
// Cada módulo lo genera tools/tallas/boveda.py.

import * as faro from './tallas/faro.js';
import * as aro from './tallas/aro.js';
import * as garra from './tallas/garra.js';
import * as baranda from './tallas/baranda.js';
import * as pila from './tallas/pila.js';
import * as cajonVacio from './tallas/cajonVacio.js';
import * as cajonFalso from './tallas/cajonFalso.js';
import * as mesaRumbo from './tallas/mesaRumbo.js';
import * as placa from './tallas/placa.js';
import * as costilla from './tallas/costilla.js';

export const TALLAS_BOVEDA = { faro, aro, garra, baranda, pila, cajonVacio, cajonFalso, mesaRumbo, placa, costilla };
