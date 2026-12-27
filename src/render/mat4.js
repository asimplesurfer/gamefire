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

// Para una pieza parada en (x, y, z): la gira sobre su eje (yaw), la vuelca de costado
// (tilt) y la escala. Con (lx, lz) además la inclina, la cabeza hacia ese lado, colgada
// de un punto a la altura ph: así se balancea una pieza que se lleva en la mano.
export function pose(x, y, z, yaw, tilt, k, lx = 0, lz = 0, ph = 0) {
  const c = Math.cos(yaw), s = Math.sin(yaw), ct = Math.cos(tilt), st = Math.sin(tilt), o = identity();
  let b = [c * ct, st, -s * ct, -c * st, ct, s * st, s, 0, c];        // columnas de Ry · Rz
  const a = Math.hypot(lx, lz);
  if (a > 1e-4) {
    const ax = lz / a, az = -lx / a, ca = Math.cos(a), sa = Math.sin(a), q = 1 - ca;
    const r = [ca + q * ax * ax, -sa * az, q * ax * az, sa * az, ca, -sa * ax, q * ax * az, sa * ax, ca + q * az * az];   // filas
    const m = [];
    for (let col = 0; col < 3; col++) for (let row = 0; row < 3; row++) m.push(r[row * 3] * b[col * 3] + r[row * 3 + 1] * b[col * 3 + 1] + r[row * 3 + 2] * b[col * 3 + 2]);
    b = m;
    x -= ph * sa * lx / a; y += ph * (1 - ca); z -= ph * sa * lz / a;
  }
  for (let col = 0; col < 3; col++) for (let row = 0; row < 3; row++) o[col * 4 + row] = b[col * 3 + row] * k;
  o[12] = x; o[13] = y; o[14] = z;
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
