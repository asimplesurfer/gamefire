// Figuras de origami: cada personaje es una lista de capas, y cada capa una lista de
// caras planas (polígonos). Una cara dice de qué papel es y qué tono le da la luz
// según hacia dónde mira el pliegue. Acá se pintan: tono con un degradé leve, arista
// apenas marcada, canto oscuro alrededor de cada pieza, pliegues y grano de papel.
//
// Coordenadas en una caja de 350 x 550 (la miniatura ocupa casi toda la caja; el
// suelo queda en y = 528).
//
// Una cara es [papel, tono, 'x,y x,y ...', opciones?]. Opciones:
//   g: [ángulo, dif]  degradé: hacia dónde aclara (grados, 0 = derecha, 90 = abajo) y
//                     cuántos tonos hay de una punta a la otra. Si falta, se inventa uno suave.
//   s: true           es una sombra proyectada: sin arista.

// Tonos de cada papel, de -3 (pliegue en sombra) a 2 (cara que mira a la luz).
export const PAPELES = {
  navy:  ['#141829', '#1b2140', '#242c50', '#2f3861', '#3d4975', '#4a5a8e'],
  crema: ['#9b8783', '#b9a69d', '#d6c6b8', '#e9dccb', '#f4e8d7', '#fbf3e6'],
  oro:   ['#7b5639', '#8f6747', '#a87e56', '#c39665', '#d6a872', '#e4bb88'],
  gris:  ['#19181e', '#222128', '#2d2c35', '#36353e', '#413f49', '#4d4a56'],
  piel:  ['#b98568', '#c99679', '#dcae90', '#eecdb0', '#fce5cb', '#fff1de'],
  iris:  ['#18223f', '#1d2a4f', '#222f58', '#2f437a', '#46609a', '#5a77b2']
};

const hex = c => [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16));
const aHex = v => '#' + v.map(n => Math.max(0, Math.min(255, Math.round(n))).toString(16).padStart(2, '0')).join('');
const mezcla = (a, b, t) => aHex(hex(a).map((v, i) => v + (hex(b)[i] - v) * t));

// Color de un papel a un tono dado (admite medios tonos, y se pasa un poco de los
// extremos). Un papel '#rrggbb' se aclara u oscurece a partir de ese color.
export function tono(papel, t = 0, papeles = PAPELES) {
  if (papel[0] === '#') return t ? mezcla(papel, t > 0 ? '#ffffff' : '#000000', Math.min(0.6, Math.abs(t) * 0.12)) : papel;
  const r = papeles[papel];
  if (!r) throw new Error('papel desconocido: ' + papel);
  const x = t + 3, max = r.length - 1;
  if (x < 0) return mezcla(r[0], '#000000', Math.min(0.5, -x * 0.25));
  if (x > max) return mezcla(r[max], '#ffffff', Math.min(0.5, (x - max) * 0.25));
  const i = Math.min(max - 1, Math.floor(x));
  return mezcla(r[i], r[i + 1], x - i);
}

const azar = n => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };
const puntos = txt => txt.trim().split(/\s+/).map(p => p.split(',').map(Number));
const f = n => Math.round(n * 100) / 100;

// Aristas de una cara: el borde que mira a la luz (arriba a la izquierda) brilla un
// poco, como el filo de un pliegue, y el opuesto queda en sombra.
const LUZ = [-0.6, -0.8];
const RELIEVE = [2.2, 3.2];   // hacia dónde cae la sombra de una cara en relieve
function aristas(pts) {
  let area = 0;
  for (let i = 0; i < pts.length; i++) { const [x0, y0] = pts[i], [x1, y1] = pts[(i + 1) % pts.length]; area += x0 * y1 - x1 * y0; }
  const giro = area > 0 ? 1 : -1;
  let claro = '', oscuro = '';
  for (let i = 0; i < pts.length; i++) {
    const [x0, y0] = pts[i], [x1, y1] = pts[(i + 1) % pts.length], l = Math.hypot(x1 - x0, y1 - y0);
    if (l < 2) continue;
    const k = ((y1 - y0) * giro * LUZ[0] - (x1 - x0) * giro * LUZ[1]) / l;   // normal hacia afuera · luz
    const d = `M${f(x0)} ${f(y0)}L${f(x1)} ${f(y1)}`;
    if (k > 0.25) claro += d; else if (k < -0.25) oscuro += d;
  }
  return (claro ? `<path d="${claro}" fill="none" stroke="#fff" stroke-opacity=".17" stroke-width=".7" stroke-linecap="round"/>` : '')
    + (oscuro ? `<path d="${oscuro}" fill="none" stroke="#000" stroke-opacity=".26" stroke-width=".7" stroke-linecap="round"/>` : '');
}

// Puntos de un arco de elipse, para bordes redondeados (mentón, mejillas…).
// Ángulos en grados: 0° = derecha, 90° = abajo, 180° = izquierda.
export function arco(cx, cy, rx, ry, desde, hasta, pasos = 16) {
  const pts = [];
  for (let i = 0; i <= pasos; i++) {
    const a = (desde + (hasta - desde) * i / pasos) * Math.PI / 180;
    pts.push(`${+(cx + rx * Math.cos(a)).toFixed(1)},${+(cy + ry * Math.sin(a)).toFixed(1)}`);
  }
  return pts.join(' ');
}

// Devuelve el SVG completo de una figura.
//   figura: { caja: [x, y, w, h], papeles?, capas: [{ id, canto?, pliegues?, caras }] }
//   cara: [papel, tono, puntos, { g: [ángulo, diferencia], s: sombra sin canto, r: en relieve }]
//   opciones: ancho (px), fondo (color o null), grano (true/false), suelo (dibuja la sombra del piso)
export function svgOrigami(figura, { ancho = 350, fondo = null, grano = true, suelo = true, id = 'o' } = {}) {
  const [bx, by, bw, bh] = figura.caja;
  const papeles = { ...PAPELES, ...(figura.papeles || {}) };
  let defs = '', cuerpo = '', n = 0;

  for (const capa of figura.capas) {
    if (capa.id === 'suelo') continue;
    const canto = capa.canto === null ? null : capa.canto || '#15131a';
    let cantos = '', caras = '', silueta = '';
    const recorte = `${id}r${figura.capas.indexOf(capa)}`;
    for (const [papel, t, txt, op = {}] of capa.caras) {
      const pts = puntos(txt), lista = pts.map(p => p.join(',')).join(' ');
      n++;
      silueta += `<polygon points="${lista}"/>`;
      // relieve: la cara proyecta su sombra sobre las caras de la misma capa dibujadas antes
      if (op.r) {
        const [sx, sy] = Array.isArray(op.r) ? op.r : RELIEVE;
        caras += `<g clip-path="url(#${recorte})"><polygon points="${lista}" transform="translate(${sx} ${sy})" fill="#070a16" opacity=".5"/></g>`;
      }
      // degradé: el medido, o uno suave en diagonal para que la cara no quede del todo plana
      const [ang, dif] = op.g || [[35, 145, 215, 325][Math.floor(azar(n) * 4)], 0.3 + azar(n + 50) * 0.3];
      const dx = Math.cos(ang * Math.PI / 180), dy = Math.sin(ang * Math.PI / 180);
      const pr = pts.map(p => p[0] * dx + p[1] * dy), a = Math.min(...pr), b = Math.max(...pr);
      defs += `<linearGradient id="${id}g${n}" gradientUnits="userSpaceOnUse" x1="${f(dx * a)}" y1="${f(dy * a)}" x2="${f(dx * b)}" y2="${f(dy * b)}">`
        + `<stop offset="0" stop-color="${tono(papel, t - dif / 2, papeles)}"/><stop offset="1" stop-color="${tono(papel, t + dif / 2, papeles)}"/></linearGradient>`;
      if (canto && !op.s) cantos += `<polygon points="${lista}"/>`;
      const base = tono(papel, t, papeles);
      caras += `<polygon points="${lista}" fill="url(#${id}g${n})" stroke="${base}" stroke-width=".4" stroke-linejoin="round"/>`;
      if (!op.s) caras += aristas(pts);
    }
    if (capa.caras.some(c => c[3] && c[3].r)) defs += `<clipPath id="${recorte}">${silueta}</clipPath>`;
    const pliegues = (capa.pliegues || []).map(p => `<polyline points="${p}"/>`).join('');
    cuerpo += '<g>'
      + (canto ? `<g fill="${canto}" stroke="${canto}" stroke-width="${capa.grosor || 1}" stroke-linejoin="round">${cantos}</g>` : '')
      + caras
      + (pliegues ? `<g fill="none" stroke="${capa.pliegue || canto || '#15131a'}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" opacity=".8">${pliegues}</g>` : '')
      + '</g>';
  }

  const filtros = `
    <filter id="${id}papel" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
      <feTurbulence type="fractalNoise" baseFrequency="1.05" numOctaves="2" seed="11" result="fino"/>
      <feColorMatrix in="fino" type="matrix" values=".24 .24 .24 0 .14  .24 .24 .24 0 .14  .24 .24 .24 0 .14  0 0 0 0 1" result="fibra"/>
      <feBlend in="fibra" in2="SourceGraphic" mode="soft-light" result="a"/>
      <feTurbulence type="fractalNoise" baseFrequency=".05" numOctaves="2" seed="4" result="nube"/>
      <feColorMatrix in="nube" type="matrix" values=".1 .1 .1 0 .35  .1 .1 .1 0 .35  .1 .1 .1 0 .35  0 0 0 0 1" result="mancha"/>
      <feBlend in="mancha" in2="a" mode="soft-light" result="b"/>
      <feComposite in="b" in2="SourceAlpha" operator="in"/>
    </filter>
    <filter id="${id}piso" x="-10%" y="-40%" width="120%" height="180%"><feGaussianBlur stdDeviation="1.4"/></filter>`;

  const piso = suelo && figura.capas.find(c => c.id === 'suelo');
  const sombra = piso ? `<polygon points="${piso.caras[0][2]}" fill="${piso.caras[0][0]}" opacity="${piso.opacidad ?? 0.5}" filter="url(#${id}piso)"/>` : '';

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${ancho}" height="${f(ancho * bh / bw)}" viewBox="${bx} ${by} ${bw} ${bh}">`
    + `<defs>${defs}${filtros}</defs>`
    + (fondo ? `<rect x="${bx}" y="${by}" width="${bw}" height="${bh}" fill="${fondo}"/>` : '')
    + sombra + `<g${grano ? ` filter="url(#${id}papel)"` : ''}>${cuerpo}</g></svg>`;
}
