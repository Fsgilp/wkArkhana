extends Control

signal state_changed

const DATA_PATH := "res://assets/ui/character_creation/modular_v2/catalog.json"
const ASSET_DIR := "res://assets/ui/character_creation/modular_v2/"
const PREVIEW := preload("res://game/gui/character_creation/modular_preview.gd")
const EMBLEMS := preload("res://game/gui/character_creation/clan_emblems.gd")
const ARTBOARD := Vector2(1180, 500)

var preset_id := ""
var profile: Dictionary = {}
var _data: Dictionary
var _clans: Dictionary = {}
var _font: Font
var _help: Callable
var _board: Control
var _preview: Control
var _portrait_frame: Panel
var _emblem: TextureRect
var _clan_label: Label
var _style_buttons: Dictionary = {}
var _shape_buttons: Dictionary = {}
var _swatches: Dictionary = {}
var _value_labels: Dictionary = {}
var _view_buttons: Dictionary = {}
var _labels: Dictionary = {}
var _pending: Label
var _resources_ready := false
var _rng := RandomNumberGenerator.new()


func setup(font: Font, help_connector: Callable, clan_catalog: Dictionary) -> bool:
	if not font is FontFile:
		push_error("Modular appearance requires a scalable font file.")
		return false
	var scaled_font := font.duplicate(true) as FontFile
	scaled_font.multichannel_signed_distance_field = true
	scaled_font.msdf_size = 64
	_font = scaled_font
	_help = help_connector
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Cannot open modular appearance catalogue: " + error_string(FileAccess.get_open_error()))
		return false
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
		push_error("Invalid modular appearance catalogue: " + json.get_error_message())
		return false
	_data = json.data
	if not _validate_catalog(clan_catalog):
		return false
	_rng.randomize()
	_build()
	resized.connect(_layout)
	_layout()
	return true


func _validate_catalog(clan_catalog: Dictionary) -> bool:
	if _data.get("schema_version") != 2 or not clan_catalog.get("clans") is Array:
		push_error("Invalid modular appearance or clan catalogue.")
		return false
	for clan in clan_catalog["clans"]:
		_clans[clan["id"]] = clan["name"]
	if _clans.size() != 14:
		push_error("Modular appearance requires the 14 playable clans.")
		return false
	for collection in ["hair_styles", "hair_colors", "eye_colors", "skin_colors", "eye_shapes"]:
		if not _data.get(collection) is Array or _data[collection].is_empty():
			push_error("Missing modular appearance options: " + collection)
			return false
		var ids: Array = []
		for entry in _data[collection]:
			if not entry is Dictionary or not entry.get("id") is String or ids.has(entry["id"]):
				push_error("Invalid modular appearance option: " + collection)
				return false
			ids.append(entry["id"])
	if not _data.get("parts") is Dictionary or not _data.get("body") is Dictionary or not _data.get("base_defaults") is Dictionary or not _data.get("clan_defaults") is Dictionary:
		push_error("Incomplete modular appearance catalogue.")
		return false
	for sex in ["male", "female"]:
		if not _data["parts"].get(sex) is Dictionary or not _data["body"].get(sex) is Dictionary:
			push_error("Missing modular appearance model: " + sex)
			return false
		var parts: Array = [_data["body"][sex]]
		var neck_mask: Variant = _data["body"][sex].get("neck_mask")
		if not neck_mask is String or neck_mask.contains("..") or not ResourceLoader.exists(ASSET_DIR + neck_mask):
			push_error("Missing modular neckline mask for: " + sex)
			return false
		for style in _data["hair_styles"]:
			if not _data["parts"][sex].get(style["id"]) is Dictionary:
				push_error("Missing modular appearance hairstyle: " + str(style["id"]))
				return false
			var head: Dictionary = _data["parts"][sex][style["id"]]
			if head.has("refine_hair_edges") and not head["refine_hair_edges"] is bool:
				push_error("Invalid modular hair mask refinement: " + str(style["id"]))
				return false
			parts.append(head)
		for part in parts:
			if not part.get("width") is float or not part.get("height") is float or part["width"] <= 0 or part["height"] <= 0 or not part.get("eyes") is Array or part["eyes"].size() != 2:
				push_error("Missing modular eye anchors.")
				return false
			for eye in part["eyes"]:
				if not eye is Array or eye.size() != 2 or not eye[0] is float or not eye[1] is float:
					push_error("Invalid modular eye anchor.")
					return false
			if part["eyes"][1][0] <= part["eyes"][0][0]:
				push_error("Invalid modular eye spacing.")
				return false
			for key in ["image", "mask"]:
				if not part.get(key) is String or part[key].contains("..") or not ResourceLoader.exists(ASSET_DIR + part[key]):
					push_error("Missing modular appearance asset: " + str(part.get(key)))
					return false
	for clan in _clans:
		if not _valid_profile(_defaults(clan, "male")):
			push_error("Invalid modular appearance defaults for clan: " + clan)
			return false
	return true


func _defaults(clan: String, sex: String) -> Dictionary:
	var result: Dictionary = _data["base_defaults"].duplicate(true)
	result.merge(_data["clan_defaults"].get(clan, {}), true)
	result["version"] = 3
	result["clan_id"] = clan
	result["sex"] = sex
	return result


func _valid_profile(value: Dictionary) -> bool:
	if value.get("version") != 3 or not _clans.has(value.get("clan_id")) or not value.get("sex") in ["male", "female"]:
		return false
	for mapping in [["hair_style", "hair_styles"], ["hair_color", "hair_colors"], ["eye_color", "eye_colors"], ["skin_color", "skin_colors"], ["eye_shape", "eye_shapes"]]:
		var found := false
		for entry in _data[mapping[1]]:
			if entry["id"] == value.get(mapping[0]):
				found = true
				break
		if not found:
			return false
	return true


func available_clans() -> Array:
	return _clans.keys()


func supports_clan(clan: String) -> bool:
	return _clans.has(clan)


func open(clan: String, sex: String) -> bool:
	if not supports_clan(clan) or not sex in ["boy", "girl"]:
		push_error("Unsupported modular appearance identity: %s / %s" % [clan, sex])
		return false
	var model := "male" if sex == "boy" else "female"
	if profile.get("clan_id") != clan:
		profile = _defaults(clan, model)
	else:
		profile["sex"] = model
	_pending.visible = false
	_emblem.texture = EMBLEMS.texture(clan)
	refresh()
	return true


func invalidate_identity(_clan: String, _sex: String) -> void:
	pass


func _build() -> void:
	name = "AppearancePage"
	anchor_left = 0.06
	anchor_top = 0.20
	anchor_right = 0.96
	anchor_bottom = 0.90
	_board = HBoxContainer.new()
	_board.name = "ModularArtboard"
	_board.size = ARTBOARD
	_board.add_theme_constant_override("separation", 24)
	add_child(_board)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 660
	left.add_theme_constant_override("separation", 5)
	_board.add_child(left)
	var identity := HBoxContainer.new()
	identity.add_theme_constant_override("separation", 10)
	left.add_child(identity)
	_emblem = TextureRect.new()
	_emblem.custom_minimum_size = Vector2(42, 42)
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	identity.add_child(_emblem)
	_clan_label = _label("ModularClan", 28)
	_clan_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_child(_clan_label)
	_add_line(left, "style")
	var styles := HBoxContainer.new()
	styles.add_theme_constant_override("separation", 5)
	left.add_child(styles)
	for entry in _data["hair_styles"]:
		var id: String = entry["id"]
		var button := _button("Preset_" + id, 16)
		button.custom_minimum_size = Vector2(95, 78)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override("icon_max_width", 48)
		button.pressed.connect(_set_option.bind("hair_style", id))
		_help.call(button, "modular.help.style")
		styles.add_child(button)
		_style_buttons[id] = button
	for kind in ["hair", "eye", "skin"]:
		_add_line(left, kind)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 9)
		left.add_child(row)
		var buttons: Dictionary = {}
		for entry in _data[kind + "_colors"]:
			var id: String = entry["id"]
			var button := _button("Swatch_" + kind + "_" + id, 14)
			button.custom_minimum_size = Vector2(32, 29)
			button.toggle_mode = true
			var style := StyleBoxFlat.new()
			style.bg_color = Color(entry["hex"])
			style.border_color = Color("#d9c39c")
			style.set_border_width_all(1)
			style.set_corner_radius_all(15)
			button.add_theme_stylebox_override("normal", style)
			var selected := style.duplicate() as StyleBoxFlat
			selected.border_color = Color("#fff1c8")
			selected.set_border_width_all(3)
			button.add_theme_stylebox_override("pressed", selected)
			button.add_theme_stylebox_override("focus", selected)
			button.add_theme_stylebox_override("hover", selected)
			button.pressed.connect(_set_option.bind(kind + "_color", id))
			_help.call(button, "modular.help.palette")
			row.add_child(button)
			buttons[id] = button
		_swatches[kind] = buttons
	_add_line(left, "shape")
	var shapes := HBoxContainer.new()
	shapes.add_theme_constant_override("separation", 6)
	left.add_child(shapes)
	for entry in _data["eye_shapes"]:
		var id: String = entry["id"]
		var button := _button("Shape_" + id, 19)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 32
		button.toggle_mode = true
		button.pressed.connect(_set_option.bind("eye_shape", id))
		_help.call(button, "modular.help.shape")
		shapes.add_child(button)
		_shape_buttons[id] = button
	_labels["hint"] = _label("ModularHint", 16)
	left.add_child(_labels["hint"])
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	left.add_child(actions)
	for action in ["reset", "random"]:
		var button := _button("Modular_" + action, 19)
		button.custom_minimum_size = Vector2(145, 34)
		button.pressed.connect(_reset if action == "reset" else _randomize)
		_help.call(button, "modular.help." + action)
		actions.add_child(button)
		_labels[action] = button
	_pending = _label("AppearanceSheetPending", 18)
	_pending.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pending.visible = false
	left.add_child(_pending)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	_board.add_child(right)
	var preview_stage := Control.new()
	preview_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_child(preview_stage)
	_portrait_frame = Panel.new()
	_portrait_frame.name = "PortraitFrame"
	_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_portrait_frame.offset_left = 10
	_portrait_frame.offset_right = -10
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.08, 0.11, 0.15, 0.94)
	frame_style.border_color = Color(0.87, 0.74, 0.47, 0.55)
	frame_style.set_border_width_all(1)
	frame_style.corner_radius_top_left = 130
	frame_style.corner_radius_top_right = 130
	frame_style.corner_radius_bottom_left = 8
	frame_style.corner_radius_bottom_right = 8
	_portrait_frame.add_theme_stylebox_override("panel", frame_style)
	_portrait_frame.visible = false
	preview_stage.add_child(_portrait_frame)
	_preview = PREVIEW.new()
	_preview.name = "ModularPreview"
	_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview.call("setup", _data)
	preview_stage.add_child(_preview)
	var preview_clan := _label("ModularPreviewClan", 25)
	preview_clan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_clan.add_theme_color_override("font_color", Color("#e5c88c"))
	right.add_child(preview_clan)
	_labels["preview_clan"] = preview_clan
	var caption := _label("ModularCaption", 14)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(caption)
	_labels["caption"] = caption
	var views := HBoxContainer.new()
	views.alignment = BoxContainer.ALIGNMENT_CENTER
	views.add_theme_constant_override("separation", 8)
	right.add_child(views)
	for mode in ["full", "face"]:
		var button := _button("View_" + mode, 19)
		button.custom_minimum_size = Vector2(145, 35)
		button.toggle_mode = true
		var active_style := button.get_theme_stylebox("pressed").duplicate() as StyleBoxFlat
		active_style.bg_color = Color("#54452e")
		button.add_theme_stylebox_override("pressed", active_style)
		button.pressed.connect(_set_view.bind(mode))
		_help.call(button, "modular.help.view")
		views.add_child(button)
		_view_buttons[mode] = button


func _add_line(parent: Control, key: String) -> void:
	var line := HBoxContainer.new()
	parent.add_child(line)
	var title := _label("Title_" + key, 20)
	title.add_theme_color_override("font_color", Color("#e5c88c"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(title)
	_labels[key] = title
	var value := _label("Value_" + key, 17)
	line.add_child(value)
	_value_labels[key] = value


func _label(node_name: String, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f1dfb9"))
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color(0.03, 0.06, 0.10, 0.88)
	backing.content_margin_left = 5
	backing.content_margin_right = 5
	backing.set_corner_radius_all(3)
	label.add_theme_stylebox_override("normal", backing)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _button(node_name: String, font_size: int) -> Button:
	var button := Button.new()
	button.name = node_name
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#f2e7d2"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.07, 0.11, 0.92)
	style.border_color = Color(0.81, 0.66, 0.42, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	button.add_theme_stylebox_override("normal", style)
	var selected := style.duplicate() as StyleBoxFlat
	selected.bg_color = Color(0.12, 0.22, 0.30, 0.98)
	selected.border_color = Color("#edca89")
	selected.set_border_width_all(2)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover", selected)
	button.add_theme_stylebox_override("focus", selected)
	return button


func _layout() -> void:
	if _board == null:
		return
	var factor := minf(size.x / ARTBOARD.x, size.y / ARTBOARD.y)
	_board.scale = Vector2.ONE * factor
	_board.position = (size - ARTBOARD * factor) * 0.5


func refresh() -> void:
	if profile.is_empty():
		return
	preset_id = profile["hair_style"]
	_clan_label.text = str(_clans[profile["clan_id"]]) + " · " + tr("appearance.initial")
	_labels["preview_clan"].text = str(_clans[profile["clan_id"]])
	for key in ["style", "hair", "eye", "skin", "shape"]:
		_labels[key].text = tr("modular." + key)
	for id in _style_buttons:
		var button: Button = _style_buttons[id]
		button.text = tr("modular.style." + id)
		button.tooltip_text = button.text
		button.button_pressed = id == profile["hair_style"]
		var path: String = _data["parts"][profile["sex"]][id]["image"]
		button.icon = load(ASSET_DIR + path) as Texture2D
	_value_labels["style"].text = tr("modular.style." + profile["hair_style"])
	for kind in ["hair", "eye", "skin"]:
		var current: String = profile[kind + "_color"]
		_value_labels[kind].text = tr("modular." + kind + "." + current)
		for id in _swatches[kind]:
			var button: Button = _swatches[kind][id]
			button.button_pressed = id == current
			button.disabled = kind == "hair" and profile["hair_style"] == "bald"
			button.tooltip_text = tr("modular." + kind + "." + id)
	for id in _shape_buttons:
		var button: Button = _shape_buttons[id]
		button.text = tr("modular.shape." + id)
		button.button_pressed = id == profile["eye_shape"]
	for mode in _view_buttons:
		var button: Button = _view_buttons[mode]
		button.text = tr("modular.view." + mode)
		button.button_pressed = mode == _preview.get("view_mode")
	for action in ["reset", "random"]:
		_labels[action].text = tr("modular." + action)
	_labels["caption"].text = tr("modular.caption").to_upper()
	_labels["hint"].text = tr("modular.hint.bald" if profile["hair_style"] == "bald" else "modular.hint")
	_pending.text = tr("appearance.sheet.pending")
	_resources_ready = _preview.call("set_profile", profile)
	if not _resources_ready:
		_labels["hint"].text = tr("modular.error.assets")
	state_changed.emit()


func _set_option(key: String, value: String) -> void:
	var updated := profile.duplicate()
	updated[key] = value
	if key == "hair_color" and profile["hair_style"] == "bald":
		return
	if not _valid_profile(updated):
		push_error("Invalid modular appearance selection: %s / %s" % [key, value])
		return
	profile = updated
	refresh()


func _set_view(mode: String) -> void:
	if not mode in ["full", "face"]:
		push_error("Invalid modular appearance view: " + mode)
		return
	_preview.call("set_view", mode)
	_portrait_frame.visible = mode == "face"
	refresh()


func _reset() -> void:
	profile = _defaults(profile["clan_id"], profile["sex"])
	refresh()


func _randomize() -> void:
	for mapping in [["hair_style", "hair_styles"], ["hair_color", "hair_colors"], ["eye_color", "eye_colors"], ["skin_color", "skin_colors"], ["eye_shape", "eye_shapes"]]:
		var options: Array = _data[mapping[1]]
		profile[mapping[0]] = options[_rng.randi_range(0, options.size() - 1)]["id"]
	refresh()


func is_valid_choice() -> bool:
	return _resources_ready and _valid_profile(profile)


func show_sheet_pending() -> void:
	_pending.visible = true
