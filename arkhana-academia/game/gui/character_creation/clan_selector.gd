extends Control

const CATALOG_PATH := "res://assets/ui/character_creation/data/clans_catalog.json"
const PREVIEWS_PATH := "res://assets/ui/character_creation/data/clan_field_previews.json"
const EMBLEMS := preload("res://game/gui/character_creation/clan_emblems.gd")
const ASSET_DIR := "res://assets/ui/character_creation/field_previews/"
const ACADEMY_VARIANTS := {
	"aldaleon": {
		"boy": "res://assets/ui/character_creation/academy_uniforms/aldaleon_boy_academy.png",
		"girl": "res://assets/ui/character_creation/academy_uniforms/aldaleon_girl_academy.png"
	},
	"portos": {
		"boy": "res://assets/ui/character_creation/academy_uniforms/portos_boy_academy.png",
		"girl": "res://assets/ui/character_creation/academy_uniforms/portos_girl_academy.png"
	}
}

var catalog: Dictionary
var previews: Dictionary = {}
var inspected_id := ""
var confirmed_id := ""
var outfit := "academy"
var sex := "boy"
var _font: Font
var _academy: Dictionary
var _help_connector: Callable
var _buttons: Dictionary = {}
var _group_labels: Dictionary = {}
var _details: VBoxContainer
var _figure: TextureRect
var _academy_button: Button
var _field_button: Button
var _caption: Label
var _confirmation: Label
var appearance_clans: Array = []


func setup(font: Font, academy: Dictionary, help_connector: Callable) -> bool:
	_font = font
	_academy = academy
	_help_connector = help_connector
	var catalog_data := _read_json(CATALOG_PATH)
	var preview_data := _read_json(PREVIEWS_PATH)
	if catalog_data.is_empty() or preview_data.is_empty():
		return false
	if not catalog_data.has("clans") or not catalog_data.has("groups") or not preview_data.has("field_previews"):
		push_error("Clan selector data is missing required collections.")
		return false
	if not catalog_data["clans"] is Array or not catalog_data["groups"] is Array or not preview_data["field_previews"] is Array:
		push_error("Clan selector collections must be arrays.")
		return false
	if catalog_data["clans"].is_empty() or catalog_data["groups"].is_empty():
		push_error("Clan selector catalogue cannot be empty.")
		return false
	catalog = catalog_data
	for entry: Dictionary in preview_data["field_previews"]:
		var id: String = entry["clan_id"]
		if previews.has(id):
			push_error("Duplicate clan preview: " + id)
			return false
		previews[id] = entry
	var ids: Dictionary = {}
	for clan: Dictionary in catalog["clans"]:
		var id: String = clan["id"]
		if ids.has(id) or not previews.has(id):
			push_error("Missing or duplicate clan preview: " + id)
			return false
		ids[id] = true
	if ids.size() != previews.size():
		push_error("Clan preview IDs do not match the selector catalogue.")
		return false
	inspected_id = catalog["clans"][0]["id"]
	_build()
	refresh()
	return true


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open clan selector data %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return {}
	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	if error != OK or not json.data is Dictionary:
		push_error("Invalid clan selector data %s: %s" % [path, json.get_error_message()])
		return {}
	return json.data


func _build() -> void:
	name = "DirectClanSelector"
	anchor_left = 0.04
	anchor_top = 0.20
	anchor_right = 0.96
	anchor_bottom = 0.90
	var columns := HBoxContainer.new()
	columns.name = "SelectorColumns"
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	columns.add_theme_constant_override("separation", 20)
	add_child(columns)

	var catalog_scroll := _scroll("ClanCatalog", 0.27)
	columns.add_child(catalog_scroll)
	var groups := VBoxContainer.new()
	groups.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	groups.add_theme_constant_override("separation", 10)
	catalog_scroll.add_child(groups)
	for group: Dictionary in catalog["groups"]:
		var heading := _label("Group_" + str(group["id"]), 27, Color("#e5c88c"))
		groups.add_child(heading)
		_group_labels[group["id"]] = heading
		var grid := GridContainer.new()
		grid.columns = 1
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		groups.add_child(grid)
		for clan: Dictionary in catalog["clans"]:
			if clan["type"] != group["id"]:
				continue
			var button := _button("Clan_" + str(clan["id"]), 29)
			button.text = clan["name"]
			button.toggle_mode = true
			button.icon = EMBLEMS.texture(str(clan["id"]))
			button.expand_icon = true
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("icon_max_width", 88)
			button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			button.custom_minimum_size.y = 96
			button.pressed.connect(inspect.bind(str(clan["id"])))
			grid.add_child(button)
			_buttons[clan["id"]] = button

	var panel := PanelContainer.new()
	panel.name = "ClanDetailsPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 0.35
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.03, 0.06, 0.10, 0.92)
	panel_style.border_color = Color(0.81, 0.66, 0.42, 0.5)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 14
	panel_style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", panel_style)
	columns.add_child(panel)
	var detail_scroll := _scroll("ClanDetailsScroll", 1.0)
	panel.add_child(detail_scroll)
	_details = VBoxContainer.new()
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details.add_theme_constant_override("separation", 8)
	detail_scroll.add_child(_details)

	var preview := VBoxContainer.new()
	preview.name = "ClanPreview"
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview.size_flags_stretch_ratio = 0.38
	preview.add_theme_constant_override("separation", 8)
	columns.add_child(preview)
	_figure = TextureRect.new()
	_figure.name = "ClanFigure"
	_figure.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_figure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(_figure)
	var attire := HBoxContainer.new()
	attire.add_theme_constant_override("separation", 6)
	preview.add_child(attire)
	_academy_button = _button("AcademyOutfit", 27)
	_field_button = _button("FieldOutfit", 27)
	for button in [_academy_button, _field_button]:
		button.toggle_mode = true
		button.custom_minimum_size.y = 48
		attire.add_child(button)
	_academy_button.pressed.connect(_set_outfit.bind("academy"))
	_field_button.pressed.connect(_set_outfit.bind("field"))
	_help_connector.call(_academy_button, "CLAN_HELP_ACADEMY")
	_help_connector.call(_field_button, "CLAN_HELP_FIELD")
	_caption = _label("OutfitCaption", 24, Color("#f6e5c3"))
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var caption_backing := StyleBoxFlat.new()
	caption_backing.bg_color = Color(0.03, 0.06, 0.10, 0.88)
	caption_backing.set_corner_radius_all(3)
	_caption.add_theme_stylebox_override("normal", caption_backing)
	preview.add_child(_caption)
	_confirmation = _label("ClanConfirmation", 21, Color("#edca89"))
	_confirmation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirmation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview.add_child(_confirmation)


func _scroll(node_name: String, ratio: float) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.name = node_name
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = ratio
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	return scroll


func _label(node_name: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _button(node_name: String, font_size: int) -> Button:
	var button := Button.new()
	button.name = node_name
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#eadfc8"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.03, 0.07, 0.11, 0.92)
	normal.border_color = Color(0.81, 0.66, 0.42, 0.42)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 8
	normal.content_margin_right = 8
	button.add_theme_stylebox_override("normal", normal)
	var selected := normal.duplicate() as StyleBoxFlat
	selected.bg_color = Color(0.12, 0.22, 0.30, 0.98)
	selected.border_color = Color("#edca89")
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover", selected)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#edca89")
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	return button


func inspect(id: String) -> void:
	if not _buttons.has(id):
		push_error("Unknown clan inspected: " + id)
		return
	inspected_id = id
	refresh()


func _set_outfit(value: String) -> void:
	outfit = value
	_refresh_figure()


func set_sex(value: String) -> void:
	sex = value
	if is_instance_valid(_figure):
		_refresh_figure()


func confirm() -> String:
	confirmed_id = inspected_id
	_refresh_confirmation()
	return confirmed_id


func refresh() -> void:
	if not is_instance_valid(_details):
		return
	for group: Dictionary in catalog["groups"]:
		(_group_labels[group["id"]] as Label).text = tr("CLAN_GROUP_" + str(group["id"]).to_upper())
	for id in _buttons:
		(_buttons[id] as Button).button_pressed = id == inspected_id
	for child in _details.get_children():
		_details.remove_child(child)
		child.queue_free()
	var clan := _current_clan()
	var key := "CLAN_" + inspected_id.to_upper() + "_"
	var type_text := tr("CLAN_GROUP_" + str(clan["type"]).to_upper())
	if clan["element"] != null:
		type_text += " · " + tr(key + "ELEMENT")
	_add_detail(type_text, 26, Color("#e5c88c"))
	var heading := HBoxContainer.new()
	heading.name = "ClanDetailHeading"
	heading.add_theme_constant_override("separation", 10)
	_details.add_child(heading)
	heading.add_child(EMBLEMS.view(inspected_id, 128))
	var heading_text := VBoxContainer.new()
	heading_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading_text.alignment = BoxContainer.ALIGNMENT_CENTER
	heading.add_child(heading_text)
	var clan_name := _label("ClanDetailName", 48, Color("#f1d5a5"))
	clan_name.text = str(clan["name"])
	clan_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading_text.add_child(clan_name)
	var alias := _label("ClanDetailAlias", 29, Color("#f1dfb9"))
	alias.text = tr(key + "ALIAS")
	alias.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading_text.add_child(alias)
	_add_detail(tr(key + "DESCRIPTION"), 27, Color("#f1dfb9"))
	_add_help_heading("CLAN_BONUSES", "CLAN_HELP_BONUSES")
	for index in clan["bonuses"].size():
		_add_detail("◆  " + tr(key + "BONUSES_" + str(index + 1)), 26, Color("#f1dfb9"))
	_add_help_heading("CLAN_PENALTIES", "CLAN_HELP_PENALTIES")
	for index in clan["penalties"].size():
		_add_detail("◆  " + tr(key + "PENALTIES_" + str(index + 1)), 26, Color("#f1dfb9"))
	_add_detail(tr("CLAN_COLORS"), 28, Color("#e5c88c"))
	var palette := HBoxContainer.new()
	palette.name = "ClanPalette"
	palette.add_theme_constant_override("separation", 8)
	_details.add_child(palette)
	for swatch: String in clan["display_swatches"]:
		var color := ColorRect.new()
		color.color = Color(swatch)
		color.custom_minimum_size = Vector2(18, 18)
		color.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		color.mouse_filter = Control.MOUSE_FILTER_IGNORE
		palette.add_child(color)
	var colors := _label("ColorNames", 26, Color("#f1dfb9"))
	colors.text = tr(key + "CANONICAL_COLORS")
	colors.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colors.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	palette.add_child(colors)
	_academy_button.text = tr("CLAN_ACADEMY")
	_field_button.text = tr("CLAN_FIELD")
	_refresh_figure()
	_refresh_confirmation()


func _current_clan() -> Dictionary:
	for clan: Dictionary in catalog["clans"]:
		if clan["id"] == inspected_id:
			return clan
	push_error("Inspected clan is absent from catalogue: " + inspected_id)
	return {}


func _add_detail(text: String, font_size: int, color: Color) -> void:
	var label := _label("Detail", font_size, color)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.add_child(label)


func _add_help_heading(text_key: String, help_key: String) -> void:
	var button := _button("Heading_" + text_key, 28)
	button.add_theme_color_override("font_color", Color("#e5c88c"))
	button.text = tr(text_key)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 35
	_help_connector.call(button, help_key)
	_details.add_child(button)


func academy_texture(clan_id: String, selected_sex: String) -> Texture2D:
	if not _academy.has(selected_sex):
		push_error("Unknown academy preview sex: " + selected_sex)
		return null
	if not ACADEMY_VARIANTS.has(clan_id):
		return _academy[selected_sex]
	var variant: Dictionary = ACADEMY_VARIANTS[clan_id]
	var path: String = variant[selected_sex]
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("Cannot load academy uniform preview: " + path)
	return texture


func _refresh_figure() -> void:
	_academy_button.button_pressed = outfit == "academy"
	_field_button.button_pressed = outfit == "field"
	if outfit == "academy":
		_figure.texture = academy_texture(inspected_id, sex)
		_caption.text = tr("CLAN_ACADEMY_GENERIC") if _figure.texture != null else tr("CLAN_PREVIEW_UNAVAILABLE")
		return
	var entry: Dictionary = previews[inspected_id]
	var path := ASSET_DIR + str(entry["asset"]).get_file()
	var atlas := load(path) as Texture2D
	if atlas == null:
		push_error("Cannot load clan preview: " + path)
		_figure.texture = null
		_caption.text = tr("CLAN_PREVIEW_UNAVAILABLE")
		return
	var region: Array = entry["regions_px"][sex]
	var texture := AtlasTexture.new()
	texture.atlas = atlas
	texture.region = Rect2(float(region[0]), float(region[1]), float(region[2]), float(region[3]))
	_figure.texture = texture
	_caption.text = tr("CLAN_FIELD_EXAMPLE")


func _refresh_confirmation() -> void:
	_confirmation.text = ""
	if not confirmed_id.is_empty():
		var confirmed_name := ""
		for clan: Dictionary in catalog["clans"]:
			if clan["id"] == confirmed_id:
				confirmed_name = clan["name"]
				break
		_confirmation.text = tr("CLAN_CHOSEN_MESSAGE").replace("{clan}", confirmed_name)
		var key := "appearance.resume" if appearance_clans.has(confirmed_id) else "CLAN_QUIZ_APPEARANCE_PENDING"
		_confirmation.text += "\n" + tr(key)
