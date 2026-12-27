// El elenco del capítulo 1 en miniatura de origami.
//
// Lena es la figura dibujada a mano (lena.js). El resto es PROVISORIO: sale de las
// mismas capas de Lena, cambiando los papeles y sumando peinado, sombrero y lo que cada
// uno lleva en la mano, para que el mapa entero hable el mismo idioma hasta que cada
// personaje tenga su diseño propio.

import { lena } from './lena.js';
import { PAPELES } from './origami.js';

const hex = c => [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16));
const aHex = v => '#' + v.map(n => Math.max(0, Math.min(255, Math.round(n))).toString(16).padStart(2, '0')).join('');
const mezcla = (a, b, t) => aHex(hex(a).map((v, i) => v + (hex(b)[i] - v) * t));

// Los seis tonos de un papel (de -3 a 2) a partir de su color de base.
export const rampa = base => [
  mezcla(base, '#0c0d18', 0.64), mezcla(base, '#0c0d18', 0.46), mezcla(base, '#10111e', 0.25),
  base, mezcla(base, '#fff3df', 0.2), mezcla(base, '#fff6e6', 0.4)
];
const canto = base => mezcla(base, '#0a0b14', 0.7);

// Un color suelto de Lena, llevado al papel y al tono que más se le parecen.
const cache = new Map();
function clasificar(color) {
  if (!cache.has(color)) {
    const [r, g, b] = hex(color);
    let best = null, dist = Infinity;
    for (const papel of ['navy', 'crema', 'oro', 'gris', 'piel']) {
      PAPELES[papel].forEach((c, i) => {
        const [R, G, B] = hex(c), d = (R - r) ** 2 + (G - g) ** 2 + (B - b) ** 2;
        if (d < dist) { dist = d; best = [papel, i - 3]; }
      });
    }
    cache.set(color, best);
  }
  return cache.get(color);
}

// Copia de una capa con los papeles cambiados: mapa dice a qué papel pasa cada uno.
function tenir(capa, mapa, cantoNuevo) {
  return {
    ...capa,
    canto: cantoNuevo === undefined ? capa.canto : cantoNuevo,
    caras: capa.caras.map(([p, t, pts, op]) => {
      let papel = p, tn = t;
      if (p[0] === '#') {
        const [cp, ct] = clasificar(p);
        if (mapa[cp]) { papel = cp; tn = ct; }
      }
      const nuevo = mapa[papel] || papel;
      return op ? [nuevo, tn, pts, op] : [nuevo, tn, pts];
    })
  };
}

const L = Object.fromEntries(lena.capas.map(c => [c.id, c]));

// El costado de la cabeza, que en Lena viene dentro de la capa de la coleta.
const iNuca = L.coleta.caras.findIndex(c => c[2].startsWith('130,119 174,144 141,138'));
const NUCA = { id: 'nuca', canto: '#0c0f1a', caras: [
  ['navy', -1.6, '128,160 150,206 152,224 170,236 150,244 132,214'],
  ...L.coleta.caras.slice(iNuca, iNuca + 5)
] };

// El pelo de Lena sin los mechones largos que le caen a los costados.
const LARGOS = ['172,199 184,193 197,262', '184,193 196,186 197,262', '291,200 298,197 304,221 299,263 294,285 291,240', '304,221 315,263 294,285 299,263'];
const PELO_CORTO = { ...L.pelo, caras: L.pelo.caras.filter(c => !LARGOS.includes(c[2])) };

// Las piernas sin la sombra que les hace la cola de la capa.
const SIN_SOMBRA = { ...L.piernas, caras: L.piernas.caras.filter(c => c[2] !== '93,449 134,483 145,474 136,502') };

/* ---------- papeles comunes ---------- */

const ACERO = rampa('#98a3af'), MADERA = rampa('#8a6646'), CUERO = rampa('#73503a'), ROJO = rampa('#a83a35');
const HIERRO = rampa('#5c6470'), LINO = rampa('#d9c9a8'), VIDRIO = rampa('#3f6d7d');

/* ---------- peinados y sombreros ---------- */

const sombreros = {
  // morrión de la Guardia: copa en facetas, ala ancha y penacho
  casco: () => ({ id: 'casco', canto: '#161a24', caras: [
    ['acero', 0.5, '152,112 168,76 190,56 196,108', { g: [200, 0.5] }],
    ['acero', 1.6, '196,108 190,56 238,32 230,106', { g: [215, 0.6] }],
    ['acero', 0.4, '230,106 238,32 288,52 300,104', { g: [300, 0.6] }],
    ['acero', -1.1, '300,104 288,52 322,84 328,106', { g: [330, 0.6] }],
    ['acero', 1.2, '114,132 152,108 328,102 347,134 320,128 150,134', { g: [250, 0.5] }],
    ['acero', -1.6, '114,132 150,134 320,128 347,134 324,153 146,159', { g: [90, 0.6] }],
    ['penacho', 1.2, '226,36 246,-8 250,38', { g: [200, 0.5] }],
    ['penacho', -0.4, '250,38 246,-8 268,42']
  ] }),
  // gorra chata con visera
  gorra: () => ({ id: 'gorra', canto: '#15131a', caras: [
    ['gorra', 1.1, '130,122 150,84 208,58 228,102 172,114', { g: [215, 0.6] }],
    ['gorra', 0.2, '208,58 268,56 318,84 300,106 228,102', { g: [280, 0.6] }],
    ['gorra', -1.0, '318,84 336,120 300,106'],
    ['gorra', -1.7, '130,122 172,114 228,102 300,106 336,120 326,130 298,118 228,114 174,126 136,134', { g: [90, 0.5] }],
    ['gorra', -0.6, '288,116 334,120 349,146 302,138', { g: [300, 0.6] }]
  ] }),
  // capucha: cubre todo el pelo y rodea la cara
  capucha: () => ({ id: 'capucha', canto: '#0c0d16', caras: [
    ['capucha', 1.3, '112,124 150,66 214,34 236,139 214,158 174,144', { g: [215, 0.7] }],
    ['capucha', 0.1, '112,124 174,144 214,158 196,186 150,214 118,186', { g: [170, 0.6] }],
    ['capucha', -1.2, '118,186 150,214 196,186 193,240 146,244', { g: [120, 0.6] }],
    ['capucha', 0.5, '214,34 282,52 330,104 277,141 236,139', { g: [300, 0.7] }],
    ['capucha', -1.0, '330,104 344,172 322,230 300,216 298,172 277,141', { g: [20, 0.7] }],
    ['capucha', -2.2, '214,34 236,139 228,139', { s: true }]
  ] }),
  // pañuelo atado bajo el mentón
  panuelo: () => ({ id: 'panuelo', canto: '#2a1410', caras: [
    ['capucha', 1.3, '118,128 152,74 214,46 236,139 214,158 174,144', { g: [215, 0.7] }],
    ['capucha', 0.1, '118,128 174,144 214,158 196,186 156,212 124,184', { g: [170, 0.6] }],
    ['capucha', -1.2, '124,184 156,212 196,186 196,246 160,236', { g: [120, 0.6] }],
    ['capucha', 0.5, '214,46 280,60 326,108 277,141 236,139', { g: [300, 0.7] }],
    ['capucha', -1.0, '326,108 338,170 318,224 300,214 298,172 277,141', { g: [20, 0.7] }],
    ['capucha', 0.7, '226,254 250,246 270,256 256,272 236,270'],
    ['capucha', -0.7, '236,270 256,272 262,300 240,292']
  ] }),
  // antiparras de latón subidas a la frente
  antiparras: () => ({ id: 'antiparras', canto: '#1a120c', caras: [
    ['cuero', -1.4, '148,128 214,100 300,100 332,128 328,142 298,116 216,114 154,144'],
    ['oro', 1.2, '214,96 232,86 252,92 258,110 244,124 222,122', { g: [215, 0.6] }],
    ['vidrio', -0.4, '222,100 234,94 248,98 251,110 242,117 226,116'],
    ['vidrio', 1.6, '224,101 234,96 240,98 228,108', { s: true }],
    ['oro', 0.5, '270,98 286,90 304,96 308,112 296,124 276,122', { g: [215, 0.6] }],
    ['vidrio', -0.8, '277,102 287,97 299,101 301,111 293,118 280,117'],
    ['vidrio', 1.4, '279,103 287,99 292,101 282,109', { s: true }]
  ] }),
  // vincha anudada en la nuca
  vincha: () => ({ id: 'vincha', canto: '#10202a', caras: [
    ['vincha', 0.9, '134,128 190,98 196,116 140,146', { g: [215, 0.5] }],
    ['vincha', 0.1, '190,98 300,96 298,114 196,116'],
    ['vincha', -1.0, '300,96 336,128 334,146 298,114'],
    ['vincha', 0.4, '136,132 98,138 108,160 140,146'],
    ['vincha', -0.9, '120,150 100,190 124,184 138,150']
  ] }),
  // mechones parados
  mechones: () => ({ id: 'mechones', canto: '#10131f', caras: [
    ['navy', 1.5, '166,98 180,42 214,76', { g: [215, 0.5] }],
    ['navy', 0.6, '204,74 238,22 258,68'],
    ['navy', 1.2, '250,68 298,36 292,88', { g: [300, 0.5] }],
    ['navy', -0.5, '288,86 340,82 320,120']
  ] }),
  // dos coletas cortas, atadas con cinta
  coletas: () => ({ id: 'coletas', canto: '#10131f', caras: [
    ['navy', 0.9, '142,150 98,174 110,214 150,192', { g: [215, 0.6] }],
    ['navy', -0.6, '98,174 82,238 124,224 110,214'],
    ['oro', 0.8, '128,156 144,148 152,168 136,176'],
    ['navy', 0.2, '320,150 349,194 330,208 312,186'],
    ['navy', -1.1, '349,194 348,246 322,230 330,208'],
    ['oro', 0.2, '312,154 328,150 334,168 318,174']
  ] })
};

/* ---------- lo que llevan ---------- */

const equipo = {
  lanza: () => ({ id: 'lanza', pos: 'detras', canto: '#15131a', caras: [
    ['madera', 0.6, '122,530 128,530 151,-30 146,-30', { g: [180, 0.4] }],
    ['madera', -1.0, '128,530 134,530 156,-30 151,-30'],
    ['acero', 1.5, '151,-28 136,-52 153,-106', { g: [215, 0.6] }],
    ['acero', -0.8, '151,-28 153,-106 167,-50'],
    ['penacho', 0.6, '156,-24 198,-8 160,14', { g: [20, 0.6] }],
    ['penacho', -0.9, '160,14 198,-8 176,26']
  ] }),
  escudo: () => ({ id: 'escudo', pos: 'frente', canto: '#1a0d0c', caras: [
    ['escudo', 1.5, '196,330 252,392 190,402', { g: [215, 0.6] }],
    ['escudo', 0.8, '196,330 300,326 252,392', { g: [270, 0.6] }],
    ['escudo', -0.2, '300,326 318,394 252,392'],
    ['escudo', -1.3, '318,394 262,488 252,392', { g: [40, 0.6] }],
    ['escudo', -0.4, '190,402 252,392 262,488', { g: [120, 0.6] }],
    ['oro', 1.4, '236,378 252,370 268,378 268,396 252,392 236,396', { g: [215, 0.6] }],
    ['oro', -0.6, '236,396 252,392 268,396 268,408 252,416 236,408']
  ] }),
  arco: () => ({ id: 'arco', pos: 'mano', canto: '#1c120c', caras: [
    ['lino', 0.4, '166,266 168,266 166,522 164,522'],
    ['madera', 1.2, '160,262 170,266 140,330 130,326', { g: [215, 0.5] }],
    ['madera', 0.2, '130,326 140,330 138,400 126,400'],
    ['madera', -0.6, '126,400 138,400 142,470 132,474'],
    ['madera', -1.4, '132,474 142,470 168,522 158,526']
  ] }),
  arcoLargo: () => ({ id: 'arco', pos: 'mano', canto: '#1c120c', caras: [
    ['lino', 0.4, '170,162 172,162 168,530 166,530'],
    ['madera', 1.3, '164,158 176,162 136,262 124,258', { g: [215, 0.5] }],
    ['madera', 0.3, '124,258 136,262 130,400 116,400'],
    ['madera', -0.7, '116,400 130,400 142,476 130,480'],
    ['madera', -1.5, '130,480 142,476 172,530 160,534']
  ] }),
  carcaj: () => ({ id: 'carcaj', pos: 'detras', canto: '#1c120c', caras: [
    ['cuero', 0.3, '286,286 316,270 334,356 306,368', { g: [215, 0.6] }],
    ['cuero', -1.2, '316,270 326,274 344,354 334,356'],
    ['lino', 1, '292,282 290,250 300,246 304,276'],
    ['penacho', 0.4, '304,276 304,244 314,242 316,270']
  ] }),
  sable: () => ({ id: 'sable', pos: 'frente', canto: '#161a24', caras: [
    ['acero', 1.7, '168,392 176,398 84,240 76,232', { g: [215, 0.5] }],
    ['acero', -0.2, '176,398 184,402 90,246 84,240'],
    ['oro', 1.1, '156,402 190,384 196,394 164,412', { g: [215, 0.6] }],
    ['cuero', -0.8, '170,402 184,396 196,418 182,424']
  ] }),
  daga: () => ({ id: 'daga', pos: 'frente', canto: '#161a24', caras: [
    ['acero', 1.6, '168,410 176,406 150,474 144,470', { g: [215, 0.5] }],
    ['acero', -0.3, '176,406 184,410 152,478 150,474'],
    ['oro', 0.9, '158,402 192,398 194,408 160,412'],
    ['cuero', -0.8, '172,382 184,380 186,400 174,402']
  ] }),
  llave: () => ({ id: 'llave', pos: 'frente', canto: '#12151d', caras: [
    ['hierro', 0.9, '166,394 176,400 116,276 106,270', { g: [215, 0.5] }],
    ['hierro', -0.6, '176,400 186,404 124,280 116,276'],
    ['hierro', 1.4, '96,278 124,266 132,240 112,246 106,262 88,258', { g: [215, 0.6] }],
    ['hierro', 0.2, '124,266 140,252 150,222 132,216 126,232 132,240'],
    ['hierro', -1.0, '88,258 106,262 96,278 80,272']
  ] }),
  martillo: () => ({ id: 'martillo', pos: 'frente', canto: '#12151d', caras: [
    ['madera', 0.8, '166,394 176,400 120,280 110,274', { g: [215, 0.5] }],
    ['madera', -0.7, '176,400 186,404 128,284 120,280'],
    ['hierro', 1.5, '80,254 134,224 146,246 92,278', { g: [215, 0.6] }],
    ['hierro', -0.4, '92,278 146,246 152,262 100,294'],
    ['hierro', -1.3, '134,224 146,220 160,244 152,262 146,246']
  ] }),
  atado: () => ({ id: 'atado', pos: 'detras', canto: '#2a2118', caras: [
    ['lino', 1.2, '84,318 128,286 162,300 132,352', { g: [215, 0.6] }],
    ['lino', 0.1, '84,318 132,352 124,414 86,396 74,350'],
    ['lino', -1.0, '132,352 162,300 176,356 160,410 124,414', { g: [20, 0.6] }],
    ['lino', -1.8, '120,290 132,270 148,276 142,296']
  ] }),
  morral: () => ({ id: 'morral', pos: 'frente', canto: '#1c120c', caras: [
    ['cuero', -0.4, '232,308 244,306 300,424 290,430'],
    ['cuero', 0.9, '262,418 320,412 326,444 266,450', { g: [215, 0.5] }],
    ['cuero', -0.5, '266,450 326,444 322,478 270,482'],
    ['lino', 1.2, '288,424 300,423 301,433 311,432 312,442 302,443 303,453 291,454 290,444 280,445 279,435 289,434']
  ] })
};

/* ---------- armar una figura ---------- */

// d: { nombre, alto, capa (lleva capa), pelo ('corto' | 'largo' | null), sombrero, equipo: [],
//      papeles: { pelo, tela, sobre, ribete, botas, capa, cuello, piel, iris, … } }
function figura(d) {
  const P = d.papeles, extra = (d.equipo || []).map(n => equipo[n]());
  const en = pos => extra.filter(c => c.pos === pos).map(({ pos: _, ...c }) => c);
  const cuerpo = { gris: 'tela', crema: 'sobre', oro: 'ribete' };
  const capas = [
    ...en('detras'),
    tenir(NUCA, { navy: 'pelo' }),
    tenir(d.capa ? L.piernas : SIN_SOMBRA, { gris: 'botas', oro: 'ribete' }),
    tenir(L.tunica, cuerpo),
    ...en('mano'),
    tenir(L.brazo, { oro: 'ribete' }),
    ...(d.capa ? [
      tenir(L['capa-izq'], { crema: 'capa', oro: 'ribete' }, canto(P.capa[3])),
      tenir(L['capa-der'], { crema: 'capa', oro: 'ribete' }, canto(P.capa[3]))
    ] : []),
    tenir(L.cuello, { crema: 'cuello' }, canto(P.cuello[3])),
    L.cara, L.ojos,
    ...(d.pelo ? [tenir(d.pelo === 'largo' ? L.pelo : PELO_CORTO, { navy: 'pelo' })] : []),
    ...(d.sombrero || []).map(n => tenir(sombreros[n](), { navy: 'pelo' })),
    ...en('frente')
  ];
  const lanza = (d.equipo || []).includes('lanza');
  return {
    nombre: d.nombre,
    caja: lanza ? [0, -112, 350, 662] : [0, 0, 350, 550],
    alto: d.alto || 1.42,
    papeles: { acero: ACERO, madera: MADERA, cuero: CUERO, hierro: HIERRO, lino: LINO, vidrio: VIDRIO, rojo: ROJO, penacho: LINO, ...P },
    capas
  };
}

const GUARDIA = { tela: rampa('#963531'), sobre: rampa('#e2d3b6'), ribete: PAPELES.oro, botas: rampa('#3a3238'), cuello: rampa('#d8c8ac'), capa: rampa('#963531'), escudo: rampa('#a83a35') };

export const ELENCO = {
  lena: { ...lena, alto: 1.42 },

  cayo: figura({ nombre: 'Cayo', capa: true, pelo: 'corto', sombrero: ['mechones', 'antiparras'], equipo: ['sable'],
    papeles: { pelo: rampa('#8a4a2c'), tela: rampa('#4a4038'), sobre: rampa('#c9b58c'), ribete: PAPELES.oro, botas: rampa('#3a2a22'), capa: rampa('#2f6a70'), cuello: rampa('#e0d2b2'), iris: rampa('#4a7a5a') } }),

  pia: figura({ nombre: 'Pía', alto: 1.16, pelo: 'corto', sombrero: ['coletas'], equipo: ['morral'],
    papeles: { pelo: rampa('#d8a84e'), tela: rampa('#c9a84e'), sobre: rampa('#efe6cf'), ribete: rampa('#8a6a44'), botas: rampa('#5a4030'), capa: LINO, cuello: rampa('#efe6cf'), iris: rampa('#5a7a9a') } }),

  urraca: figura({ nombre: 'Urraca', capa: true, pelo: null, sombrero: ['capucha'], equipo: ['daga'],
    papeles: { pelo: rampa('#1c1c26'), capucha: rampa('#262a44'), tela: rampa('#22232e'), sobre: rampa('#e9e6df'), ribete: rampa('#3f8a8a'), botas: rampa('#17171d'), capa: rampa('#262a44'), cuello: rampa('#e9e6df'), iris: rampa('#3f8a8a') } }),

  civilA: figura({ nombre: 'Vecina', pelo: null, sombrero: ['panuelo'], equipo: ['atado'],
    papeles: { pelo: rampa('#5a4334'), capucha: rampa('#b9603f'), tela: rampa('#7d6a8a'), sobre: rampa('#b9a6b8'), ribete: rampa('#6e5a48'), botas: rampa('#3a2e26'), capa: LINO, cuello: rampa('#cdbfae'), iris: rampa('#5a4334') } }),

  civilB: figura({ nombre: 'Vecino', pelo: 'corto', sombrero: ['gorra'], equipo: ['atado'],
    papeles: { pelo: rampa('#3b3028'), gorra: rampa('#4a4038'), tela: rampa('#6f7a5a'), sobre: rampa('#a8a888'), ribete: rampa('#5a4a38'), botas: rampa('#30261f'), capa: LINO, cuello: rampa('#bfb59a'), iris: rampa('#3b3028') } }),

  civilC: figura({ nombre: 'Vecino', pelo: 'corto', sombrero: ['gorra'],
    papeles: { pelo: rampa('#a8a49c'), gorra: rampa('#6a5a44'), tela: rampa('#8a6a4a'), sobre: rampa('#b89a72'), ribete: rampa('#5a4a38'), botas: rampa('#3a2e26'), capa: LINO, cuello: rampa('#a0443a'), iris: rampa('#4a5a6a') } }),

  miliA: figura({ nombre: 'Miliciano', pelo: 'corto', sombrero: ['antiparras'], equipo: ['llave'],
    papeles: { pelo: rampa('#3a2a20'), tela: rampa('#7f8791'), sobre: rampa('#73503a'), ribete: rampa('#4a3628'), botas: rampa('#2a2019'), capa: LINO, cuello: rampa('#9aa0a6'), iris: rampa('#3a2a20') } }),

  miliB: figura({ nombre: 'Miliciana', pelo: 'largo', sombrero: ['vincha'], equipo: ['martillo'],
    papeles: { pelo: rampa('#7a3524'), vincha: rampa('#3f7f86'), tela: rampa('#a98f6a'), sobre: rampa('#644636'), ribete: rampa('#4a3628'), botas: rampa('#2a2019'), capa: LINO, cuello: rampa('#c9b592'), iris: rampa('#3f6a5a') } }),

  lancero: figura({ nombre: 'Lancero', pelo: 'corto', sombrero: ['casco'], equipo: ['lanza', 'escudo'],
    papeles: { ...GUARDIA, pelo: rampa('#2a2420'), iris: rampa('#3a3028') } }),

  arquero: figura({ nombre: 'Arquero', pelo: 'corto', sombrero: ['gorra'], equipo: ['carcaj', 'arco'],
    papeles: { ...GUARDIA, pelo: rampa('#4a3324'), gorra: rampa('#7a2a28'), iris: rampa('#4a3324') } }),

  arqueroGaleria: figura({ nombre: 'Arquero de galería', pelo: null, sombrero: ['capucha'], equipo: ['carcaj', 'arcoLargo'],
    papeles: { ...GUARDIA, tela: rampa('#6f2a33'), capucha: rampa('#5a2229'), pelo: rampa('#2a2420'), iris: rampa('#3a3028') } })
};
