extends SceneTree

var _engine: Variant
var _rooms: Variant
var _characters: Variant
var _inventory: Variant
var _globals: Variant
var _schedule: Variant
var _graphic_interface: Variant
var _dialogues: Variant
var _loaded_game_signal := false
var _sandbox_root := ""
var _save_created := false
var _finishing := false


func _initialize() -> void:
	create_timer(90.0).timeout.connect(_on_test_timeout)
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var root := get_root()
	_engine = root.get_node_or_null("E")
	_rooms = root.get_node_or_null("R")
	_characters = root.get_node_or_null("C")
	_inventory = root.get_node_or_null("I")
	_globals = root.get_node_or_null("Globals")
	_schedule = root.get_node_or_null("DailySchedule")
	_graphic_interface = root.get_node_or_null("G")
	_dialogues = root.get_node_or_null("D")

	if not _expect(
		_engine != null
		and _rooms != null
		and _characters != null
		and _inventory != null
		and _globals != null
		and _schedule != null
		and _graphic_interface != null
		and _dialogues != null
		and root.get_node_or_null("GameLocale") != null,
		"Popochiu autoloads are available to the isolated runner"
	):
		_finish(1)
		return

	var initial_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	var english_translation := TranslationServer.translate("Mañana") == "Morning"
	TranslationServer.set_locale("es")
	var spanish_translation := TranslationServer.translate("Open") == "Abrir"
	TranslationServer.set_locale(initial_locale)
	if not _expect(
		english_translation and spanish_translation,
		"Spanish and English translations are registered"
	):
		_finish(1)
		return

	var game_gui: Node = _graphic_interface.gui
	if not _expect(game_gui != null, "Popochiu GUI is instantiated"):
		_finish(1)
		return
	var open_verb: Button = game_gui.find_child("Open", true, false) as Button
	var daily_hud: Node = game_gui.get_node_or_null("DailyHud")
	var language_option: OptionButton = game_gui.find_child(
		"LanguageOption", true, false
	) as OptionButton
	if not _expect(daily_hud != null, "Nine-verb GUI includes the daily map HUD"):
		_finish(1)
		return
	var map_button: Button = daily_hud.find_child("MapButton", true, false) as Button
	var map_panel: PanelContainer = daily_hud.find_child("MapPanel", true, false) as PanelContainer
	var herbology_button: Button = daily_hud.find_child(
		"HerbologyButton", true, false
	) as Button
	var day_label: Label = daily_hud.find_child("DayLabel", true, false) as Label
	if not _expect(
		open_verb != null
		and map_button != null
		and map_panel != null
		and herbology_button != null
		and day_label != null
		and language_option != null
		and language_option.item_count == 2,
		"Verb and map controls exist in the GUI"
	):
		_finish(1)
		return
	TranslationServer.set_locale("es")
	root.get_node("GameLocale").locale_changed.emit("es")
	await process_frame
	var spanish_verb := open_verb != null and open_verb.text == "Abrir"
	var spanish_verb_text := open_verb.text if open_verb else "missing"
	var spanish_map := map_button != null and map_button.text == "Mapa"
	var spanish_map_text := map_button.text if map_button else "missing"
	var spanish_day := day_label != null and day_label.text == "Jornada 1 · Mañana"
	var spanish_day_text := day_label.text if day_label else "missing"
	TranslationServer.set_locale("en")
	root.get_node("GameLocale").locale_changed.emit("en")
	await process_frame
	var english_verb := open_verb != null and open_verb.text == "Open"
	var english_verb_text := open_verb.text if open_verb else "missing"
	var english_map := map_button != null and map_button.text == "Map"
	var english_map_text := map_button.text if map_button else "missing"
	var english_day := day_label != null and day_label.text == "Day 1 · Morning"
	var english_day_text := day_label.text if day_label else "missing"
	TranslationServer.set_locale(initial_locale)
	root.get_node("GameLocale").locale_changed.emit(initial_locale)
	await process_frame
	if not _expect(
		spanish_map and english_map,
		"Map button changes language in the daily HUD (%s -> %s)"
		% [spanish_map_text, english_map_text]
	):
		_finish(1)
		return
	if not _expect(
		herbology_button.disabled,
		"Daily map keeps the locked Herbology destination unavailable"
	):
		_finish(1)
		return
	if not _expect(
		spanish_day and english_day,
		"Daily schedule labels change language with the HUD (%s -> %s)"
		% [spanish_day_text, english_day_text]
	):
		_finish(1)
		return
	daily_hud.call("_toggle_map")
	var map_opened := map_panel.visible
	daily_hud.call("_toggle_map")
	if not _expect(map_opened and not map_panel.visible, "Daily map panel opens and closes"):
		_finish(1)
		return
	if not _expect(
		spanish_verb,
		"Open verb has Spanish text (%s)" % spanish_verb_text
	):
		_finish(1)
		return
	if not _expect(
		english_verb,
		"Open verb has English text (%s)" % english_verb_text
	):
		_finish(1)
		return

	_graphic_interface.dialog_line_started.connect(_on_dialog_line_started)
	var room_scene: PackedScene = load(
		"res://game/rooms/dormitorio/room_dormitorio.tscn"
	)
	var room: Node = room_scene.instantiate()
	root.add_child(room)
	current_scene = room

	if not await _wait_for_room("Dormitorio"):
		_finish(1)
		return

	var room_camera: Camera2D = _engine.camera
	if not _expect(
		room_camera.limit_left == 0
		and room_camera.limit_top == 0
		and room_camera.limit_right == 1920
		and room_camera.limit_bottom == 1080,
		"Dormitorio camera limits use the full logical room instead of Popochiu's 320x180 defaults"
	):
		_finish(1)
		return

	var background: Node = _rooms.current.get_prop("Bg")
	var background_sprite: Sprite2D = background.get_node("Sprite2D")
	if not _expect(background.visible, "Dormitorio background prop is visible"):
		_finish(1)
		return
	if not _expect(background_sprite.visible, "Dormitorio background sprite is visible"):
		_finish(1)
		return
	if not _expect(
		background_sprite.texture != null,
		"Dormitorio background texture is loaded"
	):
		_finish(1)
		return
	if not _expect(
		background_sprite.texture.get_size() == Vector2(1920, 1080),
		"Dormitorio background texture matches the logical resolution"
	):
		_finish(1)
		return

	if not _expect(
		_schedule.visits_used == 0 and _schedule.active_visit.is_empty(),
		"Starting Dormitorio is a free hub, not a counted trip"
	):
		_finish(1)
		return

	var key_prop: Node = _rooms.current.get_prop("LlaveDormitorio")
	if not _expect(
		key_prop.get("texture") != null,
		"Key prop retains its configured Popochiu texture"
	):
		_finish(1)
		return
	if not await _click_and_check(key_prop, "key pickup"):
		_finish(1)
		return
	if not _expect(
		_inventory.LlaveHerbolaria.quantity_owned == 1
		and _schedule.visits_used == 0
		and not _schedule.can_visit("Herbolaria"),
		"Picking up the key adds it once without consuming a visit"
	):
		_finish(1)
		return

	var clue: Node = _rooms.current.get_hotspot("PistaRunas")
	if not await _click_and_check(clue, "rune clue"):
		_finish(1)
		return
	var door: Node = _rooms.current.get_hotspot("PuertaHerbolaria")
	_engine.clicked = door
	await door._on_item_used(_inventory.LlaveHerbolaria)
	if not _expect(
		not _globals.door_unlocked
		and _inventory.LlaveHerbolaria.quantity_owned == 1
		and _schedule.visits_used == 0,
		"An unsolved lock preserves the key and daily visit budget"
	):
		_finish(1)
		return

	var wrong_rune: Node = _rooms.current.get_hotspot("RunaHoja")
	if not await _click_and_check(wrong_rune, "incorrect rune"):
		_finish(1)
		return
	if not _expect(
		_globals.rune_progress.is_empty()
		and not _globals.runes_solved
		and _schedule.visits_used == 0,
		"Incorrect rune order resets without spending a visit"
	):
		_finish(1)
		return

	for rune_name in ["RunaSol", "RunaHoja", "RunaLuna"]:
		var rune: Node = _rooms.current.get_hotspot(rune_name)
		if not await _click_and_check(rune, rune_name):
			_finish(1)
			return
	if not _expect(
		_globals.runes_solved and _schedule.visits_used == 0,
		"Correct puzzle solution does not charge for its interactions"
	):
		_finish(1)
		return

	_engine.clicked = door
	var door_target: Vector2 = door.to_global(door.walk_to_point)
	await _characters.player.walk_to_clicked()
	if not await _check_walk_target(door_target, "door"):
		_finish(1)
		return
	door.call_deferred("_on_item_used", _inventory.LlaveHerbolaria)
	if not await _wait_for_room("Herbolaria"):
		_finish(1)
		return
	if not _expect(
		_globals.door_unlocked
		and _inventory.LlaveHerbolaria.quantity_owned == 0
		and _schedule.visits_used == 1
		and _schedule.active_visit.get("destination", "") == "Herbolaria"
		and not herbology_button.disabled,
		"Opening the door starts one visit and consumes the key once"
	):
		_finish(1)
		return

	if not _expect(
		room_camera.limit_left == 0
		and room_camera.limit_top == 0
		and room_camera.limit_right == 1920
		and room_camera.limit_bottom == 1080,
		"Herbology camera uses the same full-room logical bounds"
	):
		_finish(1)
		return

	var plant: Node = _rooms.current.get_prop("PlantaMagica")
	var herb_background: PopochiuProp = _rooms.current.get_prop("Bg")
	if not _expect(
		herb_background.visible
		and herb_background.texture != null
		and plant.get("texture") != null,
		"Herbology background and puzzle plant retain their configured textures"
	):
		_finish(1)
		return
	if not await _click_and_check(plant, "herbology plant"):
		_finish(1)
		return
	var exit: Node = _rooms.current.get_hotspot("SalidaDormitorio")
	_engine.clicked = exit
	var exit_target: Vector2 = exit.to_global(exit.walk_to_point)
	await _characters.player.walk_to_clicked()
	if not await _check_walk_target(exit_target, "Dormitorio exit"):
		_finish(1)
		return
	exit.call_deferred("_on_click")
	if not await _wait_for_room("Dormitorio"):
		_finish(1)
		return
	if not _expect(
		_globals.herbology_complete
		and _schedule.visits_used == 1
		and _schedule.active_visit.get("rooms_entered", []).has("Herbolaria")
		and _schedule.active_visit.get("rooms_entered", []).has("Dormitorio"),
		"Plant and internal return remain within the active visit"
	):
		_finish(1)
		return

	if not _expect(_sandbox_is_safe(), "Save test uses an isolated user-data directory"):
		_finish(1)
		return
	if FileAccess.file_exists("user://save_4.json"):
		push_error("Refusing to overwrite an existing test slot in the isolated user data.")
		_finish(1)
		return

	if not await _schedule.travel_to_room("Dormitorio"):
		push_error("Could not begin the second visit: " + _schedule.last_error)
		_finish(1)
		return
	if not _expect(
		_schedule.visits_used == 2
		and _schedule.period_index == 1
		and _schedule.active_visit.get("destination", "") == "Dormitorio",
		"Repeated destination starts a new visit and advances the period"
	):
		_finish(1)
		return

	_engine.save_game(4, "P0 regression active visit")
	_save_created = FileAccess.file_exists("user://save_4.json")
	if not _expect(_save_created, "Popochiu writes the test save"):
		_finish(1)
		return

	var saved_content := FileAccess.get_file_as_string("user://save_4.json")
	var saved_data: Variant = JSON.parse_string(saved_content)
	if not _expect(
		saved_data is Dictionary
		and saved_data.get("globals", {}).get("custom_data", {}).get(
			"daily_schedule", {}
		).get("visits_used", -1) == 2,
		"Active visit state is included in Popochiu's save payload"
	):
		_finish(1)
		return

	if not _schedule.rest_for_next_day():
		push_error("Could not mutate the schedule before testing load.")
		_finish(1)
		return
	_loaded_game_signal = false
	_engine.game_loaded.connect(_on_game_loaded)
	await _engine.load_game(4)

	for _frame in 1200:
		if _loaded_game_signal and _rooms.current.script_name == "Dormitorio":
			break
		await process_frame

	if not _expect(
		_loaded_game_signal
		and _schedule.day_index == 1
		and _schedule.period_index == 1
		and _schedule.visits_used == 2
		and _schedule.active_visit.get("destination", "") == "Dormitorio",
		"Loading during an active visit restores the day, period and budget"
	):
		_finish(1)
		return
	if not _expect(
		await _schedule.travel_to_room("Herbolaria")
		and _schedule.visits_used == 3,
		"Restored budget permits the third trip"
	):
		_finish(1)
		return
	if not _expect(
		not await _schedule.travel_to_room("Dormitorio")
		and _schedule.visits_used == 3,
		"A fourth trip is rejected without charging or changing rooms"
	):
		_finish(1)
		return

	if not await _schedule.rest_for_next_day():
		push_error(
			"Could not start the next day after using all visits: %s (current room: %s)"
			% [_schedule.last_error, _rooms.current.script_name]
		)
		_finish(1)
		return
	if not _expect(
		_schedule.day_index == 2
		and _schedule.visits_used == 0
		and _schedule.active_visit.is_empty()
		and _schedule.period_index == 0
		and _rooms.current.script_name == "Dormitorio",
		"Rest returns to Dormitorio, advances the day and resets the visit budget"
	):
		_finish(1)
		return

	if _schedule.allow_early_rest:
		if not await _schedule.rest_for_next_day():
			push_error("Early rest is enabled but could not be used.")
			_finish(1)
			return
		if not _expect(
			_schedule.day_index == 3 and _schedule.visits_used == 0,
			"Configured early rest starts a fresh day"
		):
			_finish(1)
			return

	print("P0_REGRESSION=PASS")
	_finish(0)


func _click_and_check(clickable: Node, label: String) -> bool:
	_engine.clicked = clickable
	var target: Vector2 = clickable.to_global(clickable.walk_to_point)
	await clickable._on_click()
	return await _check_walk_target(target, label)


func _check_walk_target(target: Vector2, label: String) -> bool:
	var floor: Node = _rooms.current.get_walkable_area("SueloTransitable")
	var position: Vector2 = _characters.player.global_position
	var reached: bool = position.distance_to(target) < 5.0
	var inside_walkable: bool = Geometry2D.is_point_in_polygon(
		position,
		floor.interaction_polygon[0]
	)
	if not reached or not inside_walkable:
		push_error(
			"%s: player at %s, expected %s inside walkable area."
			% [label, position, target]
		)
		return false
	return true


func _wait_for_room(room_name: String) -> bool:
	for _frame in 1200:
		if (
			is_instance_valid(_rooms.current)
			and _rooms.current.script_name == room_name
			and _engine.in_room
			and not _graphic_interface.is_blocked
			and is_instance_valid(_graphic_interface.gui)
			and not _graphic_interface.gui.is_showing_dialog_line
			and _dialogues.current_dialog == null
		):
			for _settle_frame in 10:
				await process_frame
			return true
		await process_frame

	push_error(
		"Timed out waiting for %s: current=%s in_room=%s blocked=%s line=%s dialog=%s"
		% [
			room_name,
			_rooms.current.script_name if is_instance_valid(_rooms.current) else "none",
			_engine.in_room,
			_graphic_interface.is_blocked,
			_graphic_interface.gui.is_showing_dialog_line
			if is_instance_valid(_graphic_interface.gui)
			else "no gui",
			_dialogues.current_dialog
		]
	)
	return false


func _sandbox_is_safe() -> bool:
	var sandbox_name := "ArkhanaP0Regression_%d_%d" % [
		OS.get_process_id(),
		Time.get_ticks_usec()
	]
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", sandbox_name)
	_sandbox_root = OS.get_user_data_dir()
	print("[TEST] isolated user-data directory: ", _sandbox_root)
	if not (
		_sandbox_root.to_lower().ends_with(sandbox_name.to_lower())
		and not DirAccess.dir_exists_absolute(_sandbox_root)
	):
		return false
	var make_directory_error := DirAccess.make_dir_recursive_absolute(_sandbox_root)
	if make_directory_error != OK:
		push_error("Could not create isolated test user-data directory.")
		return false
	return true


func _on_dialog_line_started() -> void:
	call_deferred("_finish_dialog_line")


func _finish_dialog_line() -> void:
	_graphic_interface.dialog_line_finished.emit()


func _on_game_loaded(_data: Dictionary) -> void:
	_loaded_game_signal = true


func _on_test_timeout() -> void:
	push_error("P0 regression timed out; last completed step is shown above.")
	_finish(1)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		print("[PASS] ", message)
		return true
	push_error("[FAIL] " + message)
	return false


func _finish(exit_code: int) -> void:
	if _finishing:
		return
	_finishing = true

	if _save_created and FileAccess.file_exists("user://save_4.json"):
		var save_path := ProjectSettings.globalize_path("user://save_4.json")
		var remove_error := DirAccess.remove_absolute(save_path)
		if remove_error != OK:
			push_error("Could not remove the temporary regression save: %s" % save_path)
			exit_code = 1
		else:
			print("[CLEANUP] Removed isolated regression save.")
	if not _sandbox_root.is_empty() and DirAccess.dir_exists_absolute(_sandbox_root):
		var remove_directory_error := DirAccess.remove_absolute(_sandbox_root)
		if remove_directory_error != OK:
			push_warning("Temporary test data directory remains: %s" % _sandbox_root)
	if is_instance_valid(current_scene):
		current_scene.queue_free()
	if is_instance_valid(_rooms):
		_rooms.clear_instances()
	for _frame in 3:
		await physics_frame
		await process_frame
	quit(exit_code)
