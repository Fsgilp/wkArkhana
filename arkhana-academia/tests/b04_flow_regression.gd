extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
const RULES := preload("res://game/systems/traits/traits.gd")
const PANEL := preload("res://game/gui/character_creation/traits_panel.gd")
var failures := 0
var calls := 0
var pc_calls := 0
var faces := [1, 1, 1, 1, 3, 6, 3, 6, 5, 2]


func _initialize() -> void:
	create_timer(120).timeout.connect(func() -> void: push_error("B04 flow regression timed out."); quit(1))
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("[FAIL] " + message)


func d6() -> int:
	calls += 1
	return faces[(calls - 1) % faces.size()]


func pc_die() -> int:
	pc_calls += 1
	return [17, 7, 5][(pc_calls - 1) % 3]


func _run() -> void:
	for quiz_route in [false, true]:
		await _flow(quiz_route)
	print("B04_FLOW_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)


func _flow(quiz_route: bool) -> void:
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	for frame in 4:
		await process_frame
	var creation := layer.get_node("CharacterCreation")
	var sheet := creation.find_child("CharacterSheet", true, false)
	var attrs := creation.find_child("CharacterAttributes", true, false)
	var pc := creation.find_child("InitialCorruption", true, false)
	var panel := creation.find_child("TraitsPanel", true, false)
	var tray := panel.find_child("TraitsD6", true, false)
	var selector := creation.find_child("DirectClanSelector", true, false)
	var traits_button := creation.find_child("SheetTraits", true, false) as Button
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
	attrs.get("_tray").accents_enabled = false
	creation.call("_on_next_pressed")
	check(not tray.accents_enabled, "Trait dice inherit the D6 accent setting")
	check(traits_button.disabled, "Locked before attributes")
	check(sheet.get("_current_page") == "identity" and (sheet.find_child("SheetAttributes", true, false) as Button).visible and not traits_button.visible, "Only the pending attributes action is shown")
	(sheet.find_child("SheetAttributes", true, false) as Button).pressed.emit()
	attrs.set("_die_provider", func() -> int: return 3)
	attrs.call("_generate_rolls")
	attrs.call("end_presentation")
	(attrs.find_child("AttributeConfirm", true, false) as Button).pressed.emit()
	check(traits_button.disabled, "Locked before corruption")
	check(sheet.get("_current_page") == "attributes" and not (sheet.find_child("SheetAttributes", true, false) as Button).visible and (sheet.find_child("SheetCorruption", true, false) as Button).visible, "Confirmed attributes become a page and their action disappears")
	sheet.call("open_corruption")
	pc.set("die_provider", pc_die)
	pc_calls = 0
	pc.call("start")
	check("corruption" not in sheet.get("_available_pages"), "Corruption page does not reveal the active roll")
	creation.call("_on_back_pressed")
	var corruption: Dictionary = pc.get("record").snapshot()
	check(not traits_button.disabled and corruption.sum == 29 and pc_calls == 3, "Corruption unlocks traits")
	check(sheet.get("_current_page") == "corruption" and not (sheet.find_child("SheetCorruption", true, false) as Button).visible and traits_button.visible and (sheet.find_child("SheetCorruptionResult", true, false) as Label).text.contains("29"), "Corruption becomes a read-only page and unlocks the pending action")
	pc.set("revealed", false)
	sheet.call("set_corruption_available", true)
	check("corruption" in sheet.get("_available_pages") and not (sheet.find_child("SheetCorruption", true, false) as Button).visible, "A stored corruption result remains available without replay")
	pc.set("revealed", true)
	traits_button.pressed.emit()
	panel.set("die_provider", d6)
	calls = 0
	panel.call("start")
	tray.set_process(false)
	check(panel.get("playing") and tray.active and not (panel.find_child("TraitsSkip", true, false) as Button).disabled, "Animation starts by default and can be skipped")
	check("traits" not in sheet.get("_available_pages"), "Traits page does not reveal rolls during animation")
	var history: Dictionary = panel.get("record").snapshot()
	check(calls == 10 and history.rows.size() == 4 and history.rows[0].face == 5 and history.rows[2].face == 2, "All results and unique secondaries recorded once")
	check(history.rows[1].status == "duplicate" and history.rows[3].status == "duplicate", "Duplicates remain without duplicate effects")
	check(history == creation.get("_traits_record").snapshot(), "Draft owns the history")
	for i in 4:
		check(panel.get("rows")[i].text == panel.call("_category", i), "Unfinished rolls do not reveal results")
	tray._process(0.5)
	check(panel.get("rows")[0].text == panel.call("_category", 0), "First result stays hidden while dice move")
	tray._process(0.6)
	check(panel.get("rows")[0].text.contains("11"), "First result appears when the dice settle")
	for i in range(1, 4):
		check(panel.get("rows")[i].text == panel.call("_category", i), "Later results remain hidden")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		check(panel.get("rows")[0].text.contains(panel.tr("TRAIT_V11_NAME")) and panel.get("rows")[1].text == panel.call("_category", 1) and calls == 10, "Changing language does not reveal or reroll later results")
	panel.call("start")
	check(calls == 10 and tray.active, "Repeated click cannot reroll")
	(panel.find_child("TraitsSpeed", true, false) as Button).pressed.emit()
	check(tray.speed == 2.0 and attrs.get("_tray").speed == 2.0 and pc.get("tray").speed == 2.0, "Speed is shared by all ceremonies")
	if quiz_route:
		for i in 6:
			check(tray.active, "Each recorded event animates")
			tray._process(1.0)
			if i < 4:
				check(panel.get("rows")[i].text.contains(str(history.rows[i].id).substr(1)), "Accelerated roll reveals its result")
				for j in range(i + 1, 4):
					check(panel.get("rows")[j].text == panel.call("_category", j), "Acceleration does not reveal future rolls")
		check(not panel.get("playing") and not tray.active, "All six events finish")
	else:
		creation.call("_on_back_pressed")
		check(not sheet.call("traits_open") and not tray.active, "Back skips and exits")
		traits_button.pressed.emit()
	check(calls == 10 and panel.get("record").snapshot() == history, "Reopening does not generate")
	check(not tray.active and tray.tracks.size() == 2, "Inspection displays recorded pair without replay")
	var rebuilt := PANEL.new()
	sheet.add_child(rebuilt)
	rebuilt.setup(sheet.get("_font"), Callable(creation, "_make_footer_button"), panel.get("record"), d6, Callable(creation, "_connect_help"))
	rebuilt.open(false)
	check(calls == 10 and rebuilt.data == history and not rebuilt.tray.active, "Rebuilding panel restores the same model without replay")
	rebuilt.queue_free()
	for i in 4:
		panel.call("inspect_row", i)
		check(tray.total == RULES.code(history.rows[i].pair), "Each row displays its pair")
		check(not panel.get("detail").text.is_empty(), "Each row displays its effect")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		panel.call("inspect_row", 0)
		check(not panel.get("detail").text.contains("TRAIT_V11") and calls == 10, "Translated effects do not reroll")
	creation.call("_on_back_pressed")
	var base: Dictionary = attrs.get("confirmed_values").duplicate(true)
	check(sheet.get("projected_values") == RULES.project(base, history), "Projection starts from unmodified confirmed values")
	check(pc.get("record").snapshot() == corruption, "Corruption remains unchanged")
	check(sheet.get("_current_page") == "traits" and not traits_button.visible and not (sheet.find_child("SheetAttributes", true, false) as Button).visible and not (sheet.find_child("SheetCorruption", true, false) as Button).visible, "All completed actions disappear and traits are shown as a page")
	var details := sheet.find_child("SheetTraitsDetails", true, false) as RichTextLabel
	var details_text := details.get_parsed_text()
	check(details_text.contains(panel.tr("TRAIT_V11_NAME")) and details_text.contains(panel.tr("TRAIT_V11_EFFECT")) and details_text.contains(panel.tr("TRAIT_DUPLICATE")), "Read-only traits include names, effects and duplicate status")
	var previous := sheet.find_child("SheetPreviousPage", true, false) as Button
	var next_page := sheet.find_child("SheetNextPage", true, false) as Button
	previous.pressed.emit()
	check(sheet.get("_current_page") == "corruption", "Previous page shows corruption")
	previous.pressed.emit()
	check(sheet.get("_current_page") == "attributes" and (sheet.find_child("SheetBase_FUE", true, false) as Label).text == str(sheet.get("projected_values").stats.FUE.base), "Attributes page shows projected values")
	previous.pressed.emit()
	check(sheet.get("_current_page") == "identity" and previous.disabled, "First page remains identity")
	for i in 3:
		next_page.pressed.emit()
	check(sheet.get("_current_page") == "traits" and next_page.disabled and calls == 10 and pc_calls == 3, "Page navigation preserves all rolls")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		check(sheet.get("_current_page") == "traits" and details.get_parsed_text().contains(panel.tr("TRAIT_V11_NAME")) and (sheet.find_child("SheetPageCounter", true, false) as Label).text == sheet.tr("SHEET_PAGE_COUNTER") % [4, 4], "Language changes preserve and translate the selected page")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	if quiz_route:
		creation.call("_on_questionnaire_catalog", "")
	var other := "portos" if original_clan != "portos" else "phalantas"
	selector.call("inspect", other)
	creation.call("_on_next_pressed")
	creation.call("_on_next_pressed")
	check(creation.get("_confirmed_clan") == other and calls == 10, "Clan change keeps the same results")
	check(sheet.get("projected_values") == RULES.project(attrs.get("confirmed_values"), history), "Projection is recalculated from new clan")
	check(pc.get("record").snapshot() == corruption, "Clan change does not affect corruption")
	check(sheet.get("_available_pages").size() == 4 and sheet.get("_current_page") == "traits", "Returning after a clan change preserves the selected page")
	check(AudioServer.get_bus_index("SFX") >= 0 and tray.player.bus == &"SFX", "Trait impacts use the SFX bus")
	var reduced := PANEL.new()
	sheet.add_child(reduced)
	reduced.setup(sheet.get("_font"), Callable(creation, "_make_footer_button"), RULES.new(), d6, Callable(creation, "_connect_help"))
	reduced.open(false)
	calls = 0
	reduced.start()
	check(calls == 10 and not reduced.playing and not reduced.tray.active and reduced.data.rows.size() == 4, "Reduced motion records every result without animation")
	for i in 4:
		check(reduced.rows[i].text.contains(str(reduced.data.rows[i].id).substr(1)), "Omitted animation reveals all results")
	reduced.queue_free()
	var skippable := PANEL.new()
	sheet.add_child(skippable)
	var original_faces := faces
	faces = [1, 1, 1, 1, 1, 1, 2, 5]
	skippable.setup(sheet.get("_font"), Callable(creation, "_make_footer_button"), RULES.new(), d6, Callable(creation, "_connect_help"))
	skippable.open()
	calls = 0
	skippable.start()
	skippable.tray.set_process(false)
	var before_skip: Dictionary = skippable.record.snapshot()
	skippable.tray._process(1.1)
	check(not skippable.rows[0].text.contains(skippable.tr("TRAIT_NEUTRALIZED")), "First roll does not spoil a future neutralization")
	skippable.tray._process(0.8)
	skippable.tray._process(1.1)
	check(skippable.rows[1].text.contains(skippable.tr("TRAIT_DUPLICATE")) and not skippable.rows[1].text.contains(skippable.tr("TRAIT_NEUTRALIZED")), "Visible duplicate precedes a later neutralization")
	check(skippable.rows[2].text == skippable._category(2), "Opposing roll remains hidden")
	skippable.tray._process(0.8)
	skippable.tray._process(1.1)
	for i in 3:
		check(skippable.rows[i].text.contains(skippable.tr("TRAIT_NEUTRALIZED")), "Neutralization appears only once the opposing roll settles")
	(skippable.find_child("TraitsSkip", true, false) as Button).pressed.emit()
	check(not skippable.playing and not skippable.tray.active and skippable.record.snapshot() == before_skip and calls == 8, "Skip button preserves all generated results")
	check(skippable.rows[3].text.contains("25"), "Skip reveals remaining results")
	faces = original_faces
	skippable.queue_free()
	layer.queue_free()
	await process_frame
	var fresh := (load(SCENE) as PackedScene).instantiate()
	root.add_child(fresh)
	await process_frame
	check(fresh.find_child("TraitsPanel", true, false).get("record").snapshot().is_empty(), "New character starts without traits")
	fresh.queue_free()
	await process_frame
