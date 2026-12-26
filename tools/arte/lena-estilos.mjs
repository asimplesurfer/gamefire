// Cada estilo recibe las piezas de Lena y devuelve un trozo de SVG: { defs, cuerpo, fondo }.
// "cuerpo" dibuja la figura en las coordenadas de lena-forma.mjs. El prefijo evita que
// choquen los id cuando varios estilos conviven en una misma lámina.

import { lena, NATURAL } from './lena-forma.mjs';

const PIVOTE = [250, 238];   // por donde gira y se escala la cabeza
const AREA = 'filterUnits="userSpaceOnUse" x="40" y="-40" width="560" height="860"';

function cabeza(k, giro, inner) {
  return `<g transform="translate(${PIVOTE[0]} ${PIVOTE[1]}) rotate(${giro}) scale(${k}) translate(${-PIVOTE[0]} ${-PIVOTE[1]})">${inner}</g>`;
}

// Recorre las piezas en orden, agrupando los tramos seguidos de cabeza para transformarlos.
function capa(P, pinta, k = 1, giro = 0) {
  let out = '', buf = '', g = null;
  const cierra = () => { if (buf) out += g === 'cabeza' ? cabeza(k, giro, buf) : buf; buf = ''; };
  for (const p of P) {
    if (p.g !== g) { cierra(); g = p.g; }
    buf += pinta(p) || '';
  }
  cierra();
  return out;
}

const recortes = (P, pre) => P.filter(p => p.t === 'forma').map(p => `<clipPath id="${pre}-${p.id}"><path d="${p.d}"/></clipPath>`).join('');
const op = p => (p.o ? ` opacity="${p.o}"` : '');
const clip = (p, pre) => (p.en ? ` clip-path="url(#${pre}-${p.en})"` : '');
const linea = (d, c, w, extra = '') => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"${extra}/>`;
// media luna de sombra: la forma, y encima la misma forma corrida hacia la luz
const luna = (p, pre, sombra, base, dx = -7, dy = -5) =>
  `<g clip-path="url(#${pre}-${p.id})"><path d="${p.d}" fill="${sombra}"/><path d="${p.d}" fill="${base}" transform="translate(${dx} ${dy})"/></g>`;

/* ================= 1. Papel recortado ================= */
export function papel(pre = 'pa') {
  const P = lena();
  const col = { ...NATURAL, pelo: '#30508a', peloLuz: '#5b83c4', peloSom: '#1e325c', piel: '#f4d0ae', capa: '#f4ead0', capaSom: '#dccaa2',
    tunica: '#2b3555', tunicaLuz: '#3f4d7a', cuero: '#93603f', cueroLuz: '#b47d55', laton: '#d2a84a', rojo: '#bf4a33' };
  const K = 1.1, G = -4;
  const defs = recortes(P, pre) + `
    <filter id="${pre}-pieza" ${AREA}><feDropShadow dx="1.4" dy="2.6" stdDeviation="1.2" flood-color="#2b1a0b" flood-opacity=".42"/></filter>
    <filter id="${pre}-borde" ${AREA}><feDropShadow dx="5" dy="8" stdDeviation="4" flood-color="#0c1410" flood-opacity=".55"/></filter>
    <filter id="${pre}-grano" ${AREA}>
      <feTurbulence type="fractalNoise" baseFrequency=".75" numOctaves="2" seed="7" result="n"/>
      <feColorMatrix in="n" type="matrix" values="0 0 0 0 .86  0 0 0 0 .84  0 0 0 0 .8  .9 .9 0 0 -.35" result="g"/>
      <feBlend in="SourceGraphic" in2="g" mode="multiply" result="m"/>
      <feTurbulence type="fractalNoise" baseFrequency=".035 .5" numOctaves="1" seed="2" result="f"/>
      <feColorMatrix in="f" type="matrix" values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0 0 .6 0 -.22" result="fi"/>
      <feBlend in="fi" in2="m" mode="soft-light" result="mm"/>
      <feComposite in="mm" in2="SourceAlpha" operator="in"/>
    </filter>`;
  // base blanca: la silueta entera con un reborde de papel
  const blanco = capa(P, p => (p.t === 'forma' && !p.s) || p.borde
    ? `<path d="${p.d}" fill="#fbf7ec" stroke="#fbf7ec" stroke-width="15" stroke-linejoin="round"/>` : '', K, G);
  const piezas = capa(P, p => {
    const c = col[p.c] || p.c;
    if (p.t === 'trazo') return p.id === 'jalon-borde' ? '' : linea(p.d, c, p.w);
    if (p.s) return `<path d="${p.d}" fill="${c}"${clip(p, pre)}${op(p)}/>`;
    return `<path d="${p.d}" fill="${c}" filter="url(#${pre}-pieza)"/>`;
  }, K, G);
  // encuadernadores de latón en las articulaciones, como un títere de papel
  const broche = (x, y) => `<g filter="url(#${pre}-pieza)"><circle cx="${x}" cy="${y}" r="5.4" fill="#c79a3c"/><circle cx="${x - 1.4}" cy="${y - 1.6}" r="2" fill="#f1dc9a"/><path d="M${x - 3} ${y + .5}h6" stroke="#7c5a1c" stroke-width="1.2"/></g>`;
  const pie = `<g filter="url(#${pre}-borde)"><path d="M150 728L352 728L372 756L130 756Z" fill="#fbf7ec"/></g><path d="M150 729L352 729" stroke="#d9d0bb" stroke-width="2"/>`;
  return {
    fondo: '#2f5a55', defs,
    cuerpo: `<g>${pie}<g filter="url(#${pre}-borde)">${blanco}</g><g filter="url(#${pre}-grano)">${piezas}${broche(356, 352)}${broche(177, 338)}${broche(226, 596)}${broche(284, 596)}</g></g>`
  };
}

/* ================= 2. Grabado en linóleo ================= */
export function grabado(pre = 'gr') {
  const P = lena();
  const T = { papel: '#eadfc3', negro: '#1d1a1c', azul: '#27477d', rojo: '#b5432b', ocre: '#d39c36' };
  const tinta = { pelo: 'azul', peloLuz: 'papel', peloSom: 'negro', piel: 'papel', pielSom: 'rojo', rubor: null, boca: 'rojo', ojo: 'papel', iris: 'azul',
    capa: 'papel', capaSom: 'papel', tunica: 'negro', tunicaLuz: 'azul', calza: 'negro', cuero: 'rojo', cueroLuz: 'rojo', cueroSom: 'negro',
    laton: 'ocre', latonSom: 'negro', rojo: 'rojo', papel: 'papel', lapiz: 'ocre', tinta: 'negro' };
  const rayado = new Set(['capa', 'capaSom', 'piel', 'papel']);
  const K = 1.04, G = -4;
  const defs = recortes(P, pre) + `
    <pattern id="${pre}-raya" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(38)"><rect width="7" height="2.7" fill="${T.negro}"/></pattern>
    <filter id="${pre}-gubia" ${AREA}>
      <feTurbulence type="fractalNoise" baseFrequency=".05" numOctaves="3" seed="4" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="6" xChannelSelector="R" yChannelSelector="G" result="d"/>
      <feTurbulence type="fractalNoise" baseFrequency=".55 .9" numOctaves="2" seed="9" result="s"/>
      <feColorMatrix in="s" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 9 -5.15" result="motas"/>
      <feComposite in="d" in2="motas" operator="out"/>
    </filter>`;
  const color = capa(P, p => {
    const t = tinta[p.c];
    if (!t || t === 'negro') return p.t === 'forma' && !p.s ? `<path d="${p.d}" fill="${T.papel}"/>` : '';
    if (p.t === 'trazo') return p.borde ? '' : linea(p.d, T[t], p.w + 1);
    return `<path d="${p.d}" fill="${T[t]}"${clip(p, pre)}/>`;
  }, K, G);
  const clave = capa(P, p => {
    const t = tinta[p.c];
    if (!t) return '';
    if (p.t === 'trazo') return t === 'negro' || p.borde ? linea(p.d, T.negro, p.borde ? 5 : p.w + 1.2) : '';
    const negro = t === 'negro';
    if (p.s) return negro ? `<path d="${p.d}" fill="${T.negro}"${clip(p, pre)}/>` : '';
    let s = `<path d="${p.d}" fill="${negro ? T.negro : '#fff'}"/>`;
    if (!negro) s += rayado.has(p.c) ? luna(p, pre, `url(#${pre}-raya)`, '#fff', -9, -4) : luna(p, pre, T.negro, '#fff', -8, -5);
    return s + `<path d="${p.d}" fill="none" stroke="${T.negro}" stroke-width="5.5" stroke-linejoin="round"/>`;
  }, K, G);
  return {
    fondo: T.papel, defs, tintas: T,
    cuerpo: `<g><g filter="url(#${pre}-gubia)" transform="translate(4 -3)">${color}</g><g filter="url(#${pre}-gubia)" style="mix-blend-mode:multiply">${clave}</g></g>`
  };
}

/* ================= 3. Cuaderno de campo: tinta y acuarela ================= */
export function cuaderno(pre = 'cu') {
  const P = lena();
  const agua = { pelo: '#3f63a6', peloLuz: null, peloSom: null, piel: '#f2c39c', pielSom: '#d99a78', rubor: '#e58f7c', ojo: null, iris: '#5d86b0',
    capa: '#efe0b4', capaSom: '#d6bd88', tunica: '#3a4672', tunicaLuz: '#56689c', calza: '#4a4d5e', cuero: '#a8693f', cueroLuz: '#c48a58',
    laton: '#dfb24a', latonSom: null, rojo: '#c9533a', papel: null, lapiz: '#e5bb45', tinta: null, boca: '#b85a4c', cueroSom: null };
  const sepia = '#3a2a20';
  const K = 1.05, G = -4;
  const defs = recortes(P, pre) + `
    <pattern id="${pre}-raya" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(52)"><rect width="6" height="1.1" fill="${sepia}"/></pattern>
    <filter id="${pre}-pluma" ${AREA}><feTurbulence type="fractalNoise" baseFrequency=".035" numOctaves="2" seed="3" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="4.5" xChannelSelector="R" yChannelSelector="G"/></filter>
    <filter id="${pre}-pluma2" ${AREA}><feTurbulence type="fractalNoise" baseFrequency=".028" numOctaves="2" seed="11" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="7" xChannelSelector="G" yChannelSelector="R"/></filter>
    <filter id="${pre}-aguada" ${AREA}>
      <feTurbulence type="fractalNoise" baseFrequency=".014" numOctaves="2" seed="5" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="16" xChannelSelector="R" yChannelSelector="G" result="d"/>
      <feGaussianBlur in="d" stdDeviation="1.6" result="b"/>
      <feTurbulence type="fractalNoise" baseFrequency=".02" numOctaves="3" seed="8" result="m"/>
      <feColorMatrix in="m" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  1.5 1.2 0 0 -.35" result="manchas"/>
      <feComposite in="b" in2="manchas" operator="in" result="lavado"/>
      <feMerge><feMergeNode in="b"/><feMergeNode in="lavado"/></feMerge>
    </filter>`;
  const dibujo = (w, fill) => capa(P, p => {
    if (p.t === 'trazo') return p.c === 'peloLuz' || p.c === 'capaSom' || p.c === 'tunicaLuz' ? linea(p.d, sepia, 1.3, ' opacity=".7"') : p.borde ? '' : linea(p.d, sepia, Math.max(1.4, p.w * 0.55));
    if (p.s) return p.c === 'tinta' ? `<path d="${p.d}" fill="${sepia}"${clip(p, pre)}/>` : (p.c === 'iris' || p.c === 'latonSom' ? `<path d="${p.d}" fill="none" stroke="${sepia}" stroke-width="1.2"${clip(p, pre)}/>` : '');
    return `<path d="${p.d}" fill="${fill}"/>` + (fill !== 'none' ? luna(p, pre, `url(#${pre}-raya)`, '#fff', -8, -4) : '') + `<path d="${p.d}" fill="none" stroke="${sepia}" stroke-width="${w}" stroke-linejoin="round"/>`;
  }, K, G);
  const lavado = capa(P, p => {
    const c = agua[p.c];
    if (!c || p.t === 'trazo') return p.t === 'trazo' && c && !p.borde && (p.c === 'laton' || p.c === 'rojo' || p.c === 'boca') ? linea(p.d, c, p.w + 1) : '';
    return `<path d="${p.d}" fill="${c}"${clip(p, pre)}${op(p)}/>`;
  }, K, G);
  return {
    fondo: '#eadfc6', defs,
    cuerpo: `<g><g style="mix-blend-mode:multiply"><g filter="url(#${pre}-pluma)">${dibujo(2.2, '#fff')}</g><g filter="url(#${pre}-pluma2)" opacity=".45">${dibujo(1.1, 'none')}</g></g>`
      + `<g filter="url(#${pre}-aguada)" opacity=".8" transform="translate(3 2)" style="mix-blend-mode:multiply">${lavado}</g></g>`
  };
}

/* ================= 4. Teatro de sombras ================= */
export function sombras(pre = 'so') {
  const P = lena();
  const negro = '#190f0a';
  const gel = { pelo: '#1f459c', peloLuz: '#5f8fe0', peloSom: negro, piel: '#f0b98a', pielSom: '#a8643f', rubor: '#d9705a', boca: '#7a2a1e', ojo: '#fff3cf', iris: '#1f459c',
    capa: '#f7e6b4', capaSom: '#d9b56a', tunica: '#232a52', tunicaLuz: '#34407e', calza: negro, cuero: '#7a3a1c', cueroLuz: '#a55426', cueroSom: negro,
    laton: '#f2b53a', latonSom: '#7a4a10', rojo: '#c2371f', papel: '#fff0c4', lapiz: '#f2b53a', tinta: negro };
  const K = 1.08, G = -4;
  const defs = recortes(P, pre) + `
    <pattern id="${pre}-calado" width="11" height="11" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><circle cx="5.5" cy="5.5" r="1.5" fill="#fff6d6"/></pattern>
    <filter id="${pre}-cuero" ${AREA}>
      <feTurbulence type="fractalNoise" baseFrequency=".03" numOctaves="2" seed="6" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="3" xChannelSelector="R" yChannelSelector="G" result="d"/>
      <feGaussianBlur in="d" stdDeviation=".7"/>
    </filter>
    <filter id="${pre}-halo" ${AREA}><feGaussianBlur stdDeviation="9"/></filter>`;
  const calado = new Set(['capa', 'capa-vuelo', 'tunica']);
  const figura = capa(P, p => {
    const c = gel[p.c] || p.c;
    if (p.t === 'trazo') return linea(p.d, p.borde ? negro : c, p.borde ? 4 : p.w);
    if (p.s) return `<path d="${p.d}" fill="${c}"${clip(p, pre)}${op(p)}/>`;
    return `<path d="${p.d}" fill="${c}"/>` + luna(p, pre, 'rgba(25,15,10,.38)', c, -6, -4)
      + (calado.has(p.id) ? `<path d="${p.d}" fill="url(#${pre}-calado)" opacity=".8"/>` : '')
      + `<path d="${p.d}" fill="none" stroke="${negro}" stroke-width="4.5" stroke-linejoin="round"/>`;
  }, K, G);
  const silueta = capa(P, p => (p.t === 'forma' && !p.s ? `<path d="${p.d}" fill="${negro}"/>` : ''), K, G);
  // varillas del titiritero
  const varillas = `<path d="M252 760L250 410M176 760L170 430M356 760L356 356" stroke="${negro}" stroke-width="4.5" stroke-linecap="round" opacity=".85"/>`;
  return {
    fondo: '#d98a2b', defs, oscuro: true,
    cuerpo: `<g><g filter="url(#${pre}-halo)" opacity=".55" transform="translate(10 12)">${silueta}</g>${varillas}<g filter="url(#${pre}-cuero)" opacity=".94" style="mix-blend-mode:multiply">${figura}</g></g>`
  };
}

/* ================= 5. Historieta de quiosco ================= */
export function historieta(pre = 'hi') {
  const P = lena();
  const col = { ...NATURAL, pelo: '#2b56a8', peloLuz: '#6f9be0', peloSom: '#16264f', piel: '#f7d3b0', pielSom: '#d98f6c', rubor: '#f09a86', capa: '#fbf0cf', capaSom: '#ecd9a6',
    tunica: '#29325c', tunicaLuz: '#3d4f96', calza: '#22232e', cuero: '#a35a2e', cueroLuz: '#c9783f', laton: '#f0bb35', latonSom: '#8a5f14', rojo: '#d8402a', lapiz: '#f0bb35', tinta: '#17141c' };
  const tinta = '#17141c';
  const K = 1.12, G = -5;
  const defs = recortes(P, pre) + `
    <pattern id="${pre}-trama" width="6.4" height="6.4" patternUnits="userSpaceOnUse" patternTransform="rotate(28)"><circle cx="3.2" cy="3.2" r="1.75" fill="#1b2f7a"/></pattern>
    <filter id="${pre}-pincel" ${AREA}><feTurbulence type="fractalNoise" baseFrequency=".02" numOctaves="2" seed="13" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="5" xChannelSelector="R" yChannelSelector="G"/></filter>`;
  const colores = capa(P, p => {
    const c = col[p.c] || p.c;
    if (p.t === 'trazo') return p.borde ? '' : linea(p.d, c, p.w);
    if (p.s) return `<path d="${p.d}" fill="${c}"${clip(p, pre)}${op(p)}/>`;
    return `<path d="${p.d}" fill="${c}"/>` + `<g opacity=".5">${luna(p, pre, `url(#${pre}-trama)`, c, -8, -5)}</g>`;
  }, K, G);
  const lineas = capa(P, p => {
    if (p.t === 'trazo') return p.borde ? linea(p.d, tinta, 4) : (p.c === 'tinta' || p.c === 'peloSom' ? linea(p.d, tinta, p.w + .6) : '');
    if (p.s) return p.c === 'tinta' ? `<path d="${p.d}" fill="${tinta}"${clip(p, pre)}/>` : '';
    return `<path d="${p.d}" fill="#fff"/><path d="${p.d}" fill="none" stroke="${tinta}" stroke-width="4.6" stroke-linejoin="round"/>`;
  }, K, G);
  return {
    fondo: '#f1e6c9', defs,
    cuerpo: `<g filter="url(#${pre}-pincel)"><g transform="translate(-3 3)">${colores}</g><g style="mix-blend-mode:multiply">${lineas}</g></g>`
  };
}

export const ESTILOS = { papel, grabado, cuaderno, sombras, historieta };
