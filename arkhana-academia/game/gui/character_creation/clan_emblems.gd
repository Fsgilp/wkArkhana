extends RefCounted

const PATHS := {
	"phalantas": "res://assets/ui/character_creation/emblems/phalantas.png",
	"helena": "res://assets/ui/character_creation/emblems/helena.png",
	"kali": "res://assets/ui/character_creation/emblems/kali.png",
	"irio": "res://assets/ui/character_creation/emblems/irio.png",
	"orfeo": "res://assets/ui/character_creation/emblems/orfeo.png",
	"alauri": "res://assets/ui/character_creation/emblems/alauri.png",
	"vessa": "res://assets/ui/character_creation/emblems/vessa.png",
	"aldaleon": "res://assets/ui/character_creation/emblems/aldaleon.png",
	"brisea": "res://assets/ui/character_creation/emblems/brisea.png",
	"portos": "res://assets/ui/character_creation/emblems/portos.png",
	"dominari": "res://assets/ui/character_creation/emblems/dominari.png",
	"vendhimia": "res://assets/ui/character_creation/emblems/vendhimia.png",
	"firan": "res://assets/ui/character_creation/emblems/firan.png",
	"orestes": "res://assets/ui/character_creation/emblems/orestes.png"
}


static func texture(id: String) -> Texture2D:
	if not PATHS.has(id):
		push_error("Missing clan emblem mapping: " + id)
		return null
	var image := load(PATHS[id]) as Texture2D
	if image == null:
		push_error("Cannot load clan emblem: " + str(PATHS[id]))
	return image


static func view(id: String, extent: float) -> TextureRect:
	var image := TextureRect.new()
	image.name = "Emblem_" + id
	image.texture = texture(id)
	image.custom_minimum_size = Vector2(extent, extent)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image
