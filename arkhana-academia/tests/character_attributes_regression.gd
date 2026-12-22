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
			method.select(1 if triple else 0)
			method.item_selected.emit(1 if triple else 0)
			(attrs.find_child("AttributeRepeatOnes", true, false) as CheckButton).button_pressed = repeat
			(attrs.find_child("AttributeGenerate", true, false) as Button).pressed.emit()
			var groups: Array = attrs.get("groups").duplicate(true)
			var count := calls
			_check(groups.size() == (3 if triple else 1) and calls >= (54 if triple else 18), "Selected method generates the correct group count")
			_check(not repeat or groups[0][0]["dice"][0] == [1, 2], "Rerolls preserve individual history")
			attrs.call("_generate_rolls")
			_check(calls == count and attrs.get("groups") == groups, "Generating twice cannot reroll")
			_check(not (attrs.find_child("AttributeGenerate", true, false) as Button).visible, "No repeat-all action is offered")
			if triple:
				_check((attrs.find_child("AttributeConfirm", true, false) as Button).disabled, "Incomplete assignment cannot be confirmed")
				(attrs.find_child("AttributeGroup1", true, false) as Button).pressed.emit()
				for i in 2:
					(attrs.find_child("AttributeAssignment_" + RULES.STATS[i], true, false) as OptionButton).item_selected.emit(i + 1)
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
			layer.queue_free()
			await process_frame
	print("CHARACTER_ATTRIBUTES_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
