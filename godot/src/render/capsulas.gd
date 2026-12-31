extends RefCounted
# Las cápsulas de sueño y las cunas del dormitorio, con quien duerme adentro. Son de bulto: la
# carcasa, abierta y con su interior; una persona entera, la que es (tools/tallas/capsulas.py), y
# un vidrio de verdad por delante. Las usan el tablero (las cápsulas en deshielo, que son unidades,
# y las cunas acostadas) y la cubierta helada.
#
#   montar(padre, look, quien)      una cápsula o cuna completa, colgada de padre
#   llenar(nodo, look, quien)       le pone a una carcasa ya armada quien duerme y el vidrio

const SH_FRIA = preload("res://src/render/shaders/pieza_fria.gdshader")
const SH_VIDRIO = preload("res://src/render/shaders/vidrio.gdshader")

# Cada carcasa: en qué puesto va quien duerme, con qué vidrio, y cuánta escarcha juntan la chapa,
# el vidrio y quien está adentro.
const TIPOS := {
	"capsula": {"puesto": "capsula", "vidrio": "vidrioCapsula", "medida": Vector2(0.5, 0.72), "fria": 0.0, "helada": 0.0, "piel": 0.0, "tinte": Color(1.0, 0.86, 0.66)},
	"cunaFria": {"puesto": "capsula", "vidrio": "vidrioCapsula", "medida": Vector2(0.5, 0.72), "fria": 0.4, "helada": 1.0, "piel": 0.22, "tinte": Color(0.68, 0.88, 0.98)},
	"cunaVacia": {"fria": 0.4},
	"camaFria": {"puesto": "cuna", "vidrio": "vidrioCama", "medida": Vector2(0.68, 1.56), "fria": 0.22, "helada": 0.8, "piel": 0.2, "tinte": Color(0.68, 0.88, 0.98)},
	"camaVacia": {"fria": 0.0},
}

var t                                        # el tablero
var _piezas := {}                            # look -> { mesh, tex }
var _puesto := {}
var _mats: Array = []                        # los materiales vivos (referencias débiles), para pasarles la luz
var _luz := Vector3(0, 1, 0)


func _init(tablero) -> void:
	t = tablero


func _pieza(look: String) -> Dictionary:
	if look == "capsula":                                  # es una pieza del tablero
		return t.pieza_de(look)
	if not _piezas.has(look):
		var raiz: Node = (load("res://art/capsulas/%s.glb" % look) as PackedScene).instantiate()
		_piezas[look] = {"mesh": t._buscar_malla(raiz).mesh, "tex": null if look.begins_with("vidrio") else t.textura3d("res://art/capsulas/%s.webp" % look)}
		raiz.free()
	return _piezas[look]


# Al cambiar de mapa: suelta lo que no se esté usando.
func soltar() -> void:
	_piezas.clear()
	_mats.clear()


func hay(quien: String) -> bool:
	return ResourceLoader.exists("res://art/capsulas/dormido_%s.glb" % quien)


# La luz de la cámara, cada cuadro, en el espacio del mundo.
func poner(luz: Vector3) -> void:
	if luz.is_equal_approx(_luz):
		return
	_luz = luz
	_mats = _mats.filter(func(r): return r.get_ref() != null)
	for r in _mats:
		r.get_ref().set_shader_parameter("luz", luz)


func _anotar(mat: ShaderMaterial) -> ShaderMaterial:
	mat.set_shader_parameter("luz", _luz)
	_mats.append(weakref(mat))
	return mat


func _fria(tex: Texture2D, escarcha: float) -> ShaderMaterial:
	var mat: ShaderMaterial = t._material(SH_FRIA, tex)
	mat.set_shader_parameter("penumbra_min", t.PEN_MIN_PIEZA)
	mat.set_shader_parameter("penumbra_max", t.PEN_MAX_PIEZA)
	mat.set_shader_parameter("escarcha", escarcha)
	return _anotar(mat)


func _malla(padre: Node3D, malla: Mesh, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(n)
	return n


# Una cápsula o una cuna: { nodo, mats }. quien: el id de la persona, o "" si va vacía.
func montar(padre: Node3D, look: String, quien: String = "") -> Dictionary:
	var p := _pieza(look)
	var mat := _fria(p.tex, TIPOS[look].fria)
	var nodo := _malla(padre, p.mesh, mat)
	return {"nodo": nodo, "mats": [mat] + llenar(nodo, look, quien)}


# Quien duerme y el vidrio, colgados de la carcasa. Devuelve sus materiales: llevan alfa y destello.
func llenar(nodo: Node3D, look: String, quien: String) -> Array:
	var tipo: Dictionary = TIPOS[look]
	if not tipo.has("puesto"):
		return []
	if _puesto.is_empty():
		_puesto = t.leer_json("res://art/capsulas/puesto.json")
	var mats := []
	if hay(quien):
		var c: Dictionary = _puesto[tipo.puesto]
		var p := _pieza("dormido_" + quien)
		var mat := _fria(p.tex, tipo.piel)
		mat.set_shader_parameter("grano", 14.0)
		var n := _malla(nodo, p.mesh, mat)
		var afuera := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(c.reclina)), Vector3(c.pie[0], c.pie[1], c.pie[2]))
		n.transform = afuera * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(c.girar)).scaled(Vector3.ONE * c.escala), Vector3(c.mover[0], c.mover[1], c.mover[2]))
		mats.append(mat)
	var v := _anotar(t._material(SH_VIDRIO, null, 1))
	v.set_shader_parameter("medida", tipo.medida)
	v.set_shader_parameter("helada", tipo.helada)
	v.set_shader_parameter("tinte", Vector3(tipo.tinte.r, tipo.tinte.g, tipo.tinte.b))
	v.set_shader_parameter("fase", float(quien.hash() % 100) * 0.07)
	_malla(nodo, _pieza(tipo.vidrio).mesh, v)
	mats.append(v)
	return mats
