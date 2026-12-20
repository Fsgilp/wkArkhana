extends Control

signal state_changed
signal open_catalog(clan_id: String)
signal choose_clan(clan_id: String)

const ENGINE := preload("res://game/gui/character_creation/clan_questionnaire_engine.gd")
const EMBLEMS := preload("res://game/gui/character_creation/clan_emblems.gd")
const DATA_PATH := "res://assets/ui/character_creation/data/clan_questionnaire.json"

var engine := ENGINE.new()
var state: Dictionary = {}
var answers: Dictionary:
	get: return state.get("answers", {})
var order: Dictionary:
	get: return state.get("order", {})
var index: int:
	get: return state.get("index", 0)
	set(value): state["index"] = value
var mode: String:
	get: return state.get("mode", "question")
	set(value): state["mode"] = value
var result: Dictionary:
	get: return state.get("result", {})
	set(value): state["result"] = value
var valid := false
var _rng := RandomNumberGenerator.new()
var _font: Font
var _catalog: Dictionary
var _content: VBoxContainer
var _status: VBoxContainer
var _scroll: ScrollContainer
var _restart: ConfirmationDialog
var _confirmed_clan := ""
var _appearance_clans: Array = []


func setup(font: Font, catalog: Dictionary, attempt_state: Dictionary) -> bool:
	_font = font
	_catalog = catalog
	state = attempt_state
	name = "ClanQuestionnaire"
	anchor_left = 0.07
	anchor_top = 0.20
	anchor_right = 0.93
	anchor_bottom = 0.90
	_build()
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Cannot open questionnaire data: " + error_string(FileAccess.get_open_error()))
	else:
		var json := JSON.new()
		if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
			push_error("Invalid questionnaire JSON: " + json.get_error_message())
		else:
			valid = engine.setup(json.data, catalog)
	if valid:
		_rng.randomize()
		if state.is_empty():
			state["answers"] = {}
			state["order"] = {}
			state["result"] = {}
			_new_attempt()
	refresh()
	return valid


func _build() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.065, 0.105, 0.94)
	style.border_color = Color("#cda96f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	panel.add_child(layout)
	_status = VBoxContainer.new()
	_status.add_theme_constant_override("separation", 2)
	_status.visible = false
	layout.add_child(_status)
	_scroll = ScrollContainer.new()
	_scroll.name = "QuestionnaireScroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	layout.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
	_scroll.add_child(_content)
	_restart = ConfirmationDialog.new()
	_restart.name = "RestartQuestionnaireConfirmation"
	_restart.add_theme_font_override("font", _font)
	_restart.confirmed.connect(_new_attempt)
	add_child(_restart)


func _new_attempt() -> void:
	answers.clear()
	order.clear()
	index = 0
	mode = "question"
	result.clear()
	for question in engine.questions:
		var shuffled: Array = []
		for option in question["options"]:
			shuffled.append(option["id"])
		for i in range(shuffled.size() - 1, 0, -1):
			var j := _rng.randi_range(0, i)
			var temporary: Variant = shuffled[i]
			shuffled[i] = shuffled[j]
			shuffled[j] = temporary
		order[question["id"]] = shuffled
	refresh()
	_focus_current()


func refresh() -> void:
	if not is_instance_valid(_content):
		return
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	for child in _status.get_children():
		_status.remove_child(child)
		child.queue_free()
	_status.visible = false
	_restart.dialog_text = tr("CLAN_QUIZ_LEAVE_CONFIRM")
	_restart.ok_button_text = tr("CLAN_QUIZ_ACCEPT")
	_restart.cancel_button_text = tr("CLAN_QUIZ_CANCEL")
	if not valid:
		_add_label(tr("CLAN_QUIZ_DATA_ERROR"), 29, Color("#f1dfb9"))
		_add_action("QuizDirect", "CLAN_QUIZ_DIRECT", func() -> void: open_catalog.emit(""))
	elif mode == "question":
		_show_question()
	else:
		_show_results()
	state_changed.emit()


func _show_question() -> void:
	var question: Dictionary = engine.questions[index]
	var qid: String = question["id"]
	_add_label(tr("CLAN_QUIZ_INTRO"), 25, Color("#e5dcca"))
	_add_label(tr("CLAN_QUIZ_QUESTION_COUNT").replace("{current}", str(index + 1)).replace("{total}", str(engine.questions.size())), 25, Color("#d8b77c"))
	_add_label(tr("CLAN_QUIZ_" + qid.to_upper() + "_TITLE"), 34, Color("#f1d5a5"))
	_add_label(tr("CLAN_QUIZ_" + qid.to_upper() + "_QUESTION"), 29, Color("#f4ead4"))
	for oid in order[qid]:
		var button := _button("Answer_" + str(oid), 27)
		button.text = tr("CLAN_QUIZ_" + str(oid).to_upper())
		button.toggle_mode = true
		button.button_pressed = answers.get(qid, "") == oid
		button.pressed.connect(_answer.bind(qid, str(oid)))
		_content.add_child(button)
	_add_action("QuizDirect", "CLAN_QUIZ_DIRECT", func() -> void: open_catalog.emit(""))


func _show_results() -> void:
	_add_label(tr("CLAN_QUIZ_RESULT_TITLE"), 36, Color("#f1d5a5"))
	_add_label(tr("CLAN_QUIZ_RESULT_INTRO"), 27, Color("#e5dcca"))
	if not _confirmed_clan.is_empty():
		_status.visible = true
		_status.add_child(_result_label("QuizSelectionNotice", tr("CLAN_QUIZ_SELECTED_DESC").replace("{clan}", str(_clan(_confirmed_clan)["name"])), 29, Color("#edca89")))
		var appearance_key := "appearance.resume" if _appearance_clans.has(_confirmed_clan) else "CLAN_QUIZ_APPEARANCE_PENDING"
		_status.add_child(_result_label("QuizAppearancePending", tr(appearance_key), 25, Color("#f4ead4")))
	if result["leaders"].size() > 1:
		_add_label(tr("CLAN_QUIZ_TIE"), 25, Color("#edca89"))
	for id in result["recommendations"]:
		_add_result_card(str(id))
	_add_action("QuizAllClans", "CLAN_QUIZ_ALL_CLANS", func() -> void: open_catalog.emit(""))
	_add_action("QuizReview", "CLAN_QUIZ_REVIEW_ANSWERS", _review)
	_add_action("QuizRestart", "CLAN_QUIZ_RESTART", func() -> void: _restart.popup_centered())


func _add_result_card(id: String) -> void:
	var clan := _clan(id)
	var key := "CLAN_" + id.to_upper() + "_"
	var card := PanelContainer.new()
	card.name = "ResultCard_" + id
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.gui_input.connect(_on_result_card_input.bind(id))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.07, 0.11, 0.92)
	style.border_color = Color("#edca89") if id == _confirmed_clan else Color(0.81, 0.66, 0.42, 0.5)
	style.set_border_width_all(2 if id == _confirmed_clan else 1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(14)
	card.add_theme_stylebox_override("panel", style)
	_content.add_child(card)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	row.add_child(EMBLEMS.view(id, 112))
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 5)
	row.add_child(content)
	var heading := _result_label("ResultHeading_" + id, str(clan["name"]) + " — " + tr(key + "ALIAS"), 36, Color("#f1d5a5"))
	content.add_child(heading)
	var affinity := tr("CLAN_QUIZ_TOP") if result["leaders"].has(id) else tr("CLAN_QUIZ_OTHER")
	content.add_child(_result_label("ResultAffinity_" + id, affinity, 25, Color("#d8b77c")))
	content.add_child(_result_label("ResultReason_" + id, tr("CLAN_QUIZ_REASON_" + id.to_upper()), 26, Color("#f4ead4")))
	var traits: PackedStringArray = []
	for i in clan["bonuses"].size():
		traits.append(tr(key + "BONUSES_" + str(i + 1)))
	for i in clan["penalties"].size():
		traits.append(tr(key + "PENALTIES_" + str(i + 1)))
	content.add_child(_result_label("ResultTraits_" + id, "  ·  ".join(traits), 24, Color("#d5d5cf")))
	var button := _button("Result_" + id, 26)
	button.text = tr("CLAN_QUIZ_SELECTED") if id == _confirmed_clan else tr("CLAN_QUIZ_CHOOSE")
	button.pressed.connect(choose_clan.emit.bind(id))
	content.add_child(button)


func _result_label(node_name: String, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _on_result_card_input(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		choose_clan.emit(id)


func set_confirmed_clan(id: String) -> void:
	_confirmed_clan = id


func set_appearance_clans(value: Array) -> void:
	_appearance_clans = value


func show_confirmation() -> void:
	_scroll.scroll_vertical = 0
	refresh()
	_focus_current()


func _clan(id: String) -> Dictionary:
	for clan: Dictionary in _catalog["clans"]:
		if clan["id"] == id:
			return clan
	push_error("Questionnaire clan missing from catalogue: " + id)
	return {}


func _add_label(text: String, font_size: int, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	_content.add_child(label)


func _button(node_name: String, font_size: int) -> Button:
	var button := Button.new()
	button.name = node_name
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = 58
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#f2e7d2"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.03, 0.07, 0.11, 0.92)
	normal.border_color = Color(0.81, 0.66, 0.42, 0.5)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	normal.content_margin_top = 9
	normal.content_margin_bottom = 9
	button.add_theme_stylebox_override("normal", normal)
	var selected := normal.duplicate() as StyleBoxFlat
	selected.bg_color = Color(0.12, 0.22, 0.30, 0.98)
	selected.border_color = Color("#edca89")
	selected.set_border_width_all(2)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover", selected)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#edca89")
	focus.set_border_width_all(3)
	button.add_theme_stylebox_override("focus", focus)
	return button


func _add_action(node_name: String, key: String, action: Callable) -> void:
	var button := _button(node_name, 25)
	button.text = tr(key)
	button.pressed.connect(action)
	_content.add_child(button)


func _answer(qid: String, oid: String) -> void:
	answers[qid] = oid
	result.clear()
	refresh()
	var selected := _content.find_child("Answer_" + oid, false, false) as Button
	if selected != null:
		selected.grab_focus()


func can_advance() -> bool:
	return valid and mode == "question" and answers.has(engine.questions[index]["id"])


func advance() -> void:
	if not can_advance():
		return
	if index < engine.questions.size() - 1:
		index += 1
	else:
		result = engine.analyze(answers)
		if result.is_empty():
			valid = false
		else:
			mode = "results"
	_scroll.scroll_vertical = 0
	refresh()
	_focus_current()


func back() -> bool:
	if not valid:
		return false
	if mode == "results":
		_review()
		return true
	if index > 0:
		index -= 1
		_scroll.scroll_vertical = 0
		refresh()
		_focus_current()
		return true
	return false


func _review() -> void:
	mode = "question"
	index = engine.questions.size() - 1
	_scroll.scroll_vertical = 0
	refresh()
	_focus_current()


func focus_current() -> void:
	_focus_current()


func _focus_current() -> void:
	if not is_visible_in_tree() or not valid:
		return
	var target: Control
	if mode == "question":
		var qid: String = engine.questions[index]["id"]
		var oid: String = answers.get(qid, order[qid][0])
		target = _content.find_child("Answer_" + oid, false, false) as Control
	else:
		target = _content.find_child("Result_" + str(result["recommendations"][0]), true, false) as Control
	if target != null:
		target.grab_focus()
