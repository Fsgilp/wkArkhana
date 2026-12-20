extends Control

const MATERIAL_SHADER := preload("res://game/gui/character_creation/modular_material.gdshader")
const ASSET_DIR := "res://assets/ui/character_creation/modular_v2/"

var catalog: Dictionary
var profile: Dictionary
var view_mode := "full"
var _canvas: Control
var _head: TextureRect
var _body: TextureRect
var _head_material: ShaderMaterial
var _body_material: ShaderMaterial
var _textures: Dictionary = {}


func setup(data: Dictionary) -> void:
	catalog = data
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas = Control.new()
	_canvas.clip_contents = true
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)
	_head = _make_part(false)
	_body = _make_part(true)
	resized.connect(_layout_parts)


func _make_part(is_body: bool) -> TextureRect:
	var node := TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_SCALE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = MATERIAL_SHADER
	mat.set_shader_parameter("body", is_body)
	node.material = mat
	if is_body:
		_body_material = mat
	else:
		_head_material = mat
	_canvas.add_child(node)
	return node


func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		var resource := load(ASSET_DIR + path) as Texture2D
		if resource == null:
			push_error("Missing modular appearance resource: " + path)
			return null
		_textures[path] = resource
	return _textures[path]


func set_profile(value: Dictionary) -> bool:
	profile = value.duplicate()
	var sex: String = profile["sex"]
	var head: Dictionary = catalog["parts"][sex][profile["hair_style"]]
	var body: Dictionary = catalog["body"][sex]
	_head.texture = null
	_body.texture = null
	var head_texture := _texture(head["image"])
	var body_texture := _texture(body["image"])
	var head_mask := _texture(head["mask"])
	var body_mask := _texture(body["mask"])
	var neck_mask := _texture(body["neck_mask"])
	if head_texture == null or body_texture == null or head_mask == null or body_mask == null or neck_mask == null:
		return false
	if head_texture.get_size() != Vector2(head["width"], head["height"]) or head_mask.get_size() != head_texture.get_size() or body_texture.get_size() != Vector2(body["width"], body["height"]) or body_mask.get_size() != body_texture.get_size() or neck_mask.get_size() != body_texture.get_size():
		push_error("Modular appearance asset dimensions do not match the catalogue.")
		return false
	_head.texture = head_texture
	_body.texture = body_texture
	_head_material.set_shader_parameter("material_mask", head_mask)
	_body_material.set_shader_parameter("material_mask", body_mask)
	_body_material.set_shader_parameter("neck_mask", neck_mask)
	_head_material.set_shader_parameter("source_texture", head_texture)
	_body_material.set_shader_parameter("source_texture", body_texture)
	_head_material.set_shader_parameter("eye_left", Vector2(head["eyes"][0][0], head["eyes"][0][1]))
	_head_material.set_shader_parameter("eye_right", Vector2(head["eyes"][1][0], head["eyes"][1][1]))
	_head_material.set_shader_parameter("image_size", Vector2(head["width"], head["height"]))
	_body_material.set_shader_parameter("image_size", Vector2(body["width"], body["height"]))
	_head_material.set_shader_parameter("refine_hair_edges", head.get("refine_hair_edges", false))
	for mat in [_head_material, _body_material]:
		mat.set_shader_parameter("skin_color", _palette("skin_colors", profile["skin_color"]))
		mat.set_shader_parameter("original_skin", profile["skin_color"] == "fair")
		mat.set_shader_parameter("eye_color", _palette("eye_colors", profile["eye_color"]))
		mat.set_shader_parameter("hair_color", _palette("hair_colors", profile["hair_color"]))
	for shape in catalog["eye_shapes"]:
		if shape["id"] == profile["eye_shape"]:
			_head_material.set_shader_parameter("eye_scale", float(shape["scale"]))
			break
	_layout_parts()
	return true


func _palette(key: String, id: String) -> Vector3:
	for entry in catalog[key]:
		if entry["id"] == id:
			var color := Color(entry["hex"])
			return Vector3(color.r, color.g, color.b)
	push_error("Invalid modular appearance color: " + id)
	return Vector3.ZERO


func set_view(value: String) -> void:
	view_mode = value
	_layout_parts()


func _layout_parts() -> void:
	if profile.is_empty() or _head == null or _body == null:
		return
	var head: Dictionary = catalog["parts"][profile["sex"]][profile["hair_style"]]
	var body: Dictionary = catalog["body"][profile["sex"]]
	var head_eyes: Array = head["eyes"]
	var body_eyes: Array = body["eyes"]
	var head_scale: float = (body_eyes[1][0] - body_eyes[0][0]) / (head_eyes[1][0] - head_eyes[0][0])
	var head_pos := Vector2(body_eyes[0][0] - head_eyes[0][0] * head_scale, body_eyes[0][1] - head_eyes[0][1] * head_scale)
	var view_size := Vector2(620, 690) if view_mode == "face" else Vector2(450, 1024)
	var view_scale := 2.4 if view_mode == "face" else 1.0
	var view_offset := Vector2(310.0 - (body_eyes[0][0] + body_eyes[1][0]) * 0.5 * view_scale, -5.0) if view_mode == "face" else Vector2(-159, 0)
	var fit := minf(size.x / view_size.x, size.y / view_size.y)
	_canvas.position = (size - view_size * fit) * 0.5
	_canvas.size = view_size * fit
	_head.position = (view_offset + head_pos * view_scale) * fit
	_head.size = Vector2(head["width"], head["height"]) * head_scale * view_scale * fit
	_body.position = view_offset * fit
	_body.size = Vector2(body["width"], body["height"]) * view_scale * fit
