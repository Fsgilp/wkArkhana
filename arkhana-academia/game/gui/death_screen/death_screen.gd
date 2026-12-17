extends Control

const DEATH_STRINGS_PATH := "res://assets/ui/death_screen/data/death_strings.csv"
const ILLUSTRATION_PATH := "res://assets/ui/death_screen/segador_trigal.jpg"
const FONT_PATH := "res://assets/ui/main_menu/CormorantGaramond-Regular.ttf"
const FOG_SHADER_PATH := "res://game/gui/death_screen/death_fog.gdshader"
const EYE_SHADER_PATH := "res://game/gui/death_screen/death_eye_glow.gdshader"
const SETTINGS_PATH := "user://main_menu_settings.cfg"
const UI0_STYLE_PATH := "res://assets/ui/main_menu/data/menu_style.json"
const MAIN_MENU_SETTINGS_SECTION := "menu"

var _ui0_style: Dictionary = {}
var _font: Font
var _artwork: TextureRect
var _content: VBoxContainer
var _message: VBoxContainer
var _actions: VBoxContainer
var _footer: HBoxContainer
var _status_label: Label
var _title_label: Label
var _title_second_line: Label
var _subtitle_label: Label
var _load_button: Button
var _menu_button: Button
var _replay_button: Button
var _motion_button: Button
var _fullscreen_button: Button
var _reveal: ColorRect
var _particles: Control
var _fog_layers: Array[ColorRect] = []
var _eye_glows: Array[ColorRect] = []
var _ambient_motion := true
var _artwork_tween: Tween
var _eye_tweens: Array[Tween] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	GameLocale.register_csv_translations(DEATH_STRINGS_PATH, "Death screen")
	GameLocale.locale_changed.connect(_on_locale_changed)
	_load_ui0_preferences()
	_build_scene()
	_refresh_text()
	_load_button.grab_focus()
	call_deferred("_start_after_layout")


func _start_after_layout() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_layout_scene()
	_apply_ambient_motion(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		_layout_scene()


func _build_scene() -> void:
	var texture := load(ILLUSTRATION_PATH) as Texture2D
	if texture == null:
		push_error("Could not load the approved Reaper illustration: " + ILLUSTRATION_PATH)
	else:
		_artwork = TextureRect.new()
		_artwork.name = "ReaperIllustration"
		_artwork.texture = texture
		_artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_artwork)

	_add_eye_glow("ReaperEyeLeft", Vector2(0.7215, 0.1203))
	_add_eye_glow("ReaperEyeRight", Vector2(0.7375, 0.121))
	_add_fog_layer("LowerFog", 0.66, 0.31, 0.42, 0.12)
	_add_fog_layer("DeepFog", 0.55, 0.20, 0.25, -0.18)
	_add_particles()
	_add_veil()
	_build_content()
	_build_footer()
	_add_reveal()
	_layout_scene()


func _add_eye_glow(node_name: String, center: Vector2) -> void:
	var glow := ColorRect.new()
	glow.name = node_name
	glow.color = Color.WHITE
	glow.size = Vector2(32, 28)
	glow.position = center * get_viewport_rect().size - glow.size * 0.5
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load(EYE_SHADER_PATH) as Shader
	material.set_shader_parameter("intensity", 0.32)
	glow.material = material
	add_child(glow)
	_eye_glows.append(glow)


func _add_fog_layer(node_name: String, top: float, height: float, opacity: float, drift: float) -> void:
	var fog := ColorRect.new()
	fog.name = node_name
	fog.anchor_left = 0.0
	fog.anchor_right = 1.0
	fog.anchor_top = top
	fog.anchor_bottom = minf(top + height, 1.0)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load(FOG_SHADER_PATH) as Shader
	material.set_shader_parameter("opacity", opacity)
	material.set_shader_parameter("drift", drift)
	fog.material = material
	add_child(fog)
	_fog_layers.append(fog)


func _add_particles() -> void:
	var particles_script := load("res://game/gui/death_screen/death_particles.gd") as Script
	if particles_script == null:
		push_error("Could not load the Reaper screen particle effect.")
		return
	_particles = Control.new()
	_particles.name = "WindParticles"
	_particles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_particles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_particles.set_script(particles_script)
	add_child(_particles)


func _add_veil() -> void:
	var veil := ColorRect.new()
	veil.name = "ScreenVeil"
	veil.color = Color.WHITE
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.material = _make_veil_material()
	add_child(veil)


func _make_veil_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	float left_shade = 1.0 - smoothstep(0.0, 0.76, uv.x);
	float vignette = smoothstep(0.57, 0.99, distance(uv, vec2(0.53, 0.45)));
	float bottom_shade = 1.0 - smoothstep(0.02, 0.22, 1.0 - uv.y);
	vec3 base = vec3(0.023, 0.043, 0.071);
	float alpha = left_shade * 0.84 + vignette * 0.38 + bottom_shade * 0.22;
	COLOR = vec4(base, clamp(alpha, 0.0, 0.91));
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _build_content() -> void:
	var content_panel := Control.new()
	content_panel.name = "DeathContent"
	content_panel.anchor_right = 0.51
	content_panel.anchor_bottom = 1.0
	add_child(content_panel)

	_content = VBoxContainer.new()
	_content.name = "ContentStack"
	_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_theme_constant_override("separation", 32)
	_content.anchor_right = 1.0
	_content.anchor_bottom = 1.0
	content_panel.add_child(_content)

	_message = VBoxContainer.new()
	_message.name = "DeathMessage"
	_message.add_theme_constant_override("separation", 0)
	_content.add_child(_message)

	var status_row := HBoxContainer.new()
	status_row.name = "DeathStatusRow"
	status_row.add_theme_constant_override("separation", 12)
	_message.add_child(status_row)
	var status_rule := ColorRect.new()
	status_rule.color = _ui0_color("gold", Color("#c69c61"))
	status_rule.custom_minimum_size = Vector2(32, 1)
	status_rule.size = status_rule.custom_minimum_size
	status_rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_row.add_child(status_rule)
	_status_label = _new_label("DeathStatus", 12, _ui0_color("gold", Color("#d0ad76")))
	status_row.add_child(_status_label)

	_title_label = _new_label("DeathTitle", 94, _ui0_color("gold", Color("#ead0a1")))
	_title_label.add_theme_constant_override("line_spacing", -2)
	_message.add_child(_title_label)
	_title_second_line = _new_label(
		"DeathTitleSecondLine", 94, _ui0_color("highlight", Color("#ecd5b0"))
	)
	_title_second_line.add_theme_constant_override("line_spacing", -2)
	_message.add_child(_title_second_line)

	_subtitle_label = _new_label("DeathSubtitle", 27, _ui0_color("text", Color("#d1c5b5")))
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.custom_minimum_size.x = 280
	_message.add_child(_subtitle_label)

	_actions = VBoxContainer.new()
	_actions.name = "DeathActions"
	_actions.add_theme_constant_override("separation", 2)
	_content.add_child(_actions)
	_load_button = _make_action_button("LoadGameButton", "_on_load_game_pressed")
	_menu_button = _make_action_button("MainMenuButton", "_on_main_menu_pressed")
	_actions.add_child(_load_button)
	_actions.add_child(_menu_button)
	_load_button.focus_neighbor_bottom = _menu_button.get_path()
	_menu_button.focus_neighbor_top = _load_button.get_path()


func _build_footer() -> void:
	_footer = HBoxContainer.new()
	_footer.name = "DeathScreenControls"
	_footer.alignment = BoxContainer.ALIGNMENT_BEGIN
	_footer.add_theme_constant_override("separation", 16)
	_footer.anchor_top = 1.0
	_footer.anchor_right = 1.0
	_footer.anchor_bottom = 1.0
	add_child(_footer)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer.add_child(spacer)
	_replay_button = _make_footer_button("ReplayButton", "_on_replay_pressed")
	_motion_button = _make_footer_button("MotionButton", "_on_motion_pressed")
	_fullscreen_button = _make_footer_button("FullscreenButton", "_on_fullscreen_pressed")
	_footer.add_child(_replay_button)
	_footer.add_child(_motion_button)
	_footer.add_child(_fullscreen_button)


func _add_reveal() -> void:
	_reveal = ColorRect.new()
	_reveal.name = "EntranceReveal"
	_reveal.color = Color.BLACK
	_reveal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reveal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_reveal)


func _new_label(node_name: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 3)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_action_button(node_name: String, action_method: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_ALL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 58
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 36)
	button.add_theme_color_override("font_color", _ui0_color("text", Color("#f1e4ce")))
	button.add_theme_color_override(
		"font_hover_color", _ui0_color("highlight", Color("#f0d7b0"))
	)
	button.add_theme_color_override(
		"font_focus_color", _ui0_color("highlight", Color("#f0d7b0"))
	)
	button.add_theme_color_override(
		"font_pressed_color", _ui0_color("highlight", Color("#f0d7b0"))
	)
	button.add_theme_stylebox_override("normal", _make_action_style(Color.TRANSPARENT))
	var accent := _ui0_color("gold", Color("#EDCA89"))
	button.add_theme_stylebox_override(
		"hover", _make_action_style(Color(accent.r, accent.g, accent.b, 0.16))
	)
	button.add_theme_stylebox_override(
		"focus", _make_action_style(Color(accent.r, accent.g, accent.b, 0.16))
	)
	button.add_theme_stylebox_override(
		"pressed", _make_action_style(Color(accent.r, accent.g, accent.b, 0.22))
	)
	button.pressed.connect(Callable(self, action_method))
	return button


func _make_action_style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.content_margin_left = 29
	style.content_margin_right = 15
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.corner_radius_top_left = 2
	style.corner_radius_bottom_left = 2
	return style


func _make_footer_button(node_name: String, action_method: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 38
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("#dcd5c9"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.06, 0.10, 0.55)
	style.border_color = Color(0.86, 0.76, 0.55, 0.22)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", _make_footer_hover_style())
	button.add_theme_stylebox_override("focus", _make_footer_hover_style())
	button.pressed.connect(Callable(self, action_method))
	return button


func _make_footer_hover_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.23, 0.30, 0.8)
	style.border_color = Color(0.86, 0.76, 0.55, 0.42)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style


func _layout_scene() -> void:
	if not is_instance_valid(_content):
		return
	var view_size := get_viewport_rect().size
	_artwork.pivot_offset = view_size * Vector2(0.72, 0.45)
	for index in _eye_glows.size():
		var centers := [Vector2(0.7215, 0.1203), Vector2(0.7375, 0.121)]
		var glow: ColorRect = _eye_glows[index]
		glow.position = centers[index] * view_size - glow.size * 0.5
	var panel := _content.get_parent() as Control
	panel.offset_left = clampf(view_size.x * 0.056, 26.0, 112.0)
	panel.offset_right = -clampf(view_size.x * 0.025, 16.0, 48.0)
	panel.offset_top = 18.0
	panel.offset_bottom = -clampf(view_size.y * 0.075, 42.0, 80.0)
	var short_view := view_size.y < 650.0
	_content.add_theme_constant_override("separation", 12 if short_view else 32)
	_title_label.add_theme_font_size_override(
		"font_size", roundi(clampf(view_size.x * (0.047 if short_view else 0.0505), 32.0, 94.0))
	)
	_title_second_line.add_theme_font_size_override(
		"font_size", roundi(clampf(view_size.x * (0.047 if short_view else 0.0505), 32.0, 94.0))
	)
	_subtitle_label.add_theme_font_size_override(
		"font_size", roundi(clampf(view_size.x * 0.017, 18.0 if short_view else 17.0, 27.0))
	)
	for button in [_load_button, _menu_button]:
		button.add_theme_font_size_override(
			"font_size", roundi(clampf(view_size.x * 0.0215, 24.0 if short_view else 21.0, 36.0))
		)
		button.custom_minimum_size.y = 44.0 if short_view else 58.0
	_footer.offset_left = clampf(view_size.x * 0.03, 16.0, 55.0)
	_footer.offset_right = -clampf(view_size.x * 0.03, 16.0, 55.0)
	_footer.offset_top = -clampf(view_size.y * 0.065, 38.0, 70.0)
	_footer.offset_bottom = -clampf(view_size.y * 0.02, 14.0, 27.0)


func _load_ui0_preferences() -> void:
	var style_file := FileAccess.open(UI0_STYLE_PATH, FileAccess.READ)
	if style_file == null:
		push_error("Could not open UI0 style: " + error_string(FileAccess.get_open_error()))
	else:
		var parsed_style: Variant = JSON.parse_string(style_file.get_as_text())
		style_file.close()
		if not parsed_style is Dictionary:
			push_error("UI0 style must contain a JSON object.")
		else:
			_ui0_style = parsed_style
	var font_path: String = _ui0_style.get("title_font", FONT_PATH)
	_font = load(font_path) as Font
	if _font == null:
		push_error("Could not load UI0 title font: " + font_path)

	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load UI0 settings for the death screen: " + error_string(error))
	var value: Variant = config.get_value(MAIN_MENU_SETTINGS_SECTION, "ambient_motion", true)
	if typeof(value) != TYPE_BOOL:
		push_warning("Invalid UI0 ambient-motion setting; using the default.")
		value = true
	_ambient_motion = value


func _ui0_color(key: String, fallback: Color) -> Color:
	var colors: Variant = _ui0_style.get("colors", {})
	if not colors is Dictionary:
		return fallback
	var value: Variant = colors.get(key, fallback)
	if value is Color:
		return value
	if typeof(value) == TYPE_STRING:
		return Color.from_string(value, fallback)
	return fallback


func _save_ambient_preference() -> void:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not preserve UI0 settings: " + error_string(error))
		return
	config.set_value(MAIN_MENU_SETTINGS_SECTION, "ambient_motion", _ambient_motion)
	error = config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Could not save UI0 ambient-motion setting: " + error_string(error))


func _apply_ambient_motion(play_entrance: bool) -> void:
	if is_instance_valid(_particles):
		_particles.call("set_motion_enabled", _ambient_motion)
	for fog in _fog_layers:
		fog.visible = _ambient_motion

	if is_instance_valid(_artwork_tween):
		_artwork_tween.kill()
	for tween in _eye_tweens:
		if is_instance_valid(tween):
			tween.kill()
	_eye_tweens.clear()

	if _ambient_motion:
		_artwork.scale = Vector2.ONE * 1.015
		_artwork_tween = create_tween().set_loops()
		_artwork_tween.tween_property(
			_artwork, "scale", Vector2.ONE * 1.059, 26.0
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_artwork_tween.tween_property(
			_artwork, "scale", Vector2.ONE * 1.015, 26.0
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		for glow in _eye_glows:
			var eye_tween := create_tween().set_loops()
			eye_tween.tween_method(
				_set_eye_glow_intensity.bind(glow), 0.2, 0.55, 2.6
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			eye_tween.tween_method(
				_set_eye_glow_intensity.bind(glow), 0.55, 0.2, 2.6
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_eye_tweens.append(eye_tween)
	else:
		_artwork.scale = Vector2.ONE * 1.015
		for glow in _eye_glows:
			(glow.material as ShaderMaterial).set_shader_parameter("intensity", 0.28)

	if play_entrance:
		_play_entrance()
	elif not _ambient_motion:
		_reveal.color.a = 0.0
		_message.modulate.a = 1.0
		_actions.modulate.a = 1.0
		_footer.modulate.a = 1.0


func _set_eye_glow_intensity(value: float, glow: ColorRect) -> void:
	(glow.material as ShaderMaterial).set_shader_parameter("intensity", value)


func _play_entrance() -> void:
	if not _ambient_motion:
		_reveal.color.a = 0.0
		_message.modulate.a = 1.0
		_actions.modulate.a = 1.0
		_footer.modulate.a = 1.0
		return
	_reveal.color.a = 1.0
	_message.modulate.a = 0.0
	_actions.modulate.a = 0.0
	_footer.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_reveal, "color:a", 0.0, 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_message, "modulate:a", 1.0, 1.6).set_delay(0.2)
	tween.parallel().tween_property(_actions, "modulate:a", 1.0, 1.6).set_delay(1.05)
	tween.parallel().tween_property(_footer, "modulate:a", 1.0, 1.4).set_delay(0.8)


func _refresh_text() -> void:
	if not is_instance_valid(_status_label):
		return
	_status_label.text = tr("DEATH_STATUS").to_upper()
	_title_label.text = tr("DEATH_TITLE_1")
	_title_second_line.text = tr("DEATH_TITLE_2")
	_subtitle_label.text = tr("DEATH_SUBTITLE")
	_load_button.text = tr("DEATH_LOAD")
	_menu_button.text = tr("DEATH_MAIN_MENU")
	_replay_button.text = tr("DEATH_REPLAY")
	_motion_button.text = tr("DEATH_MOTION_PAUSE") if _ambient_motion else tr("DEATH_MOTION_ENABLE")
	var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_fullscreen_button.text = tr("DEATH_FULLSCREEN_EXIT") if fullscreen else tr("DEATH_FULLSCREEN_ENTER")


func _on_locale_changed(_locale: String) -> void:
	_refresh_text()


func _on_load_game_pressed() -> void:
	MenuLauncher.return_to_menu(true)


func _on_main_menu_pressed() -> void:
	MenuLauncher.return_to_menu()


func _on_replay_pressed() -> void:
	_play_entrance()


func _on_motion_pressed() -> void:
	_ambient_motion = not _ambient_motion
	_save_ambient_preference()
	_refresh_text()
	_apply_ambient_motion(false)


func _on_fullscreen_pressed() -> void:
	var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not preserve UI0 settings: " + error_string(error))
		return
	config.set_value(MAIN_MENU_SETTINGS_SECTION, "fullscreen", not fullscreen)
	error = config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Could not save UI0 display setting: " + error_string(error))
	_refresh_text()
