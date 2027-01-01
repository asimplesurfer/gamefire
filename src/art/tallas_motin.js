// Lo que hay de bulto en «Mantener encendido»: la puerta de la bóveda, el timón, la mesa y
// las dos cosas que abren la puerta. Cada módulo lo genera tools/tallas/motin.py.

import * as bovedaMarco from './tallas/bovedaMarco.js';
import * as bovedaIzq from './tallas/bovedaIzq.js';
import * as bovedaDer from './tallas/bovedaDer.js';
import * as timon from './tallas/timon.js';
import * as mesaGrande from './tallas/mesaGrande.js';
import * as tarjeta from './tallas/tarjeta.js';
import * as llave from './tallas/llave.js';

export const TALLAS_MOTIN = { bovedaMarco, bovedaIzq, bovedaDer, timon, mesaGrande, tarjeta, llave };
