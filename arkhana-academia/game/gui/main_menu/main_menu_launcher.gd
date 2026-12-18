extends Node

signal launch_failed(message_key: String)

const P0_ENTRY_SCENE := "res://game/rooms/dormitorio/room_dormitorio.tscn"
const MAIN_MENU_SCENE := "res://game/gui/main_menu/main_menu.tscn"
const CHARACTER_CREATION_SCENE := "res://game/gui/character_creation/character_creation.tscn"
const ROOM_READY_FRAME_LIMIT := 600


func launch_character_creation() -> void:
	G.hide_interface()
	var error := get_tree().change_scene_to_file(CHARACTER_CREATION_SCENE)
	if error != OK:
		G.hide_interface()
		push_error("Could not open the character creation scene: %s" % error_string(error))
		launch_failed.emit("MENU_LOAD_ERROR")


func launch_new_game() -> void:
	_reset_new_game_state()
	G.hide_interface()
	var error := get_tree().change_scene_to_file(P0_ENTRY_SCENE)
	if error != OK:
		G.hide_interface()
		push_error("Could not start the P0 entry scene: %s" % error_string(error))
		launch_failed.emit("MENU_LOAD_ERROR")
		return

	for _frame in ROOM_READY_FRAME_LIMIT:
		if (
			E.in_room
			and is_instance_valid(R.current)
			and R.current.script_name == "Dormitorio"
		):
			G.show_interface()
			return
		await get_tree().process_frame

	push_error("Popochiu did not finish initializing the P0 entry room.")
	await _return_to_menu()
	launch_failed.emit("MENU_LOAD_ERROR")


func load_saved_game(slot: int, from_death_recovery := false) -> void:
	var load_error_key := "DEATH_LOAD_ERROR" if from_death_recovery else "MENU_LOAD_ERROR"
	G.hide_interface()
	var error := get_tree().change_scene_to_file(P0_ENTRY_SCENE)
	if error != OK:
		push_error("Could not open the P0 entry scene for loading: %s" % error_string(error))
		launch_failed.emit(load_error_key)
		return

	for _frame in ROOM_READY_FRAME_LIMIT:
		if E.in_room and is_instance_valid(R.current):
			break
		await get_tree().process_frame

	if not E.in_room or not is_instance_valid(R.current):
		push_error("Popochiu did not finish initializing the P0 entry room.")
		await _return_to_menu()
		launch_failed.emit(load_error_key)
		return

	var load_finished := false
	var on_game_loaded := func(_data: Dictionary) -> void:
		load_finished = true
	E.game_loaded.connect(on_game_loaded, CONNECT_ONE_SHOT)
	E.load_game(slot)

	for _frame in ROOM_READY_FRAME_LIMIT:
		if load_finished:
			G.show_interface()
			return
		await get_tree().process_frame

	if E.game_loaded.is_connected(on_game_loaded):
		E.game_loaded.disconnect(on_game_loaded)
	push_error("Popochiu did not finish loading save slot %d." % slot)
	await _return_to_menu()
	launch_failed.emit(load_error_key)


func return_to_menu(open_load_view := false) -> void:
	await _return_to_menu()
	if not open_load_view:
		return

	var menu := get_tree().current_scene.find_child("MainMenu", true, false)
	if menu == null:
		push_error("Main menu loaded without its MainMenu control.")
		return
	menu.call("open_load_view", true)


func _return_to_menu() -> void:
	G.hide_interface()
	var error := get_tree().change_scene_to_file(MAIN_MENU_SCENE)
	if error != OK:
		push_error("Could not return to the main menu: %s" % error_string(error))
		return
	await get_tree().process_frame
	await get_tree().process_frame


func _reset_new_game_state() -> void:
	Globals.rune_progress.clear()
	Globals.rune_clue_seen = false
	Globals.runes_solved = false
	Globals.door_unlocked = false
	Globals.herbology_complete = false
	DailySchedule.reset_campaign()
	E.loaded_game.clear()
