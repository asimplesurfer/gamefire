// Pasa los datos del juego (clases, armas, casillas y capítulos) a JSON para el proyecto
// de Godot. Los datos se siguen editando en src/data/ y con el editor de mapas; después
// de cambiarlos:   node tools/godot/datos.mjs

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { CLASSES, WEAPONS, SKILLS } from '../../src/data/classes.js';
import { TERRAIN, MAX_STEP } from '../../src/data/terrain.js';
import { ELENCO } from '../../src/data/elenco.js';
import { LOGROS, TABLEROS } from '../../src/data/logros.js';
import { pizarras } from './pizarras.mjs';
import { chapter1 } from '../../src/data/chapter1.js';
import { nave1 } from '../../src/data/nave1.js';
import { nave2 } from '../../src/data/nave2.js';
import { cosecha } from '../../src/data/cosecha.js';
import { tunel } from '../../src/data/tunel.js';
import { nave3 } from '../../src/data/nave3.js';
import { casco } from '../../src/data/casco.js';
import { helada } from '../../src/data/helada.js';
import { peso } from '../../src/data/peso.js';
import { motin } from '../../src/data/motin.js';

const salida = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../godot/data');
fs.mkdirSync(salida, { recursive: true });
const escribir = (nombre, datos) => {
  fs.writeFileSync(path.join(salida, nombre), JSON.stringify(datos, null, '\t') + '\n');
  console.log(nombre);
};

escribir('classes.json', { classes: CLASSES, weapons: WEAPONS, skills: SKILLS });
escribir('terrain.json', { maxStep: MAX_STEP, terrain: TERRAIN });
escribir('elenco.json', ELENCO);
escribir('logros.json', { ...pizarras(TABLEROS, LOGROS), logros: LOGROS });
escribir('chapter1.json', chapter1);
escribir('chapter_nave1.json', nave1);
escribir('chapter_nave2.json', nave2);
escribir('chapter_cosecha.json', cosecha);
escribir('chapter_tunel.json', tunel);
escribir('chapter_nave3.json', nave3);
escribir('chapter_casco.json', casco);
escribir('chapter_helada.json', helada);
escribir('chapter_peso.json', peso);
escribir('chapter_motin.json', motin);
