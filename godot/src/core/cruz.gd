extends RefCounted
# La geometría de «La sacudida»: cinco salas en cruz, vistas de frente, y una nave que gira de a
# cuartos de vuelta. Acá solo hay cuentas: dónde queda cada cosa según cómo esté girada la nave.
#
# Hay tres maneras de nombrar un lugar:
#
#   en la nave      sala r, cara f, carril a (0 a N-1) y fondo k (0 adelante, D-1 atrás). No cambia
#                   nunca: una agarradera atornillada a la cara 1 del taller sigue ahí gire lo que
#                   gire. Las salas: 0 cubierta de carga, 1 taller, 2 dormitorio, 3 comedor y 4 el
#                   puente, en el centro. La sala r (de 0 a 3) tiene su punta (la pared de afuera,
#                   donde está la compuerta) en la cara r, y la que da al puente en la cara r + 2.
#   ahora           lo mismo, contando desde donde está abajo: posición q (0 abajo, 1 derecha, 2
#                   arriba, 3 izquierda, 4 centro) y cara p (0 piso, 1 pared derecha, 2 techo, 3
#                   pared izquierda). Con la nave girada g cuartos, q = r + g y p = f + g.
#   en el tablero   una casilla (x, y), que es lo que usan las reglas de siempre. Hay un tablero por
#                   cara, uno debajo del otro (CARA filas cada uno): el 0 es el piso de ahora, y los
#                   otros, lo que tiene bajo los pies quien camina por una pared o por el techo. Cada
#                   uno está dibujado como si esa cara fuera el piso, con sus tres franjas: arriba, el
#                   medio (izquierda, puerta, centro, puerta y derecha, en una sola fila) y abajo. Por
#                   eso las reglas de siempre valen en cualquier cara. Las franjas y los tableros están
#                   separados de sobra para que ninguna regla los confunda con casillas vecinas.
#
# El cuadro de una cara p es la nave vista con esa cara abajo: la posición q de ahora es la q - p en él.
#
# Las caras se numeran como se ven de frente, en contra de las agujas del reloj: el carril crece
# hacia la derecha en el piso, hacia arriba en la pared derecha, hacia la izquierda en el techo y
# hacia abajo en la pared izquierda. Por eso el final de una cara toca el principio de la otra.
#
# Las distancias se miden en cubos: cada casilla de una cara es el cubo de aire que tiene encima.

const N := 7                                      # el lado de cada sala
const D := 12                                     # y su fondo
const ANCHO := 23                                 # los cuatro tableros, uno debajo del otro
const CARA := 54                                  # las filas de cada uno
const ALTO := CARA * 4
const PASO := 8                                   # de una sala a la de al lado: la sala y el mamparo
const FRANJA := {2: 0, 1: 18, 3: 18, 4: 18, 0: 36}      # posición -> primera fila de su piso
const COLUMNA := {3: 0, 4: 8, 1: 16, 2: 8, 0: 8}        # y su primera columna
const MUROS := CARA                               # primera fila de las paredes: más arriba, el piso
const CENTRO := 4
const PUERTA_IZQ := 5                             # las dos puertas del pasillo de cada tablero no son de ninguna sala
const PUERTA_DER := 6
const POZO_A := [2, 3, 4]                         # lo que se abre entre la cubierta y el dormitorio
const POZO_B := [7, 8, 9]                         # y entre el comedor y el taller


# ---------- de la nave a ahora, y al revés ----------

static func ahora(r: int, g: int) -> int:
	return CENTRO if r == CENTRO else posmod(r + g, 4)


static func sala_en(q: int, g: int) -> int:
	return CENTRO if q == CENTRO else posmod(q - g, 4)


static func cara(f: int, g: int) -> int:
	return posmod(f + g, 4)


static func cara_de(p: int, g: int) -> int:
	return posmod(p - g, 4)


# ---------- el tablero ----------

static func casilla(q: int, p: int, a: int, k: int) -> Vector2i:
	var qq := q if q == CENTRO else posmod(q - p, 4)
	return Vector2i(int(COLUMNA[qq]) + a, p * CARA + int(FRANJA[qq]) + D - 1 - k)


# Lo que hay en (x, y): [q, p, a, k], con q de PUERTA_IZQ o PUERTA_DER en las puertas (las de ese
# tablero). Vacío, si esa casilla no es de ninguna cara.
static func lugar(x: int, y: int) -> Array:
	if x < 0 or y < 0 or x >= ANCHO or y >= ALTO: return []
	var fila := y % 18
	if fila >= D: return []
	var p := y / CARA
	var k := D - 1 - fila
	var franja := (y % CARA) / 18
	if franja != 1: return [posmod((2 if franja == 0 else 0) + p, 4), p, x - 8, k] if x >= 8 and x < 15 else []
	if x == 7: return [PUERTA_IZQ, p, 0, k]
	if x == 15: return [PUERTA_DER, p, 0, k]
	return [CENTRO if x > 7 and x < 15 else posmod((3 if x < 7 else 1) + p, 4), p, x % PASO, k]


# De qué cara es: 0 el piso, 1 la pared derecha, 2 el techo, 3 la pared izquierda.
static func cara_en(y: int) -> int:
	return y / CARA


static func en_pared(y: int) -> bool:
	return y >= MUROS


# ¿Son de la misma cara, y de la misma franja de salas? Entre ellas valen las reglas de un piso cualquiera.
static func mismo_piso(y0: int, y1: int) -> bool:
	return y0 / 18 == y1 / 18


# La casilla de al lado al doblar el rincón: del final de una cara, el principio de la que sigue, y al
# revés. Por ahí se sigue caminando. null, si no está en un rincón (o es una puerta).
static func rincon(x: int, y: int) -> Variant:
	var l := lugar(x, y)
	if l.is_empty() or l[0] > 4: return null
	if l[2] == N - 1: return casilla(l[0], (l[1] + 1) % 4, 0, l[3])
	if l[2] == 0: return casilla(l[0], (l[1] + 3) % 4, N - 1, l[3])
	return null


# El piso de la posición q empieza a esta altura, en cubos: −8 abajo, 0 en el medio y 8 arriba.
static func nivel(q: int) -> int:
	return -PASO if q == 0 else (PASO if q == 2 else 0)


# El piso de la sala donde está esa casilla.
static func nivel_de(x: int, y: int) -> int:
	if y < MUROS: return [PASO, 0, -PASO][mini(y / 18, 2)]
	var l := lugar(x, y)
	return 0 if l.is_empty() or l[0] > 4 else nivel(l[0])


# El cubo de aire que tiene encima la casilla (x, y): x y altura como se ven de frente, y el fondo.
static func cubo(x: int, y: int) -> Vector3i:
	return del_cuadro(Vector3i(x, [PASO, 0, -PASO][(y % CARA) / 18], D - 1 - y % 18), y / CARA)


# Un cubo del cuadro de la cara p, visto con la nave como está; y al revés.
static func del_cuadro(c: Vector3i, p: int) -> Vector3i:
	match p:
		1: return Vector3i(14 - c.y, c.x - 8, c.z)
		2: return Vector3i(22 - c.x, 6 - c.y, c.z)
		3: return Vector3i(8 + c.y, 14 - c.x, c.z)
	return c


static func al_cuadro(c: Vector3i, p: int) -> Vector3i:
	return del_cuadro(c, (4 - p) % 4)


# A cuántos cubos queda una casilla de otra. Dos en el mismo rincón, una en el piso y otra en la
# pared, están una al lado de la otra.
static func lejos(x0: int, y0: int, x1: int, y1: int) -> int:
	if x0 == x1 and y0 == y1: return 0
	var d := cubo(x1, y1) - cubo(x0, y0)
	return maxi(1, absi(d.x) + absi(d.y) + absi(d.z))


# Hasta qué altura cae derecho lo que esté en el cubo c, con la nave girada g: el piso de su sala o, por
# el pozo, el de la sala de abajo.
static func fondo(c: Vector3i, g: int) -> int:
	if c.y < 0 or (c.x >= 8 and c.x <= 14 and c.z in pozo(g)): return -PASO
	return PASO if c.y >= PASO else 0


# La casilla del piso de ahora que queda a esa altura, en la vertical del cubo.
static func piso_de(c: Vector3i, h: int) -> Vector2i:
	return Vector2i(c.x, (0 if h == PASO else (18 if h == 0 else 36)) + D - 1 - c.z)


# ---------- los pozos ----------

# Los fondos por donde se camina de una sala a la otra con la nave girada g, y los que son un pozo.
# En el próximo giro se cambian.
static func pasillo(g: int) -> Array:
	return POZO_B if posmod(g, 2) == 0 else POZO_A


static func pozo(g: int) -> Array:
	return POZO_A if posmod(g, 2) == 0 else POZO_B


# Los fondos abiertos en la cara f de la sala r: [] si es maciza. En la punta es la compuerta.
static func abertura(r: int, f: int) -> Array:
	if r == CENTRO: return POZO_A if f % 2 == 0 else POZO_B
	return [] if f % 2 != r % 2 else (POZO_A if r % 2 == 0 else POZO_B)


static func es_punta(r: int, f: int) -> bool:
	return r != CENTRO and f == r


# ¿Hay aire en ese cubo, con la nave girada g? Las salas, las puertas del pasillo y el hueco entre
# un piso y el otro.
static func hay_aire(c: Vector3i, g: int) -> bool:
	if c.z < 0 or c.z >= D: return false
	if c.y >= 0 and c.y < N:
		if c.x < 0 or c.x > 22: return false
		return true if c.x != 7 and c.x != 15 else c.z in pasillo(g)
	if c.x < 8 or c.x > 14: return false
	if (c.y >= PASO and c.y < PASO + N) or (c.y >= -PASO and c.y < -PASO + N): return true
	return (c.y == 7 or c.y == -1) and c.z in pozo(g)


# Las casillas (del piso, de las paredes o del techo) que dan a ese cubo.
static func caras_de(c: Vector3i) -> Array:
	var out := []
	if c.z < 0 or c.z >= D: return out
	for p in range(4):
		var v := al_cuadro(c, p)
		if v.y != 0 and v.y != PASO and v.y != -PASO: continue
		if v.x < (0 if v.y == 0 else 8) or v.x > (22 if v.y == 0 else 14): continue
		out.append(piso_de(v, v.y) + Vector2i(0, p * CARA))
	return out


# ¿Se ve un cubo desde el otro? La línea entre los dos tiene que pasar siempre por aire.
static func se_ven(a: Vector3i, b: Vector3i, g: int) -> bool:
	var d := b - a
	var n := maxi(absi(d.x), maxi(absi(d.y), absi(d.z))) * 2
	for i in range(1, n):
		var t := float(i) / n
		var c := Vector3i(roundi(a.x + d.x * t), roundi(a.y + d.y * t), roundi(a.z + d.z * t))
		if not hay_aire(c, g): return false
	return true


# Hasta dónde llega volando quien está en c, en lejos cubos como mucho: cubo -> [cuánto, de dónde].
static func volar(c: Vector3i, g: int, lejos_max: int) -> Dictionary:
	var out := {c: [0, c]}
	var cola := [c]
	var i := 0
	while i < cola.size():
		var de: Vector3i = cola[i]
		i += 1
		var n: int = out[de][0] + 1
		if n > lejos_max: break
		for v in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			var a: Vector3i = de + v
			if out.has(a) or not hay_aire(a, g): continue
			out[a] = [n, de]
			cola.append(a)
	return out
