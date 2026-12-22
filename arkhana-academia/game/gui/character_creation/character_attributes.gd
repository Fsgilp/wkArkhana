extends Control

signal confirmed
signal help_requested(control: Control)
signal focus_requested(control: Control)
signal popup_opened
signal popup_closed

const RULES := preload("res://game/systems/attribute_generation.gd")
const CEREMONIAL_D6 := preload("res://game/gui/ceremonial_dice/ceremonial.gd")
const SWITCH_OFF := preload("res://assets/ui/character_creation/attribute_switch_off.svg")
const SWITCH_ON := preload("res://assets/ui/character_creation/attribute_switch_on.svg")
const RADIO_OFF := preload("res://assets/ui/character_creation/attribute_radio_off.svg")
const RADIO_ON := preload("res://assets/ui/character_creation/attribute_radio_on.svg")
const ARTBOARD := Vector2(1300, 620)
const STAT_KEYS := ["FUE", "AGI", "CON", "INT", "ITC", "PRE"]

var groups: Array = []
var selected_group := -1
var assignment: Array = [-1, -1, -1, -1, -1, -1]
var confirmed_group := -1
var confirmed_assignment: Array = []
var confirmed_values: Dictionary = {}
var three_series := false
var repeat_ones := false
var _clan := ""
var _rng := RandomNumberGenerator.new()
var _die_provider: Callable
var _font: Font
var _help: Callable
var _button_factory: Callable
var _board: PanelContainer
var _method: OptionButton
var _repeat: CheckButton
var _generate: Button
var _confirm: Button
var _group_buttons: Array[Button] = []
var _assignment_buttons: Array[OptionButton] = []
var _dice_buttons: Array[Button] = []
var _rows: Array[Dictionary] = []
var _labels: Dictionary = {}
var _status: Label
var _failed := false
var _presentation_failed := false
var _ceremony: PanelContainer
var _ceremony_labels: Dictionary = {}
var _ceremony_speed: Button
var _ceremony_skip: Button
var _tray: Node3D
var _roll_queue: Array = []
var _roll_index := 0
var _displayed_sum := -1
var _skipping := false


func setup(font: Font, catalog: Dictionary, button_factory: Callable, help_connector: Callable) -> bool:
	if not catalog.get("clans") is Array or catalog["clans"].size() != RULES.MODS.size():
		push_error("Attribute rules require the playable clan catalogue.")
		return false
	for clan in catalog["clans"]:
		if not clan is Dictionary or not RULES.MODS.has(clan.get("id")):
			push_error("Attribute rules do not match clan ID: " + str(clan))
			return false
	if not font is FontFile:
		push_error("Character attributes require a scalable font file.")
		return false
	var scaled_font := font.duplicate(true) as FontFile
	scaled_font.multichannel_signed_distance_field = true
	scaled_font.msdf_size = 64
	_font = scaled_font
	_help = help_connector
	_button_factory = button_factory
	_rng.randomize()
	_die_provider = _roll_die
	name = "CharacterAttributes"
	anchor_left = 0.06
	anchor_top = 0.20
	anchor_right = 0.96
	anchor_bottom = 0.90
	_build()
	resized.connect(_layout)
	_layout()
	refresh()
	return true


func _roll_die() -> int:
	return _rng.randi_range(1, 6)


func initial_focus() -> Control:
	if _ceremony.visible:
		return _ceremony_skip
	if groups.is_empty():
		return _method
	if three_series and selected_group < 0:
		return _group_buttons[0]
	if three_series:
		return _assignment_buttons[0]
	return _dice_buttons[0]


func _build() -> void:
	_board = PanelContainer.new()
	_board.name = "AttributesArtboard"
	_board.size = ARTBOARD
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.06, 0.10, 0.96)
	style.border_color = Color(0.81, 0.66, 0.42, 0.65)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	_board.add_theme_stylebox_override("panel", style)
	add_child(_board)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	_board.add_child(content)
	_labels["title"] = _label("AttributesTitle", 33, 0)
	content.add_child(_labels["title"])
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 15)
	content.add_child(controls)
	_method = _option("AttributeMethod", 220)
	_method.item_selected.connect(_method_selected)
	_help.call(_method, "ATTR_HELP_METHOD")
	controls.add_child(_method)
	_repeat = CheckButton.new()
	_repeat.name = "AttributeRepeatOnes"
	_repeat.add_theme_font_override("font", _font)
	_repeat.add_theme_font_size_override("font_size", 26)
	_repeat.add_theme_color_override("font_color", Color("#f4ead4"))
	_repeat.add_theme_color_override("font_disabled_color", Color("#c8bda8"))
	for icon in ["checked", "checked_disabled", "checked_mirrored", "checked_disabled_mirrored"]:
		_repeat.add_theme_icon_override(icon, SWITCH_ON)
	for icon in ["unchecked", "unchecked_disabled", "unchecked_mirrored", "unchecked_disabled_mirrored"]:
		_repeat.add_theme_icon_override(icon, SWITCH_OFF)
	_repeat.add_theme_constant_override("h_separation", 8)
	_repeat.toggled.connect(func(value: bool) -> void: repeat_ones = value)
	_help.call(_repeat, "ATTR_HELP_REPEAT")
	controls.add_child(_repeat)
	_generate = _button("AttributeGenerate", "ATTR_GENERATE")
	_accent_button(_generate)
	_generate.pressed.connect(_generate_rolls)
	_help.call(_generate, "ATTR_HELP_GENERATE")
	controls.add_child(_generate)
	_status = _label("AttributeStatus", 24, 0)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(_status)
	_labels["intro"] = _label("AttributeIntro", 24, 0)
	content.add_child(_labels["intro"])
	var group_line := HBoxContainer.new()
	group_line.add_theme_constant_override("separation", 10)
	content.add_child(group_line)
	for i in 3:
		var button := _button("AttributeGroup%d" % i, "ATTR_GROUP")
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_group.bind(i))
		_help.call(button, "ATTR_HELP_GROUP")
		group_line.add_child(button)
		_group_buttons.append(button)
	var headers := HBoxContainer.new()
	headers.add_theme_constant_override("separation", 8)
	content.add_child(headers)
	for heading in [["stat", 250], ["roll", 245], ["dice", 80], ["clan", 125], ["base", 125], ["final", 180]]:
		var label := _label("AttributeHeading_" + heading[0], 25, heading[1])
		headers.add_child(label)
		_labels[heading[0]] = label
		if heading[0] in ["roll", "clan", "base", "final"]:
			label.focus_mode = Control.FOCUS_ALL
			label.mouse_filter = Control.MOUSE_FILTER_STOP
			_help.call(label, "ATTR_HELP_" + heading[0].to_upper())
	for i in 6:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		content.add_child(row)
		var stat := _label("AttributeName_" + STAT_KEYS[i], 27, 250)
		row.add_child(stat)
		var option := _option("AttributeAssignment_" + STAT_KEYS[i], 245)
		option.item_selected.connect(_assign.bind(i))
		_help.call(option, "ATTR_HELP_ASSIGN")
		row.add_child(option)
		_assignment_buttons.append(option)
		var dice := _button("AttributeDice_" + STAT_KEYS[i], "ATTR_DICE")
		dice.custom_minimum_size.x = 80
		_help.call(dice, "ATTR_HELP_DICE")
		dice.pressed.connect(func() -> void: help_requested.emit(dice))
		row.add_child(dice)
		_dice_buttons.append(dice)
		var values: Array[Label] = []
		for width in [125, 125, 180]:
			var value := _label("", 27, width)
			row.add_child(value)
			values.append(value)
		_rows.append({"name": stat, "values": values})
	_confirm = _button("AttributeConfirm", "ATTR_CONFIRM")
	_accent_button(_confirm)
	_confirm.pressed.connect(_confirm_values)
	_help.call(_confirm, "ATTR_HELP_CONFIRM")
	content.add_child(_confirm)
	_build_ceremony()


func _build_ceremony() -> void:
	_ceremony = PanelContainer.new()
	_ceremony.name = "CeremonialDiceArtboard"
	_ceremony.size = ARTBOARD
	_ceremony.visible = false
	_ceremony.add_theme_stylebox_override("panel", _board.get_theme_stylebox("panel"))
	add_child(_ceremony)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	_ceremony.add_child(content)
	_ceremony_labels["title"] = _label("CeremonialDiceTitle", 33, 0)
	content.add_child(_ceremony_labels["title"])
	_ceremony_labels["progress"] = _label("CeremonialDiceProgress", 26, 0)
	content.add_child(_ceremony_labels["progress"])
	var container := SubViewportContainer.new()
	container.name = "CeremonialDiceViewportContainer"
	container.custom_minimum_size = Vector2(0, 330)
	container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(container)
	var viewport := SubViewport.new()
	viewport.name = "CeremonialDiceViewport"
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("#101e34")
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("#8194b2")
	environment.environment.ambient_light_energy = 0.5
	world.add_child(environment)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(0, 10, 5.3)
	camera.look_at(Vector3(0, 0.8, 0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.5
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-65, -25, 0)
	light.shadow_enabled = true
	light.light_energy = 1.38
	world.add_child(light)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25, 125, 0)
	fill.light_energy = 0.55
	world.add_child(fill)
	var desk := MeshInstance3D.new()
	desk.mesh = PlaneMesh.new()
	desk.scale = Vector3.ONE * 24
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#0c182d")
	desk.material_override = material
	world.add_child(desk)
	_tray = CEREMONIAL_D6.new()
	_tray.name = "CeremonialD6"
	world.add_child(_tray)
	_tray.finished.connect(_on_roll_finished)
	_tray.settled.connect(_on_roll_settled)
	_ceremony_labels["legend"] = _label("CeremonialDiceLegend", 24, 0)
	content.add_child(_ceremony_labels["legend"])
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 14)
	content.add_child(controls)
	_ceremony_speed = _button("CeremonialDiceSpeed", "ATTR_CEREMONY_SPEED")
	_ceremony_speed.pressed.connect(_toggle_ceremony_speed)
	_help.call(_ceremony_speed, "ATTR_HELP_CEREMONY_SPEED")
	controls.add_child(_ceremony_speed)
	_ceremony_skip = _button("CeremonialDiceSkip", "ATTR_CEREMONY_SKIP")
	_accent_button(_ceremony_skip)
	_ceremony_skip.pressed.connect(end_presentation)
	_help.call(_ceremony_skip, "ATTR_HELP_CEREMONY_SKIP")
	controls.add_child(_ceremony_skip)


func _valid_ceremony_history() -> bool:
	if groups.size() != (3 if three_series else 1):
		return false
	for group in groups:
		if not group is Array or group.size() != 6:
			return false
		for roll in group:
			if not roll is Dictionary or not CEREMONIAL_D6.valid_roll(roll):
				return false
			for history in roll["dice"]:
				if (repeat_ones and history.back() == 1) or (not repeat_ones and history.size() != 1):
					return false
	return true


func _start_presentation() -> void:
	_presentation_failed = false
	if not _valid_ceremony_history():
		_presentation_error("Invalid dice history.")
		return
	_roll_queue.clear()
	for group in groups:
		_roll_queue.append_array(group)
	_roll_index = 0
	refresh()
	_board.visible = false
	_ceremony.visible = true
	_play_next_roll()
	if _ceremony.visible:
		focus_requested.emit(_ceremony_skip)


func _play_next_roll() -> void:
	if _roll_index >= _roll_queue.size():
		_finish_presentation()
		return
	_displayed_sum = -1
	_refresh_ceremony_text()
	if not _tray.play_roll(_roll_queue[_roll_index]):
		_presentation_error("Could not present the recorded dice history.")


func _on_roll_finished(total: int) -> void:
	if _roll_index >= _roll_queue.size() or total != _roll_queue[_roll_index]["sum"]:
		_presentation_error("The displayed dice do not match the recorded sum.")
		return
	_roll_index += 1
	if not _skipping:
		_play_next_roll()


func _on_roll_settled(total: int) -> void:
	_displayed_sum = total
	_refresh_ceremony_text()


func end_presentation() -> void:
	if not _ceremony.visible:
		return
	_skipping = true
	_tray.skip()
	while _ceremony.visible and _roll_index < _roll_queue.size():
		if not _tray.play_roll(_roll_queue[_roll_index]):
			_presentation_error("Could not skip the recorded dice history.")
			break
		_tray.skip()
	_skipping = false
	if _ceremony.visible:
		_finish_presentation()


func _finish_presentation() -> void:
	_ceremony.visible = false
	_board.visible = true
	refresh()
	focus_requested.emit(initial_focus())


func _presentation_error(message: String) -> void:
	push_error(message)
	_presentation_failed = true
	_ceremony.visible = false
	_board.visible = true
	refresh()


func _toggle_ceremony_speed() -> void:
	_tray.speed = 2.0 if _tray.speed == 1.0 else 1.0
	_refresh_ceremony_text()


func _refresh_ceremony_text() -> void:
	_ceremony_labels["title"].text = tr("ATTR_CEREMONY_TITLE").to_upper()
	var progress := [int(_roll_index / 6) + 1, _roll_index % 6 + 1]
	if _displayed_sum >= 0:
		progress.append(_displayed_sum)
		_ceremony_labels["progress"].text = tr("ATTR_CEREMONY_RESULT") % progress
	else:
		_ceremony_labels["progress"].text = tr("ATTR_CEREMONY_PROGRESS") % progress
	_ceremony_labels["legend"].text = tr("ATTR_CEREMONY_LEGEND")
	_ceremony_speed.text = tr("ATTR_CEREMONY_SPEED") % int(_tray.speed)
	_ceremony_skip.text = tr("ATTR_CEREMONY_SKIP")


func _button(node_name: String, key: String) -> Button:
	var button: Button = _button_factory.call(node_name, key)
	button.custom_minimum_size.y = 40
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 26)
	button.add_theme_color_override("font_color", Color("#f4ead4"))
	button.add_theme_color_override("font_hover_color", Color("#fff4d8"))
	button.add_theme_color_override("font_pressed_color", Color("#fff4d8"))
	button.add_theme_color_override("font_disabled_color", Color("#a99e88"))
	var normal := _button_style(Color("#152b39"), Color("#bca379"))
	var hover := _button_style(Color("#294657"), Color("#f1d49a"))
	var selected := _button_style(Color("#66502d"), Color("#f5d894"))
	selected.set_border_width_all(2)
	var disabled := _button_style(Color("#101e29"), Color("#665d4b"))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#fff0bf")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(4)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover_pressed", selected)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", focus)
	return button


func _button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style


func _accent_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _button_style(Color("#604a29"), Color("#e6c482")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#806638"), Color("#ffe4a3")))


func _option(node_name: String, width: float) -> OptionButton:
	var option := OptionButton.new()
	option.name = node_name
	option.custom_minimum_size = Vector2(width, 40)
	option.add_theme_font_override("font", _font)
	option.add_theme_font_size_override("font_size", 26)
	option.add_theme_color_override("font_color", Color("#f4ead4"))
	option.add_theme_color_override("font_disabled_color", Color("#c8bda8"))
	var template := _button("StyleTemplate", "")
	for state in ["normal", "hover", "pressed", "focus"]:
		option.add_theme_stylebox_override(state, template.get_theme_stylebox(state))
	option.add_theme_stylebox_override("disabled", template.get_theme_stylebox("disabled"))
	template.free()
	var popup := option.get_popup()
	popup.about_to_popup.connect(func() -> void: popup_opened.emit())
	popup.popup_hide.connect(func() -> void: popup_closed.emit())
	popup.add_theme_font_override("font", _font)
	popup.add_theme_font_size_override("font_size", 30)
	popup.add_theme_color_override("font_color", Color("#f4ead4"))
	popup.add_theme_color_override("font_hover_color", Color("#fff4d8"))
	popup.add_theme_color_override("font_disabled_color", Color("#a99e88"))
	popup.add_theme_icon_override("radio_checked", RADIO_ON)
	popup.add_theme_icon_override("radio_unchecked", RADIO_OFF)
	popup.add_theme_stylebox_override("panel", _button_style(Color("#10212d"), Color("#d0b479")))
	popup.add_theme_stylebox_override("hover", _button_style(Color("#315266"), Color("#f1d49a")))
	popup.add_theme_constant_override("v_separation", 6)
	popup.add_theme_constant_override("h_separation", 10)
	return option


func _label(node_name: String, font_size: int, width: float) -> Label:
	var label := Label.new()
	if not node_name.is_empty():
		label.name = node_name
	label.custom_minimum_size.x = width
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f4ead4"))
	return label


func open(clan: String) -> bool:
	if not RULES.MODS.has(clan):
		push_error("Unsupported clan for attributes: " + clan)
		return false
	var clan_changed := _clan != clan
	_clan = clan
	if clan_changed and confirmed_group >= 0:
		confirmed_values = RULES.calculate(groups, confirmed_group, confirmed_assignment, _clan)
		if confirmed_values.is_empty():
			push_error("Cannot recalculate confirmed attributes.")
			return false
	refresh()
	return true


func _method_selected(index: int) -> void:
	three_series = index == 1


func _generate_rolls() -> void:
	if not groups.is_empty():
		return
	var generated: Array = RULES.generate(_die_provider, three_series, repeat_ones)
	if generated.is_empty():
		_failed = true
		push_error("Attribute dice provider failed; no rolls were retained.")
		refresh()
		return
	_failed = false
	groups = generated
	if not three_series:
		selected_group = 0
		assignment = [0, 1, 2, 3, 4, 5]
	_start_presentation()


func _select_group(index: int) -> void:
	if index < 0 or index >= groups.size():
		return
	if index == selected_group:
		refresh()
		return
	selected_group = index
	assignment = [-1, -1, -1, -1, -1, -1]
	refresh()


func _assign(item: int, stat_index: int) -> void:
	if selected_group < 0 or not three_series:
		return
	var slot := item - 1
	var previous: int = assignment[stat_index]
	if slot >= 0:
		var other := assignment.find(slot)
		if other >= 0 and other != stat_index:
			assignment[other] = previous
	assignment[stat_index] = slot
	refresh()


func _confirm_values() -> void:
	var values: Dictionary = RULES.calculate(groups, selected_group, assignment, _clan)
	if values.is_empty():
		push_error("Cannot confirm incomplete attribute assignment.")
		return
	confirmed_group = selected_group
	confirmed_assignment = assignment.duplicate()
	confirmed_values = values
	confirmed.emit()


func refresh() -> void:
	_labels["title"].text = tr("ATTR_TITLE").to_upper()
	_labels["intro"].text = tr("ATTR_INTRO")
	for key in ["stat", "roll", "dice", "clan", "base", "final"]:
		_labels[key].text = tr("ATTR_HEADING_" + key.to_upper())
	_method.clear()
	_method.add_item(tr("ATTR_ONE"))
	_method.add_item(tr("ATTR_THREE"))
	_method.select(1 if three_series else 0)
	_method.disabled = not groups.is_empty()
	_repeat.text = tr("ATTR_REPEAT")
	_repeat.set_pressed_no_signal(repeat_ones)
	_repeat.disabled = not groups.is_empty()
	_generate.text = tr("ATTR_GENERATE")
	_generate.visible = groups.is_empty()
	_status.text = tr("ATTR_ERROR") if _failed else ""
	if _presentation_failed:
		_status.text = tr("ATTR_CEREMONY_ERROR")
	elif not groups.is_empty():
		_status.text = tr("ATTR_CONFIRMED") if confirmed_group == selected_group and confirmed_group >= 0 and confirmed_assignment == assignment else tr("ATTR_PENDING")
	_refresh_ceremony_text()
	if _presentation_failed:
		for button in _group_buttons:
			button.visible = false
		for option in _assignment_buttons:
			option.disabled = true
		for button in _dice_buttons:
			button.disabled = true
		_confirm.disabled = true
		return
	for i in 3:
		var button := _group_buttons[i]
		button.visible = groups.size() == 3
		button.set_pressed_no_signal(selected_group == i)
		if groups.size() == 3:
			var sums: Array[String] = []
			for roll in groups[i]:
				sums.append(str(roll["sum"]))
			button.text = ("> " if selected_group == i else "") + tr("ATTR_GROUP") + " %d: " % (i + 1) + " · ".join(sums)
	var values: Dictionary = RULES.calculate(groups, selected_group, assignment, _clan)
	var preview_values := values
	if values.is_empty() and selected_group >= 0:
		var provisional := assignment.duplicate()
		for i in 6:
			if provisional[i] < 0:
				for slot in 6:
					if slot not in provisional:
						provisional[i] = slot
						break
		preview_values = RULES.calculate(groups, selected_group, provisional, _clan)
	for i in 6:
		var row := _rows[i]
		row["name"].text = tr("ATTR_" + STAT_KEYS[i])
		var option := _assignment_buttons[i]
		option.clear()
		option.add_item(tr("ATTR_FREE"))
		if selected_group >= 0:
			for slot in 6:
				var used := assignment.find(slot)
				var marker := " " + tr("ATTR_USED") if used >= 0 and used != i else ""
				option.add_item("%d: %s%s" % [slot + 1, groups[selected_group][slot]["sum"], marker])
		option.select(assignment[i] + 1 if selected_group >= 0 else 0)
		option.disabled = selected_group < 0 or not three_series
		var dice := _dice_buttons[i]
		dice.text = "?"
		dice.disabled = selected_group < 0 or assignment[i] < 0
		if not dice.disabled:
			var parts: Array[String] = []
			for history in groups[selected_group][assignment[i]]["dice"]:
				var faces: Array[String] = []
				for face in history:
					faces.append(str(face))
				parts.append(" → ".join(faces))
			dice.set_meta("help_text", tr("ATTR_TRACE") + "\n" + "  |  ".join(parts))
		elif dice.has_meta("help_text"):
			dice.remove_meta("help_text")
		var stat_values: Dictionary = preview_values.get(STAT_KEYS[i], {}) if assignment[i] >= 0 else {}
		var labels: Array[Label] = row["values"]
		labels[0].text = "%+d" % stat_values["clan_delta"] if not stat_values.is_empty() else "—"
		labels[1].text = str(stat_values["base"]) if not stat_values.is_empty() else "—"
		labels[2].text = str(stat_values["initial_final"]) if not stat_values.is_empty() else "—"
	_confirm.text = tr("ATTR_CONFIRM")
	_confirm.disabled = values.is_empty()


func _layout() -> void:
	if _board == null:
		return
	var factor := minf(size.x / ARTBOARD.x, size.y / ARTBOARD.y)
	_board.scale = Vector2.ONE * factor
	_board.position = (size - ARTBOARD * factor) * 0.5
	_ceremony.scale = _board.scale
	_ceremony.position = _board.position
