extends SceneTree

const RULES := preload("res://game/systems/initial_corruption.gd")
const PANEL := preload("res://game/gui/character_creation/initial_corruption_panel.gd")
const SCENE := "res://game/gui/character_creation/character_creation.tscn"
var calls := 0
var failures := 0


func _initialize() -> void:
	create_timer(120).timeout.connect(func() -> void: push_error("B03 regression timed out."); quit(1))
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("[FAIL] " + message)


func face() -> int:
	calls += 1
	return [17, 7, 5][(calls - 1) % 3]


func d6() -> int:
	return 3


func _run() -> void:
	for a in range(1, 21):
		for b in range(1, 21):
			for c in range(1, 21):
				check(RULES.evaluate([a, b, c]).get("sum") == a + b + c, "Three D20 natural sum")
	for bad in [[], [1, 2], [1, 1, 1, 1], [0, 2, 3], [21, 1, 2], [1.0, 2, 3], [true, 2, 3], ["1", 2, 3]]:
		check(RULES.evaluate(bad).is_empty(), "Invalid input rejected")
	check(RULES.evaluate([16, 5, 12]).sum == 33, "33 example")
	var model := RULES.new()
	check(model.generate(func(): return 0).is_empty(), "Invalid roll is not retained")
	calls = 0
	var data: Dictionary = model.generate(face)
	data["values"][0] = 2
	check(model.generate(face) == {"values": [17, 7, 5], "sum": 29} and calls == 3, "Snapshot is a copy and generation occurs once")

	for quiz_route in [false, true]:
		await _flow(quiz_route)
	print("B03 8000 combinations, failures=", failures)
	quit(1 if failures else 0)


func _flow(quiz_route: bool) -> void:
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	for frame in 4:
		await process_frame
	var creation := layer.get_node("CharacterCreation")
	var sheet := creation.find_child("CharacterSheet", true, false)
	var panel := creation.find_child("InitialCorruption", true, false)
	var attrs := creation.find_child("CharacterAttributes", true, false)
	var selector := creation.find_child("DirectClanSelector", true, false)
	var back := creation.find_child("BackButton", true, false) as Button
	var pc_button := sheet.find_child("SheetCorruption", true, false) as Button
	(creation.find_child("CharacterName", true, false) as LineEdit).text = "Prueba"
	creation.call("_on_next_pressed")
	if quiz_route:
		creation.call("_select_clan_method", "quiz")
		var quiz := creation.find_child("ClanQuestionnaire", true, false)
		var order: Dictionary = quiz.get("order")
		for question in quiz.get("engine").questions:
			quiz.call("_answer", question["id"], order[question["id"]][0])
			creation.call("_on_next_pressed")
		creation.call("_on_questionnaire_choose", quiz.get("result")["recommendations"][0])
	else:
		creation.call("_select_clan_method", "direct")
		selector.call("inspect", "phalantas")
		creation.call("_on_next_pressed")
	var original_clan: String = creation.get("_confirmed_clan")
	creation.call("_on_next_pressed")
	check(creation.get("_stage") == "sheet" and pc_button.disabled, "Locked until attributes confirmed")
	sheet.call("open_corruption")
	check(not sheet.call("corruption_open"), "Cannot open corruption before confirmation")
	(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
	attrs.set("_die_provider", d6)
	attrs.call("_generate_rolls")
	attrs.call("end_presentation")
	(attrs.find_child("AttributeConfirm", true, false) as Button).pressed.emit()
	check(not pc_button.disabled, "Corruption unlocks after confirmation")
	sheet.call("open_corruption")
	panel.set("die_provider", face)
	calls = 0
	creation.call("_on_back_pressed")
	check(not sheet.call("corruption_open") and calls == 0, "Back before roll consumes no dice")
	sheet.call("open_corruption")
	panel.call("start")
	panel.get("tray").set_process(false)
	var first: Dictionary = panel.get("record").snapshot()
	check(panel.get("record") == creation.get("_corruption_record"), "Record belongs to creation draft")
	check(first == {"values": [17, 7, 5], "sum": 29} and calls == 3, "Saved before animation")
	panel.call("start")
	panel.call("toggle_speed")
	check(calls == 3 and panel.get("tray").speed == 2.0 and attrs.get("_tray").speed == 2.0, "Double click and shared speed do not reroll")
	if quiz_route:
		panel.get("tray")._process(1.3)
		check(not panel.get("tray").active and panel.get("revealed"), "Normal animation finishes with its saved result")
	creation.call("_on_back_pressed")
	check(not sheet.call("corruption_open") and not panel.get("tray").active and calls == 3, "Back skips animation and keeps result")
	check(pc_button.text.contains("29"), "Sheet shows total")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		sheet.call("open_corruption")
		panel.call("start")
		check(panel.get("record").snapshot() == first and calls == 3, "Reopen and locale preserve roll")
		check(panel.get("result").text.contains("29"), "Detail is visible")
		await process_frame
		check(root.gui_get_focus_owner() == back, "Back receives focus after rolling")
		creation.call("_on_back_pressed")
	(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
	(attrs.find_child("AttributeConfirm", true, false) as Button).pressed.emit()
	check(panel.get("record").snapshot() == first and calls == 3, "Reconfirming attributes retains corruption")
	var rebuilt := PANEL.new()
	sheet.add_child(rebuilt)
	rebuilt.setup(creation.get("_font"), creation._make_footer_button, creation.get("_corruption_record"), creation._connect_help)
	rebuilt.open()
	check(rebuilt.record.snapshot() == first and rebuilt.revealed and calls == 3, "A rebuilt panel binds to the same draft without rerolling")
	rebuilt.queue_free()
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	if quiz_route:
		creation.call("_on_questionnaire_catalog", "")
	var other_clan := "portos" if original_clan != "portos" else "phalantas"
	selector.call("inspect", other_clan)
	creation.call("_on_next_pressed")
	creation.call("_on_next_pressed")
	check(creation.get("_confirmed_clan") == other_clan, "A different clan was selected")
	check(panel.get("record").snapshot() == first and calls == 3, "Changing clan retains corruption")
	check(panel.get("tray").speed == 2.0, "Ceremonial speed remains shared after navigation")
	check(not pc_button.disabled and pc_button.text.contains("29"), "Confirmed attributes and corruption remain available")
	layer.queue_free()
	await process_frame
	var new_layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(new_layer)
	await process_frame
	var new_panel := new_layer.find_child("InitialCorruption", true, false)
	check(new_panel.get("record").snapshot().is_empty(), "A new character has a fresh record")
	new_panel.set("die_provider", face)
	var settings_path := "user://b03-test-motion-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(not FileAccess.file_exists(settings_path), "Temporary settings path is unused")
	if FileAccess.file_exists(settings_path):
		new_layer.queue_free()
		return
	var config := ConfigFile.new()
	config.set_value("menu", "ambient_motion", false)
	check(config.save(settings_path) == OK, "Temporary motion setting saved")
	new_panel.set("motion_enabled", new_panel.call("_read_motion_setting", settings_path))
	check(DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path)) == OK, "Temporary settings removed")
	new_panel.get("tray").audio_enabled = false
	calls = 0
	new_panel.call("start")
	check(not new_panel.get("tray").active and new_panel.get("revealed") and calls == 3, "Reduced motion immediately reveals the recorded result")
	check(not new_panel.get("tray").audio_enabled, "Muted dice remain muted")
	new_panel.set("record", RULES.new())
	new_panel.set("revealed", false)
	new_panel.set("motion_enabled", true)
	calls = 0
	new_panel.call("start")
	(new_panel.find_child("SkipPC", true, false) as Button).pressed.emit()
	check(not new_panel.get("tray").active and new_panel.get("record").snapshot().sum == 29 and calls == 3, "Skip button reveals the original roll")
	new_layer.queue_free()
	await process_frame
