// Figuras del mapa. Lena usa su dibujo; el resto se arma por código con un muñeco de
// proporciones parecidas (cabeza grande, cuerpo corto) para que convivan en el mismo mapa.

export const SW = 40, SH = 56, GROUND = 54;
const OUTLINE = '#1b1820';

function shade(hex, f) {
  const n = parseInt(hex.slice(1), 16);
  const ch = v => Math.max(0, Math.min(255, Math.round(v * f)));
  return '#' + [n >> 16, (n >> 8) & 255, n & 255].map(v => ch(v).toString(16).padStart(2, '0')).join('');
}

const LOOKS = {
  cayo: { skin: '#e6b58c', hair: '#7a3b22', hairStyle: 'messy', coat: '#2f5d62', pants: '#6b5a48', boots: '#3a2a20',
    scarf: '#d8c9a3', gear: 'goggles', weapon: 'sword', coatLong: true },
  pia: { skin: '#f0c7a2', hair: '#d9a94f', hairStyle: 'pigtails', coat: '#d9c27a', pants: '#8a6f55', boots: '#4a3526',
    short: true, item: 'satchel', apron: '#efe6cf' },
  urraca: { skin: '#d9a783', hair: '#1c1c24', hairStyle: 'bob', streak: '#e9e6df', coat: '#23263a', pants: '#2c2c36',
    boots: '#15151b', scarf: '#e9e6df', gear: 'hood', hood: '#2a2e48', weapon: 'dagger' },
  civilA: { skin: '#e2b08a', hair: '#5a4334', hairStyle: 'bob', coat: '#7d6a8a', pants: '#5a5048', boots: '#3a2e26',
    gear: 'scarf', scarfHead: '#b9603f', item: 'bundle' },
  civilB: { skin: '#d49f7a', hair: '#3b3028', hairStyle: 'short', coat: '#6f7a5a', pants: '#4f463c', boots: '#30261f',
    gear: 'cap', cap: '#4a4038', item: 'bundle' },
  civilC: { skin: '#edc3a0', hair: '#9a968f', hairStyle: 'short', coat: '#8a6a4a', pants: '#56504a', boots: '#3a2e26',
    gear: 'cap', cap: '#6a5a44', scarf: '#9a3f33' },
  miliA: { skin: '#d9a47c', hair: '#3a2a20', hairStyle: 'short', coat: '#8a8f96', pants: '#4a4138', boots: '#2a2019',
    apron: '#6b4a2f', gear: 'goggles', weapon: 'wrench' },
  miliB: { skin: '#c98f68', hair: '#6a2f1f', hairStyle: 'tail', coat: '#a98f6a', pants: '#3f4650', boots: '#2a2019',
    apron: '#5a4030', gear: 'bandana', bandana: '#3f7f86', weapon: 'hammer' },
  lancero: { skin: '#d9ab86', hair: '#2a2420', hairStyle: 'short', coat: '#8e2f2f', pants: '#3a3238', boots: '#1f1a1c',
    gear: 'helmet', plume: '#e8dcc0', weapon: 'spear', shield: true, trim: true },
  arquero: { skin: '#e0b38e', hair: '#4a3324', hairStyle: 'short', coat: '#8e2f2f', pants: '#4a3f38', boots: '#261e1a',
    gear: 'cap', cap: '#5a2424', weapon: 'bow', trim: true },
  ballestero: { skin: '#cfa07a', hair: '#2a2420', hairStyle: 'short', coat: '#6f2a33', pants: '#3a3238', boots: '#1f1a1c',
    gear: 'goggles', weapon: 'crossbow', trim: true }
};

function doll(o) {
  const c = document.createElement('canvas');
  c.width = SW; c.height = SH;
  const g = c.getContext('2d');
  const R = (col, x, y, w = 1, h = 1) => { g.fillStyle = col; g.fillRect(x, y, w, h); };
  const brass = '#c9a24a', brassHi = '#f0d68a', steel = '#c9d0d8', steelLo = '#8a939d', wood = '#6e5040', leather = '#3d2a1e';

  const legH = o.short ? 5 : 7, torsoH = o.short ? 10 : 12;
  const bootTop = GROUND - 4, legTop = bootTop - legH, torsoTop = legTop - torsoH;
  const faceBot = torsoTop, faceTop = faceBot - 14, ht = faceTop - 4;     // ht: coronilla
  const skinLo = shade(o.skin, 0.82), hairLo = shade(o.hair, 0.7), hairHi = shade(o.hair, 1.25);
  const coatLo = shade(o.coat, 0.72), coatHi = shade(o.coat, 1.18), pantsLo = shade(o.pants, 0.75);

  /* detrás del cuerpo */
  if (o.hairStyle === 'tail') { R(o.hair, 6, ht + 5, 6, 9); R(hairLo, 6, ht + 11, 5, 5); R(o.hair, 7, ht + 15, 3, 3); }
  if (o.item === 'bundle') { R('#b39a72', 5, torsoTop - 2, 9, 11); R('#8f7954', 5, torsoTop + 5, 9, 4); R('#6b5a40', 8, torsoTop - 3, 3, 2); }
  if (o.weapon === 'spear') {
    R(wood, 32, 9, 2, GROUND - 10); R(shade(wood, 0.7), 33, 9, 1, GROUND - 10);
    R(steel, 32, 3, 2, 7); R(steel, 31, 6, 4, 3); R(steelLo, 33, 4, 1, 6); R('#ffffff', 32, 3, 1, 3);
    R(o.plume, 34, 10, 4, 3); R(shade(o.plume, 0.8), 34, 12, 3, 2);
  }
  if (o.weapon === 'bow' || o.weapon === 'crossbow') { R(leather, 25, torsoTop - 3, 4, 10); R(steel, 26, torsoTop - 5, 1, 3); R(steel, 28, torsoTop - 6, 1, 4); }

  /* piernas */
  R(o.pants, 15, legTop, 4, legH); R(o.pants, 21, legTop, 4, legH); R(pantsLo, 18, legTop, 1, legH); R(pantsLo, 24, legTop, 1, legH);
  R(o.boots, 14, bootTop, 5, 4); R(o.boots, 21, bootTop, 5, 4); R(shade(o.boots, 1.5), 14, bootTop, 5, 1); R(shade(o.boots, 1.5), 21, bootTop, 5, 1);

  /* torso */
  R(o.coat, 13, torsoTop, 14, torsoH); R(coatLo, 23, torsoTop + 1, 4, torsoH - 1); R(coatHi, 13, torsoTop, 10, 1);
  if (o.coatLong) { R(o.coat, 13, legTop, 4, 4); R(coatLo, 23, legTop, 4, 4); }
  if (o.apron) { R(o.apron, 16, torsoTop + 3, 8, torsoH - 2); R(shade(o.apron, 0.8), 22, torsoTop + 4, 2, torsoH - 3); R(shade(o.apron, 0.7), 16, torsoTop + 2, 1, 2); R(shade(o.apron, 0.7), 23, torsoTop + 2, 1, 2); }
  if (o.trim) { R(brass, 19, torsoTop + 1, 2, torsoH - 3); R(brassHi, 19, torsoTop + 2, 1, 1); R(brassHi, 19, torsoTop + 6, 1, 1); R(brass, 13, torsoTop, 3, 2); R(brass, 24, torsoTop, 3, 2); }
  R(leather, 13, torsoTop + torsoH - 3, 14, 2); R(brass, 19, torsoTop + torsoH - 3, 2, 2);
  if (o.scarf) { R(o.scarf, 14, torsoTop, 12, 3); R(shade(o.scarf, 0.8), 22, torsoTop + 1, 4, 2); R(o.scarf, 15, torsoTop + 3, 3, 4); }

  /* brazos */
  R(o.coat, 10, torsoTop + 1, 3, 9); R(coatHi, 10, torsoTop + 1, 1, 8); R(o.skin, 10, torsoTop + 10, 3, 2);
  R(coatLo, 27, torsoTop + 1, 3, 9); R(skinLo, 27, torsoTop + 10, 3, 2);
  if (o.item === 'satchel') { R('#7a5236', 8, torsoTop + 6, 7, 7); R('#5a3a26', 8, torsoTop + 11, 7, 2); R('#efe6cf', 11, torsoTop + 7, 1, 4); R('#efe6cf', 10, torsoTop + 8, 3, 2); R(leather, 13, torsoTop, 1, 7); }

  /* escudo */
  if (o.shield) {
    R('#3d444d', 3, torsoTop - 1, 13, 18); R('#59626d', 4, torsoTop, 11, 16); R('#737d89', 4, torsoTop, 5, 9);
    R(brass, 3, torsoTop - 1, 13, 1); R(brass, 3, torsoTop + 16, 13, 1); R(brass, 3, torsoTop - 1, 1, 18); R(shade(brass, 0.7), 15, torsoTop - 1, 1, 18);
    R(o.coat, 4, torsoTop + 6, 11, 3); R(brass, 8, torsoTop + 5, 4, 5); R(brassHi, 8, torsoTop + 5, 2, 2);
  }

  /* cabeza */
  R(o.skin, 12, faceTop, 16, 15); R(skinLo, 26, faceTop + 2, 2, 11); R(skinLo, 13, faceBot - 1, 14, 1);
  g.clearRect(12, faceBot - 1, 2, 2); g.clearRect(26, faceBot - 1, 2, 2); g.clearRect(12, faceBot, 16, 1);
  R(skinLo, 14, faceBot, 12, 1);
  R('#1d2140', 16, faceTop + 6, 2, 3); R('#1d2140', 22, faceTop + 6, 2, 3); R('#ffffff', 16, faceTop + 6, 1, 1); R('#ffffff', 22, faceTop + 6, 1, 1);
  R(shade(o.skin, 0.7), 19, faceTop + 11, 3, 1); R('#e79a8a', 13, faceTop + 9, 2, 1); R('#e79a8a', 25, faceTop + 9, 2, 1);

  /* pelo */
  R(o.hair, 12, ht, 16, 3); R(o.hair, 11, ht + 2, 18, 6); R(hairHi, 14, ht + 1, 7, 1); R(hairLo, 24, ht + 3, 5, 5);
  R(o.hair, 11, ht + 8, 2, 5); R(hairLo, 27, ht + 8, 2, 5);
  R(o.hair, 13, ht + 8, 3, 2); R(o.hair, 18, ht + 8, 2, 1); R(o.hair, 23, ht + 8, 4, 2);
  if (o.hairStyle === 'messy') { R(o.hair, 14, ht - 2, 2, 2); R(o.hair, 19, ht - 1, 3, 1); R(o.hair, 24, ht - 1, 2, 1); R(o.hair, 10, ht + 4, 1, 3); R(o.hair, 29, ht + 3, 1, 3); }
  if (o.hairStyle === 'bob') { R(o.hair, 10, ht + 4, 3, 13); R(hairLo, 27, ht + 4, 3, 13); R(hairLo, 10, ht + 14, 3, 3); }
  if (o.hairStyle === 'pigtails') { R(o.hair, 7, ht + 9, 4, 9); R(hairLo, 7, ht + 15, 4, 3); R(o.hair, 29, ht + 9, 4, 9); R(hairLo, 29, ht + 13, 4, 5); R('#b9453a', 9, ht + 8, 2, 2); R('#b9453a', 29, ht + 8, 2, 2); }
  if (o.streak) { R(o.streak, 15, ht + 1, 2, 8); R(o.streak, 14, ht + 6, 2, 3); }

  /* en la cabeza */
  if (o.gear === 'goggles') {
    R(leather, 11, ht + 4, 18, 2);
    for (const gx of [13, 22]) { R(shade(brass, 0.7), gx, ht + 2, 6, 6); R(brass, gx, ht + 2, 5, 5); R('#7fc4c0', gx + 1, ht + 3, 3, 3); R('#d7f2ee', gx + 1, ht + 3, 1, 1); }
  }
  if (o.gear === 'cap') { R(o.cap, 11, ht - 1, 18, 6); R(shade(o.cap, 1.3), 12, ht - 1, 12, 1); R(shade(o.cap, 0.7), 11, ht + 4, 18, 1); R(shade(o.cap, 0.8), 20, ht + 5, 11, 2); }
  if (o.gear === 'scarf') { R(o.scarfHead, 11, ht - 1, 18, 7); R(shade(o.scarfHead, 1.2), 13, ht - 1, 10, 1); R(shade(o.scarfHead, 0.75), 24, ht, 5, 6); R(o.scarfHead, 10, ht + 5, 3, 9); R(shade(o.scarfHead, 0.75), 27, ht + 5, 3, 9); }
  if (o.gear === 'bandana') { R(o.bandana, 11, ht + 2, 18, 4); R(shade(o.bandana, 1.25), 12, ht + 2, 10, 1); R(o.bandana, 8, ht + 4, 3, 2); R(shade(o.bandana, 0.75), 7, ht + 6, 3, 3); }
  if (o.gear === 'hood') { R(o.hood, 10, ht - 2, 20, 6); R(o.hood, 9, ht + 2, 4, 15); R(shade(o.hood, 0.7), 27, ht + 2, 4, 15); R(shade(o.hood, 1.3), 12, ht - 2, 12, 1); R(o.hood, 13, ht - 3, 14, 1); }
  if (o.gear === 'helmet') {
    R(shade(brass, 0.65), 10, ht - 2, 20, 10); R(brass, 10, ht - 2, 16, 9); R(brassHi, 12, ht - 1, 7, 2);
    R(shade(brass, 0.65), 8, ht + 7, 24, 2); R(brass, 8, ht + 7, 20, 1);
    R(shade(brass, 0.65), 10, ht + 9, 2, 5); R(shade(brass, 0.65), 28, ht + 9, 2, 5);
    R(o.plume, 18, ht - 7, 4, 5); R(shade(o.plume, 0.8), 21, ht - 6, 2, 4); R(shade(brass, 0.65), 18, ht - 3, 4, 1);
  }

  /* arma en la mano */
  if (o.weapon === 'sword') {
    R(steel, 31, torsoTop - 8, 2, 17); R(steelLo, 32, torsoTop - 7, 1, 16); R('#ffffff', 31, torsoTop - 8, 1, 4);
    R(brass, 29, torsoTop + 9, 6, 2); R(leather, 31, torsoTop + 11, 2, 3); R(o.skin, 28, torsoTop + 10, 3, 2);
  }
  if (o.weapon === 'dagger') { R(steel, 31, torsoTop + 3, 2, 7); R('#ffffff', 31, torsoTop + 3, 1, 3); R(brass, 30, torsoTop + 10, 4, 1); R(leather, 31, torsoTop + 11, 2, 2); }
  if (o.weapon === 'wrench') {
    R(steelLo, 31, torsoTop - 4, 3, 17); R(steel, 31, torsoTop - 4, 2, 17);
    R(steelLo, 28, torsoTop - 11, 9, 8); R(steel, 28, torsoTop - 11, 8, 7); g.clearRect(31, torsoTop - 11, 3, 4); R('#ffffff', 28, torsoTop - 11, 2, 1); R('#ffffff', 35, torsoTop - 11, 1, 1);
  }
  if (o.weapon === 'hammer') {
    R(wood, 31, torsoTop - 3, 2, 16); R(shade(wood, 0.7), 32, torsoTop - 3, 1, 16);
    R('#3d444d', 27, torsoTop - 10, 11, 8); R('#69727c', 27, torsoTop - 10, 10, 6); R('#9aa3ad', 27, torsoTop - 10, 10, 1); R(brass, 31, torsoTop - 3, 2, 1);
  }
  if (o.weapon === 'bow') {
    R(wood, 6, torsoTop - 6, 2, 4); R(wood, 4, torsoTop - 2, 2, 6); R(wood, 3, torsoTop + 4, 2, 5); R(wood, 4, torsoTop + 9, 2, 6); R(wood, 6, torsoTop + 15, 2, 4);
    R('#e9e2cf', 8, torsoTop - 5, 1, 23);
  }
  if (o.weapon === 'crossbow') {
    R(wood, 3, torsoTop + 5, 12, 3); R(shade(wood, 0.7), 3, torsoTop + 7, 12, 1);
    R(steelLo, 2, torsoTop, 2, 13); R(steel, 2, torsoTop, 1, 13); R(steel, 4, torsoTop - 1, 2, 2); R(steel, 4, torsoTop + 12, 2, 2);
    R('#e9e2cf', 6, torsoTop + 1, 1, 11); R(brass, 9, torsoTop + 4, 2, 5);
  }

  outline(g);
  return c;
}

// Contorno oscuro de un píxel alrededor de todo lo dibujado.
function outline(g) {
  const img = g.getImageData(0, 0, SW, SH), d = img.data, src = new Uint8Array(SW * SH);
  for (let i = 0; i < SW * SH; i++) src[i] = d[i * 4 + 3] > 0 ? 1 : 0;
  g.fillStyle = OUTLINE;
  for (let y = 0; y < SH; y++) for (let x = 0; x < SW; x++) {
    if (src[y * SW + x]) continue;
    const near = (x > 0 && src[y * SW + x - 1]) || (x < SW - 1 && src[y * SW + x + 1]) || (y > 0 && src[(y - 1) * SW + x]) || (y < SH - 1 && src[(y + 1) * SW + x]);
    if (near) g.fillRect(x, y, 1, 1);
  }
}

function recolor(src, fn) {
  const c = document.createElement('canvas');
  c.width = src.width; c.height = src.height;
  const g = c.getContext('2d');
  g.drawImage(src, 0, 0);
  const img = g.getImageData(0, 0, c.width, c.height), d = img.data;
  for (let i = 0; i < d.length; i += 4) if (d[i + 3]) fn(d, i);
  g.putImageData(img, 0, 0);
  return c;
}

// Devuelve, para cada aspecto, tres lienzos: normal, apagado (ya actuó) y blanco (golpe).
export function buildSprites(lenaImage) {
  const out = {};
  const add = (look, canvas) => {
    out[look] = {
      base: canvas,
      done: recolor(canvas, (d, i) => { const v = d[i] * 0.3 + d[i + 1] * 0.5 + d[i + 2] * 0.2; d[i] = v * 0.62 + 18; d[i + 1] = v * 0.62 + 18; d[i + 2] = v * 0.66 + 22; }),
      flash: recolor(canvas, (d, i) => { d[i] = d[i + 1] = d[i + 2] = 255; })
    };
  };
  for (const look in LOOKS) add(look, doll(LOOKS[look]));
  const c = document.createElement('canvas');
  c.width = SW; c.height = SH;
  c.getContext('2d').drawImage(lenaImage, Math.round((SW - lenaImage.width) / 2), GROUND - lenaImage.height);
  add('lena', c);
  return out;
}
