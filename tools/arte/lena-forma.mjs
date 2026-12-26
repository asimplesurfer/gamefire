// Lena, dibujada como una lista de piezas (de atrás hacia adelante). Cada estilo
// (papel, grabado, cuaderno...) pinta estas mismas piezas a su manera.
//
// Coordenadas en una caja de 460 x 760 con origen en (90, 10); el suelo está en y = 735.

const f = n => Math.round(n * 10) / 10;

// Curva suave por una lista de puntos. Un punto [x, y, 'c'] es una esquina (punta).
export function curva(pts, cerrada = true) {
  const n = pts.length;
  const P = i => (cerrada ? pts[(i + n) % n] : pts[Math.max(0, Math.min(n - 1, i))]);
  let d = `M${f(pts[0][0])} ${f(pts[0][1])}`;
  for (let i = 0; i < (cerrada ? n : n - 1); i++) {
    const p0 = P(i - 1), p1 = P(i), p2 = P(i + 1), p3 = P(i + 2);
    let c1 = [p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6];
    let c2 = [p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6];
    if (p1[2] === 'c') c1 = [p1[0] + (p2[0] - p1[0]) / 3, p1[1] + (p2[1] - p1[1]) / 3];
    if (p2[2] === 'c') c2 = [p2[0] - (p2[0] - p1[0]) / 3, p2[1] - (p2[1] - p1[1]) / 3];
    d += `C${f(c1[0])} ${f(c1[1])} ${f(c2[0])} ${f(c2[1])} ${f(p2[0])} ${f(p2[1])}`;
  }
  return d + (cerrada ? 'Z' : '');
}
export const poli = pts => 'M' + pts.map(p => `${f(p[0])} ${f(p[1])}`).join('L') + 'Z';
const linea = pts => 'M' + pts.map(p => `${f(p[0])} ${f(p[1])}`).join('L');
const circ = (x, y, r) => `M${f(x - r)} ${f(y)}a${r} ${r} 0 1 0 ${r * 2} 0a${r} ${r} 0 1 0 ${-r * 2} 0Z`;
const elip = (x, y, rx, ry) => `M${f(x - rx)} ${f(y)}a${rx} ${ry} 0 1 0 ${rx * 2} 0a${rx} ${ry} 0 1 0 ${-rx * 2} 0Z`;
// rosa de los vientos de ocho puntas, el emblema de Lena
function rosa(x, y, R, r) {
  const pts = [];
  for (let i = 0; i < 16; i++) {
    const a = (Math.PI * 2 * i) / 16 - Math.PI / 2;
    const rad = i % 2 ? r : i % 4 === 0 ? R : R * 0.62;
    pts.push([x + Math.cos(a) * rad, y + Math.sin(a) * rad]);
  }
  return poli(pts);
}

// Devuelve las piezas. p = { id, d, c (color por papel: 'pelo', 'piel'...), g ('cabeza' | 'cuerpo'),
//   t ('forma' con relleno, 'trazo' solo línea), w (grosor del trazo), s (sin contorno), en (id de la forma que lo recorta) }
export function lena() {
  const P = [];
  const forma = (id, c, d, o = {}) => P.push({ id, c, d, t: 'forma', g: 'cuerpo', ...o });
  const trazo = (id, c, d, w = 3, o = {}) => P.push({ id, c, d, w, t: 'trazo', g: 'cuerpo', ...o });
  const C = { g: 'cabeza' };

  /* ----- detrás de todo ----- */
  forma('coleta', 'pelo', curva([
    [294, 94], [316, 62], [356, 42], [402, 40], [444, 58], [470, 96], [476, 140], [462, 180], [470, 222], [495, 262, 'c'],
    [462, 244], [452, 284, 'c'], [440, 240], [423, 270, 'c'], [428, 220], [440, 180], [446, 142], [432, 104], [402, 84],
    [362, 84], [328, 100], [306, 116]
  ]), C);
  trazo('coleta-luz1', 'peloLuz', curva([[312, 90], [340, 66], [380, 60], [420, 66], [452, 92], [462, 130], [456, 170], [452, 206], [460, 236]], false), 6, C);
  trazo('coleta-som', 'peloSom', curva([[324, 102], [362, 90], [402, 92], [430, 112], [440, 146], [434, 184], [433, 220]], false), 3.5, C);

  // portaplanos a la espalda
  forma('tubo', 'cuero', poli([[306, 318], [340, 196], [372, 205], [338, 327]]));
  forma('tubo-tapa', 'laton', poli([[337, 200], [342, 180], [378, 190], [373, 210]]));
  forma('tubo-plano1', 'papel', poli([[346, 181], [352, 150], [362, 152], [358, 184]]), {});
  forma('tubo-plano2', 'papel', poli([[358, 184], [367, 160], [376, 164], [370, 188]]), {});
  trazo('tubo-aro', 'cueroSom', linea([[318, 278], [351, 288]]), 4);

  // vuelo de la capa, al viento
  forma('capa-vuelo', 'capaSom', curva([
    [286, 252], [330, 264], [386, 302], [434, 292], [470, 332, 'c'], [440, 350], [454, 404, 'c'], [410, 386], [372, 412, 'c'], [336, 372], [300, 350]
  ]));
  trazo('capa-vuelo-ribete', 'laton', curva([[470, 332], [440, 350], [454, 404], [410, 386], [372, 412]], false), 3);

  // melena de atrás, con el mechón largo que le cae sobre el hombro
  forma('melena', 'pelo', curva([
    [250, 64], [212, 78], [189, 114], [182, 164], [187, 214], [178, 268, 'c'], [204, 244], [214, 206],
    [300, 216], [313, 170], [313, 120], [296, 82]
  ]), C);

  /* ----- piernas y botas ----- */
  forma('pierna-i', 'calza', poli([[212, 480], [248, 480], [245, 600], [208, 600]]));
  forma('pierna-d', 'calza', poli([[258, 480], [297, 480], [301, 600], [263, 600]]));
  forma('bota-i', 'cuero', curva([[204, 588, 'c'], [247, 588, 'c'], [250, 640], [245, 690], [241, 722, 'c'], [181, 722, 'c'], [177, 708], [196, 695], [207, 648]]));
  forma('bota-d', 'cuero', curva([[262, 588, 'c'], [305, 588, 'c'], [303, 648], [313, 694], [331, 708], [328, 722, 'c'], [268, 722, 'c'], [263, 690], [259, 640]]));
  forma('vuelta-i', 'cueroLuz', poli([[199, 582], [251, 582], [249, 604], [201, 606]]));
  forma('vuelta-d', 'cueroLuz', poli([[258, 582], [309, 582], [307, 606], [260, 604]]));
  trazo('suela-i', 'tinta', linea([[181, 723], [242, 723]]), 5);
  trazo('suela-d', 'tinta', linea([[268, 723], [329, 723]]), 5);

  /* ----- túnica, correas y cinto ----- */
  forma('tunica', 'tunica', curva([
    [202, 256, 'c'], [298, 256, 'c'], [305, 300], [292, 394], [309, 468], [320, 506, 'c'],
    [282, 498], [246, 513], [216, 500], [187, 509, 'c'], [198, 440], [211, 394], [196, 300]
  ]));
  trazo('tunica-ribete', 'laton', curva([[187, 509], [216, 500], [246, 513], [282, 498], [320, 506]], false), 3);
  trazo('tunica-abertura', 'tunicaLuz', curva([[253, 410], [250, 460], [247, 510]], false), 3);
  forma('bandolera', 'cuero', poli([[288, 256], [304, 264], [216, 394], [203, 382]]));
  forma('cinto', 'cuero', poli([[205, 388], [295, 388], [297, 409], [203, 409]]));
  forma('hebilla', 'laton', poli([[239, 384], [263, 384], [263, 413], [239, 413]]));
  forma('hebilla-hueco', 'tunica', poli([[245, 391], [257, 391], [257, 406], [245, 406]]), { s: true });
  forma('bolsa', 'cueroLuz', curva([[270, 402, 'c'], [307, 402, 'c'], [311, 446], [290, 452], [268, 446]]));
  trazo('bolsa-tapa', 'cueroSom', curva([[270, 418], [289, 428], [308, 418]], false), 3);
  forma('bolsa-boton', 'laton', circ(289, 430, 3.6), { s: true });
  // brújula de bolsillo colgando del cinto
  trazo('brujula-cadena', 'laton', curva([[222, 409], [219, 420], [221, 430]], false), 2);
  forma('brujula', 'laton', circ(221, 441, 11));
  forma('brujula-esfera', 'papel', circ(221, 441, 7), { s: true });
  trazo('brujula-aguja', 'rojo', linea([[217, 445], [225, 437]]), 2.4);

  /* ----- brazo en jarra (derecha de quien mira) ----- */
  forma('brazo-d', 'tunicaLuz', curva([[318, 330], [348, 325], [367, 352], [353, 374], [317, 409, 'c'], [298, 396, 'c'], [330, 360]]));
  forma('mano-d', 'piel', curva([[297, 385], [315, 388], [320, 402], [310, 411], [296, 406]]));
  forma('guante-d', 'cuero', poli([[305, 384], [322, 392], [316, 404], [300, 396]]));

  /* ----- jalón de agrimensora y brazo que lo sostiene ----- */
  forma('jalon', 'papel', poli([[154, 96], [163, 96], [175, 735], [166, 735]]));
  for (let i = 0; i < 6; i++) {
    const y0 = 120 + i * 108, y1 = y0 + 54;
    const xa = y => 154 + ((y - 96) * 12) / 639;
    forma('jalon-banda' + i, 'rojo', poli([[xa(y0), y0], [xa(y0) + 9, y0], [xa(y1) + 9, y1], [xa(y1), y1]]), { s: true });
  }
  trazo('jalon-borde', 'tinta', poli([[154, 96], [163, 96], [175, 735], [166, 735]]), 2.5, { borde: true });
  forma('jalon-punta', 'laton', poli([[165, 712], [176, 712], [173, 742], [169, 742]]));
  forma('mira', 'papel', circ(157, 78, 24));
  forma('mira-q1', 'tinta', `M157 78L157 54A24 24 0 0 1 181 78Z`, { s: true });
  forma('mira-q2', 'tinta', `M157 78L157 102A24 24 0 0 1 133 78Z`, { s: true });
  trazo('mira-aro', 'laton', circ(157, 78, 24), 5, { borde: true });
  forma('mira-eje', 'laton', circ(157, 78, 4.5), { s: true });

  forma('brazo-i', 'tunicaLuz', curva([[170, 328], [198, 338], [191, 380], [186, 412, 'c'], [156, 410, 'c'], [154, 372]]));
  forma('mano-i', 'piel', curva([[150, 405], [185, 405], [189, 421], [183, 435], [154, 435], [147, 420]]));
  forma('guante-i', 'cuero', poli([[151, 398], [187, 400], [186, 412], [150, 411]]));
  trazo('dedos-i', 'pielSom', 'M159 414L159 432M168 414L168 433M177 414L177 432', 2);

  /* ----- esclavina ----- */
  forma('capa', 'capa', curva([
    [228, 242], [190, 262], [172, 305], [165, 346, 'c'], [198, 353], [232, 333], [249, 270, 'c'],
    [268, 333], [302, 353], [341, 345, 'c'], [334, 302], [312, 262], [272, 242], [250, 251]
  ]));
  trazo('capa-ribete', 'laton', curva([[165, 346], [198, 353], [232, 333], [249, 270], [268, 333], [302, 353], [341, 345]], false), 3.5);
  trazo('capa-pliegue1', 'capaSom', curva([[204, 268], [192, 304], [190, 340]], false), 3);
  trazo('capa-pliegue2', 'capaSom', curva([[300, 268], [314, 304], [316, 338]], false), 3);
  forma('cuello-i', 'capa', curva([[220, 250, 'c'], [245, 232, 'c'], [249, 266, 'c'], [228, 264]]));
  forma('cuello-d', 'capa', curva([[280, 250, 'c'], [255, 232, 'c'], [250, 266, 'c'], [272, 264]]));
  // broche: la rosa de los vientos
  forma('broche', 'laton', circ(249.5, 272, 14));
  forma('broche-rosa', 'latonSom', rosa(249.5, 272, 11, 3.2), { s: true });

  /* ----- cabeza ----- */
  forma('cuello', 'pielSom', poli([[237, 212], [264, 212], [266, 240], [250, 250], [235, 240]]), C);
  forma('oreja', 'piel', elip(305, 170, 7, 12), C);
  forma('cara', 'piel', curva([
    [250, 94], [206, 118], [200, 152], [204, 185], [221, 211], [249, 230], [280, 211], [298, 183], [303, 150], [295, 114]
  ]), C);
  forma('rubor-i', 'rubor', elip(215, 190, 10, 5.5), { ...C, s: true, o: 0.55 });
  forma('rubor-d', 'rubor', elip(288, 187, 10, 5.5), { ...C, s: true, o: 0.55 });
  // pendiente con la rosa
  trazo('pendiente-hilo', 'laton', linea([[306, 181], [307, 190]]), 2, C);
  forma('pendiente', 'laton', circ(307.5, 198, 8), C);
  forma('pendiente-rosa', 'latonSom', rosa(307.5, 198, 6, 1.8), { ...C, s: true });

  // ojos: párpados algo caídos, una ceja más alta que la otra
  forma('ojo-i', 'ojo', curva([[211, 167, 'c'], [224, 158], [238, 166, 'c'], [225, 172]]), { ...C, s: true });
  forma('ojo-d', 'ojo', curva([[262, 165, 'c'], [276, 155], [291, 163, 'c'], [278, 170]]), { ...C, s: true });
  forma('iris-i', 'iris', circ(226, 164.5, 6.6), { ...C, s: true, en: 'ojo-i' });
  forma('iris-d', 'iris', circ(278, 162, 6.6), { ...C, s: true, en: 'ojo-d' });
  forma('pupila-i', 'tinta', circ(226.5, 165, 3), { ...C, s: true, en: 'ojo-i' });
  forma('pupila-d', 'tinta', circ(278.5, 162.5, 3), { ...C, s: true, en: 'ojo-d' });
  forma('brillo', 'ojo', circ(229, 162.6, 1.7) + circ(281, 160, 1.7), { ...C, s: true });
  trazo('parpado-i', 'tinta', curva([[207, 168], [213, 161], [225, 157], [239, 165]], false), 3.4, C);
  trazo('parpado-d', 'tinta', curva([[261, 164], [275, 154.5], [288, 158], [296, 160]], false), 3.4, C);
  trazo('ceja-i', 'peloSom', curva([[208, 150], [222, 147], [239, 151]], false), 4.6, C);
  trazo('ceja-d', 'peloSom', curva([[261, 146], [277, 136], [295, 141]], false), 4.6, C);
  trazo('nariz', 'pielSom', curva([[252, 172], [247, 189], [249, 194], [256, 194]], false), 2.8, C);
  trazo('boca', 'boca', curva([[237, 208], [249, 211], [259, 208], [265, 203]], false), 3, C);
  trazo('boca-labio', 'pielSom', linea([[245, 217], [255, 217]]), 2, C);
  // pecas y la mancha de tinta de siempre
  forma('pecas', 'pielSom', [circ(238, 181, 1.3), circ(244, 185, 1.2), circ(262, 180, 1.3), circ(268, 184, 1.2), circ(232, 186, 1.1), circ(273, 179, 1.1)].join(''), { ...C, s: true });
  forma('mancha', 'tunica', curva([[207, 198], [213, 195], [217, 200], [214, 206], [208, 205]]), { ...C, s: true });

  // lápiz detrás de la oreja
  forma('lapiz', 'lapiz', poli([[286, 139], [327, 153], [325, 160], [284, 146]]), C);
  forma('lapiz-punta', 'tinta', poli([[286, 139], [284, 146], [276, 140]]), { ...C, s: true });

  // flequillo partido, con tres mechones que le caen hacia un lado
  forma('flequillo', 'pelo', curva([
    [242, 68], [212, 82], [196, 112], [191, 152, 'c'], [208, 128], [219, 158, 'c'], [232, 126], [248, 150, 'c'],
    [258, 118], [272, 96], [290, 116], [307, 158, 'c'], [313, 124], [303, 92], [276, 72]
  ]), C);
  trazo('flequillo-luz', 'peloLuz', curva([[232, 84], [212, 100], [204, 126]], false), 5, C);
  trazo('flequillo-luz2', 'peloLuz', curva([[282, 86], [298, 104], [304, 126]], false), 4, C);

  // nudo de la coleta, atravesado por un compás de dibujo
  forma('nudo', 'laton', elip(297, 96, 9, 14), C);
  trazo('compas-1', 'laton', linea([[322, 54], [283, 110]]), 3.2, C);
  trazo('compas-2', 'laton', linea([[322, 54], [300, 118]]), 3.2, C);
  forma('compas-eje', 'laton', circ(322, 54, 5.5), C);
  trazo('compas-tornillo', 'latonSom', linea([[322, 44], [322, 49]]), 3, C);

  return P;
}

export const CAJA = { x: 90, y: 10, w: 460, h: 760 };
export const RETRATO = { x: 118, y: 22, w: 400, h: 330 };

// Colores "al natural". Cada estilo puede cambiarlos.
export const NATURAL = {
  pelo: '#2d4a82', peloLuz: '#4c74b4', peloSom: '#1c2f58',
  piel: '#f3cdaa', pielSom: '#d89c78', rubor: '#e9a48f', boca: '#9c4a3e',
  ojo: '#fbf6ea', iris: '#55789c',
  capa: '#f1e5c8', capaSom: '#d5c198',
  tunica: '#2a3352', tunicaLuz: '#3b4872', calza: '#24262f',
  cuero: '#8b5a3c', cueroLuz: '#aa7650', cueroSom: '#5c3824',
  laton: '#cda445', latonSom: '#8f6c22', rojo: '#b8452f', papel: '#f4ecd6', lapiz: '#e0b23c', tinta: '#1f1c24'
};
