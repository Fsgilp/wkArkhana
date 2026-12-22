extends Control

const MENU_STRINGS_PATH := "res://assets/ui/main_menu/data/menu_strings.csv"
const CREDITS_PATH := "res://assets/ui/main_menu/data/credits.json"
const STYLE_PATH := "res://assets/ui/main_menu/data/menu_style.json"
const MENU_SETTINGS_PATH := "user://main_menu_settings.cfg"
const SAVE_PATH_PATTERN := "user://save_%d.json"
const P0_ENTRY_SCENE := "res://game/rooms/dormitorio/room_dormitorio.tscn"
const IMPORTED_SPANISH_TRANSLATION := "res://assets/ui/main_menu/data/menu_strings.es.translation"
const IMPORTED_ENGLISH_TRANSLATION := "res://assets/ui/main_menu/data/menu_strings.en.translation"
const POPUP_CURSOR := preload("res://game/gui/popup_cursor.gd")
const SWITCH_OFF := preload("res://assets/ui/character_creation/attribute_switch_off.svg")
const SWITCH_ON := preload("res://assets/ui/character_creation/attribute_switch_on.svg")
const RADIO_OFF := preload("res://assets/ui/character_creation/attribute_radio_off.svg")
const RADIO_ON := preload("res://assets/ui/character_creation/attribute_radio_on.svg")
const SLOT_IDS := [1, 2, 3, 4]
const DIALOG_SCROLL_STEP := 72
const AMBIENCE_KEYS := {
	"sunset": "OPTIONS_SUNSET",
	"dawn": "OPTIONS_DAWN",
	"night": "OPTIONS_NIGHT",
	"auguste": "OPTIONS_AUGUSTE",
}

var _style: Dictionary = {}
var _options_font: Font
var _credits: Dictionary = {}
var _main_buttons: Dictionary = {}
var _save_records: Dictionary = {}
var _current_view := ""
var _confirm_action := ""
var _license_return_view := "credits"
var _focused_before_view: Control
var _ambience_motion := true
var _ambience := "sunset"
var _strings_loaded := false
var _death_recovery_load := false
var _keep_popochiu_gui_hidden := true
var _background: TextureRect
var _vignette: ColorRect
var _fog: ColorRect
var _mood_overlay: ColorRect
var _particles: Control
var _menu_column: VBoxContainer
var _brand_image: TextureRect
var _subtitle_label: Label
var _year_label: Label
var _menu_stack: VBoxContainer
var _overlay: ColorRect
var _dialog_panel: PanelContainer
var _dialog_header: VBoxContainer
var _dialog_scroll: ScrollContainer
var _dialog_content: VBoxContainer
var _dialog_footer: VBoxContainer
var _active_animation: Tween
var _camera_animation: Tween
var _buttons_by_key: Dictionary = {}
var _popup_cursor := POPUP_CURSOR.new()


func _ready() -> void:
	add_child(_popup_cursor)
	G.hide_interface()
	G.shown.connect(_on_popochiu_gui_shown)
	call_deferred("_enforce_popochiu_gui_hidden")
	_style = _load_json_dictionary(STYLE_PATH, "menu style")
	var menu_font := load(_style.get("title_font", "res://assets/ui/main_menu/CormorantGaramond-Regular.ttf")) as Font
	if menu_font is FontFile:
		var scalable_font := menu_font.duplicate(true) as FontFile
		scalable_font.multichannel_signed_distance_field = true
		scalable_font.msdf_size = 64
		_options_font = scalable_font
	else:
		_options_font = menu_font
	if _options_font == null:
		push_error("Could not load the options font.")
	_load_menu_translations(MENU_STRINGS_PATH)
	_credits = _load_credit_catalog(CREDITS_PATH)
	_load_settings()
	_build_scene()
	_apply_settings()
	_refresh_saves()
	_localize(GameLocale.current_locale)
	GameLocale.locale_changed.connect(_on_locale_changed)
	MenuLauncher.launch_failed.connect(_on_launch_failed)
	if _buttons_by_key.has("MENU_NEW_GAME"):
		(_buttons_by_key["MENU_NEW_GAME"] as Button).grab_focus()


func _input(event: InputEvent) -> void:
	if (
		not _current_view.is_empty()
		and event is InputEventMouseButton
		and event.pressed
		and _dialog_scroll.get_global_rect().has_point(event.position)
	):
		var scroll_delta := maxi(
			1, roundi(DIALOG_SCROLL_STEP * maxf(event.factor, 1.0))
		)
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_dialog_scroll.scroll_vertical -= scroll_delta
			MOUSE_BUTTON_WHEEL_DOWN:
				_dialog_scroll.scroll_vertical += scroll_delta
			_:
				return
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if not _current_view.is_empty():
			_close_view()
		else:
			_show_confirmation("exit")
		get_viewport().set_input_as_handled()
	elif (
		not _current_view.is_empty()
		and event.keycode in [KEY_PAGEUP, KEY_PAGEDOWN, KEY_HOME, KEY_END]
	):
		var scrollbar := _dialog_scroll.get_v_scroll_bar()
		match event.keycode:
			KEY_PAGEUP:
				_dialog_scroll.scroll_vertical -= int(scrollbar.page)
			KEY_PAGEDOWN:
				_dialog_scroll.scroll_vertical += int(scrollbar.page)
			KEY_HOME:
				_dialog_scroll.scroll_vertical = 0
			KEY_END:
				_dialog_scroll.scroll_vertical = int(scrollbar.max_value - scrollbar.page)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		_layout_menu()


func _on_popochiu_gui_shown() -> void:
	_enforce_popochiu_gui_hidden()


func _enforce_popochiu_gui_hidden() -> void:
	if _keep_popochiu_gui_hidden and is_instance_valid(G.gui):
		G.gui.hide()


func _release_popochiu_gui() -> void:
	_keep_popochiu_gui_hidden = false


func _load_menu_translations(path: String) -> void:
	if not FileAccess.file_exists(path):
		if _load_imported_menu_translations():
			_strings_loaded = true
			return
		push_error("Menu localization CSV and imported translations are missing: " + path)
		return
	_strings_loaded = GameLocale.register_csv_translations(path, "Menu")


func _load_imported_menu_translations() -> bool:
	var spanish := load(IMPORTED_SPANISH_TRANSLATION) as Translation
	var english := load(IMPORTED_ENGLISH_TRANSLATION) as Translation
	if spanish == null or english == null:
		return false
	TranslationServer.add_translation(spanish)
	TranslationServer.add_translation(english)
	return true


func _load_credit_catalog(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Credits JSON is missing: " + path)
		return {"sections": [], "third_party": []}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open credits JSON: " + error_string(FileAccess.get_open_error()))
		return {"sections": [], "third_party": []}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or parsed.get("schema_version") != 1:
		push_error("Credits JSON has an invalid or unsupported schema.")
		return {"sections": [], "third_party": []}

	var valid_sections: Array[Dictionary] = []
	var source_sections: Variant = parsed.get("sections", [])
	if not source_sections is Array:
		push_error("Credits JSON 'sections' must be an array.")
	else:
		for section in source_sections:
			if _is_valid_credit_group(section, false):
				if not section.get("entries", []).is_empty():
					valid_sections.append(section)
			else:
				push_warning("Ignoring an invalid credits section.")

	var valid_third_party: Array[Dictionary] = []
	var third_party: Variant = parsed.get("third_party", [])
	if not third_party is Array:
		push_error("Credits JSON 'third_party' must be an array.")
	else:
		for group in third_party:
			if _is_valid_credit_group(group, true):
				if not group.get("entries", []).is_empty():
					valid_third_party.append(group)
			else:
				push_warning("Ignoring an invalid third-party credits entry.")
	return {"sections": valid_sections, "third_party": valid_third_party}


func _is_valid_credit_group(value: Variant, is_third_party: bool) -> bool:
	if not value is Dictionary:
		return false
	if typeof(value.get("id")) != TYPE_STRING or value["id"].is_empty():
		return false
	if typeof(value.get("heading_key")) != TYPE_STRING or value["heading_key"].is_empty():
		return false
	if not value.get("entries", []) is Array:
		return false
	for entry in value.get("entries", []):
		if not entry is Dictionary or typeof(entry.get("name")) != TYPE_STRING or entry["name"].is_empty():
			return false
		if entry.has("role_key") and typeof(entry["role_key"]) != TYPE_STRING:
			return false
		if entry.has("detail_key") and typeof(entry["detail_key"]) != TYPE_STRING:
			return false
	if is_third_party and value.has("license_file"):
		var license_path: Variant = value["license_file"]
		if typeof(license_path) != TYPE_STRING or not license_path.begins_with("res://"):
			return false
	return true


func _load_json_dictionary(path: String, description: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("%s JSON is missing: %s" % [description, path])
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open %s JSON: %s" % [description, error_string(FileAccess.get_open_error())])
		return {}
	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not data is Dictionary:
		push_error("%s JSON must contain an object." % description.capitalize())
		return {}
	return data


func _load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(MENU_SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load main menu settings: " + error_string(error))
	var defaults: Dictionary = _style.get("defaults", {})
	_ambience_motion = config.get_value(
		"menu", "ambient_motion", defaults.get("ambient_motion", true)
	)
	if typeof(_ambience_motion) != TYPE_BOOL:
		push_warning("Invalid ambient-motion setting; using the menu default.")
		_ambience_motion = defaults.get("ambient_motion", true)
	_ambience = config.get_value("menu", "ambience", defaults.get("ambience", "sunset"))
	if typeof(_ambience) != TYPE_STRING or not AMBIENCE_KEYS.has(_ambience):
		push_warning("Invalid menu ambience preset; using sunset.")
		_ambience = "sunset"


func _save_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(MENU_SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not preserve existing main menu settings: " + error_string(error))
		return
	config.set_value(
		"menu", "fullscreen",
		DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	config.set_value("menu", "ambient_motion", _ambience_motion)
	config.set_value("menu", "ambience", _ambience)
	error = config.save(MENU_SETTINGS_PATH)
	if error != OK:
		push_error("Could not save main menu settings: " + error_string(error))


func _apply_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(MENU_SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load display settings: " + error_string(error))
	var fullscreen: Variant = config.get_value("menu", "fullscreen", false)
	if typeof(fullscreen) != TYPE_BOOL:
		push_warning("Invalid fullscreen setting; retaining the current window mode.")
	else:
		_set_fullscreen(fullscreen)
	_apply_ambience()


func _build_scene() -> void:
	var background_path: String = _style.get(
		"background_image", "res://assets/ui/main_menu/academy_background_v2.jpg"
	)
	var background_texture := load(background_path) as Texture2D
	if background_texture == null:
		push_error("Could not load the approved main menu background: " + background_path)
	else:
		_background = TextureRect.new()
		_background.name = "AcademyBackground"
		_background.texture = background_texture
		_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_background)

	_vignette = ColorRect.new()
	_vignette.name = "MenuVignette"
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.color = Color.WHITE
	_vignette.material = _make_vignette_material()
	add_child(_vignette)

	_mood_overlay = ColorRect.new()
	_mood_overlay.name = "MenuAtmosphere"
	_mood_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mood_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_mood_overlay)

	_fog = ColorRect.new()
	_fog.name = "AmbientFog"
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fog.material = _make_fog_material()
	add_child(_fog)

	var particle_script := load("res://game/gui/main_menu/menu_particles.gd") as Script
	if particle_script == null:
		push_error("Could not load the main menu particle effect.")
	else:
		_particles = Control.new()
		_particles.name = "AmbientParticles"
		_particles.set_script(particle_script)
		add_child(_particles)

	_create_menu_column()
	_overlay = ColorRect.new()
	_overlay.name = "MenuOverlay"
	_overlay.color = Color(0.015, 0.025, 0.045, 0.72)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)
	_dialog_panel = PanelContainer.new()
	_dialog_panel.name = "MenuDialogPanel"
	_dialog_panel.add_theme_stylebox_override("panel", _make_panel_style())
	_dialog_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.add_child(_dialog_panel)
	var panel_layout := VBoxContainer.new()
	panel_layout.add_theme_constant_override("separation", 12)
	panel_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialog_panel.add_child(panel_layout)
	_dialog_header = VBoxContainer.new()
	panel_layout.add_child(_dialog_header)
	_dialog_scroll = ScrollContainer.new()
	_dialog_scroll.name = "DialogScroll"
	_dialog_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dialog_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialog_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dialog_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_dialog_scroll.focus_mode = Control.FOCUS_ALL
	panel_layout.add_child(_dialog_scroll)
	_dialog_content = VBoxContainer.new()
	_dialog_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dialog_content.add_theme_constant_override("separation", 12)
	_dialog_scroll.add_child(_dialog_content)
	_dialog_footer = VBoxContainer.new()
	_dialog_footer.add_theme_constant_override("separation", 8)
	_dialog_footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_layout.add_child(_dialog_footer)
	_layout_menu()


func _create_menu_column() -> void:
	_menu_column = VBoxContainer.new()
	_menu_column.name = "MenuColumn"
	_menu_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu_column.add_theme_constant_override("separation", 14)
	add_child(_menu_column)

	var brand := VBoxContainer.new()
	brand.name = "Brand"
	brand.alignment = BoxContainer.ALIGNMENT_CENTER
	brand.add_theme_constant_override("separation", 4)
	_menu_column.add_child(brand)

	var logo_path: String = _style.get(
		"brand_image", "res://assets/ui/main_menu/arkhana_logo_gold.png"
	)
	var logo_texture := load(logo_path) as Texture2D
	if logo_texture == null:
		push_error("Could not load the approved ARKHANA logo: " + logo_path)
	else:
		_brand_image = TextureRect.new()
		_brand_image.name = "BrandLogo"
		_brand_image.texture = logo_texture
		_brand_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_brand_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		_brand_image.custom_minimum_size = Vector2(500, 140)
		_brand_image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_brand_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		brand.add_child(_brand_image)

	_subtitle_label = _new_label("MENU_SUBTITLE", 29, _theme_color("gold", Color("#EDCA89")))
	_subtitle_label.name = "MenuSubtitle"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_child(_subtitle_label)
	_year_label = _new_label("MENU_YEAR", 16, _theme_color("gold", Color("#EDCA89")))
	_year_label.name = "MenuYear"
	_year_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_child(_year_label)

	_menu_stack = VBoxContainer.new()
	_menu_stack.name = "MenuActions"
	_menu_stack.add_theme_constant_override("separation", 2)
	_menu_column.add_child(_menu_stack)

	for item in [
		["MENU_NEW_GAME", "_on_new_game"],
		["MENU_CONTINUE", "_on_continue"],
		["MENU_LOAD_GAME", "_on_load_game"],
		["MENU_OPTIONS", "_on_options"],
		["MENU_CREDITS", "_on_credits"],
		["MENU_EXIT", "_on_exit"],
	]:
		_add_menu_button(item[0], Callable(self, item[1]))


func _add_menu_button(key: String, action: Callable) -> void:
	var row := HBoxContainer.new()
	row.name = key + "Row"
	row.add_theme_constant_override("separation", 10)
	_menu_stack.add_child(row)
	var marker_space := Control.new()
	marker_space.custom_minimum_size.x = 16
	row.add_child(marker_space)
	var marker := ColorRect.new()
	marker.name = "SelectionDiamond"
	marker.color = _theme_color("gold", Color("#EDCA89"))
	marker.custom_minimum_size = Vector2(8, 8)
	marker.size = Vector2(8, 8)
	marker.rotation = PI / 4.0
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.visible = false
	marker_space.add_child(marker)
	marker.set_anchors_preset(Control.PRESET_CENTER)
	var button := Button.new()
	button.name = key
	button.text = _csv_text(key)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 48
	button.add_theme_font_override(
		"font", load(_style.get("title_font", "res://assets/ui/main_menu/CormorantGaramond-Regular.ttf"))
	)
	button.add_theme_font_size_override("font_size", 28)
	button.add_theme_color_override("font_color", _theme_color("text", Color("#F5EEDE")))
	button.add_theme_color_override("font_hover_color", _theme_color("highlight", Color("#F9E5BE")))
	button.add_theme_color_override("font_pressed_color", _theme_color("highlight", Color("#F9E5BE")))
	button.add_theme_color_override("font_focus_color", _theme_color("highlight", Color("#F9E5BE")))
	button.add_theme_stylebox_override("normal", _make_button_style(Color.TRANSPARENT))
	button.add_theme_stylebox_override("hover", _make_button_style(Color(0.84, 0.72, 0.51, 0.10)))
	button.add_theme_stylebox_override("focus", _make_button_style(Color(0.84, 0.72, 0.51, 0.08)))
	button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.84, 0.72, 0.51, 0.17)))
	button.add_theme_stylebox_override("disabled", _make_button_style(Color.TRANSPARENT))
	button.focus_entered.connect(_on_button_focus.bind(marker, true))
	button.focus_exited.connect(_on_button_focus.bind(marker, false))
	button.pressed.connect(action)
	row.add_child(button)
	_buttons_by_key[key] = button
	_main_buttons[key] = {"button": button, "marker": marker}


func _layout_menu() -> void:
	if not is_instance_valid(_menu_column):
		return
	var view_size := get_viewport_rect().size
	if is_instance_valid(_background):
		_background.pivot_offset = view_size * 0.5
	var scale_factor := minf(view_size.x / 1920.0, view_size.y / 1080.0)
	var margin: float = float(_style.get("layout", {}).get("margin_reference_px", 77))
	var max_width: float = float(_style.get("layout", {}).get("menu_max_width_reference_px", 620))
	var left_margin := clampf(margin * scale_factor, 20.0, 77.0)
	var column_width := minf(max_width * scale_factor, view_size.x * 0.48)
	_menu_column.position = Vector2(left_margin, view_size.y * 0.055)
	_menu_column.size = Vector2(column_width, view_size.y * 0.89)
	_menu_column.alignment = BoxContainer.ALIGNMENT_CENTER
	if is_instance_valid(_brand_image):
		var logo_width := column_width * 0.82
		var logo_aspect: float = _brand_image.texture.get_size().x / _brand_image.texture.get_size().y
		_brand_image.custom_minimum_size = Vector2(
			logo_width,
			minf(logo_width / logo_aspect, view_size.y * 0.28)
		)
	if is_instance_valid(_dialog_panel):
		if _current_view in ["options", "credits", "confirmation", "load"]:
			var compact_heights := {
				"options": 430, "credits": 380,
				"confirmation": 260 if _confirm_action == "new_game" else 230, "load": 470
			}
			var compact_size := Vector2(570, compact_heights[_current_view])
			var compact_scale := minf(
				maxf(1.0, scale_factor * 1.5),
				minf((view_size.x - 36.0) / compact_size.x, (view_size.y - 36.0) / compact_size.y)
			)
			_dialog_panel.scale = Vector2.ONE * compact_scale
			_dialog_panel.size = compact_size
			_dialog_panel.position = (view_size - _dialog_panel.size * compact_scale) * 0.5
			return
		_dialog_panel.scale = Vector2.ONE
		var panel_height := 930.0 * scale_factor
		var panel_size := Vector2(
			minf(900.0 * scale_factor, view_size.x - 36.0),
			minf(panel_height, view_size.y - 36.0)
		)
		_dialog_panel.size = panel_size
		_dialog_panel.position = (view_size - _dialog_panel.size) * 0.5


func _new_label(key: String, font_size: int, color: Color) -> Label:
	return _new_plain_label(_csv_text(key), font_size, color)


func _new_plain_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override(
		"font", _options_font if _current_view in ["options", "credits", "confirmation", "load"] else load(_style.get("title_font", "res://assets/ui/main_menu/CormorantGaramond-Regular.ttf"))
	)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_vignette_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	float left_shade = 1.0 - smoothstep(0.10, 0.66, uv.x);
	float lower_shade = smoothstep(0.76, 1.0, uv.y) * 0.32;
	float edge = smoothstep(0.48, 0.82, distance(uv, vec2(0.54, 0.46))) * 0.32;
	float alpha = clamp(max(left_shade * 0.77, lower_shade + edge), 0.0, 0.84);
	COLOR = vec4(vec3(0.015, 0.023, 0.043), alpha);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _make_fog_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	float band = exp(-pow((uv.y - 0.65 + sin(TIME * 0.035 + uv.x * 5.0) * 0.025) * 8.0, 2.0));
	float drift = 0.5 + 0.5 * sin(TIME * 0.07 + uv.x * 8.0);
	float alpha = band * drift * 0.075;
	COLOR = vec4(0.66, 0.72, 0.77, alpha);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _make_button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.content_margin_left = 12.0
	style.content_margin_right = 8.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	return style


func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.075, 0.11, 0.89)
	style.border_color = _theme_color("gold", Color("#EDCA89")).darkened(0.48)
	style.set_border_width_all(1)
	style.set_content_margin_all(30.0)
	return style


func _theme_color(key: String, fallback: Color) -> Color:
	var colors: Dictionary = _style.get("colors", {})
	var color_value: Variant = colors.get(key, fallback)
	if color_value is Color:
		return color_value
	if typeof(color_value) == TYPE_STRING:
		return Color.from_string(color_value, fallback)
	return fallback


func _on_button_focus(marker: ColorRect, focused: bool) -> void:
	if is_instance_valid(_active_animation) and _active_animation.is_valid():
		_active_animation.kill()
	marker.visible = focused
	if not focused:
		marker.modulate.a = 1.0
		return
	marker.modulate.a = 0.45
	_active_animation = create_tween().set_loops()
	_active_animation.tween_property(marker, "modulate:a", 1.0, 0.65)
	_active_animation.tween_property(marker, "modulate:a", 0.42, 0.65)


func _localize(_locale: String) -> void:
	if not _strings_loaded:
		return
	_subtitle_label.text = _csv_text("MENU_SUBTITLE")
	_year_label.text = _csv_text("MENU_YEAR")
	for key in _buttons_by_key:
		var button: Button = _buttons_by_key[key]
		button.text = _csv_text(key)
	_refresh_saves()
	if not _current_view.is_empty():
		_render_view(_current_view)


func _csv_text(key: String) -> String:
	var value := tr(key)
	if value != key:
		return value
	push_error("Main menu localization key is missing from the CSV: " + key)
	var error_text := tr("MENU_LOAD_ERROR")
	return "" if error_text == "MENU_LOAD_ERROR" else error_text


func _on_locale_changed(locale: String) -> void:
	_localize(locale)


func _refresh_saves() -> void:
	_save_records.clear()
	for slot in SLOT_IDS:
		var path := SAVE_PATH_PATTERN % slot
		if not FileAccess.file_exists(path):
			continue
		var record := _read_save_record(slot, path)
		_save_records[slot] = record

	if _buttons_by_key.has("MENU_CONTINUE"):
		var continue_button: Button = _buttons_by_key["MENU_CONTINUE"]
		continue_button.disabled = _latest_valid_slot() == 0
		continue_button.tooltip_text = "" if not continue_button.disabled else _csv_text("MENU_NO_SAVES")
	if _buttons_by_key.has("MENU_LOAD_GAME"):
		var load_button: Button = _buttons_by_key["MENU_LOAD_GAME"]
		load_button.disabled = _save_records.is_empty()
		load_button.tooltip_text = "" if not load_button.disabled else _csv_text("MENU_NO_SAVES")


func _read_save_record(slot: int, path: String) -> Dictionary:
	var record := {
		"slot": slot,
		"path": path,
		"valid": false,
		"description": "",
		"modified": FileAccess.get_modified_time(path),
	}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		record["error"] = FileAccess.get_open_error()
		return record
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not _is_compatible_save(parsed):
		return record
	record["valid"] = true
	record["description"] = parsed.get("description", "")
	return record


func _is_compatible_save(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var player: Variant = data.get("player")
	if not player is Dictionary:
		return false
	var room_name: Variant = player.get("room")
	var player_id: Variant = player.get("id")
	if typeof(room_name) != TYPE_STRING or typeof(player_id) != TYPE_STRING:
		return false
	if PopochiuResources.get_data_value("rooms", room_name, "").is_empty():
		return false
	if PopochiuResources.get_data_value("characters", player_id, "").is_empty():
		return false
	for section in ["rooms", "characters", "inventory_items", "dialogs"]:
		if data.has(section) and not data[section] is Dictionary:
			return false
	var globals: Variant = data.get("globals", {})
	if not globals is Dictionary:
		return false
	var custom_data: Variant = globals.get("custom_data", {})
	if not custom_data is Dictionary:
		return false
	if custom_data.has("daily_schedule"):
		var schedule: Variant = custom_data["daily_schedule"]
		if not schedule is Dictionary or schedule.get("schema_version") != DailySchedule.SCHEMA_VERSION:
			return false
	return true


func _latest_valid_slot() -> int:
	var latest_slot := 0
	var latest_modified := -1
	for slot in _save_records:
		var record: Dictionary = _save_records[slot]
		if record["valid"] and int(record["modified"]) > latest_modified:
			latest_modified = int(record["modified"])
			latest_slot = int(slot)
	return latest_slot


func _on_new_game() -> void:
	_show_confirmation("new_game")


func _on_continue() -> void:
	var slot := _latest_valid_slot()
	if slot == 0:
		_refresh_saves()
		return
	_launch_saved_game(slot)


func _on_load_game() -> void:
	if _save_records.is_empty():
		return
	_death_recovery_load = false
	_open_view("load")


func open_load_view(from_death_recovery := false) -> void:
	_death_recovery_load = from_death_recovery
	_refresh_saves()
	_open_view("load")


func _on_options() -> void:
	_open_view("options")


func _on_credits() -> void:
	_open_view("credits")


func _on_exit() -> void:
	_show_confirmation("exit")


func _show_confirmation(action: String) -> void:
	_confirm_action = action
	_open_view("confirmation")


func _open_view(view_name: String) -> void:
	if _current_view.is_empty():
		_focused_before_view = get_viewport().gui_get_focus_owner()
	_current_view = view_name
	_overlay.visible = true
	_render_view(view_name)


func _close_view() -> void:
	_popup_cursor.close_active()
	if _current_view == "license":
		_open_view(_license_return_view)
		return
	if _current_view == "load":
		_death_recovery_load = false
	_current_view = ""
	_overlay.visible = false
	if is_instance_valid(_focused_before_view):
		_focused_before_view.grab_focus()


func _render_view(view_name: String) -> void:
	_dialog_scroll.scroll_vertical = 0
	for child in _dialog_header.get_children():
		_dialog_header.remove_child(child)
		child.queue_free()
	for child in _dialog_content.get_children():
		_dialog_content.remove_child(child)
		child.queue_free()
	for child in _dialog_footer.get_children():
		_dialog_footer.remove_child(child)
		child.queue_free()
	match view_name:
		"options":
			_render_options()
		"load":
			_render_load_slots()
		"credits":
			_render_credits()
		"license":
			_render_license()
		"confirmation":
			_render_confirmation()
	_layout_menu()


func _render_options() -> void:
	_add_panel_title("OPTIONS_TITLE")
	_add_panel_heading("OPTIONS_DISPLAY")
	_add_option_row("OPTIONS_FULLSCREEN", _create_fullscreen_control())
	_add_option_row("OPTIONS_LANGUAGE", _create_language_control())
	_add_option_row("OPTIONS_MOTION", _create_motion_control())
	_add_option_row("OPTIONS_AMBIENCE", _create_ambience_control())
	var actions := HBoxContainer.new()
	actions.name = "OptionsActions"
	actions.add_theme_constant_override("separation", 12)
	_dialog_footer.add_child(actions)
	var reset := _add_panel_button("MENU_RESET_OPTIONS", _restore_defaults, false, actions)
	var save := _add_panel_button("MENU_SAVE_OPTIONS", _save_and_close_options, true, actions)
	reset.name = "OptionsReset"
	save.name = "OptionsSave"
	for button in [reset, save]:
		_style_compact_action(button, button == save)


func _style_compact_action(button: Button, primary := false) -> void:
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 52
	button.add_theme_stylebox_override("normal", _options_style(
		Color("#574622") if primary else Color("#172a39"),
		Color("#e6c482") if primary else Color("#b79a65")
	))
	button.add_theme_stylebox_override("hover", _options_style(Color("#315266"), Color("#f1d49a")))
	button.add_theme_stylebox_override("focus", _options_style(Color("#254458"), Color("#f1d49a")))
	button.add_theme_stylebox_override("pressed", _options_style(Color("#806638"), Color("#ffe4a3")))


func _create_fullscreen_control() -> CheckButton:
	var control := _create_option_switch("OptionsFullscreen")
	control.set_pressed_no_signal(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	control.toggled.connect(_on_fullscreen_toggled)
	return control


func _create_language_control() -> OptionButton:
	var control := _create_option_dropdown("OptionsLanguage")
	control.add_item(_csv_text("OPTIONS_SPANISH"), 0)
	control.add_item(_csv_text("OPTIONS_ENGLISH"), 1)
	control.selected = 0 if GameLocale.current_locale == "es" else 1
	control.item_selected.connect(_on_language_selected)
	return control


func _create_motion_control() -> CheckButton:
	var control := _create_option_switch("OptionsMotion")
	control.set_pressed_no_signal(_ambience_motion)
	control.toggled.connect(_on_motion_toggled)
	return control


func _create_ambience_control() -> OptionButton:
	var control := _create_option_dropdown("OptionsAmbience")
	var index := 0
	for preset in ["sunset", "dawn", "night", "auguste"]:
		control.add_item(_csv_text(AMBIENCE_KEYS[preset]), index)
		if preset == _ambience:
			control.selected = index
		index += 1
	control.item_selected.connect(_on_ambience_selected)
	return control


func _create_option_switch(node_name: String) -> CheckButton:
	var control := CheckButton.new()
	control.name = node_name
	control.focus_mode = Control.FOCUS_ALL
	control.custom_minimum_size.y = 42
	for icon in ["checked", "checked_disabled", "checked_mirrored", "checked_disabled_mirrored"]:
		control.add_theme_icon_override(icon, SWITCH_ON)
	for icon in ["unchecked", "unchecked_disabled", "unchecked_mirrored", "unchecked_disabled_mirrored"]:
		control.add_theme_icon_override(icon, SWITCH_OFF)
	control.add_theme_stylebox_override("focus", _options_style(Color.TRANSPARENT, Color("#f1d49a")))
	return control


func _create_option_dropdown(node_name: String) -> OptionButton:
	var control := OptionButton.new()
	control.name = node_name
	control.focus_mode = Control.FOCUS_ALL
	control.custom_minimum_size.y = 42
	control.add_theme_font_override("font", _options_font)
	control.add_theme_font_size_override("font_size", 24)
	control.add_theme_color_override("font_color", Color("#f4ead4"))
	control.add_theme_color_override("font_hover_color", Color("#fff4d8"))
	control.add_theme_stylebox_override("normal", _options_style(Color("#10212d"), Color("#b79a65")))
	control.add_theme_stylebox_override("hover", _options_style(Color("#315266"), Color("#f1d49a")))
	control.add_theme_stylebox_override("pressed", _options_style(Color("#254458"), Color("#f1d49a")))
	control.add_theme_stylebox_override("focus", _options_style(Color.TRANSPARENT, Color("#f1d49a")))
	var popup := control.get_popup()
	popup.add_theme_font_override("font", _options_font)
	popup.add_theme_font_size_override("font_size", 24)
	popup.add_theme_color_override("font_color", Color("#f4ead4"))
	popup.add_theme_color_override("font_hover_color", Color("#fff4d8"))
	popup.add_theme_icon_override("radio_checked", RADIO_ON)
	popup.add_theme_icon_override("radio_unchecked", RADIO_OFF)
	popup.add_theme_stylebox_override("panel", _options_style(Color("#10212d"), Color("#d0b479")))
	popup.add_theme_stylebox_override("hover", _options_style(Color("#315266"), Color("#f1d49a")))
	popup.add_theme_constant_override("v_separation", 6)
	_popup_cursor.watch(popup)
	return control


func _options_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := _make_button_style(background)
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style


func _add_option_row(label_key: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	var label := _new_label(label_key, 24, _theme_color("text", Color("#F5EEDE")))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	control.custom_minimum_size.x = 205
	row.add_child(control)
	_dialog_content.add_child(row)


func _on_fullscreen_toggled(enabled: bool) -> void:
	_set_fullscreen(enabled)
	_save_settings()


func _set_fullscreen(enabled: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN
		if enabled
		else DisplayServer.WINDOW_MODE_WINDOWED
	)


func _on_language_selected(index: int) -> void:
	GameLocale.set_locale("es" if index == 0 else "en")


func _on_motion_toggled(enabled: bool) -> void:
	_ambience_motion = enabled
	_set_ambient_motion()
	_save_settings()


func _on_ambience_selected(index: int) -> void:
	_ambience = ["sunset", "dawn", "night", "auguste"][index]
	_apply_ambience()
	_save_settings()


func _apply_ambience() -> void:
	if not is_instance_valid(_mood_overlay):
		return
	var colors := {
		"sunset": Color(0.78, 0.38, 0.15, 0.08),
		"dawn": Color(0.95, 0.72, 0.39, 0.11),
		"night": Color(0.12, 0.2, 0.47, 0.2),
		"auguste": Color(0.35, 0.19, 0.52, 0.22),
	}
	_mood_overlay.color = colors[_ambience]
	_set_ambient_motion()


func _set_ambient_motion() -> void:
	if is_instance_valid(_particles):
		_particles.set_process(_ambience_motion)
		_particles.visible = _ambience_motion
	if is_instance_valid(_fog):
		_fog.visible = _ambience_motion
	if is_instance_valid(_active_animation) and _active_animation.is_valid():
		if _ambience_motion:
			_active_animation.play()
		else:
			_active_animation.pause()
	if is_instance_valid(_camera_animation) and _camera_animation.is_valid():
		if _ambience_motion:
			_camera_animation.play()
		else:
			_camera_animation.pause()


func _start_ambient_camera() -> void:
	if not is_instance_valid(_background):
		return
	_background.pivot_offset = get_viewport_rect().size * 0.5
	_camera_animation = create_tween().set_loops()
	_camera_animation.tween_property(_background, "scale", Vector2(1.018, 1.018), 26.0)
	_camera_animation.tween_property(_background, "scale", Vector2.ONE, 26.0)
	_set_ambient_motion()


func _restore_defaults() -> void:
	var defaults: Dictionary = _style.get("defaults", {})
	GameLocale.set_locale(defaults.get("locale", "es"))
	_ambience = defaults.get("ambience", "sunset")
	_ambience_motion = defaults.get("ambient_motion", true)
	_set_fullscreen(false)
	_apply_ambience()
	_save_settings()
	_render_view("options")


func _save_and_close_options() -> void:
	_save_settings()
	_close_view()


func _render_load_slots() -> void:
	_add_panel_title("MENU_LOAD_GAME")
	_refresh_saves()
	var no_compatible_death_save := _death_recovery_load and _latest_valid_slot() == 0
	if no_compatible_death_save:
		var no_saves := _new_label(
			"DEATH_NO_SAVES", 21, _theme_color("text", Color("#F5EEDE"))
		)
		no_saves.name = "DEATH_NO_SAVES"
		no_saves.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_dialog_content.add_child(no_saves)
	for slot in SLOT_IDS:
		var row := HBoxContainer.new()
		row.name = "SaveRow%d" % slot
		row.add_theme_constant_override("separation", 16)
		var button := Button.new()
		button.name = "SaveSlot%d" % slot
		button.text = _csv_text("MENU_SLOT_%d" % slot)
		button.custom_minimum_size.x = 145
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_font_override("font", _options_font)
		button.add_theme_font_size_override("font_size", 24)
		button.add_theme_color_override("font_color", _theme_color("text", Color("#F5EEDE")))
		button.add_theme_color_override("font_disabled_color", Color("#a49d90"))
		_style_compact_action(button)
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.add_theme_stylebox_override("disabled", _options_style(Color("#101a23"), Color("#5d6461")))
		var detail := _new_plain_label("", 21, _theme_color("text", Color("#F5EEDE")))
		detail.name = "SaveDetail%d" % slot
		detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if _save_records.has(slot):
			var record: Dictionary = _save_records[slot]
			button.disabled = not record["valid"]
			if record["valid"]:
				detail.text = str(record["description"])
				button.pressed.connect(_launch_saved_game.bind(slot))
			else:
				detail.text = _csv_text("MENU_SAVE_INCOMPATIBLE")
				button.tooltip_text = _csv_text("MENU_SAVE_INCOMPATIBLE")
		else:
			button.disabled = true
			var empty_slot_key := (
				"DEATH_NO_SAVES" if no_compatible_death_save else "MENU_NO_SAVES"
			)
			detail.text = _csv_text(empty_slot_key)
			button.tooltip_text = _csv_text(empty_slot_key)
		row.add_child(button)
		row.add_child(detail)
		_dialog_content.add_child(row)
	var back := _add_panel_button("MENU_BACK", _close_view, true)
	back.name = "LoadBack"
	_style_compact_action(back, true)


func _launch_saved_game(slot: int) -> void:
	if not _save_records.has(slot) or not _save_records[slot]["valid"]:
		_refresh_saves()
		_show_error("MENU_LOAD_ERROR")
		return
	_release_popochiu_gui()
	_current_view = ""
	_overlay.visible = false
	MenuLauncher.load_saved_game(slot, _death_recovery_load)


func _render_credits() -> void:
	_add_panel_title("CREDITS_TITLE")
	var actions := HBoxContainer.new()
	actions.name = "CreditsActions"
	actions.add_theme_constant_override("separation", 12)
	_dialog_footer.add_child(actions)
	var license_count := 0
	for group in _credits.get("third_party", []):
		if not group.get("entries", []).is_empty() and group.has("license_file") and FileAccess.file_exists(group["license_file"]):
			license_count += 1
	for section in _credits.get("sections", []):
		_add_credit_group(_dialog_content, section, false)
	for group in _credits.get("third_party", []):
		_add_credit_group(_dialog_content, group, true, actions if license_count == 1 else null)
	var back := _add_panel_button("MENU_BACK", _close_view, true, actions)
	back.name = "CreditsBack"
	_style_compact_action(back, true)
	back.focus_neighbor_bottom = back.get_path()


func _add_credit_group(parent: VBoxContainer, group: Dictionary, third_party: bool, license_parent: Container = null) -> void:
	if group.get("entries", []).is_empty():
		return
	var heading := _new_label(group["heading_key"], 25, _theme_color("gold", Color("#EDCA89")))
	parent.add_child(heading)
	for entry in group["entries"]:
		var name_label := _new_plain_label(
			entry["name"], 20, _theme_color("text", Color("#F5EEDE"))
		)
		parent.add_child(name_label)
		if entry.has("role_key"):
			parent.add_child(_new_label(entry["role_key"], 17, _theme_color("text", Color("#F5EEDE"))))
		if entry.has("detail_key"):
			parent.add_child(_new_label(entry["detail_key"], 17, _theme_color("text", Color("#F5EEDE"))))
	if third_party and group.has("license_file") and FileAccess.file_exists(group["license_file"]):
		var license_button := _add_panel_button("MENU_LICENSE", _show_license.bind(group["license_file"]), false, license_parent)
		license_button.name = "CreditsLicense"
		_style_compact_action(license_button)


func _show_license(path: String) -> void:
	_license_return_view = "credits"
	_license_path = path
	_open_view("license")


var _license_path := ""


func _render_license() -> void:
	_add_panel_title("CREDITS_LICENSE_DETAILS")
	if _license_path.is_empty() or not FileAccess.file_exists(_license_path):
		push_error("The local third-party license file is unavailable.")
		_dialog_content.add_child(_new_label("MENU_LOAD_ERROR", 18, _theme_color("text", Color("#F5EEDE"))))
	else:
		var file := FileAccess.open(_license_path, FileAccess.READ)
		if file == null:
			push_error("Could not open the local third-party license.")
			_dialog_content.add_child(_new_label("MENU_LOAD_ERROR", 18, _theme_color("text", Color("#F5EEDE"))))
		else:
			var license_text := RichTextLabel.new()
			license_text.text = file.get_as_text()
			file.close()
			license_text.fit_content = true
			license_text.scroll_active = false
			license_text.selection_enabled = true
			license_text.mouse_filter = Control.MOUSE_FILTER_PASS
			license_text.add_theme_font_size_override("normal_font_size", 16)
			_dialog_content.add_child(license_text)
	_style_compact_action(_add_panel_button("MENU_BACK", _close_view, true))


func _show_error(message_key: String) -> void:
	_confirm_action = "error"
	_open_view("confirmation")
	_render_confirmation(message_key)


func _render_confirmation(error_key := "") -> void:
	if not error_key.is_empty():
		_add_panel_title(error_key)
		_style_compact_action(_add_panel_button("MENU_CONFIRM", _close_view, true), true)
		return
	if _confirm_action == "new_game":
		_add_panel_title("MENU_CONFIRM_NEW")
		var warning := _new_label(
			"MENU_CONFIRM_NEW_WARNING", 21, _theme_color("text", Color("#F5EEDE"))
		)
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_dialog_content.add_child(warning)
		_add_confirmation_buttons(_confirm_new_game)
	elif _confirm_action == "exit":
		_add_panel_title("MENU_CONFIRM_EXIT")
		_add_confirmation_buttons(_confirm_exit)


func _add_confirmation_buttons(confirm_action: Callable) -> void:
	var row := HBoxContainer.new()
	row.name = "ConfirmationActions"
	row.add_theme_constant_override("separation", 12)
	_dialog_footer.add_child(row)
	var cancel := _add_panel_button("MENU_CANCEL", _close_view, false, row)
	var confirm := _add_panel_button("MENU_CONFIRM", confirm_action, true, row)
	cancel.name = "ConfirmationCancel"
	confirm.name = "ConfirmationConfirm"
	_style_compact_action(cancel)
	_style_compact_action(confirm, true)


func _confirm_new_game() -> void:
	_release_popochiu_gui()
	_current_view = ""
	_overlay.visible = false
	MenuLauncher.launch_character_creation()


func _confirm_exit() -> void:
	get_tree().quit()


func _render_options_or_load() -> void:
	if _current_view == "options":
		_render_options()
	elif _current_view == "load":
		_render_load_slots()


func _add_panel_title(key: String) -> void:
	var title := _new_label(key, 32, _theme_color("gold", Color("#EDCA89")))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialog_header.add_child(title)


func _add_panel_heading(key: String) -> void:
	var heading := _new_label(key, 24, _theme_color("gold", Color("#EDCA89")))
	_dialog_content.add_child(heading)


func _add_panel_button(
	key: String, action: Callable, focus := false, parent: Container = null
) -> Button:
	var button := Button.new()
	button.text = _csv_text(key)
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 42
	button.add_theme_font_override(
		"font", _options_font if _current_view in ["options", "credits", "confirmation", "load"] else load(_style.get("title_font", "res://assets/ui/main_menu/CormorantGaramond-Regular.ttf"))
	)
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", _theme_color("text", Color("#F5EEDE")))
	button.add_theme_color_override("font_hover_color", _theme_color("highlight", Color("#F9E5BE")))
	button.add_theme_stylebox_override("normal", _make_button_style(Color(0.12, 0.17, 0.22, 0.62)))
	button.add_theme_stylebox_override("hover", _make_button_style(Color(0.23, 0.28, 0.34, 0.8)))
	button.add_theme_stylebox_override("focus", _make_button_style(Color(0.23, 0.28, 0.34, 0.72)))
	button.pressed.connect(action)
	if parent != null:
		parent.add_child(button)
	elif focus:
		_dialog_footer.add_child(button)
	else:
		_dialog_content.add_child(button)
	if focus:
		_focus_panel_button.call_deferred(button)
	return button


func _focus_panel_button(button: Button) -> void:
	if is_instance_valid(button) and button.is_inside_tree() and button.is_visible_in_tree():
		button.grab_focus()


func _on_launch_failed(message_key: String) -> void:
	_keep_popochiu_gui_hidden = true
	_enforce_popochiu_gui_hidden()
	_show_error(message_key)
