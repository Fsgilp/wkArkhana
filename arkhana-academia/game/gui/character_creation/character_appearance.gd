extends Control

signal state_changed

const EMBLEMS := preload("res://game/gui/character_creation/clan_emblems.gd")
const CATALOG := "res://assets/ui/character_creation/data/appearance_catalog.json"

var preset_id := ""
var outfit := "academy"
var _sex := ""
var _clan := ""
var _data: Dictionary = {}
var _profiles: Dictionary = {}
var _clan_names: Dictionary = {}
var _textures: Dictionary = {}
var _font: Font
var _connect_help: Callable
var _preset_buttons: Dictionary = {}
var _trait_buttons: Dictionary = {}
var _outfit_buttons: Dictionary = {}
var _figure: TextureRect
var _notice: Label
var _pending: Label
var _heading: Label
var _reset: Button
var _presets: HBoxContainer
var _emblem: TextureRect


func setup(font: Font, help_connector: Callable, clan_catalog: Dictionary) -> bool:
	_font = font
	_connect_help = help_connector
	if not clan_catalog.get("clans") is Array:
		push_error("Missing authorized clan catalogue for appearance.")
		return false
	for clan in clan_catalog["clans"]:
		_clan_names[clan["id"]] = clan["name"]
	var registry := _read_json(CATALOG)
	if registry.get("schema_version") != 1 or not registry.get("clans") is Dictionary:
		push_error("Invalid appearance catalogue.")
		return false
	for clan_id in registry["clans"]:
		if not _clan_names.has(clan_id) or not registry["clans"][clan_id] is String:
			push_error("Invalid appearance clan: " + str(clan_id))
			return false
		var profile := _read_json(registry["clans"][clan_id])
		if not _validate_profile(str(clan_id), profile):
			return false
		_profiles[clan_id] = profile
	_build()
	return true


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open appearance data %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
		push_error("Invalid appearance data %s: %s" % [path, json.get_error_message()])
		return {}
	return json.data


func _validate_profile(clan_id: String, profile: Dictionary) -> bool:
	if profile.get("schema_version") != 1 or profile.get("clan_id") != clan_id or profile.get("status") != "author_approved" or not profile.get("presets") is Array or not profile.get("atlas") is Dictionary:
		push_error("Invalid or unapproved appearance profile: " + clan_id)
		return false
	var atlas: Dictionary = profile["atlas"]
	if not atlas.get("size") is Array or atlas["size"].size() != 2 or not atlas.get("regions") is Dictionary:
		push_error("Invalid appearance atlas configuration: " + clan_id)
		return false
	for dimension in atlas["size"]:
		if not typeof(dimension) in [TYPE_INT, TYPE_FLOAT] or dimension <= 0:
			push_error("Invalid appearance atlas size: " + clan_id)
			return false
	var ids: Array = []
	var default_sexes: Array = []
	for preset in profile["presets"]:
		if not preset is Dictionary or not preset.get("id") is String or preset["id"].is_empty() or ids.has(preset["id"]) or preset.get("status") != "author_approved" or not preset.get("sexes") is Array or preset["sexes"].is_empty() or not preset.get("outfits") is Dictionary:
			push_error("Invalid or unapproved appearance preset: " + clan_id)
			return false
		ids.append(preset["id"])
		if preset["id"] == profile.get("default_preset_id"):
			default_sexes = preset["sexes"]
		for sex in preset["sexes"]:
			var region_key := "male" if sex == "boy" else "female"
			if not sex in ["boy", "girl"] or not atlas["regions"].get(region_key) is Array or atlas["regions"][region_key].size() != 4:
				push_error("Invalid appearance sex or region: " + clan_id)
				return false
			var region: Array = atlas["regions"][region_key]
			for value in region:
				if not typeof(value) in [TYPE_INT, TYPE_FLOAT]:
					push_error("Invalid appearance atlas region: " + clan_id)
					return false
			if region[0] < 0 or region[1] < 0 or region[2] <= 0 or region[3] <= 0 or region[0] + region[2] > atlas["size"][0] or region[1] + region[3] > atlas["size"][1]:
				push_error("Appearance region exceeds atlas: " + clan_id)
				return false
		for key in ["label_key", "hair_color_id", "eye_color_id", "skin_tone_id"]:
			if not preset.get(key) is String or preset[key].is_empty():
				push_error("Missing appearance text or trait: " + clan_id)
				return false
		if preset.has("sex_traits"):
			if not preset["sex_traits"] is Dictionary:
				push_error("Invalid appearance sex-specific traits: " + clan_id)
				return false
			for sex in preset["sex_traits"]:
				if not preset["sexes"].has(sex) or not preset["sex_traits"][sex] is Dictionary:
					push_error("Invalid appearance sex-specific traits: " + clan_id)
					return false
				for key in ["hair_color_id", "eye_color_id", "skin_tone_id"]:
					if not preset["sex_traits"][sex].get(key) is String or preset["sex_traits"][sex][key].is_empty():
						push_error("Missing appearance sex-specific trait: " + clan_id)
						return false
		for attire in ["academy", "expedition"]:
			if not preset["outfits"].get(attire) is Dictionary or not preset["outfits"][attire].get("resource_path") is String or not preset["outfits"][attire]["resource_path"].begins_with("res://"):
				push_error("Missing appearance resource path: " + clan_id)
				return false
	if not ids.has(profile.get("default_preset_id")) or not default_sexes.has("boy") or not default_sexes.has("girl"):
		push_error("Missing default appearance preset: " + clan_id)
		return false
	return true


func available_clans() -> Array:
	return _profiles.keys()


func supports_clan(clan: String) -> bool:
	return _profiles.has(clan)


func open(clan: String, sex: String) -> bool:
	if not supports_clan(clan) or not sex in ["boy", "girl"]:
		push_error("Appearance does not support clan or sex: %s / %s" % [clan, sex])
		return false
	var changed := _clan != clan or _sex != sex
	_data = _profiles[clan]
	if changed:
		preset_id = _data["default_preset_id"]
		outfit = "academy"
		_load_textures()
		_build_presets()
	_emblem.texture = EMBLEMS.texture(clan)
	_clan = clan
	_sex = sex
	_pending.visible = false
	refresh()
	return true


func invalidate_identity(clan: String, sex: String) -> void:
	if _clan != clan or _sex != sex:
		_clan = ""
		_sex = ""
		preset_id = ""
		outfit = "academy"


func _load_textures() -> void:
	_textures.clear()
	var size: Array = _data["atlas"]["size"]
	for preset in _data["presets"]:
		var textures: Dictionary = {}
		for attire in ["academy", "expedition"]:
			var path: String = preset["outfits"][attire]["resource_path"]
			var texture := load(path) as Texture2D
			if texture == null or texture.get_size() != Vector2(size[0], size[1]):
				push_error("Appearance atlas unavailable or invalid: " + path)
				textures[attire] = null
			else:
				textures[attire] = texture
		_textures[preset["id"]] = textures


func _build_presets() -> void:
	for child in _presets.get_children():
		_presets.remove_child(child)
		child.queue_free()
	_preset_buttons.clear()
	for preset in _data["presets"]:
		var id: String = preset["id"]
		var button := _button("Preset_" + id)
		button.toggle_mode = true
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override("icon_max_width", 120)
		button.custom_minimum_size = Vector2(120, 166)
		button.pressed.connect(_select_preset.bind(id))
		_connect_help.call(button, "appearance.help.preset")
		_presets.add_child(button)
		_preset_buttons[id] = button


func _build() -> void:
	name = "AppearancePage"
	anchor_left = 0.06
	anchor_top = 0.20
	anchor_right = 0.96
	anchor_bottom = 0.90
	var columns := HBoxContainer.new()
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	columns.add_theme_constant_override("separation", 20)
	add_child(columns)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 0.57
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.065, 0.105, 0.92)
	style.border_color = Color("#cda96f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	columns.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.name = "AppearanceScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	panel.add_child(scroll)
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 9)
	scroll.add_child(stack)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	stack.add_child(heading)
	_emblem = TextureRect.new()
	_emblem.name = "AppearanceEmblem"
	_emblem.custom_minimum_size = Vector2(88, 88)
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_emblem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(_emblem)
	_heading = _label("AppearanceHeading", 36)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.add_child(_heading)
	_presets = HBoxContainer.new()
	_presets.name = "AppearancePresets"
	_presets.add_theme_constant_override("separation", 8)
	stack.add_child(_presets)
	for attribute in ["hair", "eyes", "skin"]:
		var label := _button("Trait_" + attribute)
		label.alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.pressed.connect(func() -> void: pass)
		_connect_help.call(label, "appearance.help.traits")
		stack.add_child(label)
		_trait_buttons[attribute] = label
	_notice = _label("AppearanceNotice", 23)
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_notice)
	_reset = _button("AppearanceReset")
	_reset.pressed.connect(_reset_preset)
	_connect_help.call(_reset, "appearance.reset.tooltip")
	stack.add_child(_reset)
	_pending = _label("AppearanceSheetPending", 24)
	_pending.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pending.visible = false
	stack.add_child(_pending)
	var preview := VBoxContainer.new()
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_stretch_ratio = 0.43
	preview.add_theme_constant_override("separation", 8)
	columns.add_child(preview)
	_figure = TextureRect.new()
	_figure.name = "AppearanceFigure"
	_figure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_figure.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(_figure)
	var outfits := HBoxContainer.new()
	outfits.add_theme_constant_override("separation", 8)
	preview.add_child(outfits)
	for attire in ["academy", "expedition"]:
		var button := _button("AppearanceOutfit_" + attire)
		button.toggle_mode = true
		button.pressed.connect(_select_outfit.bind(attire))
		_connect_help.call(button, "appearance.outfit." + attire + ".tooltip")
		outfits.add_child(button)
		_outfit_buttons[attire] = button


func _label(node_name: String, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f1dfb9"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _button(node_name: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 48
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 25)
	button.add_theme_color_override("font_color", Color("#f2e7d2"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.07, 0.11, 0.9)
	style.border_color = Color(0.81, 0.66, 0.42, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(8)
	button.add_theme_stylebox_override("normal", style)
	var selected := style.duplicate() as StyleBoxFlat
	selected.bg_color = Color(0.12, 0.22, 0.30, 0.98)
	selected.border_color = Color("#edca89")
	selected.set_border_width_all(2)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover", selected)
	button.add_theme_stylebox_override("focus", selected)
	return button


func _atlas(id: String, attire: String, portrait: bool = false) -> AtlasTexture:
	if not _textures.has(id) or _textures[id].get(attire) == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = _textures[id][attire]
	var region: Array = _data["atlas"]["regions"]["male" if _sex == "boy" else "female"]
	atlas.region = Rect2(float(region[0]), float(region[1]), float(region[2]), minf(480.0, float(region[3])) if portrait else float(region[3]))
	return atlas


func refresh() -> void:
	if _sex.is_empty():
		return
	_heading.text = str(_clan_names[_clan]) + " · " + tr("appearance.initial")
	var missing := false
	for preset in _data["presets"]:
		var id: String = preset["id"]
		if not _preset_buttons.has(id):
			continue
		var button: Button = _preset_buttons[id]
		button.text = tr(preset["label_key"])
		var sex_supported: bool = preset["sexes"].has(_sex)
		button.icon = _atlas(id, outfit, true) if sex_supported else null
		button.disabled = not sex_supported or _textures[id]["academy"] == null or _textures[id]["expedition"] == null
		missing = missing or (sex_supported and button.disabled)
		button.tooltip_text = tr("appearance.outfit.unavailable") if button.disabled else tr("appearance.help.preset")
		button.set_meta("help_key", "appearance.outfit.unavailable" if button.disabled else "appearance.help.preset")
		button.button_pressed = id == preset_id
		if id == preset_id:
			var traits: Dictionary = preset.get("sex_traits", {}).get(_sex, preset)
			for attribute in ["hair", "eyes", "skin"]:
				var value_id: String = traits[{"hair": "hair_color_id", "eyes": "eye_color_id", "skin": "skin_tone_id"}[attribute]]
				_trait_buttons[attribute].text = tr("appearance." + attribute) + ": " + tr("appearance." + attribute + "." + value_id)
	for attire in _outfit_buttons:
		var button: Button = _outfit_buttons[attire]
		button.text = tr("appearance.outfit." + attire)
		button.button_pressed = attire == outfit
		button.disabled = _textures[preset_id][attire] == null
		button.tooltip_text = tr("appearance.outfit.unavailable") if button.disabled else tr("appearance.outfit." + attire + ".tooltip")
	_figure.texture = _atlas(preset_id, outfit)
	_notice.text = tr("appearance.outfit.unavailable") if missing else ""
	_reset.text = tr("appearance.reset")
	_pending.text = tr("appearance.sheet.pending")
	state_changed.emit()


func _select_preset(id: String) -> void:
	if not _preset_buttons.has(id) or (_preset_buttons[id] as Button).disabled:
		return
	preset_id = id
	refresh()


func _select_outfit(value: String) -> void:
	if not _outfit_buttons.has(value) or (_outfit_buttons[value] as Button).disabled:
		return
	outfit = value
	refresh()


func _reset_preset() -> void:
	_select_preset(str(_data["default_preset_id"]))


func is_valid_choice() -> bool:
	return supports_clan(_clan) and _preset_buttons.has(preset_id) and not (_preset_buttons[preset_id] as Button).disabled and _figure.texture != null


func show_sheet_pending() -> void:
	_pending.visible = true
	(_pending.get_parent().get_parent() as ScrollContainer).ensure_control_visible(_pending)
