// Las piezas 3D del tablero. Se tallan y se hornean en Blender (tools/tallas) y llegan
// como módulos con la malla empaquetada, su textura (la pintura, la veta y la sombra de
// los huecos) y un retrato. Acá solo se desempacan.

export const PASO = 8;                    // números por vértice: posición (3), uv (2) y normal (3)

// { vertices, indices, caja, datos } -> { vert: Float32Array, idx: Uint16Array, alto }
export function desempacar(m) {
  const n = m.vertices, bin = Uint8Array.from(atob(m.datos), c => c.charCodeAt(0)).buffer;
  const pos = new Int16Array(bin, 0, n * 3), uv = new Uint16Array(bin, n * 6, n * 2), nor = new Int8Array(bin, n * 10, n * 4);
  const desde = m.largos ? n * 14 + (n * 14 % 4 ? 4 - n * 14 % 4 : 0) : n * 14;      // largos: índices de 32 bits, para lo que pasa de 65535 vértices
  const idx = m.largos ? new Uint32Array(bin.slice(desde, desde + m.indices * 4)) : new Uint16Array(bin.slice(desde, desde + m.indices * 2));
  const [lo, hi] = m.caja, vert = new Float32Array(n * PASO);
  for (let i = 0; i < n; i++) {
    for (let k = 0; k < 3; k++) {
      vert[i * PASO + k] = lo[k] + ((pos[i * 3 + k] + 32768) / 65535) * (hi[k] - lo[k]);
      vert[i * PASO + 5 + k] = nor[i * 4 + k] / 127;
    }
    vert[i * PASO + 3] = uv[i * 2] / 65535;
    vert[i * PASO + 4] = uv[i * 2 + 1] / 65535;
  }
  return { vert, idx, alto: hi[1] };
}

const imagen = src => new Promise((res, rej) => {
  const img = new Image();
  img.onload = () => res(img);
  img.onerror = () => rej(new Error('No se pudo cargar una pieza.'));
  img.src = src;
});

// Módulo de una talla -> { vert, idx, alto, textura, retrato }
export async function cargarTalla(mod) {
  const [textura, retrato] = await Promise.all([imagen(mod.textura), imagen(mod.retrato)]);
  return { ...desempacar(mod.malla), textura, retrato };
}
