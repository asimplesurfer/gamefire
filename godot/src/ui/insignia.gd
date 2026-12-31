extends TextureRect
# La insignia de una habilidad: una medalla con el dibujo de lo que hace (las hace
# tools/arte/insignias.mjs, en art/insignias/<habilidad>.webp). El color del esmalte dice de qué
# tipo es. Lo que hace, con palabras, lo cuenta el globo de la interfaz (ver globo, en hud.gd) o
# quien la muestre.

const Data = preload("res://src/data/data.gd")

const TIPOS := {"ataque": "Ataque", "defensa": "Defensa", "apoyo": "Apoyo", "movimiento": "Movimiento", "oficio": "Saber"}
const TONOS := {"ataque": Color("ffb28a"), "defensa": Color("9fd0ff"), "apoyo": Color("97f0c4"), "movimiento": Color("ffe08a"), "oficio": Color("d4bcff")}

var habilidad := ""


func _init(id: String = "", lado: float = 48.0) -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	custom_minimum_size = Vector2(lado, lado)
	poner(id)


func poner(id: String) -> void:
	habilidad = id
	var ruta := "res://art/insignias/%s.webp" % id
	texture = load(ruta) if id != "" and ResourceLoader.exists(ruta) else null


static func nombre(id: String) -> String:
	return str(Data.SKILLS.get(id, {}).get("name", id))


static func que_hace(id: String) -> String:
	return str(Data.SKILLS.get(id, {}).get("text", ""))


static func tipo(id: String) -> String:
	return str(TIPOS.get(str(Data.SKILLS.get(id, {}).get("tipo", "")), "Habilidad"))


static func tono(id: String) -> Color:
	return TONOS.get(str(Data.SKILLS.get(id, {}).get("tipo", "")), Color.WHITE)
