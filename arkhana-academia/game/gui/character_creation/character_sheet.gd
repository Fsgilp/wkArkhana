extends Control

signal open_attributes
signal corruption_changed
signal corruption_focus_back
signal corruption_focus_requested(control: Control)
signal corruption_speed_changed(value: float)

const PREVIEW := preload("res://game/gui/character_creation/modular_preview.gd")
const EMBLEMS := preload("res://game/gui/character_creation/clan_emblems.gd")
const CORRUPTION_PANEL := preload("res://game/gui/character_creation/initial_corruption_panel.gd")
const ARTBOARD := Vector2(1300, 620)

var _appearance: Control
var _font: Font
var _board: HBoxContainer
var _preview: Control
var _emblem: TextureRect
var _labels: Dictionary = {}
var _values: Dictionary = {}
var _hair_row: HBoxContainer
var _attributes_button: Button
var _corruption_button: Button
var _corruption: Control


func setup(appearance: Control, button_factory: Callable, help_connector: Callable, corruption_record: RefCounted) -> void:
	_appearance = appearance
	_font = appearance.get("_font") as Font
	name = "CharacterSheet"
	anchor_left = 0.06
	anchor_top = 0.20
	anchor_right = 0.96
	anchor_bottom = 0.90
	_build()
	_attributes_button = button_factory.call("SheetAttributes", "ATTR_OPEN")
	_attributes_button.pressed.connect(func() -> void: open_attributes.emit())
	help_connector.call(_attributes_button, "ATTR_HELP_OPEN")
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	($SheetArtboard/SheetDetails.get_child(0) as VBoxContainer).add_child(actions)
	actions.add_child(_attributes_button)
	_attributes_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corruption_button = button_factory.call("SheetCorruption", "PC_OPEN")
	_corruption_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corruption_button.pressed.connect(open_corruption)
	help_connector.call(_corruption_button, "PC_INFO")
	actions.add_child(_corruption_button)
	_corruption = CORRUPTION_PANEL.new()
	_corruption.visible = false
	add_child(_corruption)
	_corruption.call("setup", _font, button_factory, corruption_record, help_connector)
	_corruption.connect("focus_back_requested", func() -> void: corruption_focus_back.emit())
	_corruption.connect("focus_requested", func(control: Control) -> void: corruption_focus_requested.emit(control))
	_corruption.connect("speed_changed", func(value: float) -> void: corruption_speed_changed.emit(value))
	set_corruption_available(false)
	resized.connect(_layout)
	_layout()


func _build() -> void:
	_board = HBoxContainer.new()
	_board.name = "SheetArtboard"
	_board.size = ARTBOARD
	_board.add_theme_constant_override("separation", 28)
	add_child(_board)
	var panel := PanelContainer.new()
	panel.name = "SheetDetails"
	panel.custom_minimum_size = Vector2(735, 620)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.03, 0.06, 0.10, 0.92)
	panel_style.border_color = Color(0.81, 0.66, 0.42, 0.65)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(6)
	panel_style.content_margin_left = 32
	panel_style.content_margin_right = 32
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", panel_style)
	_board.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	panel.add_child(content)
	_labels["identity"] = _label("SheetIdentityHeading", 27, Color("#e5c88c"))
	content.add_child(_labels["identity"])
	var identity := HBoxContainer.new()
	identity.add_theme_constant_override("separation", 16)
	content.add_child(identity)
	_emblem = TextureRect.new()
	_emblem.name = "SheetEmblem"
	_emblem.custom_minimum_size = Vector2(92, 92)
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	identity.add_child(_emblem)
	var identity_text := VBoxContainer.new()
	identity_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_child(identity_text)
	var name_label := _label("SheetName", 32, Color("#f4ead4"))
	name_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	name_label.custom_minimum_size.x = 480
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity_text.add_child(name_label)
	_values["name"] = name_label
	_values["clan"] = _label("SheetClan", 25, Color("#edca89"))
	identity_text.add_child(_values["clan"])
	_add_row(content, "sex", "CREATE_SEX")
	_add_row(content, "difficulty", "CREATE_DIFFICULTY")
	var separator := HSeparator.new()
	content.add_child(separator)
	_labels["appearance"] = _label("SheetAppearanceHeading", 27, Color("#e5c88c"))
	content.add_child(_labels["appearance"])
	_add_row(content, "style", "modular.style")
	_hair_row = _add_row(content, "hair", "modular.hair")
	_add_row(content, "shape", "modular.shape")
	_add_row(content, "eye", "modular.eye")
	_add_row(content, "skin", "modular.skin")

	var frame := Panel.new()
	frame.name = "SheetPortraitFrame"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.08, 0.11, 0.15, 0.94)
	frame_style.border_color = Color(0.87, 0.74, 0.47, 0.55)
	frame_style.set_border_width_all(1)
	frame_style.corner_radius_top_left = 130
	frame_style.corner_radius_top_right = 130
	frame_style.corner_radius_bottom_left = 8
	frame_style.corner_radius_bottom_right = 8
	frame.add_theme_stylebox_override("panel", frame_style)
	_board.add_child(frame)
	_preview = PREVIEW.new()
	_preview.name = "SheetPortrait"
	_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview.call("setup", _appearance.get("_data"))
	_preview.call("set_view", "face")
	frame.add_child(_preview)


func _label(node_name: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _add_row(parent: Control, key: String, text_key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "SheetRow_" + key
	row.add_theme_constant_override("separation", 16)
	parent.add_child(row)
	var heading := _label("SheetLabel_" + key, 25, Color("#e5c88c"))
	heading.custom_minimum_size.x = 275
	heading.set_meta("text_key", text_key)
	row.add_child(heading)
	var value := _label("SheetValue_" + key, 25, Color("#f4ead4"))
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(value)
	_labels[key] = heading
	_values[key] = value
	return row


func refresh_sheet(character_name: String, difficulty: String) -> bool:
	if not _appearance.call("is_valid_choice"):
		push_error("Cannot show the sheet with an invalid appearance.")
		return false
	var profile: Dictionary = _appearance.get("profile")
	var clans: Dictionary = _appearance.get("_clans")
	var emblem := EMBLEMS.texture(profile["clan_id"])
	if emblem == null or not _preview.call("set_profile", profile):
		push_error("Cannot load the character sheet portrait or emblem.")
		return false
	_emblem.texture = emblem
	_values["name"].text = character_name
	_values["clan"].text = clans[profile["clan_id"]]
	_values["sex"].text = tr("CREATE_BOY" if profile["sex"] == "male" else "CREATE_GIRL")
	_values["difficulty"].text = tr("CREATE_" + difficulty.to_upper())
	for item in [["style", "hair_style"], ["hair", "hair_color"], ["shape", "eye_shape"], ["eye", "eye_color"], ["skin", "skin_color"]]:
		_values[item[0]].text = tr("modular." + item[0] + "." + profile[item[1]])
	for key in ["sex", "difficulty", "style", "hair", "shape", "eye", "skin"]:
		_labels[key].text = tr(_labels[key].get_meta("text_key"))
	_labels["identity"].text = tr("CREATE_IDENTITY").to_upper()
	_labels["appearance"].text = tr("CREATE_APPEARANCE").to_upper()
	_attributes_button.text = tr("ATTR_OPEN")
	_corruption.call("refresh")
	set_corruption_available(not _corruption_button.disabled)
	_hair_row.visible = profile["hair_style"] != "bald"
	return true


func _layout() -> void:
	if _board == null:
		return
	var factor := minf(size.x / ARTBOARD.x, size.y / ARTBOARD.y)
	_board.scale = Vector2.ONE * factor
	_board.position = (size - ARTBOARD * factor) * 0.5


func set_corruption_available(enabled: bool) -> void:
	_corruption_button.disabled = not enabled
	var data: Dictionary = _corruption.get("record").snapshot()
	_corruption_button.text = tr("PC_OPEN") if data.is_empty() else tr("PC_TOTAL") % data["sum"]
	_corruption_button.tooltip_text = tr("PC_INFO" if enabled else "PC_LOCK")


func set_ceremony_speed(value: float) -> void:
	_corruption.get("tray").speed = value
	_corruption.call("refresh")


func open_corruption() -> void:
	if _corruption_button.disabled:
		return
	_board.hide()
	_corruption.show()
	_corruption.call("open")
	corruption_changed.emit()
	var roll: Button = _corruption.get("roll")
	if not roll.disabled:
		corruption_focus_requested.emit(roll)
	else:
		corruption_focus_back.emit()


func corruption_open() -> bool:
	return _corruption.visible


func close_corruption() -> bool:
	if not corruption_open():
		return false
	_corruption.get("tray").skip()
	_corruption.hide()
	_board.show()
	set_corruption_available(true)
	corruption_focus_requested.emit(_corruption_button)
	corruption_changed.emit()
	return true
