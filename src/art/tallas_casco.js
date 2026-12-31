// El casco de la nave por fuera (El mismo cable): la isla de chapa entera, la grieta de la
// bodega abierta y soldada (y la placa sana, antes de abrirse), y el boquete de una sala perdida. Traen el sol horneado. Cada
// módulo lo genera tools/tallas/casco.py a partir de src/data/casco.map.js.

import * as casco from './tallas/casco.js';
import * as grietaCasco from './tallas/grietaCasco.js';
import * as grietaSoldada from './tallas/grietaSoldada.js';
import * as chapaCasco from './tallas/chapaCasco.js';
import * as boquete from './tallas/boquete.js';

export const TALLAS_CASCO = { casco, grietaCasco, grietaSoldada, chapaCasco, boquete };
