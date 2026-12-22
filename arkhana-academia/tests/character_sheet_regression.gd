extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"

var failures := 0


func _initialize() -> void:
	create_timer(60).timeout.connect(func() -> void: push_error("Character sheet regression timed out."); quit(1))
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _saves() -> Dictionary:
	var files := {}
	for file_name in DirAccess.get_files_at("user://"):
		if file_name.begins_with("save"):
			files[file_name] = FileAccess.get_sha256("user://" + file_name)
	return files


func _run() -> void:
	await process_frame
	var saves := _saves()
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	await process_frame
	await process_frame
	await process_frame
	await process_frame
	var creation := layer.get_node("CharacterCreation")
	var appearance := creation.find_child("AppearancePage", true, false)
	var selector := creation.find_child("DirectClanSelector", true, false)
	var sheet := creation.find_child("CharacterSheet", true, false)
	var preview := sheet.find_child("SheetPortrait", true, false)
	var name_input := creation.find_child("CharacterName", true, false) as LineEdit
	var next := creation.find_child("NextButton", true, false) as Button
	var back := creation.find_child("BackButton", true, false) as Button
	name_input.text = "WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW"
	creation.call("_select_difficulty", "hard")
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "direct")
	selector.call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	for choice in [["hair_style", "punk"], ["hair_color", "green"], ["eye_shape", "open"], ["eye_color", "jade"], ["skin_color", "ebony"]]:
		appearance.call("_set_option", choice[0], choice[1])
	var profile: Dictionary = appearance.get("profile").duplicate(true)
	creation.call("_on_next_pressed")
	await process_frame
	await process_frame
	_check(creation.get("_stage") == "sheet" and sheet.visible and not next.visible, "Direct route opens a terminal sheet without a finish button")
	_check((sheet.find_child("SheetName", true, false) as Label).text == name_input.text and (sheet.find_child("SheetClan", true, false) as Label).text == "Phalantas", "Sheet shows the real name and confirmed clan")
	_check(preview.get("profile") == profile and (sheet.find_child("SheetEmblem", true, false) as TextureRect).texture.resource_path.ends_with("phalantas.png"), "Portrait and emblem reflect the confirmed profile")
	_check(root.gui_get_focus_owner() == back, "Back to appearance has keyboard focus")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			root.size = viewport_size
			root.content_scale_size = viewport_size
			await process_frame
			await process_frame
			var bounds := Rect2(Vector2.ZERO, creation.get_viewport_rect().size)
			var board := sheet.find_child("SheetArtboard", true, false) as Control
			var footer := creation.find_child("CreationFooter", true, false) as Control
			var header := creation.find_child("CreationHeader", true, false) as Control
			var portrait := sheet.find_child("SheetPortrait", true, false) as Control
			var attributes_button := sheet.find_child("SheetAttributes", true, false) as Control
			_check(bounds.encloses(board.get_global_rect()) and sheet.get_global_rect().encloses(board.get_global_rect()) and board.get_global_rect().encloses(portrait.get_global_rect()) and not board.get_global_rect().intersects(footer.get_global_rect()) and not board.get_global_rect().intersects(header.get_global_rect()), "Sheet and portrait fit between header and footer: %s %s" % [locale, viewport_size])
			_check(board.get_global_rect().encloses(attributes_button.get_global_rect()) and not attributes_button.get_global_rect().intersects(footer.get_global_rect()), "Attributes button fits in the sheet: %s %s" % [locale, viewport_size])
			for node_name in ["SheetName", "SheetClan", "SheetValue_sex", "SheetValue_difficulty", "SheetValue_style", "SheetValue_hair", "SheetValue_shape", "SheetValue_eye", "SheetValue_skin"]:
				var label := sheet.find_child(node_name, true, false) as Label
				_check(board.get_global_rect().encloses(label.get_global_rect()) and label.size.y + 0.1 >= label.get_combined_minimum_size().y, "Sheet text fits: %s %s %s" % [node_name, locale, viewport_size])
			for item in [["sex", "CREATE_BOY"], ["difficulty", "CREATE_HARD"], ["style", "modular.style.punk"], ["hair", "modular.hair.green"], ["shape", "modular.shape.open"], ["eye", "modular.eye.jade"], ["skin", "modular.skin.ebony"]]:
				var translated := TranslationServer.translate(item[1])
				_check(translated != item[1] and (sheet.find_child("SheetValue_" + item[0], true, false) as Label).text == translated, "Each value is localized from the draft: %s %s" % [locale, item[0]])
			_check(appearance.get("profile") == profile and preview.get("profile") == profile, "Language and resolution changes preserve all choices")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "appearance" and appearance.get("profile") == profile, "Back preserves the appearance")
	appearance.call("_set_option", "eye_color", "blue")
	var changed: Dictionary = appearance.get("profile").duplicate(true)
	creation.call("_on_next_pressed")
	_check(preview.get("profile") == changed and (sheet.find_child("SheetValue_eye", true, false) as Label).text == TranslationServer.translate("modular.eye.blue"), "One changed feature updates the sheet and portrait")
	profile["eye_color"] = "blue"
	_check(profile == changed, "Changing one feature leaves the others untouched")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	selector.call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	_check(appearance.get("profile") == changed and name_input.text.length() == 32 and creation.get("_difficulty") == "hard", "Reconfirming the same clan preserves identity and appearance")
	appearance.call("_set_option", "hair_style", "bald")
	var bald: Dictionary = appearance.get("profile").duplicate(true)
	creation.call("_on_next_pressed")
	_check(not (sheet.find_child("SheetRow_hair", true, false) as Control).visible and preview.get("profile") == bald and bald["hair_color"] == "green", "Bald hides hair color without changing it")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	selector.call("inspect", "portos")
	creation.call("_on_next_pressed")
	var new_profile: Dictionary = appearance.get("profile").duplicate(true)
	creation.call("_on_next_pressed")
	_check(new_profile["clan_id"] == "portos" and new_profile != bald and preview.get("profile") == new_profile and (sheet.find_child("SheetClan", true, false) as Label).text == "Portos" and (sheet.find_child("SheetEmblem", true, false) as TextureRect).texture.resource_path.ends_with("portos.png"), "A changed clan resets appearance and updates sheet and emblem")

	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	creation.call("_select_girl")
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "quiz")
	var quiz := creation.find_child("ClanQuestionnaire", true, false)
	var order: Dictionary = quiz.get("order").duplicate(true)
	for question in quiz.get("engine").questions:
		var id: String = question["id"]
		quiz.call("_answer", id, order[id][0])
		creation.call("_on_next_pressed")
	var result: Dictionary = quiz.get("result").duplicate(true)
	var answers: Dictionary = quiz.get("answers").duplicate(true)
	var recommended: String = result["recommendations"][0]
	creation.call("_on_questionnaire_choose", recommended)
	appearance.call("_set_option", "hair_style", "punk")
	appearance.call("_set_option", "skin_color", "fair")
	creation.call("_on_next_pressed")
	_check(creation.get("_stage") == "sheet" and preview.get("profile")["sex"] == "female" and preview.get("profile")["clan_id"] == recommended, "Quiz recommendation reaches the sheet with the female model")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "quiz" and quiz.get("answers") == answers and quiz.get("order") == order and quiz.get("result") == result, "Returning through appearance preserves the questionnaire attempt")
	creation.call("_on_questionnaire_catalog", "")
	var other := "phalantas" if recommended != "phalantas" else "portos"
	selector.call("inspect", other)
	creation.call("_on_next_pressed")
	creation.call("_on_next_pressed")
	_check(creation.get("_stage") == "sheet" and preview.get("profile")["clan_id"] == other and (sheet.find_child("SheetEmblem", true, false) as TextureRect).texture.resource_path.ends_with(other + ".png"), "Choosing another clan from the quiz catalogue updates the sheet")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "quiz" and quiz.get("answers") == answers and quiz.get("order") == order, "Catalogue route returns to the same questionnaire attempt")
	_check(current_scene == layer and _saves() == saves, "Sheet navigation neither starts P0 nor changes saves")
	layer.queue_free()
	await process_frame
	print("CHARACTER_SHEET_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
