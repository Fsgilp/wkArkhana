extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
const RULES := preload("res://game/systems/attribute_generation.gd")
var failures := 0
var calls := 0


func _initialize() -> void:
	create_timer(90).timeout.connect(func() -> void: push_error("Attribute regression timed out."); quit(1))
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _die() -> int:
	calls += 1
	return [1, 2, 3, 4, 5, 6][(calls - 1) % 6]


func _saves() -> Dictionary:
	var files := {}
	for file_name in DirAccess.get_files_at("user://"):
		if file_name.begins_with("save"):
			files[file_name] = FileAccess.get_sha256("user://" + file_name)
	return files


func _run() -> void:
	await process_frame
	var saves := _saves()
	for triple in [false, true]:
		for repeat in [false, true]:
			var layer := (load(SCENE) as PackedScene).instantiate()
			root.add_child(layer)
			current_scene = layer
			for frame in 4:
				await process_frame
			var creation := layer.get_node("CharacterCreation")
			var selector := creation.find_child("DirectClanSelector", true, false)
			var appearance := creation.find_child("AppearancePage", true, false)
			var sheet := creation.find_child("CharacterSheet", true, false)
			var attrs := creation.find_child("CharacterAttributes", true, false)
			(creation.find_child("CharacterName", true, false) as LineEdit).text = "Prueba"
			creation.call("_on_next_pressed")
			var quiz: Control
			var answers := {}
			if triple:
				creation.call("_select_clan_method", "quiz")
				quiz = creation.find_child("ClanQuestionnaire", true, false)
				var order: Dictionary = quiz.get("order")
				for question in quiz.get("engine").questions:
					quiz.call("_answer", question["id"], order[question["id"]][0])
					creation.call("_on_next_pressed")
				answers = quiz.get("answers").duplicate(true)
				creation.call("_on_questionnaire_choose", quiz.get("result")["recommendations"][0])
			else:
				creation.call("_select_clan_method", "direct")
				selector.call("inspect", "phalantas")
				creation.call("_on_next_pressed")
			appearance.call("_set_option", "skin_color", "ebony")
			var profile: Dictionary = appearance.get("profile").duplicate(true)
			creation.call("_on_next_pressed")
			_check(creation.get("_stage") == "sheet" and sheet.visible, "B01 reaches the sheet")
			(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
			_check(creation.get("_stage") == "attributes", "Attributes open from the sheet")
			await process_frame
			_check(root.gui_get_focus_owner() == attrs.find_child("AttributeMethod", true, false), "Initial method receives keyboard focus")
			attrs.set("_die_provider", _die)
			calls = 0
			if not triple and not repeat:
				attrs.set("_die_provider", func() -> int: return 7)
				attrs.call("_generate_rolls")
				_check(attrs.get("groups").is_empty() and attrs.get("confirmed_values").is_empty() and not (attrs.find_child("AttributeStatus", true, false) as Label).text.is_empty(), "A faulty die reports an error without retaining partial rolls")
				attrs.set("_die_provider", _die)
			var method := attrs.find_child("AttributeMethod", true, false) as OptionButton
			var popup := method.get_popup()
			var switch := attrs.find_child("AttributeRepeatOnes", true, false) as CheckButton
			var cursor := root.get_node("Cursor") as CanvasLayer
			var original_mouse_mode := Input.get_mouse_mode()
			var original_cursor_visible := cursor.visible
			method.show_popup()
			await process_frame
			_check(popup.visible and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE and not cursor.visible, "Opening a native dropdown makes the system cursor visible without a duplicate")
			popup.hide()
			await process_frame
			_check(Input.get_mouse_mode() == original_mouse_mode and cursor.visible == original_cursor_visible, "Closing a dropdown restores the previous cursor")
			if DisplayServer.get_name() != "headless":
				method.show_popup()
				await process_frame
				var escape := InputEventKey.new()
				escape.keycode = KEY_ESCAPE
				escape.pressed = true
				Input.parse_input_event(escape)
				await process_frame
				_check(not popup.visible and Input.get_mouse_mode() == original_mouse_mode and cursor.visible == original_cursor_visible, "Escape closes the dropdown and restores the cursor")
				escape.pressed = false
				Input.parse_input_event(escape)
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			cursor.visible = false
			method.show_popup()
			await process_frame
			popup.hide()
			await process_frame
			_check(Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE and not cursor.visible, "Dropdown preserves a previously visible system cursor and hidden game cursor")
			Input.set_mouse_mode(original_mouse_mode)
			cursor.visible = original_cursor_visible
			_check(popup.get_theme_font("font") == method.get_theme_font("font") and popup.get_theme_font_size("font_size") >= method.get_theme_font_size("font_size"), "Dropdown uses a readable matching font")
			_check(popup.get_theme_icon("radio_checked") != popup.get_theme_icon("radio_unchecked") and switch.get_theme_icon("checked") != switch.get_theme_icon("unchecked"), "Dropdown and switch have distinct selection indicators")
			method.select(1 if triple else 0)
			method.item_selected.emit(1 if triple else 0)
			switch.button_pressed = repeat
			(attrs.find_child("AttributeGenerate", true, false) as Button).pressed.emit()
			_check(switch.disabled and switch.button_pressed == repeat, "The locked switch retains its visible on/off state")
			var groups: Array = attrs.get("groups").duplicate(true)
			var count := calls
			var ceremony := attrs.find_child("CeremonialDiceArtboard", true, false) as Control
			var tray := attrs.find_child("CeremonialD6", true, false)
			_check(ceremony.visible and tray.active and attrs.get("_roll_index") == 0, "Generation starts the first recorded ceremonial roll")
			var expected_queue := []
			for group in groups:
				expected_queue.append_array(group)
			_check(attrs.get("_roll_queue") == expected_queue, "The presentation receives every original roll in order")
			for locale in ["es", "en"]:
				root.get_node("GameLocale").set_locale(locale)
				for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
					root.size = viewport_size
					root.content_scale_size = viewport_size
					for frame in 3:
						await process_frame
					_check(attrs.get_global_rect().encloses(ceremony.get_global_rect()), "Ceremony fits the available area")
					for node_name in ["CeremonialDiceTitle", "CeremonialDiceProgress", "CeremonialDiceViewportContainer", "CeremonialDiceLegend", "CeremonialDiceSpeed", "CeremonialDiceSkip"]:
						var control := attrs.find_child(node_name, true, false) as Control
						_check(ceremony.get_global_rect().encloses(control.get_global_rect()), "Ceremony control fits: %s %s %s" % [node_name, locale, viewport_size])
				_check((attrs.find_child("CeremonialDiceSkip", true, false) as Button).text == attrs.tr("ATTR_CEREMONY_SKIP"), "Ceremony updates language during animation")
			(attrs.find_child("CeremonialDiceSpeed", true, false) as Button).pressed.emit()
			_check(tray.speed == 2.0 and attrs.get("groups") == groups and calls == count, "Speed changes presentation only")
			(attrs.find_child("CeremonialDiceSpeed", true, false) as Button).pressed.emit()
			_check(tray.speed == 1.0, "Speed returns to normal")
			if not triple and not repeat:
				tray.set_process(false)
				for i in expected_queue.size():
					tray._process(1.81)
				tray.set_process(true)
			elif triple:
				creation.call("_on_back_pressed")
				_check(creation.get("_stage") == "sheet" and not ceremony.visible and not tray.active, "Leaving during presentation completes it safely")
				(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
			else:
				(attrs.find_child("CeremonialDiceSkip", true, false) as Button).pressed.emit()
			_check(not ceremony.visible and attrs.get("_roll_index") == expected_queue.size() and attrs.get("groups") == groups and calls == count, "Skipping completes all recorded rolls without generating new dice")
			if not triple and not repeat:
				var invalid: Array = groups.duplicate(true)
				invalid[0][0]["sum"] = 42
				attrs.set("groups", invalid)
				attrs.call("_start_presentation")
				_check(attrs.get("groups") == invalid and not ceremony.visible and not (attrs.find_child("AttributeStatus", true, false) as Label).text.is_empty() and (attrs.find_child("AttributeConfirm", true, false) as Button).disabled, "Invalid history preserves the draft and reports an error")
				attrs.set("groups", groups)
				attrs.set("_presentation_failed", false)
				attrs.call("refresh")
			await process_frame
			var focused_name := "AttributeGroup0" if triple else "AttributeDice_FUE"
			_check(root.gui_get_focus_owner() == attrs.find_child(focused_name, true, false), "Focus moves to an available control after rolling")
			_check(groups.size() == (3 if triple else 1) and calls >= (54 if triple else 18), "Selected method generates the correct group count")
			_check(not repeat or groups[0][0]["dice"][0] == [1, 2], "Rerolls preserve individual history")
			attrs.call("_generate_rolls")
			_check(calls == count and attrs.get("groups") == groups, "Generating twice cannot reroll")
			_check(not (attrs.find_child("AttributeGenerate", true, false) as Button).visible, "No repeat-all action is offered")
			if triple:
				_check((attrs.find_child("AttributeConfirm", true, false) as Button).disabled, "Incomplete assignment cannot be confirmed")
				(attrs.find_child("AttributeGroup1", true, false) as Button).pressed.emit()
				var group1 := attrs.find_child("AttributeGroup1", true, false) as Button
				var group2 := attrs.find_child("AttributeGroup2", true, false) as Button
				_check(group1.button_pressed and not group2.button_pressed, "Selected series has its persistent selected state")
				group2.pressed.emit()
				_check(group2.button_pressed and not group1.button_pressed, "Changing series moves the selected state")
				group1.pressed.emit()
				for i in 2:
					(attrs.find_child("AttributeAssignment_" + RULES.STATS[i], true, false) as OptionButton).item_selected.emit(i + 1)
				group1.set_pressed_no_signal(false)
				group1.pressed.emit()
				_check(group1.button_pressed and attrs.get("assignment") == [0, 1, -1, -1, -1, -1], "Reselecting a series keeps its highlight and assignment")
				creation.call("_on_back_pressed")
				(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
				_check(attrs.get("assignment") == [0, 1, -1, -1, -1, -1] and attrs.get("confirmed_values").is_empty() and calls == count, "An incomplete assignment remains a draft across navigation")
				for i in range(2, 6):
					(attrs.find_child("AttributeAssignment_" + RULES.STATS[i], true, false) as OptionButton).item_selected.emit(i + 1)
				(attrs.find_child("AttributeAssignment_FUE", true, false) as OptionButton).item_selected.emit(2)
				_check(attrs.get("assignment") == [1, 0, 2, 3, 4, 5], "Occupied positions swap without losing duplicate values")
			var assigned: Array = attrs.get("assignment").duplicate()
			_check(not (attrs.find_child("AttributeConfirm", true, false) as Button).disabled, "Complete assignment can be confirmed")
			var trace: String = attrs.find_child("AttributeDice_FUE", true, false).get_meta("help_text")
			_check(not trace.is_empty(), "Dice history has contextual help")
			if not triple and not repeat:
				(attrs.find_child("AttributeDice_FUE", true, false) as Button).pressed.emit()
				await create_timer(0.3).timeout
				var help := creation.find_child("ContextHelp", true, false) as Control
				_check(help.visible and (help.find_child("ContextHelpText", true, false) as RichTextLabel).text == trace, "Clicking dice opens the recorded history")
				popup.about_to_popup.emit()
				_check(not help.visible, "Opening a dropdown hides overlapping contextual help")
				popup.popup_hide.emit()
			for locale in ["es", "en"]:
				root.get_node("GameLocale").set_locale(locale)
				for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
					root.size = viewport_size
					root.content_scale_size = viewport_size
					for frame in 4:
						await process_frame
					var board := attrs.find_child("AttributesArtboard", true, false) as Control
					var footer := creation.find_child("CreationFooter", true, false) as Control
					var header := creation.find_child("CreationHeader", true, false) as Control
					_check(attrs.get_global_rect().encloses(board.get_global_rect()) and not board.get_global_rect().intersects(footer.get_global_rect()) and not board.get_global_rect().intersects(header.get_global_rect()), "Attribute board fits %s %s" % [locale, viewport_size])
					for node_name in ["AttributesTitle", "AttributeIntro", "AttributeConfirm", "AttributeAssignment_FUE", "AttributeAssignment_PRE", "AttributeName_CON", "AttributeName_INT", "AttributeName_ITC"]:
						var control := attrs.find_child(node_name, true, false) as Control
						_check(board.get_global_rect().encloses(control.get_global_rect()), "Attribute control fits: %s %s %s" % [node_name, locale, viewport_size])
				_check(attrs.get("groups") == groups and attrs.get("assignment") == assigned and calls == count, "Language and resolution never consume dice")
			(attrs.find_child("AttributeConfirm", true, false) as Button).pressed.emit()
			var original: Dictionary = attrs.get("confirmed_values").duplicate(true)
			var original_clan: String = profile["clan_id"]
			_check(creation.get("_stage") == "sheet" and original == RULES.calculate(groups, 1 if triple else 0, assigned, original_clan), "Confirmation stores engine results and returns to sheet")
			creation.call("_on_back_pressed")
			_check(appearance.get("profile") == profile, "Returning retains appearance")
			appearance.call("_set_option", "eye_color", "blue")
			creation.call("_on_next_pressed")
			(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
			_check(attrs.get("confirmed_values") == original and calls == count, "Editing appearance does not regenerate")
			creation.call("_on_back_pressed")
			creation.call("_on_back_pressed")
			creation.call("_on_back_pressed")
			if triple:
				_check(quiz.get("answers") == answers, "Returning preserves quiz answers")
				creation.call("_on_questionnaire_catalog", "")
			var other := "portos" if original_clan != "portos" else "phalantas"
			selector.call("inspect", other)
			creation.call("_on_next_pressed")
			_check(attrs.get("confirmed_values") == RULES.calculate(groups, 1 if triple else 0, assigned, other) and calls == count, "Clan change immediately updates the draft without rolling")
			creation.call("_on_next_pressed")
			(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
			_check(attrs.get("confirmed_values") == RULES.calculate(groups, 1 if triple else 0, assigned, other) and attrs.get("groups") == groups and calls == count, "Changing clan recalculates without rolling")
			_check(current_scene == layer and _saves() == saves, "No game or save is created")
			if triple:
				var assignment_option := attrs.find_child("AttributeAssignment_FUE", true, false) as OptionButton
				assignment_option.show_popup()
				await process_frame
				_check(assignment_option.get_popup().visible and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE and not cursor.visible, "Assignment dropdown also exposes the system cursor")
			layer.queue_free()
			await process_frame
			_check(Input.get_mouse_mode() == original_mouse_mode and cursor.visible == original_cursor_visible, "Leaving creation restores the cursor even with a popup open")
	print("CHARACTER_ATTRIBUTES_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
