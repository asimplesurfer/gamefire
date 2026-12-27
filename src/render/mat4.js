// Lo justo de álgebra para una cámara: matrices de 4x4 en orden de columnas, como las
// espera WebGL.

export function identity() { return new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]); }

export function multiply(a, b) {
  const o = new Float32Array(16);
  for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) {
    o[c * 4 + r] = a[r] * b[c * 4] + a[4 + r] * b[c * 4 + 1] + a[8 + r] * b[c * 4 + 2] + a[12 + r] * b[c * 4 + 3];
  }
  return o;
}

export function perspective(fovy, aspect, near, far) {
  const f = 1 / Math.tan(fovy / 2), o = new Float32Array(16);
  o[0] = f / aspect; o[5] = f; o[10] = (far + near) / (near - far); o[11] = -1; o[14] = (2 * far * near) / (near - far);
  return o;
}

const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = a => { const l = Math.hypot(a[0], a[1], a[2]) || 1; return [a[0] / l, a[1] / l, a[2] / l]; };

// Devuelve la matriz de vista y los ejes de la cámara (derecha, arriba, adelante).
export function lookAt(eye, center, up = [0, 1, 0]) {
  const f = norm(sub(center, eye)), r = norm(cross(f, up)), u = cross(r, f);
  const m = new Float32Array([
    r[0], u[0], -f[0], 0,
    r[1], u[1], -f[1], 0,
    r[2], u[2], -f[2], 0,
    -(r[0] * eye[0] + r[1] * eye[1] + r[2] * eye[2]), -(u[0] * eye[0] + u[1] * eye[1] + u[2] * eye[2]), f[0] * eye[0] + f[1] * eye[1] + f[2] * eye[2], 1
  ]);
  return { m, right: r, up: u, forward: f };
}

// Traslación · rotación (ángulos en radianes, alrededor de x y de z) · traslación inversa:
// gira un objeto sobre su propio centro y lo mueve. Para las piezas que caen.
export function tumble(cx, cy, cz, dx, dy, dz, rx, rz) {
  const cxr = Math.cos(rx), sxr = Math.sin(rx), czr = Math.cos(rz), szr = Math.sin(rz);
  // R = Rz * Rx
  const r = [czr, szr, 0, -szr * cxr, czr * cxr, sxr, szr * sxr, -czr * sxr, cxr];
  const o = identity();
  o[0] = r[0]; o[1] = r[1]; o[2] = r[2]; o[4] = r[3]; o[5] = r[4]; o[6] = r[5]; o[8] = r[6]; o[9] = r[7]; o[10] = r[8];
  o[12] = cx + dx - (r[0] * cx + r[3] * cy + r[6] * cz);
  o[13] = cy + dy - (r[1] * cx + r[4] * cy + r[7] * cz);
  o[14] = cz + dz - (r[2] * cx + r[5] * cy + r[8] * cz);
  return o;
}

// Punto del mundo a coordenadas de recorte: [x, y, z, w].
export function project(m, x, y, z) {
  return [
    m[0] * x + m[4] * y + m[8] * z + m[12],
    m[1] * x + m[5] * y + m[9] * z + m[13],
    m[2] * x + m[6] * y + m[10] * z + m[14],
    m[3] * x + m[7] * y + m[11] * z + m[15]
  ];
}

// Deja en m la matriz que escala por k, gira a radianes sobre el eje vertical y lleva a (x, y, z).
export function spinY(m, x, y, z, a, k = 1) {
  const c = Math.cos(a) * k, s = Math.sin(a) * k;
  m[0] = c; m[1] = 0; m[2] = -s; m[3] = 0;
  m[4] = 0; m[5] = k; m[6] = 0; m[7] = 0;
  m[8] = s; m[9] = 0; m[10] = c; m[11] = 0;
  m[12] = x; m[13] = y; m[14] = z; m[15] = 1;
  return m;
}
