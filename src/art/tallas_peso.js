// Lo que hay de bulto en la nave en corte (Peso muerto): las palancas de acople, los muebles de cada
// sala y el gigante que tiene la popa en la boca. Cada módulo lo genera tools/tallas/peso.py.

import * as palanca from './tallas/palanca.js';
import * as brazo from './tallas/brazo.js';
import * as banco from './tallas/banco.js';
import * as estante from './tallas/estante.js';
import * as camilla from './tallas/camilla.js';
import * as vitrina from './tallas/vitrina.js';
import * as alacena from './tallas/alacena.js';
import * as litera from './tallas/litera.js';
import * as mesa from './tallas/mesa.js';
import * as cocina from './tallas/cocina.js';
import * as consola from './tallas/consola.js';
import * as bultos from './tallas/bultos.js';
import * as fauces from './tallas/fauces.js';
import * as mandibula from './tallas/mandibula.js';
import * as anilloEnorme from './tallas/anilloEnorme.js';

export const TALLAS_PESO = { palanca, brazo, banco, estante, camilla, vitrina, alacena, litera, mesa, cocina, consola, bultos, fauces, mandibula, anilloEnorme };
